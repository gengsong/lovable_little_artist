import 'dart:math' as math;

import 'package:flutter/material.dart';


import 'package:lovable_little_artist/features/coloring/coloring_data.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';

class ColoringPainter extends CustomPainter {
  const ColoringPainter({required this.template, required this.fills});

  final ColoringTemplate template;
  final Map<int, Color> fills;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = coloringPaperColor);
    canvas.save();
    canvas.scale(size.width / 600, size.height / 440);
    final regions = coloringRegions(template);
    for (var index = 0; index < regions.length; index++) {
      final region = regions[index];
      canvas.drawPath(
        region.path,
        // Keep a fresh coloring sheet white. A region only gains color after
        // the child deliberately chooses a color and taps it.
        Paint()..color = fills[index] ?? coloringPaperColor,
      );
      canvas.drawPath(
        region.path,
        Paint()
          ..color = kInk
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round,
      );
    }
    final detail = Paint()
      ..color = kInk
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    switch (template) {
      case ColoringTemplate.butterfly:
        canvas.drawArc(
          const Rect.fromLTRB(265, 78, 300, 145),
          math.pi,
          math.pi,
          false,
          detail,
        );
        canvas.drawArc(
          const Rect.fromLTRB(300, 78, 335, 145),
          math.pi,
          math.pi,
          false,
          detail,
        );
      case ColoringTemplate.rabbit:
        canvas.drawCircle(const Offset(257, 183), 7, Paint()..color = kInk);
        canvas.drawCircle(const Offset(343, 183), 7, Paint()..color = kInk);
        canvas.drawPath(
          Path()
            ..moveTo(290, 215)
            ..lineTo(310, 215)
            ..lineTo(300, 229)
            ..close(),
          Paint()..color = kOrange,
        );
        canvas.drawArc(
          const Rect.fromLTRB(270, 218, 300, 250),
          0,
          math.pi,
          false,
          detail,
        );
        canvas.drawArc(
          const Rect.fromLTRB(300, 218, 330, 250),
          0,
          math.pi,
          false,
          detail,
        );
      case ColoringTemplate.pony:
        canvas.drawCircle(const Offset(138, 143), 7, Paint()..color = kInk);
        canvas.drawCircle(const Offset(90, 202), 5, Paint()..color = kInk);
        canvas.drawArc(
          const Rect.fromLTRB(102, 188, 160, 230),
          .2,
          1.2,
          false,
          detail,
        );
        canvas.drawLine(const Offset(195, 395), const Offset(232, 395), detail);
        canvas.drawLine(const Offset(370, 395), const Offset(410, 395), detail);
      case ColoringTemplate.penguin:
        canvas.drawCircle(const Offset(250, 132), 6, Paint()..color = kInk);
        canvas.drawCircle(const Offset(350, 132), 6, Paint()..color = kInk);
        canvas.drawArc(
          const Rect.fromLTRB(270, 205, 330, 252),
          0,
          math.pi,
          false,
          detail,
        );
      case ColoringTemplate.fish:
        canvas.drawCircle(const Offset(187, 201), 7, Paint()..color = kInk);
        canvas.drawArc(
          const Rect.fromLTRB(120, 220, 185, 275),
          -.8,
          1.55,
          false,
          detail,
        );
      case ColoringTemplate.flower:
        canvas.drawCircle(const Offset(275, 190), 7, Paint()..color = kInk);
        canvas.drawCircle(const Offset(325, 190), 7, Paint()..color = kInk);
        canvas.drawArc(
          const Rect.fromLTRB(274, 198, 326, 238),
          0,
          math.pi,
          false,
          detail,
        );
      case ColoringTemplate.rocket:
        canvas.drawCircle(
          const Offset(300, 183),
          18,
          Paint()..color = Colors.white.withValues(alpha: .55),
        );
      case ColoringTemplate.kitten:
        canvas.drawCircle(const Offset(250, 175), 7, Paint()..color = kInk);
        canvas.drawCircle(const Offset(350, 175), 7, Paint()..color = kInk);
        canvas.drawPath(
          Path()
            ..moveTo(290, 215)
            ..lineTo(310, 215)
            ..lineTo(300, 230)
            ..close(),
          Paint()..color = kOrange,
        );
        canvas.drawArc(
          const Rect.fromLTRB(266, 220, 300, 252),
          0,
          math.pi,
          false,
          detail,
        );
        canvas.drawArc(
          const Rect.fromLTRB(300, 220, 334, 252),
          0,
          math.pi,
          false,
          detail,
        );
        for (final y in [215.0, 230.0]) {
          canvas.drawLine(Offset(230, y), Offset(275, y + 5), detail);
          canvas.drawLine(Offset(370, y), Offset(325, y + 5), detail);
        }
      case ColoringTemplate.puppy:
        canvas.drawCircle(const Offset(255, 172), 7, Paint()..color = kInk);
        canvas.drawCircle(const Offset(345, 172), 7, Paint()..color = kInk);
        canvas.drawOval(
          const Rect.fromLTRB(280, 210, 320, 238),
          Paint()..color = kInk,
        );
        canvas.drawArc(
          const Rect.fromLTRB(267, 225, 333, 274),
          0,
          math.pi,
          false,
          detail,
        );
      case ColoringTemplate.dinosaur:
        canvas.drawCircle(const Offset(460, 145), 7, Paint()..color = kInk);
        canvas.drawArc(
          const Rect.fromLTRB(440, 160, 500, 205),
          0,
          math.pi,
          false,
          detail,
        );
        canvas.drawCircle(const Offset(210, 220), 6, Paint()..color = kInk);
        canvas.drawCircle(const Offset(275, 250), 6, Paint()..color = kInk);
        canvas.drawCircle(const Offset(340, 215), 6, Paint()..color = kInk);
      case ColoringTemplate.turtle:
        canvas.drawCircle(const Offset(500, 215), 7, Paint()..color = kInk);
        canvas.drawArc(
          const Rect.fromLTRB(468, 220, 525, 260),
          0,
          math.pi,
          false,
          detail,
        );
        canvas.drawLine(const Offset(282, 95), const Offset(285, 335), detail);
        canvas.drawLine(const Offset(145, 215), const Offset(435, 215), detail);
      case ColoringTemplate.owl:
        canvas.drawCircle(const Offset(250, 163), 13, Paint()..color = kInk);
        canvas.drawCircle(const Offset(350, 163), 13, Paint()..color = kInk);
        canvas.drawArc(
          const Rect.fromLTRB(260, 265, 340, 325),
          0,
          math.pi,
          false,
          detail,
        );
        canvas.drawLine(const Offset(255, 300), const Offset(280, 330), detail);
        canvas.drawLine(const Offset(300, 300), const Offset(300, 340), detail);
        canvas.drawLine(const Offset(345, 300), const Offset(320, 330), detail);
      case ColoringTemplate.whale:
        canvas.drawCircle(const Offset(165, 205), 8, Paint()..color = kInk);
        canvas.drawArc(
          const Rect.fromLTRB(105, 220, 205, 290),
          -.2,
          1.35,
          false,
          detail,
        );
        canvas.drawArc(
          const Rect.fromLTRB(185, 55, 270, 165),
          math.pi * .85,
          math.pi * .45,
          false,
          detail,
        );
        canvas.drawArc(
          const Rect.fromLTRB(245, 55, 330, 165),
          math.pi * .7,
          math.pi * .45,
          false,
          detail,
        );
      case ColoringTemplate.ladybug:
        canvas.drawLine(const Offset(300, 105), const Offset(300, 390), detail);
        canvas.drawLine(const Offset(250, 55), const Offset(215, 18), detail);
        canvas.drawLine(const Offset(350, 55), const Offset(385, 18), detail);
        canvas.drawCircle(const Offset(215, 18), 7, Paint()..color = kInk);
        canvas.drawCircle(const Offset(385, 18), 7, Paint()..color = kInk);
        canvas.drawCircle(const Offset(265, 105), 6, Paint()..color = kInk);
        canvas.drawCircle(const Offset(335, 105), 6, Paint()..color = kInk);
      case ColoringTemplate.snail:
        canvas.drawLine(const Offset(445, 200), const Offset(445, 155), detail);
        canvas.drawLine(const Offset(515, 200), const Offset(520, 155), detail);
        canvas.drawCircle(const Offset(445, 158), 5, Paint()..color = kInk);
        canvas.drawCircle(const Offset(520, 158), 5, Paint()..color = kInk);
        canvas.drawArc(
          const Rect.fromLTRB(445, 225, 515, 275),
          0,
          math.pi,
          false,
          detail,
        );
        canvas.drawArc(
          const Rect.fromLTRB(140, 110, 320, 295),
          -.2,
          math.pi * 1.65,
          false,
          detail,
        );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ColoringPainter oldDelegate) =>
      oldDelegate.template != template || oldDelegate.fills != fills;
}
