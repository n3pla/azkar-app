import 'package:geolocator/geolocator.dart';

// Re-exported so callers only need to import this file, not geolocator
// directly, to catch these.
export 'package:geolocator/geolocator.dart'
    show LocationServiceDisabledException, PermissionDeniedException;

class LocationService {
  Future<Position> getCurrentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw LocationServiceDisabledException();
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw const PermissionDeniedException('Location permission denied');
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium),
    );
  }

  /// Tries GPS first; falls back to [manualLatitude]/[manualLongitude] if
  /// automatic lookup fails for any reason -- denied/disabled permission, an
  /// unsupported browser API, or a timeout inside an embedded WebView (e.g.
  /// Telegram's), none of which are worth distinguishing from the caller's
  /// perspective once a manual location has been set. Rethrows the original
  /// error when no manual fallback is available, so the existing error UI
  /// keeps working unchanged for users who haven't set one.
  Future<Position> getPositionOrManual({
    double? manualLatitude,
    double? manualLongitude,
  }) async {
    try {
      return await getCurrentPosition();
    } catch (_) {
      if (manualLatitude == null || manualLongitude == null) rethrow;
      return Position(
        latitude: manualLatitude,
        longitude: manualLongitude,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        altitudeAccuracy: 0,
        heading: 0,
        headingAccuracy: 0,
        speed: 0,
        speedAccuracy: 0,
      );
    }
  }
}
