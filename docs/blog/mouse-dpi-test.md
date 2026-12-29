---
title: "Mouse DPI Test: How to Check the DPI of Your Mouse"
titleTemplate: false
description: "Find out what DPI your mouse is set to. Move it 10 cm along a ruler and the test shows the number. Plus what DPI means and how to change it on any mouse."
date: 2026-12-29
faq:
  - q: "How do I check my mouse DPI?"
    a: "Open the program that came with the mouse, it shows the setting. Without a program, measure it: move the mouse 10 cm along a ruler in the test above, three times."
  - q: "What does DPI mean on a mouse?"
    a: "Dots per inch. It says how many steps the mouse reports when you move it one inch. At 800 DPI, one inch is 800 steps."
  - q: "How do I change the DPI of my mouse?"
    a: "Press the DPI button, usually behind the wheel. Without a button, use the program of the mouse maker. A simple mouse with neither has one fixed DPI."
  - q: "Can I see the mouse DPI in Windows settings?"
    a: "No. Windows only has the pointer speed. It changes how far the pointer moves for each step, not how many steps the mouse sends."
  - q: "Is a higher DPI better?"
    a: "Not by itself. It makes the pointer faster. Pick what lets you cross the screen comfortably and still hit small buttons."
---

# Mouse DPI test: find out what your mouse is set to

<p class="post-meta">Halit Sever · 29 December 2026</p>

Put a ruler next to your mouse. Press the left button in the box, move the mouse along the ruler and let go at the end.

<MouseDpiTest />

Do it three times. The page takes the middle result, so one slip doesn't matter.

## Get a good result

- **Move 10 cm or more.** If you are 2 mm off, that is 2% on 10 cm, but 20% on 1 cm.
- **Move straight and not too fast.** Watch the same edge of the mouse at the start and at the end.
- **Use Chrome or Edge on Windows or a Mac.** They can give the page the [raw movement](https://web.dev/articles/disable-mouse-acceleration), without the acceleration of the system. On Linux, Chrome can't.
- **Set page zoom to 100%.** Browsers [don't agree on the unit](https://developer.mozilla.org/en-US/docs/Web/API/MouseEvent/movementX) they count in. If your screen is scaled, the test shows a second number that may be the right one.

A few percent above or below your setting is normal. The test needs a mouse. A touchpad gives a number that means nothing.

## Not sure about the number? Press the DPI button

Measure, press the DPI button once and measure again. If the mouse went from 800 to 1600, the second number is twice the first. This works even if the browser counts in another unit, because both numbers are off by the same amount.

The steps your mouse has are in its manual or on the product page. Often there is also a light on the mouse for each step.

## What DPI means

DPI is dots per inch. For a mouse, "counts per inch" would be the better name, and some makers write CPI. It is how many steps the mouse reports for one inch of movement.

| Setting | One inch of movement |
| --- | --- |
| 400 DPI | 400 steps |
| 800 DPI | 800 steps |
| 1600 DPI | 1,600 steps |

At normal pointer speed and without acceleration, one step is about one pixel. On a screen that is 1920 pixels wide, you move the mouse 2.4 inches (6 cm) from edge to edge at 800 DPI, and half of that at 1600.

## Change the DPI of your mouse

1. **DPI button.** Usually behind the wheel. Each press goes to the next step, and after the last one it starts again.
2. **The maker's program.** There you can also set the steps yourself.
3. **Neither of them?** Then the DPI is fixed. Change the pointer speed instead.

In Windows, the pointer speed is under **Settings › Bluetooth & devices › Mouse**. On a Mac, open **System Settings › Mouse** and move **Tracking speed**. Neither changes the DPI, but the pointer gets faster or slower.

If you play shooters, turn off [Enhance pointer precision](https://support.microsoft.com/en-us/windows/change-mouse-settings-e81356a4-0e74-fe38-7d01-9d79fbf8712b) in Windows. It is acceleration: a fast movement takes the pointer further than a slow one over the same distance.

## Compare DPI between two mice

A new mouse feels too fast or too slow? Measure the old one and set the new one to the same number. For a game, multiply DPI by the sensitivity in the game. 800 × 1.0 and 1600 × 0.5 feel the same.

Everything runs in your browser. Nothing is sent.

## FAQ

<Faq />

## Related

- [Double click test](./double-click-test): does your mouse click twice?
- [SOCD tester](./socd-test): what your keyboard does with two opposite keys
- [Turn off keyboard sound](./turn-off-keyboard-sound)
