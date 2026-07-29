import 'dart:math' as math;

const kaabaLatitude = 21.4225;
const kaabaLongitude = 39.8262;

/// Great-circle initial bearing from the given position to the Kaaba, as a
/// compass heading in degrees (0-360, 0 = true north).
double qiblaBearing({required double latitude, required double longitude}) {
  final phi1 = _toRadians(latitude);
  final phi2 = _toRadians(kaabaLatitude);
  final deltaLambda = _toRadians(kaabaLongitude - longitude);

  final y = math.sin(deltaLambda) * math.cos(phi2);
  final x =
      math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(deltaLambda);
  final theta = math.atan2(y, x);

  return (_toDegrees(theta) + 360) % 360;
}

double _toRadians(double degrees) => degrees * math.pi / 180;

double _toDegrees(double radians) => radians * 180 / math.pi;

/// Great-circle distance to the Kaaba, in kilometers.
double distanceToKaaba({required double latitude, required double longitude}) {
  const earthRadiusKm = 6371.0;
  final phi1 = _toRadians(latitude);
  final phi2 = _toRadians(kaabaLatitude);
  final deltaPhi = phi2 - phi1;
  final deltaLambda = _toRadians(kaabaLongitude - longitude);
  final a =
      math.sin(deltaPhi / 2) * math.sin(deltaPhi / 2) +
      math.cos(phi1) * math.cos(phi2) * math.sin(deltaLambda / 2) * math.sin(deltaLambda / 2);
  return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// Signed shortest angular difference, -180..180. Positive = turn right.
double normalizeAngle180(double degrees) =>
    ((degrees % 360) + 540) % 360 - 180;

const alignTolerance = 5.0;
