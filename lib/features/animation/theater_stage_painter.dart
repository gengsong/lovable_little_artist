import 'dart:math' as math;

import 'package:flutter/material.dart';


import 'package:lovable_little_artist/features/animation/theater_models.dart';

class TheaterStagePainter extends CustomPainter {
  const TheaterStagePainter(this.background);

  final TheaterBackground background;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = switch (background) {
      TheaterBackground.forest => const [Color(0xFFBDE8C8), Color(0xFFFAE6A4)],
      TheaterBackground.sky => const [Color(0xFFBEE9FF), Color(0xFFFFF5CB)],
      TheaterBackground.ocean => const [Color(0xFF8BDBED), Color(0xFF266CB0)],
      TheaterBackground.space => const [Color(0xFF251A55), Color(0xFF090A28)],
      TheaterBackground.castle => const [Color(0xFFF4C9EE), Color(0xFFB9D9FF)],
    };
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(Offset.zero & size),
    );

    switch (background) {
      case TheaterBackground.forest:
        final ground = Paint()..color = const Color(0xFF6FBC75);
        canvas.drawRect(
          Rect.fromLTWH(0, size.height * .72, size.width, size.height * .28),
          ground,
        );
        for (var index = 0; index < 6; index++) {
          final x = size.width * (.08 + index * .18);
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(x, size.height * .58),
              width: 18,
              height: size.height * .30,
            ),
            Paint()..color = const Color(0xFF8B5D3B),
          );
          canvas.drawCircle(
            Offset(x, size.height * .36),
            size.height * .12,
            Paint()..color = const Color(0xFF3F9962),
          );
        }
      case TheaterBackground.sky:
        for (var index = 0; index < 5; index++) {
          final center = Offset(
            size.width * (.12 + index * .20),
            size.height * (.22 + (index.isEven ? .06 : .18)),
          );
          final cloud = Paint()..color = Colors.white.withValues(alpha: .82);
          canvas.drawCircle(center, 30, cloud);
          canvas.drawCircle(center + const Offset(32, 5), 24, cloud);
          canvas.drawCircle(center + const Offset(-30, 8), 21, cloud);
        }
      case TheaterBackground.ocean:
        final sand = Paint()..color = const Color(0xFFE9C981);
        canvas.drawRect(
          Rect.fromLTWH(0, size.height * .82, size.width, size.height * .18),
          sand,
        );
        final bubble = Paint()
          ..color = Colors.white.withValues(alpha: .42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3;
        for (var index = 0; index < 18; index++) {
          canvas.drawCircle(
            Offset(
              (index * 73.0) % math.max(1, size.width),
              (index * 47.0) % math.max(1, size.height * .75),
            ),
            4.0 + index % 9,
            bubble,
          );
        }
      case TheaterBackground.space:
        final star = Paint()..color = const Color(0xFFFFE47A);
        for (var index = 0; index < 45; index++) {
          canvas.drawCircle(
            Offset(
              (index * 83.0) % math.max(1, size.width),
              (index * 57.0) % math.max(1, size.height),
            ),
            1.5 + index % 3,
            star,
          );
        }
        canvas.drawCircle(
          Offset(size.width * .82, size.height * .20),
          size.height * .11,
          Paint()..color = const Color(0xFFB79AF2),
        );
      case TheaterBackground.castle:
        final castle = Paint()..color = const Color(0xFFFFF2D4);
        final base = Rect.fromLTWH(
          size.width * .18,
          size.height * .42,
          size.width * .64,
          size.height * .45,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(base, const Radius.circular(16)),
          castle,
        );
        for (final x in [.18, .68]) {
          canvas.drawRect(
            Rect.fromLTWH(
              size.width * x,
              size.height * .28,
              size.width * .14,
              size.height * .58,
            ),
            castle,
          );
        }
        canvas.drawCircle(
          Offset(size.width * .50, size.height * .76),
          size.height * .10,
          Paint()..color = const Color(0xFFC38AD0),
        );
    }
  }

  @override
  bool shouldRepaint(covariant TheaterStagePainter oldDelegate) =>
      oldDelegate.background != background;
}
