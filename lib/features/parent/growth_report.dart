import 'dart:math' as math;

import 'package:lovable_little_artist/data/models/gallery_artwork.dart';

/// How far along one growth dimension looks, from the child's own artwork.
///
/// Deliberately coarse: four buckets are honest about what stroke data can
/// actually tell us, whereas a 0-100 score would imply precision we do not
/// have and invite parents to compare children.
enum GrowthLevel { emerging, developing, steady, confident }

/// Minimum number of timed artworks before any dimension is reported.
///
/// Two drawings cannot distinguish a skill from a mood. Below this the report
/// stays in its "keep drawing" state instead of inventing a verdict.
const int growthReportMinimumArtworks = 3;

class GrowthDimension {
  const GrowthDimension({
    required this.id,
    required this.title,
    required this.level,
    required this.detail,
    required this.value,
    required this.progress,
  });

  final String id;

  /// Fixed phrase, present in the localization dictionary.
  final String title;
  final GrowthLevel level;

  /// Fixed sentence chosen per (dimension, level) so it stays translatable.
  final String detail;

  /// Short measured value such as `每笔约 1.2 秒`.
  final String value;

  /// 0..1, drives the progress bar only — never shown as a number.
  final double progress;
}

class GrowthReport {
  const GrowthReport({
    required this.dimensions,
    required this.timedArtworkCount,
    required this.totalArtworkCount,
    required this.activeDays,
    required this.focusMinutes,
    required this.trend,
  });

  final List<GrowthDimension> dimensions;

  /// The weakest level across dimensions, or null before the report is ready.
  ///
  /// Deliberately the minimum rather than an average: an average would let a
  /// strong colour palette mask a hand that is still finding its pace, and the
  /// dimension a parent can actually help with is the lagging one.
  GrowthLevel? get overallLevel => dimensions.isEmpty
      ? null
      : dimensions
            .map((dimension) => dimension.level)
            .reduce((a, b) => a.index <= b.index ? a : b);

  /// One fixed sentence summarising the report, or null before it is ready.
  ///
  /// Parents read a headline, not four progress bars. Keeping it a fixed phrase
  /// per level means it stays translatable and never implies a score.
  String? get headline => switch (overallLevel) {
    null => null,
    GrowthLevel.emerging => '孩子正在熟悉画笔，每一笔都是新发现',
    GrowthLevel.developing => '孩子的表达开始有想法，正在稳步长进',
    GrowthLevel.steady => '孩子已经能安稳地把想画的画出来',
    GrowthLevel.confident => '孩子在自信地创作，已经有了自己的风格',
  };

  /// Artworks that carry per-point timing (draft version 2 and later).
  final int timedArtworkCount;
  final int totalArtworkCount;
  final int activeDays;

  /// Total time spent actually moving a finger or pen, not app open time.
  final int focusMinutes;

  /// Fixed phrase describing the direction of change, or null when unknown.
  final String? trend;

  bool get isReady => timedArtworkCount >= growthReportMinimumArtworks;
}

/// One artwork reduced to the numbers the report needs.
class _Sample {
  _Sample({
    required this.createdAt,
    required this.strokeCount,
    required this.activeMs,
    required this.speedCv,
    required this.coverage,
    required this.colors,
    required this.hasTiming,
  });

  final DateTime? createdAt;
  final int strokeCount;
  final int activeMs;

  /// Coefficient of variation of drawing speed. Lower means a steadier hand.
  final double? speedCv;
  final double? coverage;
  final Set<int> colors;
  final bool hasTiming;
}

/// Builds the parent-facing growth report from artwork replay data.
///
/// Reads only what is already stored on the device — no extra collection, no
/// network. Artwork saved before per-point timing existed still contributes
/// colour and composition, it just cannot contribute pace or focus.
GrowthReport buildGrowthReport(List<GalleryArtwork> artworks) {
  final samples = <_Sample>[
    for (final artwork in artworks)
      if (artwork.isUserCreated) _sampleOf(artwork),
  ];
  final timed = samples.where((sample) => sample.hasTiming).toList();

  final days = <String>{};
  for (final sample in samples) {
    final createdAt = sample.createdAt;
    if (createdAt == null) continue;
    final local = createdAt.toLocal();
    days.add('${local.year}-${local.month}-${local.day}');
  }

  final focusMs = timed.fold<int>(0, (sum, sample) => sum + sample.activeMs);

  return GrowthReport(
    dimensions: timed.length >= growthReportMinimumArtworks
        ? _dimensions(samples, timed)
        : const [],
    timedArtworkCount: timed.length,
    totalArtworkCount: samples.length,
    activeDays: days.length,
    focusMinutes: focusMs ~/ 60000,
    trend: _trend(timed),
  );
}

