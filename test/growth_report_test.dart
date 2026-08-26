import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lovable_little_artist/data/models/gallery_artwork.dart';
import 'package:lovable_little_artist/features/parent/growth_report.dart';

/// Builds one artwork whose replay payload mimics a real save.
///
/// [speedJitter] scales how uneven the drawing pace is: 0 is a perfectly even
/// hand, larger values simulate a child still fighting for control.
GalleryArtwork artwork({
  required String id,
  DateTime? createdAt,
  int strokes = 3,
  int pointsPerStroke = 12,
  int stepMs = 40,
  double speedJitter = 0,
  List<int> colors = const [0xFF112233],
  double spread = 120,
  bool timed = true,
  Size canvas = const Size(600, 400),
}) {
  final random = math.Random(7);
  return GalleryArtwork(
    id: id,
    title: id,
    createdLabel: 'now',
    createdAt: createdAt,
    color: const Color(0xFFFFFFFF),
    isUserCreated: true,
    source: 'free',
    replayData: {
      'version': timed ? 2 : 1,
      'canvasWidth': canvas.width,
      'canvasHeight': canvas.height,
      'strokes': [
        for (var s = 0; s < strokes; s++)
          {
            'tool': 'crayon',
            'layer': 'artwork',
            'color': colors[s % colors.length],
            'width': 8.0,
            'startedAt': 1700000000000 + s * 1000,
            'points': [
              for (var p = 0; p < pointsPerStroke; p++)
                [
                  10 + (p / pointsPerStroke) * spread,
                  10 + (s / math.max(strokes, 1)) * spread,
                  0.5,
                  if (timed)
                    (p *
                            stepMs *
                            (1 + speedJitter * (random.nextDouble() - .5)))
                        .round(),
                ],
            ],
          },
      ],
    },
  );
}

