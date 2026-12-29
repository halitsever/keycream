/** Works out from the order of key events what a keyboard does with two opposite keys. */
export interface KeyStep { key: string; down: boolean; at: number }
export type Mode = 'both' | 'last' | 'switched' | 'neutral' | 'one'
export interface Round { first: string; other: string; mode: Mode; gap: number | null }

/** A keyboard that swaps keys does it at once. Longer than this together, and it let both through. */
export const TOGETHER_MS = 25

export function readRound(steps: KeyStep[], pair: [string, string]): Round | null {
  const start = steps.find((s) => s.down)
  if (!start) return null
  const first = start.key
  const other = pair[0] === first ? pair[1] : pair[0]
  const downs = (key: string) => steps.filter((s) => s.down && s.key === key)
  const otherDown = downs(other)[0]
  const result = (mode: Mode, gap: number | null = null): Round => ({ first, other, mode, gap })
  if (!otherDown) return result(downs(first).length > 1 ? 'neutral' : 'one')

  let together = 0
  const since = new Map<string, number>()
  for (const s of steps) {
    if (s.down) since.set(s.key, s.at)
    else {
      const a = since.get(first)
      const b = since.get(other)
      if (a !== undefined && b !== undefined) together = Math.max(together, s.at - Math.max(a, b))
      since.delete(s.key)
    }
  }
  if (together > TOGETHER_MS) return result('both', Math.round(together))
  const up = steps.find((s) => !s.down && s.key === first)
  const gap = up ? Math.round(Math.abs(otherDown.at - up.at) * 10) / 10 : null
  return result(downs(first).some((s) => s.at > otherDown.at) ? 'last' : 'switched', gap)
}
