# Releasing Muawiyah

App name **Muawiyah** · Android `com.muawiyah.app` · iOS `com.muawiyah.app`

## Signing (Android)

The release keystore is **not** in the repository, and neither are its
passwords. Losing it means never being able to ship an update that upgrades an
existing install — a new key produces a different app as far as Android is
concerned. Back it up somewhere you will still have in five years.

| | |
|---|---|
| Keystore | `C:\Users\user\muawiyah-release.jks` |
| Alias | `muawiyah` |
| Store / key password | `MuawiyahRelease2026` |
| SHA-256 | `1938779c5820095163870c9c91d3bb76a62f8b8d499f4a6d0d46b1aa277dc3ce` |

`android/key.properties` (gitignored) points the build at it:

```properties
storePassword=MuawiyahRelease2026
keyPassword=MuawiyahRelease2026
keyAlias=muawiyah
storeFile=C:/Users/user/muawiyah-release.jks
```

Without that file the release build falls back to debug signing, so a fresh
clone still compiles — check the signer before shipping anything:

```bash
"$LOCALAPPDATA/Android/Sdk/build-tools/36.0.0/apksigner.bat" verify \
  --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
# must print CN=Muawiyah, not CN=Android Debug
```

## Building

```bash
flutter build apk --release --split-per-abi   # per-architecture, smaller
flutter build apk --release                   # one universal APK
flutter build appbundle --release             # only if you ever go to Play
```

Outputs land in `build/app/outputs/flutter-apk/`. The APKs are ~93–96 MB
because the 39 hadith collections (74 MB gzipped) ship inside the app so the
library works with no network, ever.

Bump `version:` in `pubspec.yaml` before each release (`1.0.0+1` →
`1.0.1+2`). Android refuses to install an update whose build number is not
higher than the installed one.

## iOS

The project is TestFlight-ready: bundle id, display name, icons, the location
usage strings geolocator needs, and `ITSAppUsesNonExemptEncryption=false` so
each upload skips the export-compliance prompt.

**TestFlight requires the Apple Developer Program, $99/year.** There is no free
route to an iOS install link — no TestFlight, no ad-hoc distribution. Once
enrolled, on a Mac:

```bash
flutter build ipa --release
# then upload build/ios/ipa/*.ipa via Transporter or Xcode Organizer
```

## Pre-release checklist (airplane mode)

Turn the network **off** on the device and confirm each of these still works —
they are the app's whole promise:

- [ ] Books → Hadith → open a collection → chapters → hadiths
- [ ] Books → Duas → an occasion → its duas
- [ ] Books → Quran → a surah (after it has been read online once)
- [ ] Azkar → morning/evening, tap to count
- [ ] Tasbih counts and vibrates
- [ ] Home shows the Hijri date
- [ ] Prayer times / Qibla fall back to manual location instead of hanging
- [ ] Zakat says it needs the internet once, and keeps the last prices after

## Automated checks

```bash
flutter analyze
flutter test
```

`test/hadith_query_test.dart` unpacks a bundled pack and reads real rows out of
it, which is the offline library proven without a device.
