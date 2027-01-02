<script setup lang="ts">
import { computed, onBeforeUnmount, ref } from 'vue'
import { stage, switches } from '../data/press'
import { useSwitchSound } from '../composables/useSwitchSound'

/** Press a Cherry MX switch slowly and see where it registers. `only` limits the list. */
const props = defineProps<{ only?: string[] }>()
const list = computed(() => switches.filter((s) => !props.only || props.only.includes(s.id)))
const id = ref(props.only?.[0] ?? 'red')
const current = computed(() => switches.find((s) => s.id === id.value)!)
const depth = ref(0)
const text = computed(() => stage(current.value, depth.value))
const registered = computed(() => depth.value >= current.value.registers)
/** Drawing scale: 12 units are 1 mm. */
const y = (mm: number) => mm * 12
const { load, play } = useSwitchSound()
let frame = 0

function choose(next: string) {
  cancelAnimationFrame(frame)
  id.value = next
  depth.value = 0
}

/** One slow keystroke: down in 0.6 s, a short hold, back up. */
async function press() {
  cancelAnimationFrame(frame)
  const s = current.value
  if (s.pack) {
    try {
      await load(s.pack)
    } catch {
      // The drawing still moves without the sound.
    }
    if (current.value.id !== s.id) return
  }
  const start = performance.now()
  let heard = false
  const tick = (now: number) => {
    const t = (now - start) / 600
    depth.value = t < 1 ? s.total * Math.max(0, t) : t < 1.6 ? s.total : Math.max(0, s.total * (1 - (t - 1.6) * 2))
    if (!heard && t >= 1) {
      heard = true
      if (s.pack) play(s.pack)
    }
    if (t < 2.1) frame = requestAnimationFrame(tick)
    else depth.value = 0
  }
  frame = requestAnimationFrame(tick)
}
function slide(event: Event) {
  cancelAnimationFrame(frame)
  depth.value = Number((event.target as HTMLInputElement).value)
}
onBeforeUnmount(() => cancelAnimationFrame(frame))
</script>

<template>
  <div class="sp">
    <div class="chips" role="group" aria-label="Cherry MX switch">
      <button v-for="s in list" :key="s.id" type="button" :aria-pressed="id === s.id" @click="choose(s.id)"><i :style="{ background: s.stem }" />{{ s.name }}</button>
    </div>
    <div class="body">
      <svg viewBox="0 0 220 170" role="img" :aria-label="`Cherry MX ${current.name} pressed ${depth.toFixed(1)} mm`">
        <g :transform="`translate(0 ${y(depth)})`">
          <rect x="38" y="14" width="104" height="26" rx="7" class="cap" :class="{ on: registered }" />
          <rect x="74" y="40" width="32" height="62" rx="3" :fill="current.stem" class="stem" />
        </g>
        <rect x="46" y="94" width="88" height="66" rx="6" class="housing" />
        <g class="scale">
          <line x1="160" x2="160" y1="14" :y2="14 + y(current.total)" />
          <line x1="153" x2="167" y1="14" y2="14" />
          <line x1="153" x2="167" :y1="14 + y(current.registers)" :y2="14 + y(current.registers)" />
          <line x1="153" x2="167" :y1="14 + y(current.total)" :y2="14 + y(current.total)" />
          <text x="173" :y="18 + y(current.registers)">{{ current.registers.toFixed(1) }} mm</text>
          <text x="173" :y="18 + y(current.total)">{{ current.total.toFixed(1) }} mm</text>
          <circle cx="160" :cy="14 + y(depth)" r="5" />
        </g>
      </svg>
      <div>
        <p class="name"><strong>MX {{ current.name }}</strong> {{ current.feel.toLowerCase() }}, {{ current.force }} cN</p>
        <p>{{ current.note }}</p>
        <label>How far down
          <input type="range" min="0" :max="current.total" step="0.1" :value="depth" :aria-valuetext="`${depth.toFixed(1)} mm`" @input="slide" />
        </label>
        <p class="stage" :class="{ on: registered }">{{ text }}</p>
        <button type="button" @click="press">{{ current.pack ? 'Press the key with sound' : 'Press the key' }}</button>
        <small v-if="!current.pack">We have no recording of this one.</small>
      </div>
    </div>
  </div>
</template>

<style scoped>
.sp { margin: 1.6rem 0 2rem; padding: 1.25rem; border-radius: 22px; background: linear-gradient(180deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.015)); box-shadow: inset 0 0 0 1px var(--line); }
.chips { display: flex; flex-wrap: wrap; gap: 8px; margin-bottom: 1.2rem; }
button { display: inline-flex; align-items: center; gap: 8px; min-height: 44px; padding: 0.5rem 1rem; border: 0; border-radius: 999px; font: inherit; font-size: 0.92rem; color: var(--text); background: rgba(255, 255, 255, 0.07); box-shadow: inset 0 0 0 1px var(--line); cursor: pointer; }
button:focus-visible, input:focus-visible { outline: 2px solid var(--zinc-50); outline-offset: 2px; }
button[aria-pressed='true'] { font-weight: 600; color: #18181b; background: var(--zinc-50); }
i { width: 13px; height: 13px; border-radius: 50%; box-shadow: 0 0 0 1px rgba(255, 255, 255, 0.45), 0 0 0 2px rgba(0, 0, 0, 0.3); }
.body { display: grid; grid-template-columns: 240px 1fr; gap: 1.5rem; align-items: center; }
svg { display: block; width: 100%; }
.cap { fill: var(--zinc-700); }
.cap.on { fill: var(--zinc-50); }
.stem { stroke: rgba(255, 255, 255, 0.35); }
.housing { fill: #2b2a2c; stroke: rgba(255, 255, 255, 0.28); }
.scale line { stroke: var(--zinc-500); stroke-width: 1.5; }
.scale text { font-size: 12px; fill: var(--zinc-300); }
.scale circle { fill: var(--zinc-50); }
.sp p { margin: 0 0 0.6rem; }
.name { color: var(--dim); }
.name strong { margin-right: 6px; font-size: 1.15rem; color: var(--text); }
label { display: block; font-size: 0.92rem; color: var(--dim); }
input { display: block; width: 100%; height: 32px; margin: 0; accent-color: var(--zinc-50); }
.stage { min-height: 3.2em; color: var(--dim); }
.stage.on { color: var(--text); }
small { display: block; margin-top: 0.5rem; color: var(--dim); }
@media (max-width: 640px) { .sp { padding: 1rem 0.8rem; } .body { grid-template-columns: 1fr; gap: 1rem; } svg { max-width: 230px; margin: 0 auto; } }
</style>
