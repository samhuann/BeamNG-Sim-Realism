-- strictShifting: bad manual shifting hurts the way it does in a real car, and every shift gets a grade.
-- BeamNG.drive 0.40.6 vehicle extension in lua/vehicle/extensions/auto/, so it loads for every vehicle; it unloads
-- itself unless the car has an H-pattern manualGearbox behind a frictionClutch (same test as manualRealism).
-- Extension (global) name "strictShifting" (common/extensions.lua loadAtRoot L680-685, root ""; rawset(_G) L464).
--
-- Behaviour (preset "realistic"; "brutal" is harsher; "off" puts every vanilla function and field back):
--  * No clutch, speeds not matched: the teeth clash. Loud grind, heavy synchro wear, and the gear does NOT go in
--    however long the lever is held, until the lever goes back to neutral and is selected again.
--  * Clutch in, lever faster than the synchro: the blocker ring holds the lever (silent, no wear) until the speeds
--    match, then it goes in. Lever slammed in under blockMargin x the needed time: forced past the blocker = crunch
--    with wear, then it goes in once synced.
--  * Money shift: engine damage from the PEAK over-rev as a multiple of the rev limiter: < softRatio grade only,
--    soft..float warning, float..bend valve-contact chance (after floatDwell), bend..boom bent valves (certain
--    power loss), >= boom the engine locks up. Vanilla's time-over-limit accumulator is parked meanwhile.
--  * Each clash leaves dog-tooth wear on that gear; a worn gear can pop out on a lift or throttle transition (load
--    reversal). Gears that were never forced never pop out.
--  * Clutch dumps are detected and their driveline shock factor logged (breakage optional, off until calibrated).
--  * Clutch slip slowly wears the lining (grip loss); riding the clutch and lugging are flagged and graded.
--  * Every shift: 0-100 score + letter on screen for 4 s (toggleable) and a CSV row. Session stats survive the R
--    reset (which still wipes the damage, as vanilla does) and Ctrl+R; a summary shows on each reset and on demand.
--
-- Controls: Options > Controls > Bindings > Vehicle: "Strict shifting: ..." (cycle strictness, toggle grade messages,
-- session summary), defined in lua/ge/extensions/core/input/actions/strictShifting.json. Vehicle Lua console:
-- strictShifting.cyclePreset(), .setPreset("brutal"), .toggleGrades(), .summary(), .set("wearPerJ", 3e-5).
-- Settings persist in <user folder>/settings/strictShifting.json, which may also hold per-field overrides:
--   {"preset": "realistic", "showGrades": true, "overrides": {"floatRatio": 1.12}, "cars": {"bastion": {"synchroRate": 1500}}}
-- Shift log: <user folder>/strictShifting/<car>_<YYYY-MM-DD>.csv (one row per shift, plus pop-out/lug/riding events).
--
-- Source facts (0.40.6.0.312033, read-only game Lua). [mg] lua/vehicle/powertrain/manualGearbox.lua,
-- [sl] lua/vehicle/controller/vehicleController/shiftLogic/manualGearbox.lua, [vc] .../vehicleController.lua,
-- [ce] lua/vehicle/powertrain/combustionEngine.lua, [fc] lua/vehicle/powertrain/frictionClutch.lua,
-- [pt] lua/vehicle/powertrain.lua, [main] lua/vehicle/main.lua, [ext] lua/common/extensions.lua.
--  * Hook points: [mg] L536-537 store updateGrinding/setGearIndex as fields of each device table and every caller
--    uses ':' ([mg] L72 neutralUpdateTorque, L481 reset; [sl] L104, L211, L520, L557), so wrapping the instance
--    fields catches every call without editing game files. selectUpdates is file-local ([mg] L87-97): the only way
--    to engage a gear is through the original updateGrinding (L116-128) or setGearIndex (L254-274).
--  * Shift acceptance [mg] L196-275: no sync time = no synchro handling (L203-204); dAV = outputAV1*ratio - inputAV
--    (L206); wear coef linearScale(wear,0.1,1,1,0.4) (L211); clutchless tolerance (L214, default 50 rpm L626);
--    synchro capability (L219, inf forward / 100 rad/s reverse without synchronizerSettings L633-641); clutch test
--    (1 - parent.clutchRatio) >= requiredClutchInput (L226, 0.8 L627); time test t*maxSynchroRate < dAV (L233-237,
--    5000 L629). Every failure = grind with 50 N m (L223/L231/L242) and setGearGrinding(true) (L263, L150-163).
--  * Vanilla grind [mg] L99-148: torque on the neutral virtual mass (L77-79), wear |dAV*T*5e-6*dt| (L106-107, coef
--    L630), gear removed at wear >= 1 (L109-114), auto-engage below 20 rad/s (L116-128), sound pitch = dAV rpm
--    (L130), "Synchronizer damage" message every +1% and damageTracker flag (L132-146). Neutral inertia is
--    cumulativeInertia (L383-385), only recomputed for gearRatio ~= 0 (L270-272).
--  * Shift logic: lever to N at L210-214 calls gearbox:setGearIndex(0) while in "gearGrind", which cancels the grind
--    (L249-251); "gearGrind" (L563-564) waits until isGrindingShift is false (L569-576). availableSyncTime = time
--    since the gearbox went to neutral (timer reset L524, read L552). So a grind that never engages keeps the car in
--    neutral until the lever goes back to N, with no controller wrapper needed.
--  * manualRealism wraps controller.mainController.shiftToGearIndex (vehicleController L666-667) and writes
--    electrics.values.clutchRatio + clutch.clutchRatio each frame; this file wraps only gearbox device fields, so
--    the two chains never touch the same function. Load order: loadModulesInDirectory runs onExtensionLoaded per
--    file in FS:findFiles order ([ext] L721, L740-753 -> L696 processLoadedFreshList -> L608), and the hook order
--    comes from a sorted list reshuffled by swap-removal (L111, L146): neither order is guaranteed, so nothing here
--    depends on it. The clutch tests read device.parent.clutchRatio, the same value [mg] L226 reads.
--  * Synchro rate: if manualRealism's profile sets synchroRate it owns shiftMaxSynchroRate and this file never writes
--    it; otherwise the preset's synchroRate is written (forward gears) and restored on off/unload. Device reset does
--    not rebuild the table ([mg] L446-484), so it survives R.
--  * Over-rev: [ce] L498-528 (updateGFX) accumulates overRevDamage += excess*dt/maxOverRevDamage (L503) and rolls
--    valve hits/lock-up per frame. maxOverRevDamage (default 1500, L1773) is not touched by engine reset
--    (L1308-1430; reset zeroes overRevDamage L1397 and torque state L1371), so setting it huge parks vanilla's
--    accumulator for as long as this runs (restored when off). maxAV = rev limiter (L1970-1978). Damage uses the
--    engine's own scaleOutputTorque (L258-262) and lockUp (L287-302) with vanilla's damageTracker keys
--    engine.mildOverrevDamage / catastrophicOverrevDamage (L508, L525) and lock-up effect (L511-521).
--  * Clutch: capacity ~ clutchRatio^2 ([fc] L104, checked offline in test_manual_realism.py); clutchRatio (L109);
--    slip energy frictionLossPerUpdate (L111), reset at the end of the frame in [fc] L61, i.e. in powertrain.updateGFX,
--    which runs after the extension hook ([main] L99 vs L101). Lining grip = damageLockTorqueCoef (L96), reset to 1
--    by device reset (L225).
--  * Gearbox torque outputTorque1 ([mg] L57-58) times invMaxExpectedOutputTorque = 1/(engine max torque x gear
--    ratio) ([mg] L267-268, L360) = shock factor and the sign used for load reversals.
--  * Driveline: powertrain.breakDevice ([pt] L798-810, exported L1142) breaks a shaft's trigger beams; the beams are a
--    table after init (L584-586); shafts via getDevicesByType (L913-921).
--  * Lifecycle: auto-load after initSystems ([main] L315, L327). R: onVehicleReset fires the onReset hook (L454)
--    BEFORE powertrain.reset (L464) and controller.reset (L466), and the gearbox reset calls setGearIndex(0) ([mg]
--    L481), so onReset sets a flag that the next updateGFX clears. Ctrl+R: exportPersistentData ([main] L533-537)
--    calls onSerialize ([ext] L993-995) and importPersistentData calls onDeserialize (L1060-1062).
--  * Mode: electrics.values.gearboxMode (vc L573) and settings.getValue("autoClutch", true, persona) (vc L762).
--    Active only in realistic mode with the clutch assistant off, like manualRealism; otherwise pure pass-through.
--  * UI/IO: guihooks.message(msg, ttl, category) ([gh] common/guihooks.lua L126-129, needs firstPlayerSeated);
--    messageForSeatedPlayers (L132-145) for vanilla's synchro text; damageTracker.setDamage / setDamageTemporary
--    (damageTracker.lua L46, L72); jsonReadFile/jsonWriteFile/writeFile (common/utils.lua L484, L466, L914); CSV via
--    io.open like telemetryLogger.lua L43 ("a" as in ge career/modules/log.lua L22, with a rewrite fallback).
--  * Input actions: every *.json in lua/ge/extensions/core/input/actions/ (actions.lua L51-56), "ctx":"vlua" runs the
--    command in the player vehicle's Lua (L221, L244), "cat":"vehicle" is a valid category (categories.lua L9).

