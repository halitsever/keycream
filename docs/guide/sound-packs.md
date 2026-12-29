---
title: "Sound packs"
description: The seven bundled sound packs, where they come from, and how to add your own.
---

# KeyCream's sound packs, and adding your own

A sound pack is a recording of a real mechanical keyboard. KeyCream ships seven of them. Choose one from **Sound Pack** in the menu, or listen to them on the [home page](/#packs).

| Pack | Switch | Recording |
|---|---|---|
| NovelKeys Cream | Linear | One file per key |
| Cherry MX Black | Linear | One take, PBT keycaps |
| Cherry MX Red | Linear | One take, PBT keycaps |
| Cherry MX Brown | Tactile | One take, PBT keycaps |
| Cherry MX Blue | Clicky | One take, PBT keycaps |
| Everglide Crystal Purple | Tactile | One take |
| Everglide Oreo | Tactile | One take |

**Linear** switches move straight down. **Tactile** ones have a small bump you can feel. **Clicky** ones add an audible click to that bump.

## How a key finds its sound

Each pack lists sounds by key. When you press a key, KeyCream looks up that key's sound in the selected pack and plays it. A pack can give every key its own recording, or reuse a few recordings across the keyboard.

When a pack loads, KeyCream decodes all of its sounds into memory and levels them, so playback starts the instant a key goes down.

## Credits and licenses

All bundled packs come from the open-source [Mechvibes](https://github.com/hainguyents13/mechvibes) project and are released under the MIT License. NovelKeys Cream was originally recorded by Ryan.

Each pack folder includes its license, and [THIRD_PARTY_NOTICES.md](https://github.com/halitsever/keycream/blob/main/THIRD_PARTY_NOTICES.md) lists where every pack came from. Switch names belong to their manufacturers and only describe the recorded switch.

## Adding your own pack

Open **Settings → Sound** and drop a Mechvibes pack anywhere on the page, as a ZIP file or a folder. You can also click **Add Pack…** and choose one. KeyCream switches to the new pack and plays a few keys. The pack is listed under **Your Packs**, by the `name` in its `config.json`.

A folder with several packs adds all of them. To remove a pack, click the × on its card, which moves it to the Trash. Your packs stay in place when KeyCream updates. They are kept in `~/Library/Application Support/KeyCream/SoundPacks`.

KeyCream takes only the `config.json` and the sounds it names. Mouse sounds and key release sounds are left out.

### Making a pack

A pack folder holds a `config.json` and its audio files. There are two kinds.

**One file per key** (`multi`). Each key points to a file:

```json
{
  "name": "My Keyboard",
  "key_define_type": "multi",
  "sound": "a.wav",
  "defines": {
    "30": "a.wav",
    "57": "space.wav",
    "28": "enter.wav"
  }
}
```

**One recording** (`single`). Each key points to a start time and a length in milliseconds inside one file:

```json
{
  "name": "My Keyboard",
  "key_define_type": "single",
  "sound": "sound.wav",
  "defines": {
    "30": [28961, 164],
    "57": [49628, 230]
  }
}
```

The numbers are PC keyboard scan codes, the same ones Mechvibes uses: `30` is <kbd>A</kbd>, `57` is <kbd>space</kbd> and `28` is <kbd>return</kbd>. If a key names several recordings, such as `"30": "a_{0-4}.wav"`, each press plays one of them at random.

KeyCream also reads the newer format that Mechvibes 3 uses, with `definitions` and key names such as `KeyA`.

Use WAV, AIFF, MP3 or another format macOS can play. Many Mechvibes packs use OGG, which only recent versions of macOS open. If yours can't, KeyCream says so, and converting the sounds to WAV fixes it.

::: warning
Packs you want to share in a pull request must allow redistribution, for example under the MIT License. See [Contributing](https://github.com/halitsever/keycream/blob/main/CONTRIBUTING.md#sound-packs).
:::
