
import 'package:flutter/material.dart';



enum ColoringTemplate {
  butterfly,
  rabbit,
  pony,
  penguin,
  fish,
  flower,
  rocket,
  kitten,
  puppy,
  dinosaur,
  turtle,
  owl,
  whale,
  ladybug,
  snail,
}

const coloringPaperColor = Colors.white;

extension ColoringTemplateInfo on ColoringTemplate {
  String get title => switch (this) {
    ColoringTemplate.butterfly => '彩虹蝴蝶',
    ColoringTemplate.rabbit => '软萌小兔',
    ColoringTemplate.pony => '草原小马',
    ColoringTemplate.penguin => '圆滚企鹅',
    ColoringTemplate.fish => '海底小鱼',
    ColoringTemplate.flower => '微笑花朵',
    ColoringTemplate.rocket => '太空火箭',
    ColoringTemplate.kitten => '甜甜小猫',
    ColoringTemplate.puppy => '快乐小狗',
    ColoringTemplate.dinosaur => '萌萌小恐龙',
    ColoringTemplate.turtle => '慢慢小乌龟',
    ColoringTemplate.owl => '智慧猫头鹰',
    ColoringTemplate.whale => '喷水小鲸鱼',
    ColoringTemplate.ladybug => '幸运小瓢虫',
    ColoringTemplate.snail => '散步小蜗牛',
  };

  String get emoji => switch (this) {
    ColoringTemplate.butterfly => '🦋',
    ColoringTemplate.rabbit => '🐰',
    ColoringTemplate.pony => '🐴',
    ColoringTemplate.penguin => '🐧',
    ColoringTemplate.fish => '🐠',
    ColoringTemplate.flower => '🌼',
    ColoringTemplate.rocket => '🚀',
    ColoringTemplate.kitten => '🐱',
    ColoringTemplate.puppy => '🐶',
    ColoringTemplate.dinosaur => '🦕',
    ColoringTemplate.turtle => '🐢',
    ColoringTemplate.owl => '🦉',
    ColoringTemplate.whale => '🐳',
    ColoringTemplate.ladybug => '🐞',
    ColoringTemplate.snail => '🐌',
  };
}

class ColoringRegion {
  const ColoringRegion(this.path, this.baseColor);

  final Path path;
  final Color baseColor;
}

