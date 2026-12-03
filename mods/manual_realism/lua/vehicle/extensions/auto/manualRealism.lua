-- manualRealism: real-car clutch bite curve, clutch delay valve, H-gate lockout,
-- optional shift-pattern remap and synchro strictness for BeamNG.drive 0.40.6,
-- plus the factory driver aids of modern manual cars (hill-start assist, downshift rev-match,
-- rev hang, anti-stall idle-up, clutch-armed launch control), per car, off unless a profile enables them.
-- Vehicle extension in lua/vehicle/extensions/auto/, so it loads for every vehicle.
-- Extension (global) name is the bare file name, "manualRealism" (common/extensions.lua loadAtRoot L680-685, root "").
--
-- Source facts this relies on (0.40.6.0.312033, read-only game Lua):
--  * Load point: main.lua L327 `extensions.loadModulesInDirectory("lua/vehicle/extensions/auto")`
--    runs after initSystems() (L315), so controller.mainController and powertrain devices exist.
--  * Frame order, main.lua L95-101: input.updateGFX -> electrics.updateGFX -> controller.updateGFX
--    -> electrics.updateGFXSecondStep -> extensions.hook("updateGFX") -> hydros -> powertrain.updateGFX.
--  * Post-binding pedal: input.lua L683 `M[k] = ival` (= input.clutch) and L686
--    `electrics.values[inputNameCache[k]] = ival` (= electrics.values.clutch_input). The binding curve
--    (deadzones/linearity/invert) is applied before input.event; the Lua filter is applied in L583-668.
--  * The controller reads it as vehicleController.lua L461
--    `inputValues.clutch = electrics.values.clutchOverride or min(max(input.clutch or 0, 0), 1)`
--    and with the clutch assistant off sets shiftLogic/manualGearbox.lua L479
--    `M.clutchRatio = 1 - M.inputValues.clutch` (same at L509, L528, L548, L571, L589 while shifting),
--    then publishes vehicleController.lua L550-551 `electrics.values.clutch = 1 - M.clutchRatio`,
--    `electrics.values.clutchRatio = M.clutchRatio`. Our hook runs after that and overwrites it.
--  * The only writers of electrics.values.clutchRatio in all of lua/ are vehicleController.lua L551 and
--    controller/dummy.lua L46 (used only when there is no vehicleController); no vanilla car Lua or jbeam
--    sets electricsClutchRatioName. Nothing after our hook rewrites it before the physics step.
--  * Physics: powertrain/frictionClutch.lua L84 `local clutchRatio = electrics.values[device.electricsClutchRatioName] or 1`,
--    torque law L104 (spring term ~ lockTorque * clutchRatio^2), and L109 `device.clutchRatio = clutchRatio`.
--  * Shift acceptance: powertrain/manualGearbox.lua L226
--    `local clutchPressedEnough = device.parent.clutchRatio and (1 - device.parent.clutchRatio) >= device.shiftRequiredClutchInput[newDesiredIndex]`
--    device.parent is the frictionClutch, whose .clutchRatio is set at L109 from our electric. setGearIndex is
--    called from controller.updateGFX (shiftLogic L557), i.e. it sees the previous frame's ratio: same one-frame
--    lag as vanilla. We also write clutch.clutchRatio directly so the check never depends on a physics step.
--  * Synchro rate: powertrain/manualGearbox.lua L629 `device.shiftMaxSynchroRate[i] = gearSettings.maxSynchroRate or 5000`,
--    used at L233-237. Device reset (L446-484) does not rebuild it; a full powertrain re-init would, so we
--    re-detect devices when the gearbox object changes.
--  * Gear slots: ge/extensions/core/input/actions/vehicle.json L16-25 call
--    `controller.mainController.shiftToGearIndex(n)` by name at press time; vehicleController.lua L666-667, L1249.
--    shiftLogic/manualGearbox.lua L187 `min(max(index, gearbox.minGearIndex), gearbox.maxGearIndex)` turns slot 6/7
--    of a 5-speed into 5th; the wrapper below returns neutral instead.
--  * Car name: common/jbeam/loader.lua L110 `local modelName = vehicleDirectories[1]:match('/vehicles/([^/]+)')`,
--    L264 `vehicle.vehicleDirectory = vehicleDirectories[1]`, L269 `vehicle.model = modelName`; the directory always
--    has leading and trailing slashes (L460-466), e.g. "/vehicles/covet/". So v.data.model is the folder name.
--  * Assist setting: vehicleController.lua L762 `settings.getValue("autoClutch", true, playerInfo.persona)`,
--    read at init and on settings change; we read it the same way at the same times.
--
-- Driver aids run in realistic mode with the clutch assistant off and an H-pattern manual gearbox.
-- A sequential gearbox with a friction clutch uses the pedal curve while the driver controls the clutch.
--  * rpm aids (rev-match, rev hang, anti-stall) never write throttle; they raise the engine's own idle target, read in
--    the 100 Hz fixed step, combustionEngine.lua L712-715: `idleAV = max(device.idleAV, device.idleAVOverwrite)`,
--    `maxIdleThrottle = min(max(device.maxIdleThrottle, device.maxIdleThrottleOverwrite), 1)`,
--    `idleThrottleTarget = min(idleAVError * device.idleControllerP, maxIdleThrottle)`. L735 runs the engine on
--    `max(device.idleThrottle, throttle)`, so an aid can only add to the driver's throttle, never cut it; the result
--    still goes through the engine's throttle smoother (L740). Defaults: P 0.01 (L1719), cap 0.15 (L1714). Vanilla raised
--    idle writes the same two fields (controller/hydraulics/hydraulicsCombustionEngineControl.lua L37-43). Engine reset
--    clears idleAVOverwrite (L1339) and the temp limiter (L1424) but not the cap or P, so onReset restores those.
--    Engine lookup as vehicleController.lua L1044 `powertrain.getDevice("mainEngine")`.
--  * Rev-match target: powertrain/manualGearbox.lua L48 `device.inputAV = device.outputAV1 * device.gearRatio * device.lockCoef`;
--    an accepted shift sets gearIndex and gearRatio (L255-256) inside controller.updateGFX, before our hook.
--  * Hill hold writes electrics.values.brake after the controller. vehicleController.lua L549 `electrics.values.brake = M.brake`
--    rewrites it from the pedal every frame, so a hold can never stick; wheels read it at physics rate (main.lua L74
--    onPhysicsStep -> wheels.lua L646 `electrics.values[wd.brakeElectricsName]`, default "brake" L1082); brake lights
--    follow it (electrics.lua L479). Slope: obj:getDirectionVector() is the forward vector (recovery.lua L69 dirFront,
--    esc.lua L899 "vector facing forward"); world z is up. Drive torque: frictionClutch.lua L104-107 device.torqueDiff,
--    > 0 when the engine drives the gearbox (L86 avDiff = inputAV - outputAV1). Speed: electrics wheelspeed, signed
--    wheel average (wheels.lua L696). Pedals: input.throttle/brake, as vehicleController.lua L459-460 read them.
--  * Launch control: engine:setTempRevLimiter(av) / resetTempRevLimiter() (combustionEngine.lua L641-652, exported
--    L1828-1829), as vanilla two-step calls them (controller/twoStepLaunch.lua L71).
--  * Session toggles (vehicle Lua console): manualRealism.toggleRevMatch(), manualRealism.toggleLaunch().
--    No bindable input action: actions come only from JSON files (ge/extensions/core/input/actions.lua L52-53,
--    "lua/ge/extensions/core/input/actions/*.json"), i.e. a second file, which this one-file mod avoids.

