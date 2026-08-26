
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';



enum TheaterBackground { forest, sky, ocean, space, castle }

extension TheaterBackgroundInfo on TheaterBackground {
  String get label => switch (this) {
    TheaterBackground.forest => '魔法森林',
    TheaterBackground.sky => '云朵天空',
    TheaterBackground.ocean => '海底世界',
    TheaterBackground.space => '星际太空',
    TheaterBackground.castle => '童话城堡',
  };

  IconData get icon => switch (this) {
    TheaterBackground.forest => Icons.park_rounded,
    TheaterBackground.sky => Icons.cloud_rounded,
    TheaterBackground.ocean => Icons.water_rounded,
    TheaterBackground.space => Icons.rocket_launch_rounded,
    TheaterBackground.castle => Icons.castle_rounded,
  };
}

enum TheaterAction { jump, blink, spin, fly, magic }

extension TheaterActionInfo on TheaterAction {
  String get label => switch (this) {
    TheaterAction.jump => '跳一跳',
    TheaterAction.blink => '眨眼',
    TheaterAction.spin => '转圈圈',
    TheaterAction.fly => '飞起来',
    TheaterAction.magic => '魔法闪光',
  };

  IconData get icon => switch (this) {
    TheaterAction.jump => Icons.arrow_upward_rounded,
    TheaterAction.blink => Icons.visibility_rounded,
    TheaterAction.spin => Icons.rotate_right_rounded,
    TheaterAction.fly => Icons.flight_takeoff_rounded,
    TheaterAction.magic => Icons.auto_awesome_rounded,
  };
}

class TheaterSceneTemplate {
  const TheaterSceneTemplate(this.title, this.prompt);

  final String title;
  final String prompt;
}

class TheaterStoryTemplate {
  const TheaterStoryTemplate({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.background,
    required this.scenes,
  });

  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final TheaterBackground background;
  final List<TheaterSceneTemplate> scenes;
}

const theaterStories = <TheaterStoryTemplate>[
  TheaterStoryTemplate(
    id: 'balloon-adventure',
    title: '小兔子寻找气球',
    subtitle: '追着风，飞过魔法森林',
    emoji: '🎈',
    background: TheaterBackground.forest,
    scenes: [
      TheaterSceneTemplate('气球飞走了', '让主角发现飞走的气球。'),
      TheaterSceneTemplate('勇敢去追', '拖着主角穿过森林，加入一个飞行动作。'),
      TheaterSceneTemplate('找到啦', '让主角跳起来接住气球，开心庆祝！'),
    ],
  ),
  TheaterStoryTemplate(
    id: 'dino-trip',
    title: '恐龙宝宝第一次旅行',
    subtitle: '从森林出发，认识新朋友',
    emoji: '🦕',
    background: TheaterBackground.forest,
    scenes: [
      TheaterSceneTemplate('背上小书包', '让恐龙宝宝在家门口准备出发。'),
      TheaterSceneTemplate('越过小山坡', '录下奔跑、跳跃和转圈的路线。'),
      TheaterSceneTemplate('新朋友你好', '安排一场见面舞会，留下快乐结局。'),
    ],
  ),
  TheaterStoryTemplate(
    id: 'penguin-party',
    title: '企鹅的冰雪派对',
    subtitle: '滑过海浪，赶上闪亮舞会',
    emoji: '🐧',
    background: TheaterBackground.ocean,
    scenes: [
      TheaterSceneTemplate('派对邀请函', '让企鹅看到邀请函，惊喜地眨眨眼。'),
      TheaterSceneTemplate('乘浪出发', '拖着企鹅滑过海浪，旋转躲开浪花。'),
      TheaterSceneTemplate('冰雪舞会', '设计一段跳跃舞蹈，为派对收尾。'),
    ],
  ),
  TheaterStoryTemplate(
    id: 'space-pet',
    title: '太空宠物回家',
    subtitle: '穿过星星，把小伙伴送回家',
    emoji: '🪐',
    background: TheaterBackground.space,
    scenes: [
      TheaterSceneTemplate('收到神秘信号', '让主角发现躲在星球后的太空宠物。'),
      TheaterSceneTemplate('星际飞行', '录制一条弯弯的飞行路线，避开星星。'),
      TheaterSceneTemplate('回到温暖的家', '用魔法闪光点亮家门，挥手告别。'),
    ],
  ),
  TheaterStoryTemplate(
    id: 'ocean-rescue',
    title: '海底宝藏救援',
    subtitle: '潜入深海，帮助被困的小鱼',
    emoji: '🐠',
    background: TheaterBackground.ocean,
    scenes: [
      TheaterSceneTemplate('发现求救泡泡', '让主角跟着泡泡进入海底。'),
      TheaterSceneTemplate('绕过珊瑚迷宫', '拖出曲折路线，加入旋转和眨眼。'),
      TheaterSceneTemplate('宝藏变成礼物', '救出小鱼，让宝箱发出魔法光芒。'),
    ],
  ),
  TheaterStoryTemplate(
    id: 'monster-birthday',
    title: '怪兽生日惊喜',
    subtitle: '偷偷准备一场城堡派对',
    emoji: '🎂',
    background: TheaterBackground.castle,
    scenes: [
      TheaterSceneTemplate('准备秘密礼物', '让主角悄悄把礼物藏进城堡。'),
      TheaterSceneTemplate('怪兽要回来啦', '快速移动主角，布置最后的惊喜。'),
      TheaterSceneTemplate('生日快乐', '跳起来、转圈圈，一起庆祝生日！'),
    ],
  ),
];