local M = {}

local min, max, abs, floor = math.min, math.max, math.abs, math.floor
local AV2RPM = 30 / math.pi
local HUGE = 1e9
local SETTINGS_FILE = "settings/strictShifting.json"
local ORDER = {"off", "realistic", "brutal"}
local NEUTRAL_TIMEOUT = 3   -- s in neutral without a selection: coasting, not a shift
local CLOSE_AFTER, CLOSE_MAX = 1.5, 6  -- s after engagement a shift record is judged (longer while something is pending)

-- "realistic" = BASE. P = placeholder / game-design value with no real-world dataset; tune from the CSV.
local BASE = {
  enabled = true,
  -- synchros
  synchroRate = 1200,     -- rad/s^2 forward gears (vanilla 5000): a 1->2 at 6000 rpm then needs ~0.2 s with the clutch in
  clutchSyncTime = true,  -- sync time starts at the later of lever-out and clutch-in (vanilla counts neutral time with the clutch up)
  blockMargin = 0.5,      -- lever in after >= half the needed time: blocker holds, silent; faster = forced crunch
  engageAV = 5,           -- rad/s (48 rpm): slip at which the sleeve meshes (vanilla 20)
  clashTorque = 50,       -- N m of a clash, as vanilla's maxGrindingTorque ([mg] L223)
  wearPerJ = 2.5e-5,      -- synchro wear per J of clash energy (5x vanilla) P
  clashWear = 0.01,       -- one-off wear per clash x min(dAV/200, 2) P
  dogPerClash = 0.05,     -- dog-tooth wear per clash x min(dAV/100, 3) P
  popBase = 0.15,         -- pop-out chance per load reversal = popBase x dogWear^2 (+1-5% once synchro wear >= 75%) P
  popLoad = 0.08,         -- |gearbox torque| / (peak engine torque x ratio) that counts as drive or overrun P
  -- over-rev, multiples of the rev limiter (engine.maxAV); Porsche over-rev ranges: R4 "major" ~1.10x, R6 ~1.32x
  warnRatio = 1.02, softRatio = 1.05, floatRatio = 1.10, bendRatio = 1.20, boomRatio = 1.35,
  floatDwell = 0.02,      -- s above floatRatio before valves can touch (~3 revs at 8-9k)
  floatPMax = 0.5,        -- contact chance, rising linearly from 0 at floatRatio to this at bendRatio P
  floatHit = 0.92,        -- torque kept after a valve contact P
  bendKeepHi = 0.85, bendKeepLo = 0.55, -- torque kept at bendRatio .. boomRatio P
  excursionMax = 0.5,     -- s; a longer over-rev is judged again every 0.5 s
  -- clutch
  dumpTime = 0.15, dumpSlipAV = 150,  -- capacity 10% -> 90% this fast with > 1430 rpm slip = dump
  shockWindow = 0.4,      -- s after lock-up/dump in which the shock factor is measured
  breakage = false,       -- driveline breakage from dumps: OFF until shock factors are measured in game
  shockBreak = 1.8, shockPMax = 0.10, -- break chance shockPMax x clamp(SF - shockBreak, 0, 1) P
  liningWearPerJ = 1e-8,  -- clutch grip lost per J of slip (-1% per MJ) P
  rideTime = 2.5, rideSpeed = 3,      -- 5-90% capacity while moving > 3 m/s for this long = riding the clutch
  lugRPM = 1500, lugIdle = 1.8, lugThrottle = 0.6, lugTime = 1.5,  -- grade only
  logDir = "strictShifting",
  csv = true,
}
local PRESETS = {
  off = {enabled = false},
  realistic = {},
  brutal = {synchroRate = 1000, blockMargin = 0.7, wearPerJ = 5e-5, clashWear = 0.02, dogPerClash = 0.08, popBase = 0.3,
            floatRatio = 1.08, bendRatio = 1.15, boomRatio = 1.28, floatPMax = 1.0, liningWearPerJ = 3e-8, rideTime = 1.5},
}
-- Grading: points off 100. A >= 90, B >= 75, C >= 60, D >= 40, F below; an over-rev past floatRatio is always F.
local GRADE = {clash = 45, forced = 25, block = 5, clutchless = 15, extraClash = 10,
  revPerPoint = 50, downRevMax = 30, upRevTol = 800, upRevMax = 15,  -- rev-match error: slip just before the clutch bites, rpm
  slipKJ = 5, launchSlipKJ = 40, slip = 10, shockSF = 1.4, shock = 15,
  overWarn = 10, overSoft = 25, overFloat = 60, lug = 10, ride = 10, slowTime = 1.0, slow = 5}
