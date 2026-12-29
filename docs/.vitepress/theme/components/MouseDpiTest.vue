<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { dpi, median, nearest, type Unit } from '../data/dpi'

const unit = ref<Unit>('cm')
const distance = ref(10)
const state = ref<'idle' | 'wait' | 'move'>('idle')
const raw = ref(true)
const counts = ref(0)
const runs = ref<number[]>([])
const problem = ref('')
const ratio = ref(1)
const pad = ref<HTMLElement | null>(null)
let x = 0
let y = 0

const good = computed(() => Number.isFinite(distance.value) && distance.value >= 1 && distance.value <= 100)
const results = computed(() => runs.value.map((c) => Math.round(dpi(c, distance.value, unit.value))))
const middle = computed(() => (results.value.length ? Math.round(median(results.value)) : 0))
const spread = computed(() => (results.value.length > 1 ? (Math.max(...results.value) - Math.min(...results.value)) / middle.value : 0))
const scaled = computed(() => Math.round(middle.value * ratio.value))

function setUnit(next: Unit) {
  unit.value = next
  distance.value = next === 'cm' ? 10 : 4
  runs.value = []
}

async function lock(el: HTMLElement) {
  try {
    await el.requestPointerLock({ unadjustedMovement: true })
    raw.value = true
  } catch {
    raw.value = false
    await el.requestPointerLock()
  }
}

async function begin(event: MouseEvent) {
  if (event.button !== 0 || state.value !== 'idle' || !pad.value) return
  event.preventDefault()
  problem.value = ''
  if (!good.value) return void (problem.value = 'Enter a distance from 1 to 100.')
  ratio.value = window.devicePixelRatio
  state.value = 'wait'
  x = y = counts.value = 0
  try {
    await lock(pad.value)
    if (state.value === 'wait') state.value = 'move'
  } catch {
    state.value = 'idle'
    problem.value = 'The browser did not let the page read the mouse. Wait a second and try again.'
  }
}

function onMove(event: MouseEvent) {
  if (state.value !== 'move') return
  x += event.movementX
  y += event.movementY
  counts.value = Math.round(Math.hypot(x, y))
}

function end() {
  if (state.value === 'idle') return
  const measured = state.value === 'move'
  state.value = 'idle'
  document.exitPointerLock?.()
  if (measured && counts.value >= 50) runs.value = [...runs.value, counts.value].slice(-7)
  else problem.value = 'Hold the left button down while you move the mouse.'
}

function onLockChange() {
  // Escape ends the lock in the middle of a run.
  if (!document.pointerLockElement && state.value === 'move') state.value = 'idle'
}

onMounted(() => {
  document.addEventListener('mousemove', onMove)
  document.addEventListener('mouseup', end)
  document.addEventListener('pointerlockchange', onLockChange)
})
onBeforeUnmount(() => {
  document.removeEventListener('mousemove', onMove)
  document.removeEventListener('mouseup', end)
  document.removeEventListener('pointerlockchange', onLockChange)
})
</script>

<template>
  <div class="kt">
    <div class="tabs" role="group" aria-label="Unit">
      <button type="button" :aria-pressed="unit === 'cm'" @click="setUnit('cm')">cm</button>
      <button type="button" :aria-pressed="unit === 'in'" @click="setUnit('in')">inches</button>
      <label>Distance <input v-model.number="distance" type="number" min="1" max="100" step="0.5" @input="runs = []" /></label>
    </div>
    <div ref="pad" class="pad" :class="{ active: state === 'move' }" @mousedown="begin">
      <strong v-if="state === 'move'">Move {{ distance }} {{ unit }} sideways, then let go</strong>
      <strong v-else>Press the left button here and keep it down</strong>
      <span>{{ state === 'move' ? `${counts.toLocaleString('en')} counts` : runs.length ? `Measured ${runs.length} ${runs.length === 1 ? 'time' : 'times'}` : 'The pointer disappears while you measure' }}</span>
    </div>
    <p v-if="problem" class="verdict bad" role="status">{{ problem }}</p>
    <div v-if="runs.length" role="status">
      <p class="big">About {{ middle.toLocaleString('en') }} DPI</p>
      <p>The mouse is probably set to <strong>{{ nearest(middle).toLocaleString('en') }}</strong>.
        <template v-if="runs.length < 3"> Measure {{ 3 - runs.length }} more {{ runs.length === 2 ? 'time' : 'times' }} to be sure.</template>
        <template v-else-if="spread > 0.1"> Your results are far apart: {{ results.join(', ') }}. Move more slowly, along a ruler.</template>
        <template v-else> Results: {{ results.join(', ') }}.</template>
      </p>
      <p v-if="ratio !== 1" class="log">Your screen or this page is scaled to {{ Math.round(ratio * 100) }}%. Some browsers count in scaled pixels. If {{ nearest(middle).toLocaleString('en') }} isn't a step your mouse has, it is probably {{ nearest(scaled).toLocaleString('en') }}.</p>
      <p v-if="!raw" class="log">This browser can't switch off mouse acceleration, so the speed of your hand changes the result. Use Chrome or Edge on Windows or a Mac.</p>
      <button type="button" @click="runs = []">Start again</button>
    </div>
  </div>
</template>

<style scoped>
.kt { margin: 1.6rem 0 2rem; padding: 1.25rem; border-radius: 22px; background: linear-gradient(180deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.015)); box-shadow: inset 0 0 0 1px var(--line); }
.tabs { display: flex; gap: 8px; margin-bottom: 1rem; }
button { min-height: 44px; padding: 0.5rem 1rem; border: 0; border-radius: 999px; font: inherit; font-size: 0.92rem; color: var(--text); background: rgba(255, 255, 255, 0.07); box-shadow: inset 0 0 0 1px var(--line); cursor: pointer; }
button[aria-pressed='true'] { font-weight: 600; color: #18181b; background: var(--zinc-50); }
.pad { display: grid; gap: 6px; place-content: center; min-height: 190px; padding: 1rem; border-radius: 14px; text-align: center; background: rgba(0, 0, 0, 0.35); box-shadow: inset 0 0 0 1px var(--line); cursor: pointer; user-select: none; -webkit-user-select: none; touch-action: manipulation; }
.pad strong { font-size: 1.15rem; }
.pad span { font-size: 0.95rem; font-variant-numeric: tabular-nums; color: var(--dim); }
.pad.held { background: rgba(255, 255, 255, 0.1); }
.pad.active, .pad:focus-visible { outline: none; box-shadow: inset 0 0 0 1.5px var(--zinc-50); }
.pad.fault { box-shadow: inset 0 0 0 2px #ff9d94; }
.verdict { min-height: 1.6em; margin: 1rem 0; }
.verdict.bad { color: #ffb4ad; }
.log { font-size: 0.92rem; color: var(--dim); }
@media (max-width: 640px) { .kt { padding: 1rem 0.8rem; } }
.tabs { flex-wrap: wrap; align-items: center; }
.tabs label { display: flex; align-items: center; gap: 8px; margin-left: auto; font-size: 0.92rem; }
.tabs input { width: 5.5rem; min-height: 44px; padding: 0 0.8rem; border: 0; border-radius: 12px; font: inherit; font-size: 1rem; color: var(--text); background: rgba(0, 0, 0, 0.35); box-shadow: inset 0 0 0 1px var(--line); }
.big { margin: 1rem 0 0.4rem; font-size: 1.5rem; font-weight: 650; }
</style>
