import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';


import 'package:lovable_little_artist/features/challenge/challenge_data.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';

class ChallengeGuidePainter extends CustomPainter {
  const ChallengeGuidePainter(this.kind);

  final ChallengeGuideKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 600, size.height / 420);
    final solid = Paint()
      ..color = const Color(0xFF947A68).withValues(alpha: .34)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = const Color(0xFFDCCDBF).withValues(alpha: .28)
      ..style = PaintingStyle.fill;
    final dashed = Paint()
      ..color = kOrange.withValues(alpha: .58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Path oval(Rect rect) => Path()..addOval(rect);
    Path roundRect(Rect rect, double radius) =>
        Path()
          ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));

    switch (kind) {
      case ChallengeGuideKind.balloonRescue:
        canvas.drawOval(const Rect.fromLTWH(80, 235, 118, 122), fill);
        canvas.drawOval(const Rect.fromLTWH(102, 172, 78, 72), solid);
        canvas.drawLine(const Offset(118, 182), const Offset(105, 145), solid);
        canvas.drawLine(const Offset(160, 182), const Offset(175, 145), solid);
        drawChallengeDashedPath(
          canvas,
          oval(const Rect.fromLTWH(420, 60, 105, 128)),
          dashed,
        );
        drawChallengeDashedPath(
          canvas,
          Path()
            ..moveTo(472, 188)
            ..quadraticBezierTo(420, 245, 470, 310),
          dashed,
        );
      case ChallengeGuideKind.dinosaurEgg:
        drawChallengeDashedPath(
          canvas,
          oval(const Rect.fromLTWH(190, 62, 220, 292)),
          dashed,
        );
        canvas.drawPath(
          Path()
            ..moveTo(265, 202)
            ..lineTo(300, 176)
            ..lineTo(326, 215)
            ..lineTo(358, 188),
          solid,
        );
      case ChallengeGuideKind.magicTail:
        canvas.drawOval(const Rect.fromLTWH(205, 175, 210, 125), fill);
        canvas.drawOval(const Rect.fromLTWH(130, 152, 105, 100), solid);
        canvas.drawLine(const Offset(245, 290), const Offset(235, 350), solid);
        canvas.drawLine(const Offset(365, 290), const Offset(375, 350), solid);
        canvas.drawCircle(const Offset(165, 185), 5, solid);
        drawChallengeDashedPath(
          canvas,
          Path()
            ..moveTo(414, 215)
            ..cubicTo(495, 155, 540, 210, 505, 285),
          dashed,
        );
      case ChallengeGuideKind.threeCircles:
        for (final rect in const [
          Rect.fromLTWH(65, 145, 135, 135),
          Rect.fromLTWH(233, 85, 135, 135),
          Rect.fromLTWH(400, 165, 135, 135),
        ]) {
          drawChallengeDashedPath(canvas, oval(rect), dashed);
        }
      case ChallengeGuideKind.penguinRide:
        canvas.drawOval(const Rect.fromLTWH(82, 145, 120, 178), fill);
        canvas.drawOval(const Rect.fromLTWH(104, 120, 78, 82), solid);
        canvas.drawLine(const Offset(96, 326), const Offset(186, 326), solid);
        canvas.drawPath(
          Path()
            ..moveTo(245, 340)
            ..quadraticBezierTo(390, 300, 560, 340),
          solid,
        );
        drawChallengeDashedPath(
          canvas,
          roundRect(const Rect.fromLTWH(240, 155, 260, 150), 36),
          dashed,
        );
      case ChallengeGuideKind.cloudFriend:
        final cloud = Path()
          ..moveTo(145, 265)
          ..cubicTo(90, 255, 100, 190, 158, 190)
          ..cubicTo(168, 120, 268, 112, 298, 174)
          ..cubicTo(350, 132, 430, 170, 420, 226)
          ..cubicTo(490, 238, 475, 305, 405, 305)
          ..lineTo(160, 305)
          ..close();
        drawChallengeDashedPath(canvas, cloud, dashed);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(272, 216, 58, 88),
            const Radius.circular(25),
          ),
          solid,
        );
      case ChallengeGuideKind.halfButterfly:
        canvas.drawOval(const Rect.fromLTWH(286, 118, 28, 190), solid);
        canvas.drawLine(const Offset(295, 122), const Offset(270, 85), solid);
        canvas.drawLine(const Offset(305, 122), const Offset(330, 85), solid);
        final wing = Path()
          ..moveTo(288, 145)
          ..cubicTo(188, 70, 100, 130, 152, 220)
          ..cubicTo(102, 300, 215, 352, 288, 277)
          ..close();
        drawChallengeDashedPath(canvas, wing, dashed);
      case ChallengeGuideKind.funnyMonster:
        final monster = Path()
          ..moveTo(165, 285)
          ..cubicTo(135, 135, 220, 72, 302, 118)
          ..cubicTo(390, 65, 478, 150, 435, 286)
          ..close();
        canvas.drawPath(monster, fill);
        canvas.drawPath(monster, solid);
        canvas.drawCircle(const Offset(248, 190), 12, solid);
        canvas.drawCircle(const Offset(352, 190), 12, solid);
        drawChallengeDashedPath(
          canvas,
          Path()
            ..moveTo(210, 286)
            ..lineTo(195, 352)
            ..moveTo(300, 286)
            ..lineTo(300, 352)
            ..moveTo(390, 286)
            ..lineTo(408, 352),
          dashed,
        );
      case ChallengeGuideKind.oceanWindow:
        canvas.drawCircle(const Offset(300, 210), 165, solid);
        canvas.drawCircle(const Offset(300, 210), 145, solid);
        for (var angle = 0.0; angle < math.pi * 2; angle += math.pi / 4) {
          final center = Offset(
            300 + math.cos(angle) * 155,
            210 + math.sin(angle) * 155,
          );
          canvas.drawCircle(center, 7, solid);
        }
        drawChallengeDashedPath(
          canvas,
          Path()
            ..moveTo(170, 265)
            ..quadraticBezierTo(300, 225, 430, 270),
          dashed,
        );
      case ChallengeGuideKind.moonHome:
        canvas.drawArc(
          const Rect.fromLTWH(55, 55, 205, 205),
          -.8,
          math.pi * 1.55,
          false,
          solid,
        );
        drawChallengeDashedPath(
          canvas,
          roundRect(const Rect.fromLTWH(300, 175, 205, 150), 25),
          dashed,
        );
        canvas.drawLine(const Offset(80, 350), const Offset(530, 350), solid);
      case ChallengeGuideKind.robotFriend:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(90, 110, 135, 105),
            const Radius.circular(18),
          ),
          solid,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(75, 220, 165, 125),
            const Radius.circular(22),
          ),
          fill,
        );
        canvas.drawCircle(const Offset(130, 158), 8, solid);
        canvas.drawCircle(const Offset(185, 158), 8, solid);
        drawChallengeDashedPath(
          canvas,
          oval(const Rect.fromLTWH(345, 135, 150, 185)),
          dashed,
        );
      case ChallengeGuideKind.secretTree:
        canvas.drawPath(
          Path()
            ..moveTo(235, 360)
            ..lineTo(255, 205)
            ..lineTo(345, 205)
            ..lineTo(370, 360),
          solid,
        );
        canvas.drawCircle(const Offset(300, 150), 118, fill);
        drawChallengeDashedPath(
          canvas,
          roundRect(const Rect.fromLTWH(270, 245, 64, 105), 28),
          dashed,
        );
      case ChallengeGuideKind.spacePet:
        canvas.drawCircle(const Offset(160, 165), 75, fill);
        canvas.drawOval(const Rect.fromLTWH(65, 145, 190, 45), solid);
        for (final star in const [
          Offset(340, 80),
          Offset(480, 120),
          Offset(420, 320),
          Offset(255, 335),
        ]) {
          canvas.drawCircle(star, 5, solid);
        }
        drawChallengeDashedPath(
          canvas,
          oval(const Rect.fromLTWH(310, 145, 150, 145)),
          dashed,
        );
      case ChallengeGuideKind.rainyDay:
        final cloud = Path()
          ..moveTo(165, 135)
          ..cubicTo(155, 70, 245, 55, 275, 108)
          ..cubicTo(340, 72, 420, 112, 400, 170)
          ..lineTo(190, 170)
          ..close();
        canvas.drawPath(cloud, fill);
        canvas.drawPath(cloud, solid);
        for (final x in const [205.0, 275.0, 345.0, 415.0]) {
          drawChallengeDashedPath(
            canvas,
            Path()
              ..moveTo(x, 205)
              ..quadraticBezierTo(x - 18, 245, x, 270),
            dashed,
          );
        }
        canvas.drawOval(const Rect.fromLTWH(150, 298, 300, 42), solid);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ChallengeGuidePainter oldDelegate) =>
      oldDelegate.kind != kind;
}

void drawChallengeDashedPath(Canvas canvas, Path path, Paint paint) {
  for (final metric in path.computeMetrics()) {
    var distance = 0.0;
    const dash = 12.0;
    const gap = 9.0;
    while (distance < metric.length) {
      canvas.drawPath(
        metric.extractPath(distance, math.min(distance + dash, metric.length)),
        paint,
      );
      distance += dash + gap;
    }
  }
}
