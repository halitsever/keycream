<script setup lang="ts">
import { computed, nextTick, ref } from 'vue'
import { clean, fingerFor, keyFor, lessons, practice } from '../data/calisma'
import { rows, type Layout } from '../data/turkce'

const layout = ref<Layout>('f')
/** Lesson index. One past the last lesson is whole words, two past it is the visitor's own text. */
const lesson = ref(0)
const round = ref(1)
const own = ref('')
const text = ref(practice('f', 0, 1))
const at = ref(0)
const slips = ref(new Set<number>())
const missed = ref(new Map<string, number>())
const listening = ref(false)
const seconds = ref(0)
const area = ref<HTMLElement | null>(null)
let startedAt = 0

const names = computed(() => [...lessons[layout.value].map(({ name }) => name), 'Kelimeler', 'Kendi metnim'])
const ownLesson = computed(() => lesson.value === names.value.length - 1)
const board = computed(() => rows(layout.value).slice(1))
const map = computed(() => keyFor(layout.value))
const chars = computed(() => [...text.value])
/** Words keep their letters together, so a line never breaks inside one. */
const groups = computed(() => {
  let i = 0
  return text.value.split(/(?<= )/).map((word) => [...word].map((char) => ({ char, i: i++ })))
})
const next = computed(() => map.value.get(chars.value[at.value]))
const done = computed(() => chars.value.length > 0 && at.value >= chars.value.length)
const accuracy = computed(() => (at.value ? Math.round(((at.value - slips.value.size) / at.value) * 100) : 0))
const perMinute = computed(() => (seconds.value ? Math.round(chars.value.length / (seconds.value / 60)) : 0))
const worst = computed(() => [...missed.value].sort((a, b) => b[1] - a[1]).slice(0, 5))

function load() {
  text.value = ownLesson.value ? clean(own.value) : practice(layout.value, lesson.value, round.value)
  at.value = 0
  seconds.value = 0
  slips.value = new Set()
  missed.value = new Map()
}

function setLayout(value: Layout) {
  layout.value = value
  load()
}

function setLesson(value: number) {
  lesson.value = value
  load()
}

async function start(step = 0) {
  round.value++
  lesson.value += step
  load()
  await nextTick()
  area.value?.focus()
}

/** Reads the physical key, so F lessons work on a computer that is set to Q, and the other way round. */
function onKeydown(event: KeyboardEvent) {
  if (event.code === 'Tab' || event.ctrlKey || event.metaKey || event.altKey) return
  if (![...map.value.values()].includes(event.code)) return
  event.preventDefault()
  if (event.repeat || done.value || !next.value) return
  if (!at.value) startedAt = event.timeStamp
  if (event.code === next.value) {
    at.value++
    if (done.value) seconds.value = Math.max(1, (event.timeStamp - startedAt) / 1000)
    return
  }
  if (slips.value.has(at.value)) return
  slips.value.add(at.value)
  const char = chars.value[at.value]
  missed.value.set(char, (missed.value.get(char) ?? 0) + 1)
}

const show = (char: string) => (char === ' ' ? 'Boşluk' : char)
const group = (code: string) => fingerFor.get(code)?.[1]
</script>

