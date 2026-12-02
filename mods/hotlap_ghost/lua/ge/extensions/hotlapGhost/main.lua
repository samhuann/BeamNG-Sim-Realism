-- Hotlap Ghost (game-engine side): gate lap timer with sectors and live delta, plus a PHYSICAL ghost of your
-- reference lap (a second copy of your car, same model and config, simulated by the game).
-- Extension name "hotlapGhost_main" (path -> name: GAME/lua/common/extensions.lua:55-69).
--
-- Game APIs used, verified in BeamNG.drive 0.40.6 source (GAME = .../steamapps/common/BeamNG.drive):
--   hooks onUpdate(dtReal, dtSim)            GAME/lua/ge/main.lua:1006 (after input, before physics)
--   onClientPostStartMission / EndMission    GAME/lua/ge/main.lua:822, 845
--   onVehicleSpawned(vid, v) / Switched /    GAME/lua/ge/main.lua:1161, 1175, 1187, 1203
--     Resetted / Destroyed
--   onSetClusterPosRelRot(vid) (recovery,    GAME/lua/ge/main.lua:1182; recovery teleports via spawn.safeTeleport
--     safe teleports)                          GAME/lua/vehicle/recovery.lua:163-194
--   getPlayerVehicle(0), veh.JBeam,          GAME/lua/ge/extensions/core/vehicles.lua:1856, 1986-2003 (cloneCurrent)
--     veh.partConfig, getMetallicPaintData,
--     createVehiclePaint                     GAME/lua/ge/ge_utils.lua:949
--   core_vehicles.spawnNewVehicle(model,opt) GAME/lua/ge/extensions/core/vehicles.lua:1854-1884; opt.pos/rot
--                                            GAME/lua/ge/ge_utils.lua:1217-1270; vehicleName GAME/lua/ge/spawn.lua:854-861
--   veh.playerUsable = false                 GAME/lua/ge/extensions/gameplay/taxi.lua:520
--   veh:setMeshAlpha(a, '')                  GAME/lua/ge/extensions/core/vehicleActivePooling.lua:186
--   veh:delete()                             GAME/lua/ge/extensions/core/vehicles.lua:1891
--   snap: getRefNodeId, setClusterPosRelRot, GAME/lua/ge/spawn.lua:517-536, GAME/lua/ge/server/commands.lua:131-135
--     applyClusterVelocityScaleAdd, quat:inversed, quatFromDir (quat convention checked under LuaJIT with
--     GAME/lua/common/mathlib.lua: quatFromDir(d,u)*(0,1,0) = d, a:inversed()*b maps a's frame onto b's)
--   veh:queueLuaCommand / obj:queueGameEngineLua  GAME/lua/ge/main.lua:1156, GAME/lua/vehicle/scriptai.lua:791-793
--   jsonReadFile / jsonWriteFile             GAME/lua/common/utils.lua:484, 466
--   ui_message, getCurrentLevelIdentifier    GAME/lua/common/utils.lua:927, 1104
--   guihooks.trigger                         GAME/lua/common/guihooks.lua:26; vanilla app events 'raceTime'
--                                            (GAME/lua/ge/extensions/scenario/scenarios.lua:1756, ui/modules/apps/RaceTime)
--                                            and 'RaceTimeComparison' (GAME/lua/ge/extensions/scenario/raceUI.lua:62)
--   FS:findFiles / fileExists / removeFile   GAME/lua/ge/extensions/core/hotlapping.lua:827, 753, 820
--   map layouts: race.race.json pathnodes/segments/startNode/classification.closed
--                                            (GAME/gameplay/missions/gridmap_v2/timeTrial/001-Halfpipes/race.race.json),
--                legacy levels/<lvl>/quickrace/*.json lapConfig of BeamNGWaypoints
--                                            (GAME/lua/ge/extensions/scenario/quickRaceLoader.lua:60-61,
--                                             GAME/lua/ge/extensions/scenario/scenarios.lua:874-886,
--                                             getSceneWaypointRadius GAME/lua/ge/ge_utils.lua:849)
-- The pure logic (table P) uses no game globals so it runs under test stubs.

local M = {}
local logTag = 'hotlapGhost'

local abs, sqrt, floor, min, max = math.abs, math.sqrt, math.floor, math.min, math.max

local ROOT = 'settings/hotlap_ghost/'
local GHOST_NAME = 'hotlapGhost_ghost'
local VEXT = 'extensions.hotlapGhost_vehicle' -- vehicle-side extension (auto-loads on first access)

----------------------------------------------------------------------------------------------------------------
-- Pure logic
----------------------------------------------------------------------------------------------------------------
local P = {}
M.P = P
P.Z_TOL = 8        -- m: a gate only counts crossings within this height (bridges over the track)
P.JUMP = 50        -- m moved in one frame = teleport
P.TRACE_DT = 0.04  -- s: 25 Hz reference trace for the live delta
P.DELTA_MAXDIST = 25 -- m: farther than this from the reference line shows no delta

function P.round(x, k) return floor(x * k + 0.5) / k end

function P.fmt(t)
  if not t then return '-:--.---' end
  t = P.round(t, 1000)
  local sign = t < 0 and '-' or ''
  t = abs(t)
  local m = floor(t / 60)
  return string.format('%s%d:%06.3f', sign, m, t - m * 60)
end

function P.fmtDelta(d)
  if not d then return '' end
  return string.format('%+.3f', P.round(d, 1000))
end

function P.hash(s)
  local h = 5381
  for i = 1, #s do h = (h * 33 + s:byte(i)) % 4294967296 end
  return string.format('%08x', h)
end

function P.carKey(model, partConfig)
  local cfg = type(partConfig) == 'string' and partConfig or ''
  local name = cfg:match('([^/\\]+)%.pc$')
  local key = (model or 'car') .. '_' .. (name or ('c' .. P.hash(cfg)))
  return (key:gsub('[^%w_%-]', '_'))
end

-- A gate is a line across the track: centre, forward unit normal (xy) and half width.
function P.makeGate(x, y, z, fx, fy, hw)
  x, y, z, fx, fy = tonumber(x), tonumber(y), tonumber(z) or 0, tonumber(fx), tonumber(fy)
  if not (x and y and fx and fy) then return nil end
  local l = sqrt(fx * fx + fy * fy)
  if l < 1e-6 then return nil end
  return {x = x, y = y, z = z, nx = fx / l, ny = fy / l, hw = tonumber(hw) or 10}
end

-- Segment p0->p1 against gate g. Rule: forward = from behind the line (s<0) to on/past it (s>=0); this makes a
-- crossing count exactly once even if a frame ends exactly on the line. Returns 1 (forward) or -1 (backward) and
-- the fraction f in [0,1] along the segment, or nil.
function P.crossGate(g, x0, y0, z0, x1, y1, z1)
  local s0 = (x0 - g.x) * g.nx + (y0 - g.y) * g.ny
  local s1 = (x1 - g.x) * g.nx + (y1 - g.y) * g.ny
  local dir
  if s0 < 0 and s1 >= 0 then dir = 1 elseif s0 >= 0 and s1 < 0 then dir = -1 else return nil end
  local f = s0 / (s0 - s1)
  local cx, cy, cz = x0 + f * (x1 - x0), y0 + f * (y1 - y0), z0 + f * (z1 - z0)
  local lat = -(cx - g.x) * g.ny + (cy - g.y) * g.nx
  if abs(lat) > g.hw or abs(cz - g.z) > P.Z_TOL then return nil end
  return dir, f, cx, cy, cz
end

function P.trackKey(gates)
  local g = gates and gates.sf
  if not g then return nil end
  return 't' .. P.hash(string.format('%d,%d,%d,%d', floor(g.x + 0.5), floor(g.y + 0.5), floor(g.nx * 100 + 0.5), floor(g.ny * 100 + 0.5)))
end

function P.sectorKey(gates)
  local parts = {}
  for _, g in ipairs(gates.sectors or {}) do parts[#parts + 1] = string.format('%d,%d', floor(g.x + 0.5), floor(g.y + 0.5)) end
  return 's' .. P.hash(table.concat(parts, ';'))
end

function P.gatesToJson(gates)
  return {v = 1, sf = gates.sf, sectors = gates.sectors, layout = gates.layout}
end

function P.gatesFromJson(d)
  local gates = {sectors = {}}
  if type(d) ~= 'table' then return gates end
  local function mk(s) return type(s) == 'table' and P.makeGate(s.x, s.y, s.z, s.nx, s.ny, s.hw) or nil end
  gates.sf = mk(d.sf)
  for _, s in ipairs(type(d.sectors) == 'table' and d.sectors or {}) do
    local g = mk(s)
    if g then gates.sectors[#gates.sectors + 1] = g end
  end
  gates.layout = type(d.layout) == 'string' and d.layout or nil
  return gates
end

-- Lap / sector bookkeeping ------------------------------------------------------------------------------------
function P.newTimer(nSectors)
  return {n = nSectors or 0, active = false, valid = false, start = 0, next = 1, splits = {}, laps = 0}
end

function P.timerInvalidate(T, reason)
  if T.active and T.valid then
    T.valid, T.reason = false, reason
    return true
  end
  return false
end

-- Forward start/finish crossing at time tc: closes the running lap (if any) and starts a new one.
function P.timerCrossSF(T, tc)
  local res
  if T.active then
    res = {lapTime = tc - T.start, splits = T.splits}
    if T.valid and T.next > T.n then
      res.valid = true
      T.laps = T.laps + 1
    else
      res.valid = false
      res.reason = T.reason or ('missed sector ' .. T.next)
    end
  end
  T.active, T.valid, T.start, T.next, T.splits, T.reason = true, true, tc, 1, {}, nil
  return res
end

-- Sector gates count only in order.
function P.timerCrossSector(T, k, tc)
  if not T.active or k ~= T.next then return nil end
  local split = tc - T.start
  local prev = T.splits[k - 1] or 0
  T.splits[k] = split
  T.next = k + 1
  return {index = k, split = split, sectorTime = split - prev}
end

-- Reference-lap policy. record off: never replace. evolve on: replace only when faster (or no reference yet).
-- evolve off: every complete valid lap becomes the ghost ("race your last lap").
function P.shouldReplace(opts, lapTime, refTime)
  if not opts.record then return false end
  if not opts.evolve then return true end
  return refTime == nil or lapTime < refTime
end

function P.compareSector(sec, refSplits)
  local rs = refSplits and refSplits[sec.index]
  if not rs then return nil end
  local rprev = refSplits[sec.index - 1] or 0
  return sec.split - rs, sec.sectorTime - (rs - rprev)
end

-- Reference trace (flat x,y,z,t) and distance-based live delta --------------------------------------------------
function P.traceAppend(tr, x, y, z, t)
  local n = #tr
  tr[n + 1], tr[n + 2], tr[n + 3], tr[n + 4] = P.round(x, 1000), P.round(y, 1000), P.round(z, 1000), P.round(t, 10000)
end

function P.prepTrace(flat)
  local n = floor(#flat / 4)
  local s = {0}
  for i = 2, n do
    local a, b = (i - 2) * 4, (i - 1) * 4
    local dx, dy, dz = flat[b + 1] - flat[a + 1], flat[b + 2] - flat[a + 2], flat[b + 3] - flat[a + 3]
    s[i] = s[i - 1] + sqrt(dx * dx + dy * dy + dz * dz)
  end
  return {d = flat, n = n, s = s, len = s[n] or 0}
end

-- Project a point onto the reference polyline near segment `cur` (whole line if cur is nil).
-- Returns reference time and distance at the projection, the segment index and the distance to the line.
function P.traceProject(tr, cur, x, y, z)
  local d = tr.d
  local lo, hi = 1, tr.n - 1
  if cur then lo, hi = max(1, cur - 5), min(tr.n - 1, cur + 60) end
  local best, bi, bu = math.huge, lo, 0
  for i = lo, hi do
    local a = (i - 1) * 4
    local ax, ay, az = d[a + 1], d[a + 2], d[a + 3]
    local ex, ey, ez = d[a + 5] - ax, d[a + 6] - ay, d[a + 7] - az
    local l2 = ex * ex + ey * ey + ez * ez
    local u = 0
    if l2 > 1e-12 then
      u = ((x - ax) * ex + (y - ay) * ey + (z - az) * ez) / l2
      if u < 0 then u = 0 elseif u > 1 then u = 1 end
    end
    local px, py, pz = ax + u * ex - x, ay + u * ey - y, az + u * ez - z
    local q = px * px + py * py + pz * pz
    if q < best then best, bi, bu = q, i, u end
  end
  local a = (bi - 1) * 4
  return d[a + 4] + bu * (d[a + 8] - d[a + 4]), tr.s[bi] + bu * (tr.s[bi + 1] - tr.s[bi]), bi, sqrt(best)
end

-- Live delta = time into the current lap minus the reference time at the same distance along the lap.
function P.deltaAt(tr, cur, x, y, z, lapT)
  if not tr or tr.n < 2 then return nil, cur end
  local tRef, _, i, dist = P.traceProject(tr, cur, x, y, z)
  if dist > 15 and cur then tRef, _, i, dist = P.traceProject(tr, nil, x, y, z) end
  if dist > P.DELTA_MAXDIST then return nil, i end
  return lapT - tRef, i
end

-- Map layouts -----------------------------------------------------------------------------------------------
-- race.race.json: walk the segments from startNode; only closed loops make laps.
function P.orderRaceNodes(race)
  if type(race) ~= 'table' or type(race.pathnodes) ~= 'table' or type(race.segments) ~= 'table' then return nil end
  local byId, nextOf = {}, {}
  for _, pn in ipairs(race.pathnodes) do if pn.oldId ~= nil then byId[pn.oldId] = pn end end
  for _, sg in ipairs(race.segments) do if nextOf[sg.from] == nil then nextOf[sg.from] = sg.to end end
  local start = race.startNode
  if byId[start] == nil then return nil end
  local out, id, guard = {}, start, 0
  repeat
    local pn = byId[id]
    if not pn or type(pn.pos) ~= 'table' then return nil end
    out[#out + 1] = {pos = pn.pos, radius = pn.radius, normal = pn.normal}
    id, guard = nextOf[id], guard + 1
  until id == nil or id == start or guard > 1000
  if id ~= start then return nil end
  return out
end

-- nodes[1] is start/finish, the rest are sectors in driving order. Positions are {x,y,z} arrays.
function P.gatesFromNodes(nodes, minHw)
  local n = nodes and #nodes or 0
  if n < 1 then return nil end
  local gates = {sectors = {}}
  for i, nd in ipairs(nodes) do
    local p = nd.pos
    local fx, fy
    if type(nd.normal) == 'table' then fx, fy = nd.normal[1], nd.normal[2] end
    if not fx or (fx * fx + fy * fy) < 1e-6 then
      local a = nodes[i == 1 and n or i - 1].pos
      local b = nodes[i == n and 1 or i + 1].pos
      fx, fy = b[1] - a[1], b[2] - a[2]
    end
    local g = P.makeGate(p[1], p[2], p[3], fx, fy, max(tonumber(nd.radius) or 0, minHw or 4))
    if not g then return nil end
    if i == 1 then gates.sf = g else gates.sectors[#gates.sectors + 1] = g end
  end
  return gates
end

----------------------------------------------------------------------------------------------------------------
-- Game glue
----------------------------------------------------------------------------------------------------------------
local opts = {ghost = true, mode = 'B', assist = 0.5, lock = 1.0, record = true, evolve = true, alpha = 0.45,
              halfWidth = 10, uiHz = 10}
M.opts = opts

local level
local gates = {sectors = {}}
local timer = P.newTimer(0)
local ref            -- {lapTime, splits, sectorKey, trace, replay, hasReplay}
local lastLap, sessionBest
local lastSplits = {}
local simTime = 0
local px, py, pz      -- player position last frame
local playerId, carKey
local recOn = false   -- player recorder running since a start/finish crossing
local curTrace, traceT, cursor, delta = nil, 0, 1, nil
local ghostId, ghostReady, ghostPending, spawnClock = nil, false, false, nil
local pendingSince = 0
local ghostState = 'off'
local uiTimer, maintainTimer = 0, 0
local status = ''

local function msg(txt, ttl) ui_message(txt, ttl or 4, 'hotlapGhost') end
local function strength() return opts.mode == 'A' and opts.assist or opts.lock end
local function vcmd(vid, s)
  local o = vid and getObjectByID(vid)
  if o then o:queueLuaCommand(s) end
  return o ~= nil
end
local function pcmd(s) return vcmd(playerId, s) end
local function gcmd(s) if ghostReady then return vcmd(ghostId, s) end end

local function levelFile() return ROOT .. level .. '.json' end
local function refBase()
  local tk = P.trackKey(gates)
  if not (level and tk and carKey) then return nil end
  return ROOT .. level .. '/' .. tk .. '_' .. carKey
end

local function buildState(extra)
  local s = {
    level = level, car = carKey, sf = gates.sf ~= nil, sectors = #gates.sectors, layout = gates.layout,
    opts = opts, best = ref and ref.lapTime, last = lastLap, sessionBest = sessionBest, splits = lastSplits,
    running = timer.active, valid = timer.valid, reason = timer.reason, ghost = ghostState, msg = status,
    hasReplay = ref and ref.hasReplay or false,
  }
  for k, v in pairs(extra or {}) do s[k] = v end
  return s
end
local function publishState(extra) guihooks.trigger('HotlapGhostState', buildState(extra)) end

local function saveOpts() jsonWriteFile(ROOT .. 'settings.json', opts, true) end
local function loadOpts()
  local d = jsonReadFile(ROOT .. 'settings.json')
  if type(d) ~= 'table' then return end
  for k, v in pairs(d) do if opts[k] ~= nil and type(v) == type(opts[k]) then opts[k] = v end end
  if opts.mode ~= 'A' then opts.mode = 'B' end
end

local function loadRef()
  ref, cursor, delta = nil, 1, nil
  local base = refBase()
  if not base then return end
  local d = jsonReadFile(base .. '.json')
  if type(d) == 'table' and tonumber(d.lapTime) and type(d.trace) == 'table' then
    ref = {lapTime = d.lapTime, splits = d.splits or {}, sectorKey = d.sectorKey, trace = P.prepTrace(d.trace),
           replay = base .. '.replay.json'}
    ref.hasReplay = FS:fileExists(ref.replay) and true or false
  end
end
M.getRef = function() return ref end

local function refSplits()
  if ref and ref.sectorKey == P.sectorKey(gates) then return ref.splits end
end

-- Ghost vehicle ------------------------------------------------------------------------------------------------
local function despawnGhost()
  local g = ghostId and getObjectByID(ghostId)
  if g then g:delete() end
  ghostId, ghostReady, spawnClock = nil, false, nil
  ghostState = 'off'
end

local function applyAlpha()
  local g = ghostId and getObjectByID(ghostId)
  if g then g:setMeshAlpha(opts.alpha, '') end
end

local function ghostGo(elapsed)
  if not (ghostReady and ref and ref.hasReplay) then return end
  applyAlpha()
  gcmd(string.format('%s.go(%.6f, %q, %.3f)', VEXT, elapsed, opts.mode, strength()))
  ghostState = 'driving'
end

local function ghostPark()
  if not ghostReady then return end
  gcmd(VEXT .. '.park()')
  applyAlpha()
  ghostState = 'waiting'
end

local function initGhost(v)
  v.playerUsable = false
  ghostReady, spawnClock = true, nil
  v:setMeshAlpha(opts.alpha, '')
  v:queueLuaCommand(VEXT .. '.initGhost()')
  if ref and ref.hasReplay then v:queueLuaCommand(string.format('%s.load(%q)', VEXT, ref.replay)) end
  if timer.active and timer.valid then ghostGo(simTime - timer.start) else ghostPark() end
  publishState()
end

local function spawnGhost()
  local p = getPlayerVehicle(0)
  if not (p and ref and ref.trace and ref.trace.n >= 3) then return end
  local tr, pp = ref.trace, p:getPosition()
  local idx
  for _, f in ipairs({0.5, 0.25, 0.75, 0.1, 0.9}) do -- spawn away from the player, then park/go teleports it
    local i = max(1, min(tr.n - 1, floor(tr.n * f)))
    local dx, dy = tr.d[(i - 1) * 4 + 1] - pp.x, tr.d[(i - 1) * 4 + 2] - pp.y
    if dx * dx + dy * dy > 1600 then idx = i break end
  end
  if not idx then return end
  local b = (idx - 1) * 4
  local dir = vec3(tr.d[b + 5] - tr.d[b + 1], tr.d[b + 6] - tr.d[b + 2], 0)
  if dir:length() < 1e-3 then dir = vec3(0, 1, 0) end
  dir:normalize()
  local paint = p:getMetallicPaintData() or {}
  local opt = {
    config = p.partConfig, autoEnterVehicle = false, vehicleName = GHOST_NAME,
    pos = vec3(tr.d[b + 1], tr.d[b + 2], tr.d[b + 3] + 0.3), rot = quatFromDir(dir, vec3(0, 0, 1)),
    paint = createVehiclePaint(p.color, paint[1]), paint2 = createVehiclePaint(p.colorPalette0, paint[2]),
    paint3 = createVehiclePaint(p.colorPalette1, paint[3]),
  }
  spawnClock = 0
  ghostState = 'spawning'
  local ok, veh = pcall(core_vehicles.spawnNewVehicle, p.JBeam, opt)
  if ok and veh then
    ghostId = veh:getID()
    veh.playerUsable = false
  else
    log('E', logTag, 'ghost spawn failed: ' .. tostring(veh))
    spawnClock, ghostState = nil, 'off'
    opts.ghost = false
    msg('Hotlap Ghost: could not spawn the ghost car (memory limit?). Ghost switched off.')
  end
end

local function wantGhost() return opts.ghost and ref and ref.hasReplay and playerId ~= nil end

local function maintainGhost()
  if ghostPending and simTime - pendingSince > 3 then ghostPending = false end -- recorder never answered
  if wantGhost() then
    if not ghostId and not spawnClock then spawnGhost() end
  elseif ghostId then
    despawnGhost()
  end
  if not ghostId and not spawnClock then ghostState = opts.ghost and (ref and 'no replay' or 'no best lap') or 'off' end
end

-- Lap flow -----------------------------------------------------------------------------------------------------
local function stopRecorder()
  if recOn then pcmd(VEXT .. '.recStop()') end
  recOn = false
end

local function invalidateLap(reason)
  local changed = P.timerInvalidate(timer, reason)
  stopRecorder()
  curTrace, delta = nil, nil
  ghostPark() -- reset sync: the ghost waits at the line until your next start/finish crossing
  if changed then
    status = 'Lap invalid: ' .. reason
    msg('Lap invalid: ' .. reason, 3)
    publishState()
  end
end
M.invalidateLap = invalidateLap

local function saveRef(base, res, trace)
  jsonWriteFile(base .. '.json', {v = 1, lapTime = res.lapTime, splits = res.splits, sectorKey = P.sectorKey(gates),
                                  trace = trace, car = carKey, level = level, date = os.time()}, false)
end

local function onStartFinish(tc, cx, cy, cz)
  local res = P.timerCrossSF(timer, tc)
  local elapsed = simTime - tc
  if res then
    if curTrace then P.traceAppend(curTrace, cx, cy, cz, res.lapTime) end
    if res.valid then
      lastLap = res.lapTime
      sessionBest = sessionBest and min(sessionBest, res.lapTime) or res.lapTime
      local refTime = ref and ref.lapTime
      local diff = refTime and (res.lapTime - refTime)
      local base = refBase()
      local replace = recOn and curTrace and base and P.shouldReplace(opts, res.lapTime, refTime)
      if replace then
        saveRef(base, res, curTrace)
        ref = {lapTime = res.lapTime, splits = res.splits, sectorKey = P.sectorKey(gates), trace = P.prepTrace(curTrace),
               replay = base .. '.replay.json', hasReplay = false}
        pcmd(string.format('%s.recLap(%.6f, %q)', VEXT, res.lapTime, ref.replay))
        ghostPending, pendingSince = true, simTime
        status = (refTime and res.lapTime < refTime or not refTime) and 'New best lap' or 'Ghost = last lap'
        msg(string.format('%s  %s  %s', refTime and (res.lapTime < refTime and 'NEW BEST' or 'GHOST') or 'LAP',
                          P.fmt(res.lapTime), P.fmtDelta(diff)), 5)
      else
        if recOn then pcmd(string.format('%s.recLap(%.6f)', VEXT, res.lapTime)) end
        status = ''
        msg(string.format('LAP  %s  %s   best %s', P.fmt(res.lapTime), P.fmtDelta(diff), P.fmt(refTime)), 5)
      end
      local ev = {lapTime = res.lapTime, valid = true, best = ref and ref.lapTime, diff = diff, splits = res.splits,
                  replaced = replace and true or false}
      guihooks.trigger('HotlapGhostLap', ev)
      if diff then guihooks.trigger('RaceTimeComparison', {timeOut = 5000, time = diff}) end
      extensions.hook('onHotlapGhostLap', ev)
    else
      if recOn then pcmd(string.format('%s.recLap(%.6f)', VEXT, res.lapTime)) end
      status = 'Lap not counted: ' .. tostring(res.reason)
      msg(status, 3)
      local ev = {lapTime = res.lapTime, valid = false, reason = res.reason}
      guihooks.trigger('HotlapGhostLap', ev)
      extensions.hook('onHotlapGhostLap', ev)
    end
  end
  -- new lap starts at tc
  curTrace, traceT, cursor, delta, lastSplits = {}, 0, 1, nil, {}
  P.traceAppend(curTrace, cx, cy, cz, 0)
  if opts.record then
    if not recOn then pcmd(string.format('%s.recArm(%.6f)', VEXT, elapsed)) end
    recOn = true
  else
    stopRecorder()
  end
  if not ghostPending then ghostGo(elapsed) end
  publishState()
end

local function onSector(k, tc)
  local sec = P.timerCrossSector(timer, k, tc)
  if not sec then return end
  local d, sd = P.compareSector(sec, refSplits())
  lastSplits[#lastSplits + 1] = {i = k, split = sec.split, diff = d, sector = sec.sectorTime, sectorDiff = sd}
  msg(string.format('S%d  %s  %s', k, P.fmt(sec.split), P.fmtDelta(d)), 3)
  local ev = {index = k, split = sec.split, sectorTime = sec.sectorTime, diff = d, sectorDiff = sd, valid = timer.valid}
  guihooks.trigger('HotlapGhostSector', ev)
  if d then guihooks.trigger('RaceTimeComparison', {timeOut = 5000, time = d}) end
  extensions.hook('onHotlapGhostSector', ev)
  publishState()
end

local crossings = {}
local function processCrossings(x0, y0, z0, x1, y1, z1, t0, t1)
  table.clear(crossings)
  local dir, f, cx, cy, cz = P.crossGate(gates.sf, x0, y0, z0, x1, y1, z1)
  if dir then crossings[#crossings + 1] = {f = f, k = 0, dir = dir, x = cx, y = cy, z = cz} end
  for k, g in ipairs(gates.sectors) do
    local d2, f2 = P.crossGate(g, x0, y0, z0, x1, y1, z1)
    if d2 == 1 then crossings[#crossings + 1] = {f = f2, k = k, dir = 1} end
  end
  if #crossings > 1 then table.sort(crossings, function(a, b) return a.f < b.f end) end
  for _, c in ipairs(crossings) do
    local tc = t0 + c.f * (t1 - t0)
    if c.k == 0 then
      if c.dir == 1 then onStartFinish(tc, c.x, c.y, c.z) else invalidateLap('crossed the line backwards') end
    else
      onSector(c.k, tc)
    end
  end
end

-- Gates ------------------------------------------------------------------------------------------------------
local function saveGates()
  if level then jsonWriteFile(levelFile(), P.gatesToJson(gates), true) end
end

local function onGatesChanged()
  stopRecorder()
  timer = P.newTimer(#gates.sectors)
  curTrace, delta, lastSplits, ghostPending = nil, nil, {}, false
  local oldReplay = ref and ref.replay
  loadRef()
  if ghostReady and ref and ref.hasReplay and ref.replay ~= oldReplay then
    gcmd(string.format('%s.load(%q)', VEXT, ref.replay))
  end
  ghostPark()
  maintainGhost()
  publishState()
end

local function placeGate(isSF)
  local veh = getPlayerVehicle(0)
  if not veh then return end
  local p, d = veh:getPosition(), veh:getDirectionVector()
  local g = P.makeGate(p.x, p.y, p.z, d.x, d.y, opts.halfWidth)
  if not g then return end
  if isSF then
    gates.sf, gates.layout = g, nil
    msg('Start/finish set here. Drive a full lap to set a time.', 4)
  else
    if not gates.sf then msg('Set the start/finish line first.', 3) return end
    gates.sectors[#gates.sectors + 1] = g
    gates.layout = nil
    msg('Sector ' .. #gates.sectors .. ' gate added.', 3)
  end
  saveGates()
  onGatesChanged()
end

local function listLayouts()
  local out = {}
  if not level then return out end
  for _, f in ipairs(FS:findFiles('/gameplay/missions/' .. level .. '/', 'race.race.json', -1, true, false) or {}) do
    local d = jsonReadFile(f)
    if type(d) == 'table' and type(d.classification) == 'table' and d.classification.closed then
      out[#out + 1] = {id = f, name = tostring(d.name or f:match('([^/]+)/race%.race%.json$') or f)}
    end
  end
  for _, f in ipairs(FS:findFiles('/levels/' .. level .. '/quickrace/', '*.json', 0, true, false) or {}) do
    local d = jsonReadFile(f)
    if type(d) == 'table' and d.closed and type(d.lapConfig) == 'table' then
      out[#out + 1] = {id = f, name = tostring(d.name or f) .. ' (quick race)'}
    end
  end
  return out
end

local function legacyNodes(d)
  local sfName = d.finishLineCheckpoint or d.lapConfig[1]
  local names = {sfName}
  for _, n in ipairs(d.lapConfig) do if n ~= sfName and type(n) == 'string' then names[#names + 1] = n end end
  local nodes = {}
  for _, name in ipairs(names) do
    local o = scenetree.findObject(name)
    if not o then return nil, 'checkpoint "' .. tostring(name) .. '" is not in the loaded map' end
    local p = o:getPosition()
    local nd = {pos = {p.x, p.y, p.z}, radius = getSceneWaypointRadius(o)}
    if o:getField('directionalWaypoint', 0) == '1' then
      local fwd = quat(o:getRotation()) * vec3(1, 0, 0)
      nd.normal = {fwd.x, fwd.y, fwd.z}
    end
    nodes[#nodes + 1] = nd
  end
  return nodes
end

local function useLayout(id)
  if type(id) ~= 'string' then return end
  local d = jsonReadFile(id)
  if type(d) ~= 'table' then msg('Could not read layout ' .. id) return end
  local nodes, err
  if id:match('race%.race%.json$') then nodes = P.orderRaceNodes(d) else nodes, err = legacyNodes(d) end
  local g = nodes and P.gatesFromNodes(nodes, 6)
  if not g then msg('Layout not usable: ' .. (err or 'not a closed circuit'), 5) return end
  gates = g
  gates.layout = tostring(d.name or id)
  saveGates()
  msg(string.format('Using "%s": start/finish + %d sectors.', gates.layout, #gates.sectors), 4)
  onGatesChanged()
end

-- Level / vehicle lifecycle ------------------------------------------------------------------------------------
local function loadLevel()
  despawnGhost()
  level = getCurrentLevelIdentifier()
  gates = {sectors = {}}
  if level then gates = P.gatesFromJson(jsonReadFile(levelFile())) end
  lastLap, sessionBest, px = nil, nil, nil
  onGatesChanged()
end

local function onPlayerChanged(veh)
  stopRecorder()
  playerId = veh:getID()
  veh:queueLuaCommand('extensions.load("hotlapGhost_vehicle")')
  timer = P.newTimer(#gates.sectors)
  curTrace, delta, px = nil, nil, nil
  local key = P.carKey(veh.JBeam, veh.partConfig)
  if key ~= carKey then
    carKey = key
    despawnGhost()
    lastLap, sessionBest = nil, nil
    loadRef()
  end
  publishState()
end

local function onUpdate(dtReal, dtSim)
  simTime = simTime + (dtSim or 0)
  if spawnClock then
    spawnClock = spawnClock + (dtReal or 0)
    if spawnClock > 15 then spawnClock, ghostState = nil, 'off' end -- spawn never completed: allow a retry
  end
  local veh = getPlayerVehicle(0)
  if not veh then px = nil return end
  if veh:getID() ~= playerId then onPlayerChanged(veh) end

  maintainTimer = maintainTimer + (dtReal or 0)
  if maintainTimer > 0.5 then maintainTimer = 0; maintainGhost() end

  if not gates.sf or not dtSim or dtSim <= 0 then return end
  local p = veh:getPosition()
  local x, y, z = p.x, p.y, p.z
  if px then
    local dx, dy, dz = x - px, y - py, z - pz
    if dx * dx + dy * dy + dz * dz > P.JUMP * P.JUMP then
      invalidateLap('teleport')
    else
      processCrossings(px, py, pz, x, y, z, simTime - dtSim, simTime)
    end
  end
  px, py, pz = x, y, z

  local lt
  if timer.active then
    lt = simTime - timer.start
    if curTrace and lt - traceT >= P.TRACE_DT then P.traceAppend(curTrace, x, y, z, lt); traceT = lt end
    if timer.valid and ref then delta, cursor = P.deltaAt(ref.trace, cursor, x, y, z, lt) else delta = nil end
  end

  uiTimer = uiTimer + (dtReal or 0)
  if uiTimer >= 1 / opts.uiHz then
    uiTimer = 0
    guihooks.trigger('HotlapGhostTick', {t = lt, d = delta, valid = timer.valid, sector = timer.next})
    if lt then guihooks.trigger('raceTime', {time = lt}) end
  end
end

local function onVehicleSpawned(vid, v)
  v = v or getObjectByID(vid)
  if vid == ghostId or (spawnClock and v and v:getName() == GHOST_NAME) then
    ghostId = vid
    initGhost(v)
  elseif vid == playerId then
    playerId = nil -- vehicle replaced or reloaded: its Lua restarted, re-initialise on the next update
  end
end

local function onVehicleDestroyed(vid)
  if vid == ghostId then ghostId, ghostReady, spawnClock, ghostState = nil, false, nil, 'off' end
  if vid == playerId then playerId, recOn = nil, false end
end

local function onVehicleResetted(vid)
  if vid == playerId and playerId then invalidateLap('car reset') end
end

local function onSetClusterPosRelRot(vid)
  if vid == playerId and playerId then invalidateLap('recovery/teleport') end
end

-- Called from vehicle Lua ---------------------------------------------------------------------------------------
function M.onReplaySaved(path, n, ok)
  ghostPending = false
  if ref and ref.replay == path and ok ~= false then
    ref.hasReplay = true
    if ghostReady then
      gcmd(string.format('%s.load(%q)', VEXT, path))
      if timer.active and timer.valid then ghostGo(simTime - timer.start) end
    end
  elseif ok == false then
    msg('Hotlap Ghost: could not write the lap recording.', 4)
  end
  maintainGhost()
  publishState()
end

-- Hard snap requested by the ghost when it is far off its recorded pose: teleport the whole cluster with its
-- current deformation (no physics reset) and set the recorded velocity.
function M.snapGhost(vid, x, y, z, dx, dy, dz, ux, uy, uz, vx, vy, vz)
  if vid ~= ghostId then return end
  local g = getObjectByID(vid)
  if not g then return end
  local refNode = g:getRefNodeId()
  local cur = quatFromDir(vec3(g:getDirectionVector()), vec3(g:getDirectionVectorUp()))
  local tgt = quatFromDir(vec3(dx, dy, dz), vec3(ux, uy, uz))
  local diff = cur:inversed() * tgt
  g:setClusterPosRelRot(refNode, x, y, z, diff.x, diff.y, diff.z, diff.w)
  local v = g:getVelocity()
  g:applyClusterVelocityScaleAdd(refNode, 1, vx - v.x, vy - v.y, vz - v.z)
end

-- UI / keybinding entry point -----------------------------------------------------------------------------------
function M.ui(cmd, arg)
  if cmd == 'state' then
    publishState()
  elseif cmd == 'setSF' then
    placeGate(true)
  elseif cmd == 'addSector' then
    placeGate(false)
  elseif cmd == 'clearGates' then
    gates = {sectors = {}}
    saveGates()
    msg('Gates cleared.', 3)
    onGatesChanged()
  elseif cmd == 'ghost' then
    opts.ghost = not opts.ghost
    saveOpts()
    maintainGhost()
    msg('Ghost ' .. (opts.ghost and 'on' or 'off'), 2)
  elseif cmd == 'mode' then
    opts.mode = (arg == 'A' or arg == 'B') and arg or (opts.mode == 'A' and 'B' or 'A')
    saveOpts()
    ghostPark()
    msg('Ghost mode: ' .. (opts.mode == 'A' and 'AI driver' or 'exact replay') .. ' (starts next lap)', 3)
  elseif cmd == 'record' then
    opts.record = not opts.record
    if not opts.record then stopRecorder() end
    saveOpts()
    msg('Recording ' .. (opts.record and 'on (from the next start/finish crossing)' or 'off: ghost frozen'), 3)
  elseif cmd == 'evolve' then
    opts.evolve = not opts.evolve
    saveOpts()
    msg(opts.evolve and 'Evolve on: faster laps replace the ghost' or 'Evolve off: every valid lap replaces the ghost', 4)
  elseif cmd == 'strength' then
    local v = max(0, min(1, tonumber(arg) or 0.5))
    if opts.mode == 'A' then opts.assist = v else opts.lock = v end
    saveOpts()
    gcmd(string.format('%s.setStrength(%.3f)', VEXT, v))
  elseif cmd == 'alpha' then
    opts.alpha = max(0, min(1, tonumber(arg) or opts.alpha))
    saveOpts()
    applyAlpha()
  elseif cmd == 'deleteBest' then
    local base = refBase()
    if base then
      FS:removeFile(base .. '.json')
      FS:removeFile(base .. '.replay.json')
    end
    ref = nil
    despawnGhost()
    msg('Best lap and ghost deleted for this car and track.', 3)
  elseif cmd == 'layouts' then
    publishState({layouts = listLayouts()})
    return
  elseif cmd == 'useLayout' then
    useLayout(arg)
  end
  publishState()
end

M.onUpdate = onUpdate
M.onVehicleSpawned = onVehicleSpawned
M.onVehicleDestroyed = onVehicleDestroyed
M.onVehicleResetted = onVehicleResetted
M.onSetClusterPosRelRot = onSetClusterPosRelRot
M.onClientPostStartMission = function() loadLevel() end
M.onClientEndMission = function()
  stopRecorder()
  despawnGhost()
  level, playerId = nil, nil
end
M.onExtensionLoaded = function()
  loadOpts()
  local stale = scenetree and scenetree.findObject and scenetree.findObject(GHOST_NAME) -- left over from a Lua reload
  if stale then stale:delete() end
  if getCurrentLevelIdentifier() then loadLevel() end
end
M.onExtensionUnloaded = function()
  stopRecorder()
  despawnGhost()
end

-- test hooks
M._state = function()
  return {timer = timer, gates = gates, ref = ref, ghostId = ghostId, ghostReady = ghostReady, recOn = recOn,
          delta = delta, simTime = simTime, ghostState = ghostState, playerId = playerId, carKey = carKey,
          ghostPending = ghostPending, lastLap = lastLap}
end

return M