local M = {}

-- Profiles. Pedal travel is 0 at rest (top) and 1 at the floor. released = 1 - pedal.
--   biteStart  released fraction (from the floor) where torque capacity first rises above 0 (= floor reserve)
--   biteWidth  travel over which capacity goes 0 -> 1 (smoothstep); above biteStart+biteWidth the clutch is locked
--   cdvRate    clutch delay valve: max clutchRatio increase per second while engaging (nil = none)
--   synchroRate  override gearbox maxSynchroRate (rad/s per s) for forward gears (nil = keep game value, 5000)
--   slotMap    {[forwardGearCount] = {[hgpSlot] = gearIndex}}, applied before the gate lockout
-- From per_car_clutch_data.md section 7: bite = band centre c from the top, band = w, so
-- biteStart = 1 - c - w/2 and biteWidth = w. All of those numbers are estimates from reviews, not measurements.
--
-- Driver aids (nil/false = off; all off in default). Which car has what: round2_driver_aids_vs_beamng.md section 1.
--   hsaTime    hill-start assist: seconds the brake is held after the pedal is released (armed when stopped in gear,
--              clutch down, brake on, nose up in a forward gear or nose down in reverse)
--   revMatch   true = blip to the new gear's input-shaft rpm when a gear needing more revs is engaged with the clutch in
--   hangRate   rev hang: max rpm/s fall after a throttle lift while the clutch is in (vanilla falls ~3000+ rpm/s)
--   idleUp     anti-stall: extra idle rpm while the clutch engages in gear at low speed, throttle off
--   launchRPM  clutch-armed launch limiter (standstill, 1st..top gear, clutch floored, throttle > 0.8); also needs
--              manualRealism.toggleLaunch() each session, like Ford's Track Apps switch
-- Shared tunables sit in default; any profile or CARS entry may override them. P = PLACEHOLDER, a guess to tune in game.
--   aidThrottle    driver throttle above this ends every rpm aid and releases the hill hold if the clutch bites
--   aidP           idle-controller gain while rev-match / rev hang hold rpm (game 0.01 needs ~100 rad/s error for full) P
--   hsaSlope       min sin(pitch) to arm; 0.07 ~ 4 deg (Ford: "greater than four degrees")
--   hsaRamp        s to fade the hold out P;  hsaDriveTorque  N m through the clutch that counts as "enough drive" P
--   hsaMaxRPM      revs above this cancel the hold (Ford: "revved excessively") P
--   rmMargin       rpm the new gear must need above current revs (normal upshifts never blip);  rmTime  blip timeout s P
--   hangTime       s a rev hang lasts P;  hangThrottle  max idle throttle it may use P
--   idleUpSpeed    m/s below which anti-stall works;  idleUpThrottle  its idle-throttle cap (game 0.15), small so a
--                  dumped clutch still stalls P
local PROFILES = {
  default      = {biteStart = 0.40,  biteWidth = 0.40,  -- separation at 60% travel (Honda EP3 spec ~58%), band 0.20-0.60
                  aidThrottle = 0.10, aidP = 0.03, hsaSlope = 0.07, hsaRamp = 0.3, hsaDriveTorque = 40, hsaMaxRPM = 4500,
                  rmMargin = 200, rmTime = 1.5, hangTime = 0.8, hangThrottle = 0.3, idleUpSpeed = 3, idleUpThrottle = 0.3},
  -- S650: HSA ~2 s (owner forums, manual p.194 "a few seconds"); rev-match std, switchable (Ford, Motor Authority);
  -- rev hang reported (forum), rate P; idle-up is an inference (Ford evidence is Focus/Fiesta only); launch rpm P.
  mustang_s650 = {biteStart = 0.60,  biteWidth = 0.20,  -- c 0.30, w 0.20; restrictor elbow unconfirmed -> no CDV
                  hsaTime = 2, revMatch = true, hangRate = 1500, idleUp = 150, launchRPM = 4000},
  -- FE1: Type R rev-match, switchable (Honda PR); rev hang "reduced" (Jalopnik), rate P; HSA from the Civic family, time P.
  civic_si_fe1 = {biteStart = 0.40,  biteWidth = 0.30, cdvRate = 10,  -- c 0.45, w 0.30; CDV ~0.1 s (Integra Type S video: 99 ms)
                  hsaTime = 2, revMatch = true, hangRate = 2000},
  -- FL5: Rev Match Control and HSA standard (Honda); hold time P; rev hang is the drive-by-wire inference, rate P.
  -- (Honda's upshift rev-hold on 3rd-5th is not modelled.)
  type_r_fl5   = {biteStart = 0.40,  biteWidth = 0.25, cdvRate = 10,  -- c 0.475 ("middle third"), w 0.25; same CDV
                  hsaTime = 2, revMatch = true, hangRate = 2000},
  -- Focus Mk3 manual: HSA 2-3 s (Ford manual); anti-stall from owner forums; rev hang inference, rate P.
  focus_st     = {biteStart = 0.74,  biteWidth = 0.12,  -- c 0.20, w 0.12: high, tight
                  hsaTime = 2.5, idleUp = 150, hangRate = 2000},
  -- Fiesta ST: idle 750 -> ~900 rpm with the clutch (forum); no HSA source; rev hang inference, rate P.
  fiesta_st    = {biteStart = 0.65,  biteWidth = 0.10,  -- c 0.30, w 0.10: ~25% dead top, "everything at once"
                  idleUp = 150, hangRate = 2000},
  boxster_986  = {biteStart = 0.45,  biteWidth = 0.20},  -- c 0.45, w 0.20
  s2000        = {biteStart = 0.525, biteWidth = 0.15},  -- AP1: c 0.40, w 0.15, no CDV (AP2: w 0.20, cdvRate 10)
  skyline_r34_gtr = {biteStart = 0.40, biteWidth = 0.20},  -- stock BNR34 six-speed, estimated mid-travel band (see clutch research)
  -- ND: Hill Launch Assist "about 2 seconds", clutch must be down (Mazda manual); rev hang inference, rate P.
  miata_nd     = {biteStart = 0.35,  biteWidth = 0.30,  -- c 0.50, w 0.30; CDV unknown
                  hsaTime = 2, hangRate = 2000},
  -- GR86: HAC in the owner's manual, time P; no rev-match on the manual; rev hang inference, rate P.
  gr86         = {biteStart = 0.54,  biteWidth = 0.12, cdvRate = 10,  -- c 0.40, w 0.12 ("much tighter window"); factory valve, no timing
                  hsaTime = 2, hangRate = 2000},
  e36          = {biteStart = 0.50,  biteWidth = 0.20, cdvRate = 6},   -- c 0.40, w 0.20; BMW CDV (G8x: 162 ms stock)
  e30          = {biteStart = 0.50,  biteWidth = 0.20},  -- stock E30 estimate; no confirmed delay valve
  ae86         = {biteStart = 0.45,  biteWidth = 0.20},  -- stock AE86 hydraulic clutch, c 0.45
  race         = {biteStart = 0.525, biteWidth = 0.15},  -- puck/cerametallic: default centre 0.40, band 0.15, no CDV (same curve as s2000 by coincidence)
}
-- Stricter synchros, if wanted: add synchroRate = 1200 to a profile (a Covet 1->2 at 6000 rpm then needs ~0.23 s in neutral).

-- Vehicle folder (lower-case) -> profile name, or a table {profile = name, <per-car overrides>}.
-- Every car mapped to a profile gets that profile's aids; to drop one for a car use false, e.g.
-- moonhawk = {profile = "mustang_s650", hsaTime = false, revMatch = false, launchRPM = false}.
local CARS = {
  bastion = "mustang_s650", moonhawk = "mustang_s650", barstow = "mustang_s650",  -- US V8 coupes
  covet = "fiesta_st", sunburst2 = "focus_st", sbr = "boxster_986", vivace = "civic_si_fe1",
  bx = "s2000",                                   -- 90s Japanese FR coupe, no CDV
  etki = "e36", etkc = "e36", etk800 = "e36",     -- ETK = BMW analogues
  bolide = "race",                                -- gated exotic, abrupt clutch
  -- installed mods
  bmw_e36 = "e36",  -- E36 M3 5-speed: R is top-left per BMW manual = HGP default, no remap
  mate30 = "e30", ae86 = "ae86", fr04 = "race",   -- Carbonworks F4: estimated race clutch
  tgr2020 = "e36",                                -- A90 GR Supra 6MT is the BMW ZF S6-53 with BMW CDV
  ["205jp"] = "fiesta_st",
  matcharger = "mustang_s650", cocacharger = "mustang_s650",
}

-- Several RealCar builds share a BeamNG chassis. A fitted gearbox also identifies a renamed build.
local REALCAR_CLUTCH = {
  realcar_s650_gt       = {"mustang_s650", "realcar_s650_transmission_6M"},
  realcar_gr86          = {"gr86",         "realcar_gr86_transmission_6M"},
  realcar_mx5_nd2       = {"miata_nd",     "realcar_nd2_transmission_6M"},
  realcar_s2000_ap1     = {"s2000",        "realcar_s2000_transmission_6M"},
  realcar_fiesta_st     = {"fiesta_st",    "realcar_fiestast_transmission_6M"},
  realcar_986_boxster_s = {"boxster_986",  "realcar_986s_transaxle_6M"},
  realcar_fe1_civic_si  = {"civic_si_fe1", "realcar_fe1_transmission_6M"},
  realcar_fl5_type_r    = {"type_r_fl5",   "realcar_fl5_transmission_6M"},
  realcar_focus_st      = {"focus_st",     "realcar_focusst_transmission_6M"},
  realcar_challenger_392 = {"default"},  -- no Challenger bite range in the research
  realcar_challenger_rt  = {"default"},
}
local clutchByGearboxPart = {
  estr34_transmission_6M = "skyline_r34_gtr",
  estr34_transmission_6M_race = "race",
  estr34_transmission_6M_sq = "race",
}
for _, entry in pairs(REALCAR_CLUTCH) do
  if entry[2] then clutchByGearboxPart[entry[2]] = entry[1] end
end

local function fittedClutch(parts)
  for key, part in pairs(parts or {}) do
    local name = type(part) == "string" and part or key
    if clutchByGearboxPart[name] then return clutchByGearboxPart[name] end
  end
end

local function configuredClutchProfile()
  local config = v.config or {}
  local fitted = fittedClutch(v.data.activeParts) or fittedClutch(config.parts)
  if fitted then return fitted end
  local filename = type(config.partConfigFilename) == "string" and config.partConfigFilename:lower()
  local stem = filename and filename:match("([^/\\]+)%.pc$")
  return REALCAR_CLUTCH[stem] and REALCAR_CLUTCH[stem][1]
end

local min, max, sqrt, abs = math.min, math.max, math.sqrt, math.abs
local RPM = math.pi / 30  -- rpm -> rad/s

local cfg = PROFILES.default
local stockBiteStart, stockBiteWidth
local carName, profileName, clutchProfileName = "?", "default", "default"
local seenGearbox, gearbox, clutch  -- device seen last frame, and the supported gearbox / its friction clutch
local autoClutch = true
local lastRatio = 1
local origShift, wrappedShift
-- driver aids
local engine, origP                      -- combustion engine and its own idle-controller gain
local engineHeld, limiterHeld = false, false  -- we are writing its idle overrides / its temporary rev limiter
local revMatchOn, launchOn = true, false -- session switches (real cars: Honda/Ford menus; Ford Track Apps for launch)
local hsa = {level = 0, t = 0, fade = 1} -- held brake level (0 = not armed), time since release, fade-out factor
local rm = {gear = 0, on = false, t = 0} -- last gear seen, blip active, blip age
local hang = {armed = false, t = 0, av = 0}  -- driver was on the throttle, hang time left, rpm floor (rad/s)

local function smoothstep(x)
  x = min(max(x, 0), 1)
  return x * x * (3 - 2 * x)
end

-- pedal (0 up .. 1 floor) -> clutchRatio such that frictionClutch capacity (~ratio^2) follows the smoothstep
local function normalizedPedal(raw, midpoint)
  raw = min(max(raw, 0), 1)
  if not midpoint then return raw end
  if raw <= midpoint then return 0.5 * raw / midpoint end
  return 0.5 + 0.5 * (raw - midpoint) / (1 - midpoint)
end

-- Convert the curve's normalized travel back to the reading on the physical pedal viewer.
local function pedalReading(travel, midpoint)
  if not midpoint then return travel end
  if travel <= 0.5 then return 2 * travel * midpoint end
  return midpoint + (2 * travel - 1) * (1 - midpoint)
end

local function pedalToRatio(raw, c)
  local pedal = normalizedPedal(raw, c.pedalMidpoint)
  return sqrt(smoothstep((1 - pedal - c.biteStart) / c.biteWidth))
end

local function findDevices()
  local gb = powertrain.getDevice("gearbox")
  if not gb and powertrain.getDevicesByType then
    local manual = powertrain.getDevicesByType("manualGearbox") or {}
    local sequential = powertrain.getDevicesByType("sequentialGearbox") or {}
    if #manual + #sequential == 1 then gb = manual[1] or sequential[1] end
  end
  local cl = gb and gb.parent
  if cl and cl.type == "frictionClutch" and (gb.type == "manualGearbox" or gb.type == "sequentialGearbox") then return gb, cl end
end

local function detect()
  seenGearbox = powertrain.getDevice("gearbox")
  gearbox, clutch = findDevices()
  local eng = gearbox and powertrain.getDevice("mainEngine")  -- same lookup as vehicleController.lua L1044
  engine = eng and eng.type == "combustionEngine" and eng or nil
  origP = engine and engine.idleControllerP
  engineHeld, limiterHeld = false, false
  if gearbox and gearbox.type == "manualGearbox" and cfg.synchroRate then
    for i in pairs(gearbox.shiftMaxSynchroRate) do
      if i > 0 then gearbox.shiftMaxSynchroRate[i] = cfg.synchroRate end
    end
  end
end

local function mapGear(idx)
  if not gearbox or gearbox.type ~= "manualGearbox" or type(idx) ~= "number" then return idx end
  local map = cfg.slotMap and cfg.slotMap[gearbox.maxGearIndex]
  if map and map[idx] ~= nil then return map[idx] end
  if idx > gearbox.maxGearIndex then return 0 end  -- no gate there: neutral, not top gear
  return idx
end

local function restoreEngine()
  engine.idleAVOverwrite, engine.maxIdleThrottleOverwrite, engine.idleControllerP = 0, 0, origP
  engineHeld = false
end

-- Drop every aid output and state (mode/assistant switch, reset, re-init, unload). The brake needs nothing:
-- the controller rewrites electrics.values.brake from the pedal every frame.
local function releaseAids()
  if engineHeld then restoreEngine() end
  if limiterHeld then engine:resetTempRevLimiter() limiterHeld = false end
  hsa.level, rm.on, hang.armed, hang.t = 0, false, false, 0
  rm.gear = gearbox and gearbox.gearIndex or 0
end

local function updateAids(dt, pedal, ratio)
  local ev = electrics.values
  local thr = min(max(input.throttle or 0, 0), 1)  -- driver pedals as the controller reads them (L459-460)
  local brk = min(max(input.brake or 0, 0), 1)
  local quiet = thr <= cfg.aidThrottle             -- above this the driver owns the engine
  local speed = abs(ev.wheelspeed or 0)
  local gear = gearbox.gearIndex
  local running = engine and engine.ignitionCoef > 0 and not engine.isStalled and not engine.isDisabled
  local engineAV = engine and engine.outputAV1 or 0

  -- 1) Hill-start assist: keep the brake applied after the pedal is released, then fade it out.
  if cfg.hsaTime then
    if brk > 0.05 then  -- on the brake: arm (or stay armed) while stopped on a slope, in gear, clutch down
      local z = obj:getDirectionVector().z         -- + = nose up
      local uphill = gear > 0 and z or -z          -- in reverse, nose down is uphill
      if gear ~= 0 and ratio < 0.5 and uphill > cfg.hsaSlope and speed < (hsa.level > 0 and 0.5 or 0.1) then
        hsa.level, hsa.t, hsa.fade = max(hsa.level, brk), 0, 1  -- hold at least the pressure that held the car
      else
        hsa.level = 0
      end
    elseif hsa.level > 0 then
      hsa.t = hsa.t + dt
      if gear == 0 or speed > 1 or engineAV > cfg.hsaMaxRPM * RPM then
        hsa.level = 0                              -- neutral, driven/rolled away, or over-revved: drop at once
      elseif hsa.fade < 1 or hsa.t >= cfg.hsaTime or (clutch.torqueDiff or 0) > cfg.hsaDriveTorque
          or (not quiet and ratio > 0.2) then      -- time up, the clutch is pulling, or throttle with the clutch biting
        hsa.fade = hsa.fade - dt / cfg.hsaRamp
        if hsa.fade <= 0 then hsa.level = 0 end
      end
    end
    if hsa.level > 0 then ev.brake = max(ev.brake or 0, hsa.level * hsa.fade) end
  end

  -- 2) Rev-match: a forward gear was just engaged with the clutch in and needs more revs than the engine has
  --    (a downshift, or an upshift so slow the revs fell below the new gear, which Honda also matches).
  --    Hold its input-shaft speed until the clutch comes up.
  if gear ~= rm.gear then
    rm.gear, rm.t = gear, 0
    rm.on = (cfg.revMatch and revMatchOn and running and gear > 0 and ratio < 0.5 and quiet
      and gearbox.outputAV1 * gearbox.gearRatio > engineAV + cfg.rmMargin * RPM) or false
  end
  local target, cap, p = 0, 0, origP
  if rm.on then
    rm.t = rm.t + dt
    if ratio >= 0.5 or not quiet or not revMatchOn or not running or rm.t > cfg.rmTime then
      rm.on = false                                -- clutch up, driver on the throttle, switched off, or timed out
    else
      target, cap, p = min(gearbox.outputAV1 * gearbox.gearRatio, engine.maxAV), 1, cfg.aidP
    end
  end

  -- 3) Rev hang: after a lift, revs may fall no faster than hangRate while the clutch is in.
  if cfg.hangRate then
    if thr > 0.2 then
      hang.armed = true                            -- driving on the throttle
    elseif hang.armed and thr < 0.02 then
      hang.armed, hang.t, hang.av = false, cfg.hangTime, engineAV  -- full lift: floor starts at the current revs
    end
    if hang.t > 0 then
      hang.t, hang.av = hang.t - dt, hang.av - cfg.hangRate * RPM * dt
      if not quiet or not running or hang.av <= engine.idleAV then
        hang.t = 0                                 -- back on the throttle, stalled, or down to idle
      elseif ratio < 0.5 or gear == 0 then         -- declutched: the engine is free to fall, so hold it up
        target, cap, p = max(target, hang.av), max(cap, cfg.hangThrottle), cfg.aidP
      end
    end
  end

  -- 4) Anti-stall idle-up: in gear, clutch at least biting, crawling, throttle off.
  if cfg.idleUp and running and quiet and gear ~= 0 and ratio > 0.1 and speed < cfg.idleUpSpeed then
    target, cap = max(target, engine.idleAV + cfg.idleUp * RPM), max(cap, cfg.idleUpThrottle)
  end

  if target > 0 then
    engine.idleAVOverwrite, engine.maxIdleThrottleOverwrite, engine.idleControllerP = target, cap, p
    engineHeld = true
  elseif engineHeld then
    restoreEngine()
  end

  -- 5) Launch control: clutch floored + throttle > 0.8 at a standstill pins revs; clears once the clutch locks.
  if cfg.launchRPM and launchOn and running then
    if not limiterHeld and gear > 0 and speed < 0.5 and pedal > 0.9 and thr > 0.8 then
      engine:setTempRevLimiter(cfg.launchRPM * RPM)
      limiterHeld = true
    elseif limiterHeld and (ratio > 0.95 or thr < 0.1 or gear <= 0) then
      engine:resetTempRevLimiter()
      limiterHeld = false
    end
  elseif limiterHeld then
    engine:resetTempRevLimiter()
    limiterHeld = false
  end
