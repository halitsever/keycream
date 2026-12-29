<script setup lang="ts">
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { ClickTest, type Press, type Tally } from '../data/clicks'

const BUTTONS = ['Left', 'Middle', 'Right', 'Back', 'Forward']
const NEEDED = 20
const test = new ClickTest()
const mode = ref<'mouse' | 'keyboard'>('mouse')
const rows = ref<[string, Tally][]>([])
const last = ref<Press | null>(null)
const faults = ref<Press[]>([])
const held = ref(false)
const active = ref(false)

const total = computed(() => rows.value.reduce((n, [, t]) => n + t.presses, 0))
const bad = computed(() => rows.value.filter(([, t]) => t.faults).map(([id]) => id))
const verdict = computed(() => {
  const thing = mode.value === 'mouse' ? 'button' : 'key'
  if (bad.value.length) return `${bad.value.join(', ')}: a second press came faster than a finger can do it. Go on slowly. If it happens again, the switch under this ${thing} is probably worn.`
  if (!total.value) return ''
  const most = Math.max(...rows.value.map(([, t]) => t.presses))
  if (most < NEEDED) return `No fault so far. Press the same ${thing} ${NEEDED - most} more ${NEEDED - most === 1 ? 'time' : 'times'}.`
  return `No fault in ${most} presses. If the problem only shows up now and then, try 100.`
})

function add(id: string, at: number) {
  const press = test.press(id, at)
  last.value = press
  if (press.fault) faults.value = [press, ...faults.value].slice(0, 5)
  rows.value = [...test.tally]
}

function reset() {
  test.clear()
  rows.value = []
  faults.value = []
  last.value = null
}

function setMode(next: 'mouse' | 'keyboard') {
  mode.value = next
  reset()
}

function onMousedown(event: MouseEvent) {
  if (mode.value !== 'mouse') return
  // Stops the scroll mode of the middle button and text selection.
  event.preventDefault()
  held.value = true
  add(BUTTONS[event.button] ?? `Button ${event.button + 1}`, event.timeStamp)
}

function onMouseup(event: MouseEvent) {
  held.value = false
  test.release(BUTTONS[event.button] ?? `Button ${event.button + 1}`, event.timeStamp)
}

const label = (event: KeyboardEvent) => event.code.replace(/^(Key|Digit)/, '')

function onKeydown(event: KeyboardEvent) {
  // Tab stays free, so the test never traps keyboard users.
  if (mode.value !== 'keyboard' || event.code === 'Tab' || !event.code) return
  event.preventDefault()
  if (!event.repeat) add(label(event), event.timeStamp)
}

function onKeyup(event: KeyboardEvent) {
  if (mode.value === 'keyboard') test.release(label(event), event.timeStamp)
}

onMounted(() => window.addEventListener('mouseup', onMouseup))
onBeforeUnmount(() => window.removeEventListener('mouseup', onMouseup))
</script>

<template>
  <div class="dc">
    <div class="tabs" role="group" aria-label="What to test">
      <button type="button" :aria-pressed="mode === 'mouse'" @click="setMode('mouse')">Mouse</button>
      <button type="button" :aria-pressed="mode === 'keyboard'" @click="setMode('keyboard')">Keyboard</button>
    </div>
    <div
      class="pad"
      :class="{ held, active: active && mode === 'keyboard', fault: last?.fault }"
      :tabindex="mode === 'keyboard' ? 0 : undefined"
      :role="mode === 'keyboard' ? 'application' : undefined"
      :aria-label="mode === 'keyboard' ? 'Keyboard test area. Press Tab to leave.' : undefined"
      @mousedown="onMousedown"
      @contextmenu.prevent
      @auxclick.prevent
      @keydown="onKeydown"
      @keyup="onKeyup"
      @focus="active = true"
      @blur="active = false"
    >
      <strong v-if="mode === 'mouse'">Click here, about once a second</strong>
      <strong v-else>{{ active ? 'Press one key, about once a second' : 'Click here, then press the key' }}</strong>
      <span>{{ last ? (last.gap === null ? `${last.id}: first press` : `${last.id}: ${last.gap.toLocaleString('en')} ms after the last press`) : mode === 'mouse' ? 'Every button of the mouse works' : 'Tab leaves the test' }}</span>
    </div>
    <p class="verdict" :class="{ bad: bad.length }" role="status">{{ verdict }}</p>
    <table v-if="rows.length">
      <thead><tr><th>{{ mode === 'mouse' ? 'Button' : 'Key' }}</th><th>Presses</th><th>Faults</th></tr></thead>
      <tbody><tr v-for="[id, t] in rows" :key="id"><td>{{ id }}</td><td>{{ t.presses }}</td><td>{{ t.faults }}</td></tr></tbody>
    </table>
    <p v-if="faults.length" class="log">Last faults: {{ faults.map((f) => `${f.id} after ${f.gap} ms`).join(', ') }}</p>
    <button v-if="rows.length" type="button" @click="reset">Start again</button>
  </div>
</template>

<style scoped>
.dc { margin: 1.6rem 0 2rem; padding: 1.25rem; border-radius: 22px; background: linear-gradient(180deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.015)); box-shadow: inset 0 0 0 1px var(--line); }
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
@media (max-width: 640px) { .dc { padding: 1rem 0.8rem; } }
</style>
