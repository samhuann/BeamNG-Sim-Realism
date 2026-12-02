-- steeringCharacter: per-car power-steering character (EPAS / hydraulic / manual rack) in the steering
-- force feedback of BeamNG.drive 0.40.6. Vehicle extension in lua/vehicle/extensions/auto/, so it loads
-- for every vehicle; its global name is the bare file name, "steeringCharacter"
-- (common/extensions.lua L747 loadAtRoot(file, "") -> L680-685).
--
-- For cars listed in CARS, on every physics step (2 kHz) it
--   1. reads the native rack term vanilla is about to turn into force,
--   2. sets hydros.wheelPowerSteeringCoef = 0 so the vanilla term (and any vanilla power-steering gain) drops out,
--   3. sends its own reshaped torque through hydros.setExternalForce (the path EnvyFFB uses).
-- Unknown cars, AI driving, FFB off, the kill switch, a missing hook field, another testHook user or
-- EnvyFFB all leave vanilla untouched, or put it back exactly as it was.
--
-- Console (vehicle Lua):  steeringCharacter.setEnabled(false) / (true),  steeringCharacter.status()
-- All vehicles (GE Lua):  be:queueAllObjectLua("if steeringCharacter then steeringCharacter.setEnabled(false) end")
-- The switch lasts until the vehicle is respawned or its Lua reloaded.
--
-- Source facts (0.40.6.0.312033, read-only game Lua; L = line in that file). This uses hydros.testHook, a
-- test interface, not a documented API: a game update can move it. The watchdog in updateGFX logs once if
-- the hook stops being called; vanilla FFB is then simply left alone.
--  hydros.lua
--   * L213 forceAtWheel = wheelFFBForceCoefCurrent * (vehicleFFBForceCoef * wheelDispl * wheelPowerSteeringCoef + externalForce).
--     With wheelPowerSteeringCoef = 0 it is C * externalForce, so we pass T * FFmax / (Tmax * C).
--   * L212 FFBcalc only runs when FFBID >= 0 and playerInfo.anyPlayerSeated.
--   * L16 wheelPowerSteeringCoef is public (default 1) and read live at L213. L134-136 + L779 setExternalForce.
--   * L44 + L604-606 vehicleFFBForceCoef = 1.2 * v.data.input.FFBcoef (stays 1.2 if the car has none).
--   * L436-442 + L461-470 update(): shDif = sum(commanded) - sum(actual) over intact steering hydros, then
--     M.testHook(dtSim, simWheelPos/n, hydroPos/n) right before FFBcalc(shDif/n, ...). So simPos - hydroPos in
--     the hook equals wheelDispl. The 1st return value is runFFBCalc (must be true or vanilla FFB stops);
--     the 2nd is assigned to hydroPos and never used again.
--   * L424 + L430 the hook only runs while FFBHydrosExist (set by onFFBConfigChanged L522; false in
--     vibration mode L560-562). With FFBID < 0 or nobody seated it still runs, with zeros.
--   * L15 + L393-394 wheelFFBForceCoefCurrent = lerp(forceCoef/10 if lowspeedCoef, forceCoef, speed/(5 km/h)),
--     updated per frame; L396-398 it is 0 while the AI drives.
--   * L38 + L391 curForceLimit (spike preventer, ramps up after spawn, <= wheelFFBForceLimit); L402 it is 0
--     with no intact steering hydro. L17 + L543 wheelFFBForceLimit from Safety/Current torque.
--   * L544 torqueCurrent = binding "Current torque" (N m selected in the wheel software), 100 if unset.
--   * L8 FFmax = 10 (= 100 % device torque). L11 enableVibration.
--   * L253 damping adds +c*delta and L262-267 the soft lock pushes +sign(pos): positive force resists
--     positive position and motion, so a resistive drag is +F*tanh(omega).
--   * L21 + L253 vanilla's own model damping is capped at 5 FFmax units per input unit/s.
--   * L222-235 after us vanilla still applies smoothing, the side-g term, compression and the response curve.
--  controller/powerSteering.lua L22-28 (updateGFX), L30-32 (reset), L47 (init) write
--   hydros.wheelPowerSteeringCoef. We zero it each physics step and remember the last value they wrote.
--  main.lua L73-84 onPhysicsStep: hydros.update (L80) runs before the extensions' onPhysicsStep (L83), so
--   testHook is the only per-step point before FFBcalc. L99 extension updateGFX runs before hydros.updateGFX
--   (L100). L327 loads lua/vehicle/extensions/auto. L454 onReset hook, L466 controller.reset.
--  extensions/inputTests.lua L475 takes hydros.testHook for BeamNG's latency tests and sets it to nil
--   afterwards (L44, L51, L478). We never chain onto another hook: we step aside and re-hook when it is nil.
--  ai.lua L6211-6213 + L6260 isDriving(). input.lua L43 + L148-183 v.data.input.steeringWheelLock
--   (degrees per unit of steering input, default 450). electrics airspeed / wheelspeed are m/s (used so at hydros L393).
--  common/extensions.lua L608-611 onExtensionLoaded returning false unloads; L240-241 calls onExtensionUnloaded.
--  Car name: v.data.model is the vehicle folder name (common/jbeam/loader.lua L110, L269), as in manualRealism.lua.
--
-- Recommended companion settings (round2_steering_ffb_realism.md Q4-Q5; these are global, not per car):
--  * Binding "Smoothing" 30-50. At 100 (about 9 Hz) every car already feels like a filtered EPAS; at 30-50 the
--    hydraulic and manual profiles pass kickback and the EPAS profiles do their own filtering.
--  * "Current torque" = the base's max N m as set in its software (MOZA R5 = 5.5), "Safety torque" <= that.
--    The mod reads Current torque to turn the N m below into device %; unset, it assumes TMAX_DEFAULT.
--    With Current torque set, the FFB Graph app reads in N m.
--  * "Side acceleration" (gforceCoef) 0. "Reduce strength while parked" (lowspeedCoef) on.
--  * Response curve off (linear): the knee/lin below already make the torque degressive. Without this mod,
--    the notes' x^0.6 curve is responseCorrected = true with
--    [[0.251,0.1],[0.381,0.2],[0.577,0.4],[0.736,0.6],[0.875,0.8],[1,1]]. Using both applies the shape twice
--    (if you keep the curve, set lin = 1 in the profiles you drive).
--  * Strength (forceCoef): on a steady ~0.3 g sweeper at ~100 km/h aim for ~2.7 N m "At wheel" on the FFB Graph,
--    then trim per car with `gain`. Keep cornering peaks <= ~70 % of the limit so "FFB Clipping" stays dark.
--  * Leave the car's vanilla "Power Steering" part empty (the mod overrides it while active anyway).
--  * Keep the base's own friction at ~5 % (zero-latency stiction, see MAX_DRAG_SLOPE). Don't run EnvyFFB too
--    (both drive setExternalForce; this mod stands down if EnvyFFB is loaded).