<template>
  <div class="board">
    <div class="line" role="group" aria-label="Klavye düzeni">
      <button type="button" :aria-pressed="layout === 'f'" @click="setLayout('f')">F klavye</button>
      <button type="button" :aria-pressed="layout === 'q'" @click="setLayout('q')">Q klavye</button>
    </div>
    <div class="line" role="group" aria-label="Ders">
      <button v-for="(name, i) in names" :key="name" type="button" class="small" :aria-pressed="lesson === i" @click="setLesson(i)">{{ name }}</button>
    </div>

    <label v-if="ownLesson" class="own">
      <span>Metni buraya yapıştırın. Büyük harfler küçülür, nokta ve virgül dışındaki işaretler atılır.</span>
      <textarea v-model="own" rows="4" @input="load" />
    </label>

    <div
      v-if="!done"
      ref="area"
      class="area"
      :class="{ listening }"
      tabindex="0"
      role="application"
      aria-label="Yazma alanı. Çıkmak için Tab tuşuna basın."
      @keydown="onKeydown"
      @focus="listening = true"
      @blur="listening = false"
    >
      <p v-if="!text" class="hint">Metin ekleyince alıştırma burada başlar.</p>
      <template v-else>
        <p class="hint" aria-live="polite">
          <template v-if="listening">Sıradaki: <strong>{{ show(chars[at]) }}</strong>, {{ fingerFor.get(next ?? '')?.[0] }}</template>
          <template v-else>Başlamak için metne tıklayın.</template>
        </p>
        <p class="text"><span v-for="word in groups" :key="word[0].i" class="word"><span v-for="{ char, i } in word" :key="i" :class="i < at ? (slips.has(i) ? 'no' : 'ok') : i === at ? ['now', { off: slips.has(i) }] : ''">{{ char }}</span></span></p>
      </template>
    </div>

    <div v-else role="status">
      <dl class="stats">
        <div><dt>Doğruluk</dt><dd>%{{ accuracy }}</dd></div>
        <div><dt>Dakikada vuruş</dt><dd>{{ perMinute }}</dd></div>
        <div><dt>Yanlış</dt><dd>{{ slips.size }}</dd></div>
      </dl>
      <p v-if="worst.length" class="hint">En çok şaşırdığınız tuşlar: <template v-for="([char, count], i) in worst" :key="char">{{ i ? ', ' : '' }}{{ show(char) }} ({{ count }})</template></p>
      <div class="line">
        <button type="button" @click="start()">{{ ownLesson ? 'Baştan yaz' : 'Yeni metinle tekrar' }}</button>
        <button v-if="lesson < names.length - 2" type="button" @click="start(1)">Sonraki ders</button>
      </div>
    </div>

    <div class="keys" aria-hidden="true">
      <div v-for="(row, r) in board" :key="r" class="row">
        <span v-for="[code, label, width] in row" :key="code" class="key" :class="[group(code) != null ? `f${group(code)}` : '', { next: listening && code === next }]" :style="{ flexGrow: width ?? 1 }">{{ label }}</span>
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

.line {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  margin-bottom: 0.8rem;
}

button {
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

button.small {
  padding: 0.4rem 0.8rem;
  font-size: 0.85rem;
}

button[aria-pressed='true'] {
  font-weight: 600;
  color: #18181b;
  background: var(--zinc-50);
}

.own {
  display: grid;
  gap: 0.5rem;
  margin-bottom: 0.8rem;
  font-size: 0.88rem;
  color: var(--dim);
}

.own textarea {
  width: 100%;
  padding: 0.7rem 1rem;
  border: 0;
  border-radius: 14px;
  font: inherit;
  font-size: 1rem;
  color: var(--text);
  background: rgba(0, 0, 0, 0.35);
  box-shadow: inset 0 0 0 1px var(--line);
}

.area {
  max-height: 15rem;
  overflow: auto;
  padding: 0.9rem 1rem;
  border-radius: 14px;
  background: rgba(0, 0, 0, 0.35);
  box-shadow: inset 0 0 0 1px var(--line);
  cursor: text;
}

.area:focus,
.own textarea:focus {
  outline: none;
  box-shadow: inset 0 0 0 1.5px var(--zinc-50);
}

.hint {
  margin: 0 0 0.6rem;
  font-size: 0.9rem;
  color: var(--dim);
}

.text {
  margin: 0;
  font-family: var(--vp-font-family-mono);
  font-size: 1.15rem;
  line-height: 2;
  color: var(--dim);
}

.word {
  display: inline-block;
  white-space: pre;
}

.text .ok {
  color: #7fd6a0;
}

.text .no {
  color: #ff9d94;
}

.text .now {
  border-radius: 4px;
  color: #18181b;
  background: var(--zinc-50);
}

.text .off {
  background: #ff9d94;
}

.stats {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 10px;
  margin: 0 0 1rem;
}

.stats dt {
  font-size: 0.82rem;
  color: var(--faint);
}

.stats dd {
  margin: 0;
  font-size: 1.35rem;
  font-weight: 650;
}

.keys {
  display: grid;
  gap: 4px;
  margin-top: 1rem;
}

.row {
  display: flex;
  gap: 4px;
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

.key.f0 { color: #f0dcff; background: #4b3366; }
.key.f1 { color: #d5e8ff; background: #274a70; }
.key.f2 { color: #d9f7e2; background: #1f5a38; }
.key.f3 { color: #ffe9c7; background: #6a4a16; }
.key.f4 { color: var(--text); background: rgba(255, 255, 255, 0.12); }

.key.next {
  font-weight: 700;
  color: #18181b;
  background: var(--zinc-50);
}

@media (max-width: 640px) {
  .board {
    padding: 1rem 0.8rem;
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
}
</style>
