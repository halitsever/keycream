---
title: "Is Mechvibes Safe? Virus Warnings, Safe Download and Privacy"
titleTemplate: false
description: "Is Mechvibes safe? Why antivirus and SmartScreen flag it, where to download it, how to check the SHA-256 checksum, and what Mechvibes 3 sends."
date: 2026-11-28
updated: 2026-12-11
faq:
  - q: "Is Mechvibes a virus?"
    a: "The official app from the hainguyents13/mechvibes GitHub releases or mechvibes.com is open source under the MIT License. Warnings come from two things: the Windows installer is not code-signed, so SmartScreen warns, and some antivirus scanners flag unsigned programs that listen to the keyboard because a keylogger does the same. Check the file against the release's SHA256SUMS.txt before you run it."
  - q: "Is Mechvibes safe to download?"
    a: "From GitHub releases or mechvibes.com, yes, as far as the public code shows. Copies on download sites and old forks are a different matter: they can be outdated or changed. Every official release ships a SHA256SUMS.txt you can compare the file with."
  - q: "Is Mechvibes a keylogger?"
    a: "A keyboard sound app has to know when keys are pressed, which needs the same system access a keylogger would use. Mechvibes is open source under the MIT License, and its README says keystrokes are never sent and never written to its logs. Because the code is public, anyone can check those claims."
  - q: "Does Mechvibes collect data?"
    a: "Its README says it sends one anonymous ping per launch with the OS name and version, the app version and the system language, and checks GitHub for updates once a day. The ping can be turned off in Settings, Privacy."
  - q: "Why does macOS warn me when I open Mechvibes?"
    a: "The Mechvibes 3 macOS build is ad-hoc signed and not notarized by Apple, so Gatekeeper asks you to confirm the first launch. The README explains the steps and calls the macOS build experimental."
  - q: "What permissions does a keyboard sound app need on a Mac?"
    a: "Input Monitoring, so it can hear keys while another app is in front. Mechvibes also asks for Accessibility. KeyCream asks only for Input Monitoring."
---

# Mechvibes and privacy: what a keyboard sound app can see

<p class="post-meta">Halit Sever · 28 November 2026</p>

