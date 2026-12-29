---
title: "SOCD Tester: Does Your Keyboard Use Snap Tap?"
titleTemplate: false
description: "Hold A, press D and see which key wins. The SOCD tester shows if your keyboard uses Snap Tap or another mode, and how fast it switches, in milliseconds."
date: 2026-12-29
faq:
  - q: "What does SOCD mean?"
    a: "Simultaneous Opposing Cardinal Directions: two opposite directions pressed at the same time, such as A and D. A keyboard with SOCD cleaning decides which of the two counts."
  - q: "Is SOCD the same as Snap Tap?"
    a: "Snap Tap is Razer's name for one kind of SOCD cleaning, where the last key you press wins. Wooting calls its version Snappy Tappy."
  - q: "Is SOCD banned in CS2?"
    a: "Yes. Since August 2024 you can be kicked from matches on Valve's official servers. Valve asks you to switch the feature off before you join."
  - q: "Is SOCD banned in Valorant?"
    a: "We found no rule on Riot's website that names it, as of 29 December 2026. For a tournament, ask the organiser, because they can have their own rules."
  - q: "Does every keyboard have SOCD?"
    a: "No. A normal keyboard sends both keys and lets the game decide. The test then says: No SOCD."
---

# SOCD tester: does your keyboard use Snap Tap?

<p class="post-meta">Halit Sever · 29 December 2026</p>

Hold one key and press the opposite one. The test shows what your keyboard really sends.

<SocdTest />

Do it once with A first and once with D first. Some keyboards treat the two differently.

## What the result means

| Result | What your keyboard does |
| --- | --- |
| No SOCD | It sends both keys. The game decides |
| Last input wins | The newer key counts. Let go of it, and the older one is back |
| Neutral | Both held down means none is pressed |
| Only one key arrived | One key always wins over the other |

These are the three modes [Wooting describes](https://wooting.io/post/rappy-snappy-tappy) for its keyboards, plus no SOCD at all. Snap Tap is "last input wins".

**With "last input wins", the gap is the giveaway.** A keyboard switches from A to D within a few milliseconds, every time. By hand, you are sometimes early and sometimes late. If your results jump around, it was your fingers.

The test can't tell where the switching happens. A program on your computer that does the same looks exactly like a keyboard with SOCD. If you are surprised by the result, look for a key remapping tool that is running.

## What SOCD is good for

In a shooter you stop faster if you press the opposite direction for a moment. Without SOCD you have to let go of A exactly when you press D. Too early, and there is a gap. Too late, and both keys are down, and many games then don't move you at all.

With "last input wins" you can keep A down. The keyboard does the timing for you, and that is why not every game likes it.

## Where it gets you kicked

**Counter-Strike 2: switch it off.** Valve [wrote in August 2024](https://store.steampowered.com/news/app/730/view/6500469346429600836) that it no longer allows automation by scripts or hardware. Players on its official servers "may be kicked from their match". It names Snap Tap Mode and asks you to disable it before you join.

**Valorant:** we searched Riot's website on 29 December 2026 and found no rule that names SOCD or Snap Tap. That isn't a permission. If you play tournaments, ask the organiser.

After you switch it off, run the test again. It should say "No SOCD" for both keys. Some keyboards save the setting for each profile, so check the profile you play with.

## Switch it on or off

The setting is in the program of your keyboard. Look for these names:

- **Razer:** Snap Tap, in Synapse
- **Wooting:** Snappy Tappy (SOCD), under the advanced keys in Wootility
- **Others:** SOCD, or a name with "tap" in it

If you can't find anything like it, your keyboard probably can't do it.

"SOCD report detected" in an iPhone crash report has nothing to do with keyboards.

## FAQ

<Faq />

## Related

- [Double click test](./double-click-test): find a key or mouse button that presses twice
- [Mouse DPI test](./mouse-dpi-test): measure what your mouse is set to
- [Keyboard switch types](./keyboard-switch-types): linear, tactile and clicky
