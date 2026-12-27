<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, ref } from 'vue'
import { useSwitchSound } from '../composables/useSwitchSound'
import { scanCodes } from '../data/keymap'
import { packs } from '../data/packs'
import { numpad, rows, words, type Layout } from '../data/turkce'

const sound = useSwitchSound()
const mode = ref<'tus' | 'hiz'>('tus')
const layout = ref<Layout>('q')
const pack = ref('')

async function pickSound() {
  if (!pack.value) return
  sound.ensureContext()
  await sound.load(pack.value).catch(() => (pack.value = ''))
}

/* Tuş testi */
const board = computed(() => rows(layout.value))
const down = ref(new Set<string>())
const tested = ref(new Set<string>())
const doubled = ref(new Map<string, number>())
const most = ref(0)
const last = ref<{ code: string; key: string; held: number | null } | null>(null)
const listening = ref(false)
const pressedAt = new Map<string, number>()
const releasedAt = new Map<string, number>()
/** A second press this soon after a release is faster than a finger, so the switch probably bounced. */
const BOUNCE_MS = 40

const labels = computed(() => new Map([...board.value.flat(), ...numpad].map(([code, label]) => [code, label])))
const name = (code: string) => labels.value.get(code) ?? code
const letters = computed(() => board.value.flat().map(([code]) => code).filter((code) => /^(Key|Digit)|^(BracketLeft|BracketRight|Semicolon|Quote|Comma|Period|Slash|Backslash)$/.test(code)))
const missing = computed(() => letters.value.filter((code) => !tested.value.has(code)))

function onKeydown(event: KeyboardEvent) {
  // Shift + Tab stays free, so the test never traps keyboard users.
  if (event.code === 'Tab' && event.shiftKey) return
  event.preventDefault()
  const { code } = event
  if (event.repeat || !code || down.value.has(code)) return
  const now = event.timeStamp
  const gap = now - (releasedAt.get(code) ?? -Infinity)
  if (gap < BOUNCE_MS) doubled.value.set(code, (doubled.value.get(code) ?? 0) + 1)
  pressedAt.set(code, now)
  down.value.add(code)
  tested.value.add(code)
  most.value = Math.max(most.value, down.value.size)
  last.value = { code, key: event.key === ' ' ? 'Boşluk' : event.key, held: null }
  if (pack.value) sound.play(pack.value, scanCodes[code])
}

function onKeyup(event: KeyboardEvent) {
  const { code } = event
  releasedAt.set(code, event.timeStamp)
  down.value.delete(code)
  // macOS sends no keyup for keys released while Command is down.
  if (code.startsWith('Meta')) down.value.clear()
  if (last.value?.code === code) last.value.held = Math.round(event.timeStamp - (pressedAt.get(code) ?? event.timeStamp))
}

function onBlur() {
  listening.value = false
  down.value.clear()
}

function resetKeys() {
  down.value.clear()
  tested.value.clear()
  doubled.value.clear()
  releasedAt.clear()
  most.value = 0
  last.value = null
}

/* Hız testi */
const minutes = ref(1)
const list = ref<string[]>([])
const marks = ref<boolean[]>([])
const typed = ref('')
const left = ref(60)
const phase = ref<'hazir' | 'yaziyor' | 'bitti'>('hazir')
const strokes = ref(0)
const wrong = ref<{ want: string; got: string }[]>([])
const lines = ref<HTMLElement | null>(null)
const field = ref<HTMLInputElement | null>(null)
const shift = ref(0)
let endsAt = 0
let timer = 0

const right = computed(() => marks.value.filter(Boolean).length)
const accuracy = computed(() => (marks.value.length ? Math.round((right.value / marks.value.length) * 100) : 0))
const perMinute = computed(() => Math.round(right.value / minutes.value))
const clock = computed(() => `${Math.floor(left.value / 60)}:${String(left.value % 60).padStart(2, '0')}`)

function draw(count: number) {
  const out: string[] = []
  while (out.length < count) {
    const word = words[Math.floor(Math.random() * words.length)]
    if (word !== out[out.length - 1]) out.push(word)
  }
  return out
}

