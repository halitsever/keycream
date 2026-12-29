/** Finds presses that came too fast after the one before to be a second press by a finger. */
export interface Press { id: string; gap: number | null; fault: boolean }
export interface Tally { presses: number; faults: number }

/** From one press to the next. 80 ms would be more than twelve presses a second. */
export const PRESS_MS = 80
/** From letting go to the next press. Catches a button that lets go for a moment while it is held. */
export const RELEASE_MS = 25

export class ClickTest {
  private pressed = new Map<string, number>()
  private released = new Map<string, number>()
  readonly tally = new Map<string, Tally>()

  press(id: string, at: number): Press {
    const before = this.pressed.get(id)
    const gap = before === undefined ? null : at - before
    const fault = gap !== null && (gap < PRESS_MS || at - (this.released.get(id) ?? -Infinity) < RELEASE_MS)
    this.pressed.set(id, at)
    const t = this.tally.get(id) ?? { presses: 0, faults: 0 }
    this.tally.set(id, { presses: t.presses + 1, faults: t.faults + (fault ? 1 : 0) })
    return { id, gap: gap === null ? null : Math.round(gap), fault }
  }

  release(id: string, at: number) {
    this.released.set(id, at)
  }

  clear() {
    for (const map of [this.pressed, this.released, this.tally]) map.clear()
  }
}
