![alt text](image.png)# API keys

Almost all of Muawiyah is offline. Two features are not, and they are the only
things these keys are for:

| Feature | Provider | Endpoint |
|---|---|---|
| Zakat nisab (live gold/silver) | ummahapi.com | `GET /api/zakat/nisab?currency=…` |
| Hijri date correction (±1–2 days) | ummahapi.com | `GET /api/moon/hijri?year=&month=&day=` |

Quran text and recitation come from `api.quran.com`, which needs no key.

## Where they live

`lib/config/api_keys.dart`.

| Key | Value | Used? |
|---|---|---|
| `ApiKeys.ummah` | `umh_cbea9fc65d2c26dc37aebcf50166565777d81811` | yes |
| `ApiKeys.islamic` (islamicapi.com) | `iPnYwL3T1Z1o7qM7mRCRXJFRADR7e7keZi0XK1iNGHHT567h` | no — kept so it is not lost |

islamicapi is not called: ummahapi covers both nisab and Hijri, and one
provider means one failure mode to reason about.

Either can be overridden at build time without touching the file:

```bash
flutter build apk --release --dart-define=UMMAH_API_KEY=umh_...
```

## Honest note on secrecy

A key compiled into an app binary is extractable by anyone who cares to look —
`strings` on the APK will do it. That is accepted here rather than papered
over: both keys are free-tier with no billing attached, ummahapi's endpoints
work *without* a key at all (the key only raises the rate limit), and nothing
private hangs off either one. If a key gets abused, rotate it in the provider's
dashboard and ship an update.

They are kept out of the README and out of any public-facing doc, and
`android/key.properties` (the actual secret in this project — the release
signing password) is gitignored.

## What happens when the network is gone

Neither feature is allowed to break the app:

- **Hijri**: the app computes the date itself with the tabular algorithm in
  `lib/services/hijri_calendar.dart`. The API only supplies a ±1–2 day
  correction, fetched at most once a day and cached; a failure changes nothing
  on screen.
- **Zakat**: the last successful price quote is cached to disk and shown with
  its date. Only a device that has *never* fetched one sees "connect once".