end

local nextSettingsCheck, lastCalibration = 0, nil

local function readPedalSettings()
  local setup = jsonReadFile and jsonReadFile('settings/manual_realism/clutch.json')
  if type(setup) ~= 'table' then setup = {} end
  local first, full = tonumber(setup.releaseAtFirstGrip), tonumber(setup.releaseAtFullGrip)
  local personal = first ~= nil and full ~= nil and first >= 0 and full <= 1 and first < full
  cfg.pedalMidpoint = nil
  if personal then
    cfg.biteStart, cfg.biteWidth = first, full - first
    local midpoint = tonumber(setup.pedalMidpoint)
    if midpoint and midpoint > 0.02 and midpoint < 0.98 then cfg.pedalMidpoint = midpoint end
  else
    cfg.biteStart, cfg.biteWidth = stockBiteStart, stockBiteWidth
  end
  local calibration = setup.calibrationId or false
  if calibration ~= lastCalibration and playerInfo and playerInfo.anyPlayerSeated then
    local report = {id = setup.calibrationId, model = carName, profile = clutchProfileName,
                    firstGripPedal = pedalReading(1 - cfg.biteStart, cfg.pedalMidpoint),
                    fullGripPedal = pedalReading(1 - cfg.biteStart - cfg.biteWidth, cfg.pedalMidpoint),
                    personal = personal}
    -- Atomic rename is unavailable in vehicle Lua. The viewer retries an incomplete read.
    local ok, written = pcall(jsonWriteFile, 'temp/clutch_viewer_ack.json', report, false)
    if ok and written then lastCalibration = calibration end
  end