local M = {}

-- Profiles. Torques are N m at YOUR rim (the notes scale real-car figures by 0.757 for a 280 mm rim);
-- starting values from round2_steering_ffb_realism.md Q4, to be calibrated in game.
--   type    "epas" | "hydraulic" | "manual"; "vanilla" = do nothing
--   gPark   rack-force gain at parking speed (more assist = lighter); rises to 1 between v1 and v2 (km/h)
--   gain    on-centre slope on the native rack torque (per-car strength calibration; 1 = vanilla)
--   knee    N m where the on-centre build flattens (about 0.1 g once calibrated)
--   lin     slope beyond the knee / on-centre slope (0.25-0.5 real power steering; 1 = no knee)
--   fc, h   EPAS road-detail low-pass: corner in Hz (0 = off) and the share of detail kept above it
--   fric    column and gear friction, N m, as a drag that is zero at rest (see MAX_DRAG_SLOPE)
--   scrub   extra parking drag at standstill, N m, faded out by vScrub km/h
local PROFILES = {
  default      = {type = "vanilla"},
  mustang_s650 = {type = "epas",      gPark = 0.55, v1 = 10, v2 = 100, gain = 1, knee = 1.6, lin = 0.25, fc = 8,  h = 0.15, fric = 1.0, scrub = 2.4, vScrub = 15},  -- Normal mode; "light and dead"
  type_r_fl5   = {type = "epas",      gPark = 0.6,  v1 = 10, v2 = 90,  gain = 1, knee = 1.8, lin = 0.35, fc = 12, h = 0.4,  fric = 0.7, scrub = 2.2, vScrub = 15},  -- Sport; +R: gain x1.15, lin 0.4, h 0.5
  civic_si_fe1 = {type = "epas",      gPark = 0.6,  v1 = 10, v2 = 90,  gain = 1, knee = 1.6, lin = 0.3,  fc = 10, h = 0.3,  fric = 0.8, scrub = 2.0, vScrub = 15},  -- dual-pinion EPS
  focus_st     = {type = "epas",      gPark = 0.6,  v1 = 10, v2 = 90,  gain = 1, knee = 1.7, lin = 0.3,  fc = 10, h = 0.3,  fric = 0.9, scrub = 2.2, vScrub = 15},
  fiesta_st    = {type = "epas",      gPark = 0.6,  v1 = 10, v2 = 90,  gain = 1, knee = 1.6, lin = 0.35, fc = 12, h = 0.45, fric = 0.8, scrub = 1.8, vScrub = 15},
  miata_nd     = {type = "epas",      gPark = 0.6,  v1 = 10, v2 = 90,  gain = 1, knee = 1.4, lin = 0.3,  fc = 10, h = 0.3,  fric = 1.2, scrub = 1.6, vScrub = 15},  -- ND1; ND3 fric 0.8
  gr86         = {type = "epas",      gPark = 0.6,  v1 = 10, v2 = 90,  gain = 1, knee = 1.6, lin = 0.35, fc = 12, h = 0.4,  fric = 0.8, scrub = 1.8, vScrub = 15},
  s2000        = {type = "epas",      gPark = 0.6,  v1 = 10, v2 = 90,  gain = 1, knee = 1.6, lin = 0.4,  fc = 12, h = 0.5,  fric = 0.8, scrub = 1.8, vScrub = 15},  -- AP1 EPS
  boxster_986  = {type = "hydraulic", gPark = 0.85, v1 = 0,  v2 = 30,  gain = 1, knee = 2.2, lin = 0.55, fc = 0,  h = 1,    fric = 0.6, scrub = 2.6, vScrub = 15},
  e36          = {type = "hydraulic", gPark = 0.85, v1 = 0,  v2 = 30,  gain = 1, knee = 2.2, lin = 0.5,  fc = 0,  h = 1,    fric = 0.6, scrub = 2.6, vScrub = 15},
  e30          = {type = "hydraulic", gPark = 0.85, v1 = 0,  v2 = 30,  gain = 1, knee = 2.4, lin = 0.55, fc = 0,  h = 1,    fric = 0.7, scrub = 2.8, vScrub = 15},
  ae86         = {type = "manual",    gPark = 1,    v1 = 0,  v2 = 0,   gain = 1, knee = 1,   lin = 1,    fc = 0,  h = 1,    fric = 0.5, scrub = 3.5, vScrub = 15},  -- no assist; 4.0 N m total cap (73 % of 5.5)
}

