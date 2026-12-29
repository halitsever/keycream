/** Turns mouse counts over a measured distance into DPI. */
export type Unit = 'cm' | 'in'

export const dpi = (counts: number, distance: number, unit: Unit) => counts / (unit === 'cm' ? distance / 2.54 : distance)

export function median(values: number[]) {
  const s = [...values].sort((a, b) => a - b)
  const m = s.length >> 1
  return s.length % 2 ? s[m] : (s[m - 1] + s[m]) / 2
}

/** Mice have steps of 50 or 100, so the setting is most likely the closest one. */
export const nearest = (value: number) => Math.max(50, Math.round(value / 50) * 50)
