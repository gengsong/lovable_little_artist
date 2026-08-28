import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/data/models/drawing_stroke.dart';

class NativeCanvasPainter extends CustomPainter {
  NativeCanvasPainter({required this.strokes, this.guide, this.revision});

  final List<DrawingStroke> strokes;
  final CustomPainter? guide;
  final int? revision;

  @override
  void paint(Canvas canvas, Size size) {
    var paperColor = Colors.white;
    for (final stroke in strokes) {
      if (stroke.tool == DrawingTool.fill) paperColor = stroke.color;
    }
    canvas.drawRect(Offset.zero & size, Paint()..color = paperColor);
    _drawPaperTexture(canvas, size);
    guide?.paint(canvas, size);

    for (final layer in DrawingLayer.values) {
      final hasVisibleStroke = strokes.any(
        (stroke) =>
            stroke.points.isNotEmpty &&
            stroke.tool != DrawingTool.fill &&
            DrawingLayer.byId(stroke.layerId) == layer,
      );
      if (!hasVisibleStroke) continue;
      canvas.saveLayer(Offset.zero & size, Paint());
      for (final stroke in strokes) {
        if (stroke.points.isEmpty) continue;
        if (stroke.tool == DrawingTool.fill) continue;
        if (DrawingLayer.byId(stroke.layerId) != layer) continue;
        if (stroke.tool == DrawingTool.eraser) {
          final eraser = Paint()
            ..blendMode = BlendMode.clear
            ..strokeWidth = stroke.baseWidth
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke;
          _drawStroke(canvas, stroke, eraser, pressureAware: false);
          continue;
        }
        if (stroke.tool == DrawingTool.spray) {
          _drawSpray(canvas, stroke);
          continue;
        }
        if (stroke.tool == DrawingTool.pattern) {
          _drawPattern(canvas, stroke);
          continue;
        }
        if (stroke.tool == DrawingTool.stamp) {
          _drawStamp(canvas, stroke);
          continue;
        }
        if (stroke.tool == DrawingTool.sticker) {
          _drawSticker(canvas, stroke);
          continue;
        }
        if (stroke.tool == DrawingTool.crayon) {
          _drawCrayon(canvas, stroke);
          continue;
        }
        if (stroke.tool == DrawingTool.watercolor) {
          _drawWatercolor(canvas, stroke);
          continue;
        }
        if (stroke.tool == DrawingTool.pencil) {
          _drawPencil(canvas, stroke);
          continue;
        }
        final paint = Paint()
          ..color = stroke.color
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..style = PaintingStyle.stroke
          ..blendMode = BlendMode.srcOver;

        if (stroke.tool == DrawingTool.glow) {
          final glowPaint = Paint()
            ..color = stroke.color.withValues(alpha: .20)
            ..strokeWidth = stroke.baseWidth * 2.7
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
          _drawStroke(canvas, stroke, glowPaint, pressureAware: false);
        }

        paint
          ..strokeWidth = stroke.baseWidth
          ..color = stroke.tool == DrawingTool.marker
              ? stroke.color.withValues(alpha: .72)
              : stroke.color;
        _drawStroke(canvas, stroke, paint, pressureAware: true);
      }
      canvas.restore();
    }
  }

  void _drawCrayon(Canvas canvas, DrawingStroke stroke) {
    final base = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..color = stroke.color.withValues(alpha: .72)
      ..strokeWidth = stroke.baseWidth;
    _drawStroke(canvas, stroke, base, pressureAware: true);

    final grainPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (var pass = 0; pass < 3; pass++) {
      final shifted = DrawingStroke(
        tool: stroke.tool,
        color: stroke.color,
        baseWidth: math.max(1.2, stroke.baseWidth * (.28 + pass * .08)),
        points: [
          for (var i = 0; i < stroke.points.length; i++)
            DrawingPoint(
              stroke.points[i].offset +
                  _grainOffset(i + pass * 17, stroke.baseWidth * .32),
              stroke.points[i].pressure,
            ),
        ],
      );
      grainPaint
        ..color = stroke.color.withValues(alpha: pass == 0 ? .26 : .18)
        ..strokeWidth = shifted.baseWidth;
      _drawStroke(canvas, shifted, grainPaint, pressureAware: true);
    }

    final fleck = Paint()..color = Colors.white.withValues(alpha: .18);
    for (var i = 0; i < stroke.points.length; i += 3) {
      final point = stroke.points[i].offset;
      final seed = i * 92821 + point.dx.round() * 31 + point.dy.round();
      final random = math.Random(seed);
      canvas.drawCircle(
        point +
            Offset(random.nextDouble() - .5, random.nextDouble() - .5) *
                stroke.baseWidth,
        math.max(.7, stroke.baseWidth * .06),
        fleck,
      );
    }
  }

  void _drawWatercolor(Canvas canvas, DrawingStroke stroke) {
    final bloom = Paint()
      ..color = stroke.color.withValues(alpha: .18)
      ..strokeWidth = stroke.baseWidth * 2.35
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    _drawStroke(canvas, stroke, bloom, pressureAware: true);

    final wash = Paint()
      ..color = stroke.color.withValues(alpha: .38)
      ..strokeWidth = stroke.baseWidth * 1.16
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    _drawStroke(canvas, stroke, wash, pressureAware: true);

    final edge = Paint()
      ..color = stroke.color.withValues(alpha: .22)
      ..strokeWidth = math.max(1.0, stroke.baseWidth * .28)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    _drawStroke(canvas, stroke, edge, pressureAware: false);
  }