end

local function updateGFX(dt)
  if playerInfo and playerInfo.anyPlayerSeated then
    nextSettingsCheck = nextSettingsCheck - dt
    if nextSettingsCheck <= 0 then
      nextSettingsCheck = 0.5
      readPedalSettings()
    end
  end
  if powertrain.getDevice("gearbox") ~= seenGearbox then releaseAids() detect() end  -- powertrain fell back to a full init
  local ev = electrics.values
  if not clutch or autoClutch or ev.gearboxMode ~= "realistic" then
    lastRatio = ev.clutchRatio or 1  -- follow vanilla so switching modes never jumps
    releaseAids()                    -- aids exist only with the real clutch
    return
  end
  local pedal = ev.clutchOverride or min(max(input.clutch or 0, 0), 1)  -- exactly what the controller used (L461)
  local sequential = gearbox.type == "sequentialGearbox"
  if sequential and ev.clutchRatio ~= nil and abs(ev.clutchRatio - (1 - pedal)) > 0.00001 then
    lastRatio = ev.clutchRatio  -- the sequential controller currently owns the clutch during the shift
    return
  end
  local ratio = pedalToRatio(pedal, cfg)
  if cfg.cdvRate and ratio > lastRatio then
    ratio = min(ratio, lastRatio + cfg.cdvRate * dt)  -- delay valve: slows engagement only
  end
  lastRatio = ratio
  ev.clutchRatio = ratio      -- read by frictionClutch.updateTorque (L84) on every physics step until next frame
  ev.clutch = 1 - ratio       -- keep the vanilla relation (L550) for UI/OutGauge; raw pedal stays in clutch_input
  if clutch.electricsClutchRatioName then ev[clutch.electricsClutchRatioName] = ratio end
  clutch.clutchRatio = ratio  -- what the shift-acceptance check reads (manualGearbox.lua L226); physics sets the same
  if not sequential then updateAids(dt, normalizedPedal(pedal, cfg.pedalMidpoint), ratio) end
