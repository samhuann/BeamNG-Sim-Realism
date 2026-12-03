<template>
  <div class="coach" aria-live="polite">
    <div v-if="tip" class="note">
      <b>{{ tip.title }}</b><span>{{ tip.mistake }}</span>
      <div v-if="tip.nextTime" class="next">Next time · {{ tip.nextTime }}</div>
    </div>
  </div>
</template>
<script setup>
import { ref, onUnmounted } from "vue"
import { useEvents } from "@/services/events"
const events = useEvents()
const tip = ref(null)
let timer
function clear() { clearTimeout(timer); tip.value = null }
events.on("ManualShiftCoach", t => {
  if (!t || !t.mistake || (!t.nextTime && tip.value?.nextTime)) return
  clear()
  tip.value = t
  timer = setTimeout(clear, (t.ttl || 6) * 1000)
})
events.on("VehicleChange", clear)
onUnmounted(clear)
</script>
<style scoped>
.coach { width:100%; height:100%; pointer-events:none; }
.note { width:fit-content; max-width:100%; box-sizing:border-box; padding:3px 5px; border-radius:3px; background:rgba(11,16,19,.83); color:#f7f8fa; font:10px/1.3 Arial,sans-serif; text-shadow:0 1px 1px #111; }
.note b { color:#abe2ec; margin-right:5px; } .next { color:#dce9de; }
</style>
