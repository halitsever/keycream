<p align="center" class="logo-section">
<img src="Resources/Icons/AppIcon-1024.png" alt="KeyCream app icon" height="80" width="80"/>
</br>
<img src="https://halitsever-api.vercel.app/api/repo-title?title=KeyCream">

<p align="center">
Mechanical keyboard sounds for your Mac: a free, open-source macOS menu bar app that plays a real switch recording for every keystroke.<br>
<br/>
<br/>
<img src="https://img.shields.io/github/sponsors/halitsever" alt="GitHub Sponsors"/>
</p>
<p align="center">
<a align="center" href="https://projects.halit.org/keycream/">Documentation</a>
  </p>
</p>

<p align="center">
<img src="https://halitsever-api.vercel.app/api/details"/>
</p>

- [**Seven sound packs**](https://projects.halit.org/keycream/#packs) - NovelKeys Cream, Cherry MX Black, Red, Brown and Blue, Everglide Crystal Purple and Oreo, each a recording of a real keyboard.
- [**Every key sounds right**](https://projects.halit.org/keycream/#how) - letters, Space, Return, Delete, the modifiers and the function row each play their own recording.
- [**Even volume**](https://projects.halit.org/keycream/#how) - every key is leveled when a pack loads, so no single key is suddenly louder than the rest.
- [**Natural typing**](https://projects.halit.org/keycream/#how) - holding a key plays one click, and fast typing overlaps instead of cutting off.
- [**Natural sound**](https://projects.halit.org/keycream/guide/usage#natural-sound) - keys on the left play from the left, keys on the right from the right, and no two presses sound quite the same.
- [**Menu bar only**](https://projects.halit.org/keycream/#using) - no Dock icon, it opens at login and remembers your settings.
- [**Steps back when needed**](https://projects.halit.org/keycream/guide/usage#lower-during-calls-and-media) - can drop to 5% while Zoom, Teams, Spotify and similar apps are open, play on an output of your choice, and turn on or off with a shortcut from any app.
- [**12 languages**](https://projects.halit.org/keycream/guide/usage#languages) - follows your Mac's language, or pick one in Settings.
- [**Private**](https://projects.halit.org/keycream/guide/privacy) - reads only which key went down, never what you type, and only goes online to check GitHub for updates.
- [**Updates itself**](https://projects.halit.org/keycream/guide/installation#update) - asks when a new release is out and installs it with one click.
- [**Your own packs**](https://projects.halit.org/keycream/guide/sound-packs#adding-your-own-pack) - drop a Mechvibes keyboard pack on Settings to add it, as a ZIP file or a folder.

<p align="center" >
<img src="https://halitsever-api.vercel.app/api/installation"/>
</p>

Download **KeyCream-x.y.z.zip** from the [latest release](https://github.com/halitsever/keycream/releases/latest), unzip it and move KeyCream to Applications. It needs macOS 14 or later and runs on Apple Silicon and Intel Macs.

Releases are signed with a Developer ID and notarized by Apple. Open KeyCream and turn it on under **System Settings → Privacy & Security → Input Monitoring**. The [installation guide](https://projects.halit.org/keycream/guide/installation) covers every step.

To build it yourself you need Xcode 15.3 or later:

```sh
./build.sh
open build/KeyCream.app
```

<p align="center" href="https://github.com/halitsever/keycream/issues">
<img src="https://halitsever-api.vercel.app/api/issue"/>
</p>

<p align="center">
Found a bug or have an idea? Open an <a href="https://github.com/halitsever/keycream/issues">issue</a>.<br/>
Read the <a href="CONTRIBUTING.md">contributing guide</a> before sending a pull request.
</p>

<p align="center">
<img src="https://halitsever-api.vercel.app/api/sponsor"/>
</p>

<p align="center">
<img src="https://halitsever-api.vercel.app/api/license"/>
</p>

<p align="center">
MIT. The bundled sound packs come from <a href="https://github.com/hainguyents13/mechvibes">Mechvibes</a> and keep their own licenses, listed in <a href="THIRD_PARTY_NOTICES.md">THIRD_PARTY_NOTICES.md</a>.
</p>