local SEVERITY = {ok = 0, clutchless_ok = 1, block = 2, forced = 3, clash = 4}
local CSV_HEADER = "time,t,car,preset,from,to,score,grade,t_neutral_s,t_total_s,need_s,pedalMax,pedalAtSelect,result,"
  .. "clashes,wearAdded_pct,dogAdded,revErr_rpm,slip_kJ,peakRPM,peakRatio,shockSF,dump,lug,riding,popout,damage,notes"

local C = {}
local presetName, showGrades = "realistic", true
local userCfg = {}
local carName = "?"
local seen, gb, cl, eng        -- gearbox seen last frame; the manual gearbox, its clutch, the engine
local wrap                     -- our wrappers on gb (install)
local live, autoClutch, suppress, popping = false, true, false, false
local saved                    -- fields we changed, for restoring
local now = 0                  -- sim time, advanced in updateGFX
local pending                  -- the grind in progress {i, mode = "block"|"forced"|"clash", dAV0, need}
local dog = {}                 -- dog-tooth wear per gear index
local rec                      -- open shift record
local exc                      -- over-rev excursion {peak, t, tFloat, done}
local dumpStart, dump          -- clutch dump watch
local loadDir, loadGear = 0, 0 -- last significant drive (+1) / overrun (-1) and the gear it was seen in
local lugT, rideT, lugHit, rideHit = 0, 0, false, false
local clutchInSince
local lastCap, lastSlip = 1, 0  -- last frame's clutch capacity and engine-gearbox slip (rad/s)
local fatigue, liningShown = 0, 1
local csvRows, csvFailed = {}, false
local session

local function newSession()
  return {shifts = 0, scoreSum = 0, grades = {A = 0, B = 0, C = 0, D = 0, F = 0}, clashes = 0, blocked = 0, overRevs = 0,
          engineHits = 0, popouts = 0, dumps = 0, lugs = 0, rides = 0, wearPct = 0, maxShock = 0, resets = 0}
end
session = newSession()

local function say(msg, ttl, cat) guihooks.message(msg, ttl, "strictShifting." .. cat) end
local function gearName(i) return i == 0 and "N" or (i < 0 and "R" or tostring(i)) end
local function letterFor(s) return s >= 90 and "A" or s >= 75 and "B" or s >= 60 and "C" or s >= 40 and "D" or "F" end
local function pedal()
  local raw = electrics.values.clutchOverride or min(max(input.clutch or 0, 0), 1)
  local realism = rawget(_G, "manualRealism")
  return realism and realism.physicalPedal and realism.physicalPedal(raw) or raw
end

-- settings --------------------------------------------------------------------------------------------------------
local function readSettings()
  local d = jsonReadFile and jsonReadFile(SETTINGS_FILE)
  userCfg = type(d) == "table" and d or {}
  if PRESETS[userCfg.preset] then presetName = userCfg.preset end
  if userCfg.showGrades ~= nil then showGrades = userCfg.showGrades and true or false end
end

local function writeSettings()
  userCfg.preset, userCfg.showGrades = presetName, showGrades
  if jsonWriteFile then pcall(jsonWriteFile, SETTINGS_FILE, userCfg, true) end
end

local function buildConfig()
  C = {}
  local cars = type(userCfg.cars) == "table" and userCfg.cars or {}
  for _, src in ipairs({BASE, PRESETS[presetName], type(userCfg.overrides) == "table" and userCfg.overrides or {},
                        cars[carName:lower()] or {}}) do
    for k, val in pairs(src) do C[k] = val end
  end
  if presetName == "off" then C.enabled = false end
  M.C = C
end

-- devices, wrappers, fields -----------------------------------------------------------------------------------------
local function findDevices()  -- same lookups as vc L1044-1045, same gearbox test as manualRealism
  local g = powertrain.getDevice("gearbox")
  local c = g and g.parent
  if g and g.type == "manualGearbox" and c and c.type == "frictionClutch" then
    local e = powertrain.getDevice("mainEngine")
    return g, c, (e and e.type == "combustionEngine") and e or nil
  end
end

local function manualRealismOwnsSynchro()
  local mr = rawget(_G, "manualRealism")
  return type(mr) == "table" and type(mr.cfg) == "table" and mr.cfg.synchroRate ~= nil
end

local function applyFields()
  saved = {dev = gb, eng = eng}
  if C.synchroRate and not manualRealismOwnsSynchro() then
    saved.rate, saved.rateValue = {}, C.synchroRate
    for i, r in pairs(gb.shiftMaxSynchroRate) do
      if i > 0 then saved.rate[i], gb.shiftMaxSynchroRate[i] = r, C.synchroRate end
    end
  end
  if eng then saved.overRev, eng.maxOverRevDamage = eng.maxOverRevDamage, HUGE end  -- park [ce] L503
end

local function restoreFields()
  if not saved then return end
  for i, r in pairs(saved.rate or {}) do  -- only entries nobody changed after us
    if saved.dev.shiftMaxSynchroRate[i] == saved.rateValue then saved.dev.shiftMaxSynchroRate[i] = r end
  end
  if saved.eng and saved.eng.maxOverRevDamage == HUGE then saved.eng.maxOverRevDamage = saved.overRev end
  saved = nil
end

local function clearTransient()
  pending, rec, exc, dumpStart, dump, clutchInSince = nil, nil, nil, nil, nil, nil
  loadDir, loadGear, lugT, rideT, lugHit, rideHit = 0, 0, 0, 0, false, false
end

local function wc(dev, i) return linearScale(dev.synchroWear[i] or 0, 0.1, 1, 1, 0.4) end   -- [mg] L211
local function clutchIn(dev, i)                                                              -- [mg] L226, verbatim
  return dev.parent.clutchRatio and (1 - dev.parent.clutchRatio) >= dev.shiftRequiredClutchInput[i]
end

local function addWear(dev, i, amount)
  local w0 = dev.synchroWear[i] or 0
  local w1 = min(1, w0 + amount)
  dev.synchroWear[i] = w1
  if rec then rec.wearAdded = rec.wearAdded + (w1 - w0) end
  session.wearPct = session.wearPct + (w1 - w0) * 100
  local rep = dev.previouslyReportedSynchroWear  -- vanilla's message rule and text, [mg] L132-146
  local r0 = rep and rep[i] or 0
  if rep and ((w1 > 0 and r0 <= 0) or w1 - r0 >= 0.01 or (w1 >= 1 and w1 > r0)) then
    guihooks.message({txt = string.format("Synchronizer damage (Gear %g): %d%%", i, clamp(w1 * 100, 1, 100)),
      context = {}}, 5, "vehicle.damage.synchros")
    rep[i] = w1
  end
  if w1 > 0 and not damageTracker.getDamage("gearbox", "synchroWear") then
    damageTracker.setDamageTemporary("gearbox", "synchroWear", true, false, 2)
  end
