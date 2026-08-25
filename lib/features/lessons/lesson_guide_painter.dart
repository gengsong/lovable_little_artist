import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';


import 'package:lovable_little_artist/features/lessons/lesson_data.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';

class LessonGuidePainter extends CustomPainter {
  LessonGuidePainter({
    required this.art,
    required this.visibleSteps,
    required this.accent,
    this.preview = false,
    this.animationProgress = 1,
  });

  final LessonArt art;
  final int visibleSteps;
  final Color accent;
  final bool preview;
  final double animationProgress;

  Paint _linePaint(int stage, double scale) {
    final isCurrent = stage == visibleSteps - 1;
    final currentProgress = preview || !isCurrent ? 1.0 : animationProgress;
    final currentAlpha = .25 + .75 * currentProgress;
    return Paint()
      ..color = preview
          ? kInk.withValues(alpha: .78)
          : (isCurrent
                ? kOrange.withValues(alpha: .58 * currentAlpha)
                : kBrown.withValues(alpha: .24))
      ..strokeWidth =
          (preview ? 4 : 5) *
          scale *
          (isCurrent ? .86 + .14 * currentProgress : 1)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
  }

  Paint _dotPaint(int stage) => Paint()
    ..color = preview
        ? kInk.withValues(alpha: .82)
        : (stage == visibleSteps - 1
              ? kOrange.withValues(alpha: .62 * (.25 + .75 * animationProgress))
              : kBrown.withValues(alpha: .28));

