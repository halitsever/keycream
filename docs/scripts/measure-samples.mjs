// Prints how deep or bright each published sample is, for the table in blog/thocky-keyboard.md.
// Usage: node docs/scripts/measure-samples.mjs docs/public/samples
import { readdirSync, readFileSync } from 'node:fs'
import { join } from 'node:path'

const RATE = 44100
const dir = process.argv[2]
if (!dir) throw new Error('Usage: measure-samples.mjs <samples dir>')

/** Samples of a 16-bit mono WAV file, which is what make-samples.swift writes. */
function read(path) {
  const file = readFileSync(path)
  const start = file.indexOf('data') + 8
  return Float64Array.from({ length: (file.length - start) >> 1 }, (_, i) => file.readInt16LE(start + 2 * i) / 32768)
}

/** Power per frequency bin, from an in-place radix-2 FFT. */
function spectrum(samples) {
  const n = 1 << Math.ceil(Math.log2(samples.length))
  const re = new Float64Array(n)
  const im = new Float64Array(n)
  re.set(samples)
  for (let i = 1, j = 0; i < n; i++) {
    let bit = n >> 1
    for (; j & bit; bit >>= 1) j ^= bit
    j ^= bit
    if (i < j) [re[i], re[j]] = [re[j], re[i]]
  }
  for (let size = 2; size <= n; size <<= 1) {
    for (let k = 0; k < size / 2; k++) {
      const cos = Math.cos((-2 * Math.PI * k) / size)
      const sin = Math.sin((-2 * Math.PI * k) / size)
      for (let a = k; a < n; a += size) {
        const b = a + size / 2
        const x = re[b] * cos - im[b] * sin
        const y = re[b] * sin + im[b] * cos
        re[b] = re[a] - x
        im[b] = im[a] - y
        re[a] += x
        im[a] += y
      }
    }
  }
  return Array.from({ length: n / 2 }, (_, k) => ({ hz: (k * RATE) / n, power: re[k] ** 2 + im[k] ** 2 }))
}

const rows = readdirSync(dir)
  .filter((name) => name.endsWith('.wav'))
  .map((name) => {
    const bins = spectrum(read(join(dir, name))).filter(({ hz }) => hz >= 50 && hz <= 16000)
    const total = bins.reduce((sum, { power }) => sum + power, 0)
    const share = (test) => Math.round((100 * bins.filter(({ hz }) => test(hz)).reduce((sum, { power }) => sum + power, 0)) / total)
    let sum = 0
    const half = bins.find(({ power }) => (sum += power) >= total / 2).hz
    return { sample: name, 'half below (Hz)': Math.round(half), 'below 500 Hz (%)': share((hz) => hz < 500), 'above 2 kHz (%)': share((hz) => hz > 2000) }
  })
console.table(rows.sort((a, b) => a['half below (Hz)'] - b['half below (Hz)']))