Any app that plays a sound when you press a key has to know when you press a key. That is the same access a keylogger needs, so the question is fair. This post looks at what a keyboard sound app has to read, what Mechvibes says it does with that access, and how to check it yourself. Facts about Mechvibes come from its [README and source](https://github.com/hainguyents13/mechvibes) and its release files, last checked on 11 December 2026 against version 3.5.12. I build [KeyCream](/), a Mac app in the same category, so its behavior is covered too, with links to its code.

## What any keyboard sound app needs

To play a sound for keys pressed in other apps, the program has to receive keyboard events system-wide:

- **macOS** gates this behind the **Input Monitoring** permission in System Settings > Privacy & Security.
- **Linux on Wayland** has no general way for one app to see another's keys, so apps read the input devices directly, which needs your user in the `input` group.
- **Windows** lets apps install a global keyboard hook.

Receiving key events is unavoidable. What matters is what the app does with them: whether it turns them into text, stores them or sends them anywhere.

## What Mechvibes says it does

From the README's privacy section:

- It sends one anonymous ping per launch to mechvibes.com with the OS name and version, the app version and the system language. The server adds it to a daily count and does not keep the IP address.
- It never sends keystrokes, mouse clicks, sound pack names, file paths or persistent identifiers.
- It checks GitHub for a new version once a day, which "sends nothing about you."
- Logs stay on your device until you export them, and pressed keys show as `***` in them.
- The ping can be turned off under **Settings > Privacy > Share anonymous usage stats**.

Mechvibes is open source under the MIT License, so these statements can be checked against the code rather than taken on trust.

## Platform details worth knowing

**macOS.** The README calls the Mac build experimental. It is ad-hoc signed and not notarized, so macOS asks you to confirm the first launch, and the maintainer has not tested it on real Mac hardware. It asks for both Accessibility and Input Monitoring. After an update, permissions may need to be removed and added again because macOS ties them to the exact binary.

**Windows.** The installer is not signed, so SmartScreen may warn on first run. In-app updates are checked with SHA-256 before they install.

**Linux.** On Wayland the app needs your user in the `input` group. Membership in that group lets any program you run read keyboard and mouse devices directly, not only Mechvibes, so it is a broader permission than it looks.

None of these are signs of anything malicious. They are the normal costs of a free cross-platform app without paid code signing, and the README states them openly.

## Is Mechvibes a virus? Why antivirus flags it

Short answer: the official build is not, as far as anyone can read in its public code, and the warnings have plain causes.

- **SmartScreen.** The Windows installer is not code-signed, so Windows shows "Windows protected your PC" on the first run. The README says to click **More info**, then **Run anyway**. SmartScreen warns about unsigned files from small publishers in general; the warning alone says nothing about what the file does.
- **Antivirus heuristics.** A program that hooks the keyboard for every app is exactly what a keylogger does. Some scanners flag that pattern in unsigned programs, and the result can change from one signature update to the next. The project's own [safety post](https://mechvibes.com/blog/is-mechvibes-safe) calls these false positives.
- **Gatekeeper on a Mac.** The macOS build is ad-hoc signed and not notarized, so macOS blocks the first launch until you allow it (see the macOS notes above). That is about Apple's paid review, not about malware.

A warning is a reason to check where the file came from, not proof either way. The next two sections show how.

## Where to download Mechvibes safely

There are two official places: the [GitHub releases](https://github.com/hainguyents13/mechvibes/releases/latest) of `hainguyents13/mechvibes`, and [mechvibes.com](https://mechvibes.com), which the repository lists as its homepage. Anything else needs more care:

- **Download sites** that rehost the installer can lag behind or bundle their own installer around it. There is no reason to use them when GitHub serves the file directly.
- **Mechvibes 2**, the original Electron app, now lives in the archived [mechvibes-electron](https://github.com/hainguyents13/mechvibes-electron) repository and gets no fixes. Mechvibes 3 replaced both it and MechvibesDX.
- **Mechvibes++** is a separate community fork that added key-up sounds. Its [repository](https://github.com/PyroCalzone/MechVibesPlusPlus) had its last release, v2.4.0, in June 2023. Mechvibes 3 now plays key-up sounds itself: a pack gives a key a second timing segment for the release.

## Check the download against SHA256SUMS.txt

Every Mechvibes release ships a `SHA256SUMS.txt` with one SHA-256 hash per file. If the hash of the file you downloaded matches the line in that file, you have the exact file the maintainer published. For 3.5.12 (6 December 2026), the hashes in `SHA256SUMS.txt` match the digests GitHub computed for each release file.

Run the command for your system in the folder you downloaded to, then compare the output with the matching line:

```sh
# macOS
shasum -a 256 mechvibes-3.5.12-macos-arm64.dmg

# Linux
sha256sum mechvibes-3.5.12-x86_64.AppImage
```

```powershell
# Windows (PowerShell)
Get-FileHash .\Mechvibes-3.5.12-Setup-x64.exe -Algorithm SHA256
```

PowerShell prints the hash in capital letters; the comparison does not care about case. The line for the Windows 3.5.12 installer starts with `6ec2b29d1c93`. A newer version has its own hashes, so always compare with the `SHA256SUMS.txt` of the release you downloaded.

A checksum proves the file was not changed after release. It does not prove the code is harmless; that part rests on the open source code. For a second opinion on the file itself, upload it to [VirusTotal](https://www.virustotal.com), which runs it past dozens of scanners at once, and expect one or two heuristic hits on an unsigned keyboard app.

## How to check any keyboard sound app

1. **Is the source public?** Closed source means trusting the vendor's word.
2. **What does it send?** Look for a privacy section, then check network activity with a tool like Little Snitch on macOS or your firewall's log.
3. **Does it store keys?** Logs and analytics are where keystrokes tend to leak.
4. **Which permissions does it ask for?** On macOS, Input Monitoring is required; anything beyond that should have a reason.
5. **Where do you download it?** Get it from the project's own releases page, not a mirror, and compare the checksum if the project publishes one.

## How KeyCream handles the same

KeyCream is a Mac-only menu bar app, so it only deals with the macOS side:

- It asks only for **Input Monitoring**. macOS tells it which physical key went down, as a number, and it plays the matching sound.
- It does not store key presses, does not assemble them into text, and does not send them anywhere. It cannot change, block or send keys.
- Its only network traffic is the update check against GitHub's API, when it opens and when you choose **Check for Updates…**. That can be turned off.
- Releases are signed with the same certificate from 0.1.5 on, so macOS keeps the permission across updates.

The details, including every setting it saves, are on the [Privacy](/guide/privacy) page, and the update code is in [Updater.swift](https://github.com/halitsever/keycream/blob/main/Sources/KeyCream/Updater.swift).

## FAQ

<Faq />

## Related

- [Mechvibes DX](/blog/mechvibes-dx): the Rust rewrite that became Mechvibes 3
- [Mechvibes custom sounds](/blog/mechvibes-custom-sound-packs): what is inside a sound pack
- [Free Klack alternatives](/guide/keycream-vs-klack-vs-mechvibes): five keyboard sound apps for the Mac compared
- [Installation](/guide/installation): granting Input Monitoring to KeyCream
