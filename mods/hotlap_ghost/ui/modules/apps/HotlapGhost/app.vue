<template>
  <div class="hlg-hud" :class="{ 'hlg-quiet': cameraHidden || minimized, 'hlg-transparent': transparent }">
    <button v-show="!cameraHidden && minimized" type="button" class="hlg-restore"
      title="Expand ghost racing" aria-label="Expand ghost racing" aria-expanded="false"
      @click="setMinimized(false)">+</button>
    <section v-show="!cameraHidden && !minimized" class="bngApp hlg" aria-label="Ghost racing">
      <header>
        <span>Ghost racing</span><strong>{{ clock }}</strong>
        <button type="button" class="hlg-opacity" title="Transparent panel background"
          aria-label="Transparent panel background" :aria-pressed="transparent" @click="toggleTransparency">◐</button>
        <button type="button" class="hlg-minimize" title="Minimize ghost racing"
          aria-label="Minimize ghost racing" aria-expanded="true" @click="setMinimized(true)">−</button>
      </header>
      <button type="button" class="driver-toggle" :aria-expanded="driversOpen" @click="driversOpen = !driversOpen">
        <span>Driving <b>{{ driverLabel(st.driver) }}</b></span><span>{{ driversOpen ? 'Close ▴' : 'Switch driver ▾' }}</span>
      </button>
      <div v-if="driversOpen" class="driver-picker">
        <div class="driver-list" role="group" aria-label="Choose who is driving">
          <button v-for="d in st.drivers" :key="d.id" type="button" :aria-pressed="st.driver === d.id"
            @click="chooseDriver(d.id)">{{ d.name }}</button>
        </div>
        <form class="driver-form" @submit.prevent="addDriver">
          <input v-model="newDriver" v-bng-text-input type="text" maxlength="32" placeholder="Driver name"
            aria-label="New driver name" autocomplete="off" />
          <button type="submit" :disabled="!newDriver.trim()">Add driver</button>
        </form>
        <p v-if="st.nextDriver" role="status">Saving this run. {{ driverLabel(st.nextDriver) }} drives next.</p>
        <p v-else-if="driverNotice" role="status">{{ driverNotice }}</p>
        <p v-else-if="st.taking || (st.running && st.valid)">Switching drivers ends the unfinished run.</p>
      </div>
      <h3 :class="{ live: st.taking }">{{ heading }}</h3>
      <p aria-live="polite">{{ instruction }}</p>
      <div v-if="st.result && !busy" class="result" role="status" :class="{ ahead: st.result.outcome === 'win', behind: st.result.outcome === 'loss' }">
        <strong>{{ verdict }}</strong>
        <span v-if="st.result.save === 'saved'">{{ driverLabel(st.result.driver) }}’s {{ st.result.firstPersonal ? 'first rival' : 'new best' }} is ready to race.</span>
        <span v-else-if="st.result.save === 'saving'">Saving the new rival…</span>
        <span v-else-if="st.result.save === 'failed'">Save failed. The previous rival is still available.</span>
        <small>You {{ fmt(st.result.time) }}<template v-if="st.result.previous != null"> · {{ driverLabel(st.result.rivalDriver) }}’s ghost {{ fmt(st.result.previous) }}</template></small>
      </div>
      <div class="actions">
        <button class="start" :disabled="!st.player || busy" @click="cmd('startRecording')">{{ st.hasReplay ? 'Record new route' : 'Start recording' }}</button>
        <button class="stop" :disabled="!st.taking" @click="cmd('stopRecording')">Stop &amp; save</button>
      </div>
      <div v-if="st.hasReplay || st.last != null" class="times">
        <span v-if="st.hasReplay">{{ driverLabel(st.rivalDriver) }}’s best <b>{{ fmt(st.best) }}</b></span>
        <span v-if="st.last != null">Last <b>{{ fmt(st.last) }}</b></span>
        <span v-if="st.running && !busy && tick.d != null" :class="tick.d > 0 ? 'behind' : 'ahead'">{{ diff(tick.d) }}</span>
      </div>
      <details v-if="!busy">
        <summary>Race settings &amp; circuit timing</summary>
        <label><input type="checkbox" :checked="o.ghost" @change="cmd('ghost')" /> Show my replay car</label>
        <label>Replay car <select :value="o.mode" @change="cmd('mode', $event.target.value)"><option value="B">Live physics · my inputs</option><option value="A">Live physics · AI driver</option><option value="V">Recorded model</option></select></label>
        <label v-if="o.mode !== 'V'">{{ o.mode === 'A' ? 'AI assist' : 'Replay correction' }} <input type="range" min="0" max="1" step="0.05" :value="o.mode === 'A' ? o.assist : o.lock" @change="cmd('strength', Number($event.target.value))" /></label>
        <h4>Circuit timing</h4>
        <p>Set a lap line or load a circuit. Cross the line each lap to compare times.</p>
        <div class="tools"><button @click="cmd('setSF')">Set lap line here</button><button :disabled="!st.sf || st.pointToPoint" @click="cmd('addSector')">Add sector</button></div>
        <div class="tools"><select v-model="layout" @focus="cmd('layouts')"><option value="">Choose circuit</option><option v-for="l in layouts" :key="l.id" :value="l.id">{{ l.name }}</option></select><button :disabled="!layout" @click="cmd('useLayout', layout)">Load circuit</button></div>
        <div v-for="s in st.splits" :key="s.i">Sector {{ s.i }} · {{ fmt(s.split) }} {{ diff(s.diff) }}</div>
        <div class="tools"><button :disabled="!st.sf" @click="confirmAction('clearGates')">{{ pending === 'clearGates' ? 'Confirm clear' : 'Clear course lines' }}</button><button :disabled="!st.ownReplay || st.savingBest" @click="confirmAction('deleteBest')">{{ pending === 'deleteBest' ? 'Confirm delete' : 'Delete my ghost' }}</button></div>
      </details>
    </section>
  </div>
