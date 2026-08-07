import 'package:azkar_app/widgets/prayer_sun_arc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The track stroke is a half-ellipse of radii (rx, ry) centred at (cx, cy).
  // Every prayer node is placed by arcPointAt, so if these hold, the nodes are
  // exactly on the stroke and the curve is symmetric about cx.
  const cx = 169.0, cy = 158.0, rx = 148.72, ry = 132.0;

  test('every node sits exactly on the arc ellipse', () {
    for (var i = 0; i <= 100; i++) {
      final p = arcPointAt(cx, cy, rx, ry, i / 100);
      final dx = (p.dx - cx) / rx;
      final dy = (cy - p.dy) / ry;
      expect(dx * dx + dy * dy, closeTo(1, 1e-9), reason: 't = ${i / 100}');
    }
  });

  test('the arc is symmetric about its centre', () {
    for (var i = 0; i <= 50; i++) {
      final t = i / 100;
      final left = arcPointAt(cx, cy, rx, ry, t);
      final right = arcPointAt(cx, cy, rx, ry, 1 - t);
      expect(cx - left.dx, closeTo(right.dx - cx, 1e-9), reason: 't = $t');
      expect(left.dy, closeTo(right.dy, 1e-9), reason: 't = $t');
    }
  });

  test('the ends land on the baseline and the apex on the centre', () {
    expect(arcPointAt(cx, cy, rx, ry, 0).dx, closeTo(cx - rx, 1e-9));
    expect(arcPointAt(cx, cy, rx, ry, 0).dy, closeTo(cy, 1e-9));
    expect(arcPointAt(cx, cy, rx, ry, 1).dx, closeTo(cx + rx, 1e-9));
    expect(arcPointAt(cx, cy, rx, ry, 1).dy, closeTo(cy, 1e-9));
    expect(arcPointAt(cx, cy, rx, ry, 0.5).dx, closeTo(cx, 1e-9));
    expect(arcPointAt(cx, cy, rx, ry, 0.5).dy, closeTo(cy - ry, 1e-9));
  });
}