function resetSpeed() {
  window.clearInterval(timer)
  list.value = draw(minutes.value * 160)
  marks.value = []
  wrong.value = []
  typed.value = ''
  strokes.value = 0
  shift.value = 0
  left.value = minutes.value * 60
  phase.value = 'hazir'
}

function setMode(next: 'tus' | 'hiz') {
  mode.value = next
  if (next === 'hiz' && !list.value.length) resetSpeed()
}

function setMinutes(value: number) {
  minutes.value = value
  resetSpeed()
}

async function restart() {
  resetSpeed()
  await nextTick()
  field.value?.focus()
}

function tick() {
  left.value = Math.max(0, Math.ceil((endsAt - performance.now()) / 1000))
  if (left.value > 0) return
  window.clearInterval(timer)
  phase.value = 'bitti'
  typed.value = ''
}

function commit(value: string) {
  const want = list.value[marks.value.length]
  const ok = value === want
  marks.value.push(ok)
  if (!ok) wrong.value.push({ want, got: value })
  if (marks.value.length >= list.value.length - 20) list.value.push(...draw(100))
}

/** Works on phones too: a word counts when the field gets a space, whatever key event came with it. */
function onType(event: Event) {
  if (phase.value === 'bitti') return
  const input = event.target as HTMLInputElement
  if (phase.value === 'hazir') {
    if (!input.value.trim()) return (typed.value = input.value = '')
    phase.value = 'yaziyor'
    endsAt = performance.now() + minutes.value * 60000
    timer = window.setInterval(tick, 200)
  }
  if (pack.value) sound.play(pack.value)
  strokes.value++
  if (/\s/.test(input.value)) {
    const parts = input.value.split(/\s+/)
    const rest = parts.pop() ?? ''
    for (const part of parts) if (part) commit(part)
    typed.value = input.value = rest
    void nextTick(follow)
  } else typed.value = input.value
}

/** Keeps the current word on the first visible line. */
function follow() {
  const word = lines.value?.children[marks.value.length] as HTMLElement | undefined
  if (word) shift.value = word.offsetTop
}

const current = computed(() => {
  if (phase.value !== 'yaziyor' || !typed.value) return ''
  return list.value[marks.value.length]?.startsWith(typed.value) ? '' : 'off'
})

onBeforeUnmount(() => window.clearInterval(timer))
</script>

