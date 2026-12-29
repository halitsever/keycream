# App Store listing

What to paste into App Store Connect. The limits are Apple's: name and subtitle 30 characters, promotional text 170, keywords 100, description 4000. Other companies' names stay out of the name, subtitle and keywords.

## English (U.S.), the primary language

| Field | Text |
|---|---|
| Name | KeyCream |
| Subtitle | Mechanical keyboard sounds |
| Promotional text | Every key press plays a recorded mechanical switch, on whatever keyboard your Mac has. |
| Keywords | `keyboard,typing,sound,mechanical,switch,clicky,thock,asmr,keys,click,menu bar,creamy` |

Description:

```text
KeyCream plays a mechanical keyboard sound for every key you press. Your quiet MacBook keys, or any keyboard you connect, sound like the switch you pick.

SOUNDS
- Seven sound packs recorded from real switches: linear, tactile and clicky.
- Click a pack to hear it before you choose it.
- Natural Sound plays keys on the left from the left and keys on the right from the right, and makes every press slightly different.
- Add your own packs in the Mechvibes format, as a ZIP file or a folder.

FITS THE WAY YOU WORK
- Lives in the menu bar and stays out of the Dock.
- Turn sounds on and off from any app with your own shortcut.
- Set the volume, and choose which speaker or headphones play the sounds.
- Lower During Calls and Media turns the sounds down while a call or music app is open.
- Available in 12 languages.

PRIVATE
KeyCream asks for Input Monitoring, because macOS needs your permission before an app can notice key presses in other apps. It only learns which key went down, plays a sound and forgets it. It never stores or sends what you type, and it makes no network connections.

KeyCream is open source, so anyone can check this.
```

## Turkish

| Field | Text |
|---|---|
| Name | KeyCream |
| Subtitle | Mekanik klavye sesleri |
| Promotional text | Mac'inde hangi klavye olursa olsun, her tuşta gerçek bir mekanik switch kaydı çalar. |
| Keywords | `klavye,ses,mekanik,tuş,yazı,switch,klavye sesi,asmr,tık,menü çubuğu,thock` |

Description:

```text
KeyCream her tuşa bastığında mekanik klavye sesi çalar. MacBook'unun sessiz tuşları ya da bağladığın herhangi bir klavye, seçtiğin switch gibi ses çıkarır.

SESLER
- Gerçek switch'lerden kaydedilmiş yedi ses paketi: lineer, taktil ve klikli.
- Seçmeden önce pakete tıklayıp dinleyebilirsin.
- Doğal ses açıkken soldaki tuşlar soldan, sağdakiler sağdan duyulur ve her basış biraz farklı çalar.
- Mechvibes biçimindeki kendi paketlerini ZIP dosyası ya da klasör olarak ekleyebilirsin.

ÇALIŞMANA UYAR
- Menü çubuğunda durur, Dock'ta yer kaplamaz.
- Kendi belirlediğin kısayolla sesleri her uygulamadan açıp kapatırsın.
- Ses düzeyini ayarlar, seslerin hangi hoparlörden ya da kulaklıktan geleceğini seçersin.
- Görüşme ya da müzik uygulaması açıkken sesleri kendiliğinden kısabilir.
- 12 dilde kullanılabilir.

GİZLİLİK
macOS, bir uygulamanın diğer uygulamalardaki tuş basışlarını fark edebilmesi için izin ister. KeyCream bu yüzden Giriş İzleme izni ister. Yalnızca hangi tuşa basıldığını öğrenir, sesi çalar ve unutur. Yazdıklarını saklamaz, hiçbir yere göndermez ve internete bağlanmaz.

KeyCream açık kaynaktır, bunu isteyen herkes kontrol edebilir.
```

## The rest of the form

| Field | Value |
|---|---|
| Bundle ID | `com.halit.keycream` |
| Primary category | Utilities |
| Secondary category | Music |
| Privacy policy URL | https://projects.halit.org/keycream/guide/privacy |
| Support URL | https://github.com/halitsever/keycream/issues |
| Marketing URL | https://projects.halit.org/keycream/ |
| App privacy | Data Not Collected |
| Encryption | None, already answered by `ITSAppUsesNonExemptEncryption` |
| Screenshots | `1.jpg`, `2.jpg` and `3.jpg` in this folder, 2880 x 1800 |

If the app is sold, change `license_note` first: the About tab says it is free.

## Notes for App Review

```text
KeyCream is a menu bar app. After launch, look for its icon at the right end of the menu bar; it has no Dock icon.

It plays a sound for each key press, so it needs Input Monitoring. On first launch macOS asks for it. Turn KeyCream on in System Settings > Privacy & Security > Input Monitoring, then type in any app to hear the sounds.

It uses a listen-only CGEventTap. It can't change, block or send events. Key codes are used to choose a sound and are never stored or sent. The app makes no network connections.

Sound packs are audio files with a JSON description. Users can add their own from a file they choose; the app downloads nothing and runs no code from them.

Open at Login is off until the user turns it on. No account is needed.
```
