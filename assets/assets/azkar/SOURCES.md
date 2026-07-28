# Content Sources

## morning.json / evening.json

- **Source**: [Seen-Arabic/Morning-And-Evening-Adhkar-DB](https://github.com/Seen-Arabic/Morning-And-Evening-Adhkar-DB), `en.json` (fetched from the `main` branch, contents confirmed to correspond to the Hisnul Muslim / hisnmuslim.com reference — several entries link directly to `hisnmuslim.com` audio recitations, and content/wording was spot-checked against well-known Hisnul Muslim morning/evening adhkar).
- **License**: MIT License, Copyright (c) 2024 Seen Arabic. Confirmed both via the GitHub API repository metadata (`license.key: "mit"`) and by downloading the repo's `LICENSE` file directly.
- **Fetched**: 2026-07-28.
- **Transform**: `tool/import_adhkar.dart` reads the source `en.json`, maps `content`→`arabic`, `transliteration`→`transliteration`, `translation`→`translation`, `count`→`repeatCount`, and assigns `id: "adhkar_<order>"` (the source dataset's own stable `order` field). The source `type` field (0 = both morning and evening, 1 = morning only, 2 = evening only) determines which output category file(s) each entry is written to — entries with `type: 0` appear in both `morning.json` and `evening.json` under the same `id`, since they're the same dhikr recited in both sessions.
- **Update (2026-07-28)**: `fadl`→`virtue`, `source`→`sourceCitation`, and `hadith_text`→`hadithText` are now imported too, after noticing the linked recitation audio narrates the hadith behind each dhikr — without the hadith text on screen, that audio didn't match anything visible and was confusing. These three fields are shown in a collapsible "Show hadith & details" section per dhikr card (off by default) so the primary tap-to-count reading flow stays uncluttered. `explanation_of_hadith_vocabulary` is still not imported (a further nice-to-have, not needed to resolve the audio/text mismatch).
- **Update (2026-07-29)**: the same repo also publishes `ar.json` — the original Arabic `fadl`/`source` text (the language the English was translated from, not a translation itself). This is now imported as the `"ar"` entry in each `virtue`/`sourceCitation` map, verified to line up 1:1 with `en.json` by the shared `order` field (34/34 entries matched, no presence mismatches). Using the native Arabic text here avoids round-tripping it through English translation. The `translation` (meaning) field itself intentionally has no `"ar"` entry and is hidden from the UI entirely when the app locale is Arabic (see `azkar_list_screen.dart`), since the dhikr's own Arabic text is already shown above it — a "translation" of Arabic back into Arabic would just be a redundant paraphrase, not useful content.

## after_prayer.json / before_sleep.json

- **Source**: hand-entered, not from an external dataset. These are extremely well-known, widely-cited azkar (e.g. Subhanallah/Alhamdulillah/Allahu Akbar 33-33-34 after prayer; the sleep dua "Bismika Allahumma amutu wa ahya") appearing near-verbatim across essentially every azkar reference, including Hisnul Muslim.
- **Status**: kept as originally written in the app's first scaffold; not independently re-verified against a specific citation in this pass.

## Not yet covered

The full traditional Hisnul Muslim collection has 15+ categories (waking, dressing, leaving/entering the home, entering/leaving the mosque, travel, distress, sneezing, etc.). Only Morning, Evening, After Prayer, and Before Sleep are included so far. Per the agreed content-fallback plan: rather than bulk-importing additional categories from a dataset whose licensing/accuracy couldn't be confirmed in this pass, the remaining categories are deferred to a future pass — either a further web search for another clearly-licensed dataset covering them, or content supplied directly by the user (e.g. typed from an owned copy of *Hisnul Muslim* by Sa'id bin Ali Al-Qahtani).

## Russian translations

**Update (2026-07-28)**: Russian translations of the dhikr `translation`, `virtue`, and `sourceCitation` fields are now included for every entry in `morning.json`/`evening.json`/`after_prayer.json`/`before_sleep.json`. A search for an existing published Russian translation of Hisnul Muslim to use as a verified source did not turn up one that could be confirmed and licensed the same rigorous way as the English/MIT dataset above, so these were produced directly by AI translation from the English text (cross-checked against the Arabic original for meaning), then reviewed in three separate passes: (1) semantic fidelity against the English/Arabic, (2) consistency of Islamic terminology across every entry (e.g. "Аллах", "нет божества, достойного поклонения, кроме Аллаха", "День Воскресения" used the same way throughout), (3) Russian grammar/naturalness.

**This is disclosed honestly, not presented as equivalent in authority to the English Hisnul Muslim translation it was derived from**: it has not been reviewed by a native Russian speaker or an Islamic scholar, and should be treated as a solid draft pending that review, not a final scholarly translation. `hadithText` (the Arabic narration behind each dhikr) is not translated — it stays in Arabic regardless of UI locale, same as the main Arabic dhikr text.

For `morning.json`/`evening.json`, the Russian text lives in `tool/ru_translations.json` (keyed by dhikr `id`) and is merged in by `tool/import_adhkar.dart` on each run, so re-running the import script does not need to regenerate or lose the Russian content. For `after_prayer.json`/`before_sleep.json` (hand-entered, not from the import script), the Russian text is written directly in those JSON files.

The `Dhikr` model stores `translation`/`virtue`/`sourceCitation` as `{"en": ..., "ru": ...}` maps; `translationFor(languageCode)` etc. fall back to English if a given language is missing for an entry, so nothing silently shows blank.

## "Sajda" app — checked, not used as a data source

The user asked to also pull from "Sajda" (a prayer-times/Quran/azkar companion app with a large user base) for cross-verification. Checked and confirmed it's closed-source/commercial, so its content isn't available as an importable dataset the way the MIT-licensed Seen-Arabic dataset above is. It hasn't been used to import anything here — noted only as a possible manual cross-reference the user could use themselves (comparing our Arabic text/counts against what Sajda shows) if they have it installed, not as a source this project pulls from.