<template>
  <div class="board">
    <div class="bar">
      <div class="tabs" role="group" aria-label="Test türü">
        <button type="button" :aria-pressed="mode === 'tus'" @click="setMode('tus')">Tuş testi</button>
        <button type="button" :aria-pressed="mode === 'hiz'" @click="setMode('hiz')">Hız testi</button>
      </div>
      <label class="sound">
        <span>Tuş sesi</span>
        <select v-model="pack" @change="pickSound">
          <option value="">Kapalı</option>
          <option v-for="p in packs" :key="p.id" :value="p.id">{{ p.name }}</option>
        </select>
      </label>
    </div>

    <div v-if="mode === 'tus'">
      <div
        class="keys"
        :class="{ listening }"
        tabindex="0"
        role="application"
        aria-label="Tuş testi alanı. Çıkmak için Shift ve Tab tuşlarına birlikte basın."
        @keydown="onKeydown"
        @keyup="onKeyup"
        @focus="listening = true"
        @blur="onBlur"
      >
        <p class="hint">{{ listening ? 'Tuşlara basın. Çıkmak için dışarı tıklayın ya da Shift + Tab.' : 'Başlamak için klavyeye tıklayın.' }}</p>
        <div v-for="(row, r) in board" :key="r" class="row" aria-hidden="true">
          <span v-for="[code, label, width] in row" :key="code" class="key" :class="{ done: tested.has(code), down: down.has(code), bad: doubled.has(code) }" :style="{ flexGrow: width ?? 1 }">{{ label }}</span>
        </div>
        <div class="row pad" aria-hidden="true">
          <span v-for="[code, label] in numpad" :key="code" class="key" :class="{ done: tested.has(code), down: down.has(code), bad: doubled.has(code) }">{{ label }}</span>
        </div>
      </div>
      <dl class="stats">
        <div><dt>Çalışan tuş</dt><dd>{{ tested.size }}</dd></div>
        <div><dt>Aynı anda en çok</dt><dd>{{ most }}</dd></div>
        <div><dt>Son tuş</dt><dd>{{ last ? last.key : '–' }}</dd></div>
        <div><dt>Basılı kalma</dt><dd>{{ last?.held != null ? `${last.held} ms` : '–' }}</dd></div>
      </dl>
      <p v-if="doubled.size" class="note warn" role="status">Çift basma şüphesi: <template v-for="([code, count], i) in [...doubled]" :key="code">{{ i ? ', ' : '' }}{{ name(code) }} ({{ count }} kez)</template>. Aynı tuşa birkaç kez daha basıp tekrarladığını görün.</p>
      <p v-if="tested.size && missing.length" class="note">Henüz basılmayan harf ve rakamlar: {{ missing.map(name).join(' ') }}</p>
      <p v-else-if="tested.size" class="note" role="status">Bütün harf ve rakam tuşları çalışıyor.</p>
      <div class="actions">
        <button type="button" @click="resetKeys">Sıfırla</button>
        <button type="button" @click="layout = layout === 'q' ? 'f' : 'q'">{{ layout === 'q' ? 'F klavyeye geç' : 'Q klavyeye geç' }}</button>
      </div>
    </div>

    <div v-else>
      <div class="actions top" role="group" aria-label="Süre">
        <button v-for="m in [1, 3, 5]" :key="m" type="button" :aria-pressed="minutes === m" @click="setMinutes(m)">{{ m }} dakika</button>
        <span class="clock" role="timer">{{ clock }}</span>
      </div>
      <template v-if="phase !== 'bitti'">
        <div class="view" aria-hidden="true">
          <div ref="lines" class="words" :style="{ transform: `translateY(-${shift}px)` }">
            <span v-for="(word, i) in list" :key="i" :class="i < marks.length ? (marks[i] ? 'ok' : 'no') : i === marks.length ? `now ${current}` : ''">{{ word }}</span>
          </div>
        </div>
        <label class="field">
          <span>Sıradaki kelime: <strong>{{ list[marks.length] }}</strong></span>
          <input ref="field" :value="typed" type="text" autocomplete="off" autocapitalize="none" autocorrect="off" spellcheck="false" placeholder="Yazmaya başlayınca süre işler" @input="onType" />
        </label>
      </template>
      <div v-else role="status">
        <dl class="stats">
          <div><dt>Dakikada doğru kelime</dt><dd>{{ perMinute }}</dd></div>
          <div><dt>Toplam doğru</dt><dd>{{ right }}</dd></div>
          <div><dt>Yanlış</dt><dd>{{ wrong.length }}</dd></div>
          <div><dt>Doğruluk</dt><dd>%{{ accuracy }}</dd></div>
        </dl>
        <p v-if="minutes === 3" class="note">{{ right >= 90 ? `Kâtiplik sınavının 90 kelime sınırını ${right - 90} kelimeyle geçtiniz.` : `Kâtiplik sınavının 90 kelime sınırına ${90 - right} kelime kaldı.` }}</p>
        <p v-if="wrong.length" class="note">Yanlışlarınız: <template v-for="(w, i) in wrong.slice(0, 12)" :key="i">{{ i ? ', ' : '' }}{{ w.want }} → {{ w.got }}</template></p>
      </div>
      <div class="actions">
        <button type="button" @click="restart">{{ phase === 'bitti' ? 'Tekrar dene' : 'Yeni kelimeler' }}</button>
      </div>
    </div>
  </div>
</template>

<style scoped>
.board {
  margin: 1.6rem 0 2rem;
  padding: 1.25rem;
  border-radius: 22px;
  background: linear-gradient(180deg, rgba(255, 255, 255, 0.05), rgba(255, 255, 255, 0.015));
  box-shadow: inset 0 0 0 1px var(--line);
}

.bar {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  justify-content: space-between;
  gap: 12px;
  margin-bottom: 1rem;
}

