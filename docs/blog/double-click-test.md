---
title: "Double Click Test for Your Mouse and Keyboard"
titleTemplate: false
description: "Does your mouse double click when you click once? Click slowly in the test: it checks every mouse button and every key and shows the gap in milliseconds."
date: 2026-12-29
faq:
  - q: "How do I know if my mouse is double clicking?"
    a: "Click about once a second in the test above, at least 20 times with the same button. If it counts a fault, a second press came less than 80 milliseconds after the first. A finger doesn't do that when you click slowly."
  - q: "Why does my mouse double click when I click once?"
    a: "Mostly because the switch under the button is worn. Its contact bounces and the computer sees two presses. If files open with one click but the test finds no fault, look at your folder settings instead."
  - q: "Can I fix a double clicking mouse?"
    a: "If the mouse's own software has a setting called debounce time, raise it a little. That hides the fault. The repair is a new switch, and with a mouse under warranty, a replacement."
  - q: "Can a keyboard double click too?"
    a: "Yes, it is called key chatter. One press types a letter twice. Choose Keyboard in the test and press the key about once a second."
  - q: "Does the test work on a phone?"
    a: "It counts taps, but there is no switch to test. Open the page on the computer the mouse is connected to."
---

# Double click test: does your mouse click twice?

<p class="post-meta">Halit Sever · 29 December 2026</p>

Click slowly, one click at a time. If the mouse sends two, the test shows it.

<DoubleClickTest />

Do it at least 20 times with the button you suspect. Then hold the button down for a few seconds and move the mouse. A worn switch often lets go for a moment while you drag, and the test counts that too.

## What the numbers mean

| Gap to the last press | Meaning |
| --- | --- |
| Under 80 ms | A fault, if you clicked slowly |
| 80 to 500 ms | A double click by hand |
| Over 500 ms | Two single clicks |

The 80 ms are our limit, not a standard. It would take more than twelve clicks a second to get there by hand. So click slowly: if you click as fast as you can, the test may blame the mouse for what your finger did.

One fault in 100 clicks is still a fault. A switch that has started to bounce usually gets worse.

## No fault, but files open with one click

Then the mouse is fine and a setting is behind it.

- **Windows opens files with one click.** In File Explorer, open the folder options and choose **Double-click to open an item**.
- **The double-click speed is too slow.** Two separate clicks then count as one double click. In Windows, go to **Settings › Bluetooth & devices › Mouse › Additional mouse settings** and [move the slider](https://support.microsoft.com/en-us/windows/change-mouse-settings-e81356a4-0e74-fe38-7d01-9d79fbf8712b).

## On Linux the test can miss a broken mouse {#linux}

Most Linux desktops read the mouse through libinput, and it [filters out bouncing buttons](https://wayland.freedesktop.org/libinput/doc/latest/button-debouncing.html) before a program sees them. A worn mouse can look fine there and click twice on Windows. To be sure, test it on a Windows computer or a Mac.

The software of some mice does the same. If you raised the debounce time there, set it back before you test.

## How to fix a double clicking mouse

1. **Try another USB port and another computer.** If the fault goes along, it is the mouse.
2. **Check the warranty.** The result of this test is a good thing to show: note how many clicks you made and how many faults came up.
3. **Raise the debounce time.** This is how long the mouse ignores a second press. Not every maker offers the setting. Go up in small steps and test again after each one.
4. **Replace the switch.** That needs a soldering iron on most mice. A few gaming mice have switches you can pull out.

Step 3 only hides the wear. It gives you some time, but the switch goes on wearing out.

## Keyboard: one press, two letters

The cause is the same, a contact that bounces. Choose **Keyboard** in the test and press the key that gives you trouble. Holding a key down doesn't count, because the repeated letters come from the computer.

- With hot-swap switches, pull the switch out and put in another one. If the fault moves with the switch, throw the switch away.
- Dust can cause it too. Unplug the keyboard and blow out the gap around the key.
- On Windows, **Filter keys** can [ignore repeated keystrokes](https://support.microsoft.com/en-us/windows/make-your-mouse-keyboard-and-other-input-devices-easier-to-use-10733da7-fa82-88be-0672-f123d4b3dcfe) until you have a new switch.

Everything here runs in your browser. Your clicks and keys aren't sent anywhere.

## FAQ

<Faq />

## Related

- [Mouse DPI test](./mouse-dpi-test): measure what your mouse is set to
- [SOCD tester](./socd-test): what your keyboard does with two opposite keys
- [Keyboard switch types](./keyboard-switch-types): linear, tactile and clicky, for choosing a replacement
- [Turn off keyboard sound](./turn-off-keyboard-sound): when the clicking you hear comes from the computer
- [Switch sound board](/sounds): hear a switch before you buy it