/// Reads a value only when it already has the expected type.
///
/// A corrupt or hand-edited draft must degrade into a thinner report, never
/// crash the parent center, so every payload access goes through this.
T? _as<T>(Object? value) => value is T ? value : null;

_Sample _sampleOf(GalleryArtwork artwork) {
  final replay = artwork.replayData;
  final strokes =
      _as<List>(replay?['strokes'])?.whereType<Map>().toList() ?? const <Map>[];
  final canvasWidth = _as<num>(replay?['canvasWidth'])?.toDouble() ?? 0;
  final canvasHeight = _as<num>(replay?['canvasHeight'])?.toDouble() ?? 0;

  final colors = <int>{};
  var activeMs = 0;
  var hasTiming = false;
  final speeds = <double>[];
  double? minX, minY, maxX, maxY;

  for (final stroke in strokes) {
    if (stroke['tool'] != 'eraser') {
      final color = _as<num>(stroke['color'])?.toInt();
      if (color != null) colors.add(color);
    }
    final points = _as<List>(stroke['points']) ?? const [];
    List<num>? previous;
    for (final raw in points) {
      if (raw is! List || raw.length < 3) continue;
      final x = _as<num>(raw[0])?.toDouble();
      final y = _as<num>(raw[1])?.toDouble();
      if (x == null || y == null) continue;
      minX = minX == null ? x : math.min(minX, x);
      maxX = maxX == null ? x : math.max(maxX, x);
      minY = minY == null ? y : math.min(minY, y);
      maxY = maxY == null ? y : math.max(maxY, y);
      final elapsed = raw.length > 3 ? _as<num>(raw[3]) : null;
      if (elapsed != null) {
        if (elapsed > 0) hasTiming = true;
        if (previous != null) {
          final dt = elapsed.toDouble() - previous[3].toDouble();
          if (dt > 0) {
            final dx = x - previous[0].toDouble();
            final dy = y - previous[1].toDouble();
            speeds.add(math.sqrt(dx * dx + dy * dy) / dt);
          }
        }
        previous = [x, y, 0, elapsed];
      }
    }
    if (points.isNotEmpty) {
      final last = points.last;
      if (last is List && last.length > 3) {
        activeMs += _as<num>(last[3])?.toInt() ?? 0;
      }
    }
  }

  double? coverage;
  if (minX != null && canvasWidth > 0 && canvasHeight > 0) {
    final width = (maxX! - minX).abs();
    final height = (maxY! - minY!).abs();
    coverage = ((width * height) / (canvasWidth * canvasHeight)).clamp(0.0, 1.0);
  }

  return _Sample(
    createdAt: artwork.createdAt,
    strokeCount: strokes.length,
    activeMs: activeMs,
    speedCv: _coefficientOfVariation(speeds),
    coverage: coverage,
    colors: colors,
    hasTiming: hasTiming,
  );
}

double? _coefficientOfVariation(List<double> values) {
  if (values.length < 4) return null;
  final mean = values.reduce((a, b) => a + b) / values.length;
  if (mean <= 0) return null;
  final variance =
      values.fold<double>(0, (sum, value) {
        final diff = value - mean;
        return sum + diff * diff;
      }) /
      values.length;
  return math.sqrt(variance) / mean;
}

List<GrowthDimension> _dimensions(
  List<_Sample> all,
  List<_Sample> timed,
) {
  return [
    _controlDimension(timed),
    _colorDimension(all),
    _compositionDimension(all),
    _focusDimension(timed),
  ].whereType<GrowthDimension>().toList();
}

GrowthLevel _levelFor(double value, List<double> thresholds) {
  if (value < thresholds[0]) return GrowthLevel.emerging;
  if (value < thresholds[1]) return GrowthLevel.developing;
  if (value < thresholds[2]) return GrowthLevel.steady;
  return GrowthLevel.confident;
}

