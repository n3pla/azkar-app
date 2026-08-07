/// The Badr Lite design's typeface names: Inter for UI, DM Mono for numeric
/// and label display, Noto Naskh Arabic for scripture.
///
/// All three are bundled (see the note in `pubspec.yaml` on why they are no
/// longer fetched at runtime), so these are plain family names -- no
/// resolution step, no network, and every weight the design uses is
/// registered rather than silently matching to Regular.
const String kUiFontFamily = 'Inter';
const String kArabicFontFamily = 'Noto Naskh Arabic';
const String kMonoFontFamily = 'DM Mono';