-- Vehicle folder (lower-case) -> profile name, or a table {profile = name, <per-car overrides>}.
-- type_r_fl5, miata_nd and ae86 have no vanilla stand-in: add your mod's folder, e.g. myae86 = "ae86".
local CARS = {
  bastion = "mustang_s650", vivace = "civic_si_fe1", covet = "fiesta_st", sunburst2 = "focus_st",
  sbr = "boxster_986", bx = "s2000",
  etki = "e36", etkc = "e36", etk800 = "e36",     -- ETK = BMW analogues (hydraulic)
  moonhawk = "e30", barstow = "e30",              -- 1970s US hydraulic boxes: nearest hydraulic profile
  -- installed mods
  bmw_e36 = "e36", mate30 = "e30",
  tgr2020 = "gr86",                               -- A90 Supra: EPAS; nearest EPAS profile
  ["205jp"] = "e30", estr34 = "e36",              -- hydraulic
  matcharger = "e30", cocacharger = "e30",        -- 1960s hydraulic boxes
}

local TAG = "steeringCharacter"
local FFMAX = 10              -- hydros.lua L8
local TMAX_DEFAULT = 5.5      -- N m at 100 % output when the binding's "Current torque" is unset (MOZA R5)
-- Drag shape: F * tanh(omega * MAX_DRAG_SLOPE / F), omega in deg/s at the rim. It is zero at rest and always
-- opposes motion, so it can only remove energy. Its slope near zero is capped because the game sees the rim
-- about a frame + USB + FFB-send period late (~20-30 ms), and a steep velocity drag applied that late shoves a
-- hands-off rim back and forth. Linear delay analysis (J dw/dt = -c w(t - T)) is stable for c < pi J / (2 T):
-- 0.01 N m per deg/s keeps that for rim + rotor inertia >= 0.011 kg m^2 at T = 30 ms, and is about 2x vanilla's
-- own damping cap (hydros L21/L253: 0.005 N m per deg/s at 5.5 N m and 540 deg). So the friction here is a
-- soft drag; crisp stiction has to come from the base's own (zero-latency) friction setting.
local MAX_DRAG_SLOPE = 0.01

