---
title: "Free Klack Alternatives for Mac: 5 Apps Compared"
description: "Klack costs $4.99. Five free and open-source keyboard sound apps for Mac compared: Thock, KeyCream, Mechvibes, KeyEcho and Keyboard Sounds, with their limits."
faq:
  - q: "Is Klack free?"
    a: "No. Klack is a one-time purchase, $4.99 on the US Mac App Store, and it has no trial. Its website plays a preview of each switch, and you can ask for a refund within 14 days."
  - q: "What is the best free alternative to Klack on a Mac?"
    a: "Thock is closest to Klack: a native, open-source menu bar app with spatial audio. KeyCream is a simpler choice with seven recorded switches, and Mechvibes has the most sounds."
  - q: "Is there a Klack for Windows?"
    a: "Klack runs only on the Mac. Mechvibes, KeyEcho and Keyboard Sounds are free and have Windows versions."
  - q: "Why do these apps ask for Input Monitoring?"
    a: "macOS needs your permission before an app can notice key presses in other apps. Without it, a key sound app would only work in its own window. Open-source apps let you check what they do with the keys."
---

# Free Klack alternatives for Mac

[Klack](https://tryklack.com) plays a mechanical switch sound for every key you press on a Mac. It is a paid app: $4.99 once on the US Mac App Store, with no trial. These five apps do the same job, cost nothing and publish their source code.

::: info We make one of these apps
KeyCream is ours. We list what it lacks as well, and name the app that does it better. All facts come from each app's own page or GitHub repository, read on 27 December 2026.
:::

| App | Pick it for | macOS version |
| --- | --- | --- |
| [Thock](https://github.com/kamillobinski/thock) | The closest match to Klack | 13.5 or later |
| [KeyCream](/) | Seven recorded switches, ready to use | 14 or later |
| [Mechvibes](https://github.com/hainguyents13/mechvibes) | The most sounds, also for the mouse | Not stated |
| [KeyEcho](https://github.com/ZacharyL2/KeyEcho) | One small app for Mac, Windows and Linux | Not stated |
| [Keyboard Sounds](https://github.com/nathan-fiscaletti/keyboardsounds) | People who like the command line | Needs Python |

## Thock: the closest to Klack

Thock is a native menu bar app with spatial audio, like Klack. It mutes itself while Apple Music, Spotify or VLC is playing, takes your own sound packs, and can be controlled from Raycast or the terminal. It is also the most popular open-source app here, with 1,132 stars on GitHub.

```sh
brew install --cask kamillobinski/thock/thock
```

**Limit:** its README names only those three players. We found nothing there about going quiet during calls.

## KeyCream: seven recorded switches

KeyCream is a native menu bar app with seven recorded switches: NovelKeys Cream, Everglide Crystal Purple and Oreo, and Cherry MX Black, Red, Brown and Blue. The first three are also in Klack's list. Here are two of the recordings:

<PackSample id="NovelKeys-cream" />

It can drop to 5% volume while Zoom, Teams, Spotify and similar apps are open, plays on the output you choose, and comes in 12 languages. [Download it here](/guide/installation), or [type on all seven switches](/sounds) in your browser first.

Keys on the left play from the left and keys on the right from the right, with a small pitch change on every press. You can [add Mechvibes packs](/guide/sound-packs#adding-your-own-pack) from a ZIP file or a folder.

**Limits:** it plays a sound when a key goes down but not when it comes up, and it has no mouse sounds.

## Mechvibes: the most sounds

Mechvibes has a library of more than 1,000 community packs, a [web editor](https://editor.mechvibes.com) to make your own, mouse sounds and ambient sounds such as rain. It runs on Windows and Linux too.

**Limits:** its README calls the Mac version experimental. It isn't notarized, and the maintainer hasn't tested it on a real Mac. [Is Mechvibes safe?](/blog/is-mechvibes-safe) explains how to check the download.

## KeyEcho: one small app for every system

KeyEcho runs on Mac, Windows and Linux and takes custom sound packs. The app is free and open source.

```sh
brew install --cask keyecho
```

**Limit:** some of its packs are paid, at $3.99 each or $9.99 for all of them.

## Keyboard Sounds: for the command line

Keyboard Sounds has sound profiles for the keyboard and mouse, a profile editor and rules per app. The desktop app is for Windows and Linux.

**Limit:** on a Mac you get only the command line version, which needs Python.

## When Klack is worth the money

Klack's makers record over 100 audio files for each switch. It plays the key going down and coming up, adds spatial audio and small pitch changes, and installs from the App Store with no extra steps. If you like one of the previews on [its website](https://tryklack.com), $4.99 is a fair price and you pay once. The App Store version needs macOS 15 or later. The version sold on its website is a separate purchase, and [its FAQ](https://tryklack.com/faqs) says one license covers up to five devices.

## KeyCream vs Klack vs Mechvibes {#at-a-glance}

| | KeyCream | Klack | Mechvibes |
|---|---|---|---|
| Price | Free | $4.99, one time | Free |
| Source code | Open, MIT | Not published | Open, MIT |
| Systems | Mac | Mac | Windows, Mac, Linux |
| Included switches | 7 | 7 | 10 keyboard and 4 mouse packs |
| Your own packs | Yes, from a ZIP file or folder | Not listed | Yes, from a ZIP file |
| Key release sound | No | Yes | If the pack has one |
| Mouse sounds | No | Not listed | Yes |
| First launch | Opens normally, notarized | App Store install | One confirmation |

## FAQ

<Faq />

## Related

- [Install KeyCream](/guide/installation): about a minute, with the one permission it needs
- [Privacy](/guide/privacy): what KeyCream does with your key presses
- [Mechvibes DX](/blog/mechvibes-dx): what happened to it, and the state of the Mac build
- [Turn off keyboard sound](/blog/turn-off-keyboard-sound): if you want less noise, not more
