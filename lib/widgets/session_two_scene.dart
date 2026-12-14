import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'common.dart';

/// The road marker shown in the corner of a Session 2 scene.
enum SessionTwoSceneMarker { none, velocity, acceleration, turn }

/// A reusable illustrated road scene for the Session 2 velocity examples and
/// practice questions. The turn scene matches the overhead crossing used in the
/// lesson cards; the other scenes use the side-view Tagbina road.
class SessionTwoScene extends StatelessWidget {
  final Color color;
  final VehicleType vehicle;
  final SessionTwoSceneMarker marker;
  final bool curvedRoad;
  final bool large;

  const SessionTwoScene({
    super.key,
    required this.color,
    required this.vehicle,
    this.marker = SessionTwoSceneMarker.none,
    this.curvedRoad = false,
    this.large = false,
  });

  Widget _markerBadge() => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .16),
              blurRadius: 5,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(large ? 5 : 2),
          child: Icon(
            switch (marker) {
              SessionTwoSceneMarker.velocity => Icons.arrow_forward_rounded,
              SessionTwoSceneMarker.acceleration => Icons.fast_forward_rounded,
              SessionTwoSceneMarker.turn => Icons.turn_right_rounded,
              SessionTwoSceneMarker.none => Icons.arrow_forward_rounded,
            },
            color: color,
            size: large ? 30 : 25,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final w = constraints.maxWidth;
      final h = constraints.maxHeight;

      if (curvedRoad) {
        final busWidth =
            math.min(large ? 150.0 : 52.0, w * (large ? .38 : .42));
        return Stack(children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _IntersectionTurnPainter(color: color),
            ),
          ),
          Positioned(
            left: w * .44,
            top: h * .60,
            child: FractionalTranslation(
              translation: const Offset(-0.5, -0.5),
              child: Transform.rotate(
                angle: math.pi - 1.1,
                child: _TopDownBus(width: busWidth),
              ),
            ),
          ),
          Positioned(
            right: large ? 14 : 7,
            top: large ? 14 : 8,
            child: _markerBadge(),
          ),
        ]);
      }

      final double widthFactor;
      if (large) {
        if (vehicle == VehicleType.bus) {
          widthFactor = marker == SessionTwoSceneMarker.none ? .72 : .68;
        } else {
          widthFactor = marker == SessionTwoSceneMarker.none ? .45 : .38;
        }
      } else {
        widthFactor = marker == SessionTwoSceneMarker.none ? .70 : .58;
      }
      final vehicleWidth = math.min(
        w * widthFactor,
        large ? (vehicle == VehicleType.bus ? 290.0 : 190.0) : 118.0,
      );
      return Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _TagbilaranRoadPainter(curved: curvedRoad),
            ),
          ),
          if (marker != SessionTwoSceneMarker.none)
            Positioned(
              left: large ? 18 : 5,
              bottom: large ? 8 : 1,
              child: VehicleWidget(type: vehicle, width: vehicleWidth),
            )
          else
            Positioned(
              bottom: large ? 8 : 1,
              child: VehicleWidget(type: vehicle, width: vehicleWidth),
            ),
          if (marker != SessionTwoSceneMarker.none)
            Positioned(
              right: large ? 14 : 7,
              top: marker == SessionTwoSceneMarker.turn
                  ? (large ? 14 : 8)
                  : null,
              bottom: marker == SessionTwoSceneMarker.turn
                  ? null
                  : (large ? 14 : 8),
              child: _markerBadge(),
            ),
        ],
      );
    });
  }
}

// Overhead four-way intersection for the "turns north" example: the bus comes
// up the southern approach and turns right (east). The bus itself is drawn by
// the scene on top of this background.
class _IntersectionTurnPainter extends CustomPainter {
  final Color color;
  const _IntersectionTurnPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final roadTop = h * .20;
    final roadBottom = h * .66;
    final vLeft = w * .20;
    final vRight = w * .56;
    final laneX = (vLeft + vRight) / 2;
    final laneY = (roadTop + roadBottom) / 2;

