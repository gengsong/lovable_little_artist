import 'package:flutter_test/flutter_test.dart';
import 'package:lovable_little_artist/data/models/drawing_stroke.dart';
import 'package:lovable_little_artist/features/drawing/native_canvas_painter.dart';

void main() {
  test(
    'drawing painter skips repaint when the stroke revision is unchanged',
    () {
      final strokes = <DrawingStroke>[];
      final previous = NativeCanvasPainter(strokes: strokes, revision: 4);

      expect(
        NativeCanvasPainter(
          strokes: strokes,
          revision: 4,
        ).shouldRepaint(previous),
        isFalse,
      );
      expect(
        NativeCanvasPainter(
          strokes: strokes,
          revision: 5,
        ).shouldRepaint(previous),
        isTrue,
      );
      expect(
        NativeCanvasPainter(strokes: strokes).shouldRepaint(previous),
        isTrue,
      );
    },
  );
}
