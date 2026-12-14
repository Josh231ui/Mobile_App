import 'package:flutter/material.dart';

/// Blocky cartoon buildings with a couple of round trees. Painters draw with
/// their bases at the bottom of the given box so they can sit on a road strip.
class CitySkylinePainter extends CustomPainter {
  CitySkylinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const buildings = <(double, double, double, Color)>[
      (0.02, .10, .55, Color(0xFF8FD9AC)),
      (0.14, .08, .40, Color(0xFF6FC98F)),
      (0.24, .11, .62, Color(0xFFB0E7C6)),
      (0.37, .08, .46, Color(0xFF8FD9AC)),
      (0.52, .10, .58, Color(0xFFB0E7C6)),
      (0.64, .08, .38, Color(0xFF6FC98F)),
      (0.74, .10, .52, Color(0xFF8FD9AC)),
      (0.86, .09, .44, Color(0xFFB0E7C6)),
    ];
    for (final (x, bw, bh, color) in buildings) {
      final rect = Rect.fromLTWH(size.width * x, size.height * (1 - bh),
          size.width * bw, size.height * bh);
      canvas.drawRect(rect, Paint()..color = color);
      final win = Paint()..color = Colors.white.withValues(alpha: .85);
      final cols = (size.width * bw / 10).floor();
      final rows = (size.height * bh / 12).floor();
      for (var r = 0; r < rows; r++) {
        for (var c = 0; c < cols; c++) {
          canvas.drawRect(
              Rect.fromLTWH(
                  rect.left + 3 + c * 10, rect.top + 5 + r * 12, 4.5, 5),
              win);
        }
      }
      canvas.drawRect(Rect.fromLTWH(rect.left, rect.top, rect.width, 2.5),
          Paint()..color = Colors.white.withValues(alpha: .8));
    }
    // Trees between the buildings.
    final leaves = Paint()..color = const Color(0xFF4CAF50);
    final trunk = Paint()..color = const Color(0xFF8C5A35);
    for (final x in [0.44, 0.70]) {
      final px = size.width * x;
      canvas.drawRect(Rect.fromLTWH(px - 2, size.height - 16, 4, 16), trunk);
      canvas.drawCircle(Offset(px, size.height - 20), 10, leaves);
    }
  }

  @override
  bool shouldRepaint(covariant CitySkylinePainter old) => false;
}

/// Simple three-tier cartoon pine, centred in its box.
class PineTreePainter extends CustomPainter {
  PineTreePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * .5;
    final h = size.height;
    final trunk = Paint()..color = const Color(0xFF8C5A35);
    canvas.drawRect(Rect.fromLTWH(cx - 2.5, h * .62, 5, h * .38), trunk);
    final leaf = Paint()..color = const Color(0xFF3FA86A);
    final tiers = <(double, double, double)>[
      (.18, .62, 22),
      (.10, .50, 17),
      (.04, .38, 12),
    ];
    for (final (top, bottom, half) in tiers) {
      final path = Path()
        ..moveTo(cx, h * top)
        ..lineTo(cx - half, h * bottom)
        ..lineTo(cx + half, h * bottom)
        ..close();
      canvas.drawPath(path, leaf);
    }
  }

  @override
  bool shouldRepaint(covariant PineTreePainter old) => false;
}

/// Rounded force chip: label on top, arrow + bar underneath.
class ForcePill extends StatelessWidget {
  final String label;
  final Color color;
  final bool pointsLeft;
  const ForcePill(
      {super.key,
      required this.label,
      required this.color,
      this.pointsLeft = false});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(8, 3, 8, 5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: color.withValues(alpha: .55), width: 1.4),
          boxShadow: [
            BoxShadow(
                color: color.withValues(alpha: .12),
                blurRadius: 6,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .4)),
          const SizedBox(height: 2),
          Row(children: [
            if (pointsLeft)
              Icon(Icons.arrow_back_rounded, size: 11, color: color),
            Expanded(
                child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                        color: color, borderRadius: BorderRadius.circular(3)))),
            if (!pointsLeft)
              Icon(Icons.arrow_forward_rounded, size: 11, color: color),
          ]),
        ]),
      );
}
