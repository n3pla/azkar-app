/// Outcome of asking the browser for device-orientation access.
enum CompassPermission {
  /// Platform has no browser compass at all (mobile/desktop builds).
  unsupported,

  /// Granted, or never needed a prompt (Android, older iOS).
  granted,

  /// User explicitly declined the iOS permission prompt.
  denied,
}

/// No-op implementation for mobile/desktop builds, which use
/// `flutter_compass` instead. Keeps the Qibla screen platform-agnostic.
class WebCompass {
  bool get isSupported => false;

  Future<CompassPermission> requestPermission() async =>
      CompassPermission.unsupported;

  Stream<double> get headings => const Stream<double>.empty();

  void dispose() {}
}
