import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A topic's completion, drawn as a thin ring with a small percent label.
///
/// Ported from Web `ProgressRing`: the arc is ink (the page's foreground)
/// except when the topic is complete, where it takes the primary colour —
/// primary is reserved for that single "finished" moment. A hairline stroke
/// keeps it a footnote to the adjacent title rather than a second headline.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 32,
    this.stroke = 1.75,
    this.showLabel = true,
    this.primary = const Color(0xFF3F7DF6),
    this.foreground = const Color(0xFF2E2A26),
    this.track = const Color(0xFFE8DCC8),
  });

  /// Completion in 0..1.
  final double value;
  final double size;
  final double stroke;
  final bool showLabel;
  final Color primary;
  final Color foreground;
  final Color track;

  @override
  Widget build(BuildContext context) {
    final safe = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    final percent = (safe * 100).round();
    final complete = safe >= 1;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(
              value: safe,
              stroke: stroke,
              arcColor: complete ? primary : foreground,
              trackColor: track,
            ),
          ),
          if (showLabel)
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$percent',
                  style: TextStyle(
                    fontSize: size * 0.34,
                    fontWeight: FontWeight.w600,
                    height: 1,
                    color: const Color(0xFF7A726A),
                  ),
                ),
                Text(
                  '%',
                  style: TextStyle(
                    fontSize: size * 0.2,
                    fontWeight: FontWeight.w600,
                    height: 1,
                    color: const Color(0xFF7A726A).withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.stroke,
    required this.arcColor,
    required this.trackColor,
  });

  final double value;
  final double stroke;
  final Color arcColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.width - stroke) / 2;
    final center = Offset(size.width / 2, size.height / 2);

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = trackColor.withValues(alpha: 0.45);
    canvas.drawCircle(center, radius, trackPaint);

    if (value > 0) {
      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = arcColor.withValues(alpha: value >= 1 ? 1 : 0.7);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * value,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value ||
      old.stroke != stroke ||
      old.arcColor != arcColor ||
      old.trackColor != trackColor;
}
