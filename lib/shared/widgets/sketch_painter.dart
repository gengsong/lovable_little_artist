import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/data/models/gallery_artwork.dart';

import 'package:lovable_little_artist/shared/theme/palette.dart';

class SketchPainter extends CustomPainter {
  SketchPainter(this.kind);
  final SketchKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    switch (kind) {
      case SketchKind.sun:
        final p = Paint()..color = const Color(0xFFFFB45E);
        canvas.drawCircle(c, size.shortestSide * .24, p);
        final ray = Paint()
          ..color = const Color(0xFFFF805F)
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            c + Offset(math.cos(a), math.sin(a)) * size.shortestSide * .36,
            c + Offset(math.cos(a), math.sin(a)) * size.shortestSide * .48,
            ray,
          );
        }
      case SketchKind.house:
        canvas.drawRect(
          Rect.fromCenter(
            center: c + const Offset(0, 18),
            width: size.width * .42,
            height: size.height * .36,
          ),
          Paint()..color = const Color(0xFF7ED3CE),
        );
        final roof = Path()
          ..moveTo(c.dx - size.width * .28, c.dy)
          ..lineTo(c.dx, c.dy - size.height * .28)
          ..lineTo(c.dx + size.width * .28, c.dy)
          ..close();
        canvas.drawPath(roof, Paint()..color = const Color(0xFF56B5E8));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: c + Offset(0, size.height * .2),
              width: 34,
              height: 58,
            ),
            const Radius.circular(8),
          ),
          Paint()..color = Colors.white,
        );
      case SketchKind.cat:
        final p = Paint()..color = const Color(0xFFFF8D86);
        canvas.drawCircle(c, size.shortestSide * .25, p);
        final leftEar = Path()
          ..moveTo(c.dx - 35, c.dy - 20)
          ..lineTo(c.dx - 55, c.dy - 62)
          ..lineTo(c.dx - 8, c.dy - 42)
          ..close();
        final rightEar = Path()
          ..moveTo(c.dx + 35, c.dy - 20)
          ..lineTo(c.dx + 55, c.dy - 62)
          ..lineTo(c.dx + 8, c.dy - 42)
          ..close();
        canvas.drawPath(leftEar, p);
        canvas.drawPath(rightEar, p);
        canvas.drawCircle(c + const Offset(-20, -4), 5, Paint()..color = kInk);
        canvas.drawCircle(c + const Offset(20, -4), 5, Paint()..color = kInk);
        canvas.drawArc(
          Rect.fromCenter(
            center: c + const Offset(0, 16),
            width: 42,
            height: 24,
          ),
          0,
          math.pi,
          false,
          Paint()
            ..color = kInk
            ..strokeWidth = 4
            ..style = PaintingStyle.stroke,
        );
      case SketchKind.rocket:
        final body = Path()
          ..moveTo(c.dx, c.dy - size.height * .34)
          ..quadraticBezierTo(c.dx + 36, c.dy - 4, c.dx + 18, c.dy + 54)
          ..lineTo(c.dx - 18, c.dy + 54)
          ..quadraticBezierTo(
            c.dx - 36,
            c.dy - 4,
            c.dx,
            c.dy - size.height * .34,
          )
          ..close();
        canvas.drawPath(body, Paint()..color = const Color(0xFF82A8FF));
        canvas.drawCircle(
          c + const Offset(0, -22),
          13,
          Paint()..color = Colors.white,
        );
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - 18, c.dy + 42)
            ..lineTo(c.dx - 52, c.dy + 72)
            ..lineTo(c.dx - 8, c.dy + 60)
            ..close(),
          Paint()..color = const Color(0xFF8D8AF9),
        );
        canvas.drawPath(
          Path()
            ..moveTo(c.dx + 18, c.dy + 42)
            ..lineTo(c.dx + 52, c.dy + 72)
            ..lineTo(c.dx + 8, c.dy + 60)
            ..close(),
          Paint()..color = const Color(0xFF8D8AF9),
        );
    }
  }

  @override
  bool shouldRepaint(covariant SketchPainter oldDelegate) =>
      oldDelegate.kind != kind;
}