    // Grass verge in the four corner blocks.
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFFCBE6C7));
    final tuft = Paint()
      ..color = const Color(0xFF9FD39B)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 22; i++) {
      final x = (i * 37.0 + 11) % w;
      final y = 5 + (i * 23.0) % (h - 10);
      final onRoadX = x > vLeft - 5 && x < vRight + 5;
      final onRoadY = y > roadTop - 5 && y < roadBottom + 5;
      if (onRoadX || onRoadY) continue;
      canvas.drawLine(Offset(x, y), Offset(x, y - 2.6), tuft);
    }

    // Crossroads: a full-width horizontal road and a full-height vertical road.
    final asphalt = Paint()..color = const Color(0xFF46525E);
    canvas.drawRect(
        Rect.fromLTWH(0, roadTop, w, roadBottom - roadTop), asphalt);
    canvas.drawRect(Rect.fromLTWH(vLeft, 0, vRight - vLeft, h), asphalt);

    // Kerb lines around the four road arms (junction left open).
    final kerb = Paint()
      ..color = Colors.white.withValues(alpha: .26)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(vLeft, 0), Offset(vLeft, roadTop), kerb);
    canvas.drawLine(Offset(vRight, 0), Offset(vRight, roadTop), kerb);
    canvas.drawLine(Offset(vLeft, roadBottom), Offset(vLeft, h), kerb);
    canvas.drawLine(Offset(vRight, roadBottom), Offset(vRight, h), kerb);
    canvas.drawLine(Offset(0, roadTop), Offset(vLeft, roadTop), kerb);
    canvas.drawLine(Offset(vRight, roadTop), Offset(w, roadTop), kerb);
    canvas.drawLine(Offset(0, roadBottom), Offset(vLeft, roadBottom), kerb);
    canvas.drawLine(Offset(vRight, roadBottom), Offset(w, roadBottom), kerb);

    // Dashed centre lines on each arm, leaving the junction clear.
    final dash = Paint()
      ..color = Colors.white.withValues(alpha: .82)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (var x = 7.0; x < w - 6; x += 18) {
      if (x + 9 > vLeft - 4 && x < vRight + 4) continue;
      canvas.drawLine(
          Offset(x, laneY), Offset(math.min(x + 9, w - 6), laneY), dash);
    }
    for (var y = 6.0; y < h - 5; y += 18) {
      if (y + 9 > roadTop - 4 && y < roadBottom + 4) continue;
      canvas.drawLine(
          Offset(laneX, y), Offset(laneX, math.min(y + 9, h - 5)), dash);
    }

    // Travel path: up the southern approach, then a smooth right turn east.
    final startX = (laneX + vRight) / 2;
    final turnY = (laneY + roadBottom) / 2;
    final start = Offset(startX, h - 2);
    final end = Offset(w * .90, turnY);
    final guide = Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(startX, roadBottom + 6)
      ..cubicTo(startX, turnY, vRight + 12, turnY, vRight + 30, turnY)
      ..lineTo(end.dx, end.dy);
    canvas.drawPath(
      guide,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    final arrow = Path()
      ..moveTo(end.dx - 7, end.dy - 5)
      ..lineTo(end.dx, end.dy)
      ..lineTo(end.dx - 7, end.dy + 5);
    canvas.drawPath(
      arrow,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _IntersectionTurnPainter oldDelegate) =>
      oldDelegate.color != color;
}

// Overhead bus (yellow body, green stripes, silver front cap, dark glass).
// Front points LEFT (-x).
class _TopDownBus extends StatelessWidget {
  final double width;
  const _TopDownBus({required this.width});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        height: width * .5,
        child: CustomPaint(
            size: Size(width, width * .5), painter: _TopDownBusPainter()),
      );
}

class _TopDownBusPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 52.0);

    // Soft shadow under the bus.
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: const Offset(1, 2.5), width: 54, height: 24),
            const Radius.circular(8)),
        Paint()..color = Colors.black.withValues(alpha: .18));

    // Roof body.
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 52, height: 24),
            const Radius.circular(7)),
        Paint()..color = const Color(0xFFFFC400));

    // Front silver cap + dark windshield (front at left).
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(-27, -10.5, 7, 21), const Radius.circular(5)),
        Paint()..color = const Color(0xFFB4BAC2));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(-20, -9, 6.5, 18), const Radius.circular(2)),
        Paint()..color = const Color(0xFF2E3A46));

    // Green stripes across the front section.
    final stripe = Paint()..color = const Color(0xFF3E9B4F);
    canvas.drawRect(const Rect.fromLTWH(-14, -12, 3.5, 24), stripe);
    canvas.drawRect(const Rect.fromLTWH(-9, -12, 2.5, 24), stripe);

    // Roof hatch and rear AC unit.
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(1, -6, 9, 12), const Radius.circular(2)),
        Paint()..color = const Color(0xFFE8B421));
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(15, -6.5, 8, 13), const Radius.circular(2)),
        Paint()..color = const Color(0xFF9AA2AB));

    // Side windows.
    final glass = Paint()..color = const Color(0xFF2E3A46);
    for (var x = 3.0; x <= 21.0; x += 5.5) {
      canvas.drawRect(Rect.fromLTWH(x, -11, 3, 2.2), glass);
      canvas.drawRect(Rect.fromLTWH(x, 8.8, 3, 2.2), glass);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TopDownBusPainter old) => false;
}