  void _drawPencil(Canvas canvas, DrawingStroke stroke) {
    final graphite = Paint()
      ..color = stroke.color.withValues(alpha: .68)
      ..strokeWidth = math.max(1.0, stroke.baseWidth * .42)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    _drawStroke(canvas, stroke, graphite, pressureAware: true);

    final scratch = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (var pass = 0; pass < 2; pass++) {
      final shifted = DrawingStroke(
        tool: stroke.tool,
        color: stroke.color,
        baseWidth: math.max(.8, stroke.baseWidth * .16),
        points: [
          for (var i = 0; i < stroke.points.length; i++)
            DrawingPoint(
              stroke.points[i].offset +
                  _grainOffset(i + pass * 29, stroke.baseWidth * .18),
              stroke.points[i].pressure,
            ),
        ],
      );
      scratch
        ..color = stroke.color.withValues(alpha: .24)
        ..strokeWidth = shifted.baseWidth;
      _drawStroke(canvas, shifted, scratch, pressureAware: true);
    }
  }

  Offset _grainOffset(int seed, double radius) {
    final angle = ((seed * 37) % 360) * math.pi / 180;
    final distance = radius * (.35 + ((seed * 19) % 100) / 100);
    return Offset(math.cos(angle), math.sin(angle)) * distance;
  }

  void _drawSpray(Canvas canvas, DrawingStroke stroke) {
    final paint = Paint()..color = stroke.color.withValues(alpha: .62);
    for (var pointIndex = 0; pointIndex < stroke.points.length; pointIndex++) {
      final point = stroke.points[pointIndex].offset;
      final seed =
          point.dx.round() * 73856093 ^
          point.dy.round() * 19349663 ^
          pointIndex * 83492791;
      final random = math.Random(seed);
      for (var dot = 0; dot < 11; dot++) {
        final angle = random.nextDouble() * math.pi * 2;
        final radius = random.nextDouble() * stroke.baseWidth * 1.7;
        canvas.drawCircle(
          point + Offset(math.cos(angle), math.sin(angle)) * radius,
          math.max(1.1, stroke.baseWidth * (.07 + random.nextDouble() * .07)),
          paint,
        );
      }
    }
  }

  void _drawPattern(Canvas canvas, DrawingStroke stroke) {
    final paint = Paint()
      ..color = stroke.color
      ..style = PaintingStyle.fill;
    final radius = math.max(3.0, stroke.baseWidth * .42);
    for (var i = 0; i < stroke.points.length; i += 3) {
      final center = stroke.points[i].offset;
      if (i.isEven) {
        canvas.drawCircle(center, radius, paint);
        canvas.drawCircle(
          center,
          radius * .42,
          Paint()..color = Colors.white.withValues(alpha: .75),
        );
      } else {
        final path = Path()
          ..moveTo(center.dx, center.dy - radius)
          ..lineTo(center.dx + radius, center.dy)
          ..lineTo(center.dx, center.dy + radius)
          ..lineTo(center.dx - radius, center.dy)
          ..close();
        canvas.drawPath(path, paint);
      }
    }
  }

  void _drawStamp(Canvas canvas, DrawingStroke stroke) {
    final center = stroke.points.first.offset;
    final radius = math.max(8.0, stroke.baseWidth * 1.25);
    final paint = Paint()..color = stroke.color;
    canvas.drawOval(
      Rect.fromCenter(
        center: center + Offset(0, radius * .35),
        width: radius * 1.45,
        height: radius * 1.2,
      ),
      paint,
    );
    for (final offset in const [
      Offset(-.62, -.55),
      Offset(-.20, -.82),
      Offset(.22, -.82),
      Offset(.64, -.55),
    ]) {
      canvas.drawCircle(center + offset * radius, radius * .27, paint);
    }
  }

  void _drawSticker(Canvas canvas, DrawingStroke stroke) {
    final center = stroke.points.first.offset;
    final outer = math.max(15.0, stroke.baseWidth * 2.1);
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : outer * .43;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final point = center + Offset(math.cos(angle), math.sin(angle)) * radius;
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = stroke.color);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: .9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(2, outer * .10),
    );
  }

  void _drawStroke(
    Canvas canvas,
    DrawingStroke stroke,
    Paint paint, {
    required bool pressureAware,
  }) {
    if (stroke.points.length == 1) {
      final point = stroke.points.first;
      canvas.drawCircle(
        point.offset,
        paint.strokeWidth * point.pressure / 2,
        paint..style = PaintingStyle.fill,
      );
      paint.style = PaintingStyle.stroke;
      return;
    }

    for (var i = 0; i < stroke.points.length - 1; i++) {
      final a = stroke.points[i];
      final b = stroke.points[i + 1];
      paint.strokeWidth = pressureAware
          ? stroke.baseWidth * ((a.pressure + b.pressure) / 2)
          : stroke.baseWidth;
      canvas.drawLine(a.offset, b.offset, paint);
    }
  }

  void _drawPaperTexture(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFF7EB)
      ..strokeWidth = 1;
    for (var y = 32.0; y < size.height; y += 42) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant NativeCanvasPainter oldDelegate) {
    if (revision == null || oldDelegate.revision == null) return true;
    return revision != oldDelegate.revision || guide != oldDelegate.guide;
  }
}
