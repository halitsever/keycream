import { onBeforeUnmount } from 'vue'
import { withBase } from 'vitepress'
import { scanCodes } from '../data/keymap'

type Clip = { start: number; length: number; gain: number }

/** Letters only: the sprites hold letters, space, return, delete and shift. */
export const letterScan: Record<string, string> = {}
for (const [code, scan] of Object.entries(scanCodes)) if (code.startsWith('Key')) letterScan[code.slice(3).toLowerCase()] = scan
const fallbackKeys = Object.values(letterScan)

/** Same leveling as the app and the home page demo, so no key jumps out. */
function levelGain(samples: Float32Array) {
  let sum = 0
  let peak = 0
  for (const value of samples) {
    sum += value * value
    peak = Math.max(peak, Math.abs(value))
  }
  const rms = Math.sqrt(sum / samples.length)
  if (rms < 1e-4 || peak < 1e-4) return 1
  return Math.min(Math.max(Math.min(0.04 / rms, 0.92 / peak), 0.05), 8)
}

/** Loads a switch's recording and plays one clip per key. */
export function useSwitchSound() {
  let context: AudioContext | null = null
  let master: GainNode | null = null
  const loaded = new Map<string, { buffer: AudioBuffer; clips: Map<string, Clip> }>()
  const loading = new Map<string, Promise<void>>()

  /** Browsers allow audio only after a user gesture, so the context starts on the first key or click. */
  function ensureContext() {
    if (!context) {
      context = new AudioContext()
      master = context.createGain()
      master.gain.value = 0.7
      master.connect(context.destination)
    }
    if (context.state === 'suspended') void context.resume()
    return context
  }

  function load(id: string) {
    if (loaded.has(id)) return Promise.resolve()
    let job = loading.get(id)
    if (!job) {
      job = (async () => {
        const ctx = ensureContext()
        const [map, data] = await Promise.all([
          fetch(withBase(`/sounds/${id}.json`)).then((r) => (r.ok ? r.json() : Promise.reject(new Error(String(r.status))))),
          fetch(withBase(`/sounds/${id}.wav`)).then((r) => (r.ok ? r.arrayBuffer() : Promise.reject(new Error(String(r.status))))),
        ])
        const buffer = await ctx.decodeAudioData(data)
        const channel = buffer.getChannelData(0)
        const clips = new Map<string, Clip>()
        for (const [scan, [startMs, lengthMs]] of Object.entries(map as Record<string, [number, number]>)) {
          const from = Math.floor((startMs / 1000) * buffer.sampleRate)
          const to = from + Math.floor((lengthMs / 1000) * buffer.sampleRate)
          clips.set(scan, { start: startMs / 1000, length: lengthMs / 1000, gain: levelGain(channel.subarray(from, to)) })
        }
        loaded.set(id, { buffer, clips })
      })().finally(() => loading.delete(id))
      loading.set(id, job)
    }
    return job
  }

  /** Plays the key's clip, or a random letter's when the sprite has none. Returns null until the switch is loaded. */
  function play(id: string, scan?: string, when = 0) {
    const pack = loaded.get(id)
    if (!pack || !context || !master) return null
    const clip = (scan && pack.clips.get(scan)) || pack.clips.get(fallbackKeys[Math.floor(Math.random() * fallbackKeys.length)])
    if (!clip) return null
    const source = context.createBufferSource()
    const gain = context.createGain()
    gain.gain.value = clip.gain
    source.buffer = pack.buffer
    source.connect(gain).connect(master)
    source.start(when, clip.start, clip.length)
    return source
  }

  onBeforeUnmount(() => {
    void context?.close()
    context = null
  })

  return { ensureContext, load, play, isLoaded: (id: string) => loaded.has(id) }
}