  void _strokePath(Canvas canvas, Path path, Paint paint, double scale) {
    if (preview) {
      canvas.drawPath(path, paint);
      return;
    }
    final dashed = Path();
    final dashLength = 12 * scale;
    final gapLength = 10 * scale;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dashLength, metric.length);
        dashed.addPath(metric.extractPath(distance, end), Offset.zero);
        distance = end + gapLength;
      }
    }
    canvas.drawPath(dashed, paint);
  }

  void _strokeCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
    double scale,
  ) => _strokePath(
    canvas,
    Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    paint,
    scale,
  );

  void _strokeOval(Canvas canvas, Rect rect, Paint paint, double scale) =>
      _strokePath(canvas, Path()..addOval(rect), paint, scale);

  void _strokeRRect(Canvas canvas, RRect rect, Paint paint, double scale) =>
      _strokePath(canvas, Path()..addRRect(rect), paint, scale);

  void _strokeArc(
    Canvas canvas,
    Rect rect,
    double startAngle,
    double sweepAngle,
    Paint paint,
    double scale,
  ) => _strokePath(
    canvas,
    Path()..addArc(rect, startAngle, sweepAngle),
    paint,
    scale,
  );

  void _strokeLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
    double scale,
  ) => _strokePath(
    canvas,
    Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy),
    paint,
    scale,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final unit = math.min(size.width, size.height);
    final scale = unit / 300;
    final center = Offset(size.width / 2, size.height / 2 + 7 * scale);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    switch (art) {
      case LessonArt.cat:
        _paintCat(canvas, scale);
      case LessonArt.dinosaur:
        _paintDinosaur(canvas, scale);
      case LessonArt.car:
        _paintCar(canvas, scale);
      case LessonArt.lantern:
        _paintLantern(canvas, scale);
    }
    canvas.restore();
  }

  void _paintCat(Canvas canvas, double s) {
    if (visibleSteps >= 1) {
      _strokeCircle(canvas, Offset(0, 4 * s), 72 * s, _linePaint(0, s), s);
    }
    if (visibleSteps >= 2) {
      final leftEar = Path()
        ..moveTo(-58 * s, -39 * s)
        ..lineTo(-47 * s, -102 * s)
        ..lineTo(-12 * s, -62 * s);
      final rightEar = Path()
        ..moveTo(58 * s, -39 * s)
        ..lineTo(47 * s, -102 * s)
        ..lineTo(12 * s, -62 * s);
      _strokePath(canvas, leftEar, _linePaint(1, s), s);
      _strokePath(canvas, rightEar, _linePaint(1, s), s);
    }
    if (visibleSteps >= 3) {
      final paint = _linePaint(2, s);
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(-27 * s, -3 * s),
          width: 25 * s,
          height: 18 * s,
        ),
        .12,
        math.pi * .78,
        paint,
        s,
      );
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(27 * s, -3 * s),
          width: 25 * s,
          height: 18 * s,
        ),
        .12,
        math.pi * .78,
        paint,
        s,
      );
      canvas.drawCircle(Offset(0, 18 * s), 5 * s, _dotPaint(2));
    }
    if (visibleSteps >= 4) {
      final paint = _linePaint(3, s);
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(-8 * s, 28 * s),
          width: 18 * s,
          height: 14 * s,
        ),
        0,
        math.pi,
        paint,
        s,
      );
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(8 * s, 28 * s),
          width: 18 * s,
          height: 14 * s,
        ),
        0,
        math.pi,
        paint,
        s,
      );
      for (final y in [19.0, 31.0, 43.0]) {
        _strokeLine(
          canvas,
          Offset(-18 * s, y * s),
          Offset(-84 * s, (y - 8) * s),
          paint,
          s,
        );
        _strokeLine(
          canvas,
          Offset(18 * s, y * s),
          Offset(84 * s, (y - 8) * s),
          paint,
          s,
        );
      }
    }
  }

  void _paintDinosaur(Canvas canvas, double s) {
    if (visibleSteps >= 1) {
      _strokeOval(
        canvas,
        Rect.fromCenter(
          center: Offset(-15 * s, 18 * s),
          width: 142 * s,
          height: 92 * s,
        ),
        _linePaint(0, s),
        s,
      );
    }
    if (visibleSteps >= 2) {
      final neck = Path()
        ..moveTo(36 * s, -5 * s)
        ..quadraticBezierTo(63 * s, -29 * s, 63 * s, -66 * s);
      _strokePath(canvas, neck, _linePaint(1, s), s);
      _strokeCircle(
        canvas,
        Offset(68 * s, -77 * s),
        31 * s,
        _linePaint(1, s),
        s,
      );
    }
    if (visibleSteps >= 3) {
      final paint = _linePaint(2, s);
      _strokeLine(
        canvas,
        Offset(-58 * s, 48 * s),
        Offset(-64 * s, 91 * s),
        paint,
        s,
      );
      _strokeLine(
        canvas,
        Offset(5 * s, 57 * s),
        Offset(10 * s, 91 * s),
        paint,
        s,
      );
      final tail = Path()
        ..moveTo(-82 * s, 4 * s)
        ..quadraticBezierTo(-122 * s, -3 * s, -130 * s, -38 * s);
      _strokePath(canvas, tail, paint, s);
    }
    if (visibleSteps >= 4) {
      final paint = _linePaint(3, s);
      for (var i = 0; i < 4; i++) {
        final x = (-58 + i * 30) * s;
        final spike = Path()
          ..moveTo(x, -25 * s)
          ..lineTo(x + 13 * s, -54 * s)
          ..lineTo(x + 24 * s, -24 * s);
        _strokePath(canvas, spike, paint, s);
      }
      canvas.drawCircle(Offset(78 * s, -83 * s), 4 * s, _dotPaint(3));
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(76 * s, -66 * s),
          width: 22 * s,
          height: 13 * s,
        ),
        0,
        math.pi,
        paint,
        s,
      );
    }
  }

  void _paintCar(Canvas canvas, double s) {
    if (visibleSteps >= 1) {
      _strokeRRect(
        canvas,
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, 18 * s),
            width: 188 * s,
            height: 66 * s,
          ),
          Radius.circular(17 * s),
        ),
        _linePaint(0, s),
        s,
      );
    }
    if (visibleSteps >= 2) {
      final roof = Path()
        ..moveTo(-58 * s, -15 * s)
        ..lineTo(-30 * s, -61 * s)
        ..lineTo(43 * s, -61 * s)
        ..lineTo(72 * s, -15 * s);
      _strokePath(canvas, roof, _linePaint(1, s), s);
    }
    if (visibleSteps >= 3) {
      final paint = _linePaint(2, s);
      _strokeCircle(canvas, Offset(-56 * s, 55 * s), 24 * s, paint, s);
      _strokeCircle(canvas, Offset(57 * s, 55 * s), 24 * s, paint, s);
      canvas.drawCircle(Offset(-56 * s, 55 * s), 7 * s, _dotPaint(2));
      canvas.drawCircle(Offset(57 * s, 55 * s), 7 * s, _dotPaint(2));
    }
    if (visibleSteps >= 4) {
      final paint = _linePaint(3, s);
      _strokeLine(
        canvas,
        Offset(3 * s, -57 * s),
        Offset(3 * s, -16 * s),
        paint,
        s,
      );
      _strokeLine(
        canvas,
        Offset(-28 * s, -55 * s),
        Offset(-49 * s, -17 * s),
        paint,
        s,
      );
      canvas.drawCircle(Offset(80 * s, 15 * s), 8 * s, _dotPaint(3));
      _strokeLine(
        canvas,
        Offset(-88 * s, 12 * s),
        Offset(-70 * s, 12 * s),
        paint,
        s,
      );
    }
  }

  void _paintLantern(Canvas canvas, double s) {
    if (visibleSteps >= 1) {
      _strokeOval(
        canvas,
        Rect.fromCenter(
          center: Offset(0, -8 * s),
          width: 126 * s,
          height: 150 * s,
        ),
        _linePaint(0, s),
        s,
      );
    }
    if (visibleSteps >= 2) {
      final paint = _linePaint(1, s);
      _strokeRRect(
        canvas,
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -87 * s),
            width: 72 * s,
            height: 18 * s,
          ),
          Radius.circular(5 * s),
        ),
        paint,
        s,
      );
      _strokeRRect(
        canvas,
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, 71 * s),
            width: 72 * s,
            height: 18 * s,
          ),
          Radius.circular(5 * s),
        ),
        paint,
        s,
      );
    }
    if (visibleSteps >= 3) {
      final paint = _linePaint(2, s);
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(0, -106 * s),
          width: 70 * s,
          height: 58 * s,
        ),
        math.pi,
        math.pi,
        paint,
        s,
      );
      _strokeLine(canvas, Offset(0, 81 * s), Offset(0, 123 * s), paint, s);
      for (final x in [-18.0, 0.0, 18.0]) {
        _strokeLine(
          canvas,
          Offset(x * s, 123 * s),
          Offset(x * s, 148 * s),
          paint,
          s,
        );
      }
    }
    if (visibleSteps >= 4) {
      final paint = _linePaint(3, s);
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(0, -8 * s),
          width: 72 * s,
          height: 148 * s,
        ),
        -math.pi / 2,
        math.pi,
        paint,
        s,
      );
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(0, -8 * s),
          width: 72 * s,
          height: 148 * s,
        ),
        math.pi / 2,
        math.pi,
        paint,
        s,
      );
      for (final offset in [
        const Offset(-90, -58),
        const Offset(92, -30),
        const Offset(-86, 36),
      ]) {
        canvas.drawCircle(offset * s, 5 * s, _dotPaint(3));
      }
    }
  }

  @override
  bool shouldRepaint(covariant LessonGuidePainter oldDelegate) {
    return oldDelegate.art != art ||
        oldDelegate.visibleSteps != visibleSteps ||
        oldDelegate.accent != accent ||
        oldDelegate.preview != preview ||
        oldDelegate.animationProgress != animationProgress;
  }
}