class TheaterMotionPoint {
  const TheaterMotionPoint({
    required this.milliseconds,
    required this.x,
    required this.y,
  });

  final int milliseconds;
  final double x;
  final double y;

  Map<String, Object?> toJson() => {
    'milliseconds': milliseconds,
    'x': x,
    'y': y,
  };

  factory TheaterMotionPoint.fromJson(Map<String, dynamic> json) =>
      TheaterMotionPoint(
        milliseconds: (json['milliseconds'] as num?)?.toInt() ?? 0,
        x: (json['x'] as num?)?.toDouble() ?? .5,
        y: (json['y'] as num?)?.toDouble() ?? .55,
      );
}

class TheaterActionCue {
  const TheaterActionCue({required this.milliseconds, required this.action});

  final int milliseconds;
  final TheaterAction action;

  Map<String, Object?> toJson() => {
    'milliseconds': milliseconds,
    'action': action.name,
  };

  factory TheaterActionCue.fromJson(Map<String, dynamic> json) =>
      TheaterActionCue(
        milliseconds: (json['milliseconds'] as num?)?.toInt() ?? 0,
        action: TheaterAction.values.byName(
          json['action'] as String? ?? TheaterAction.jump.name,
        ),
      );
}

class TheaterActProject {
  TheaterActProject({
    required this.background,
    List<TheaterMotionPoint>? points,
    List<TheaterActionCue>? cues,
  }) : points = points ?? [],
       cues = cues ?? [];

  TheaterBackground background;
  final List<TheaterMotionPoint> points;
  final List<TheaterActionCue> cues;

  bool get hasPerformance => points.length > 1 || cues.isNotEmpty;

  Map<String, Object?> toJson() => {
    'background': background.name,
    'points': points.map((point) => point.toJson()).toList(),
    'cues': cues.map((cue) => cue.toJson()).toList(),
  };

  factory TheaterActProject.fromJson(Map<String, dynamic> json) {
    TheaterBackground background;
    try {
      background = TheaterBackground.values.byName(
        json['background'] as String? ?? TheaterBackground.forest.name,
      );
    } catch (_) {
      background = TheaterBackground.forest;
    }
    return TheaterActProject(
      background: background,
      points: [
        for (final item in json['points'] as List<dynamic>? ?? const [])
          TheaterMotionPoint.fromJson((item as Map).cast<String, dynamic>()),
      ],
      cues: [
        for (final item in json['cues'] as List<dynamic>? ?? const [])
          TheaterActionCue.fromJson((item as Map).cast<String, dynamic>()),
      ],
    );
  }
}