end

local function onExtensionLoaded()
  carName = v.data.model or (v.data.vehicleDirectory or ""):match("/vehicles/([^/]+)") or "?"
  local entry = CARS[carName:lower()]
  local over = type(entry) == "table" and entry or {}
  profileName = over.profile or (type(entry) == "string" and entry) or "default"
  cfg = {}
  for _, src in ipairs({PROFILES.default, PROFILES[profileName] or {}, over}) do
    for k, val in pairs(src) do cfg[k] = val end
  end
  clutchProfileName = configuredClutchProfile() or profileName
  if clutchProfileName ~= profileName then
    local curve = PROFILES[clutchProfileName]
    cfg.biteStart, cfg.biteWidth, cfg.cdvRate = curve.biteStart, curve.biteWidth, curve.cdvRate
  end
  stockBiteStart, stockBiteWidth = cfg.biteStart, cfg.biteWidth
  M.cfg, M.clutchProfile = cfg, clutchProfileName
  detect()
  if not gearbox then
    log("D", "manualRealism", carName .. ": no supported gearbox with a friction clutch, unloading")
    return false
  end
  autoClutch = settings.getValue("autoClutch", true, playerInfo.persona)
  readPedalSettings()
  lastRatio = electrics.values.clutchRatio or 1
  rm.gear = gearbox.gearIndex

  local mc = controller.mainController
  if gearbox.type == "manualGearbox" and mc and mc.shiftToGearIndex and not origShift then
    origShift = mc.shiftToGearIndex
    wrappedShift = function(idx) return origShift(mapGear(idx)) end
    mc.shiftToGearIndex = wrappedShift
  end

  local map = cfg.slotMap and cfg.slotMap[gearbox.maxGearIndex]
  log("I", "manualRealism", string.format("car=%s profile=%s clutchProfile=%s biteStart=%.3f biteWidth=%.3f cdvRate=%s synchroRate=%s gears=%d slotMap=%s autoClutch=%s",
    carName, profileName, clutchProfileName, cfg.biteStart, cfg.biteWidth, tostring(cfg.cdvRate), tostring(cfg.synchroRate),
    gearbox.maxGearIndex, map and "on" or "off", tostring(autoClutch)))
  log("I", "manualRealism", string.format("aids: hsaTime=%s revMatch=%s hangRate=%s idleUp=%s launchRPM=%s engine=%s",
    tostring(cfg.hsaTime), tostring(cfg.revMatch), tostring(cfg.hangRate), tostring(cfg.idleUp), tostring(cfg.launchRPM),
    engine and "yes" or "none"))
