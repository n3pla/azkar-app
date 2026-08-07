# Distributing Muawiyah without a store

No Play Store, no App Store: the Android APK is handed out directly, through a
Telegram channel. That costs nothing and needs no developer account.

## What to upload

`flutter build apk --release --split-per-abi` produces three files. Upload the
first two; skip x86_64 (emulators only).

| File | Who needs it | Size |
|---|---|---|
| `app-arm64-v8a-release.apk` | **Almost everyone.** Every phone since ~2016. | ~95 MB |
| `app-armeabi-v7a-release.apk` | Old/cheap 32-bit phones. | ~93 MB |

If you would rather post a single link and never explain architectures, build
the universal APK instead (`flutter build apk --release`) — it is bigger (~130
MB) but installs on everything.

Telegram's upload limit is 2 GB, so size is not a problem. Post the APK as a
**file**, not compressed.

## Channel layout

Pin one message that carries the current version:

> **Muawiyah v1.0.0**
> Prayer times · Qibla · Quran · 39 hadith collections · duas · azkar · tasbih.
> Works fully offline.
>
> 📱 [Download for Android](link-to-the-apk-message)
> Most phones: `arm64-v8a`. Very old phone: `armeabi-v7a`.
>
> **How to install**
> 1. Tap the file to download it.
> 2. Open it. Android will say installs from this source are blocked — tap
>    **Settings** → allow **Install unknown apps** for Telegram, then go back.
> 3. Tap **Install**. Play Protect may warn that the app is unknown; choose
>    **Install anyway** — that warning just means the app is not from the Play
>    Store.
>
> Updates are posted here. Install the new APK over the old one; nothing is
> lost.

## Updates

1. Bump `version:` in `pubspec.yaml` (`1.0.0+1` → `1.0.1+2`).
2. Rebuild and check the signer (see `RELEASE.md`).
3. Post the new APK and edit the pinned message.

Signing with the same keystore every time is what lets users install over the
old copy instead of uninstalling first — which would take their bookmarks,
favorites and streak with it.

## iOS

Not distributable for free. TestFlight needs the $99/year Apple Developer
Program; there is no other way to hand someone an iOS install link. The project
is otherwise ready to go — see `RELEASE.md`.
