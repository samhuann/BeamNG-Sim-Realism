-- Hotlap Ghost (vehicle Lua). Loaded on demand into the player car (recorder) and the ghost car (driver).
-- Extension name "hotlapGhost_vehicle" (lua/vehicle/extensions is a module path: GAME/lua/vehicle/main.lua:39).
--
-- Recorder (player car): every frame it reads the ref-node pose, velocity and the driver's filtered inputs and
-- stores them at RATE Hz in one flat array (STRIDE numbers per sample). The game-engine side tells it where laps
-- start (recArm) and end (recLap, with the exact interpolated lap time); recLap cuts the stream at that time so
-- a saved lap runs exactly line-to-line, and only laps the engine side wants are written to disk.
--
-- Ghost car, two modes:
--  A "AI driver": vanilla Script AI follower on the recorded path (front-position path, timing, flying start via
--    forceSpeed, AI-assist thruster push = externalForce). A watchdog restarts the follower at the right place and
--    time ("snap-back") when it leaves the path, spins, or bogs down.
--  B "Exact replay": the recorded driver inputs (throttle, brake, steering, clutch, handbrake) and gear are fed to
--    the ghost's own physics, and a PD pose lock (linear + yaw, applied every physics step through the thruster
--    cluster acceleration) holds the body on the recorded trajectory; a hard snap (cluster teleport that keeps the
--    car's state) fixes anything larger than snapDist / snapAngle.
--  Node-level playback was rejected: the only node setter is obj:setNodePosition (GAME/lua/vehicle/beamstate.lua:1517,
--  used to load a parked save) and no node-velocity setter is used anywhere in the game Lua, so it would be a
--  per-node teleport fighting the 2000 Hz physics (no real tyre, sound or smoke physics) at ~10 MB per minute.
--
-- Game APIs used (BeamNG.drive 0.40.6, GAME = .../steamapps/common/BeamNG.drive):
--   updateGFX hook runs after input + controller   GAME/lua/vehicle/main.lua:86-100
--   obj:getPosition/getVelocity/getFrontPosition,  GAME/lua/vehicle/scriptai.lua:115, 282, 375-378, 646-647;
--     getDirectionVector(Up)                       GAME/lua/vehicle/extensions/telemetryLogger.lua:18-25
--   input.throttle/brake/steering/clutch/parkingbrake are the filtered values  GAME/lua/vehicle/input.lua:680
--   input.event(name, value, FILTER_DIRECT)        GAME/lua/vehicle/input.lua:717, GAME/lua/common/inputFilters.lua:9
--   electrics.values.gearIndex                     GAME/lua/vehicle/controller/vehicleController/vehicleController.lua:556
--   controller.mainController.shiftToGearIndex / setGearboxMode / gearboxBehavior   vehicleController.lua:1249, 1251, 196
--   ai.startFollowing(script,nil,nil,loopType,externalForce) -> scriptai (no 'v' field!)  GAME/lua/vehicle/ai.lua:6172-6185
--   scriptai: start pose from script[1].dir/up, alwaysReset = requestReset + vehicleSetPositionRotation,
--     arcade gearbox, forceSpeed launch, stay-put while scriptTime<=0, externalForce push, scriptState
--                                                  GAME/lua/vehicle/scriptai.lua:660-804, 550-561, 505-540, 837-844
--   thrusters.applyAccel(accel, dt, nodeId, angularAccel) -> obj:applyClusterLinearAngularAccel every physics
--     step                                         GAME/lua/vehicle/thrusters.lua:56-64, 124-130
--   obj:setGhostEnabled + ghostOnReset/ghostOnTp  GAME/lua/vehicle/main.lua:57, 438-451
--   jsonWriteFile / jsonReadFile in vehicle Lua    GAME/lua/vehicle/beamstate.lua:1493, 1501
--   obj:queueGameEngineLua                         GAME/lua/vehicle/scriptai.lua:791-793

local M = {}
local abs, sqrt, floor, min, max = math.abs, math.sqrt, math.floor, math.min, math.max

----------------------------------------------------------------------------------------------------------------
-- Pure logic: recording format, interpolation, script building, pose control
----------------------------------------------------------------------------------------------------------------
local P = {}
M.P = P
P.FIELDS = {'t', 'px', 'py', 'pz', 'dx', 'dy', 'dz', 'ux', 'uy', 'uz', 'vx', 'vy', 'vz',
            'throttle', 'brake', 'steering', 'clutch', 'parkingbrake', 'gear'}
P.STRIDE = #P.FIELDS
-- quantisation per field: time 0.1 ms, position 1 mm, direction 1e-4, velocity 1 cm/s, inputs 1e-3, gear integer
P.Q = {1e4, 1e3, 1e3, 1e3, 1e4, 1e4, 1e4, 1e4, 1e4, 1e4, 1e2, 1e2, 1e2, 1e3, 1e3, 1e3, 1e3, 1e3, 1}
P.RATE = 40            -- Hz
P.EPS = 0.002          -- s: script starts at t>0 so the follower never enters its "stay put" branch
P.AI_LATENCY_FRAMES = 4 -- command + reset/teleport + 3 follower init frames (scriptai.lua:782, 364-367)
P.SHIFT_LEAD = 0.12    -- s: command the recorded gear this much early (the gearbox needs time to engage)
P.A_SNAP_DIST = 5      -- m lateral error before the AI driver is restarted on the line
P.A_SNAP_COS = 0.5     -- heading error > 60 deg = spun
P.A_SNAP_GAP = 3       -- s between AI restarts
P.GAINS = {kp = 36, kd = 12, amax = 40, kr = 30, dr = 10, rmax = 25, snapDist = 3, snapCos = math.cos(math.rad(35))}

local S, Q = P.STRIDE, P.Q

function P.push(buf, s)
  local n = #buf
  for i = 1, S do
    local k = Q[i]
    buf[n + i] = floor(s[i] * k + 0.5) / k
  end
end

function P.count(buf) return buf and floor(#buf / S) or 0 end

-- interpolate between samples i and j (fraction a) into out; dir/up renormalised, gear held
function P.lerp(buf, i, j, a, out)
  local bi, bj = (i - 1) * S, (j - 1) * S
  for f = 1, S - 1 do out[f] = buf[bi + f] + (buf[bj + f] - buf[bi + f]) * a end
  out[S] = (a >= 1) and buf[bj + S] or buf[bi + S]
  for o = 5, 8, 3 do
    local l = sqrt(out[o] * out[o] + out[o + 1] * out[o + 1] + out[o + 2] * out[o + 2])
    if l > 1e-9 then out[o], out[o + 1], out[o + 2] = out[o] / l, out[o + 1] / l, out[o + 2] / l end
  end
  return out
end

-- index i with t_i <= t < t_(i+1), clamped to [1, n-1]; forward scan from hint, binary search otherwise
function P.find(buf, t, hint)
  local n = P.count(buf)
  if n < 2 then return 1 end
  local i = hint
  if not i or i < 1 or i > n - 1 or buf[(i - 1) * S + 1] > t then
    local lo, hi = 1, n - 1
    while lo < hi do
      local m = floor((lo + hi + 1) / 2)
      if buf[(m - 1) * S + 1] <= t then lo = m else hi = m - 1 end
    end
    return lo
  end
  while i < n - 1 and buf[i * S + 1] <= t do i = i + 1 end
  return i
end

function P.sampleAt(buf, t, hint, out)
  out = out or {}
  local n = P.count(buf)
  if n == 0 then return nil, hint end
  if n == 1 then
    for f = 1, S do out[f] = buf[f] end
    return out, 1
  end
  local i = P.find(buf, t, hint)
  local t0, t1 = buf[(i - 1) * S + 1], buf[i * S + 1]
  local a = t1 > t0 and (t - t0) / (t1 - t0) or 0
  if a < 0 then a = 0 elseif a > 1 then a = 1 end
  return P.lerp(buf, i, i + 1, a, out), i
end

-- Cut a continuous recording at lap time T. 'extra' = newest unsaved raw sample (used if it is newer than the
-- last stored one). Returns lap (t in [0,T], ends with an interpolated sample at T) and rest (re-based so the cut
-- is t=0 and starts with the same interpolated sample).
function P.slice(buf, T, extra)
  local n = P.count(buf)
  if extra and (n == 0 or extra[1] > buf[(n - 1) * S + 1]) then P.push(buf, extra); n = n + 1 end
  local lo, hi = 0, n
  while lo < hi do
    local m = floor((lo + hi + 1) / 2)
    if buf[(m - 1) * S + 1] <= T then lo = m else hi = m - 1 end
  end
  local k = lo
  local lap, rest = {}, {}
  for i = 1, k * S do lap[i] = buf[i] end
  if k >= 1 and k < n then
    local t0, t1 = buf[(k - 1) * S + 1], buf[k * S + 1]
    local cut = P.lerp(buf, k, k + 1, (T - t0) / (t1 - t0), {})
    if t0 < T then cut[1] = T; P.push(lap, cut) end
    cut[1] = 0
    P.push(rest, cut)
  end
  local s = {}
  for i = k + 1, n do
    local b = (i - 1) * S
    for f = 1, S do s[f] = buf[b + f] end
    s[1] = s[1] - T
    P.push(rest, s)
  end
  return lap, rest
end

local function frontPos(s, b, front)
  local px, py, pz = s[b + 2], s[b + 3], s[b + 4]
  local dx, dy, dz, ux, uy, uz = s[b + 5], s[b + 6], s[b + 7], s[b + 8], s[b + 9], s[b + 10]
  local rx, ry, rz = dy * uz - dz * uy, dz * ux - dx * uz, dx * uy - dy * ux -- dir x up = right
  return px + dx * front[1] + ux * front[2] + rx * front[3],
         py + dy * front[1] + uy * front[2] + ry * front[3],
         pz + dz * front[1] + uz * front[2] + rz * front[3]
end
P.frontPos = frontPos

-- Script AI path from lap time tStart on: front positions (what scriptai records and steers to), times re-based
-- to start at EPS, start orientation + flying-start speed on point 1, and NO 'v' field (ai.lua:6177).
function P.buildScript(buf, tStart, front, minStep)
  local n = P.count(buf)
  if n < 2 then return nil end
  front = front or {0, 0, 0}
  local s, i = P.sampleAt(buf, tStart, nil, {})
  local x, y, z = frontPos(s, 0, front)
  local script = {{x = x, y = y, z = z, t = P.EPS, dir = {x = s[5], y = s[6], z = s[7]}, up = {x = s[8], y = s[9], z = s[10]},
                   forceSpeed = sqrt(s[11] * s[11] + s[12] * s[12] + s[13] * s[13])}}
  local lx, ly, lz = x, y, z
  local step2 = (minStep or 0.05) ^ 2
  for j = i + 1, n do
    local b = (j - 1) * S
    local t = buf[b + 1] - tStart + P.EPS
    if t > script[#script].t then
      x, y, z = frontPos(buf, b, front)
      if (x - lx) ^ 2 + (y - ly) ^ 2 + (z - lz) ^ 2 >= step2 then
        script[#script + 1] = {x = x, y = y, z = z, t = t}
        lx, ly, lz = x, y, z
      end
    end
  end
  if #script < 2 then return nil end
  return script
end

local function cross(ax, ay, az, bx, by, bz) return ay * bz - az * by, az * bx - ax * bz, ax * by - ay * bx end

-- Rotation vector (axis * angle for small angles) that turns frame (d1,u1) onto (d2,u2).
function P.rotErr(d1x, d1y, d1z, u1x, u1y, u1z, d2x, d2y, d2z, u2x, u2y, u2z)
  local r1x, r1y, r1z = cross(d1x, d1y, d1z, u1x, u1y, u1z)
  local r2x, r2y, r2z = cross(d2x, d2y, d2z, u2x, u2y, u2z)
  local ax, ay, az = cross(d1x, d1y, d1z, d2x, d2y, d2z)
  local bx, by, bz = cross(u1x, u1y, u1z, u2x, u2y, u2z)
  local cx, cy, cz = cross(r1x, r1y, r1z, r2x, r2y, r2z)
  return 0.5 * (ax + bx + cx), 0.5 * (ay + by + cy), 0.5 * (az + bz + cz)
end

-- PD pose lock. tg/cur: {px,py,pz, vx,vy,vz, dx,dy,dz, ux,uy,uz, wyaw}. s = strength 0..1.
-- Returns linear accel (m/s^2), yaw accel about the current up axis (rad/s^2), position error, snap flag.
function P.control(tg, cur, s, g)
  g = g or P.GAINS
  local ex, ey, ez = tg.px - cur.px, tg.py - cur.py, tg.pz - cur.pz
  local perr = sqrt(ex * ex + ey * ey + ez * ez)
  local cosd = tg.dx * cur.dx + tg.dy * cur.dy + tg.dz * cur.dz
  local cosu = tg.ux * cur.ux + tg.uy * cur.uy + tg.uz * cur.uz
  if perr > g.snapDist or cosd < g.snapCos or cosu < g.snapCos then return 0, 0, 0, 0, perr, true end
  local kp, kd = g.kp * s, g.kd * s
  local ax = kp * ex + kd * (tg.vx - cur.vx)
  local ay = kp * ey + kd * (tg.vy - cur.vy)
  local az = kp * ez + kd * (tg.vz - cur.vz)
  local al, amax = sqrt(ax * ax + ay * ay + az * az), g.amax * s
  if al > amax then ax, ay, az = ax * amax / al, ay * amax / al, az * amax / al end
  local rx, ry, rz = P.rotErr(cur.dx, cur.dy, cur.dz, cur.ux, cur.uy, cur.uz, tg.dx, tg.dy, tg.dz, tg.ux, tg.uy, tg.uz)
  local eyaw = rx * cur.ux + ry * cur.uy + rz * cur.uz
  local alpha = g.kr * s * eyaw + g.dr * s * ((tg.wyaw or 0) - (cur.wyaw or 0))
  local rmax = g.rmax * s
  if alpha > rmax then alpha = rmax elseif alpha < -rmax then alpha = -rmax end
  return ax, ay, az, alpha, perr, false
end

-- yaw rate from two orientations dt apart (about up2)
function P.yawRate(d1x, d1y, d1z, u1x, u1y, u1z, d2x, d2y, d2z, u2x, u2y, u2z, dt)
  if not dt or dt <= 0 then return 0 end
  local rx, ry, rz = P.rotErr(d1x, d1y, d1z, u1x, u1y, u1z, d2x, d2y, d2z, u2x, u2y, u2z)
  return (rx * u2x + ry * u2y + rz * u2z) / dt
end

----------------------------------------------------------------------------------------------------------------
-- Recorder (player car)
----------------------------------------------------------------------------------------------------------------
local recording = false
local rbuf, rclock, rnext, rfront, rgearbox = nil, 0, 0, nil, nil
local raw, rawValid = {}, false

local function readRaw(t, out)
  local p, d, u, v = obj:getPosition(), obj:getDirectionVector(), obj:getDirectionVectorUp(), obj:getVelocity()
  out[1], out[2], out[3], out[4] = t, p.x, p.y, p.z
  out[5], out[6], out[7], out[8], out[9], out[10] = d.x, d.y, d.z, u.x, u.y, u.z
  out[11], out[12], out[13] = v.x, v.y, v.z
  out[14], out[15], out[16] = input.throttle or 0, input.brake or 0, input.steering or 0
  out[17], out[18] = input.clutch or 0, input.parkingbrake or 0
  out[19] = electrics.values.gearIndex or 0
  return out
end

local function readMeta()
  local fp, p = obj:getFrontPosition(), obj:getPosition()
  local d, u = obj:getDirectionVector(), obj:getDirectionVectorUp()
  local ox, oy, oz = fp.x - p.x, fp.y - p.y, fp.z - p.z
  local rx, ry, rz = cross(d.x, d.y, d.z, u.x, u.y, u.z)
  rfront = {ox * d.x + oy * d.y + oz * d.z, ox * u.x + oy * u.y + oz * u.z, ox * rx + oy * ry + oz * rz}
  local mc = controller and controller.mainController
  rgearbox = mc and mc.gearboxBehavior or 'arcade'
end

-- elapsed = time since the start/finish crossing at the moment the engine side sent this
function M.recArm(elapsed)
  recording, rbuf, rclock = true, {}, elapsed or 0
  readMeta()
  P.push(rbuf, readRaw(rclock, raw))
  rawValid = false
  rnext = rclock + 1 / P.RATE
end

function M.recStop()
  recording, rbuf, rawValid = false, nil, false
end

local function recordFrame(dt)
  rclock = rclock + dt
  readRaw(rclock, raw)
  rawValid = true
  if rclock >= rnext then
    P.push(rbuf, raw)
    rnext = rnext + 1 / P.RATE
    if rnext <= rclock then rnext = rclock + 1 / P.RATE end
  end
end

-- lap finished at lap time T (engine-side interpolated). path = save this lap as the new ghost.
function M.recLap(T, path)
  if not recording or not rbuf then return end
  local lap, rest = P.slice(rbuf, T, rawValid and raw or nil)
  rbuf, rclock, rnext = rest, rclock - T, rnext - T
  if path then
    local doc = {v = 1, stride = S, rate = P.RATE, fields = P.FIELDS, front = rfront, gearbox = rgearbox, lapTime = T, d = lap}
    local ok = P.count(lap) >= 2 and jsonWriteFile(path, doc, false) and true or false
    obj:queueGameEngineLua(string.format('extensions.hotlapGhost_main.onReplaySaved(%q, %d, %s)', path, P.count(lap), tostring(ok)))
  end
  readMeta()
end

----------------------------------------------------------------------------------------------------------------
-- Ghost car
----------------------------------------------------------------------------------------------------------------
local isGhost = false
local rec, gbuf          -- loaded replay document and its sample array
local state = 'idle'     -- idle | parked | playB | followA | doneA
local mode, strength = 'B', 1
local tp, hintP, hintI, cool, snapPending = 0, 1, 1, 0, false
local lastDt, vmTime = 1 / 60, 0
local followStart, lastSnapAt, slowTimer, snaps = 0, -1e9, 0, 0
local lastGearCmd, gearCmdAt = nil, -1e9
local prev = {}
local sP, sI, sG = {}, {}, {}
local tg, cur = {}, {}

function M.initGhost()
  isGhost = true
  ghostOnReset, ghostOnTp = true, true -- vehicle main.lua re-enables collision ghosting after resets/teleports
  obj:setGhostEnabled(true)
end

function M.load(path)
  local d = jsonReadFile(path)
  if type(d) ~= 'table' or d.stride ~= S or type(d.d) ~= 'table' or P.count(d.d) < 2 then
    log('E', 'hotlapGhost', 'bad or missing ghost recording: ' .. tostring(path))
    return false
  end
  rec, gbuf, hintP, hintI = d, d.d, 1, 1
  rec.lapTime = tonumber(rec.lapTime) or gbuf[(P.count(gbuf) - 1) * S + 1]
  return true
end

function M.setStrength(s) strength = max(0, min(1, tonumber(s) or strength)) end

local function stopAI()
  if state == 'followA' or state == 'doneA' then ai.stopFollowing() end
end

-- reset + place at the start line and wait (same placement code path as scriptai.lua:789-793)
function M.park()
  stopAI()
  state = 'parked'
  if not gbuf then return end
  local s = P.sampleAt(gbuf, 0, nil, sP)
  local pos, dir, up = vec3(s[2], s[3], s[4]), vec3(s[5], s[6], s[7]), vec3(s[8], s[9], s[10])
  local rot = quatFromDir(dir:cross(up):cross(up), up)
  local id = obj:getId()
  obj:requestReset(RESET_PHYSICS)
  obj:queueGameEngineLua(string.format(
    'local o = getObjectByID(%d); if o then o:resetBrokenFlexMesh(); o:autoplace(false); vehicleSetPositionRotation(%d, %.4f, %.4f, %.4f, %.6f, %.6f, %.6f, %.6f) end',
    id, id, pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, rot.w))
end

local function requestSnap(s)
  obj:queueGameEngineLua(string.format(
    'extensions.hotlapGhost_main.snapGhost(%d, %.4f, %.4f, %.4f, %.5f, %.5f, %.5f, %.5f, %.5f, %.5f, %.3f, %.3f, %.3f)',
    obj:getId(), s[2], s[3], s[4], s[5], s[6], s[7], s[8], s[9], s[10], s[11], s[12], s[13]))
end

local function startFollowA(t0)
  if t0 >= rec.lapTime - 1 then state = 'doneA' return end
  local script = P.buildScript(gbuf, t0, rec.front)
  if not script then return end
  followStart, slowTimer, hintP = t0, 0, 1
  ai.startFollowing({path = script}, nil, nil, 'alwaysReset', strength)
  state = 'followA'
end

-- start this lap's run; elapsed = time since the player's start/finish crossing when the engine side sent this
function M.go(elapsed, m, s)
  if not gbuf then return end
  mode = (m == 'A') and 'A' or 'B'
  M.setStrength(s)
  elapsed = elapsed or 0
  if mode == 'A' then
    startFollowA(elapsed + P.AI_LATENCY_FRAMES * lastDt)
  else
    stopAI()
    local mc = controller and controller.mainController
    if mc and rec.gearbox and mc.gearboxBehavior ~= rec.gearbox and mc.setGearboxMode then mc.setGearboxMode(rec.gearbox) end
    tp, hintP, hintI, cool, snapPending, lastGearCmd = elapsed, 1, 1, 0, true, nil
    prev.valid = false
    state = 'playB'
  end
end

local function readCur(t)
  local p, d, u, v = obj:getPosition(), obj:getDirectionVector(), obj:getDirectionVectorUp(), obj:getVelocity()
  t.px, t.py, t.pz, t.vx, t.vy, t.vz = p.x, p.y, p.z, v.x, v.y, v.z
  t.dx, t.dy, t.dz, t.ux, t.uy, t.uz = d.x, d.y, d.z, u.x, u.y, u.z
  return t
end

local function toTarget(s, t)
  t.px, t.py, t.pz, t.dx, t.dy, t.dz = s[2], s[3], s[4], s[5], s[6], s[7]
  t.ux, t.uy, t.uz, t.vx, t.vy, t.vz = s[8], s[9], s[10], s[11], s[12], s[13]
  return t
end

local function playB(dt)
  tp = tp + dt
  if tp >= rec.lapTime then tp, hintP, hintI = tp - rec.lapTime, 1, 1 end -- closed lap: roll on into the next one
  -- inputs: input.lua applies them next frame, so read one frame ahead
  local si
  si, hintI = P.sampleAt(gbuf, tp + dt, hintI, sI)
  input.event('throttle', si[14], FILTER_DIRECT)
  input.event('brake', si[15], FILTER_DIRECT)
  input.event('steering', si[16], FILTER_DIRECT)
  input.event('clutch', si[17], FILTER_DIRECT)
  input.event('parkingbrake', si[18], FILTER_DIRECT)
  local mc = controller and controller.mainController
  if rec.gearbox == 'realistic' and mc and mc.shiftToGearIndex then
    local g = P.sampleAt(gbuf, tp + P.SHIFT_LEAD, hintI, sG)[S]
    if g ~= lastGearCmd or (electrics.values.gearIndex ~= g and vmTime - gearCmdAt > 0.5) then
      mc.shiftToGearIndex(g)
      lastGearCmd, gearCmdAt = g, vmTime
    end
  end
  if strength <= 0 then return end -- pure open-loop input replay
  if snapPending then
    requestSnap((P.sampleAt(gbuf, tp + 2 * dt, hintP, sP))) -- the engine side applies it before the next physics frame
    snapPending, cool, prev.valid = false, 2, false
    return
  end
  if cool > 0 then cool = cool - 1; prev.valid = false return end
  local s
  s, hintP = P.sampleAt(gbuf, tp, hintP, sP)
  toTarget(s, tg)
  readCur(cur)
  -- recorded and actual yaw rates
  local h = 0.02
  local a = P.sampleAt(gbuf, tp - h, nil, sG)
  local ax_, ay_, az_, aux, auy, auz = a[5], a[6], a[7], a[8], a[9], a[10]
  local b = P.sampleAt(gbuf, tp + h, nil, sG)
  tg.wyaw = P.yawRate(ax_, ay_, az_, aux, auy, auz, b[5], b[6], b[7], b[8], b[9], b[10], 2 * h)
  cur.wyaw = prev.valid and P.yawRate(prev.dx, prev.dy, prev.dz, prev.ux, prev.uy, prev.uz,
                                       cur.dx, cur.dy, cur.dz, cur.ux, cur.uy, cur.uz, dt) or tg.wyaw
  prev.dx, prev.dy, prev.dz, prev.ux, prev.uy, prev.uz, prev.valid = cur.dx, cur.dy, cur.dz, cur.ux, cur.uy, cur.uz, true
  local lx, ly, lz, alpha, _, snap = P.control(tg, cur, strength)
  if snap then
    snaps = snaps + 1
    requestSnap((P.sampleAt(gbuf, tp + 2 * dt, nil, sG)))
    cool, prev.valid = 2, false
    return
  end
  thrusters.applyAccel(vec3(lx, ly, lz), dt, nil, vec3(cur.ux * alpha, cur.uy * alpha, cur.uz * alpha))
end

local function watchA(dt)
  local st = ai.scriptState()
  if not st or st.status ~= 'following' then state = 'doneA' return end
  local lapT = followStart + (st.time or 0)
  local s
  s, hintP = P.sampleAt(gbuf, lapT, hintP, sP)
  local d, v = obj:getDirectionVector(), obj:getVelocity()
  local cosd = d.x * s[5] + d.y * s[6] + d.z * s[7]
  local vrec = sqrt(s[11] * s[11] + s[12] * s[12] + s[13] * s[13])
  local vcur = sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
  if vrec > 8 and vcur < 0.4 * vrec then slowTimer = slowTimer + dt else slowTimer = 0 end
  if (abs(st.posError or 0) > P.A_SNAP_DIST or cosd < P.A_SNAP_COS or slowTimer > 1) and vmTime - lastSnapAt > P.A_SNAP_GAP then
    lastSnapAt, snaps = vmTime, snaps + 1
    startFollowA(lapT + P.AI_LATENCY_FRAMES * dt) -- snap-back: reset onto the recorded line at the right time
  end
end

local function updateGFX(dt)
  if dt > 0 then lastDt = dt end
  vmTime = vmTime + dt
  if recording then recordFrame(dt) end
  if not isGhost then return end
  if state == 'parked' then
    input.event('throttle', 0, FILTER_DIRECT)
    input.event('brake', 0, FILTER_DIRECT)
    input.event('parkingbrake', 1, FILTER_DIRECT)
  elseif state == 'playB' then
    playB(dt)
  elseif state == 'followA' then
    watchA(dt)
  end
end

M.updateGFX = updateGFX
M.getStatus = function() return {state = state, mode = mode, tp = tp, snaps = snaps, recording = recording,
                                 samples = P.count(rbuf), strength = strength} end

return M