</template>
<script setup>
import { ref, computed, onMounted, onUnmounted } from "vue"
import { useBridge } from "@/bridge"
import { useEvents } from "@/services/events"
import { vBngTextInput } from "@/common/directives"
const { api } = useBridge()
const events = useEvents()
const st = ref({ opts: {} }), tick = ref({}), layout = ref(""), layouts = ref([]), pending = ref("")
const driversOpen = ref(false), newDriver = ref(""), driverNotice = ref("")
const driverLabel = id => st.value.drivers?.find(d => d.id === id)?.name || "Main"
const usingMain = computed(() => st.value.hasReplay && st.value.rivalDriver !== st.value.driver)
function addDriver() {
  driverNotice.value = ""
  if (newDriver.value.trim()) cmd("addDriver", newDriver.value.trim())
}
function chooseDriver(id) {
  driverNotice.value = ""
  if (id === st.value.driver && !st.value.nextDriver) driversOpen.value = false
  else cmd("selectDriver", id)
}
const minimizedKey = "hotlapGhost.hud.minimized"
const transparentKey = "hotlapGhost.hud.transparent"
function readFlag(key) {
  try { return localStorage.getItem(key) === "1" } catch { return false }
}
const minimized = ref(readFlag(minimizedKey))
const transparent = ref(readFlag(transparentKey))
const camera = ref(null)
// A mod can add arbitrary onboard camera names, including several cockpit seats.
// Only positively identified exterior views should draw the racing HUD.
const exteriorViews = /^(?:(?:orbit|pacenoteOrbit|chase|droneChase|external|free|smoothFree|scriptedFree|path|observer|topDown|crash|cinematic|steadycam|handheld)(?:$|[ ._-])|onboard[._ -](?:bumper|roof|wheel|wing)(?:$|[ ._0-9-]))/i
const cameraHidden = computed(() => !exteriorViews.test(camera.value || ""))

function setMinimized(value) {
  minimized.value = value
  try { localStorage.setItem(minimizedKey, value ? "1" : "0") } catch {}
}
function toggleTransparency() {
  transparent.value = !transparent.value
  try { localStorage.setItem(transparentKey, transparent.value ? "1" : "0") } catch {}
}

