import 'package:flutter_test/flutter_test.dart';
import 'package:market_mates/features/navigation/logic/geo_math.dart';

void main() {
  test('distance between two points in a market', () {
    // 0.001° latitude ≈ 111 m
    expect(distanceMeters(48.0, 9.0, 48.001, 9.0), closeTo(111.2, 0.5));
    expect(distanceMeters(48.0, 9.0, 48.0, 9.0), 0);
  });

  test('bearing and compass direction', () {
    expect(bearingDegrees(48, 9, 48.001, 9), closeTo(0, 0.01));
    expect(bearingDegrees(48, 9, 48, 9.001), closeTo(90, 0.1));
    expect(bearingDegrees(48, 9, 47.999, 9), closeTo(180, 0.01));
    expect(compassIndex(0), 0);
    expect(compassIndex(44), 1);
    expect(compassIndex(91), 2);
    expect(compassIndex(350), 0);
    expect(compassIndex(300), 7);
  });

  test('distance labels', () {
    expect(formatDistance(7.4), '7 m');
    expect(formatDistance(42), '40 m');
    expect(formatDistance(147), '150 m');
    expect(formatDistance(1234), '1,2 km');
    expect(formatDistance(1234, decimalSeparator: '.'), '1.2 km');
  });
}
