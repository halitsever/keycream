export interface CherrySwitch {
  id: string
  name: string
  feel: 'Linear' | 'Tactile' | 'Clicky'
  /** Operating force from the page highlights, in cN. */
  force: number
  /** Depth in mm where the key registers, and where it stops. */
  registers: number
  total: number
  stem: string
  /** KeyCream's recording of this switch, if there is one. */
  pack?: string
  note: string
}

/** Cherry's product pages, highlights section, read on 2 January 2027. */
export const switches: CherrySwitch[] = [
  { id: 'red', name: 'Red', feel: 'Linear', force: 45, registers: 2, total: 4, stem: '#d8352d', pack: 'CherryMX-red-pbt', note: 'Light and smooth. Nothing tells you where it registers.' },
  { id: 'black', name: 'Black', feel: 'Linear', force: 60, registers: 2, total: 4, stem: '#141315', pack: 'CherryMX-black-pbt', note: 'A Red with a stronger spring, so a resting finger is less likely to press it.' },
  { id: 'silver', name: 'Speed Silver', feel: 'Linear', force: 45, registers: 1.2, total: 3.4, stem: '#b9bdc4', note: 'Registers 0.8 mm sooner than a Red. Quick for games, easier to press by accident.' },
  { id: 'silent-red', name: 'Silent Red', feel: 'Linear', force: 45, registers: 1.9, total: 3.7, stem: '#e58f9b', note: 'A Red with damping in the stem. It travels a little less.' },
  { id: 'silent-black', name: 'Silent Black', feel: 'Linear', force: 60, registers: 2, total: 4, stem: '#4a4a4f', note: 'The damped version of the Black.' },
  { id: 'brown', name: 'Brown', feel: 'Tactile', force: 55, registers: 2, total: 4, stem: '#8b5632', pack: 'CherryMX-brown-pbt', note: 'A soft bump tells your finger that the key has registered. No click.' },
  { id: 'clear', name: 'Clear', feel: 'Tactile', force: 65, registers: 2, total: 4, stem: '#eceae4', note: 'Firmer than the Brown, also without a click.' },
  { id: 'blue', name: 'Blue', feel: 'Clicky', force: 60, registers: 2.2, total: 4, stem: '#2f6fe0', pack: 'CherryMX-blue-pbt', note: 'A bump and a sharp click on every press.' },
  { id: 'green', name: 'Green', feel: 'Clicky', force: 80, registers: 2.2, total: 4, stem: '#2f9e5b', note: 'The heaviest here. It clicks like a Blue and takes more force.' },
]

/** What a finger would notice at this depth. */
export function stage(s: CherrySwitch, depth: number) {
  if (depth <= 0) return 'At rest. Move the slider or press the key.'
  if (depth >= s.total) return 'Bottomed out. Most of the knock you hear comes from here.'
  if (depth >= s.registers) return `Registered. The letter is on your screen, with ${(s.total - depth).toFixed(1)} mm still to go.`
  return s.feel === 'Linear'
    ? `Not registered yet. ${(s.registers - depth).toFixed(1)} mm to go, and no bump on the way.`
    : `Not registered yet. ${(s.registers - depth).toFixed(1)} mm to go, with a bump on the way.`
}
