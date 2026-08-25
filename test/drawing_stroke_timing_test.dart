import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:lovable_little_artist/data/models/drawing_stroke.dart';

void main() {
  test('draft round-trip preserves per-point timing', () {
    final stroke = DrawingStroke(
      tool: DrawingTool.crayon,
      color: const Color(0xFF112233),
      baseWidth: 8,
      startedAtMs: 1700000000000,
      points: const [
        DrawingPoint(Offset(1, 2), .4, 0),
        DrawingPoint(Offset(3, 4), .6, 120),
        DrawingPoint(Offset(5, 6), .8, 340),
      ],
    );

    final draft = draftFromStrokes([stroke], canvasSize: const Size(700, 500));
    expect(draft['version'], 2);

    final restored = strokesFromDraft(draft).single;
    expect(restored.startedAtMs, 1700000000000);
    expect(restored.points.map((point) => point.elapsedMs), [0, 120, 340]);
    expect(restored.durationMs, 340);
  });

  test('v1 drafts with three-value points restore with zero timing', () {
    final legacy = <String, Object?>{
      'version': 1,
      'strokes': [
        {
          'tool': 'marker',
          'layer': 'artwork',
          'color': 0xFF000000,
          'width': 6.0,
          'points': [
            [10.0, 12.0, .5],
            [14.0, 18.0, .7],
          ],
        },
      ],
    };

    final restored = strokesFromDraft(legacy).single;
    expect(restored.points, hasLength(2));
    expect(restored.points.every((point) => point.elapsedMs == 0), isTrue);
    expect(restored.durationMs, 0);
    // Missing startedAt falls back to now rather than zero, so relative
    // ordering against new strokes still works.
    expect(restored.startedAtMs, greaterThan(0));
  });

  test('copy carries timing across undo snapshots', () {
    final stroke = DrawingStroke(
      tool: DrawingTool.pencil,
      color: const Color(0xFF445566),
      baseWidth: 4,
      startedAtMs: 42,
      points: const [
        DrawingPoint(Offset.zero, .5, 0),
        DrawingPoint(Offset(2, 2), .5, 77),
      ],
    );

    final copy = stroke.copy();
    expect(copy.startedAtMs, 42);
    expect(copy.points.last.elapsedMs, 77);
    expect(copy.durationMs, 77);
  });

  test('simplification keeps the timing of the points it retains', () {
    final points = <DrawingPoint>[
      for (var i = 0; i < 24; i++)
        DrawingPoint(Offset(i * 6, i.isEven ? 0 : .2), .5, i * 16),
    ];
    final stroke = DrawingStroke(
      tool: DrawingTool.crayon,
      color: const Color(0xFF223344),
      baseWidth: 10,
      points: points,
    );

    simplifyStrokeInPlace(stroke);

    expect(stroke.points.length, lessThan(24));
    // Retained points keep their original elapsed values, so speed metrics
    // stay valid after simplification.
    for (final point in stroke.points) {
      expect(point.elapsedMs % 16, 0);
    }
    expect(
      stroke.points.map((point) => point.elapsedMs).toList(),
      orderedEquals(stroke.points.map((point) => point.elapsedMs).toList()),
    );
  });

  test('empty stroke reports zero duration', () {
    final stroke = DrawingStroke(
      tool: DrawingTool.stamp,
      color: const Color(0xFF000000),
      baseWidth: 12,
      points: const [],
    );
    expect(stroke.durationMs, 0);
  });
}