end

-- shift records and grading ------------------------------------------------------------------------------------------
local function openRecord(from)
  rec = {from = from, to = 0, tOut = now, wearAdded = 0, dogAdded = 0, clashes = 0, pedalMax = pedal(), slipJ = 0,
         peakRatio = 0, peakRPM = 0, shockSF = 0, throttleOut = min(max(input.throttle or 0, 0), 1)}
end

local function noteResult(r)
  if not rec.result or SEVERITY[r] > SEVERITY[rec.result] then rec.result = r end
end

local function gradeRecord(r, cfg)
  cfg = cfg or C
  local s, why = 100, {}
  local function pen(p, txt)
    if p > 0 then s = s - p if p >= 1 then why[#why + 1] = txt end end
  end
  local res = r.result or "ok"
  if res == "clash" then pen(GRADE.clash, "GRIND no clutch")
  elseif res == "forced" then pen(GRADE.forced, "crunched")
  elseif res == "block" then pen(GRADE.block, "lever early")
  elseif res == "clutchless_ok" then pen(GRADE.clutchless, "no clutch") end
  if (r.clashes or 0) > 1 then pen(GRADE.extraClash * (r.clashes - 1), r.clashes .. " grinds") end
  local up = r.from > 0 and r.to > r.from
  if r.revErr and r.to > 0 and not r.launch then
    local e = abs(r.revErr)
    local p = up and min(GRADE.upRevMax, max(0, e - GRADE.upRevTol) / GRADE.revPerPoint) or min(GRADE.downRevMax, e / GRADE.revPerPoint)
    pen(p, string.format("revs %+d", floor(r.revErr + 0.5)))
  end
  if (r.slipJ or 0) * 1e-3 > (r.launch and GRADE.launchSlipKJ or GRADE.slipKJ) then pen(GRADE.slip, "clutch slip") end
  if (r.shockSF or 0) > GRADE.shockSF then pen(GRADE.shock, string.format("shock %.1fx", r.shockSF)) end
  local pr, forceF = r.peakRatio or 0, false
  if pr >= cfg.floatRatio then pen(GRADE.overFloat, "MONEY SHIFT") forceF = true
  elseif pr >= cfg.softRatio then pen(GRADE.overSoft, "over-rev")
  elseif pr >= cfg.warnRatio then pen(GRADE.overWarn, "past limiter") end
  if r.lug then pen(GRADE.lug, "lugging") end
  if r.ride then pen(GRADE.ride, "riding clutch") end
  if up and r.engagedAt and r.engagedAt - r.tOut > GRADE.slowTime and (r.throttleOut or 0) > 0.5 then pen(GRADE.slow, "slow") end
  s = max(0, floor(s + 0.5))
  if forceF then s = min(s, 39) end
  return s, letterFor(s), why
end

local function num(x, fmt) return x and string.format(fmt or "%.3f", x) or "" end
local function flag(b) return b and "1" or "0" end

local function fileExists(path)
  if FS and FS.fileExists then return FS:fileExists(path) end
  local f = io.open(path, "r")
  if f then f:close() return true end
  return false
end

local function writeRow(r, notes)
  if not C.csv or csvFailed or not playerInfo.firstPlayerSeated then return end
  local path = string.format("%s/%s_%s.csv", C.logDir, (carName:gsub("[^%w_%-]", "_")), os.date("%Y-%m-%d"))
  local line = table.concat({os.date("%H:%M:%S"), num(now, "%.2f"), carName, presetName, gearName(r.from), gearName(r.to),
    r.score and tostring(r.score) or "", r.letter or "", num(r.tNeutral), num(r.engagedAt and r.engagedAt - r.tOut),
    num(r.need), num(r.pedalMax, "%.2f"), num(r.pedalAtSelect, "%.2f"), r.result or "", tostring(r.clashes or 0),
    num((r.wearAdded or 0) * 100, "%.2f"), num(r.dogAdded or 0), num(r.revErr, "%.0f"), num((r.slipJ or 0) * 1e-3, "%.2f"),
    num(r.peakRPM, "%.0f"), num(r.peakRatio), num(r.shockSF, "%.2f"), flag(r.dump), flag(r.lug), flag(r.ride),
    flag(r.popout), r.damage or "", ((notes or ""):gsub(",", ";"))}, ",")
  local fresh = not fileExists(path)
  if fresh and FS and FS.directoryCreate then
    pcall(function() if not FS:directoryExists(C.logDir) then FS:directoryCreate(C.logDir, true) end end)
  end
  local f = io.open(path, "a")
  if f then
    if fresh then f:write(CSV_HEADER, "\n") end
    f:write(line, "\n")
    f:close()
    return
  end
  -- no append in this io: keep this session's rows and rewrite the file each time (telemetryLogger.lua L43 uses "w")
  csvRows[path] = csvRows[path] or {CSV_HEADER}
  table.insert(csvRows[path], line)
  if not (writeFile and writeFile(path, table.concat(csvRows[path], "\n") .. "\n")) then
    csvFailed = true
    log("W", "strictShifting", "cannot write " .. path .. ", shift log disabled")
  end
end

local function writeEvent(kind, from, to, notes)
  writeRow({from = from, to = to, result = kind, popout = kind == "popout", lug = kind == "lug", ride = kind == "riding"}, notes)
end

-- Pick the most actionable measured fault for the HUD. The CSV retains every penalty.
local function shiftLesson(r, why)
  local up = r.from > 0 and r.to > r.from
  if (r.peakRatio or 0) >= C.warnRatio then
    if r.to > 0 and r.from > r.to then
      return "The downshift took the engine past its limiter.", "Slow down more before selecting that lower gear."
    end
    return "Engine speed went past the limiter.", "Lift the throttle and shift up earlier."
  elseif r.result == "clash" or r.result == "clutchless_ok" then
    return "You selected the gear before the clutch released.", "Press the clutch fully before moving the lever into gear."
  elseif r.result == "block" or r.result == "forced" then
    return "You moved the lever before the gear speeds matched.", "Keep the clutch down and pause briefly in neutral."
  elseif r.dump or (r.shockSF or 0) > GRADE.shockSF then
    return "The drivetrain jolted as the clutch took up.", "Ease the pedal through the middle of its travel."
  elseif r.ride then
    return "You kept the clutch partly pressed after the shift.", "Take your foot off once the gear is engaged."
  elseif r.lug then
    return "The gear was too high for the engine speed.", "Downshift before asking for more throttle."
  elseif (r.slipJ or 0) * 0.001 > (r.launch and GRADE.launchSlipKJ or GRADE.slipKJ) then
    return "The clutch slipped too long under load.", "Use less throttle and finish releasing the pedal as the car pulls."
  elseif r.revErr and not r.launch and r.to > 0 and math.abs(r.revErr) >= (up and GRADE.upRevTol + GRADE.revPerPoint or GRADE.revPerPoint) then
    local rpm = math.floor(math.abs(r.revErr) + 0.5)
    if r.revErr > 0 then
      return "Revs were " .. rpm .. " rpm high at engagement.", "Let the revs fall a little further before releasing the clutch."
    end
    return "Revs were " .. rpm .. " rpm low at engagement.",
      up and "Complete the upshift sooner, before the revs fall as far." or "Give a little more throttle blip with the clutch down."
  elseif why and #why > 0 then
    return "The upshift took too long.", "Select the next gear smoothly before engine speed drops."
  end
  return "Clean shift", ""
end

local function coach(title, mistake, nextTime, ttl, cat)
  if not playerInfo.firstPlayerSeated then return end
  if guihooks.trigger then
    guihooks.trigger("ManualShiftCoach", {title = title, mistake = mistake, nextTime = nextTime, ttl = ttl})
  else
    say(title .. "  " .. mistake .. "  " .. nextTime, ttl, cat)
  end
end

local function closeRecord()
  local r = rec
  rec = nil
  if not r then return end
  if not r.engagedAt then r.to = 0 end
  local why
  r.score, r.letter, why = gradeRecord(r)
  session.shifts = session.shifts + 1
  session.scoreSum = session.scoreSum + r.score
  session.grades[r.letter] = session.grades[r.letter] + 1
  if showGrades then
    local mistake, nextTime = shiftLesson(r, why)
    local title = string.format("%s â†’ %s   %s %d", gearName(r.from), gearName(r.to), r.letter, r.score)
    coach(title, mistake, nextTime, nextTime == "" and 2 or 6, "grade")
  end
  writeRow(r, table.concat(why, "; "))
  M.lastRecord = r
end

-- per-frame pieces -----------------------------------------------------------------------------------------------------
local function explode()  -- vanilla's lock-up effect, [ce] L511-521
  local n = eng.engineBlockNodes
  if type(n) == "table" and #n >= 2 then
    sounds.playSoundOnceFollowNode("event:>Vehicle>Failures>engine_explode", n[1], 1)
    for k = 1, 50 do
      local rnd = math.random()
      obj:addParticleByNodesRelative(n[2], n[1], k * rnd, 43, 0, 1)
      obj:addParticleByNodesRelative(n[2], n[1], -k * rnd, 39, 0, 1)
    end
  end
end

local function judgeOverRev(e)
  if e.done then return end
  e.done = true
  local peak = e.peak
  if peak < C.softRatio then return end
  session.overRevs = session.overRevs + 1
  local tag = string.format("%d rpm (%.2fx limiter)", floor(peak * eng.maxAV * AV2RPM + 0.5), peak)
  local what, msg
  if peak >= C.boomRatio then
    eng:lockUp()
    damageTracker.setDamage("engine", "catastrophicOverrevDamage", true)
    explode()
    what, msg = "engine locked up", "MONEY SHIFT " .. tag .. ": engine destroyed"
  elseif peak >= C.bendRatio then
    local keep = linearScale(peak, C.bendRatio, C.boomRatio, C.bendKeepHi, C.bendKeepLo)
    eng:scaleOutputTorque(keep, 0.2)
    damageTracker.setDamage("engine", "mildOverrevDamage", true)
    what = string.format("bent valves -%d%%", floor((1 - keep) * 100 + 0.5))
    msg = "MONEY SHIFT " .. tag .. ": " .. what .. " power"
  elseif peak >= C.floatRatio then
    local p = C.floatPMax * (peak - C.floatRatio) / (C.bendRatio - C.floatRatio)
    if e.tFloat >= C.floatDwell and math.random() < p then
      eng:scaleOutputTorque(C.floatHit, 0.2)
      damageTracker.setDamage("engine", "mildOverrevDamage", true)
      what = string.format("valve hit -%d%%", floor((1 - C.floatHit) * 100 + 0.5))
      msg = "Valve float " .. tag .. ": " .. what .. " power"
    else
      msg = "Valve float " .. tag .. ": no contact this time"
    end
  else
    msg = "Over-rev " .. tag .. ": no damage"
  end
  if what then session.engineHits = session.engineHits + 1 end
  if rec and what then rec.damage = what end
  say(msg, 6, "damage")
end

local function weakestShaft()
  local best, bestRank
  for _, d in ipairs(powertrain.getDevicesByType("shaft")) do
    if d.breakTriggerBeam and not d.isBroken then
      local n = (d.uiName or d.name or ""):lower()
      local rank = n:find("halfshaft") and 1 or (n:find("driveshaft") and 2 or 3)
      if not best or rank < bestRank then best, bestRank = d, rank end
    end
  end
  return best
end

local function endDump()
  local sf = dump.sf
  dump = nil
  if rec then rec.shockSF = max(rec.shockSF, sf) end
  session.maxShock = max(session.maxShock, sf)
  fatigue = fatigue + max(sf - 1.3, 0) ^ 2 * 0.05
  if C.breakage and (math.random() < C.shockPMax * clamp(sf - C.shockBreak, 0, 1) or fatigue >= 1) then
    local s = weakestShaft()
    if s then
      powertrain.breakDevice(s)
      say(string.format("Clutch dump: %s broke (shock %.1fx)", s.uiName or s.name, sf), 6, "damage")
    end
  elseif showGrades and sf > GRADE.shockSF then
    coach("Clutch release", "The drivetrain jolted when the clutch grabbed.", "Ease the pedal through the bite before releasing it fully.", 6, "event")
  end
end

local function popOut(g, p)
  if rec then closeRecord() end
  popping = true
  gb:setGearIndex(0)  -- through any wrapper chain, as the disabled vanilla rule would ([mg] L188)
  popping = false
  pending, loadDir = nil, 0
  session.popouts = session.popouts + 1
  say(string.format("Gear %s popped out! Worn dog teeth (%d%%) - back to N and reselect", gearName(g), floor((dog[g] or 0) * 100 + 0.5)), 4, "damage")
  writeEvent("popout", g, 0, string.format("chance %.3f", p))
end

local function flagEvent(kind)
  if kind == "lug" then session.lugs = session.lugs + 1 else session.rides = session.rides + 1 end
  if rec and rec.engagedAt then
    rec[kind == "lug" and "lug" or "ride"] = true
  else
    writeEvent(kind, gb.gearIndex, gb.gearIndex, string.format("%d rpm", floor((eng and eng.outputAV1 or 0) * AV2RPM + 0.5)))
  end
  if showGrades then
    if kind == "lug" then
      coach("Lugging", "The engine is struggling in this gear.", "Select a lower gear before adding throttle.", 6, "event")
    else
      coach("Riding the clutch", "The pedal is still partly pressed under power.", "Release it fully once the gear is engaged.", 6, "event")
    end
  end
end

-- the wrappers ---------------------------------------------------------------------------------------------------------
local function strictSet(w, dev, idx, t)
  pending = nil
  local old = dev.gearIndex
  if idx == 0 then
    if old ~= 0 and not popping then  -- the gear just left: a shift starts ([sl] L520)
      if rec then closeRecord() end
      openRecord(old)
    elseif rec then
      rec.tSel = now  -- lever back to N out of a grind ([sl] L210-211): the same shift goes on
    end
    return w.origSet(dev, idx, t)
  end
  local i = min(max(idx, dev.minGearIndex), dev.maxGearIndex)
  if t == nil or i == 0 or i == old then return w.origSet(dev, idx, t) end  -- no synchro handling ([mg] L203-204)
  -- the quantities vanilla is about to use ([mg] L206-237)
  local dAV0 = abs(dev.outputAV1 * dev.gearRatios[i] - dev.inputAV)
  local k = wc(dev, i)
  local rate = dev.shiftMaxSynchroRate[i] * k
  local need = dAV0 / rate
  local cin = clutchIn(dev, i)
  if cin then clutchInSince = clutchInSince or now end
  local tEff = C.clutchSyncTime and min(t, cin and now - clutchInSince or 0) or t

  w.origSet(dev, idx, t)  -- vanilla decides accept / grind

  if not rec then openRecord(0) end  -- selection from neutral
  rec.to, rec.tSel, rec.tNeutral, rec.need, rec.pedalAtSelect = i, now, t, need, pedal()
  rec.launch = rec.from == 0 and abs(electrics.values.wheelspeed or 0) < 1
  local mode
  if dev.isGrindingShift then
    local synchroCan = dAV0 <= dev.shiftMaxSynchroAVCapability[i] * k  -- [mg] L219
    mode = not cin and "clash" or ((synchroCan and tEff >= C.blockMargin * need) and "block" or "forced")
  elseif dev.gearIndex == i and cin and tEff * rate < dAV0 and dAV0 > dev.shiftAllowedNonClutchAVDifference[i] * k then
    -- vanilla credited neutral time spent with the clutch up; the synchro only works once the clutch is in
    w.origSet(dev, 0)
    dev:setGearGrinding(true, i, C.clashTorque)  -- [mg] L150-163: grind state, loop started silent
    mode = tEff >= C.blockMargin * need and "block" or "forced"
  else
    noteResult(cin and "ok" or "clutchless_ok")
    return
  end
  pending = {i = i, mode = mode, dAV0 = dAV0, need = need}
  noteResult(mode)
  if mode == "block" then
    session.blocked = session.blocked + 1
    if dev.gearGrindLoop then dev.gearGrindLoop:setVolumePitch(0, 0, 0, 0) end
    return
  end
  rec.clashes = rec.clashes + 1
  session.clashes = session.clashes + 1
  addWear(dev, i, C.clashWear * min(dAV0 / 200, 2))
  local d0 = dog[i] or 0
  dog[i] = min(1, d0 + C.dogPerClash * min(dAV0 / 100, 3))
  rec.dogAdded = rec.dogAdded + dog[i] - d0
  if showGrades then
    if mode == "clash" then
      coach("Gear grind", "The clutch was still gripping when you selected gear.", "Return to neutral, press the clutch fully, then select the gear.", 6, "event")
    else
      coach("Shift blocked", "The gear speeds had too little time to match.", "Hold the clutch down and pause briefly in neutral before retrying.", 6, "event")
    end
  end
end

local function strictGrind(w, dev, dt)  -- physics rate, from neutralUpdateTorque ([mg] L72)
  local p, i = pending, dev.grindingShiftTargetIndex
  local ratio = dev.gearRatios[i]
  local wear = dev.synchroWear[i] or 0
  if p.i ~= i or wear >= 1 or ratio == 0 then return w.origGrind(dev, dt) end  -- worn out: vanilla removes the gear (L109-114)
  local dAV = dev.outputAV1 * ratio - dev.inputAV
  local adAV = abs(dAV)
  local cin = clutchIn(dev, i)
  if cin and adAV < C.engageAV and p.mode ~= "clash" then
    w.origGrind(dev, dt)        -- engages (< 20 rad/s) through the file-local selectUpdates (L116-128)
    dev.synchroWear[i] = wear   -- its one step of grind wear is not ours to add: no double count
    pending = nil
    return
  end
  local T = 0
  if cin then  -- blocked: the cone syncs at the synchro rate; clash/forced: 50 N m of teeth and cone. Clutch up: nothing syncs the engine
    T = p.mode == "block" and dev.shiftMaxSynchroRate[i] * wc(dev, i) * dev.cumulativeInertia or C.clashTorque
  end
  T = min(T, adAV * dev.cumulativeInertia / dt)  -- never overshoot in one step
  local s = sign(dAV)
  dev.grindingTorque, dev.grindingTorqueSign, dev.grindingTorqueReactionSign = T, s, s * sign(ratio)  -- as L103-105
  local loop = dev.gearGrindLoop
  if p.mode == "block" then
    if loop then loop:setVolumePitch(0, 0, 0, 0) end
  else
    addWear(dev, i, adAV * C.clashTorque * C.wearPerJ * dt)  -- teeth skate whether or not anything syncs
    if loop then loop:setVolumePitch(1, adAV * AV2RPM, 1, 1) end   -- vanilla grind pitch (L130)
  end
end

local function install()
  if not gb or (wrap and wrap.dev == gb) then return end
  local w = {dev = gb, origSet = gb.setGearIndex, origGrind = gb.updateGrinding}
  w.set = function(dev, idx, t)
    if wrap ~= w or not live or suppress or dev ~= w.dev then return w.origSet(dev, idx, t) end
    return strictSet(w, dev, idx, t)
  end
  w.grind = function(dev, dt)
    if wrap ~= w or not live or not pending or not dev.isGrindingShift or dev ~= w.dev then return w.origGrind(dev, dt) end
    return strictGrind(w, dev, dt)
  end
  gb.setGearIndex, gb.updateGrinding = w.set, w.grind
  wrap = w
end

local function uninstall()
  local w = wrap
  wrap = nil
  if not w then return end
  if w.dev.setGearIndex == w.set then w.dev.setGearIndex = w.origSet end  -- if someone wrapped on top, ours passes through
  if w.dev.updateGrinding == w.grind then w.dev.updateGrinding = w.origGrind end
end

local function refreshLive()
  local want = (C.enabled and gb and not autoClutch and electrics.values.gearboxMode == "realistic") and true or false
  if want == live then return end
  if want then applyFields() else restoreFields() end
  clearTransient()
  live = want
end

-- frame update ----------------------------------------------------------------------------------------------------------
local function updateGFX(dt)
  now = now + dt
  suppress = false
  if powertrain.getDevice("gearbox") ~= seen then  -- powertrain fell back to a full init: new device tables
    restoreFields()
    live = false
    uninstall()
    clearTransient()
    seen = powertrain.getDevice("gearbox")
    gb, cl, eng = findDevices()
    if gb and C.enabled then install() end
  end
  if not gb then return end
  refreshLive()
  if not live then return end

  local ev = electrics.values
  local pd = pedal()
  local ratio = cl.clutchRatio or 1
  local cap = ratio * ratio                          -- torque capacity fraction ([fc] L104)
  local gi = gb.gearIndex
  local thr = min(max(input.throttle or 0, 0), 1)
  if 1 - ratio >= (gb.shiftRequiredClutchInput[1] or 0.8) then clutchInSince = clutchInSince or now else clutchInSince = nil end

  -- lining wear from slip energy (read before [fc] L61 clears it)
  local slipJ = max(cl.frictionLossPerUpdate or 0, 0)
  if slipJ > 0 and C.liningWearPerJ > 0 then
    cl.damageLockTorqueCoef = max(0.2, cl.damageLockTorqueCoef - slipJ * C.liningWearPerJ)
    if cl.damageLockTorqueCoef <= liningShown - 0.05 then
      liningShown = cl.damageLockTorqueCoef
      say(string.format("Clutch lining worn: %d%% grip left", floor(liningShown * 100 + 0.5)), 4, "damage")
    end
  end

  -- over-rev, judged by the peak of each excursion
  local r = eng and abs(eng.outputAV1) / eng.maxAV or 0
  if eng then
    if r > C.warnRatio then
      exc = exc or {peak = 0, t = 0, tFloat = 0}
      exc.peak, exc.t = max(exc.peak, r), exc.t + dt
      if r > C.floatRatio then exc.tFloat = exc.tFloat + dt end
      if exc.peak >= C.boomRatio then judgeOverRev(exc) end  -- lock-up cannot wait for the end
      if exc.t >= C.excursionMax then judgeOverRev(exc) exc = nil end
    elseif exc then
      judgeOverRev(exc)
      exc = nil
    end
  end

  -- shock factor (multiple of peak engine torque x gear ratio) and clutch dumps
  local sf = (gi ~= 0 and gb.gearRatio ~= 0) and abs(gb.outputTorque1 * gb.invMaxExpectedOutputTorque) or 0
  if sf ~= sf or sf == math.huge then sf = 0 end
  local slip = eng and (eng.outputAV1 - gb.inputAV) or 0  -- cl.clutchRatio is last physics step's: use the open-clutch slip too
  if gi > 0 and lastCap < 0.1 and cap >= 0.1 then dumpStart = {t = now, slip = max(abs(slip), abs(lastSlip))} end
  if dumpStart then
    local within = now - dumpStart.t <= C.dumpTime
    if cap > 0.9 then
      if within and dumpStart.slip > C.dumpSlipAV and gi > 0 then
        dump = {t = now, sf = 0}
        session.dumps = session.dumps + 1
        if rec then rec.dump = true end
      end
      dumpStart = nil
    elseif not within or cap < 0.1 or gi <= 0 then
      dumpStart = nil
    end
  end
  if dump then
    dump.sf = max(dump.sf, sf)
    if now - dump.t >= C.shockWindow then endDump() end
  end

  -- pop-out: a gear with dog-tooth wear can jump out when the load reverses (drive <-> overrun)
  if gi ~= 0 and not gb.isGrindingShift and cap > 0.5 then
    if gi ~= loadGear then loadGear, loadDir = gi, 0 end
    local tn = gb.outputTorque1 * gb.invMaxExpectedOutputTorque
    local st = tn > C.popLoad and 1 or (tn < -C.popLoad and -1 or 0)
    if st ~= 0 then
      if loadDir ~= 0 and st ~= loadDir then
        local wear = gb.synchroWear[gi] or 0
        local p = C.popBase * (dog[gi] or 0) ^ 2 + (wear >= 0.75 and linearScale(wear, 0.75, 1, 0.01, 0.05) or 0)
        if p > 0 and math.random() < p then popOut(gi, p) gi = 0 end
      end
      loadDir = st
    end
  end

  -- lugging and riding the clutch
  if eng and gi >= 2 and cap > 0.9 and thr > C.lugThrottle and eng.outputAV1 > eng.idleAV * 0.5
      and eng.outputAV1 * AV2RPM < max(C.lugRPM, C.lugIdle * eng.idleAV * AV2RPM) then
    lugT = lugT + dt
    if lugT > C.lugTime and not lugHit then lugHit = true flagEvent("lug") end
  else
    lugT, lugHit = 0, false
  end
  if gi ~= 0 and abs(ev.wheelspeed or 0) > C.rideSpeed and cap > 0.05 and cap < 0.9 then
    rideT = rideT + dt
    if rideT > C.rideTime and not rideHit then rideHit = true flagEvent("riding") end
  else
    rideT, rideHit = 0, false
  end

  -- the open shift record
  if rec then
    rec.pedalMax = max(rec.pedalMax, pd)
    if not rec.engagedAt then
      if gi ~= 0 and not gb.isGrindingShift then
        rec.engagedAt, rec.to, pending = now, gi, nil
      elseif gi == 0 and not gb.isGrindingShift and now - (rec.tSel or rec.tOut) > NEUTRAL_TIMEOUT then
        if rec.clashes > 0 then closeRecord() else rec = nil end  -- coasting in neutral is not a shift
      end
    end
    if rec and rec.engagedAt then
      rec.slipJ = rec.slipJ + slipJ
      if eng then
        if not rec.revErr and cap < 0.1 then rec.openErr = slip * AV2RPM  -- revs while the clutch is still open
        elseif not rec.revErr and cap >= 0.3 then rec.revErr = rec.openErr or slip * AV2RPM end  -- = the rev-match
        if r > rec.peakRatio then rec.peakRatio, rec.peakRPM = r, eng.outputAV1 * AV2RPM end
      end
      if cap > 0.9 then rec.lockAt = rec.lockAt or now end
      if rec.lockAt and now - rec.lockAt <= C.shockWindow then rec.shockSF = max(rec.shockSF, sf) end
      local age = now - rec.engagedAt
      local busy = exc or dump or dumpStart or lugT > 0 or rideT > 0 or cap < 0.9
      if (age >= CLOSE_AFTER and not busy) or age >= CLOSE_MAX then closeRecord() end
    end
  end
  lastCap, lastSlip = cap, slip
end

-- lifecycle and API -----------------------------------------------------------------------------------------------------
local function summaryText()
  local s = session
  if s.shifts == 0 then return "Strict shifting (" .. presetName .. "): no graded shifts yet this session" end
  local avg = s.scoreSum / s.shifts
  local g = s.grades
  return string.format("Session (%s): %d shifts, average %d (%s) | A %d  B %d  C %d  D %d  F %d | %d grinds, %d blocked, "
    .. "%d over-revs (%d damaging), %d pop-outs, %d dumps, %d lugging, %d riding | synchro wear %.0f%%",
    presetName, s.shifts, floor(avg + 0.5), letterFor(avg), g.A, g.B, g.C, g.D, g.F, s.clashes, s.blocked, s.overRevs,
    s.engineHits, s.popouts, s.dumps, s.lugs, s.rides, s.wearPct)
end

local function summary()
  local t = summaryText()
  say(t, 10, "summary")
  log("I", "strictShifting", t)
  return t
end

local function reapply()
  if live then restoreFields() live = false end
  clearTransient()
  buildConfig()
  if C.enabled then install() else uninstall() end
  if gb then refreshLive() end
end

local function setPreset(name)
  if not PRESETS[name] then return presetName end
  presetName = name
  reapply()
  writeSettings()
  say("Strict shifting: " .. name, 3, "status")
  return name
end

local function onExtensionLoaded(data)
  carName = v.data.model or (v.data.vehicleDirectory or ""):match("/vehicles/([^/]+)") or "?"
  seen = powertrain.getDevice("gearbox")
  gb, cl, eng = findDevices()
  if not gb then
    log("D", "strictShifting", carName .. ": no H-pattern gearbox with a friction clutch, unloading")
    return false
  end
  readSettings()
  buildConfig()
  if type(data) == "table" and type(data.session) == "table" then session = data.session end
  autoClutch = settings.getValue("autoClutch", true, playerInfo.persona)
  if C.enabled then install() end
  log("I", "strictShifting", string.format("car=%s preset=%s grades=%s engine=%s synchro=%s", carName, presetName,
    tostring(showGrades), eng and "yes" or "none", manualRealismOwnsSynchro() and "manualRealism" or tostring(C.synchroRate)))
end

local function onExtensionUnloaded()
  restoreFields()
  live = false
  uninstall()
end

local function onReset()
  suppress = true                    -- device and controller resets below call setGearIndex(0) ([mg] L481, [sl] L104)
  clearTransient()
  dog, fatigue, liningShown, lastCap, lastSlip = {}, 0, 1, 1, 0  -- vanilla wipes synchro wear and engine damage too ([mg] L470-479, [ce] L1371)
  session.resets = session.resets + 1
  if session.shifts > 0 then summary() end
end

M.onExtensionLoaded = onExtensionLoaded
M.onExtensionUnloaded = onExtensionUnloaded
M.updateGFX = updateGFX
M.onReset = onReset
M.onSettingsChanged = function() autoClutch = settings.getValue("autoClutch", true, playerInfo.persona) end
M.onSerialize = function() return {session = session} end
M.onDeserialize = function(d) if type(d) == "table" and type(d.session) == "table" then session = d.session end end

M.cyclePreset = function()
  local k = 1
  for n, name in ipairs(ORDER) do if name == presetName then k = n end end
  return setPreset(ORDER[k % #ORDER + 1])
end
M.setPreset = setPreset
M.toggleGrades = function()
  showGrades = not showGrades
  writeSettings()
  say("Strict shifting: grade messages " .. (showGrades and "on" or "off"), 3, "status")
  return showGrades
end
M.summary = summary
M.set = function(field, value)  -- per-field override, saved: strictShifting.set("wearPerJ", 3e-5); value nil = back to preset
  userCfg.overrides = type(userCfg.overrides) == "table" and userCfg.overrides or {}
  userCfg.overrides[field] = value
  reapply()
  writeSettings()
  return C[field]
end
M.gradeRecord = gradeRecord
M.shiftLesson = shiftLesson
M.getSession = function() return session end
M.getState = function()
  return {live = live, preset = presetName, showGrades = showGrades, pending = pending, rec = rec, dog = dog, exc = exc,
          fatigue = fatigue, installed = wrap ~= nil}
end
M.BASE, M.PRESETS, M.GRADE = BASE, PRESETS, GRADE
M.C = C

return M

--[[ In-game checks (cannot be done offline). Realistic gearbox, clutch assistant OFF, Gearbox Safety OFF.
 Unpack the mod to mods/unpacked/manual_realism, Ctrl+R after edits. Vehicle Lua console for prints.
 1. Load: log line "strictShifting: car=... preset=realistic". Bindings: Options > Controls > Vehicle lists the three
    "Strict shifting:" actions; bind one, press it: "Strict shifting: brutal" appears and settings/strictShifting.json changes.
 2. No-clutch grind: in 2nd at ~4000 rpm, lift, lever to 3rd without the clutch. Expect the grind sound for as long as the
    lever is held, the HUD stays N, "Synchronizer damage (Gear 3)" climbs. Lever to N, clutch in, 3rd: goes in.
 3. Blocked: clutch fully in, 1st at 6000 rpm, flick to 2nd as fast as possible: a short silent pause, then 2nd. Slam it
    faster still (or try brutal): crunch sound, a few % synchro wear, then 2nd. If even slow shifts block, lower blockMargin
    or raise synchroRate; print(powertrain.getDevice("gearbox").cumulativeInertia) in neutral for the record.
 4. Money shift (bastion): 4th at ~5500 rpm, clutch in, select 2nd, release: power drops or the engine locks; the message
    names the peak ratio. A 1.06x over-rev must only warn. Vanilla's own "Overrev damage" messages must not appear.
 5. Pop-out: after 4-6 deliberate clutchless grinds into 3rd, drive in 3rd and lift/re-apply the throttle repeatedly: an
    occasional "Gear 3 popped out" and the HUD shows N. A gear that was never ground must never pop out. If lifts are not
    detected, lower popLoad (print the shock factor: gearbox.outputTorque1 * gearbox.invMaxExpectedOutputTorque).
 6. Dump: 4000 rpm, side-step the clutch in 1st. The CSV row has dump=1 and shockSF; collect a few values before ever
    setting breakage = true (shockBreak 1.8 is a guess).
 7. Grading: every shift shows one line for 4 s; the CSV appears under strictShifting/ in the user folder (check that
    rows append rather than overwrite). R: summary appears, synchro damage is gone, the next shift adds to the totals.
 8. Inert: cycle to "off": vanilla grind-then-engage returns and vanilla over-rev messages come back. Clutch assistant on
    or arcade mode: nothing from this mod.
]]
