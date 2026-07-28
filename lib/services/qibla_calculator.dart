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
