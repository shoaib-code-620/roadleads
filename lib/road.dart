// The app's signature: job progress drawn as a road, and an illustrated street map with the route on it.
import 'package:material_ui/material_ui.dart';

import 'engine.dart';
import 'icons.dart';
import 'ui.dart';

class RoadProgress extends StatelessWidget {
  const RoadProgress(this.status, {super.key});
  final Status status;
  static const _steps = [(Status.accepted, 'Booked'), (Status.onTheWay, 'On the way'), (Status.arrived, 'Arrived'), (Status.completed, 'Done')];

  @override
  Widget build(BuildContext context) {
    final current = status == Status.paid ? 3 : _steps.indexWhere((s) => s.$1 == status);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: C.asphalt, borderRadius: BorderRadius.circular(16)),
      child: Gap(children: [
        Row(spacing: 5, children: [
          for (var i = 0; i < 16; i++)
            Expanded(child: AnimatedContainer(duration: const Duration(milliseconds: 300), height: 6, decoration: BoxDecoration(color: i <= current * 5 ? C.amber : C.asphaltSoft, borderRadius: BorderRadius.circular(3)))),
        ]),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          for (final (i, s) in _steps.indexed)
            Text(s.$2, style: T.muted.copyWith(color: i <= current ? C.surface : C.faint, fontWeight: i == current ? FontWeight.w700 : FontWeight.w500)),
        ]),
      ]),
    );
  }
}

// The route in map units (0 to 100 both ways), following the streets drawn below.
const _route = [Offset(12, 80), Offset(34, 80), Offset(34, 50), Offset(66, 50), Offset(66, 30), Offset(78, 30)];

Offset _along(double progress) {
  final lengths = [for (var i = 1; i < _route.length; i++) (_route[i] - _route[i - 1]).distance];
  var left = progress * lengths.reduce((a, b) => a + b);
  var i = 0;
  while (i < lengths.length - 1 && left > lengths[i]) {
    left -= lengths[i++];
  }
  return Offset.lerp(_route[i], _route[i + 1], (left / lengths[i]).clamp(0, 1))!;
}

/// Drawn stand-in for a live map. [progress] moves the provider from 0 (start) to 1 (you).
class DemoMap extends StatelessWidget {
  const DemoMap({super.key, this.progress, this.height = 210, this.searching = false});
  final double? progress;
  final double height;
  final bool searching;

  static Widget _pin(double left, double top, Color fill, IconData icon, Color ink, {bool ring = false}) => Positioned(
        left: left,
        top: top,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(color: fill, shape: BoxShape.circle, border: ring ? Border.all(color: C.surface, width: 3) : null),
          child: Icon(icon, size: 20, color: ink),
        ),
      );

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: height,
          child: LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth;
            double x(num v) => v / 100 * w;
            double y(num v) => v / 100 * height;
            return Stack(clipBehavior: Clip.none, children: [
              Positioned.fill(child: CustomPaint(painter: _Streets(progress != null))),
              if (searching) Positioned(left: x(78) - 70, top: y(30) - 70, child: const IgnorePointer(child: Pulse(size: 140, color: C.asphalt))),
              _pin(x(78) - 19, (y(30) - 42).clamp(2, height), C.asphalt, Mdi.mapMarker, C.amber),
              if (progress != null)
                TweenAnimationBuilder<double>(
                  tween: Tween(end: progress!.clamp(0.0, 1.0)),
                  duration: const Duration(milliseconds: 1000),
                  builder: (_, value, _) {
                    final at = _along(value);
                    return Stack(children: [_pin(x(at.dx) - 19, y(at.dy) - 19, C.amber, Mdi.truckFast, C.ink, ring: true)]);
                  },
                ),
              Positioned(
                right: 6,
                bottom: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(color: const Color(0xCCFFFFFF), borderRadius: BorderRadius.circular(6)),
                  child: Text('Demo map', style: T.muted.copyWith(fontSize: 11)),
                ),
              ),
            ]);
          }),
        ),
      );
}

class _Streets extends CustomPainter {
  _Streets(this.withRoute);
  final bool withRoute;

  @override
  void paint(Canvas canvas, Size size) {
    double x(num v) => v / 100 * size.width;
    double y(num v) => v / 100 * size.height;
    Paint fill(int c) => Paint()..color = Color(c);
    Paint stroke(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void block(num a, num b, num w, num h, double r, int c) => canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x(a), y(b), x(w), y(h)), Radius.circular(r)), fill(c));

    canvas.drawRect(Offset.zero & size, fill(0xFFE4E9E2));
    block(39, 57, 22, 30, 10, 0xFFC4DEC0);
    canvas.drawPath(Path()..moveTo(0, y(14))..cubicTo(x(30), y(2), x(50), y(30), x(100), y(8)), stroke(const Color(0xFFBFD8EE), 14));
    for (final b in const [(4, 26, 24, 18), (4, 55, 24, 18), (40, 28, 20, 15), (72, 56, 24, 30), (83, 36, 14, 14)]) {
      block(b.$1, b.$2, b.$3, b.$4, 6, 0xFFD3D9D0);
    }
    final road = stroke(C.surface, 13);
    canvas
      ..drawLine(Offset(0, y(50)), Offset(size.width, y(50)), road)
      ..drawLine(Offset(0, y(80)), Offset(size.width, y(80)), road)
      ..drawLine(Offset(x(34), 0), Offset(x(34), size.height), road)
      ..drawLine(Offset(x(66), 0), Offset(x(66), size.height), road)
      ..drawLine(Offset(x(66), y(30)), Offset(size.width, y(30)), road);
    if (withRoute) {
      final path = Path()..moveTo(x(_route.first.dx), y(_route.first.dy));
      for (final p in _route.skip(1)) {
        path.lineTo(x(p.dx), y(p.dy));
      }
      canvas.drawPath(path, stroke(C.asphalt, 5));
      for (final metric in path.computeMetrics()) {
        for (var d = 0.0; d < metric.length; d += 11) {
          canvas.drawPath(metric.extractPath(d, d + 5), stroke(C.amber, 1.6));
        }
      }
    }
    canvas.drawCircle(Offset(x(78), y(30)), 7, fill(0xFF161B22));
  }

  @override
  bool shouldRepaint(_Streets old) => old.withRoute != withRoute;
}