end

local function onExtensionUnloaded()
  releaseAids()
  local mc = controller.mainController
  if mc and origShift and mc.shiftToGearIndex == wrappedShift then mc.shiftToGearIndex = origShift end
  origShift, wrappedShift = nil, nil
end

M.onExtensionLoaded = onExtensionLoaded
M.onExtensionUnloaded = onExtensionUnloaded
M.onPlayersChanged = function(seated)
  if seated then lastCalibration, nextSettingsCheck = nil, 0 end
end
M.updateGFX = updateGFX
M.onReset = function() lastRatio = 1 releaseAids() end
M.onSettingsChanged = function() autoClutch = settings.getValue("autoClutch", true, playerInfo.persona) end
M.physicalPedal = function(raw) return normalizedPedal(raw, cfg.pedalMidpoint) end
M.pedalToRatio = pedalToRatio  -- for the console and offline tests
local function say(what, on)
  guihooks.message("manualRealism: " .. what .. (on and " on" or " off"), 3, "manualRealism")
  return on
end
M.toggleRevMatch = function() revMatchOn = not revMatchOn return say("rev-match", revMatchOn) end
M.toggleLaunch = function() launchOn = not launchOn return say("launch control", launchOn) end
M.PROFILES = PROFILES
M.cfg = cfg

