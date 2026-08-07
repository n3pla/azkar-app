import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

// Re-exported so callers only need to import this file, not geolocator
// directly, to catch these.
export 'package:geolocator/geolocator.dart'
    show LocationServiceDisabledException, PermissionDeniedException;

class LocationService {
  /// Ceiling on the whole permission-then-fix sequence. Without it a platform
  /// that simply never answers -- a browser that silently withholds the
  /// permission prompt, an embedded WebView, a phone with no fix indoors --
  /// leaves every caller's FutureBuilder spinning forever. That was the Qibla
  /// screen's "stuck loading". Shared by Prayer Times, which calls the same
  /// method.
  static const _timeout = Duration(seconds: 15);

  Future<Position> getCurrentPosition() =>
      _getCurrentPosition().timeout(_timeout);

  Future<Position> _getCurrentPosition() async {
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
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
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

  /// Reverse-geocodes coordinates into a short "City, Country" label.
  /// Returns null on any failure (unsupported platform, no network, no
  /// result) -- callers should treat that as "don't show a place name"
  /// rather than falling back to a hardcoded placeholder.
  Future<String?> resolvePlaceName(double latitude, double longitude) async {
    try {
      // geocoding 5 moved this off a top-level function onto an instance.
      final placemarks = await Geocoding()
          .placemarkFromCoordinates(latitude, longitude)
          .timeout(const Duration(seconds: 8));
      if (placemarks.isEmpty) return null;
      final place = placemarks.first;
      final city = place.locality?.trim();
      final country = place.country?.trim();
      final parts = [
        if (city != null && city.isNotEmpty) city,
        if (country != null && country.isNotEmpty) country,
      ];
      return parts.isEmpty ? null : parts.join(', ');
    } catch (_) {
      return null;
    }
  }
}
