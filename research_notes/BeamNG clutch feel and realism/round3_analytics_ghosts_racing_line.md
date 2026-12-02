# Round 3: Lap timer, physical ghost of your best lap, driving analytics and racing line for BeamNG.drive 0.40.6

Scope note (2026-12-02). Priorities given mid-task by the coordinator: (1) MUST-HAVE: race your own best lap as a ghost that is the actual car (same model and config) driven by real game physics, auto-restarting each lap and replaced when you set a new best; (2) MUST-HAVE: an easy lap timer with start/finish and sectors you can place on any map (including the Nordschleife port), current/best lap and live delta; (3) everything else (analytics tools, racing-line optimisers) kept brief.

Path shorthands used in citations below:
- `GAME/` = `<BeamNG install>/` (the user's installed 0.40.6; `integrity.json` reports "buildbot 312033"). Read-only inspection; the game was not launched or modified.
- `USER/` = the BeamNG user folder. On this Mac it is `<BeamNG user folder>/` (observed on disk; contains `mods/`). On Windows the same layout lives under `%LOCALAPPDATA%\BeamNG\BeamNG.drive\current\` (inferred from the Wine bottle mirroring the Windows path; not checked on a Windows PC).
- Mod zips downloaded for code reading into `<scratch>/analytics/` (Ghost Racer Enhanced 2.19.8, BeamLap 0.1.275).

Nothing below was tested in-game. Everything that is a Lua mod runs inside the Windows game binary, so it behaves the same under CrossOver on the Mac and on the friend's Windows PC unless noted.

---

## Q1 (MUST-HAVE). Can you race a ghost of your own best lap that is the ACTUAL car with real physics? What exists, and what is the best route to build it?

### Takeaway
Nothing released does this today: both maintained ghost mods (Ghost Racer Enhanced, Ghost Racer Replay) and BeamLap draw a visual ghost (wireframe, static mesh, a teleported frozen shell, or a mini-map arrow), and vanilla 0.40 has no ghost feature at all. But vanilla 0.40 ships every building block for a physical ghost: the Script AI recorder/follower records the player's car as time-stamped positions and makes a second, normally simulated car drive that path at the recorded timing, with an optional built-in "AI Assistant" thruster nudge that holds it to centimetre accuracy. BeamNG itself uses exactly that combination to replay player recordings for mission testing. Recommended route: clone the player's car, ghost its collisions, make it translucent, and on every start/finish crossing reset it to the line with the recorded flying-start speed and call `ai.startFollowing(bestLap, nil, nil, "alwaysReset", externalForce)`.

### Cited Findings

**What exists (mods and vanilla)**
- Ghost Racer Enhanced 2.19.8 (author flintt, last update Sep 9, 2026, "Currently developed for BeamNG.drive 0.39") states: "A Ghost is a lightweight visual replay rather than a second physical vehicle, so it does not participate in collisions or BeamNG's soft-body simulation", and "Ghosts do not reproduce suspension movement, body deformation, or collisions." — [Ghost Racer Enhanced resource page](https://www.beamng.com/resources/ghost-racer-enhanced.39196/)
- The author replied to a review (Sep 2026) that wheels and a transparent body would require "a physically-accurate car body, but the performance overhead is so high that it's practically unusable", so they use a DAE/static mesh. — [Ghost Racer Enhanced reviews on resource page](https://www.beamng.com/resources/ghost-racer-enhanced.39196/)
- Its optional "native vehicle" ghost body is a spawned car that is frozen and teleported every frame: the code comment says setFreeze "is NOT a physics freeze… What actually holds a Ghost on its replay line is the per-frame setPositionRotation", and that per-frame teleport "decays" the soft body. It calls `obj:setGhostEnabled(true)`, `controller.setFreeze(1)`, `obj:setDynamicCollisionEnabled(false)` in the ghost VM and `setMeshAlpha(opacity, "")` from GE. — Ghost Racer Enhanced 2.19.8 zip, `lua/ge/ghostRacer/shellVehicleBackend.lua` lines ~195-290 ([download](https://www.beamng.com/resources/ghost-racer-enhanced.39196/download?version=72557)). This is exactly the "teleported shell" the user rejected.
- Ghost Racer Replay (Jesus Goose, original of the above) "uses the same drawing method as the rewind recovery feature" — i.e. a drawn ghost; v1.6 auto-manages best-lap ghosts in multi-lap races; beta features on Patreon. — [Ghost Racer Replay forum thread](https://www.beamng.com/threads/ghost-racer-replay.108045/); [resource page](https://www.beamng.com/resources/ghost-racer-replay.38554/). The vanilla rewind/recovery ghost is drawn as beam lines with the debug drawer — [GAME/lua/vehicle/recovery.lua:478](GAME/lua/vehicle/recovery.lua).
- BeamLap's "ghost" is a triangle on its HUD mini-map trajectory plot, not an in-world car. — BeamLap 0.1.275 zip, `lua/ge/extensions/beamlap/hud.lua` (`ghostPosition`, `drawTrajectory`, ~lines 626-680) ([download](https://www.beamng.com/resources/beamlap.39886/download?version=75535)).
- "BeamNG Baja Crew – WIP Ghost Replay System" (Patreon, July 2026) claims you can "spawn a car from that replay and race against it" and "even crash into" it. Only search snippets were readable (Patreon blocked the fetch), so method, physics fidelity, availability and 0.40 status are unknown. — [Patreon post (snippet)](https://www.patreon.com/B_B_C/posts/wip-ghost-replay-162747915); [Instagram reel (snippet)](https://www.instagram.com/reel/DagLFCGxkxM/)
- Players keep requesting "turn recorded runs into real AI opponents… instead of displaying a non-collidable ghost vehicle, the recording would become a fully physical AI driver", which indicates the feature is not in vanilla. — [Forum suggestion thread 109884](https://www.beamng.com/threads/turn-recorded-runs-into-real-ai-opponents.109884/); older: [Race yourself – ghost replay option](https://www.beamng.com/threads/race-yourself-ghost-replay-option-soon.81588/)
- Vanilla 0.40 source has no ghost-car feature: "ghost" in Lua appears only as vehicle collision ghosting (`obj:setGhostEnabled`), a see-through render material, a flowgraph placeholder node for missing node types, and the rally editor's pacenote "ghost notebook". — [GAME/lua/ge/extensions/flowgraph/nodes/util/ghost.lua:1-48](GAME/lua/ge/extensions/flowgraph/nodes/util/ghost.lua) (node named 'GHOST' that only stores data of a node type that "doesn't exist"); grep of `GAME/lua` and `GAME/gameplay`.
- The replay system (.rpl) records and plays back the whole simulation; it cannot run alongside live driving. — [GAME/lua/ge/extensions/core/replay.lua:12-14, 248-264](GAME/lua/ge/extensions/core/replay.lua) (paths `replays/`, `replays/missionReplays/`, `be:getFileStream()`); [BeamNG replay docs](https://www.beamng.com/game/support/portal/gameplay/replay/) ("Replay mode records the simulation… play back the simulation with the game engine").
- A user already races a physical Script-AI copy of himself: "After recording, I just had to spawn another vehicle and race against myself… it is not a transparent 'ghost' car… it is a real car", with the caveat "not too fast because the AI sometimes fails in replaying the recorded path if you are too close to the boundaries". — [Forum: Having fun with Script AI](https://www.beamng.com/threads/having-fun-with-script-ai.88498/)

**Route 1: vanilla Script AI recorder/follower (local source, 0.40.6)**
- Public vehicle-Lua API: `ai.startRecording()`, `ai.stopRecording()`, `ai.startFollowing(...)`, `ai.stopFollowing()`, `ai.scriptState()`. — [GAME/lua/vehicle/ai.lua:6157-6212, 6269-6275](GAME/lua/vehicle/ai.lua)
- Recording samples `obj:getFrontPosition()` and accumulated time every graphics frame (`updateGFX`), dropping points that are collinear and on a constant-acceleration profile (tolerance about 0.1 m); `recordSpeed=true` also stores speed `v`. — [GAME/lua/vehicle/scriptai.lua:281-326](GAME/lua/vehicle/scriptai.lua); start/stop at [scriptai.lua:636-658](GAME/lua/vehicle/scriptai.lua) (stop returns `{path = script}` with initial `dir`/`up` on `script[1]`).
- Gotcha: if `script[1].v` exists, `ai.startFollowing` does NOT use the time-based follower; it hands the path to the normal racing AI (`driveUsingPath({script = script})`). Record without speed (or strip `v`) to get time-based following. — [GAME/lua/vehicle/ai.lua:6172-6185](GAME/lua/vehicle/ai.lua)
- Follower signature: `startFollowing(_inScript, _timeOffset, _loopCounter, _loopType, _externalForce)`; `inScript` may also carry `loopCount`, `timeOffset`, `startDelay`, `externalForce`. — [GAME/lua/vehicle/scriptai.lua:660-722](GAME/lua/vehicle/scriptai.lua)
- With `loopType == "alwaysReset"` (default) or `"startReset"` (first loop), it calls `obj:requestReset(RESET_PHYSICS)` and teleports the car to the start pose computed from `script[1]` + `dir`/`up`; other loop types (BeamNG uses `"noReset"`) start from wherever the car is. — [GAME/lua/vehicle/scriptai.lua:732-797](GAME/lua/vehicle/scriptai.lua)
- The follower is a real driver: each frame it computes steering, throttle, brake and handbrake and injects them through `input.event(...)`, so the car is fully simulated (suspension, tyres, sound, smoke). — [GAME/lua/vehicle/scriptai.lua:98-104 (driveCar), 363-634 (updateGFXfollow)](GAME/lua/vehicle/scriptai.lua)
- Timing control: it estimates where the car "should" be in script time and drives a throttle error `dif = (reqVel + extForceVel - aiSpeed)*3 + clamp(-timeDiff*6, -1, 1.2)`, with understeer/oversteer guards, simple ABS/TCS from wheel slip, and an automatic handbrake pull when heading error exceeds 0.8 rad at 4–30 m/s. — [GAME/lua/vehicle/scriptai.lua:542, 550-626](GAME/lua/vehicle/scriptai.lua)
- Built-in corrective nudge ("hybrid"): when `externalForce` is non-zero it applies a thruster acceleration toward the time-interpolated target point via `thrusters.applyAccel(posAccel, dt)`, scaled by `externalForce` (0–1), but only while a wheel touches the ground and only until the first collision (`hasCollided = obj:isCollidingWithObject()`), after which it is off for the rest of that run. — [GAME/lua/vehicle/scriptai.lua:505-540](GAME/lua/vehicle/scriptai.lua); thruster primitives [GAME/lua/vehicle/thrusters.lua:124-143](GAME/lua/vehicle/thrusters.lua)
- BeamNG documents this as the "AI Assistant" checkbox of time-based ScriptAI: "errors will be reduced down to the centimeter scale, but this is at the cost of losing some physical-realism… vehicles could be accelerated faster than they are physically capable." — [ScriptAI Modes documentation](https://documentation.beamng.com/beamng_tech/tools/scriptaieditor/scriptai_modes/)
- BeamNG's own mission tooling records the PLAYER's car with `veh:queueLuaCommand('ai.startRecording()')`, retrieves it via `obj:queueGameEngineLua("extensions.hook(\"onVehicleSubmitRecordingForMission\", …, serialize(ai.stopRecording()))")`, and replays it with `ai.startFollowing(aiPath, nil, nil, "noReset", true)` — i.e. Script AI plus external force. — [GAME/lua/ge/extensions/flowgraph/modules/aiRecordingModule.lua:30-43, 87-106](GAME/lua/ge/extensions/flowgraph/modules/aiRecordingModule.lua)
- Flying start support: a script node may carry `forceSpeed`; when the follower leaves its "stay put" state it sets the car's velocity to that speed toward the next point via `thrusters.applyVelocity`. — [GAME/lua/vehicle/scriptai.lua:550-561](GAME/lua/vehicle/scriptai.lua). Note the "stay put" branch holds the car with the parking brake while `scriptTime <= 0` and speed < 0.5 m/s ([scriptai.lua:550-553](GAME/lua/vehicle/scriptai.lua)); `startDelay` inserts a duplicate first point ([scriptai.lua:724-731](GAME/lua/vehicle/scriptai.lua)).
- The follower forces the ghost's gearbox to "arcade" (automatic) and ABS to "arcade" for the run, saving the previous gearbox mode. — [GAME/lua/vehicle/scriptai.lua:799-804](GAME/lua/vehicle/scriptai.lua). So the ghost will not replay the user's H-pattern shift points.
- Sync telemetry: `ai.scriptState()` returns `{status="following", scriptTime, time, endScriptTime, posError, targetPos}`. — [GAME/lua/vehicle/scriptai.lua:837-844](GAME/lua/vehicle/scriptai.lua)
- World Editor "ScriptAI Manager" (record/play/loop per vehicle) saves paths to `/replays/scriptai/tracks/*.track.json` in the user folder. — [GAME/lua/ge/extensions/editor/scriptAIManager.lua:36-37, 73-112](GAME/lua/ge/extensions/editor/scriptAIManager.lua); forum how-to: "F10 > tools > Script AI manager… AI will do its best to follow it" — [Recording Custom AI Paths?](https://www.beamng.com/threads/recording-custom-ai-paths.61939/)

**Script AI accuracy at race pace (community evidence)**
- "it tends to be extremely inaccurate, and will sometimes completely fumble a turn… If I full throttle from 0-60 and get a bit of wheelspin… The AI will perform a much slower launch." BeamNG staff reply (Dave): playback "is smoothed somewhat… the 'sample rate' is not as fast as the rate at which the car was driven, but will also be due to both smoothing and maybe even a lack of determinism." — [Forum: A question regarding Script AI behavior](https://www.beamng.com/threads/a-question-regarding-script-ai-behavior-and-ways-to-improve-it.92959/)
- "Script ai tend to not like wheelspin, it prefer taking corner with conservative power delivery. Sometimes recording a slower a cleaner script can get you 10-15km/h for the fastest corner." (search-result snippet only; Reddit blocked the full fetch) — [r/BeamNG: AI Script Manager too slow](https://www.reddit.com/r/BeamNG/comments/zclm81/ai_script_manager_too_slow/)
- Steam bug report: "timing for vehicles on a collision course changes every reset without changes being made" (snippet). — [Steam: script ai manager inconsistencies](https://steamcommunity.com/app/284160/discussions/2/3390660147476134896/)
- I found no report specific to Script AI on 0.40 (neither breakage nor improvement).

**Route 2: open-loop input replay into a second car**
- BeamNG: "Because video games are rendered at variable frame rates, and the simulation is advanced based on the time between those frames, multiple simulations of the same scenario can vary slightly"; deterministic mode (`be:setPhysicsDeterministic(true)` / `be:setPhysicsSpeedFactor(n)`) "does not (yet) lead to deterministic simulation for every scenario". — [BeamNG Deterministic Mode docs](https://documentation.beamng.com/beamng_tech/deterministic_mode/). The getter exists in the 0.40 drive build: `be:getPhysicsDeterministic()` — [GAME/lua/ge/extensions/mcp/tools/sim.lua:14](GAME/lua/ge/extensions/mcp/tools/sim.lua)
- Physics `update` runs at a fixed 2000 Hz while `updateGFX` (where player inputs are processed) runs per rendered frame with variable dt. — [Forum: Control based input recording/playback for Script AI](https://www.beamng.com/threads/control-based-input-recording-playback-for-script-ai.78463/) (Dummiesman); a BeamNG dev (Diamondback) in the same thread: input playback would need "key-frames where absolute data is stored in order to correct for accumulated errors".

**Collision ghosting and transparency APIs (local source + forum)**
- Per-vehicle: `obj:setGhostEnabled(true)` in the vehicle VM; the engine uses it to let unstable/teleported vehicles pass through others, and turns it off later with `setGhostEnabled(false)`. — [GAME/lua/ge/main.lua:956, 1368](GAME/lua/ge/main.lua); [GAME/lua/vehicle/main.lua:57, 438-451](GAME/lua/vehicle/main.lua). A modder confirms "Calling this function on the vehicles will disable collisions with other vehicles: obj:setGhostEnabled(true)". — [Forum: Vehicles without mutual collision](https://www.beamng.com/threads/vehicles-without-mutual-collision.97853/). Caveat in source: "TODO: uncomment setGhostEnabled() when its able to work well" — [GAME/lua/ge/extensions/core/vehicles.lua:2784-2787](GAME/lua/ge/extensions/core/vehicles.lua)
- Global: `be:setDynamicCollisionEnabled(false)` disables all vehicle-to-vehicle collision (launch flag `-disableDynamicCollision`; scenarios turn it back on). — [GAME/lua/ge/main.lua:330-332](GAME/lua/ge/main.lua); [GAME/lua/ge/extensions/scenario/scenarios.lua:262](GAME/lua/ge/extensions/scenario/scenarios.lua)
- Transparency: GE `veh:setMeshAlpha(alpha, '')` fades the whole vehicle (used by traffic pooling) — [GAME/lua/ge/extensions/core/vehicleActivePooling.lua:183-188](GAME/lua/ge/extensions/core/vehicleActivePooling.lua); there is also a fresnel "see-through" material `vehicleGhost` applied with `veh:setRenderPass(0, 'vehicleGhost', meshList, false, true)` — [GAME/lua/ge/client/core.lua:1153-1177](GAME/lua/ge/client/core.lua), [GAME/lua/ge/extensions/core/vehicle/partmgmt.lua:1419-1430](GAME/lua/ge/extensions/core/vehicle/partmgmt.lua)

**Spawning an identical car and keeping it out of the player's hands**
- `core_vehicles.spawnNewVehicle(modelName, opt)` with `opt.config`, `opt.pos`, `opt.rot`, `opt.autoEnterVehicle=false` — [GAME/lua/ge/extensions/core/vehicles.lua:1854-1884, 1670-1691](GAME/lua/ge/extensions/core/vehicles.lua). `cloneCurrent()` shows how to copy the exact config including tuning and paint: `model = veh.JBeam, config = veh.partConfig, paint = createVehiclePaint(veh.color, …)` — [core/vehicles.lua:1986-2003](GAME/lua/ge/extensions/core/vehicles.lua)
- `veh.playerUsable` gates whether a vehicle is treated as player-usable (checkpoints and vehicle switching code read it). — [GAME/lua/ge/extensions/core/checkpoints.lua:101, 181](GAME/lua/ge/extensions/core/checkpoints.lua); [core/vehicles.lua:1782](GAME/lua/ge/extensions/core/vehicles.lua)
- Teleport helper: `vehicleSetPositionRotation(id, px,py,pz, rx,ry,rz,rw)` → `bo:setPositionRotation(...)`. — [GAME/lua/ge/ge_utils.lua:459-466](GAME/lua/ge/ge_utils.lua)

### Inferences
- **Recommended route: Route 1 + its built-in nudge (Script AI follower with `externalForce`), not input replay.** It is the only option that is a real soft-body car under real physics, is already battle-tested by BeamNG for exactly "replay a player recording", and degrades gracefully (if it drifts, the thruster pulls it back). Pure input replay will drift apart within seconds on a 2-9 minute lap because the lap-start state never matches exactly and physics is not deterministic in real time; it would need the same corrections anyway.
- **Concrete design (GE extension, e.g. `ghostLap`):**
  1. Spawn once per session: `local p = getPlayerVehicle(0); local g = core_vehicles.spawnNewVehicle(p.JBeam, {config = p.partConfig, pos = startPos, rot = startRot, autoEnterVehicle = false}); g.playerUsable = false; g:queueLuaCommand('obj:setGhostEnabled(true)'); g:setMeshAlpha(0.45, '')`. Reuse it every lap (spawning stalls the frame).
  2. Record the player continuously: `p:queueLuaCommand('ai.startRecording()')` at the line, and at the next crossing `p:queueLuaCommand('obj:queueGameEngineLua("extensions.hook(\\"onGhostLapRecorded\\", " .. serialize(ai.stopRecording()) .. ")")')` immediately followed by `ai.startRecording()` again (pattern copied from aiRecordingModule.lua:40 and scriptAIManager.lua:92). Better for precision and for analytics: a small vehicle extension that logs front position, `dir`/`up`, speed and inputs every frame and slices laps at interpolated line-crossing times, emitting the `{x,y,z,t}` list the follower expects (keep speed in a separate field so `ai.lua:6177` does not reroute it).
  3. If the finished lap is a new best, write it to `USER/settings/ghostLap/<level>/<trackKey>/best.json` with `jsonWriteFile` and swap it in as the ghost script.
  4. On every start/finish crossing: set `best.path[1].forceSpeed = speedAtLine` (m/s) and send `g:queueLuaCommand('ai.startFollowing(' .. serialize(best) .. ', nil, nil, "alwaysReset", 0.5); obj:setGhostEnabled(true)')`. The ghost resets onto the line once per lap (one reposition, not a per-frame teleport), launches at the recorded speed and is then driven by physics.
  5. Show sync quality with `ai.scriptState().posError` and step `externalForce` between about 0.2 and 1.0 if it falls behind. Compute the on-screen delta from the recorded best-lap data, not from where the ghost car physically is, so the number stays exact even when the ghost car is a few metres off.
- **Expected trade-offs:** the ghost auto-shifts in "arcade" mode (not the user's H-pattern shifts); it may lift in fast corners or soften launches (wheelspin aversion), which the nudge hides at the cost of some realism; any contact disables the nudge for the rest of that lap (so collisions must be ghosted); and it costs a second full soft-body car (2000 Hz physics), which matters on Apple Silicon under CrossOver.
- **Phase 2 upgrade if fidelity is not good enough:** write a custom vehicle-side follower that feeds the recorded throttle, brake, clutch and gear forward (replicating H-pattern shifts via the gearbox controller), closes the loop on steering and timing like scriptai does, and keeps a small thruster nudge. The scriptai code is a compact template (~270 lines for the follower).
- The flowgraph `aiRecordingModule` hook pattern (`extensions.hook(...)` from vehicle to GE) is the cleanest way to move a recording from the car's Lua VM to the GE extension and to disk.

### Gaps
- No in-game test of how far a Script-AI ghost deviates (time and line) from a fast lap on the Nordschleife or Austin, with and without `externalForce`; this is the first experiment to run.
- Unverified whether `RESET_PHYSICS` (each lap restart) clears `setGhostEnabled` or `setMeshAlpha`; the design re-applies both after every reset to be safe.
- Unverified whether the "stay put" logic ([scriptai.lua:550](GAME/lua/vehicle/scriptai.lua)) ever holds a ghost that starts exactly on `script[1]`; a tiny `startDelay` (e.g. 0.05 s) avoids it per the code path but is untested.
- Unknown whether `obj:isCollidingWithObject()` also returns true for walls/kerbs, which would switch off the nudge after any barrier touch.
- The Baja Crew "spawn a car from replay" system could not be read (Patreon bot-blocked); its method and 0.40 status are unknown.
- Frame-rate cost of a second soft-body car under CrossOver on Apple Silicon is unmeasured.

---

## Q2 (MUST-HAVE). Easy lap timer: start/finish + sectors on any map, current vs best, live delta

### Takeaway
You can have a good timer today without writing code. Vanilla 0.40 has a "Hotlapping" UI app that lets you drop checkpoint gates at your car's position on any map and saves them per map. BeamLap (0.1.275, updated Nov 30, 2026, "optimized for 0.40.6") gives continuous hotlapping with splits and personal bests on every quick-race and time-trial layout a map ships, and all five of the user's tracks ship such layouts. Ghost Racer Enhanced adds a directed start/finish gate placed with one click, live Δt/Δv and a speed-coloured best-lap line (developed for 0.39). For our own mod, the vanilla race/pathnode system and the `onRacePathnodeReached` hook give gates and lap events, and a simple segment-crossing test with sub-frame interpolation gives exact lap times.

### Cited Findings
- Vanilla Hotlapping app (UI app "Hotlapping", Racing category): "You can set up a circuit course anywhere you want, and then try to get the fastest lap time possible" — [BeamNG Hotlapping docs (snippet)](https://www.beamng.com/game/support/portal/gameplay/hotlapping/); present in 0.40: [GAME/ui/modules/apps/Hotlapping/app.json](GAME/ui/modules/apps/Hotlapping/app.json).
- Its backend `core_hotlapping` places a checkpoint at the player's position and heading (`addCheckPoint` uses `be:getObjectOOBBCenterXYZ`, the vehicle's direction for the gate normal, and an automatic radius from the nearest navgraph road or 5 m), builds a `gameplay/race/path` with pathnodes/segments, and runs it with the race module for 1000 laps; it can also send AI cars around the course. — [GAME/lua/ge/extensions/core/hotlapping.lua:56-87, 104-133, 168-206, 236-288](GAME/lua/ge/extensions/core/hotlapping.lua)
- Courses are saved per level to `gameplay/hotlapping/<levelIdentifier>/<date>.race.json` (user folder), with `settings/hotlapping/` read for backwards compatibility. — [core/hotlapping.lua:8-9, 797-808, 827-830](GAME/lua/ge/extensions/core/hotlapping.lua)
- It computes per-lap durations, best lap and per-checkpoint diffs and pushes them to the UI via `guihooks.trigger("HotlappingTimer", info)`. — [core/hotlapping.lua:459-470, 592-640](GAME/lua/ge/extensions/core/hotlapping.lua). Its clock is `os.clock()*1000` ([line 169](GAME/lua/ge/extensions/core/hotlapping.lua)), while race updates use `dtSim` ([line 412](GAME/lua/ge/extensions/core/hotlapping.lua)).
- Gate logic of the vanilla race system: a pathnode is "inside" when the position is within its radius and, if it has a normal, on the forward side of the plane — [GAME/lua/ge/extensions/gameplay/race/pathnode.lua:33-45, 78-81](GAME/lua/ge/extensions/gameplay/race/pathnode.lua). The race fires `extensions.hook("onRacePathnodeReached", {race = self, pathnode = pathnode})` for every gate — [GAME/lua/ge/extensions/gameplay/race/race.lua:968](GAME/lua/ge/extensions/gameplay/race/race.lua); Hotlapping/Time Trial lap events are routed at [race.lua:1032-1049](GAME/lua/ge/extensions/gameplay/race/race.lua).
- Other vanilla timing UI apps in 0.40: LapTimes, LapTimesDebug, RaceLaps, RaceTime, RaceTimeComparison, RaceCheckpointComparison, RaceRealtimeDisplay. — directory listing [GAME/ui/modules/apps/](GAME/ui/modules/apps/)
- BeamLap 0.1.275 (ricebug; first release Oct 28, 2026; last update Nov 30, 2026; on the official repo): "turns stock Time Trial courses and various mission routes into continuous hotlapping sessions. Mod maps with Time Trial course data are supported too"; features "Automatic timing, personal bests, deltas and splits", "compact single-panel UI, or a GT-style HUD", "Map and course selection using steering wheel buttons", offline play with lap telemetry saved to files; 0.1.268 was "Ready for BeamNG 0.40". — [BeamLap resource page](https://www.beamng.com/resources/beamlap.39886/); news "Mod 0.1.275 released… optimized for BeamNG 0.40.6" — [beamlap.com](https://beamlap.com/)
- BeamLap features page: courses = "every quick race and time trial layout the map ships with, forward or reverse"; "Lap times with gate splits"; PBs "per course and per car"; "driving line and inputs recorded at about 10 Hz for every lap"; online course sharing ("Even a map with no time attack data of its own downloads its courses"); optional uploader "BeamLap Relay" is "a small Windows program" (resource page: "Windows executable or Python script"); "Free for personal, non-commercial use", core "open source". — [beamlap.com/features](https://beamlap.com/features)
- BeamLap code reads legacy `quickrace/` layouts plus `timeTrial`/`aiRace` mission `race.race.json` files, and stores data under `/settings/beamlap/` (`best/`, `laps/`, `outbox/`, `coursedefs/`). — BeamLap 0.1.275 zip, `lua/ge/extensions/beamlap/course.lua` (~lines 268-434) and `store.lua:27-39`.
- The user's tracks all ship course data: `ks_nord` has legacy quick races (`grandprix`, `nordschleife_24h`, `nordschleife_btg`, `nordschleife_fullt13`, `nordschleife_full_short`, `sprint`; e.g. Full layout "lapConfig": cp1…cp9, gantry, bridge; "allowRollingStart": true); Austin GP has `timeTrial/001-gp` and `aiRace/001-gp`; PPIR has `timeTrial/001-hillclimb` and `002-oval`; Autodromo Caldera has `timeTrial/001-AutodromoCaldera`; Blue Ridge has `timeTrial/001-FullCircuit` and `002-RallycrossCircuit`. — zip listings of `USER/mods/ks_nord_v20260731.zip`, `austin_gp_circuit_b4d4b44m.zip`, `chca_ppir.zip`, `tbd_autodromo_caldera.zip`, `tbd_blue_ridge_raceway.zip`; `levels/ks_nord/quickrace/nordschleife_fullt13.json`.
- Ghost Racer Enhanced: "Place a directed start/finish gate in free roam and record consecutive laps automatically"; "Compare live time delta Δt and speed delta Δv at the same point on the route"; stores up to 20 laps; "Save and name multiple starts" per map; "Integrate automatically with BeamNG Hotlapping and Time Trials. (WIP)"; crossings are rejected if in the wrong direction, outside the gate pillars, very short, after resets or teleports; "Currently developed for BeamNG.drive 0.39". — [Ghost Racer Enhanced resource page](https://www.beamng.com/resources/ghost-racer-enhanced.39196/). Saves under `ghostReplays/freeRoam/<level>/…/startLines.json` and `ghostracer.save.json` — mod zip string table.
- A Sep 2026 review: chasing the consistent ghost with a relative timer made a refined config "more than 3 seconds faster". — [Ghost Racer Enhanced reviews](https://www.beamng.com/resources/ghost-racer-enhanced.39196/)
- Mods can add keybindable actions with a JSON file in `lua/ge/extensions/core/input/actions/` (vanilla format: `"ctx": "tlua", "onDown": "<lua>"`). — [GAME/lua/ge/extensions/core/input/actions/replay.json](GAME/lua/ge/extensions/core/input/actions/replay.json); BeamLap ships `lua/ge/extensions/core/input/actions/beamlap.json` the same way (mod zip).
- Extensions in mods can be loaded via `scripts/<mod>/modScript.lua` (deprecated but still executed; the loader warns to call `setExtensionUnloadMode(name, "manual")`). — [GAME/lua/ge/extensions/core/modmanager.lua:719-739](GAME/lua/ge/extensions/core/modmanager.lua). Vehicle-side extensions placed in `lua/vehicle/extensions/auto/` auto-load (used by Ghost Racer Enhanced: `lua/vehicle/extensions/auto/ghostRacerStart.lua`).
- Debug drawing primitives available in GE (by usage count in 0.40 source): `debugDrawer:drawSphere`, `drawLine`, `drawTextAdvanced`, `drawLineInstance`, `drawTriSolid`, `drawSquarePrism`, `drawCylinder`. — grep of `GAME/lua/ge`. On-screen messages: `ui_message(...)` — [GAME/lua/ge/main.lua:1360](GAME/lua/ge/main.lua).

### Inferences
- **Fastest path to a working timer: install BeamLap** (works on all five of the user's tracks out of the box because each ships quick-race or time-trial data; actively maintained for 0.40.6) and keep vanilla Hotlapping as the fallback for any road on any map.
- **Own minimal timer (to pair with the physical ghost):** a keybind "Set start/finish here" stores `{pos, forward, halfWidth}` from the player car to `USER/settings/ghostLap/<level>/<trackKey>.json`; optional sector keybinds add more gates. Each frame, test whether the segment from the previous to the current front position crosses a gate line in the forward direction and interpolate the crossing time inside the frame (sub-millisecond resolution at 60 fps). Use simulation time (sum `dtSim` from `onUpdate(dtReal, dtSim)`) so pause and slow-motion do not corrupt laps. For layouts that already exist, import gates from the map's quick-race or time-trial files instead of asking the user to place them (as BeamLap does).
- **Live delta:** project the car onto the best lap's polyline to get distance along the lap s, then delta = t_now − t_best(s); colour it green/red, and show sector splits against best sectors and against the "theoretical best" (sum of best sectors).
- **UI:** quickest is an imgui overlay or a small Vue UI app fed by `guihooks.trigger(...)`; vanilla Hotlapping's `HotlappingTimer` payload is a ready reference for the fields.

### Gaps
- BeamLap and Ghost Racer Enhanced were not run in-game here; BeamLap's handling of the ks_nord legacy quick-race (rolling start, sector gates) and of Nordschleife's length is unverified.
- Ghost Racer Enhanced is labelled for 0.39; I found no explicit 0.40 compatibility statement (its last update predates 0.40).
- Whether vanilla Hotlapping's timer pauses correctly in slow motion (it mixes `os.clock()` and `dtSim`) is unverified.

---

## Q3 (brief). What else does vanilla 0.40 offer for timing, telemetry and racing lines?

### Takeaway
Vanilla has time-trial missions and timing apps, a full-simulation replay system, a tiny built-in CSV telemetry logger, UDP output (OutGauge, MotionSim and any custom protocol you drop into a folder), an MQTT/Grafana demo, AI debug views of the AI's own line, and even an MCP server. It has no ghost car and no racing-line overlay for the player.

### Cited Findings
- Built-in CSV logger (vehicle extension `telemetryLogger`): columns timestamp, position, velocity, throttle, brake, steering, parkingbrake, gForceX, gForceY; `startRecording()`, `stopRecording()`, `saveDataToDisk()` writes `telemetryData_HH-MM-SS.csv`. No gear, rpm, clutch, lap or distance. — [GAME/lua/vehicle/extensions/telemetryLogger.lua:10-86](GAME/lua/vehicle/extensions/telemetryLogger.lua)
- OutGauge packet fields filled by 0.40: gear, speed (wheelspeed), rpm, turbo, engine/oil temp, fuel, dash lights, throttle, brake, clutch; no position or lap data. — [GAME/lua/vehicle/protocols/outgauge.lua:84-126](GAME/lua/vehicle/protocols/outgauge.lua). MotionSim ("BNG1") sends world position, velocity, acceleration, up vector, roll/pitch/yaw and their rates. — [GAME/lua/vehicle/protocols/motionSim.lua:23-57](GAME/lua/vehicle/protocols/motionSim.lua)
- Custom protocols: any `*.lua` in `lua/vehicle/protocols/` is loaded when "protocols_others_enabled" is on; each defines `getStructDefinition()` and `fillStruct()` and is sent as a UDP packet at a configurable rate (optionally on the 2000 Hz physics step). — [GAME/lua/vehicle/protocols.lua:20-33, 204-256](GAME/lua/vehicle/protocols.lua); [BeamNG Protocols docs](https://documentation.beamng.com/modding/protocols/) ("Starting in v0.32… you can place your own additional files inside lua/vehicle/protocols/").
- MQTT demo extension publishing wheel and vehicle data to a broker at 127.0.0.1 (for Grafana). — [GAME/lua/vehicle/extensions/mqttGrafanaDemo.lua:1-30, 163-167](GAME/lua/vehicle/extensions/mqttGrafanaDemo.lua)
- AI debug views of the AI's own path: `ai.debugMode` values 'target', 'route', 'speeds', 'trajectory', 'rays' (settable from the AI Control app via `ai.setVehicleDebugMode`). — [GAME/lua/vehicle/aiDebugDraw.lua:58-311](GAME/lua/vehicle/aiDebugDraw.lua); [GAME/ui/modules/apps/AIControl/app.vue](GAME/ui/modules/apps/AIControl/app.vue)
- Mission types in 0.40 include timeTrial, generatedTimeTrial, aiRace, simpleLapconfigScenario, dragStripRace, drift, rallyStage. — [GAME/gameplay/missionTypes/](GAME/gameplay/missionTypes/)
- An MCP server extension can be enabled with the `-enablemcp` launch flag. — [GAME/lua/ge/main.lua:334-336](GAME/lua/ge/main.lua); [GAME/lua/ge/extensions/mcp/](GAME/lua/ge/extensions/mcp/)

### Inferences
- MotionSim plus a custom protocol (position + inputs + gear + rpm) is the cleanest streaming path for an external live tool; for post-session analysis, writing CSV/JSON from a vehicle extension avoids any networking through Wine.

### Gaps
- Whether UDP from the game under CrossOver reaches a native macOS listener on 127.0.0.1 was not tested.
- I did not check which vanilla AI debug mode draws the furthest-ahead line, or whether it is usable as a "reference line" for the player.

---

## Q4 (brief). Community mods for ghosts, timing, racing lines and coaching

### Takeaway
The active scene is small but strong and very recent (all 2026): BeamLap (timer and leaderboards, 0.40.6), Ghost Racer Enhanced (best visual ghost plus delta and lines, made for 0.39), Ghost Racer Replay (original visual ghost), and "Racing Line mod" (Forza-style line built from the map's AI road network, 0.39/0.40). None provides a physical ghost.

### Cited Findings
- Racing Line mod v1.2.1: "Real-time color-changing racing assist lines in the style of the Forza Horizon series… Reusing game traffic AI… road network data, automatically calculating approximate optimal routing (outer-inner-outer)… green for full throttle, yellow for coasting… red for braking"; loops are made by navigating around the map; "In missions like AI racing, rally, or timed laps, the line would automatically appear"; "The mod is AI-generated"; CC BY-NC 4.0. — [Racing Line mod resource](https://www.beamng.com/resources/racing-line-mod.39806/); "adds a Forza Horizon-styled racing line to 0.39 and 0.40" — [update page snippet](https://www.beamng.com/resources/racing-line-mod.39806/update?update=73699)
- Ghost Racer Enhanced also draws "a full best-lap racing line" coloured by speed or by acceleration/braking and a "route ribbon"; on "Mesh circuits, off-road surfaces, and some custom maps" without navigation data it falls back to the recorded path. — [Ghost Racer Enhanced](https://www.beamng.com/resources/ghost-racer-enhanced.39196/)
- Companion analyser: flintt/ghost-racer-telemetry, "Browse and compare BeamNG.drive Ghost Racer Enhanced lap telemetry: track map, channel charts and multi-lap delta, from one Go binary" (updated Oct 11, 2026). — [GitHub](https://github.com/flintt/ghost-racer-telemetry)
- Navgraph coverage on the user's tracks is thin: the Austin GP mod contains no DecalRoad objects and ks_nord only two, so navgraph-based line tools may have nothing to work with there. — count of `"class":"DecalRoad"` in each mod's `items.level.json` (local zips).
- KissMP-Race-Controller (chat-controlled lap timer for the old KissMP multiplayer, last update 2021) — [GitHub](https://github.com/CheezusChrust/KissMP-Race-Controller)

### Inferences
- For racing-line display on the user's mesh-based circuits, a line derived from the user's own best lap (as Ghost Racer Enhanced does) is more reliable than navgraph-based tools.

### Gaps
- I did not find a maintained braking-marker, "driving school"/coach, or drift-scoring mod focused on track technique; the vanilla drift system exists (`GAME/lua/ge/extensions/gameplay/drift/`) but was not evaluated.

---

## Q5 (brief). External telemetry and analysis tools: which support BeamNG, and on Mac?

### Takeaway
Only SimHub has documented BeamNG support (via OutGauge, Windows only); the mainstream coaching and analysis services (Sim Racing Telemetry, Track Titan, Garage 61) do not list BeamNG. The practical analysis options are the BeamLap website (online) and the Ghost Racer telemetry viewer, or our own logger plus Python.

### Cited Findings
- SimHub's supported-games list includes "BeamNG Drive" — [SimHub supported games](https://www.simhubdash.com/supported-games/); setup uses the OutGauge UDP protocol — [OESimRacing SimHub BeamNG guide (snippet)](https://oesimracing.com/simhub/games/beamng-drive/)
- Sim Racing Telemetry's help page lists AC, ACC, AMS2, F1 2016-26, MotoGP 18, Project CARS… and the page contains no "BeamNG" entry. — [SRT supported games](https://www.simracingtelemetry.com/help.html)
- Track Titan: "AI driver coaching and telemetry for iRacing, ACC, AC, LMU, F1 and Forza." — [tracktitan.io](https://www.tracktitan.io/)
- Garage 61 "records your iRacing telemetry". — [simlauncher.com summary](https://simlauncher.com/apps/garage-61/)
- BeamLap website analysis: speed, throttle, brake, steering and time delta against a comparison lap; driving line coloured by under/oversteer; corner apex/minimum speeds; measured power. — [beamlap.com/features](https://beamlap.com/features)
- Small open-source BeamNG telemetry projects on GitHub (all low-star, mostly 2025-2026, several AI-generated): daniel-w0/bog (OutGauge example), construktdev/BeamNGRacingDash (UDP → WebSocket browser dash: speed, rpm, gear, throttle, brake, fuel; "primarily generated with AI… no support"), OfficialLambdax/BeamNG-Telemetry (BeamMP telemetry collection), PHARTGAMES/BeamNGSimFeedback, KartikeyaGangwar/BRSDK. — `gh search repos beamng telemetry` results; [BeamNGRacingDash README](https://github.com/construktdev/BeamNGRacingDash)

### Inferences
- On the Mac, browser-based tools (BeamLap website, a WebSocket dash) and Python tools are the realistic options; SimHub is for the friend's Windows PC.

### Gaps
- Coach Dave Delta, Racelab and MoTeC i2 exporters were not checked individually; I found no evidence of BeamNG support for them.

---

## Q6 (brief). Own analytics toolchain and technique grading: what to build

### Takeaway
Build one vehicle-side logger that serves both the ghost and the analysis: log every frame the front position, heading, speed, throttle, brake, clutch, gear, rpm, steering and g-forces, slice laps at the gate, and save JSON/CSV per lap in the user folder; a small Python analyser then overlays laps against distance and grades smoothness, braking and shifting.

### Cited Findings
- Signal sources already used by vanilla code: `input.throttle/brake/steering/parkingbrake`, `sensors.gx2/gy2`, `obj:getPosition()`, `obj:getVelocity()` — [telemetryLogger.lua:18-27](GAME/lua/vehicle/extensions/telemetryLogger.lua); `electrics.values.gearIndex, wheelspeed, rpm, throttle, brake, clutch, absActive, tcs/esc` — [outgauge.lua:93-123](GAME/lua/vehicle/protocols/outgauge.lua); `obj:getFrontPosition()`, `obj:getDirectionVector()`, `obj:getDirectionVectorUp()` — [scriptai.lua:282, 375-378](GAME/lua/vehicle/scriptai.lua).
- BeamLap's existing lap files record "driving line and inputs… at about 10 Hz". — [beamlap.com/features](https://beamlap.com/features)

### Inferences
- Sample at 50-100 Hz (10 Hz is too coarse for brake-release and shift analysis). Analyses: speed, throttle, brake, gear and steering vs distance with best-lap overlay; delta-time vs distance; braking points (distance where brake rises above 10 %); minimum corner speeds (speed minima); throttle-brake overlap time; coasting time (both pedals near zero with clutch engaged); steering smoothness (steering-rate RMS and number of corrective reversals per corner); trail-brake shape (brake release while steering builds); shift quality for the H-shifter (clutch-down duration, rpm match on downshift, throttle blip). These metric definitions are design choices, not sourced standards.
- Stay entirely inside the game plus files to avoid Wine networking issues; Python reads the user folder directly on both Mac and Windows.

### Gaps
- No sourced "good vs bad technique" thresholds were researched in this round.

---

## Q7 (brief). Racing-line optimisation and getting track geometry out of BeamNG

### Takeaway
TUM's global_racetrajectory_optimization (LGPL-3.0, Python) computes shortest-path, minimum-curvature and minimum-time lines from a centreline with left/right widths. BeamNG maps only expose such geometry where the track is built from AI roads; for the user's mesh circuits the most reliable source is to record the track edges (or several laps) by driving, then convert to the TUM format and draw the result in-game.

### Cited Findings
- TUMFTM/global_racetrajectory_optimization: 638 stars, LGPL-3.0, last push 2023-07-06; includes `opt_mintime_traj` for time-optimal trajectories with powertrain losses; input reference track is `[x, y, w_tr_right, w_tr_left]`; output raceline points carry `x_m`, `vx_mps`, `ax_mps2`. — [GitHub repo and README](https://github.com/TUMFTM/global_racetrajectory_optimization)
- BeamNG's navgraph gives road centre points with radius (half-width): `map.findClosestRoad(pos)` and `map.getMap().nodes[n].pos/.radius`. — [GAME/lua/ge/extensions/core/hotlapping.lua:236-247](GAME/lua/ge/extensions/core/hotlapping.lua)
- Track mods vary: Austin GP has no DecalRoads (no navgraph), ks_nord has two, Blue Ridge has many decal roads but few marked drivable. — local zip inspection (see Q4).
- Time-trial and quick-race files contain checkpoint gates (pathnodes with position and radius), not track edges. — [pathnode.lua:7-81](GAME/lua/ge/extensions/gameplay/race/pathnode.lua); `levels/ks_nord/quickrace/*.json`.

### Inferences
- Practical pipeline: drive one slow lap hugging the left edge and one hugging the right edge (or take the envelope of many laps), resample to a centreline plus widths, run TUM min-curvature (fast) or min-time (needs a ggv diagram of the car), then draw the line in-game with `debugDrawer` ribbons near the car, or feed it to Script AI as a "coach car" to follow.
- TUM is research code from 2023 with quadprog/casadi dependencies; expect setup friction on Apple Silicon (untested).

### Gaps
- Not tested whether TUM installs cleanly on macOS arm64 or on Windows Python 3.12.
- No BeamNG-specific racing-line optimiser project was found.

---

## Q8. Ranked verdict: which tool or mod to use

### Takeaway
For the timer, start with BeamLap today; for analysis and a visual ghost meanwhile, add Ghost Racer Enhanced; for the must-have physical ghost, build our own small mod on top of vanilla Script AI (follower plus nudge), with our own gate timer and logger, since nothing released meets that requirement.

### Cited Findings
Ranked by fit to the user's must-haves (physical ghost, then timer, then analytics). Mac means "runs inside the game under CrossOver"; all items are untested by me unless stated.

| Rank | Tool/mod | What it does | BeamNG 0.40? | Mac? | Windows? | Link | Verdict |
|---|---|---|---|---|---|---|---|
| 1 | Own mod on vanilla Script AI (record + `startFollowing` + `externalForce`) | Physical clone of your car drives your best lap; ghosted collisions; translucent | Yes, APIs are in 0.40.6 source | Yes (in-game Lua) | Yes | [scriptai.lua](GAME/lua/vehicle/scriptai.lua) | Build it: only route to a real-physics ghost |
| 2 | BeamLap 0.1.275 | Continuous hotlapping, splits, PBs, deltas, 10 Hz lap logs, online boards | Yes (0.40.6, Nov 30, 2026) | Yes in-game; relay is a Windows exe or Python | Yes | [resource](https://www.beamng.com/resources/beamlap.39886/) | Install now for timing |
| 3 | Ghost Racer Enhanced 2.19.8 | Visual ghost, live Δt/Δv, one-click gate, coloured best line, 20 laps | Built for 0.39; 0.40 unconfirmed | Yes in-game | Yes | [resource](https://www.beamng.com/resources/ghost-racer-enhanced.39196/) | Best visual ghost; not physical |
| 4 | Vanilla Hotlapping app | Drop gates anywhere, lap and split times, AI on course | Yes | Yes | Yes | [docs](https://www.beamng.com/game/support/portal/gameplay/hotlapping/) | Fallback timer; gate API to reuse |
| 5 | Vanilla ScriptAI Manager/Editor | Manual record/play of Script AI paths | Yes | Yes | Yes | [docs](https://documentation.beamng.com/beamng_tech/tools/scriptaieditor/scriptai_modes/) | Use to prototype the ghost by hand |
| 6 | Racing Line mod 1.2.1 | Forza-style line from AI road network | 0.39/0.40 | Yes | Yes | [resource](https://www.beamng.com/resources/racing-line-mod.39806/) | Weak on mesh tracks without navgraph |
| 7 | Ghost Racer Replay 1.6 | Original visual ghost; auto best lap in races | Unknown | Yes | Yes | [resource](https://www.beamng.com/resources/ghost-racer-replay.38554/) | Superseded by the Enhanced version |
| 8 | ghost-racer-telemetry | Go viewer for GRE laps: map, channels, delta | n/a | Unknown build | Unknown build | [GitHub](https://github.com/flintt/ghost-racer-telemetry) | Optional analysis add-on |
| 9 | SimHub | Dashboards via OutGauge | Yes (OutGauge) | No | Yes | [SimHub](https://www.simhubdash.com/supported-games/) | For the friend's PC only |
| 10 | TUM global_racetrajectory_optimization | Min-curvature and min-time racing lines | n/a (offline) | Python, untested | Python, untested | [GitHub](https://github.com/TUMFTM/global_racetrajectory_optimization) | Later phase, needs edge data |
| 11 | Baja Crew Ghost Replay System | Claims to spawn a drivable car from a replay | Unknown | Unknown | Unknown | [Patreon](https://www.patreon.com/B_B_C/posts/wip-ghost-replay-162747915) | Unverifiable, paywalled |
| 12 | SRT, Track Titan, Garage 61 | Commercial telemetry and coaching | No BeamNG support found | n/a | n/a | [SRT](https://www.simracingtelemetry.com/help.html) | Not usable |

### Inferences
- First in-game experiment: on Austin or Blue Ridge, record one clean lap with the ScriptAI Manager, spawn a clone, set it ghosted and translucent, and play it with `externalForce` 0, 0.5 and 1.0 while measuring lap-time error and `posError`. That single test decides whether the physical ghost needs only the vanilla follower or the Phase 2 custom follower.
- Ship order for the public repo: (a) gate timer + logger + live delta; (b) physical ghost on vanilla Script AI; (c) Python analyser and technique report; (d) optimal-line overlay.

### Gaps
- None of the ranked items were run in-game during this research; BeamNG 0.40 compatibility for Ghost Racer Enhanced and Ghost Racer Replay, and FPS cost of a physical ghost under CrossOver, remain to be measured.