class _TagbilaranRoadPainter extends CustomPainter {
  final bool curved;
  const _TagbilaranRoadPainter({this.curved = false});

  @override
  void paint(Canvas canvas, Size size) {
    // Bright sky and a few soft clouds, like the illustrated lesson cards.
    final sky = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF49BDEC), Color(0xFFB9EDFA)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);

    final cloud = Paint()..color = const Color(0xFFEAFBFF);
    canvas.drawOval(
        Rect.fromLTWH(size.width * .13, size.height * .12, size.width * .16,
            size.height * .12),
        cloud);
    canvas.drawOval(
        Rect.fromLTWH(size.width * .19, size.height * .08, size.width * .15,
            size.height * .17),
        cloud);
    canvas.drawOval(
        Rect.fromLTWH(size.width * .25, size.height * .12, size.width * .14,
            size.height * .12),
        cloud);

    // Layered tropical greenery along the far side of the road.
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * .55, size.width, size.height * .16),
      Paint()..color = const Color(0xFF9BD66B),
    );
    final trunk = Paint()..color = const Color(0xFF8C5A35);
    final leafBack = Paint()..color = const Color(0xFF258849);
    final leafFront = Paint()..color = const Color(0xFF39A957);
    for (final x in [size.width * .07, size.width * .50, size.width * .91]) {
      canvas.drawRect(
        Rect.fromLTWH(x - 1.5, size.height * .31, 3, size.height * .34),
        trunk,
      );
      canvas.drawCircle(
          Offset(x, size.height * .34), size.height * .16, leafBack);
      canvas.drawCircle(Offset(x - size.height * .10, size.height * .42),
          size.height * .12, leafFront);
      canvas.drawCircle(Offset(x + size.height * .10, size.height * .42),
          size.height * .12, leafFront);
    }

    if (curved) {
      // Road travels east, then bends smoothly toward the top right corner
      // like the turning example image — the bus "turns north".
      final roadPath = Path()
        ..moveTo(-size.width * .05, size.height * .80)
        ..lineTo(size.width * .42, size.height * .80)
        ..cubicTo(size.width * .70, size.height * .80, size.width * .86,
            size.height * .62, size.width * .96, size.height * .44)
        ..lineTo(size.width * 1.06, size.height * .38);
      canvas.drawPath(
        roadPath,
        Paint()
          ..color = const Color(0xFFF6F5E9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * .35
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.drawPath(
        roadPath,
        Paint()
          ..color = const Color(0xFF59656A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * .29
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      for (final metric in roadPath.computeMetrics()) {
        for (var distance = 0.0; distance < metric.length; distance += 14) {
          canvas.drawPath(
            metric.extractPath(distance, math.min(distance + 7, metric.length)),
            Paint()
              ..color = const Color(0xFFFFE082)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.7
              ..strokeCap = StrokeCap.round,
          );
        }
      }
    } else {
      final roadTop = size.height * .69;
      canvas.drawRect(
        Rect.fromLTWH(0, roadTop, size.width, size.height - roadTop),
        Paint()..color = const Color(0xFF59656A),
      );
      canvas.drawRect(
        Rect.fromLTWH(0, roadTop, size.width, 2.5),
        Paint()..color = const Color(0xFFF6F5E9),
      );
      final dash = Paint()
        ..color = const Color(0xFFFFE082)
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      final centerY = roadTop + (size.height - roadTop) * .68;
      for (var x = size.width * .04; x < size.width; x += size.width * .24) {
        canvas.drawLine(
            Offset(x, centerY), Offset(x + size.width * .11, centerY), dash);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TagbilaranRoadPainter oldDelegate) =>
      oldDelegate.curved != curved;
}