return M

--[[ In-game checks for the driver aids (cannot be checked offline). Realistic gearbox, clutch assistant OFF,
Throttle assistant either way. Vehicle Lua console: print(powertrain.getDevice("mainEngine").idleAVOverwrite),
print(electrics.values.brake).
 1. Slope sign: facing up a known hill, print(obj:getDirectionVector().z) must be > 0. If negative, flip `uphill`.
 2. Hill start (bastion): stop nose-up on a > 4 deg hill, 1st, clutch down, brake, then release the brake. The car
    holds ~2 s (brake lights on), then rolls back gently over ~0.3 s. Again, bringing the clutch up within 2 s: the
    hold lets go as the clutch pulls, with no rollback and no bog. Same in reverse facing downhill. Flat: no hold.
 3. Rev-match (bastion, vivace): 4th at ~3000 rpm, clutch in, lever to 3rd and wait: the tach rises to the 3rd-gear
    rpm in ~0.2-0.3 s and tracks road speed; clutch up: no lurch, idle back to normal. Press the throttle mid-blip:
    the engine follows your foot. Normal upshifts never blip. manualRealism.toggleRevMatch() switches it off/on.
    If the needle hunts or overshoots, lower aidP; if it sits short of the target, raise it.
 4. Rev hang (bastion): full throttle in 2nd to ~6000, lift and clutch in: revs fall at ~1500 rpm/s instead of
    ~3000+; a quick upshift gives a small forward lurch. Lifting with the clutch out changes nothing. Tune
    hangRate/hangTime against an onboard video of the real car.
 5. Anti-stall (sunburst2, covet): 1st, no throttle, ease the clutch out: idle rises ~150 rpm and the car creeps
    without stalling; dumping the clutch must still stall it.
 6. Launch (bastion): manualRealism.toggleLaunch(); stopped in 1st, clutch floored, full throttle: revs pinned at
    ~4000; let the clutch out: the limiter clears once the clutch locks. Check it does not interfere with ESC.
 7. Inert: turn the clutch assistant on, or switch to arcade: none of the above. Ctrl+R and vehicle reset leave a
    normal idle (no stuck raised idle, no held brake).
]]