void main() {
  test('stays unready until enough timed artwork exists', () {
    final report = buildGrowthReport([
      artwork(id: 'a'),
      artwork(id: 'b'),
    ]);

    expect(report.isReady, isFalse);
    expect(report.dimensions, isEmpty);
    expect(report.timedArtworkCount, 2);
  });

  test('legacy artwork without timing never unlocks the report', () {
    final report = buildGrowthReport([
      for (var i = 0; i < 6; i++) artwork(id: 'legacy-$i', timed: false),
    ]);

    expect(report.isReady, isFalse);
    expect(report.timedArtworkCount, 0);
    // Legacy work still counts as artwork; it just carries no timing.
    expect(report.totalArtworkCount, 6);
    expect(report.focusMinutes, 0);
  });

  test('reports all four dimensions once ready', () {
    final report = buildGrowthReport([
      for (var i = 0; i < 4; i++)
        artwork(id: 'art-$i', createdAt: DateTime(2026, 8, 20 + i)),
    ]);

    expect(report.isReady, isTrue);
    expect(report.dimensions.map((dimension) => dimension.id), [
      'control',
      'color',
      'composition',
      'focus',
    ]);
    for (final dimension in report.dimensions) {
      expect(dimension.progress, inInclusiveRange(0, 1));
      expect(dimension.title, isNotEmpty);
      expect(dimension.detail, isNotEmpty);
    }
  });

  test('sample artwork is excluded from the report', () {
    final report = buildGrowthReport([
      for (var i = 0; i < 4; i++) artwork(id: 'mine-$i'),
      const GalleryArtwork(
        id: 'sun',
        title: 'sample',
        createdLabel: 'today',
        color: Color(0xFFFFFFFF),
        kind: SketchKind.sun,
      ),
    ]);

    expect(report.totalArtworkCount, 4);
  });

  test('a steadier hand scores higher on stroke control', () {
    GrowthDimension control(double jitter) => buildGrowthReport([
      for (var i = 0; i < 4; i++)
        artwork(id: 'a-$i', speedJitter: jitter, pointsPerStroke: 30),
    ]).dimensions.firstWhere((dimension) => dimension.id == 'control');

    expect(control(0).progress, greaterThan(control(1.6).progress));
  });

  test('more distinct colours raise the colour dimension', () {
    GrowthDimension colour(List<int> palette) => buildGrowthReport([
      for (var i = 0; i < 4; i++)
        artwork(id: 'c-$i', strokes: palette.length, colors: palette),
    ]).dimensions.firstWhere((dimension) => dimension.id == 'color');

    final narrow = colour(const [0xFF111111]);
    final wide = colour(const [
      0xFF111111,
      0xFF222222,
      0xFF333333,
      0xFF444444,
      0xFF555555,
      0xFF666666,
      0xFF777777,
      0xFF888888,
      0xFF999999,
    ]);
    expect(wide.progress, greaterThan(narrow.progress));
    expect(wide.level.index, greaterThan(narrow.level.index));
  });

  test('eraser strokes do not count as colour exploration', () {
    final erasedOnly = GalleryArtwork(
      id: 'erased',
      title: 'erased',
      createdLabel: 'now',
      createdAt: DateTime(2026, 8, 20),
      color: const Color(0xFFFFFFFF),
      isUserCreated: true,
      source: 'free',
      replayData: const {
        'version': 2,
        'canvasWidth': 600.0,
        'canvasHeight': 400.0,
        'strokes': [
          {
            'tool': 'eraser',
            'color': 0xFFABCDEF,
            'width': 20.0,
            'points': [
              [10.0, 10.0, .5, 0],
              [40.0, 40.0, .5, 60],
            ],
          },
        ],
      },
    );
    final report = buildGrowthReport([
      erasedOnly,
      artwork(id: 'x1', colors: const [0xFF111111]),
      artwork(id: 'x2', colors: const [0xFF111111]),
      artwork(id: 'x3', colors: const [0xFF111111]),
    ]);

    final colour = report.dimensions.firstWhere(
      (dimension) => dimension.id == 'color',
    );
    expect(colour.value, contains('1'));
  });

  test('wider coverage raises the composition dimension', () {
    GrowthDimension composition(double spread) => buildGrowthReport([
      for (var i = 0; i < 4; i++) artwork(id: 's-$i', spread: spread),
    ]).dimensions.firstWhere((dimension) => dimension.id == 'composition');

    expect(composition(360).progress, greaterThan(composition(40).progress));
  });

  test('longer drawing sessions raise the focus dimension', () {
    GrowthDimension focus(int stepMs) => buildGrowthReport([
      for (var i = 0; i < 4; i++) artwork(id: 'f-$i', stepMs: stepMs),
    ]).dimensions.firstWhere((dimension) => dimension.id == 'focus');

    expect(focus(4000).progress, greaterThan(focus(20).progress));
    expect(focus(4000).level.index, greaterThan(focus(20).level.index));
  });

  test('active days counts distinct local calendar days', () {
    final report = buildGrowthReport([
      artwork(id: 'd1', createdAt: DateTime(2026, 8, 20, 9)),
      artwork(id: 'd2', createdAt: DateTime(2026, 8, 20, 21)),
      artwork(id: 'd3', createdAt: DateTime(2026, 8, 22, 10)),
      artwork(id: 'd4', createdAt: DateTime(2026, 8, 22, 11)),
    ]);

    expect(report.activeDays, 2);
  });

  test('trend compares the older and newer half of artwork', () {
    final growing = buildGrowthReport([
      artwork(id: 'g1', createdAt: DateTime(2026, 8, 1), stepMs: 20),
      artwork(id: 'g2', createdAt: DateTime(2026, 8, 2), stepMs: 20),
      artwork(id: 'g3', createdAt: DateTime(2026, 8, 3), stepMs: 400),
      artwork(id: 'g4', createdAt: DateTime(2026, 8, 4), stepMs: 400),
    ]);
    final shrinking = buildGrowthReport([
      artwork(id: 's1', createdAt: DateTime(2026, 8, 1), stepMs: 400),
      artwork(id: 's2', createdAt: DateTime(2026, 8, 2), stepMs: 400),
      artwork(id: 's3', createdAt: DateTime(2026, 8, 3), stepMs: 20),
      artwork(id: 's4', createdAt: DateTime(2026, 8, 4), stepMs: 20),
    ]);

    expect(growing.trend, '专注时长正在稳步变长');
    expect(shrinking.trend, '最近每幅画的时间变短了');
  });

  test('trend is withheld below four timed artworks', () {
    final report = buildGrowthReport([
      artwork(id: 't1', createdAt: DateTime(2026, 8, 1)),
      artwork(id: 't2', createdAt: DateTime(2026, 8, 2)),
      artwork(id: 't3', createdAt: DateTime(2026, 8, 3)),
    ]);

    expect(report.isReady, isTrue);
    expect(report.trend, isNull);
  });

  test('malformed replay payloads never throw', () {
    final broken = <GalleryArtwork>[
      GalleryArtwork(
        id: 'b1',
        title: 'b1',
        createdLabel: 'now',
        color: const Color(0xFFFFFFFF),
        isUserCreated: true,
        replayData: const {'strokes': 'not a list'},
      ),
      GalleryArtwork(
        id: 'b2',
        title: 'b2',
        createdLabel: 'now',
        color: const Color(0xFFFFFFFF),
        isUserCreated: true,
        replayData: const {
          'strokes': [
            {'points': [1, 2, 3]},
          ],
        },
      ),
      GalleryArtwork(
        id: 'b3',
        title: 'b3',
        createdLabel: 'now',
        color: const Color(0xFFFFFFFF),
        isUserCreated: true,
      ),
    ];

    final report = buildGrowthReport(broken);
    expect(report.isReady, isFalse);
    expect(report.totalArtworkCount, 3);
  });

  test('headline is withheld until the report is ready', () {
    final report = buildGrowthReport([artwork(id: 'a'), artwork(id: 'b')]);

    expect(report.overallLevel, isNull);
    expect(report.headline, isNull);
  });

  test('overall level follows the weakest dimension, not an average', () {
    // Wide palette, tiny coverage: an average would hide the lagging side.
    final report = buildGrowthReport([
      for (var i = 0; i < 4; i++)
        artwork(
          id: 'mixed-$i',
          strokes: 9,
          spread: 8,
          colors: const [
            0xFF111111,
            0xFF222222,
            0xFF333333,
            0xFF444444,
            0xFF555555,
            0xFF666666,
            0xFF777777,
            0xFF888888,
            0xFF999999,
          ],
        ),
    ]);

    final weakest = report.dimensions
        .map((dimension) => dimension.level.index)
        .reduce((a, b) => a < b ? a : b);
    expect(report.overallLevel!.index, weakest);
    expect(report.headline, isNotNull);
    expect(report.headline, isNotEmpty);
  });

  test('empty gallery produces a safe empty report', () {
    final report = buildGrowthReport(const []);
    expect(report.isReady, isFalse);
    expect(report.activeDays, 0);
    expect(report.focusMinutes, 0);
    expect(report.trend, isNull);
    expect(report.headline, isNull);
  });
}
