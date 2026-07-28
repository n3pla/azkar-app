import 'package:flutter_test/flutter_test.dart';

import 'package:azkar_app/services/qibla_calculator.dart';

void main() {
  test('qiblaBearing matches known reference bearings', () {
    expect(
      qiblaBearing(latitude: 40.7128, longitude: -74.0060), // New York
      closeTo(58.5, 1),
    );
    expect(
      qiblaBearing(latitude: 51.5074, longitude: -0.1278), // London
      closeTo(119, 1),
    );
    expect(
      qiblaBearing(latitude: -6.2088, longitude: 106.8456), // Jakarta
      closeTo(295, 1),
    );
  });
}
