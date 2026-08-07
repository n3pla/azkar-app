/// API keys for the two network-only features (Zakat nisab prices, and the
/// Hijri-date correction). Everything else in the app is offline.
///
/// These are free-tier keys with no billing attached, and a key shipped in an
/// app binary is extractable by anyone who wants it -- that is accepted here
/// rather than pretended away. Nothing sensitive hangs off them; if one is
/// abused, rotate it in the provider's dashboard and ship an update.
///
/// Each can be overridden at build time without editing this file:
///
///     flutter build apk --dart-define=UMMAH_API_KEY=...
class ApiKeys {
  ApiKeys._();

  /// ummahapi.com -- Hijri calendar and Zakat nisab (live gold/silver prices).
  /// The API works without a key; the key only raises the rate limit.
  static const ummah = String.fromEnvironment(
    'UMMAH_API_KEY',
    defaultValue: 'umh_cbea9fc65d2c26dc37aebcf50166565777d81811',
  );

  /// islamicapi.com. Not currently called by the app: ummahapi covers both
  /// nisab and Hijri, and one provider means one failure mode. Kept here so
  /// the key is not lost if a feature needs it later.
  static const islamic = String.fromEnvironment(
    'ISLAMIC_API_KEY',
    defaultValue: 'iPnYwL3T1Z1o7qM7mRCRXJFRADR7e7keZi0XK1iNGHHT567h',
  );
}