class TheaterProject {
  TheaterProject({
    required this.id,
    required this.storyId,
    required this.artworkId,
    required this.acts,
    this.activeActIndex = 0,
  });

  final String id;
  final String storyId;
  String artworkId;
  final List<TheaterActProject> acts;
  int activeActIndex;

  Map<String, Object?> toJson() => {
    'version': 1,
    'id': id,
    'storyId': storyId,
    'artworkId': artworkId,
    'activeActIndex': activeActIndex,
    'updatedAt': DateTime.now().toUtc().toIso8601String(),
    'acts': acts.map((act) => act.toJson()).toList(),
  };

  factory TheaterProject.fromJson(Map<String, Object?> json) => TheaterProject(
    id: json['id'] as String? ?? 'theater-restored',
    storyId: json['storyId'] as String? ?? theaterStories.first.id,
    artworkId: json['artworkId'] as String? ?? '',
    activeActIndex: ((json['activeActIndex'] as num?)?.toInt() ?? 0).clamp(
      0,
      2,
    ),
    acts: [
      for (final item in json['acts'] as List<dynamic>? ?? const [])
        TheaterActProject.fromJson((item as Map).cast<String, dynamic>()),
    ],
  );
}

enum TheaterScreen { lobby, studio, cinema }

/// How long one act lasts, both on stage and in an export.
///
/// Shared so a exported film runs at exactly the length the child rehearsed.
const theaterActDuration = Duration(seconds: 5);

/// Window either side of a cue in which its action is still animating.
const theaterCueWindowMs = 420;

/// Where the actor sits at [milliseconds], in 0..1 stage coordinates.
///
/// Lives here rather than in the page so on-screen playback and the exported
/// film read from one implementation. Two copies of this interpolation would
/// silently diverge and the shared film would no longer be what the child saw.
Offset theaterPositionAt(TheaterActProject act, int milliseconds) {
  if (act.points.isEmpty) return const Offset(.5, .56);
  if (act.points.length == 1 || milliseconds <= act.points.first.milliseconds) {
    final point = act.points.first;
    return Offset(point.x, point.y);
  }
  for (var index = 1; index < act.points.length; index++) {
    final next = act.points[index];
    if (milliseconds <= next.milliseconds) {
      final previous = act.points[index - 1];
      final span = math.max(1, next.milliseconds - previous.milliseconds);
      final value = ((milliseconds - previous.milliseconds) / span).clamp(
        0.0,
        1.0,
      );
      return Offset(
        ui.lerpDouble(previous.x, next.x, value)!,
        ui.lerpDouble(previous.y, next.y, value)!,
      );
    }
  }
  final last = act.points.last;
  return Offset(last.x, last.y);
}

/// The cue playing at [milliseconds] with its 0..1 progress, or null.
(TheaterAction, double)? theaterCueAt(TheaterActProject act, int milliseconds) {
  for (final cue in act.cues.reversed) {
    final distance = (milliseconds - cue.milliseconds).abs();
    if (distance <= theaterCueWindowMs) {
      return (cue.action, 1 - distance / theaterCueWindowMs);
    }
  }
  return null;
}

/// The last moment of an act that still has something happening.
///
/// Used by the exporter to trim dead air off the end: a five second act whose
/// performance stops at 1.2s would otherwise export four seconds of a frozen
/// actor, which reads as a broken file rather than a short film.
int theaterActContentMs(TheaterActProject act) {
  var last = 0;
  for (final point in act.points) {
    if (point.milliseconds > last) last = point.milliseconds;
  }
  for (final cue in act.cues) {
    final end = cue.milliseconds + theaterCueWindowMs;
    if (end > last) last = end;
  }
  return last.clamp(0, theaterActDuration.inMilliseconds);
}