.tabs,
.actions {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 8px;
}

.actions {
  margin-top: 1rem;
}

.actions.top {
  margin: 0 0 1rem;
}

button,
select {
  min-height: 44px;
  padding: 0.5rem 1rem;
  border: 0;
  border-radius: 999px;
  font: inherit;
  font-size: 0.92rem;
  color: var(--text);
  background: rgba(255, 255, 255, 0.07);
  box-shadow: inset 0 0 0 1px var(--line);
  cursor: pointer;
}

button[aria-pressed='true'] {
  font-weight: 600;
  color: #18181b;
  background: var(--zinc-50);
}

select option {
  color: #18181b;
  background: #fff;
}

.sound {
  display: flex;
  align-items: center;
  gap: 10px;
  font-size: 0.88rem;
  color: var(--dim);
}

.keys {
  display: grid;
  gap: 4px;
  padding: 10px;
  border-radius: 14px;
  background: rgba(0, 0, 0, 0.35);
  box-shadow: inset 0 0 0 1px var(--line);
  cursor: pointer;
}

.keys:focus {
  outline: none;
  box-shadow: inset 0 0 0 1.5px var(--zinc-50);
}

.hint {
  margin: 0 0 6px;
  font-size: 0.88rem;
  color: var(--dim);
}

.row {
  display: flex;
  gap: 4px;
}

.row.pad {
  margin-top: 6px;
}

.key {
  display: grid;
  flex: 1 1 0;
  place-items: center;
  min-width: 0;
  height: 38px;
  overflow: hidden;
  border-radius: 6px;
  font-size: 0.78rem;
  color: var(--dim);
  background: rgba(255, 255, 255, 0.06);
}

.key.done {
  color: #d9f7e2;
  background: #1f5a38;
}

.key.bad {
  color: #ffe3e0;
  background: #7d2f2a;
}

.key.down {
  color: #18181b;
  background: var(--zinc-50);
}

.stats {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 10px;
  margin: 1rem 0 0;
}

.stats dt {
  font-size: 0.82rem;
  color: var(--faint);
}

.stats dd {
  margin: 0;
  overflow: hidden;
  font-size: 1.35rem;
  font-weight: 650;
  text-overflow: ellipsis;
}

.note {
  margin: 0.9rem 0 0;
  font-size: 0.92rem;
  color: var(--dim);
}

.note.warn {
  color: #ffb4ad;
}

.clock {
  margin-left: auto;
  font-size: 1.35rem;
  font-weight: 650;
  font-variant-numeric: tabular-nums;
}

.view {
  height: 6.6rem;
  overflow: hidden;
  padding: 0;
}

.words {
  position: relative;
  display: flex;
  flex-wrap: wrap;
  gap: 0 0.35rem;
}

.words span {
  height: 2.2rem;
  padding: 0 0.3rem;
  border-radius: 6px;
  font-size: 1.15rem;
  line-height: 2.2rem;
  color: var(--dim);
}

.words .ok {
  color: #7fd6a0;
}

.words .no {
  color: #ff9d94;
}

.words .now {
  color: #18181b;
  background: var(--zinc-50);
}

.words .off {
  background: #ff9d94;
}

.field {
  display: grid;
  gap: 0.5rem;
  margin-top: 0.8rem;
  font-size: 0.9rem;
}

.field input {
  width: 100%;
  min-height: 52px;
  padding: 0.6rem 1rem;
  border: 0;
  border-radius: 14px;
  font: inherit;
  font-size: 1.1rem;
  color: var(--text);
  background: rgba(0, 0, 0, 0.35);
  box-shadow: inset 0 0 0 1px var(--line);
}

.field input:focus {
  outline: none;
  box-shadow: inset 0 0 0 1.5px var(--zinc-50);
}

@media (max-width: 640px) {
  .board {
    padding: 1rem 0.8rem;
  }

  .keys {
    padding: 8px 6px;
  }

  .row,
  .keys {
    gap: 2px;
  }

  .key {
    height: 30px;
    border-radius: 4px;
    font-size: 0.56rem;
  }

  .stats {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}
</style>