let confirmTimer
const o = computed(() => st.value.opts || {})
const busy = computed(() => st.value.taking || st.value.saving)
const racing = computed(() => st.value.running && st.value.valid && st.value.hasReplay)
const verdict = computed(() => {
  const r = st.value.result
  if (!r || r.outcome === 'first') return "First benchmark"
  if (r.outcome === 'tie') return "You tied your rival"
  const margin = Math.abs(r.margin).toFixed(3) + " s"
  return r.outcome === 'win' ? "You won by " + margin : "Rival won by " + margin
})
const heading = computed(() => {
  const s = st.value
  if (s.saving) return "Saving your ghost…"
  if (s.taking) return "● Recording your drive"
  if (!s.player) return "Waiting for a vehicle"
  if (s.running && !s.valid) return "Attempt canceled"
  if (racing.value) return o.value.ghost ? (usingMain.value ? "Racing Main’s ghost" : "Racing your best time") : "Timing your run"
  if (s.hasReplay && s.last != null && !s.running) return "Run finished"
  if (s.hasReplay) return "Rival ready"
  if (s.recordingLap && s.valid) return "Recording a circuit lap"
  return "Ready to record"
})
const instruction = computed(() => {
  const s = st.value
  if (s.saving) return "Writing the route and your driving inputs."
  if (s.taking) return s.msg || "Drive your route. Press Stop & save where you want it to finish."
  if (!s.player) return "Spawn a car in Freeroam to record a drive."
  if (s.running && !s.valid) return (s.reason || "Run interrupted") + ". Cross START again for a fresh attempt."
  if (s.msg && /canceled|could not|timed out/i.test(s.msg)) return s.msg
  if (usingMain.value) return (racing.value ? "Finish this run" : "Cross START and finish once") + " to set your own rival, even if Main is faster."
  if (racing.value) return s.pointToPoint ? "Follow your recorded route through yellow FINISH. Your attempt is being timed automatically." : "Follow the circuit and cross the lap line to compare times."
  if (s.hasReplay) return o.value.ghost ? "Cross blue START in the arrow’s direction. Faster runs automatically become your rival." : "Cross START to race the clock. Faster runs still update your best."
  if (s.recordingLap && s.valid) return "Cross the lap line to save a complete lap, or start a new recording here."
  return "Press Start recording where you want the race to begin."
})
function fmt(t) {
  if (t == null || !Number.isFinite(t)) return "0:00.000"
  const ms = Math.round(Math.abs(t)*1000)
  return Math.floor(ms/60000) + ":" + ((ms%60000)/1000).toFixed(3).padStart(6,"0")
}
function diff(t) { return t == null ? "" : (t >= 0 ? "+" : "−") + Math.abs(t).toFixed(3) + " s" }
const clock = computed(() => fmt(st.value.taking || st.value.running && st.value.valid ? tick.value.t : st.value.last))
function cmd(name, value) {
  const arg = value === undefined ? "" : ", " + api.serializeToLua(value)
  api.engineLua("extensions.hotlapGhost_main.ui(" + JSON.stringify(name) + arg + ")")
}
function confirmAction(name) {
  clearTimeout(confirmTimer)
  if (pending.value === name) { pending.value = ""; cmd(name); return }
  pending.value = name
  confirmTimer = setTimeout(() => { pending.value = "" }, 3000)
}
events.on("HotlapGhostState", s => {
  if (!s) return
  if (s.driverError) driverNotice.value = s.driverError
  if (s.driverAdded) {
    newDriver.value = ""
    driverNotice.value = "Select the new driver’s name to hand over."
  }
  if (st.value.driver && s.driver !== st.value.driver) {
    driversOpen.value = false
    driverNotice.value = pending.value = ""
    clearTimeout(confirmTimer)
  }
  if (s.taking !== st.value.taking || !s.running && !s.taking) tick.value = {}
  st.value = s
  if (s.layouts) layouts.value = s.layouts
})
events.on("HotlapGhostTick", t => { tick.value = t || {} })
events.on("onCameraNameChanged", data => {
  if (typeof data?.name === "string") camera.value = data.name
})
events.on("CameraConfigChanged", data => {
  if (Array.isArray(data?.cameraConfig)) camera.value = data.focusedFreeCameraName || data.focusedCamName || ""
})
onMounted(() => {
  api.engineLua('core_camera.getActiveCamName(0) or ""', name => {
    if (camera.value === null) camera.value = name || ""
  })
  cmd("state")
})
onUnmounted(() => clearTimeout(confirmTimer))
</script>
<style scoped>
.hlg-hud { width:100%; height:100%; pointer-events:none; }
:global(.ui-app-host.ui-app-host--interactive:has(.hlg-quiet)) { pointer-events:none; }
.hlg { width:100%; height:100%; padding:9px 11px; box-sizing:border-box; overflow:auto; background:rgba(17,21,26,.88); color:white; font:13px/1.3 Arial,sans-serif; }
.hlg,.hlg-restore { pointer-events:auto; }
.hlg-minimize,.hlg-opacity,.hlg-restore { display:grid; place-items:center; box-sizing:border-box; width:24px; height:24px; padding:0; line-height:1; cursor:pointer; }
.hlg-minimize,.hlg-opacity { flex:none; color:#dce5eb; background:transparent; border:1px solid #85939c; border-radius:50%; font-size:17px; }
.hlg-transparent .hlg { background:transparent; text-shadow:0 1px 3px #111; }
.hlg-transparent .hlg-restore { background:transparent; }
.hlg-opacity[aria-pressed="true"] { color:#8de8be; border-color:currentColor; }
.hlg-restore { border:1px solid rgba(255,255,255,.47); border-radius:50%; background:rgba(17,21,26,.18); color:rgba(255,255,255,.8); font:15px/1 Arial,sans-serif; }
.hlg-restore:hover,.hlg-restore:focus-visible,.hlg-minimize:focus-visible { color:white; background:rgba(17,21,26,.8); outline:1px solid white; }
header,.times,.actions,.tools { display:flex; align-items:center; justify-content:space-between; gap:7px; }
header { color:#cbd5df; } header strong,.times b { font-variant-numeric:tabular-nums; } header strong { margin-left:auto; font-size:17px; color:white; }
.driver-toggle { display:flex; align-items:center; justify-content:space-between; gap:6px; width:100%; margin:5px 0; background:transparent; text-align:left; }
.driver-toggle span:first-child,.driver-list button { overflow-wrap:anywhere; }
.driver-toggle span:last-child { flex:none; font-size:11px; }
.driver-picker { margin-bottom:7px; }
.driver-list,.driver-form { display:flex; gap:4px; margin:4px 0; }
.driver-list { flex-wrap:wrap; }
.driver-list button[aria-pressed="true"] { border-color:#89e7bb; color:#89e7bb; }
.driver-form input { min-width:0; flex:1; box-sizing:border-box; border:1px solid #667481; border-radius:3px; padding:4px 6px; background:#222a31; color:white; }
.driver-picker p { font-size:12px; }
h3 { font-size:17px; margin:6px 0 2px; } h3.live,.behind { color:#ff9b89; } .ahead { color:#89e7bb; }
p { margin:2px 0 8px; } button,select { color:white; background:#313b46; border:1px solid #667481; border-radius:3px; padding:5px 7px; cursor:pointer; }
.actions button { flex:1; font-weight:bold; } button.start:enabled { background:#15614f; } button.stop:enabled { background:#953c32; } button:disabled { opacity:.42; cursor:default; }
.result { display:grid; gap:2px; margin:5px 0 8px; } .result strong { font-size:16px; } .result small { color:#d6dfe5; }
.times { margin-top:5px; justify-content:flex-start; } details { margin-top:7px; } summary { cursor:pointer; color:#d6dfe5; }
label,.tools { margin:6px 0; display:flex; align-items:center; gap:5px; } .tools { justify-content:flex-start; } select { max-width:72%; } h4 { margin:9px 0 2px; }
</style>
