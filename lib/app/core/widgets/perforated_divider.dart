import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Dashed perforation line with semicircular ticket notches at both edges.
///
/// Use inside a clipped card (`clipBehavior: Clip.antiAlias`) with
/// [notchColor] set to the page background so the notches read as cut-outs.
class PerforatedDivider extends StatelessWidget {
  const PerforatedDivider({
    super.key,
    required this.lineColor,
    required this.notchColor,
    this.height = 20,
    this.notchRadius = 10,
  });

  final Color lineColor;
  final Color notchColor;
  final double height;
  final double notchRadius;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _PerforatedPainter(
          lineColor: lineColor,
          notchColor: notchColor,
          notchRadius: notchRadius,
        ),
      ),
    );
  }
}

class _PerforatedPainter extends CustomPainter {
  const _PerforatedPainter({
    required this.lineColor,
    required this.notchColor,
    required this.notchRadius,
  });

  final Color lineColor;
  final Color notchColor;
  final double notchRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final notchPaint = Paint()..color = notchColor;
    canvas.drawCircle(Offset(0, cy), notchRadius, notchPaint);
    canvas.drawCircle(Offset(size.width, cy), notchRadius, notchPaint);

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    const dash = 4.0;
    const gap = 5.0;
    final start = notchRadius + 6;
    final end = size.width - notchRadius - 6;
    for (var x = start; x < end; x += dash + gap) {
      canvas.drawLine(
        Offset(x, cy),
        Offset(math.min(x + dash, end), cy),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PerforatedPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.notchColor != notchColor ||
      oldDelegate.notchRadius != notchRadius;
}

/// Dashed rounded outline used for the payment proof drop zone.
class DashedRRectBorder extends StatelessWidget {
  const DashedRRectBorder({
    super.key,
    required this.child,
    required this.color,
    this.radius = 20,
    this.strokeWidth = 1.4,
    this.dash = 7,
    this.gap = 6,
  });

  final Widget child;
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedRRectPainter(
        color: color,
        radius: radius,
        strokeWidth: strokeWidth,
        dash: dash,
        gap: gap,
      ),
      child: child,
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.dash != dash ||
      oldDelegate.gap != gap;
}

/// Signature diagonal stitch marks (Sasirangan rhythm) for hero headers.
class StitchMotif extends StatelessWidget {
  const StitchMotif({
    super.key,
    required this.color,
    this.width = 58,
    this.height = 22,
    this.strokeWidth = 2.2,
  });

  final Color color;
  final double width;
  final double height;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _StitchPainter(color: color, strokeWidth: strokeWidth),
    );
  }
}

class _StitchPainter extends CustomPainter {
  const _StitchPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    const cols = 5;
    final colGap = size.width / cols;
    final rowGap = size.height / 2;
    for (var row = 0; row < 2; row++) {
      for (var col = 0; col < cols; col++) {
        final dx = col * colGap + (row.isOdd ? colGap / 2 : 0);
        final dy = row * rowGap + 7;
        if (dx + colGap > size.width + colGap / 2) continue;
        canvas.drawLine(
          Offset(dx, dy),
          Offset(dx + math.min(10, colGap - 4), dy - 6),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StitchPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
