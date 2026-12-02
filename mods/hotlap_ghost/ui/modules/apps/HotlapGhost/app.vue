<template>
  <div class="bngApp hlg">
    <div class="top">
      <div class="lap" :class="{ invalid: tick.t != null && tick.valid === false }">{{ fmt(tick.t) }}</div>
      <div class="delta" :class="deltaClass">{{ fmtDelta(tick.d) }}</div>
    </div>
    <div class="times">
      <span>Last <b>{{ fmt(st.last) }}</b></span>
      <span>Best <b>{{ fmt(st.best) }}</b></span>
      <span>Session <b>{{ fmt(st.sessionBest) }}</b></span>
    </div>
    <div v-if="st.splits && st.splits.length" class="splits">
      <div v-for="s in st.splits" :key="s.i" class="split">
        <span>S{{ s.i }}</span><span>{{ fmt(s.split) }}</span>
        <span :class="cls(s.diff)">{{ fmtDelta(s.diff) }}</span>
        <span :class="cls(s.sectorDiff)">{{ fmtDelta(s.sectorDiff) }}</span>
      </div>
    </div>
    <div class="status">{{ statusText }}</div>

    <div class="btns">
      <button @click="cmd('setSF')">Set start/finish</button>
      <button :disabled="!st.sf" @click="cmd('addSector')">Add sector</button>
      <button @click="cmd('clearGates')">Clear gates</button>
    </div>
    <div class="btns">
      <button :class="{ on: o.ghost }" @click="cmd('ghost')">Ghost</button>
      <button :class="{ on: o.record }" @click="cmd('record')">Record</button>
      <button :class="{ on: o.evolve }" :disabled="!o.record" @click="cmd('evolve')">Evolve</button>
      <button @click="cmd('mode')">{{ o.mode === 'A' ? 'Mode: AI driver' : 'Mode: Exact replay' }}</button>
    </div>
    <div class="slider">
      <span>{{ o.mode === 'A' ? 'AI assist' : 'Pose lock' }}</span>
      <input type="range" min="0" max="1" step="0.05" :value="strength" @change="cmd('strength', Number($event.target.value))" />
      <span class="num">{{ Number(strength).toFixed(2) }}</span>
    </div>
    <div class="btns">
      <select v-model="layout" @focus="loadLayouts">
        <option value="">Map layouts...</option>
        <option v-for="l in layouts" :key="l.id" :value="l.id">{{ l.name }}</option>
      </select>
      <button :disabled="!layout" @click="cmd('useLayout', layout)">Use</button>
      <button :class="{ warn: confirmDelete }" :disabled="st.best == null" @click="deleteBest">{{ confirmDelete ? 'Confirm?' : 'Delete best' }}</button>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from "vue"
import { useBridge } from "@/bridge"
import { useEvents } from "@/services/events"

const { api } = useBridge()
const events = useEvents()

const st = ref({ opts: {} })
const tick = ref({})
const layouts = ref([])
const layout = ref("")
const confirmDelete = ref(false)

const o = computed(() => st.value.opts || {})
const strength = computed(() => (o.value.mode === "A" ? o.value.assist : o.value.lock) ?? 0.5)
const deltaClass = computed(() => cls(tick.value.d))
const statusText = computed(() => {
  const s = st.value
  if (!s.level) return "Load a map to start."
  if (!s.sf) return "Drive to the start/finish and press Set start/finish (or pick a map layout)."
  const parts = [`${s.sectors} sector${s.sectors === 1 ? "" : "s"}`]
  if (s.layout) parts.push(s.layout)
  parts.push(`ghost: ${s.ghost}`)
  if (s.msg) parts.push(s.msg)
  return parts.join(" | ")
})

function arg(v) { return typeof v === "number" ? String(v) : JSON.stringify(String(v)) }
function cmd(name, value) {
  const a = value === undefined ? "" : ", " + arg(value)
  api.engineLua(`extensions.hotlapGhost_main.ui(${arg(name)}${a})`)
}
function loadLayouts() { cmd("layouts") }
function deleteBest() {
  if (!confirmDelete.value) {
    confirmDelete.value = true
    setTimeout(() => (confirmDelete.value = false), 3000)
    return
  }
  confirmDelete.value = false
  cmd("deleteBest")
}
function fmt(t) {
  if (t == null || !isFinite(t)) return "-:--.---"
  const ms = Math.round(Math.abs(t) * 1000)
  const m = Math.floor(ms / 60000)
  const s = ((ms % 60000) / 1000).toFixed(3).padStart(6, "0")
  return `${t < 0 ? "-" : ""}${m}:${s}`
}
function fmtDelta(d) {
  if (d == null || !isFinite(d)) return ""
  return (d >= 0 ? "+" : "-") + Math.abs(d).toFixed(3)
}
function cls(d) {
  if (d == null || !isFinite(d)) return ""
  return d > 0 ? "slower" : "faster"
}

events.on("HotlapGhostState", (s) => {
  st.value = s || { opts: {} }
  if (s && s.layouts) layouts.value = s.layouts
})
events.on("HotlapGhostTick", (t) => { tick.value = t || {} })

onMounted(() => cmd("state"))
</script>

<style scoped lang="scss">
.hlg {
  width: 100%;
  height: 100%;
  padding: 6px 8px;
  box-sizing: border-box;
  overflow: auto;
  background: rgba(0, 0, 0, 0.6);
  color: #fff;
  font-size: 0.85em;
}
.top {
  display: flex;
  justify-content: space-between;
  align-items: baseline;
  font-family: monospace;
}
.lap { font-size: 2em; }
.lap.invalid { color: #aaa; text-decoration: line-through; }
.delta { font-size: 1.6em; }
.times {
  display: flex;
  justify-content: space-between;
  font-family: monospace;
  margin: 2px 0 4px;
}
.splits { font-family: monospace; margin-bottom: 4px; }
.split { display: grid; grid-template-columns: 2.5em 1fr 1fr 1fr; }
.faster { color: #4cd964; }
.slower { color: #ff5a4f; }
.status { min-height: 2.4em; opacity: 0.85; margin-bottom: 4px; }
.btns { display: flex; flex-wrap: wrap; gap: 4px; margin-bottom: 4px; }
button, select {
  flex: 1 1 auto;
  background: rgba(255, 255, 255, 0.12);
  color: #fff;
  border: 1px solid rgba(255, 255, 255, 0.25);
  border-radius: 3px;
  padding: 3px 6px;
  cursor: pointer;
}
select option { color: #000; }
button:disabled { opacity: 0.4; cursor: default; }
button.on { background: rgba(255, 102, 0, 0.75); }
button.warn { background: rgba(200, 30, 30, 0.85); }
.slider { display: flex; align-items: center; gap: 6px; margin-bottom: 4px; }
.slider input { flex: 1; }
.num { font-family: monospace; width: 3em; text-align: right; }
</style>