GrowthDimension _controlDimension(List<_Sample> timed) {
  final values = timed
      .map((sample) => sample.speedCv)
      .whereType<double>()
      .toList();
  // A steadier hand keeps drawing speed even, so a lower spread scores higher.
  final steadiness = values.isEmpty
      ? 0.0
      : (1 - (values.reduce((a, b) => a + b) / values.length) / 1.4).clamp(
          0.0,
          1.0,
        );
  final level = _levelFor(steadiness, [0.3, 0.5, 0.7]);
  return GrowthDimension(
    id: 'control',
    title: '笔触控制力',
    level: level,
    detail: switch (level) {
      GrowthLevel.emerging => '线条还在快慢之间摸索，这是最自然的起点',
      GrowthLevel.developing => '开始能放慢手速去画想画的形状',
      GrowthLevel.steady => '运笔速度稳定，长线条也能一次画完',
      GrowthLevel.confident => '快慢切换自如，已经在用速度表达质感',
    },
    value: '匀速度 ${(steadiness * 100).round()} 分',
    progress: steadiness,
  );
}

GrowthDimension _colorDimension(List<_Sample> all) {
  final colors = <int>{};
  for (final sample in all) {
    colors.addAll(sample.colors);
  }
  final count = colors.length;
  final level = _levelFor(count.toDouble(), [3, 5, 8]);
  return GrowthDimension(
    id: 'color',
    title: '色彩探索',
    level: level,
    detail: switch (level) {
      GrowthLevel.emerging => '偏爱固定的一两支笔，先建立安全感',
      GrowthLevel.developing => '愿意尝试新颜色，配色开始有想法',
      GrowthLevel.steady => '色彩选择丰富，会为不同物体换色',
      GrowthLevel.confident => '主动搭配大量颜色，已有个人偏好',
    },
    value: '用过 $count 种颜色',
    progress: (count / 12).clamp(0.0, 1.0),
  );
}

GrowthDimension _compositionDimension(List<_Sample> all) {
  final values = all
      .map((sample) => sample.coverage)
      .whereType<double>()
      .toList();
  final coverage = values.isEmpty
      ? 0.0
      : values.reduce((a, b) => a + b) / values.length;
  final level = _levelFor(coverage, [0.15, 0.35, 0.6]);
  return GrowthDimension(
    id: 'composition',
    title: '构图意识',
    level: level,
    detail: switch (level) {
      GrowthLevel.emerging => '画面集中在一小块，正在熟悉纸张边界',
      GrowthLevel.developing => '开始往四周延伸，愿意用更大的空间',
      GrowthLevel.steady => '主体和背景都被照顾到，布局有安排',
      GrowthLevel.confident => '整幅画面被充分利用，构图很有主见',
    },
    value: '平均铺满 ${(coverage * 100).round()}%',
    progress: coverage,
  );
}

GrowthDimension _focusDimension(List<_Sample> timed) {
  final average =
      timed.fold<int>(0, (sum, sample) => sum + sample.activeMs) / timed.length;
  final seconds = average / 1000;
  final level = _levelFor(seconds, [30, 120, 300]);
  return GrowthDimension(
    id: 'focus',
    title: '专注坚持',
    level: level,
    detail: switch (level) {
      GrowthLevel.emerging => '每次画得很短，先让画画变成开心的事',
      GrowthLevel.developing => '能安静画上一会儿，注意力在变长',
      GrowthLevel.steady => '一幅画愿意花好几分钟慢慢完成',
      GrowthLevel.confident => '长时间投入不被打断，专注力已经很稳',
    },
    value: '单幅专注 ${_durationLabel(seconds.round())}',
    progress: (seconds / 420).clamp(0.0, 1.0),
  );
}

String _durationLabel(int seconds) =>
    seconds < 60 ? '$seconds 秒' : '${seconds ~/ 60} 分钟';

/// Compares the older and newer half of timed artworks.
///
/// Uses focus time rather than a composite score: it is the one number a
/// parent can act on, and a composite would hide which part moved.
String? _trend(List<_Sample> timed) {
  if (timed.length < 4) return null;
  final ordered = [...timed]..sort((a, b) {
    final left = a.createdAt;
    final right = b.createdAt;
    if (left == null || right == null) return 0;
    return left.compareTo(right);
  });
  final half = ordered.length ~/ 2;
  double mean(Iterable<_Sample> group) =>
      group.fold<int>(0, (sum, sample) => sum + sample.activeMs) / group.length;
  final earlier = mean(ordered.take(half));
  final later = mean(ordered.skip(half));
  if (earlier <= 0) return null;
  final change = (later - earlier) / earlier;
  if (change > 0.2) return '专注时长正在稳步变长';
  if (change < -0.2) return '最近每幅画的时间变短了';
  return '专注时长保持稳定';
}