local min, max, abs, tanh = math.min, math.max, math.abs, math.tanh

local cfg = PROFILES.default
local carName, profileName = "?", "default"
local enabled = true          -- console kill switch
local installed = false       -- hydros.testHook is our hook
local active = false          -- shaping allowed this frame (decided in updateGFX)
local taken = false           -- we currently own wheelPowerSteeringCoef / externalForce
local psVanilla = 1           -- last wheelPowerSteeringCoef written by anyone but us
local lp, prevSim = 0, nil    -- EPAS low-pass state; previous rack command (input space)
local kv, tau, a, b, knee, keep = 1.2, 0, 1, 0, 1, 1
local tmax, lock, sched, drag, dragSlope = TMAX_DEFAULT, 450, 1, 0, 0
local calls, silent = 0, 0
local warned = {}

local function warnOnce(key, msg)
  if not warned[key] then
    warned[key] = true
    log("W", TAG, carName .. ": " .. msg)
  end
end

local function smoothstep(lo, hi, x)
  if hi <= lo then return x >= hi and 1 or 0 end
  local t = min(max((x - lo) / (hi - lo), 0), 1)
  return t * t * (3 - 2 * t)
end

local function release()  -- hand the force back to vanilla
  if taken then
    hydros.wheelPowerSteeringCoef = psVanilla
    hydros.setExternalForce(0)
    taken = false
  end
  lp, prevSim = 0, nil
end

-- One physics step, inside hydros.update just before FFBcalc. No allocations.
local function step(dt, simPos, hydroPos)
  local C = hydros.wheelFFBForceCoefCurrent
  if not active or C <= 0 or dt <= 0 then return release() end
  local ps = hydros.wheelPowerSteeringCoef
  if not taken or ps ~= 0 then psVanilla = ps end              -- written by vanilla / the powerSteering controller
  local tnat = C * kv * (simPos - hydroPos) * tmax / FFMAX       -- N m vanilla would send (L213 with coef 1)
  local tast = sched * (knee * tanh(a * tnat / knee) + b * tnat) -- speed-scheduled degressive assist
  lp = lp + (tast - lp) * dt / (tau + dt)                        -- tau = 0: lp = tast
  local t = lp + keep * (tast - lp)                              -- EPAS: only `keep` of the detail above fc
  local w = prevSim and (simPos - prevSim) * lock / dt or 0      -- rim speed, deg/s
  prevSim = simPos
  t = t + drag * tanh(w * dragSlope)                             -- friction + parking scrub, resists motion
  local lim = hydros.curForceLimit * tmax / FFMAX
  t = max(-lim, min(lim, t))
  hydros.wheelPowerSteeringCoef = 0
  hydros.setExternalForce(t * FFMAX / (tmax * C))
  taken = true
end

local function hook(dt, simPos, hydroPos)
  calls = calls + 1
  local ok, err = pcall(step, dt, simPos, hydroPos)
  if not ok then
    enabled, active, installed = false, false, false
    pcall(release)
    if hydros.testHook == hook then hydros.testHook = nil end
    warnOnce("error", "error, steering FFB back to vanilla: " .. tostring(err))
  end
  return true, hydroPos  -- runFFBCalc: always let vanilla compute and send
end

