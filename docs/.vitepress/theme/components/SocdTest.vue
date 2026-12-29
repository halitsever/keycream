<script setup lang="ts">
import { computed, onBeforeUnmount, ref } from 'vue'
import { readRound, type KeyStep, type Round } from '../data/socd'

const PAIRS: Record<string, { codes: [string, string]; names: [string, string] }> = {
  ad: { codes: ['KeyA', 'KeyD'], names: ['A', 'D'] },
  ws: { codes: ['KeyW', 'KeyS'], names: ['W', 'S'] },
  arrows: { codes: ['ArrowLeft', 'ArrowRight'], names: ['←', '→'] },
}
const pick = ref('ad')
const pair = computed(() => PAIRS[pick.value])
const active = ref(false)
const down = ref(new Set<string>())
const rounds = ref<Round[]>([])
let steps: KeyStep[] = []
let timer = 0

const name = (code: string) => pair.value.names[pair.value.codes.indexOf(code)]
const next = computed(() => {
  const [a, b] = pair.value.names
  return rounds.value.some((r) => name(r.first) === a) && !rounds.value.some((r) => name(r.first) === b) ? [b, a] : [a, b]
})

function text(r: Round) {
  const a = name(r.first)
  const b = name(r.other)
  if (r.mode === 'both') return `No SOCD. ${a} and ${b} were down together for ${r.gap} ms.`
  if (r.mode === 'last') return `Last input wins, as with Snap Tap. ${b} took over from ${a} within ${r.gap} ms, and ${a} came back when you let go of ${b}.`
  if (r.mode === 'switched') return `${b} came and ${a} was gone, ${r.gap} ms apart. Either you let go of ${a}, or your keyboard doesn't bring it back. Try again and keep ${a} down to the end.`
  if (r.mode === 'neutral') return `Neutral. While you held both, the computer saw neither.`
  return `Only ${a} arrived. If you pressed ${b} too, ${a} wins on your keyboard.`
}

function finish() {
  const round = readRound(steps, pair.value.codes)
  steps = []
  if (round) rounds.value = [round, ...rounds.value].slice(0, 6)
}

function step(event: KeyboardEvent, isDown: boolean) {
  if (event.code === 'Tab') return
  if (isDown) event.preventDefault()
  if (event.repeat || !pair.value.codes.includes(event.code)) return
  window.clearTimeout(timer)
  if (isDown) down.value.add(event.code)
  else down.value.delete(event.code)
  steps.push({ key: event.code, down: isDown, at: event.timeStamp })
  // With "neutral" both keys look released in the middle of a round, so wait a moment.
  if (!down.value.size) timer = window.setTimeout(finish, 1500)
}

function reset() {
  window.clearTimeout(timer)
  steps = []
  down.value.clear()
  rounds.value = []
}

function leave() {
  active.value = false
  down.value.clear()
  steps = []
  window.clearTimeout(timer)
}

onBeforeUnmount(() => window.clearTimeout(timer))
</script>

<template>
  <div class="kt">
    <div class="tabs" role="group" aria-label="Keys to test">
      <button v-for="(p, id) in PAIRS" :key="id" type="button" :aria-pressed="pick === id" @click="pick = String(id); reset()">{{ p.names.join(' + ') }}</button>
    </div>
    <div class="pad" :class="{ active }" tabindex="0" role="application" aria-label="Key test area. Press Tab to leave." @keydown="step($event, true)" @keyup="step($event, false)" @focus="active = true" @blur="leave">
      <template v-if="active">
        <strong>Hold {{ next[0] }}. Press {{ next[1] }} too. Let go of {{ next[1] }}, then of {{ next[0] }}.</strong>
        <span class="caps"><kbd v-for="(code, i) in pair.codes" :key="code" :class="{ on: down.has(code) }">{{ pair.names[i] }}</kbd></span>
        <span>Take about a second for each step</span>
      </template>
      <strong v-else>Click here to start</strong>
    </div>
    <ul v-if="rounds.length" class="done" role="status">
      <li v-for="(r, i) in rounds" :key="rounds.length - i"><strong>{{ name(r.first) }} first:</strong> {{ text(r) }}</li>
    </ul>
    <button v-if="rounds.length" type="button" @click="reset">Start again</button>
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
.caps { display: flex; justify-content: center; gap: 10px; margin: 6px 0; }
kbd { display: grid; place-items: center; width: 56px; height: 56px; border-radius: 12px; font: inherit; font-size: 1.2rem; font-weight: 600; color: var(--text); background: rgba(255, 255, 255, 0.08); box-shadow: inset 0 0 0 1px var(--line); }
kbd.on { color: #18181b; background: var(--zinc-50); }
.done { margin: 1rem 0 0; padding: 0; list-style: none; }
.done li { margin: 0 0 0.6rem; }
</style>