List<ColoringRegion> coloringRegions(ColoringTemplate template) {
  Path oval(double left, double top, double right, double bottom) =>
      Path()..addOval(Rect.fromLTRB(left, top, right, bottom));

  switch (template) {
    case ColoringTemplate.butterfly:
      return [
        ColoringRegion(
          Path()
            ..moveTo(288, 210)
            ..cubicTo(235, 66, 70, 58, 85, 190)
            ..cubicTo(92, 257, 184, 269, 288, 240)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        ColoringRegion(
          Path()
            ..moveTo(312, 210)
            ..cubicTo(365, 66, 530, 58, 515, 190)
            ..cubicTo(508, 257, 416, 269, 312, 240)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        ColoringRegion(
          Path()
            ..moveTo(286, 238)
            ..cubicTo(170, 232, 88, 286, 118, 360)
            ..cubicTo(149, 410, 246, 350, 292, 270)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        ColoringRegion(
          Path()
            ..moveTo(314, 238)
            ..cubicTo(430, 232, 512, 286, 482, 360)
            ..cubicTo(451, 410, 354, 350, 308, 270)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        ColoringRegion(oval(275, 126, 325, 350), const Color(0xFFFFA45B)),
        ColoringRegion(oval(155, 135, 215, 195), Colors.white),
        ColoringRegion(oval(385, 135, 445, 195), Colors.white),
      ];
    case ColoringTemplate.rabbit:
      return [
        ColoringRegion(oval(210, 190, 390, 425), const Color(0xFFD8EEFF)),
        ColoringRegion(oval(190, 90, 410, 305), const Color(0xFFFFF4EA)),
        ColoringRegion(oval(215, 15, 285, 165), const Color(0xFFFFD8D0)),
        ColoringRegion(oval(315, 15, 385, 165), const Color(0xFFFFD8D0)),
        ColoringRegion(oval(245, 235, 355, 390), const Color(0xFFFFF9F0)),
        ColoringRegion(oval(175, 345, 275, 425), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(325, 345, 425, 425), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(216, 210, 260, 250), const Color(0xFFFFB6B1)),
        ColoringRegion(oval(340, 210, 384, 250), const Color(0xFFFFB6B1)),
      ];
    case ColoringTemplate.pony:
      return [
        ColoringRegion(oval(150, 150, 445, 335), const Color(0xFFFFE2B8)),
        ColoringRegion(oval(72, 92, 245, 250), const Color(0xFFFFE2B8)),
        ColoringRegion(oval(52, 165, 175, 245), const Color(0xFFFFD8D0)),
        ColoringRegion(
          Path()
            ..moveTo(116, 105)
            ..cubicTo(155, 35, 245, 65, 252, 177)
            ..cubicTo(215, 135, 184, 130, 142, 154)
            ..close(),
          const Color(0xFFFF9D77),
        ),
        ColoringRegion(
          Path()
            ..moveTo(425, 185)
            ..cubicTo(540, 130, 558, 225, 472, 276)
            ..cubicTo(530, 265, 548, 310, 463, 323)
            ..close(),
          const Color(0xFFFF9D77),
        ),
        ColoringRegion(
          Path()
            ..moveTo(190, 305)
            ..lineTo(245, 305)
            ..lineTo(235, 425)
            ..lineTo(180, 425)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        ColoringRegion(
          Path()
            ..moveTo(350, 305)
            ..lineTo(405, 305)
            ..lineTo(420, 425)
            ..lineTo(365, 425)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        ColoringRegion(
          Path()
            ..moveTo(155, 102)
            ..lineTo(170, 36)
            ..lineTo(212, 105)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        ColoringRegion(oval(245, 178, 365, 275), const Color(0xFFD2F2DC)),
      ];
    case ColoringTemplate.penguin:
      return [
        ColoringRegion(oval(185, 35, 415, 415), const Color(0xFF7E89A6)),
        ColoringRegion(
          Path()
            ..moveTo(205, 155)
            ..cubicTo(115, 210, 120, 345, 220, 325)
            ..close(),
          const Color(0xFF8C9ABA),
        ),
        ColoringRegion(
          Path()
            ..moveTo(395, 155)
            ..cubicTo(485, 210, 480, 345, 380, 325)
            ..close(),
          const Color(0xFF8C9ABA),
        ),
        ColoringRegion(oval(225, 145, 375, 395), const Color(0xFFFFF7E9)),
        ColoringRegion(
          Path()
            ..moveTo(270, 160)
            ..lineTo(330, 160)
            ..lineTo(300, 205)
            ..close(),
          const Color(0xFFFFB347),
        ),
        ColoringRegion(oval(195, 365, 295, 425), const Color(0xFFFFC85B)),
        ColoringRegion(oval(305, 365, 405, 425), const Color(0xFFFFC85B)),
        ColoringRegion(oval(230, 115, 270, 150), Colors.white),
        ColoringRegion(oval(330, 115, 370, 150), Colors.white),
      ];
    case ColoringTemplate.fish:
      return [
        ColoringRegion(oval(105, 120, 455, 340), const Color(0xFFD8EEFF)),
        ColoringRegion(
          Path()
            ..moveTo(438, 195)
            ..lineTo(555, 112)
            ..lineTo(535, 230)
            ..lineTo(558, 345)
            ..lineTo(438, 270)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        ColoringRegion(
          Path()
            ..moveTo(250, 133)
            ..quadraticBezierTo(330, 52, 387, 145)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        ColoringRegion(
          Path()
            ..moveTo(255, 328)
            ..quadraticBezierTo(330, 405, 390, 318)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        ColoringRegion(oval(160, 174, 214, 228), Colors.white),
      ];
    case ColoringTemplate.flower:
      return [
        ColoringRegion(oval(245, 45, 355, 180), const Color(0xFFFFD8D0)),
        ColoringRegion(oval(330, 105, 455, 220), const Color(0xFFD8EEFF)),
        ColoringRegion(oval(315, 205, 430, 325), const Color(0xFFD2F2DC)),
        ColoringRegion(oval(170, 205, 285, 325), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(145, 105, 270, 220), const Color(0xFFF2DEE8)),
        ColoringRegion(oval(235, 145, 365, 275), const Color(0xFFFFC85B)),
        ColoringRegion(
          Path()
            ..moveTo(284, 275)
            ..lineTo(316, 275)
            ..lineTo(320, 430)
            ..lineTo(280, 430)
            ..close(),
          const Color(0xFF83D39C),
        ),
        ColoringRegion(
          Path()
            ..moveTo(285, 330)
            ..quadraticBezierTo(175, 285, 170, 365)
            ..quadraticBezierTo(235, 392, 285, 360)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
      ];
    case ColoringTemplate.rocket:
      return [
        ColoringRegion(
          Path()
            ..moveTo(300, 42)
            ..cubicTo(225, 108, 225, 270, 250, 335)
            ..lineTo(350, 335)
            ..cubicTo(375, 270, 375, 108, 300, 42)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        ColoringRegion(
          Path()
            ..moveTo(250, 245)
            ..lineTo(165, 345)
            ..lineTo(255, 326)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        ColoringRegion(
          Path()
            ..moveTo(350, 245)
            ..lineTo(435, 345)
            ..lineTo(345, 326)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        ColoringRegion(oval(257, 140, 343, 226), const Color(0xFFFFEAB0)),
        ColoringRegion(
          Path()
            ..moveTo(273, 335)
            ..quadraticBezierTo(300, 430, 327, 335)
            ..close(),
          const Color(0xFFFFA45B),
        ),
      ];
    case ColoringTemplate.kitten:
      return [
        ColoringRegion(oval(205, 205, 395, 425), const Color(0xFFFFE2B8)),
        ColoringRegion(oval(165, 72, 435, 305), const Color(0xFFFFE2B8)),
        ColoringRegion(
          Path()
            ..moveTo(185, 125)
            ..lineTo(195, 28)
            ..lineTo(275, 92)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        ColoringRegion(
          Path()
            ..moveTo(325, 92)
            ..lineTo(405, 28)
            ..lineTo(415, 125)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        ColoringRegion(oval(240, 190, 360, 275), Colors.white),
        ColoringRegion(oval(195, 350, 285, 425), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(315, 350, 405, 425), const Color(0xFFFFEAB0)),
        ColoringRegion(
          Path()
            ..moveTo(390, 280)
            ..cubicTo(520, 245, 525, 390, 430, 370)
            ..cubicTo(485, 345, 455, 310, 390, 330)
            ..close(),
          const Color(0xFFFFE2B8),
        ),
      ];
    case ColoringTemplate.puppy:
      return [
        ColoringRegion(oval(205, 215, 395, 425), const Color(0xFFD8EEFF)),
        ColoringRegion(oval(175, 70, 425, 315), const Color(0xFFFFF4EA)),
        ColoringRegion(
          Path()
            ..moveTo(205, 100)
            ..cubicTo(105, 65, 95, 220, 185, 255)
            ..cubicTo(225, 210, 238, 145, 205, 100)
            ..close(),
          const Color(0xFFFFC58F),
        ),
        ColoringRegion(
          Path()
            ..moveTo(395, 100)
            ..cubicTo(495, 65, 505, 220, 415, 255)
            ..cubicTo(375, 210, 362, 145, 395, 100)
            ..close(),
          const Color(0xFFFFC58F),
        ),
        ColoringRegion(oval(235, 190, 365, 285), Colors.white),
        ColoringRegion(oval(208, 125, 282, 205), const Color(0xFFD8EEFF)),
        ColoringRegion(oval(315, 350, 410, 425), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(190, 350, 285, 425), const Color(0xFFFFEAB0)),
      ];
    case ColoringTemplate.dinosaur:
      return [
        ColoringRegion(oval(120, 145, 435, 345), const Color(0xFFD2F2DC)),
        ColoringRegion(oval(360, 88, 525, 235), const Color(0xFFD2F2DC)),
        ColoringRegion(
          Path()
            ..moveTo(145, 185)
            ..cubicTo(65, 165, 30, 115, 48, 82)
            ..cubicTo(105, 138, 165, 143, 205, 190)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        ColoringRegion(
          Path()
            ..moveTo(170, 315)
            ..lineTo(245, 315)
            ..lineTo(225, 425)
            ..lineTo(165, 425)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        ColoringRegion(
          Path()
            ..moveTo(330, 315)
            ..lineTo(400, 310)
            ..lineTo(420, 425)
            ..lineTo(360, 425)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        ColoringRegion(
          Path()
            ..moveTo(175, 157)
            ..lineTo(215, 77)
            ..lineTo(255, 151)
            ..lineTo(300, 65)
            ..lineTo(340, 153)
            ..lineTo(382, 83)
            ..lineTo(405, 165)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        ColoringRegion(oval(235, 205, 315, 280), const Color(0xFFD8EEFF)),
      ];
    case ColoringTemplate.turtle:
      return [
        ColoringRegion(oval(125, 90, 445, 340), const Color(0xFFD2F2DC)),
        ColoringRegion(oval(415, 175, 545, 280), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(105, 285, 225, 380), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(335, 285, 455, 380), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(120, 65, 230, 155), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(345, 65, 455, 155), const Color(0xFFFFEAB0)),
        ColoringRegion(
          Path()
            ..moveTo(130, 205)
            ..lineTo(55, 235)
            ..lineTo(135, 265)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        ColoringRegion(oval(185, 130, 300, 250), const Color(0xFFFFD8D0)),
        ColoringRegion(oval(285, 165, 395, 285), const Color(0xFFD8EEFF)),
      ];
    case ColoringTemplate.owl:
      return [
        ColoringRegion(oval(170, 55, 430, 415), const Color(0xFFFFE2B8)),
        ColoringRegion(
          Path()
            ..moveTo(205, 175)
            ..cubicTo(105, 220, 145, 355, 230, 330)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        ColoringRegion(
          Path()
            ..moveTo(395, 175)
            ..cubicTo(495, 220, 455, 355, 370, 330)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        ColoringRegion(oval(195, 105, 305, 220), Colors.white),
        ColoringRegion(oval(295, 105, 405, 220), Colors.white),
        ColoringRegion(
          Path()
            ..moveTo(275, 205)
            ..lineTo(325, 205)
            ..lineTo(300, 250)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        ColoringRegion(oval(225, 240, 375, 380), const Color(0xFFFFF4EA)),
        ColoringRegion(oval(195, 380, 285, 430), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(315, 380, 405, 430), const Color(0xFFFFEAB0)),
      ];
    case ColoringTemplate.whale:
      return [
        ColoringRegion(oval(70, 135, 470, 345), const Color(0xFFD8EEFF)),
        ColoringRegion(
          Path()
            ..moveTo(445, 205)
            ..cubicTo(500, 115, 575, 135, 535, 225)
            ..cubicTo(585, 290, 500, 325, 450, 260)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        ColoringRegion(
          Path()
            ..moveTo(270, 270)
            ..quadraticBezierTo(350, 390, 410, 285)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        ColoringRegion(
          Path()
            ..moveTo(82, 245)
            ..quadraticBezierTo(235, 365, 415, 300)
            ..quadraticBezierTo(250, 370, 110, 315)
            ..close(),
          Colors.white,
        ),
      ];
    case ColoringTemplate.ladybug:
      return [
        ColoringRegion(
          Path()
            ..moveTo(300, 92)
            ..cubicTo(120, 95, 105, 355, 300, 395)
            ..close(),
          const Color(0xFFFF6B53),
        ),
        ColoringRegion(
          Path()
            ..moveTo(300, 92)
            ..cubicTo(480, 95, 495, 355, 300, 395)
            ..close(),
          const Color(0xFFFF6B53),
        ),
        ColoringRegion(oval(215, 42, 385, 170), const Color(0xFF8A6D5E)),
        ColoringRegion(oval(190, 150, 245, 205), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(355, 150, 410, 205), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(165, 250, 225, 310), const Color(0xFFD8EEFF)),
        ColoringRegion(oval(375, 250, 435, 310), const Color(0xFFD8EEFF)),
      ];
    case ColoringTemplate.snail:
      return [
        ColoringRegion(
          Path()
            ..moveTo(210, 280)
            ..cubicTo(315, 255, 390, 290, 460, 285)
            ..cubicTo(540, 280, 555, 355, 475, 375)
            ..lineTo(155, 375)
            ..cubicTo(100, 370, 105, 320, 210, 280)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        ColoringRegion(oval(95, 65, 365, 335), const Color(0xFFFFD8D0)),
        ColoringRegion(oval(155, 125, 305, 275), const Color(0xFFD8EEFF)),
        ColoringRegion(oval(410, 180, 535, 310), const Color(0xFFFFEAB0)),
        ColoringRegion(oval(425, 138, 465, 180), Colors.white),
        ColoringRegion(oval(500, 138, 540, 180), Colors.white),
      ];
  }
}