local function updateGFX(dt)
  if hydros.testHook ~= hook then  -- removed or replaced (inputTests L475/L478), or not hooked yet
    if installed then release(); installed = false end
    if hydros.testHook == nil and enabled then hydros.testHook = hook; installed = true end
  end
  local envy = rawget(_G, "EnvyFFB") ~= nil
  if envy then warnOnce("envy", "EnvyFFB is loaded and also drives setExternalForce; standing down") end
  active = enabled and installed and not envy and hydros.getFFBID() >= 0 and hydros.enableFFB ~= false
    and not hydros.enableVibration and playerInfo.anyPlayerSeated and not ai.isDriving()
  if not active then
    release()
    calls, silent = 0, 0
    return
  end

  local tc = hydros.torqueCurrent
  tmax = (type(tc) == "number" and tc > 0 and tc < 50) and tc or TMAX_DEFAULT
  lock = v.data.input and v.data.input.steeringWheelLock or 450
  local ev = electrics.values
  local kmh = max(ev.airspeed or 0, abs(ev.wheelspeed or 0)) * 3.6   -- same speed as hydros L393
  sched = cfg.gPark + (1 - cfg.gPark) * smoothstep(cfg.v1, cfg.v2, kmh)
  drag = cfg.fric + cfg.scrub * (1 - smoothstep(0, cfg.vScrub, kmh))
  dragSlope = drag > 0 and MAX_DRAG_SLOPE / drag or 0

  if calls == 0 and dt > 0 then  -- watchdog: FFB is on but hydros.update never called us
    silent = silent + dt
    if silent > 2 then warnOnce("nohook", "hydros.testHook is not being called (game update?); steering FFB stays vanilla") end
  else
    silent = 0
  end
  calls = 0
end

local function onExtensionLoaded()
  carName = v.data.model or (v.data.vehicleDirectory or ""):match("/vehicles/([^/]+)") or "?"
  local entry = CARS[carName:lower()]
  local over = type(entry) == "table" and entry or {}
  profileName = over.profile or (type(entry) == "string" and entry) or "default"
  cfg = {}
  for _, src in ipairs({PROFILES[profileName] or PROFILES.default, over}) do
    for k, val in pairs(src) do cfg[k] = val end
  end
  cfg.profile = nil
  M.cfg = cfg
  if cfg.type == "vanilla" then
    log("D", TAG, carName .. ": no steering profile, vanilla FFB left alone")
    return false
  end
  if not (type(hydros) == "table" and type(hydros.setExternalForce) == "function" and type(hydros.getFFBID) == "function"
      and type(hydros.wheelPowerSteeringCoef) == "number" and type(hydros.wheelFFBForceCoefCurrent) == "number"
      and type(hydros.curForceLimit) == "number" and (hydros.testHook == nil or type(hydros.testHook) == "function")) then
    log("W", TAG, carName .. ": hydros fields this mod needs are missing (game update?); vanilla FFB left alone")
    return false
  end

  kv = 1.2 * (v.data.input and v.data.input.FFBcoef or 1)  -- = vehicleFFBForceCoef (hydros L44, L604-606)
  tau = (cfg.fc or 0) > 0 and 1 / (2 * math.pi * cfg.fc) or 0
  keep = tau > 0 and cfg.h or 1
  knee = max(cfg.knee or 1, 1e-3)
  a, b = cfg.gain * (1 - cfg.lin), cfg.gain * cfg.lin
  psVanilla = hydros.wheelPowerSteeringCoef
  log("I", TAG, string.format("car=%s profile=%s type=%s gPark=%.2f %g-%g km/h gain=%.2f knee=%.2f lin=%.2f fc=%g h=%.2f fric=%.2f scrub=%.2f",
    carName, profileName, cfg.type, cfg.gPark, cfg.v1, cfg.v2, cfg.gain, cfg.knee, cfg.lin, cfg.fc, keep, cfg.fric, cfg.scrub))
end

local function onExtensionUnloaded()
  if type(hydros) == "table" then
    release()
    if hydros.testHook == hook then hydros.testHook = nil end
  end
  installed, active = false, false
end

local function setEnabled(on)
  enabled = on ~= false
  if not enabled then
    active = false
    release()
    if hydros.testHook == hook then hydros.testHook = nil end
    installed = false
  end
  log("I", TAG, carName .. (enabled and ": enabled" or ": disabled, steering FFB back to vanilla"))
  return enabled
end

local function status()
  local s = string.format("car=%s profile=%s enabled=%s hooked=%s active=%s owning=%s Tmax=%.2f Nm assist=%.2f drag=%.2f Nm vanillaPS=%.2f",
    carName, profileName, tostring(enabled), tostring(installed), tostring(active), tostring(taken), tmax, sched, drag, psVanilla)
  log("I", TAG, s)
  return s
end

M.onExtensionLoaded = onExtensionLoaded
M.onExtensionUnloaded = onExtensionUnloaded
M.updateGFX = updateGFX
M.onReset = function() lp, prevSim = 0, nil end
M.setEnabled = setEnabled
M.status = status
M.PROFILES = PROFILES
M.CARS = CARS
M.cfg = cfg

return M
