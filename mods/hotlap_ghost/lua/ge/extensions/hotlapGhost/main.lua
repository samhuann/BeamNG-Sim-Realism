-- Hotlap Ghost: gate timing, automatic personal bests and a render-only model following the recorded poses.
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
local GHOST_NAME = 'hotlapGhost_visual'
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
  if gates.finish then
    return 'run_' .. P.trackKey({sf = g}) .. '_' .. P.trackKey({sf = gates.finish})
  end
  return 't' .. P.hash(string.format('%d,%d,%d,%d', floor(g.x + 0.5), floor(g.y + 0.5), floor(g.nx * 100 + 0.5), floor(g.ny * 100 + 0.5)))
end

function P.sectorKey(gates)
  local parts = {}
  for _, g in ipairs(gates.sectors or {}) do parts[#parts + 1] = string.format('%d,%d', floor(g.x + 0.5), floor(g.y + 0.5)) end
  return 's' .. P.hash(table.concat(parts, ';'))
end

function P.gatesToJson(gates)
  return {v = 1, sf = gates.sf, finish = gates.finish, sectors = gates.sectors, layout = gates.layout}
end

function P.gatesFromJson(d)
  local gates = {sectors = {}}
  if type(d) ~= 'table' then return gates end
  local function mk(s) return type(s) == 'table' and P.makeGate(s.x, s.y, s.z, s.nx, s.ny, s.hw) or nil end
  gates.sf, gates.finish = mk(d.sf), mk(d.finish)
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

-- Compare the millisecond times displayed to the driver.
function P.compareTime(t, best)
  if not best then return nil end
  return (floor(t * 1000 + 0.5) - floor(best * 1000 + 0.5)) / 1000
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
local opts = {ghost = true, mode = 'B', assist = 0.5, lock = 1.0, halfWidth = 10, uiHz = 10}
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
local pendingSince, saveID = 0, 0
local result, checkpoints, nextCheck, rollingStart = nil, {}, 1, nil
local ghostState = 'off'
local uiTimer, maintainTimer = 0, 0
local status = ''
local take -- only an explicitly started recording; the old course stays usable until a save succeeds
local visual, visualGeneration, loadedRef, poseDoc, playingDoc = nil, 0, nil, nil, nil
local playStart, poseIndex, startOffset = nil, 1, nil
local captureError, visualFallback, ghostFinishAt
local PHYSICAL_NAME = 'hotlapGhost_rival'
local mainDriver = {id = 'main', name = 'Main'}
local drivers, driver, nextDriver = {mainDriver}, mainDriver, nil
local rosterFile = ROOT .. 'drivers/roster.json'

local function findDriver(id)
  for _, entry in ipairs(drivers) do
    if entry.id == id then return entry end
  end
end

local function driverName(value)
  if type(value) ~= 'string' or value:find('%c') then return end
  local name = value:match('^%s*(.-)%s*$')
  if name ~= '' and #name <= 96 then return name end
end

local function loadDrivers()
  drivers, driver, nextDriver = {mainDriver}, mainDriver, nil
  local d = jsonReadFile(rosterFile)
  if type(d) ~= 'table' or type(d.drivers) ~= 'table' then return end
  for _, entry in ipairs(d.drivers) do
    if type(entry) == 'table' and type(entry.id) == 'string' and entry.id:match('^%x+$')
       and #entry.id == 32 and driverName(entry.name) and not findDriver(entry.id) then
      drivers[#drivers + 1] = {id = entry.id, name = driverName(entry.name)}
    end
  end
  driver = findDriver(d.active) or mainDriver
end

local function saveDrivers(active)
  FS:directoryCreate(ROOT .. 'drivers', true)
  return jsonWriteFile(rosterFile, {v = 1, drivers = drivers, active = active.id}, true, nil, true)
end

local function driverRoot(owner)
  owner = owner or driver
  return owner == mainDriver and ROOT or ROOT .. 'drivers/' .. owner.id .. '/'
end

local function msg(txt, ttl) ui_message(txt, ttl or 4, 'hotlapGhost') end
local function vcmd(vid, s)
  local o = vid and getObjectByID(vid)
  if o then o:queueLuaCommand(s) end
  return o ~= nil
end
local function pcmd(s) return vcmd(playerId, s) end

local function gcmd(s) if ghostReady and not visual then return vcmd(ghostId, s) end end
local function strength() return opts.mode == 'A' and opts.assist or opts.lock end

local function levelFile(owner) return driverRoot(owner) .. level .. '.json' end
local function refBase(course, owner)
  local tk = P.trackKey(course or gates)
  if not (level and tk and carKey) then return nil end
  return driverRoot(owner) .. level .. '/' .. tk .. '_' .. carKey
end

local function replayPath(base, slot)
  if slot == 1 or slot == 2 then return base .. '.take' .. slot .. '.replay.json' end
  return base .. '.replay.json'
end

local function buildState(extra)
  local s = {
    level = level, car = carKey, sf = gates.sf ~= nil, sectors = #gates.sectors, layout = gates.layout,
    result = result, opts = opts, best = ref and ref.lapTime, last = lastLap, sessionBest = sessionBest, splits = lastSplits,
    running = timer.active, valid = timer.valid, reason = timer.reason, ghost = ghostState, msg = status,
    taking = take ~= nil and not take.path, saving = take ~= nil and take.path ~= nil,
    pointToPoint = gates.finish ~= nil, recordingLap = recOn, player = playerId ~= nil,
    hasReplay = ref and ref.hasReplay or false,
    drivers = drivers, driver = driver.id, nextDriver = nextDriver and nextDriver.id,
    rivalDriver = ref and ref.hasReplay and ref.driver or nil,
    ownReplay = ref and ref.hasReplay and ref.driver == driver.id or false,
    savingBest = not not ghostPending,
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
end

-- A manually recorded loop can finish a few metres beyond its start. Intermediate
-- points distinguish returning from a full drive from merely rolling over both lines.
local function routeChecks(trace)
  local checks, i = {}, 2
  local count = max(1, min(16, floor(trace.len / 150)))
  for k = 1, count do
    local distance = trace.len * k / (count + 1)
    while i < trace.n and trace.s[i] < distance do i = i + 1 end
    local a, b = (i-2)*4, (i-1)*4
    if a >= 0 then
      local f = (distance - trace.s[i-1]) / max(0.0001, trace.s[i] - trace.s[i-1])
      checks[#checks+1] = vec3(trace.d[a+1],trace.d[a+2],trace.d[a+3]) +
        (vec3(trace.d[b+1],trace.d[b+2],trace.d[b+3]) - vec3(trace.d[a+1],trace.d[a+2],trace.d[a+3])) * f
    end
  end
  checks.radius = min(35, max(0.3, trace.len / (count + 1) * 0.35))
  return checks
end

local function readRef(owner)
  local base = refBase(nil, owner)
  if not base then return end
  local d = jsonReadFile(base .. '.json')
  if type(d) == 'table' and tonumber(d.lapTime) and type(d.trace) == 'table' then
    local path = replayPath(base, d.takeSlot)
    return {lapTime = tonumber(d.lapTime), splits = d.splits or {}, sectorKey = d.sectorKey, trace = P.prepTrace(d.trace),
            replay = path, hasReplay = FS:fileExists(path) and true or false, slot = d.takeSlot, driver = owner.id}
  end
end

local function loadRef()
  cursor, delta, checkpoints = 1, nil, {}
  ref = readRef(driver)
  if driver ~= mainDriver and not (ref and ref.hasReplay) then
    local original = readRef(mainDriver)
    if original and original.hasReplay then ref = original end
  end
  if ref and gates.finish then checkpoints = routeChecks(ref.trace) end
end
M.getRef = function() return ref end

local function refSplits()
  if ref and ref.sectorKey == P.sectorKey(gates) then return ref.splits end
end

-- Ghost vehicle ------------------------------------------------------------------------------------------------
local function despawnGhost()
  visualGeneration = visualGeneration + 1
  local rival = ghostId and not visual and getObjectByID(ghostId)
  if rival and rival:getName() == PHYSICAL_NAME then rival:delete() end
  if visual then visual:delete() end
  ghostFinishAt, visualFallback = nil, nil
  visual, ghostId, ghostReady, spawnClock = nil, nil, false, nil
  loadedRef, poseDoc, playingDoc, playStart, captureError = nil, nil, nil, nil, nil
  ghostState = 'off'
end

local function loadPose()
  if ref == loadedRef then return poseDoc end
  loadedRef, poseDoc = ref, nil
  if not (ref and ref.hasReplay) then return end
  local doc = jsonReadFile(ref.replay)
  if doc and doc.stride and doc.stride >= 10 and type(doc.d) == 'table' and #doc.d >= 2*doc.stride then
    poseDoc = doc
  end
  return poseDoc
end

local function placePose(doc, elapsed)
  if not (visual and doc) then return end
  local d, stride = doc.d, doc.stride
  local n = floor(#d/stride)
  local i = min(poseIndex, n-1)
  if elapsed < d[(i-1)*stride+1] then i=1 end
  while i<n-1 and d[i*stride+1] < elapsed do i=i+1 end
  poseIndex=i
  local a,b=(i-1)*stride,i*stride
  local f=max(0,min(1,(elapsed-d[a+1])/max(1e-9,d[b+1]-d[a+1])))
  local function xyz(k)
    local x,y,z=d[a+k],d[a+k+1],d[a+k+2]
    return vec3(x+(d[b+k]-x)*f,y+(d[b+k+1]-y)*f,z+(d[b+k+2]-z)*f)
  end
  local pos=xyz(2)
  if startOffset then
    local u=min(1,(pos-vec3(d[2],d[3],d[4])):length()/50)
    pos=pos+startOffset*(1-u*u*(3-2*u))
    if u>=1 then startOffset=nil end
  end
  local r=quatFromDir(xyz(5),xyz(8))
  visual:setPosRot(pos.x,pos.y,pos.z,r.x,r.y,r.z,r.w)
end

local function gridOffset(doc)
  local car=getPlayerVehicle(0)
  local d=doc.d
  local right=vec3(d[5],d[6],d[7]):cross(vec3(d[8],d[9],d[10])):normalized()
  local side=car and (car:getPosition()-vec3(d[2],d[3],d[4])):dot(right)>0.5 and -1 or 1
  return right*(side*((car and car:getInitialWidth() or 2)+1.2))
end

local function ghostGo(elapsed)
  if not ghostReady then return end
  if not visual then
    if ref and ref.hasReplay then
      gcmd(string.format('%s.go(%.6f, %q, %.3f)', VEXT, elapsed, opts.mode, strength()))
      ghostState, ghostFinishAt = 'driving', simTime - elapsed + ref.lapTime
    end
    return
  end
  local doc=loadPose()
  if not doc then ghostState='no replay';return end
  playingDoc, playStart, poseIndex, startOffset = doc, simTime-elapsed, 1, gridOffset(doc)
  placePose(doc,elapsed)
  ghostState='driving'
end

local function ghostPark()
  playStart, playingDoc, ghostFinishAt = nil, nil, nil
  if not ghostReady then return end
  if not visual then
    gcmd(VEXT .. '.park()')
    ghostState = 'waiting'
    return
  end
  local doc=loadPose()
  if not doc then despawnGhost();return end
  poseIndex,startOffset=1,gridOffset(doc)
  placePose(doc,0)
  ghostState='waiting'
end

local function spawnVisual()
  local car=getPlayerVehicle(0)
  if not car or captureError then return end
  local gen, id = visualGeneration, car:getID()
  spawnClock, ghostState = 0, 'loading'
  local function wanted() return gen==visualGeneration and playerId==id and opts.ghost end
  extensions.hotlapGhost_visual.capture(car,wanted,function(obj,err)
    spawnClock=nil
    if not obj then
      captureError,ghostState=true,'unavailable'
      log('E',logTag,'Replay model: '..tostring(err))
      msg('Could not display the replay car. Your timed attempts still count.',4)
      return
    end
    visual,ghostId,ghostReady=obj,obj:getID(),true
    if timer.active and timer.valid then ghostGo(simTime-timer.start) else ghostPark() end
    publishState()
  end)
end

local function initGhost(v)
  v.playerUsable = false
  ghostReady, spawnClock = true, nil
  v:setMeshAlpha(1, '')
  v:queueLuaCommand(VEXT .. '.initGhost()')
  if ref and ref.hasReplay then v:queueLuaCommand(string.format('%s.load(%q)', VEXT, ref.replay)) end
  if timer.active and timer.valid then ghostGo(simTime - timer.start) else ghostPark() end
  publishState()
end

local function gridPosition(car, pos, dir, up)
  local right = dir:cross(up):normalized()
  local player = getPlayerVehicle(0)
  local side = player and (player:getPosition() - pos):dot(right) > 0.5 and -1 or 1
  return pos + right * (side * (car:getInitialWidth() + 1.2))
end

local function spawnGhost()
  if opts.mode == 'V' or visualFallback then return spawnVisual() end
  local p = getPlayerVehicle(0)
  if not (p and gates.sf and ref and ref.trace and ref.trace.n >= 2) then return end
  local tr, sf = ref.trace.d, gates.sf
  local dir, up = vec3(sf.nx, sf.ny, 0), vec3(0, 0, 1)
  local pos = gridPosition(p, vec3(tr[1], tr[2], tr[3]), dir, up)
  local paint = p:getMetallicPaintData() or {}
  local opt = {
    config = p.partConfig, autoEnterVehicle = false, vehicleName = PHYSICAL_NAME,
    pos = pos, rot = quatFromDir(dir, up), removeTraffic = false,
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
    visualFallback = true
    msg('Live car unavailable. Showing your recorded model.')
    spawnVisual()
  end
end

local function wantGhost() return opts.ghost and ref and ref.hasReplay and playerId ~= nil end

local function maintainGhost()
  if ghostPending and simTime - pendingSince > 15 then
    M.onReplaySaved(ghostPending.path, 0, false, ghostPending.id)
  end
  if wantGhost() then
    if not take and not ghostId and not spawnClock then spawnGhost() end
  elseif ghostId or spawnClock or captureError then
    despawnGhost()
  end
  if not ghostId and not spawnClock and not captureError then ghostState = opts.ghost and (ref and 'no replay' or 'no best lap') or 'off' end
end

-- Lap flow -----------------------------------------------------------------------------------------------------
local function stopRecorder()
  if recOn then pcmd(VEXT .. '.recStop()') end
  recOn = false
end

local function cancelTake(reason)
  if not take then return end
  pcmd(VEXT .. '.recStop()')
  take = nil
  status = reason
  publishState()
end

local function invalidateLap(reason)
  if take and not take.path then cancelTake('Recording canceled: ' .. reason .. '. Start a new recording when ready.') end
  rollingStart = nil
  local changed = P.timerInvalidate(timer, reason)
  stopRecorder()
  curTrace, delta = nil, nil
  ghostPark() -- reset sync: the ghost waits at the line until your next start/finish crossing
  if changed then
    result = nil
    status = 'Lap invalid: ' .. reason
    msg('Lap invalid: ' .. reason, 3)
    publishState()
  end
end
M.invalidateLap = invalidateLap

local function startAttempt(tc, x, y, z, continuing)
  curTrace, traceT, cursor, delta, lastSplits = {}, 0, 1, nil, {}
  nextCheck, rollingStart = 1, nil
  P.traceAppend(curTrace, x, y, z, 0)
  if not continuing then pcmd(string.format('%s.recArm(%.6f)', VEXT, simTime - tc)) end
  recOn = true
  if not ghostPending then ghostGo(simTime - tc) end
end

local function finishAttempt(res, x, y, z, keepFrom)
  if curTrace then P.traceAppend(curTrace, x, y, z, res.lapTime) end
  local best = ref and ref.hasReplay and ref.lapTime or nil
  local ownBest = best and ref.driver == driver.id
  local diff = P.compareTime(res.lapTime, best)
  lastLap = res.lapTime
  sessionBest = min(sessionBest or lastLap, lastLap)
  local outcome = not diff and 'first' or diff < 0 and 'win' or diff > 0 and 'loss' or 'tie'
  result = {outcome = outcome, time = lastLap, previous = best, margin = diff,
            driver = driver.id, rivalDriver = best and ref.driver, firstPersonal = not ownBest}
  local label = outcome == 'first' and 'First benchmark' or outcome == 'win' and 'You beat your rival'
    or outcome == 'loss' and 'Rival beat your time' or 'Tied your rival'
  if diff and diff ~= 0 then label = string.format('%s by %.3f s', label, abs(diff)) end
  status = label
  msg(label, 6)
  local cut = string.format('%s.recLap(%.9f', VEXT, lastLap)
  local base = refBase()
  if recOn and curTrace and base and (not ownBest or diff < 0) and not ghostPending then
    local slot = ownBest and ref.slot == 1 and 2 or 1
    local path = replayPath(base, slot)
    saveID = saveID + 1
    result.save = 'saving'
    ghostPending = {id = saveID, driver = driver.id, path = path, base = base, slot = slot, time = lastLap, result = result,
                    splits = res.splits, trace = curTrace, sectorKey = P.sectorKey(gates)}
    pendingSince = simTime
    pcmd(string.format('%s,%q,%d,%.9f)', cut, path, saveID, keepFrom or lastLap))
  elseif recOn then
    pcmd(string.format('%s,nil,nil,%.9f)', cut, keepFrom or lastLap))
  end
  local ev = {lapTime = lastLap, valid = true, best = best, diff = diff, splits = res.splits,
              driver = driver.id, rivalDriver = result.rivalDriver}
  guihooks.trigger('HotlapGhostLap', ev)
  if diff then guihooks.trigger('RaceTimeComparison', {timeOut = 5000, time = diff}) end
  extensions.hook('onHotlapGhostLap', ev)
end

local function onStartFinish(tc, cx, cy, cz)
  local res = P.timerCrossSF(timer, tc)
  if res then
    if res.valid then
      finishAttempt(res, cx, cy, cz)
    else
      if recOn then pcmd(string.format('%s.recLap(%.9f)', VEXT, res.lapTime)) end
      status = 'Lap not counted: ' .. tostring(res.reason)
      msg(status, 3)
      result = nil
      local ev = {lapTime = res.lapTime, valid = false, reason = res.reason}
      guihooks.trigger('HotlapGhostLap', ev)
      extensions.hook('onHotlapGhostLap', ev)
    end
  end
  startAttempt(tc, cx, cy, cz, recOn)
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
  if gates.finish then
    if not (ref and ref.hasReplay) then return end
    local startDir, sf, sx, sy, sz = P.crossGate(gates.sf, x0,y0,z0,x1,y1,z1)
    local finishDir, ff, fx, fy, fz = P.crossGate(gates.finish, x0,y0,z0,x1,y1,z1)
    local function start()
      local tc = t0 + sf * (t1-t0)
      if timer.active and timer.valid then
        local a,b = gates.sf,gates.finish
        if nextCheck > #checkpoints and (a.x-b.x)^2+(a.y-b.y)^2+(a.z-b.z)^2 < 25^2
           and a.nx*b.nx + a.ny*b.ny > 0.7 then rollingStart = {tc,sx,sy,sz} end
        return
      end
      timer = P.newTimer(0)
      P.timerCrossSF(timer, tc)
      startAttempt(tc, sx, sy, sz, false)
      publishState()
    end
    if startDir == 1 and (finishDir ~= 1 or sf < ff) then start() end
    if timer.active and timer.valid then
      local a = vec3(x0,y0,z0)
      local ab = vec3(x1,y1,z1) - a
      local len2 = max(1e-12, ab:dot(ab))
      while checkpoints[nextCheck] do
        local ac = checkpoints[nextCheck] - a
        local u = min(1, max(0, ac:dot(ab)/len2))
        if (ac-ab*u):length() > checkpoints.radius then break end
        nextCheck = nextCheck + 1
      end
      if finishDir == 1 and nextCheck > #checkpoints then
        local tc = t0 + ff * (t1-t0)
        local nextStart = rollingStart and tc - rollingStart[1] < 5 and rollingStart
        finishAttempt({lapTime = tc - timer.start, splits = {}}, fx,fy,fz, nextStart and nextStart[1] - timer.start)
        timer.active = false
        if nextStart then
          P.timerCrossSF(timer, nextStart[1])
          startAttempt(nextStart[1],nextStart[2],nextStart[3],nextStart[4],true)
        else
          stopRecorder()
        end
        publishState()
      end
    end
    if startDir == 1 and finishDir == 1 and sf >= ff then start() end
    return
  end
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
  if level then jsonWriteFile(levelFile(), P.gatesToJson(gates), true, nil, true) end
end

local function onGatesChanged()
  cancelTake('')
  result, rollingStart, ghostPending = nil, nil, false
  stopRecorder()
  timer = P.newTimer(#gates.sectors)
  curTrace, delta, lastSplits, ghostPending = nil, nil, {}, false
  loadRef()
  if ghostReady and not visual and ref and ref.hasReplay then gcmd(string.format('%s.load(%q)', VEXT, ref.replay)) end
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
    gates.sf, gates.finish, gates.layout = g, nil, nil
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

local function gateAtCar(veh)
  local p, d = veh:getPosition(), veh:getDirectionVector()
  return P.makeGate(p.x, p.y, p.z, d.x, d.y, opts.halfWidth)
end

local function startTake()
  if take or not level then return end
  local veh = getPlayerVehicle(0)
  if not veh or veh:getID() ~= playerId then return end
  local gate = gateAtCar(veh)
  if not gate then return end
  if ghostPending then return end
  stopRecorder()
  result = nil
  timer, curTrace, delta = P.newTimer(#gates.sectors), nil, nil
  ghostPark()
  take = {sf = gate, trace = {}, started = simTime, sampled = 0, driver = driver.id}
  P.traceAppend(take.trace, gate.x, gate.y, gate.z, 0)
  px, py, pz = gate.x, gate.y, gate.z
  pcmd(VEXT .. '.recArm(0)')
  status = ''
end

local function finishTake()
  if not take or take.path then return end
  local veh = getPlayerVehicle(0)
  if not veh or veh:getID() ~= playerId then cancelTake('Vehicle changed. Start a new recording.') return end
  local finish = gateAtCar(veh)
  if not finish then return end
  local elapsed = simTime - take.started
  P.traceAppend(take.trace, finish.x, finish.y, finish.z, elapsed)
  local trace = P.prepTrace(take.trace)
  if elapsed < 0.1 or trace.n < 3 or trace.len < 1 then
    status = 'Drive at least one meter before saving.'
    return
  end
  take.course = {sf = take.sf, finish = finish, sectors = {}}
  take.base = refBase(take.course)
  local old = jsonReadFile(take.base .. '.json')
  take.slot = old and old.takeSlot == 1 and 2 or 1
  take.path, take.duration, take.saveTime = replayPath(take.base, take.slot), elapsed, simTime
  saveID = saveID + 1
  take.id = saveID
  pcmd(string.format('%s.recLap(%.6f, %q, %d)', VEXT, elapsed, take.path, take.id))
  pcmd(VEXT .. '.recStop()')
  status = ''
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
local function loadDriverCourse()
  gates = {sectors = {}}
  if level then
    FS:directoryCreate(driverRoot() .. level, true)
    local course = jsonReadFile(levelFile())
    if not course and driver ~= mainDriver then course = jsonReadFile(levelFile(mainDriver)) end
    gates = P.gatesFromJson(course)
  end
  lastLap, sessionBest, px, status = nil, nil, nil, ''
  onGatesChanged()
end

local function loadLevel()
  despawnGhost()
  level = getCurrentLevelIdentifier()
  loadDriverCourse()
end

local function selectDriver(entry)
  if not entry then return end
  nextDriver = nil
  if entry == driver then publishState() return end
  if ghostPending or (take and take.path) then
    nextDriver = entry
    publishState()
    return
  end
  if not saveDrivers(entry) then publishState({driverError = 'Could not save the driver change.'}) return end
  driver = entry
  loadDriverCourse()
end

local function addDriver(value)
  local name = driverName(value)
  if not name then publishState({driverError = 'Enter a short driver name.'}) return end
  for _, entry in ipairs(drivers) do
    if entry.name:lower() == name:lower() then
      publishState({driverError = 'That driver is already on the list.'})
      return
    end
  end
  local id = Engine.generateUUID():lower():gsub('[{}%-]', '')
  drivers[#drivers + 1] = {id = id, name = name}
  if not saveDrivers(driver) then
    drivers[#drivers] = nil
    publishState({driverError = 'Could not save the new driver.'})
    return
  end
  publishState({driverAdded = id})
end

local function onPlayerChanged(veh)
  cancelTake('Vehicle changed. Start a new recording.')
  result, rollingStart, ghostPending = nil, nil, false
  stopRecorder()
  playerId = veh:getID()
  veh:queueLuaCommand('extensions.load("hotlapGhost_vehicle")')
  timer = P.newTimer(#gates.sectors)
  curTrace, delta, px = nil, nil, nil
  local key = P.carKey(veh.JBeam, veh.partConfig)
  if key ~= carKey or spawnClock or captureError then
    carKey = key
    despawnGhost()
    lastLap, sessionBest = nil, nil
    loadRef()
  end
  publishState()
end

local function onUpdate(dtReal, dtSim)
  if nextDriver and not ghostPending and not (take and take.path) then selectDriver(nextDriver) end
  simTime = simTime + (dtSim or 0)
  local veh = getPlayerVehicle(0)
  if not veh then px = nil return end
  if veh:getID() ~= playerId then onPlayerChanged(veh) end

  maintainTimer = maintainTimer + (dtReal or 0)
  if maintainTimer > 0.5 then maintainTimer = 0; maintainGhost() end

  if spawnClock and opts.mode ~= 'V' and not visualFallback then
    spawnClock = spawnClock + (dtReal or 0)
    if spawnClock > 15 then
      despawnGhost()
      visualFallback = true
      spawnVisual()
    end
  end
  if ghostFinishAt and simTime >= ghostFinishAt then
    ghostFinishAt, ghostState = nil, 'finished'
    gcmd(VEXT .. '.finish()')
    publishState()
  end
  if playStart and playingDoc then
    local elapsed = simTime-playStart
    placePose(playingDoc,elapsed)
    if elapsed >= playingDoc.lapTime then
      playStart, playingDoc, ghostState = nil, nil, 'finished'
      publishState()
    end
  end
  if take then
    if take.path then
      if simTime - take.saveTime > 15 then cancelTake('Save timed out. Your previous ghost is still available.') end
      return
    end
    if not dtSim or dtSim <= 0 then return end
    local p = veh:getPosition()
    if px and (p.x - px)^2 + (p.y - py)^2 + (p.z - pz)^2 > P.JUMP^2 then
      cancelTake('Recording canceled after a teleport. Press Start recording to try again.')
      px = nil
      return
    end
    px, py, pz = p.x, p.y, p.z
    local elapsed = simTime - take.started
    if elapsed - take.sampled >= P.TRACE_DT then
      P.traceAppend(take.trace, px, py, pz, elapsed)
      take.sampled = elapsed
    end
    uiTimer = uiTimer + (dtReal or 0)
    if uiTimer >= 1 / opts.uiHz then
      uiTimer = 0
      guihooks.trigger('HotlapGhostTick', {t = elapsed, valid = true})
    end
    return
  end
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

-- Hand off a live course while its player-side recorder keeps collecting original samples.
function M.resumeRace(s)
  local player = getPlayerVehicle(0)
  if not player or type(s) ~= 'table' or s.playerId ~= player:getID()
     or s.level ~= getCurrentLevelIdentifier() or (s.driver or 'main') ~= driver.id or not s.timer or not s.gates then return false end
  loadOpts()
  level, gates, timer, ref = s.level, s.gates, s.timer, s.ref
  if ref and not ref.driver then ref.driver = 'main' end
  lastLap, sessionBest, lastSplits = s.lastLap, s.sessionBest, s.lastSplits
  simTime, px, py, pz, playerId, carKey = s.simTime, s.px, s.py, s.pz, s.playerId, s.carKey
  recOn, curTrace, traceT, cursor, delta = s.recOn, s.curTrace, s.traceT, s.cursor, s.delta
  ghostPending, pendingSince, saveID = s.ghostPending, s.pendingSince, s.saveID
  result, checkpoints, nextCheck, rollingStart, status, take = s.result, s.checkpoints, s.nextCheck, s.rollingStart, s.status, s.take
  -- A live extension refresh can keep the same rival and the same in-progress playback.
  if s.keepGhost then
    ghostId, ghostReady, spawnClock, ghostState = s.ghostId, s.ghostReady, s.spawnClock, s.ghostState
    visual, visualGeneration, loadedRef, poseDoc, playingDoc = s.visual, s.visualGeneration, s.loadedRef, s.poseDoc, s.playingDoc
    playStart, poseIndex, startOffset = s.playStart, s.poseIndex, s.startOffset
    captureError, visualFallback, ghostFinishAt = s.captureError, s.visualFallback, s.ghostFinishAt
  end
  maintainGhost()
  publishState()
  return true
end

-- When the installed renderer changes during a rolling race, the previous timer finishes the
-- lap. Resume at that same crossing so the next full lap is timed as usual.
function M.resumeAtLine(elapsed)
  local car=getPlayerVehicle(0)
  if not car or not elapsed or elapsed < 0 or elapsed > 1 then return end
  onUpdate(0,0)
  if not gates.sf or not ref then return end
  local p=car:getPosition()
  local start=simTime-elapsed
  timer=P.newTimer(#gates.sectors)
  P.timerCrossSF(timer,start)
  startAttempt(start,p.x,p.y,p.z,false)
  publishState()
end

local function onVehicleSpawned(vid, v)
  v = v or getObjectByID(vid)
  if v and (vid == ghostId or spawnClock and v:getName() == PHYSICAL_NAME) then
    ghostId = vid
    initGhost(v)
  elseif vid == playerId then
    playerId = nil -- vehicle replaced or reloaded: its Lua restarted, re-initialise on the next update
  end
end

local function onVehicleDestroyed(vid)
  if vid == ghostId then ghostId, ghostReady, spawnClock, ghostState = nil, false, nil, 'off' end
  if vid == playerId then cancelTake('Vehicle removed. Start a new recording.'); playerId, recOn = nil, false end
end

local function onVehicleResetted(vid)
  if vid == playerId and playerId then invalidateLap('car reset') end
end

local function onSetClusterPosRelRot(vid)
  if vid == playerId and playerId then invalidateLap('recovery/teleport') end
end

-- Called from vehicle Lua ---------------------------------------------------------------------------------------
function M.onReplaySaved(path, n, ok, id)
  if take and take.path and take.path == path and take.id == id and (take.driver or 'main') == driver.id then
    local done = take
    take = nil
    local saved = ok == true and n >= 2 and jsonWriteFile(done.base .. '.json',
      {v = 1, lapTime = done.duration, splits = {}, sectorKey = P.sectorKey(done.course),
       trace = done.trace, car = carKey, level = level, takeSlot = done.slot, date = os.time()}, false, nil, true)
    if saved then saved = jsonWriteFile(levelFile(), P.gatesToJson(done.course), true, nil, true) end
    if saved then
      gates, lastLap, sessionBest = done.course, nil, nil
      opts.ghost = true
      saveOpts()
      status = ''
      px = nil
      onGatesChanged()
      msg('Ghost saved. Cross START in the recorded direction to race.', 4)
    else
      status = 'Could not save this recording. Check free disk space and try again.'
      publishState()
    end
    return
  end
  local done = ghostPending
  if not done or done.id ~= id or done.path ~= path or done.base ~= refBase() or (done.driver or 'main') ~= driver.id then return end
  ghostPending = false
  local saved = ok and n >= 2
  if saved and driver ~= mainDriver and not FS:fileExists(levelFile()) then
    -- Keep this driver's course available even if Main later records a different route.
    saved = jsonWriteFile(levelFile(), P.gatesToJson(gates), true, nil, true)
  end
  saved = saved and jsonWriteFile(done.base .. '.json',
    {v = 1, lapTime = done.time, splits = done.splits, sectorKey = done.sectorKey, trace = done.trace,
     car = carKey, level = level, takeSlot = done.slot, date = os.time()}, false, nil, true)
  done.result.save = saved and 'saved' or 'failed'
  if saved then
    loadRef()
    if ghostReady and not visual then gcmd(string.format('%s.load(%q)', VEXT, ref.replay)) end
    msg((done.result.firstPersonal or done.result.outcome == 'first') and (driver.name .. '’s first rival saved. Race this run next.')
      or string.format('New rival saved! You won by %.3f s.', abs(done.result.margin)), 6)
  else
    msg('Replay save failed. Your previous rival is still available.', 6)
  end
  if timer.active and timer.valid and recOn then ghostGo(simTime - timer.start) end
  maintainGhost()
  publishState()
end

-- Recover the unoccupied rival after a sustained spin or departure from the recorded line.
function M.recoverRival(vid, x,y,z, dx,dy,dz, ux,uy,uz, vx,vy,vz)
  if vid ~= ghostId or visual or ghostState ~= 'driving' then return end
  local car = getObjectByID(vid)
  if not car or car == getPlayerVehicle(0) then return end
  local node = car:getRefNodeId()
  local current = quatFromDir(car:getDirectionVector(), car:getDirectionVectorUp())
  local target = quatFromDir(vec3(dx,dy,dz), vec3(ux,uy,uz))
  local rot = current:inversed() * target
  car:setClusterPosRelRot(node, x,y,z, rot.x,rot.y,rot.z,rot.w)
  car:applyClusterVelocityScaleAdd(node, 0, vx,vy,vz)
end

-- BeamNG checks terrain and scenery when placing the rival on the grid.
function M.placeRival(vid, request, launch, x,y,z, dx,dy,dz, ux,uy,uz, vx,vy,vz)
  local car = vid == ghostId and getObjectByID(vid)
  if not car then return end
  local dir, up = vec3(dx,dy,dz), vec3(ux,uy,uz)
  local pos = gridPosition(car, vec3(x,y,z), dir, up)
  spawn.safeTeleport(car, pos, quatFromDir(dir, up), false, nil, false)
  if launch then
    car:applyClusterVelocityScaleAdd(car:getRefNodeId(), 0, vx,vy,vz)
    car:queueLuaCommand(string.format('%s.onGrid(%d)', VEXT, request))
  end
end

-- UI / keybinding entry point -----------------------------------------------------------------------------------
function M.ui(cmd, arg)
  if cmd == 'state' then
    publishState()
  elseif cmd == 'addDriver' then
    addDriver(arg)
    return
  elseif cmd == 'selectDriver' then
    selectDriver(findDriver(arg))
    return
  elseif cmd == 'recordStatus' then
    msg(take and 'Recording a new route' or recOn and 'Recording this attempt automatically'
      or ref and ref.hasReplay and 'Cross START to race your saved best' or 'Record a route to set your first benchmark', 4)
  elseif cmd == 'result' then
    if not result then msg('Complete a timed run to see the result.', 3)
    elseif result.outcome == 'first' then msg('First benchmark: ' .. P.fmt(result.time), 4)
    else
      local label = result.outcome == 'tie' and 'Tied' or result.outcome == 'win' and 'You won' or 'Rival won'
      local saved = result.save == 'saved' and ' Â· New rival saved' or result.save == 'failed' and ' Â· Save failed' or ''
      msg(string.format('%s Â· %.3f s%s', label, abs(result.margin), saved), 5)
    end
  elseif cmd == 'startRecording' then
    startTake()
  elseif cmd == 'stopRecording' then
    finishTake()
  elseif take then
    return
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
    local newMode = arg or (opts.mode == 'B' and 'A' or 'B')
    if newMode == 'A' or newMode == 'B' or newMode == 'V' then
      if (opts.mode == 'V') ~= (newMode == 'V') or visualFallback then despawnGhost() end
      opts.mode = newMode
      saveOpts()
      maintainGhost()
    end
  elseif cmd == 'strength' then
    local key = opts.mode == 'A' and 'assist' or 'lock'
    opts[key] = max(0, min(1, tonumber(arg) or opts[key]))
    gcmd(string.format('%s.setStrength(%.3f)', VEXT, opts[key]))
    saveOpts()
  elseif cmd == 'deleteBest' then
    if ghostPending or not ref or ref.driver ~= driver.id then return end
    stopRecorder()
    ghostPending, result, rollingStart = false, nil, nil
    timer, curTrace = P.newTimer(#gates.sectors), nil
    local base = refBase()
    if base then
      FS:removeFile(base .. '.json')
      FS:removeFile(base .. '.replay.json')
      for slot = 1, 2 do FS:removeFile(replayPath(base, slot)) end
    end
    despawnGhost()
    loadRef()
    maintainGhost()
    msg(driver.name .. '’s best was deleted for this car and track.', 3)
  elseif cmd == 'layouts' then
    publishState({layouts = listLayouts()})
    return
  elseif cmd == 'useLayout' then
    useLayout(arg)
  end
  publishState()
end

local function drawGate(g, label, color)
  if not g then return end
  local center = vec3(g.x, g.y, g.z + 0.4)
  local side = vec3(-g.ny * g.hw, g.nx * g.hw, 0)
  local up = vec3(0, 0, 2.8)
  debugDrawer:drawLine(center - side, center + side, color)
  debugDrawer:drawLine(center - side, center - side + up, color)
  debugDrawer:drawLine(center + side, center + side + up, color)
  local tip = center + vec3(g.nx * 4, g.ny * 4, 0)
  debugDrawer:drawLine(center, tip, color)
  debugDrawer:drawLine(tip, tip - vec3(g.nx + g.ny, g.ny - g.nx, 0), color)
  debugDrawer:drawLine(tip, tip - vec3(g.nx - g.ny, g.ny + g.nx, 0), color)
  debugDrawer:drawTextAdvanced(center + up, String(label), color, true, false, ColorI(0,0,0,160))
end

M.onPreRender = function()
  if not playerId then return end
  if take then
    drawGate(take.sf, 'RECORDING START', ColorF(0.2,0.9,1,1))
  elseif gates.finish and timer.active and timer.valid then
    drawGate(gates.finish, 'FINISH', ColorF(1,0.8,0.2,1))
  else
    drawGate(gates.sf, gates.finish and 'START' or 'START / FINISH', ColorF(0.2,0.9,1,1))
  end
end
M.onUpdate = onUpdate
M.onVehicleSpawned = onVehicleSpawned
M.onVehicleDestroyed = onVehicleDestroyed
M.onVehicleResetted = onVehicleResetted
M.onSetClusterPosRelRot = onSetClusterPosRelRot
M.onClientPostStartMission = function() loadLevel() end
M.onClientEndMission = function()
  cancelTake('')
  result, rollingStart, ghostPending = nil, nil, false
  stopRecorder()
  despawnGhost()
  level, playerId = nil, nil
end
M.onExtensionLoaded = function()
  loadOpts()
  loadDrivers()
  local stale = scenetree and scenetree.findObject and scenetree.findObject(GHOST_NAME) -- left over from a Lua reload
  if stale then stale:delete() end
  local physical = scenetree and scenetree.findObject and scenetree.findObject(PHYSICAL_NAME)
  if physical and physical ~= getPlayerVehicle(0) then physical:delete() end
  if getCurrentLevelIdentifier() then loadLevel() end
end
M.onExtensionUnloaded = function()
  cancelTake('')
  result, rollingStart, ghostPending = nil, nil, false
  stopRecorder()
  despawnGhost()
end

-- test hooks
M._state = function()
  return {timer = timer, gates = gates, ref = ref, ghostId = ghostId, ghostReady = ghostReady, recOn = recOn,
          delta = delta, simTime = simTime, ghostState = ghostState, playerId = playerId, carKey = carKey,
          ghostPending = ghostPending, lastLap = lastLap, driver = driver.id}
end

return M
