import { rows, words, type Layout } from './turkce'

/** Letters each lesson adds, in the order they are taught. */
export const lessons: Record<Layout, { name: string; adds: string }[]> = {
  f: [
    { name: 'Temel sıra 1', adds: 'uieakmly' },
    { name: 'Temel sıra 2', adds: 'ütşx' },
    { name: 'Üst sıra', adds: 'fgğıodrnhpqw' },
    { name: 'Alt sıra', adds: 'jövcçzsb' },
  ],
  q: [
    { name: 'Temel sıra 1', adds: 'asdfjklş' },
    { name: 'Temel sıra 2', adds: 'ghi' },
    { name: 'Üst sıra', adds: 'qwertyuıopğü' },
    { name: 'Alt sıra', adds: 'zxcvbnmöç' },
  ],
}

/** Short words that need only the home row, which the common word list has few of. */
const easy = `
kale kalem kelime ekim elma aile emek iki kilim kulak kaya yakalamak yamak yama mayıs leke lale ilke iyi ay el ek kelle mal yaka
tatlı tat tek tekme yatak etek tüm kült mektup şeker şimşek şu şey yaş kış taş taksi metal tilki yeşil kaşık
dal kas şal kasa saka sal kaş dadı dalga hak halka saf fal sağ şaka salı kafa daha has hala galaksi sahil jilet
`.trim().split(/\s+/)

const pool = [...new Set([...easy, ...words])]
const codes = (letters: string) => [...letters]

/** Small seeded generator, so the server and the browser render the same first text. */
function random(seed: number) {
  let state = seed
  return () => {
    state = (state * 48271) % 2147483647
    return state / 2147483647
  }
}

/** Practice text: letter groups that lean on the new letters, mixed with real words the learned letters can spell. */
export function practice(layout: Layout, lesson: number, round: number): string {
  const list = lessons[layout]
  const next = random(round * 7919 + lesson * 104729 + (layout === 'f' ? 1 : 2))
  const pick = <T>(from: T[]) => from[Math.floor(next() * from.length)]
  const out: string[] = []
  if (lesson >= list.length) {
    while (out.length < 26) {
      const word = pick(pool)
      if (word !== out[out.length - 1]) out.push(word)
    }
    return out.join(' ')
  }
  const adds = codes(list[lesson].adds)
  const known = new Set(list.slice(0, lesson + 1).flatMap(({ adds: letters }) => codes(letters)))
  const spelled = pool.filter((word) => word.length > 1 && [...word].every((c) => known.has(c)) && [...word].some((c) => adds.includes(c)))
  for (let i = 0; i < 26; i++) {
    if (i % 2 && spelled.length > 5) out.push(pick(spelled))
    else out.push(Array.from({ length: 4 }, (_, n) => (n % 2 ? pick([...known]) : pick(adds))).join(''))
  }
  return out.join(' ')
}

/** Own text, reduced to what a key press without Shift can type. */
export function clean(text: string): string {
  return text.toLocaleLowerCase('tr').replace(/[^a-zçğıöşü0-9.,\s]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, 3000)
}

/** Character to key code, for the chosen layout. */
export function keyFor(layout: Layout): Map<string, string> {
  const map = new Map([[' ', 'Space']])
  for (const [code, label] of rows(layout).flat()) {
    if (label.length === 1 && !code.startsWith('Arrow')) map.set(label.toLocaleLowerCase('tr'), code)
  }
  return map
}

const fingers: [string, string][] = [
  ['sol serçe parmak', 'Backquote Digit1 KeyQ KeyA KeyZ IntlBackslash'],
  ['sol yüzük parmağı', 'Digit2 KeyW KeyS KeyX'],
  ['sol orta parmak', 'Digit3 KeyE KeyD KeyC'],
  ['sol işaret parmağı', 'Digit4 Digit5 KeyR KeyT KeyF KeyG KeyV KeyB'],
  ['sağ işaret parmağı', 'Digit6 Digit7 KeyY KeyU KeyH KeyJ KeyN KeyM'],
  ['sağ orta parmak', 'Digit8 KeyI KeyK Comma'],
  ['sağ yüzük parmağı', 'Digit9 KeyO KeyL Period'],
  ['sağ serçe parmak', 'Digit0 Minus Equal KeyP BracketLeft BracketRight Semicolon Quote Backslash Slash'],
  ['başparmak', 'Space'],
]

/** Key code to [finger name, colour group]. Both hands share four colours. */
export const fingerFor = new Map(fingers.flatMap(([name, list], i) => list.split(' ').map((code): [string, [string, number]] => [code, [name, i > 7 ? 4 : Math.min(i, 7 - i)]])))
