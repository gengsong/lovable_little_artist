import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lovable_little_artist/local_artist_store.dart';
import 'package:lovable_little_artist/studio_audio.dart';
import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/core/constants/app_constants.dart';
import 'package:lovable_little_artist/core/theme/app_colors.dart';
import 'package:lovable_little_artist/core/theme/app_theme.dart';
import 'package:lovable_little_artist/core/utils/canvas_view_transform.dart';
import 'package:lovable_little_artist/core/visual/studio_visual_identity.dart';
import 'package:lovable_little_artist/data/models/drawing_stroke.dart';
import 'package:lovable_little_artist/data/models/gallery_artwork.dart';
import 'package:lovable_little_artist/data/models/studio_tab.dart';
import 'package:lovable_little_artist/services/gallery_export_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LittleArtistVerseApp());
}

// 保留向后兼容的颜色常量
const _bg = AppColors.background;
const _ink = AppColors.ink;
const _muted = AppColors.muted;
const _peach = AppColors.peach;
const _mint = AppColors.mint;
const _butter = AppColors.butter;
const _rose = AppColors.rose;
const _orange = AppColors.orange;
const _brown = AppColors.brown;

void _ignoreStorageError(Future<void> operation) {
  unawaited(operation.catchError((Object _) {}));
}

String _localDateKey(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-'
    '${date.month.toString().padLeft(2, '0')}-'
    '${date.day.toString().padLeft(2, '0')}';

enum ChallengeGuideKind {
  balloonRescue,
  dinosaurEgg,
  magicTail,
  threeCircles,
  penguinRide,
  cloudFriend,
  halfButterfly,
  funnyMonster,
  oceanWindow,
  moonHome,
  robotFriend,
  secretTree,
  spacePet,
  rainyDay,
}

class DailyChallenge {
  const DailyChallenge({
    required this.id,
    required this.title,
    required this.story,
    required this.prompt,
    required this.hint,
    required this.emoji,
    required this.guide,
  });

  final String id;
  final String title;
  final String story;
  final String prompt;
  final String hint;
  final String emoji;
  final ChallengeGuideKind guide;
}

const _dailyChallenges = <DailyChallenge>[
  DailyChallenge(
    id: 'balloon-rescue',
    title: '气球救援队',
    story: '小兔子的气球飞到了高高的天空。',
    prompt: '画一个神奇工具，帮小兔子把气球拿回来！',
    hint: '它可以很长、会飞，或者拥有魔法。',
    emoji: '🎈',
    guide: ChallengeGuideKind.balloonRescue,
  ),
  DailyChallenge(
    id: 'dinosaur-egg',
    title: '恐龙蛋的秘密',
    story: '咔嚓！一颗恐龙蛋裂开了一条缝。',
    prompt: '猜猜里面是谁，把它画出来吧！',
    hint: '也许是恐龙宝宝，也许是从没见过的新朋友。',
    emoji: '🥚',
    guide: ChallengeGuideKind.dinosaurEgg,
  ),
  DailyChallenge(
    id: 'magic-tail',
    title: '神奇尾巴设计师',
    story: '小动物醒来，发现自己的尾巴不见了。',
    prompt: '给它设计一条独一无二的神奇尾巴！',
    hint: '尾巴可以像彩虹、火箭或者一朵花。',
    emoji: '🦊',
    guide: ChallengeGuideKind.magicTail,
  ),
  DailyChallenge(
    id: 'three-circles',
    title: '三个圆变变变',
    story: '画纸上滚来了三个圆，它们想变成不同的东西。',
    prompt: '把三个圆分别变成三个有趣的新朋友！',
    hint: '加几笔，它们可以变成脸、星球或者食物。',
    emoji: '⭕',
    guide: ChallengeGuideKind.threeCircles,
  ),
  DailyChallenge(
    id: 'penguin-ride',
    title: '企鹅旅行车',
    story: '小企鹅要去很远的地方参加冰雪派对。',
    prompt: '为它设计一辆从没见过的交通工具！',
    hint: '它可以有轮子、翅膀，也可以在水下前进。',
    emoji: '🐧',
    guide: ChallengeGuideKind.penguinRide,
  ),
  DailyChallenge(
    id: 'cloud-friend',
    title: '云朵里的朋友',
    story: '一朵云轻轻打开了门，里面传来笑声。',
    prompt: '画出住在云朵里的神秘朋友！',
    hint: '它可能有很多只眼睛，也可能软绵绵的。',
    emoji: '☁️',
    guide: ChallengeGuideKind.cloudFriend,
  ),
  DailyChallenge(
    id: 'half-butterfly',
    title: '另一半蝴蝶',
    story: '蝴蝶的一边翅膀藏进了魔法森林。',
    prompt: '画出另一边翅膀，也可以创造完全不同的花纹！',
    hint: '两边可以对称，也可以一边白天、一边夜晚。',
    emoji: '🦋',
    guide: ChallengeGuideKind.halfButterfly,
  ),
  DailyChallenge(
    id: 'funny-monster',
    title: '怪兽的新鞋',
    story: '圆滚滚的小怪兽想去跳舞，可它还没有脚。',
    prompt: '给怪兽画上有趣的腿和最酷的鞋子！',
    hint: '腿的数量由你决定，鞋子也可以会发光。',
    emoji: '👾',
    guide: ChallengeGuideKind.funnyMonster,
  ),
  DailyChallenge(
    id: 'ocean-window',
    title: '海底小窗户',
    story: '潜水艇的窗外闪过一个从没见过的影子。',
    prompt: '画出窗外的海底奇遇！',
    hint: '可以加入发光的鱼、宝藏或海底城市。',
    emoji: '🐠',
    guide: ChallengeGuideKind.oceanWindow,
  ),
  DailyChallenge(
    id: 'moon-home',
    title: '月亮上的家',
    story: '月亮邀请你留下来过夜，可这里还没有房子。',
    prompt: '设计一座只属于月亮的奇妙小屋！',
    hint: '想想低重力的门、窗户和月亮床。',
    emoji: '🌙',
    guide: ChallengeGuideKind.moonHome,
  ),
  DailyChallenge(
    id: 'robot-friend',
    title: '机器人的好朋友',
    story: '小机器人一个人坐在工作台上，有点孤单。',
    prompt: '为它创造一个特别的新朋友！',
    hint: '朋友可以是动物、植物，也可以是一件物品。',
    emoji: '🤖',
    guide: ChallengeGuideKind.robotFriend,
  ),
  DailyChallenge(
    id: 'secret-tree',
    title: '树洞里的世界',
    story: '老树的树洞后面，竟然还有一扇小门。',
    prompt: '打开小门，画出藏在里面的世界！',
    hint: '那里可以住着精灵，也可以是一座糖果城。',
    emoji: '🌳',
    guide: ChallengeGuideKind.secretTree,
  ),
  DailyChallenge(
    id: 'space-pet',
    title: '太空宠物',
    story: '飞船收到一颗会蹦蹦跳跳的神秘信号。',
    prompt: '画出发出信号的可爱太空宠物！',
    hint: '想想它有几只脚、吃什么、住在哪里。',
    emoji: '🪐',
    guide: ChallengeGuideKind.spacePet,
  ),
  DailyChallenge(
    id: 'rainy-day',
    title: '雨天变身派对',
    story: '雨滴落下来，地上的小水坑突然有了表情。',
    prompt: '把雨天变成一场热闹的变身派对！',
    hint: '给雨滴加表情，再画雨伞、靴子或彩虹。',
    emoji: '🌧️',
    guide: ChallengeGuideKind.rainyDay,
  ),
];

const _challengeMagicTasks = <String>[
  '只能使用三种颜色',
  '让画里出现一颗星星',
  '加入两个可爱贴纸',
  '给主角戴上一顶帽子',
  '画一个会飞的东西',
  '藏进一个爱心图案',
  '使用一次动物印章',
];

DailyChallenge _challengeForDate(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  final index = day.difference(DateTime(2024)).inDays.abs();
  return _dailyChallenges[index % _dailyChallenges.length];
}

class LittleArtistVerseApp extends StatefulWidget {
  const LittleArtistVerseApp({super.key, this.store});

  final ArtistStore? store;

  @override
  State<LittleArtistVerseApp> createState() => _LittleArtistVerseAppState();
}

class _LittleArtistVerseAppState extends State<LittleArtistVerseApp> {
  late final ArtistStore _store = widget.store ?? LocalArtistStore();
  Locale? _locale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.tr('小小画室 Little Art Studio'),
      locale: _locale,
      supportedLocales: StudioLocalizations.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.lightTheme,
      home: StudioHome(
        store: _store,
        onLocaleChanged: (locale) => setState(() => _locale = locale),
      ),
    );
  }
}

class StudioHome extends StatefulWidget {
  const StudioHome({
    super.key,
    required this.store,
    required this.onLocaleChanged,
  });

  final ArtistStore store;
  final ValueChanged<Locale?> onLocaleChanged;

  @override
  State<StudioHome> createState() => _StudioHomeState();
}

class _StudioHomeState extends State<StudioHome> with WidgetsBindingObserver {
  StudioTab tab = StudioTab.home;
  int _nextArtworkNumber = 1;
  final Map<String, int> _lessonProgress = {};
  final Map<String, Object?> _preferences = {};
  final StudioAudio _audio = StudioAudio();
  DateTime _activeSince = DateTime.now();
  Timer? _usageTicker;
  int _storedUsageSeconds = 0;
  int _streak = 0;
  int _creationStars = 0;
  bool _soundEnabled = true;
  String _ageGroup = '6-8岁';
  String _difficulty = '入门';
  String _localeMode = 'system';
  GalleryArtwork? _editingArtwork;
  final artworks = <GalleryArtwork>[
    const GalleryArtwork(
      id: 'sun',
      title: '开心的太阳',
      createdLabel: '今天',
      color: _butter,
      kind: SketchKind.sun,
    ),
    const GalleryArtwork(
      id: 'house',
      title: '我的小房子',
      createdLabel: '昨天',
      color: _mint,
      kind: SketchKind.house,
    ),
    const GalleryArtwork(
      id: 'cat',
      title: '打瞌睡的小猫',
      createdLabel: '3 天前',
      color: _peach,
      kind: SketchKind.cat,
    ),
    const GalleryArtwork(
      id: 'rocket',
      title: '月亮火箭',
      createdLabel: '上周',
      color: _rose,
      kind: SketchKind.rocket,
    ),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _usageTicker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && tab == StudioTab.parent) setState(() {});
    });
    _restoreLocalState();
  }

  @override
  void dispose() {
    _usageTicker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _storeElapsedUsage();
    unawaited(_audio.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _storeElapsedUsage();
    } else if (state == AppLifecycleState.resumed) {
      _activeSince = DateTime.now();
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (_localeMode == 'system' && locales != null && locales.isNotEmpty) {
      unawaited(_audio.setLanguage(locales.first.languageCode));
    }
  }

  Future<void> _restoreLocalState() async {
    final snapshot = await widget.store.load();
    if (!mounted) return;
    setState(() {
      _nextArtworkNumber = snapshot.nextArtworkNumber;
      _lessonProgress
        ..clear()
        ..addAll(snapshot.lessonProgress);
      _preferences
        ..clear()
        ..addAll(snapshot.preferences);
      _storedUsageSeconds =
          (_preferences['usageSeconds'] as num?)?.toInt() ?? 0;
      _streak = (_preferences['creationStreak'] as num?)?.toInt() ?? 0;
      _creationStars = (_preferences['creationStars'] as num?)?.toInt() ?? 0;
      _soundEnabled = _preferences['soundEnabled'] as bool? ?? true;
      _ageGroup = _normalizeAgeGroup(_preferences['ageGroup'] as String?);
      _difficulty = _preferences['difficulty'] as String? ?? '入门';
      _localeMode = _preferences['localeMode'] as String? ?? 'system';
      artworks.insertAll(0, snapshot.artworks.map(_galleryArtworkFromStored));
    });
    widget.onLocaleChanged(
      _localeMode == 'system' ? null : Locale(_localeMode),
    );
    if (_preferences['onboardingComplete'] != true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_showOnboarding());
      });
    }
    final languageCode = _localeMode == 'system'
        ? WidgetsBinding.instance.platformDispatcher.locale.languageCode
        : _localeMode;
    await _audio.initialize(sound: _soundEnabled, languageCode: languageCode);
  }

  void _setLocaleMode(String mode) {
    _localeMode = mode;
    _savePreference('localeMode', mode);
    widget.onLocaleChanged(mode == 'system' ? null : Locale(mode));
    final languageCode = mode == 'system'
        ? WidgetsBinding.instance.platformDispatcher.locale.languageCode
        : mode;
    unawaited(_audio.setLanguage(languageCode));
  }

  String _normalizeAgeGroup(String? value) {
    return switch (value) {
      '2-4岁' || '4-6岁' || '3-5岁' => '3-5岁',
      '6-8岁' => '6-8岁',
      '9-12岁' => '9-12岁',
      _ => '6-8岁',
    };
  }

  void _toggleLanguage(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    _setLocaleMode(current == 'zh' ? 'en' : 'zh');
  }

  int get _usageSeconds =>
      _storedUsageSeconds + DateTime.now().difference(_activeSince).inSeconds;

  void _storeElapsedUsage() {
    final elapsed = DateTime.now().difference(_activeSince).inSeconds;
    if (elapsed <= 0) return;
    _storedUsageSeconds += elapsed;
    _activeSince = DateTime.now();
    _preferences['usageSeconds'] = _storedUsageSeconds;
    _ignoreStorageError(widget.store.savePreferences(_preferences));
  }

  void _savePreference(String key, Object? value) {
    setState(() {
      if (value == null) {
        _preferences.remove(key);
      } else {
        _preferences[key] = value;
      }
    });
    _ignoreStorageError(widget.store.savePreferences(_preferences));
  }

  Future<void> _showOnboarding() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LittleArtistOnboarding(),
    );
    _preferences['onboardingComplete'] = true;
    _ignoreStorageError(widget.store.savePreferences(_preferences));
  }

  void _recordCreation(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final lastText = _preferences['lastCreationDate'] as String?;
    final last = lastText == null ? null : DateTime.tryParse(lastText);
    setState(() {
      if (last == null) {
        _streak = 1;
      } else {
        final lastDay = DateTime(last.year, last.month, last.day);
        final days = today.difference(lastDay).inDays;
        if (days == 1) _streak++;
        if (days > 1) _streak = 1;
      }
      _preferences['creationStreak'] = _streak;
      _creationStars++;
      _preferences['creationStars'] = _creationStars;
      _preferences['lastCreationDate'] = today.toIso8601String();
    });
    _ignoreStorageError(widget.store.savePreferences(_preferences));
  }

  Future<bool> _recordDirectorPremiere(String projectId) async {
    final rewarded =
        ((_preferences['directorRewardProjects'] as List?) ?? const <Object?>[])
            .whereType<String>()
            .toList();
    if (rewarded.contains(projectId)) return false;
    _recordCreation(DateTime.now());
    setState(() {
      rewarded.add(projectId);
      _creationStars += 4;
      _preferences['creationStars'] = _creationStars;
      _preferences['directorRewardProjects'] = rewarded;
      _preferences['directorPremiereCount'] =
          ((_preferences['directorPremiereCount'] as num?)?.toInt() ?? 0) + 1;
    });
    await widget.store.savePreferences(_preferences);
    return true;
  }

  Future<void> _addArtwork(
    Uint8List pngBytes,
    Map<String, Object?> replayData,
  ) async {
    final now = DateTime.now();
    final id = 'drawing-${now.microsecondsSinceEpoch}';
    final artwork = GalleryArtwork(
      id: id,
      title: '我的画作 $_nextArtworkNumber',
      createdLabel: '刚刚',
      createdAt: now,
      color: _mint,
      pngBytes: pngBytes,
      isUserCreated: true,
      source: 'free',
      replayData: replayData,
    );
    await widget.store.saveArtwork(_storedArtworkFromGallery(artwork));
    if (!mounted) return;
    setState(() {
      _nextArtworkNumber++;
      artworks.insert(0, artwork);
    });
    _recordCreation(now);
  }

  Future<void> _updateArtworkDrawing(
    GalleryArtwork original,
    Uint8List pngBytes,
    Map<String, Object?> replayData,
  ) async {
    final index = artworks.indexWhere((artwork) => artwork.id == original.id);
    if (index < 0) return _addArtwork(pngBytes, replayData);
    final current = artworks[index];
    final updated = GalleryArtwork(
      id: current.id,
      title: current.title,
      createdLabel: '刚刚',
      createdAt: DateTime.now(),
      color: current.color,
      kind: current.kind,
      pngBytes: pngBytes,
      isFavorite: current.isFavorite,
      isUserCreated: current.isUserCreated,
      source: current.source,
      lessonId: current.lessonId,
      replayData: replayData,
    );
    await widget.store.updateArtwork(_storedArtworkFromGallery(updated));
    if (!mounted) return;
    setState(() {
      artworks[index] = updated;
      _editingArtwork = updated;
    });
  }

  void _editArtwork(GalleryArtwork artwork) {
    if (artwork.source != 'free' || artwork.replayData == null) return;
    setState(() {
      _editingArtwork = artwork;
      tab = StudioTab.draw;
    });
  }

  Future<void> _addColoringArtwork(
    String templateTitle,
    Uint8List pngBytes,
  ) async {
    final now = DateTime.now();
    final id = 'coloring-${now.microsecondsSinceEpoch}';
    final artwork = GalleryArtwork(
      id: id,
      title: '涂色作品 · $templateTitle',
      createdLabel: '刚刚',
      createdAt: now,
      color: _butter,
      pngBytes: pngBytes,
      isUserCreated: true,
      source: 'coloring',
    );
    await widget.store.saveArtwork(_storedArtworkFromGallery(artwork));
    if (!mounted) return;
    setState(() {
      _nextArtworkNumber++;
      artworks.insert(0, artwork);
    });
    _recordCreation(now);
  }

  Future<void> _addChallengeArtwork(
    DailyChallenge challenge,
    Uint8List pngBytes,
    Map<String, Object?> replayData,
  ) async {
    final now = DateTime.now();
    final id = 'challenge-${challenge.id}-${now.microsecondsSinceEpoch}';
    final artwork = GalleryArtwork(
      id: id,
      title: '挑战作品 · ${challenge.title}',
      createdLabel: '刚刚',
      createdAt: now,
      color: const Color(0xFFE8DEFF),
      pngBytes: pngBytes,
      isUserCreated: true,
      source: 'challenge',
      replayData: replayData,
    );
    await widget.store.saveArtwork(_storedArtworkFromGallery(artwork));
    if (!mounted) return;
    final todayKey = _localDateKey(now);
    final firstCompletionToday = _preferences['lastChallengeDate'] != todayKey;
    setState(() {
      _nextArtworkNumber++;
      artworks.insert(0, artwork);
    });
    _recordCreation(now);
    if (firstCompletionToday) {
      setState(() {
        _creationStars += 2;
        _preferences['creationStars'] = _creationStars;
        _preferences['lastChallengeDate'] = todayKey;
        _preferences['challengeCount'] =
            ((_preferences['challengeCount'] as num?)?.toInt() ?? 0) + 1;
      });
      await widget.store.savePreferences(_preferences);
    }
  }

  Future<void> _addLessonArtwork(
    DrawingLesson lesson,
    Uint8List pngBytes,
  ) async {
    final now = DateTime.now();
    final id = 'lesson-${lesson.id}-${now.microsecondsSinceEpoch}';
    final artwork = GalleryArtwork(
      id: id,
      title: '课程作品 · ${lesson.title}',
      createdLabel: '刚刚',
      createdAt: now,
      color: lesson.color,
      pngBytes: pngBytes,
      isUserCreated: true,
      source: 'lesson',
      lessonId: lesson.id,
    );
    await widget.store.saveArtwork(_storedArtworkFromGallery(artwork));
    if (!mounted) return;
    setState(() {
      _nextArtworkNumber++;
      artworks.insert(0, artwork);
    });
    _recordCreation(now);
  }

  void _updateLessonProgress(String lessonId, int completedSteps) {
    setState(() => _lessonProgress[lessonId] = completedSteps);
    _ignoreStorageError(widget.store.saveLessonProgress(_lessonProgress));
  }

  void _toggleArtworkFavorite(String id) {
    final index = artworks.indexWhere((artwork) => artwork.id == id);
    if (index < 0) return;
    final updated = artworks[index].copyWith(
      isFavorite: !artworks[index].isFavorite,
    );
    setState(() => artworks[index] = updated);
    if (updated.isUserCreated) {
      _ignoreStorageError(
        widget.store.updateArtwork(_storedArtworkFromGallery(updated)),
      );
    }
  }

  void _renameArtwork(String id, String title) {
    final index = artworks.indexWhere((artwork) => artwork.id == id);
    if (index < 0) return;
    final updated = artworks[index].copyWith(title: title);
    setState(() => artworks[index] = updated);
    if (updated.isUserCreated) {
      _ignoreStorageError(
        widget.store.updateArtwork(_storedArtworkFromGallery(updated)),
      );
    }
  }

  void _deleteArtwork(String id) {
    setState(() => artworks.removeWhere((artwork) => artwork.id == id));
    _ignoreStorageError(widget.store.deleteArtwork(id));
  }

  GalleryArtwork _galleryArtworkFromStored(StoredArtwork stored) =>
      GalleryArtwork(
        id: stored.id,
        title: stored.title,
        createdLabel: _relativeDate(stored.createdAt),
        createdAt: stored.createdAt,
        color: Color(stored.backgroundColor),
        pngBytes: stored.pngBytes,
        isFavorite: stored.isFavorite,
        isUserCreated: true,
        source: stored.source,
        lessonId: stored.lessonId,
        replayData: stored.replayData,
      );

  StoredArtwork _storedArtworkFromGallery(GalleryArtwork artwork) =>
      StoredArtwork(
        id: artwork.id,
        title: artwork.title,
        createdAt: artwork.createdAt ?? DateTime.now(),
        fileName: '${artwork.id}.png',
        isFavorite: artwork.isFavorite,
        source: artwork.source,
        backgroundColor: artwork.color.toARGB32(),
        pngBytes: artwork.pngBytes!,
        lessonId: artwork.lessonId,
        replayData: artwork.replayData,
      );

  String _relativeDate(DateTime createdAt) {
    final difference = DateTime.now().difference(createdAt.toLocal());
    if (difference.inMinutes < 2) return '刚刚';
    if (difference.inHours < 24) return '${difference.inHours} 小时前';
    if (difference.inDays == 1) return '昨天';
    if (difference.inDays < 7) return '${difference.inDays} 天前';
    return '${createdAt.month} 月 ${createdAt.day} 日';
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet =
            constraints.biggest.shortestSide >= 600 &&
            constraints.maxHeight >= 700;
        final content = switch (tab) {
          StudioTab.home => Dashboard(
            artworks: artworks,
            streak: _streak,
            creationStars: _creationStars,
            challengeCompletedToday:
                _preferences['lastChallengeDate'] ==
                _localDateKey(DateTime.now()),
            onOpen: (next) => setState(() {
              if (next == StudioTab.draw) _editingArtwork = null;
              tab = next;
            }),
            onLanguageToggle: () => _toggleLanguage(context),
          ),
          StudioTab.draw => DrawPage(
            onBack: () => setState(() => tab = StudioTab.home),
            onSaved: _addArtwork,
            onUpdated: _updateArtworkDrawing,
            store: widget.store,
            editingArtwork: _editingArtwork,
          ),
          StudioTab.coloring => ColoringPage(
            onBack: () => setState(() => tab = StudioTab.home),
            onSaved: _addColoringArtwork,
          ),
          StudioTab.challenge => DailyChallengePage(
            challenge: _challengeForDate(DateTime.now()),
            onBack: () => setState(() => tab = StudioTab.home),
            onSaved: _addChallengeArtwork,
            store: widget.store,
            audio: _audio,
            soundEnabled: _soundEnabled,
            rewardClaimedToday:
                _preferences['lastChallengeDate'] ==
                _localDateKey(DateTime.now()),
          ),
          StudioTab.lessons => LessonsPage(
            onBack: () => setState(() => tab = StudioTab.home),
            progress: _lessonProgress,
            onProgress: _updateLessonProgress,
            onArtworkSaved: _addLessonArtwork,
            store: widget.store,
            audio: _audio,
            soundEnabled: _soundEnabled,
            ageGroup: _ageGroup,
            difficulty: _difficulty,
          ),
          StudioTab.gallery => GalleryPage(
            artworks: artworks,
            onBack: () => setState(() => tab = StudioTab.home),
            onCreateNew: () => setState(() {
              _editingArtwork = null;
              tab = StudioTab.draw;
            }),
            onEditArtwork: _editArtwork,
            onToggleFavorite: _toggleArtworkFavorite,
            onRename: _renameArtwork,
            onDelete: _deleteArtwork,
          ),
          StudioTab.animation => AnimationPage(
            onBack: () => setState(() => tab = StudioTab.home),
            artworks: artworks,
            audio: _audio,
            store: widget.store,
            onDirectorPremiere: _recordDirectorPremiere,
          ),
          StudioTab.parent => ParentPage(
            onBack: () => setState(() => tab = StudioTab.home),
            usageSeconds: _usageSeconds,
            artworkCount: artworks.where((item) => item.isUserCreated).length,
            favoriteCount: artworks.where((item) => item.isFavorite).length,
            completedLessons: _drawingLessons
                .where(
                  (lesson) =>
                      (_lessonProgress[lesson.id] ?? 0) >= lesson.steps.length,
                )
                .length,
            soundEnabled: _soundEnabled,
            ageGroup: _ageGroup,
            difficulty: _difficulty,
            localeMode: _localeMode,
            onSoundChanged: (value) {
              _soundEnabled = value;
              _savePreference('soundEnabled', value);
              unawaited(_audio.setSoundEnabled(value));
            },
            onAgeChanged: (value) {
              _ageGroup = _normalizeAgeGroup(value);
              _savePreference('ageGroup', _ageGroup);
            },
            onDifficultyChanged: (value) {
              _difficulty = value;
              _savePreference('difficulty', value);
            },
            onLocaleModeChanged: _setLocaleMode,
          ),
        };

        return Scaffold(
          backgroundColor: _bg,
          bottomNavigationBar: isTablet
              ? null
              : StudioBottomNav(
                  selected: tab,
                  onSelect: (next) => setState(() {
                    if (next == StudioTab.draw) _editingArtwork = null;
                    tab = next;
                  }),
                ),
          body: StoryScaffoldBackdrop(
            child: SafeArea(
              child: Row(
                children: [
                  if (isTablet)
                    StudioRail(
                      selected: tab,
                      onSelect: (next) => setState(() {
                        if (next == StudioTab.draw) _editingArtwork = null;
                        tab = next;
                      }),
                      onLanguageToggle: () => _toggleLanguage(context),
                    ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isTablet ? 1080 : 520,
                        ),
                        child: content,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class StudioRail extends StatelessWidget {
  const StudioRail({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onLanguageToggle,
  });

  final StudioTab selected;
  final ValueChanged<StudioTab> onSelect;
  final VoidCallback onLanguageToggle;

  @override
  Widget build(BuildContext context) {
    final effectiveSelected = switch (selected) {
      StudioTab.coloring => StudioTab.draw,
      StudioTab.challenge => StudioTab.home,
      _ => selected,
    };
    final items = [
      (StudioTab.home, Icons.home_rounded, '首页'),
      (StudioTab.draw, Icons.palette_rounded, '画画'),
      (StudioTab.lessons, Icons.menu_book_rounded, '课程'),
      (StudioTab.gallery, Icons.photo_library_rounded, '作品集'),
      (StudioTab.animation, Icons.auto_awesome_rounded, '动画'),
    ];
    return Container(
      width: 96,
      color: Colors.white.withValues(alpha: .56),
      child: Column(
        children: [
          const SizedBox(height: 18),
          const StudioBuddy(size: 58),
          const SizedBox(height: 14),
          for (final item in items)
            NavPill(
              icon: item.$2,
              label: item.$3,
              selected: effectiveSelected == item.$1,
              onTap: () => onSelect(item.$1),
            ),
          const Spacer(),
          NavPill(
            icon: Icons.translate_rounded,
            label: context.languageToggleLabel,
            selected: false,
            onTap: onLanguageToggle,
          ),
          NavPill(
            icon: Icons.verified_user_outlined,
            label: '家长',
            selected: selected == StudioTab.parent,
            onTap: () => onSelect(StudioTab.parent),
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }
}

class NavPill extends StatelessWidget {
  const NavPill({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Container(
          width: 72,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFFFE3DC) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              Icon(icon, color: selected ? _orange : _brown, size: 28),
              const SizedBox(height: 4),
              LocalizedText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? _orange : _brown,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StudioBottomNav extends StatelessWidget {
  const StudioBottomNav({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final StudioTab selected;
  final ValueChanged<StudioTab> onSelect;

  @override
  Widget build(BuildContext context) {
    final items = [
      (StudioTab.home, Icons.home_rounded, '首页'),
      (StudioTab.draw, Icons.palette_rounded, '画画'),
      (StudioTab.lessons, Icons.menu_book_rounded, '课程'),
      (StudioTab.gallery, Icons.photo_library_rounded, '作品集'),
      (StudioTab.animation, Icons.auto_awesome_rounded, '动画'),
    ];
    final effectiveSelected = switch (selected) {
      StudioTab.coloring => StudioTab.draw,
      StudioTab.challenge => StudioTab.home,
      _ => selected,
    };
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFEADBC7))),
      ),
      child: NavigationBar(
        height: 76,
        backgroundColor: Colors.white,
        selectedIndex: math.max(
          0,
          items.indexWhere((item) => item.$1 == effectiveSelected),
        ),
        onDestinationSelected: (index) => onSelect(items[index].$1),
        indicatorColor: const Color(0xFFFFE4DD),
        destinations: [
          for (final item in items)
            NavigationDestination(
              icon: Icon(item.$2, color: _brown),
              selectedIcon: Icon(item.$2, color: _orange),
              label: context.tr(item.$3),
            ),
        ],
      ),
    );
  }
}

class LittleArtistOnboarding extends StatefulWidget {
  const LittleArtistOnboarding({super.key});

  @override
  State<LittleArtistOnboarding> createState() => _LittleArtistOnboardingState();
}

class _LittleArtistOnboardingState extends State<LittleArtistOnboarding> {
  int _page = 0;

  static const _pages = [
    ('🎨', '欢迎来到小小画室', '自由画画、趣味涂色和分步课程，都可以离线使用。'),
    ('✨', '每次创作都有惊喜', '完成作品会获得创作星星，还能让自己的画跳舞、飞行和回放。'),
    ('🛡️', '专为孩子安心设计', '没有广告和外部链接；语音提示、年龄推荐都由家长管理。'),
  ];

  @override
  Widget build(BuildContext context) {
    final page = _pages[_page];
    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(30, 28, 30, 16),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LocalizedText(page.$1, style: const TextStyle(fontSize: 72)),
            const SizedBox(height: 12),
            LocalizedText(
              page.$2,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            LocalizedText(
              page.$3,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: _muted,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < _pages.length; index++)
                  Container(
                    width: index == _page ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: index == _page ? _orange : const Color(0xFFE4D7CB),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        if (_page > 0)
          TextButton(
            onPressed: () => setState(() => _page--),
            child: const LocalizedText('上一步'),
          ),
        FilledButton(
          key: const ValueKey('onboarding-next'),
          onPressed: () {
            if (_page == _pages.length - 1) {
              Navigator.pop(context);
            } else {
              setState(() => _page++);
            }
          },
          child: LocalizedText(_page == _pages.length - 1 ? '开始创作' : '下一步'),
        ),
      ],
    );
  }
}

class Dashboard extends StatelessWidget {
  const Dashboard({
    super.key,
    required this.artworks,
    required this.streak,
    required this.creationStars,
    required this.challengeCompletedToday,
    required this.onOpen,
    required this.onLanguageToggle,
  });

  final List<GalleryArtwork> artworks;
  final int streak;
  final int creationStars;
  final bool challengeCompletedToday;
  final ValueChanged<StudioTab> onOpen;
  final VoidCallback onLanguageToggle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = constraints.maxWidth >= 820;
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            isTablet ? 26 : 20,
            isTablet ? 20 : 24,
            isTablet ? 28 : 0,
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HeroGreeting(
                streak: streak,
                creationStars: creationStars,
                onParent: () => onOpen(StudioTab.parent),
                onLanguageToggle: onLanguageToggle,
              ),
              SizedBox(height: isTablet ? 30 : 42),
              LocalizedText(
                '今天想做什么？',
                style: TextStyle(
                  fontSize: isTablet ? 22 : 34,
                  fontWeight: FontWeight.w900,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 18),
              GridView.count(
                crossAxisCount: isTablet ? 3 : 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: isTablet ? 18 : 20,
                crossAxisSpacing: isTablet ? 18 : 20,
                childAspectRatio: isTablet ? 1.75 : .98,
                children: [
                  ActionTile(
                    title: '自由画画',
                    subtitle: '随心创作',
                    icon: Icons.palette_rounded,
                    iconColor: _orange,
                    color: _peach,
                    onTap: () => onOpen(StudioTab.draw),
                  ),
                  ActionTile(
                    title: '涂色乐园',
                    subtitle: '放心涂，不出界',
                    icon: Icons.format_color_fill_rounded,
                    iconColor: const Color(0xFF235E8F),
                    color: const Color(0xFFD8EEFF),
                    onTap: () => onOpen(StudioTab.coloring),
                  ),
                  ActionTile(
                    title: '跟着学画',
                    subtitle: '一步一步学',
                    icon: Icons.menu_book_rounded,
                    iconColor: const Color(0xFF07523E),
                    color: _mint,
                    onTap: () => onOpen(StudioTab.lessons),
                  ),
                  ActionTile(
                    key: const ValueKey('daily-challenge-home'),
                    title: '今日挑战',
                    subtitle: challengeCompletedToday
                        ? '今天已完成，明天再来'
                        : _challengeForDate(DateTime.now()).title,
                    icon: Icons.emoji_events_rounded,
                    iconColor: const Color(0xFF8A5310),
                    color: const Color(0xFFFFE4A6),
                    onTap: () => onOpen(StudioTab.challenge),
                  ),
                  ActionTile(
                    title: '我的作品集',
                    subtitle: '你的画作',
                    icon: Icons.photo_library_rounded,
                    iconColor: const Color(0xFF5D3F9D),
                    color: const Color(0xFFE8DEFF),
                    onTap: () => onOpen(StudioTab.gallery),
                  ),
                  ActionTile(
                    title: '动画故事',
                    subtitle: '让画动起来',
                    icon: Icons.auto_awesome_rounded,
                    iconColor: const Color(0xFF5B285F),
                    color: _rose,
                    onTap: () => onOpen(StudioTab.animation),
                  ),
                ],
              ),
              SizedBox(height: isTablet ? 32 : 34),
              Row(
                children: [
                  Expanded(
                    child: LocalizedText(
                      '最近画的',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isTablet ? 21 : 32,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => onOpen(StudioTab.gallery),
                    child: const LocalizedText(
                      '查看全部',
                      style: TextStyle(
                        color: _orange,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: isTablet ? 180 : 250,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: math.min(artworks.length, 6),
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 16),
                  itemBuilder: (context, index) =>
                      RecentCard(artwork: artworks[index], compact: isTablet),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class HeroGreeting extends StatelessWidget {
  const HeroGreeting({
    super.key,
    required this.streak,
    required this.creationStars,
    required this.onParent,
    required this.onLanguageToggle,
  });

  final int streak;
  final int creationStars;
  final VoidCallback onParent;
  final VoidCallback onLanguageToggle;

  @override
  Widget build(BuildContext context) {
    return StoryPaper(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      borderRadius: 44,
      color: StudioVisuals.paper,
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              const StudioBuddy(size: 88),
              Positioned(
                right: -4,
                top: -8,
                child: _Dot(color: const Color(0xFFFFDD78), size: 16),
              ),
              Positioned(
                left: 10,
                bottom: -8,
                child: _Dot(color: const Color(0xFFE6B4EF), size: 14),
              ),
            ],
          ),
          const SizedBox(width: 18),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocalizedText(
                  '你好，',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                LocalizedText(
                  '米娅!',
                  style: TextStyle(
                    fontSize: 34,
                    height: 1.05,
                    fontWeight: FontWeight.w900,
                    color: _ink,
                  ),
                ),
              ],
            ),
          ),
          if (streak > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: _butter,
                borderRadius: BorderRadius.circular(99),
              ),
              child: LocalizedText(
                '⭐ $creationStars · 🔥 $streak 天',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFF2E9DE),
              foregroundColor: _ink,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            ),
            onPressed: onLanguageToggle,
            icon: const Icon(Icons.translate_rounded),
            label: LocalizedText(
              context.languageToggleLabel,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 12),
          IconButton.filledTonal(
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFFF2E9DE),
              foregroundColor: _brown,
            ),
            onPressed: onParent,
            icon: const Icon(Icons.verified_user_outlined),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class ActionTile extends StatelessWidget {
  const ActionTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 210;
        return StoryPaper(
          color: color,
          borderRadius: 36,
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(36),
            child: InkWell(
              borderRadius: BorderRadius.circular(36),
              onTap: onTap,
              child: Padding(
                padding: EdgeInsets.all(compact ? 16 : 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: compact ? 22 : 31,
                      backgroundColor: Colors.white,
                      child: Icon(
                        icon,
                        color: iconColor,
                        size: compact ? 24 : 32,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LocalizedText(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 18 : 25,
                            fontWeight: FontWeight.w900,
                            color: _ink,
                          ),
                        ),
                        SizedBox(height: compact ? 2 : 5),
                        LocalizedText(
                          subtitle,
                          maxLines: compact ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 12 : 17,
                            color: _muted,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

String _artworkSourceLabel(GalleryArtwork artwork) {
  if (!artwork.isUserCreated) return '示例作品';
  return switch (artwork.source) {
    'lesson' => '课程作品',
    'coloring' => '涂色作品',
    'challenge' => '挑战作品',
    _ => '自由创作',
  };
}

class RecentCard extends StatelessWidget {
  const RecentCard({super.key, required this.artwork, this.compact = false});

  final GalleryArtwork artwork;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 160 : 258,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(34),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: ColoredBox(
                color: artwork.color,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: artwork.pngBytes != null
                      ? Image.memory(artwork.pngBytes!, fit: BoxFit.contain)
                      : CustomPaint(
                          painter: SketchPainter(
                            artwork.kind ?? SketchKind.sun,
                          ),
                          child: const SizedBox.expand(),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          LocalizedText(
            artwork.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: compact ? 14 : 23,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class SketchPainter extends CustomPainter {
  SketchPainter(this.kind);
  final SketchKind kind;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    switch (kind) {
      case SketchKind.sun:
        final p = Paint()..color = const Color(0xFFFFB45E);
        canvas.drawCircle(c, size.shortestSide * .24, p);
        final ray = Paint()
          ..color = const Color(0xFFFF805F)
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round;
        for (var i = 0; i < 8; i++) {
          final a = i * math.pi / 4;
          canvas.drawLine(
            c + Offset(math.cos(a), math.sin(a)) * size.shortestSide * .36,
            c + Offset(math.cos(a), math.sin(a)) * size.shortestSide * .48,
            ray,
          );
        }
      case SketchKind.house:
        canvas.drawRect(
          Rect.fromCenter(
            center: c + const Offset(0, 18),
            width: size.width * .42,
            height: size.height * .36,
          ),
          Paint()..color = const Color(0xFF7ED3CE),
        );
        final roof = Path()
          ..moveTo(c.dx - size.width * .28, c.dy)
          ..lineTo(c.dx, c.dy - size.height * .28)
          ..lineTo(c.dx + size.width * .28, c.dy)
          ..close();
        canvas.drawPath(roof, Paint()..color = const Color(0xFF56B5E8));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: c + Offset(0, size.height * .2),
              width: 34,
              height: 58,
            ),
            const Radius.circular(8),
          ),
          Paint()..color = Colors.white,
        );
      case SketchKind.cat:
        final p = Paint()..color = const Color(0xFFFF8D86);
        canvas.drawCircle(c, size.shortestSide * .25, p);
        final leftEar = Path()
          ..moveTo(c.dx - 35, c.dy - 20)
          ..lineTo(c.dx - 55, c.dy - 62)
          ..lineTo(c.dx - 8, c.dy - 42)
          ..close();
        final rightEar = Path()
          ..moveTo(c.dx + 35, c.dy - 20)
          ..lineTo(c.dx + 55, c.dy - 62)
          ..lineTo(c.dx + 8, c.dy - 42)
          ..close();
        canvas.drawPath(leftEar, p);
        canvas.drawPath(rightEar, p);
        canvas.drawCircle(c + const Offset(-20, -4), 5, Paint()..color = _ink);
        canvas.drawCircle(c + const Offset(20, -4), 5, Paint()..color = _ink);
        canvas.drawArc(
          Rect.fromCenter(
            center: c + const Offset(0, 16),
            width: 42,
            height: 24,
          ),
          0,
          math.pi,
          false,
          Paint()
            ..color = _ink
            ..strokeWidth = 4
            ..style = PaintingStyle.stroke,
        );
      case SketchKind.rocket:
        final body = Path()
          ..moveTo(c.dx, c.dy - size.height * .34)
          ..quadraticBezierTo(c.dx + 36, c.dy - 4, c.dx + 18, c.dy + 54)
          ..lineTo(c.dx - 18, c.dy + 54)
          ..quadraticBezierTo(
            c.dx - 36,
            c.dy - 4,
            c.dx,
            c.dy - size.height * .34,
          )
          ..close();
        canvas.drawPath(body, Paint()..color = const Color(0xFF82A8FF));
        canvas.drawCircle(
          c + const Offset(0, -22),
          13,
          Paint()..color = Colors.white,
        );
        canvas.drawPath(
          Path()
            ..moveTo(c.dx - 18, c.dy + 42)
            ..lineTo(c.dx - 52, c.dy + 72)
            ..lineTo(c.dx - 8, c.dy + 60)
            ..close(),
          Paint()..color = const Color(0xFF8D8AF9),
        );
        canvas.drawPath(
          Path()
            ..moveTo(c.dx + 18, c.dy + 42)
            ..lineTo(c.dx + 52, c.dy + 72)
            ..lineTo(c.dx + 8, c.dy + 60)
            ..close(),
          Paint()..color = const Color(0xFF8D8AF9),
        );
    }
  }

  @override
  bool shouldRepaint(covariant SketchPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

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

const _coloringPaperColor = Colors.white;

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

class _ColoringRegion {
  const _ColoringRegion(this.path, this.baseColor);

  final Path path;
  final Color baseColor;
}

List<_ColoringRegion> _coloringRegions(ColoringTemplate template) {
  Path oval(double left, double top, double right, double bottom) =>
      Path()..addOval(Rect.fromLTRB(left, top, right, bottom));

  switch (template) {
    case ColoringTemplate.butterfly:
      return [
        _ColoringRegion(
          Path()
            ..moveTo(288, 210)
            ..cubicTo(235, 66, 70, 58, 85, 190)
            ..cubicTo(92, 257, 184, 269, 288, 240)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(312, 210)
            ..cubicTo(365, 66, 530, 58, 515, 190)
            ..cubicTo(508, 257, 416, 269, 312, 240)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(286, 238)
            ..cubicTo(170, 232, 88, 286, 118, 360)
            ..cubicTo(149, 410, 246, 350, 292, 270)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(314, 238)
            ..cubicTo(430, 232, 512, 286, 482, 360)
            ..cubicTo(451, 410, 354, 350, 308, 270)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        _ColoringRegion(oval(275, 126, 325, 350), const Color(0xFFFFA45B)),
        _ColoringRegion(oval(155, 135, 215, 195), Colors.white),
        _ColoringRegion(oval(385, 135, 445, 195), Colors.white),
      ];
    case ColoringTemplate.rabbit:
      return [
        _ColoringRegion(oval(210, 190, 390, 425), const Color(0xFFD8EEFF)),
        _ColoringRegion(oval(190, 90, 410, 305), const Color(0xFFFFF4EA)),
        _ColoringRegion(oval(215, 15, 285, 165), const Color(0xFFFFD8D0)),
        _ColoringRegion(oval(315, 15, 385, 165), const Color(0xFFFFD8D0)),
        _ColoringRegion(oval(245, 235, 355, 390), const Color(0xFFFFF9F0)),
        _ColoringRegion(oval(175, 345, 275, 425), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(325, 345, 425, 425), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(216, 210, 260, 250), const Color(0xFFFFB6B1)),
        _ColoringRegion(oval(340, 210, 384, 250), const Color(0xFFFFB6B1)),
      ];
    case ColoringTemplate.pony:
      return [
        _ColoringRegion(oval(150, 150, 445, 335), const Color(0xFFFFE2B8)),
        _ColoringRegion(oval(72, 92, 245, 250), const Color(0xFFFFE2B8)),
        _ColoringRegion(oval(52, 165, 175, 245), const Color(0xFFFFD8D0)),
        _ColoringRegion(
          Path()
            ..moveTo(116, 105)
            ..cubicTo(155, 35, 245, 65, 252, 177)
            ..cubicTo(215, 135, 184, 130, 142, 154)
            ..close(),
          const Color(0xFFFF9D77),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(425, 185)
            ..cubicTo(540, 130, 558, 225, 472, 276)
            ..cubicTo(530, 265, 548, 310, 463, 323)
            ..close(),
          const Color(0xFFFF9D77),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(190, 305)
            ..lineTo(245, 305)
            ..lineTo(235, 425)
            ..lineTo(180, 425)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(350, 305)
            ..lineTo(405, 305)
            ..lineTo(420, 425)
            ..lineTo(365, 425)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(155, 102)
            ..lineTo(170, 36)
            ..lineTo(212, 105)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        _ColoringRegion(oval(245, 178, 365, 275), const Color(0xFFD2F2DC)),
      ];
    case ColoringTemplate.penguin:
      return [
        _ColoringRegion(oval(185, 35, 415, 415), const Color(0xFF7E89A6)),
        _ColoringRegion(
          Path()
            ..moveTo(205, 155)
            ..cubicTo(115, 210, 120, 345, 220, 325)
            ..close(),
          const Color(0xFF8C9ABA),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(395, 155)
            ..cubicTo(485, 210, 480, 345, 380, 325)
            ..close(),
          const Color(0xFF8C9ABA),
        ),
        _ColoringRegion(oval(225, 145, 375, 395), const Color(0xFFFFF7E9)),
        _ColoringRegion(
          Path()
            ..moveTo(270, 160)
            ..lineTo(330, 160)
            ..lineTo(300, 205)
            ..close(),
          const Color(0xFFFFB347),
        ),
        _ColoringRegion(oval(195, 365, 295, 425), const Color(0xFFFFC85B)),
        _ColoringRegion(oval(305, 365, 405, 425), const Color(0xFFFFC85B)),
        _ColoringRegion(oval(230, 115, 270, 150), Colors.white),
        _ColoringRegion(oval(330, 115, 370, 150), Colors.white),
      ];
    case ColoringTemplate.fish:
      return [
        _ColoringRegion(oval(105, 120, 455, 340), const Color(0xFFD8EEFF)),
        _ColoringRegion(
          Path()
            ..moveTo(438, 195)
            ..lineTo(555, 112)
            ..lineTo(535, 230)
            ..lineTo(558, 345)
            ..lineTo(438, 270)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(250, 133)
            ..quadraticBezierTo(330, 52, 387, 145)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(255, 328)
            ..quadraticBezierTo(330, 405, 390, 318)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        _ColoringRegion(oval(160, 174, 214, 228), Colors.white),
      ];
    case ColoringTemplate.flower:
      return [
        _ColoringRegion(oval(245, 45, 355, 180), const Color(0xFFFFD8D0)),
        _ColoringRegion(oval(330, 105, 455, 220), const Color(0xFFD8EEFF)),
        _ColoringRegion(oval(315, 205, 430, 325), const Color(0xFFD2F2DC)),
        _ColoringRegion(oval(170, 205, 285, 325), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(145, 105, 270, 220), const Color(0xFFF2DEE8)),
        _ColoringRegion(oval(235, 145, 365, 275), const Color(0xFFFFC85B)),
        _ColoringRegion(
          Path()
            ..moveTo(284, 275)
            ..lineTo(316, 275)
            ..lineTo(320, 430)
            ..lineTo(280, 430)
            ..close(),
          const Color(0xFF83D39C),
        ),
        _ColoringRegion(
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
        _ColoringRegion(
          Path()
            ..moveTo(300, 42)
            ..cubicTo(225, 108, 225, 270, 250, 335)
            ..lineTo(350, 335)
            ..cubicTo(375, 270, 375, 108, 300, 42)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(250, 245)
            ..lineTo(165, 345)
            ..lineTo(255, 326)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(350, 245)
            ..lineTo(435, 345)
            ..lineTo(345, 326)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        _ColoringRegion(oval(257, 140, 343, 226), const Color(0xFFFFEAB0)),
        _ColoringRegion(
          Path()
            ..moveTo(273, 335)
            ..quadraticBezierTo(300, 430, 327, 335)
            ..close(),
          const Color(0xFFFFA45B),
        ),
      ];
    case ColoringTemplate.kitten:
      return [
        _ColoringRegion(oval(205, 205, 395, 425), const Color(0xFFFFE2B8)),
        _ColoringRegion(oval(165, 72, 435, 305), const Color(0xFFFFE2B8)),
        _ColoringRegion(
          Path()
            ..moveTo(185, 125)
            ..lineTo(195, 28)
            ..lineTo(275, 92)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(325, 92)
            ..lineTo(405, 28)
            ..lineTo(415, 125)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        _ColoringRegion(oval(240, 190, 360, 275), Colors.white),
        _ColoringRegion(oval(195, 350, 285, 425), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(315, 350, 405, 425), const Color(0xFFFFEAB0)),
        _ColoringRegion(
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
        _ColoringRegion(oval(205, 215, 395, 425), const Color(0xFFD8EEFF)),
        _ColoringRegion(oval(175, 70, 425, 315), const Color(0xFFFFF4EA)),
        _ColoringRegion(
          Path()
            ..moveTo(205, 100)
            ..cubicTo(105, 65, 95, 220, 185, 255)
            ..cubicTo(225, 210, 238, 145, 205, 100)
            ..close(),
          const Color(0xFFFFC58F),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(395, 100)
            ..cubicTo(495, 65, 505, 220, 415, 255)
            ..cubicTo(375, 210, 362, 145, 395, 100)
            ..close(),
          const Color(0xFFFFC58F),
        ),
        _ColoringRegion(oval(235, 190, 365, 285), Colors.white),
        _ColoringRegion(oval(208, 125, 282, 205), const Color(0xFFD8EEFF)),
        _ColoringRegion(oval(315, 350, 410, 425), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(190, 350, 285, 425), const Color(0xFFFFEAB0)),
      ];
    case ColoringTemplate.dinosaur:
      return [
        _ColoringRegion(oval(120, 145, 435, 345), const Color(0xFFD2F2DC)),
        _ColoringRegion(oval(360, 88, 525, 235), const Color(0xFFD2F2DC)),
        _ColoringRegion(
          Path()
            ..moveTo(145, 185)
            ..cubicTo(65, 165, 30, 115, 48, 82)
            ..cubicTo(105, 138, 165, 143, 205, 190)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(170, 315)
            ..lineTo(245, 315)
            ..lineTo(225, 425)
            ..lineTo(165, 425)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(330, 315)
            ..lineTo(400, 310)
            ..lineTo(420, 425)
            ..lineTo(360, 425)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        _ColoringRegion(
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
        _ColoringRegion(oval(235, 205, 315, 280), const Color(0xFFD8EEFF)),
      ];
    case ColoringTemplate.turtle:
      return [
        _ColoringRegion(oval(125, 90, 445, 340), const Color(0xFFD2F2DC)),
        _ColoringRegion(oval(415, 175, 545, 280), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(105, 285, 225, 380), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(335, 285, 455, 380), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(120, 65, 230, 155), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(345, 65, 455, 155), const Color(0xFFFFEAB0)),
        _ColoringRegion(
          Path()
            ..moveTo(130, 205)
            ..lineTo(55, 235)
            ..lineTo(135, 265)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        _ColoringRegion(oval(185, 130, 300, 250), const Color(0xFFFFD8D0)),
        _ColoringRegion(oval(285, 165, 395, 285), const Color(0xFFD8EEFF)),
      ];
    case ColoringTemplate.owl:
      return [
        _ColoringRegion(oval(170, 55, 430, 415), const Color(0xFFFFE2B8)),
        _ColoringRegion(
          Path()
            ..moveTo(205, 175)
            ..cubicTo(105, 220, 145, 355, 230, 330)
            ..close(),
          const Color(0xFFFFD8D0),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(395, 175)
            ..cubicTo(495, 220, 455, 355, 370, 330)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        _ColoringRegion(oval(195, 105, 305, 220), Colors.white),
        _ColoringRegion(oval(295, 105, 405, 220), Colors.white),
        _ColoringRegion(
          Path()
            ..moveTo(275, 205)
            ..lineTo(325, 205)
            ..lineTo(300, 250)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        _ColoringRegion(oval(225, 240, 375, 380), const Color(0xFFFFF4EA)),
        _ColoringRegion(oval(195, 380, 285, 430), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(315, 380, 405, 430), const Color(0xFFFFEAB0)),
      ];
    case ColoringTemplate.whale:
      return [
        _ColoringRegion(oval(70, 135, 470, 345), const Color(0xFFD8EEFF)),
        _ColoringRegion(
          Path()
            ..moveTo(445, 205)
            ..cubicTo(500, 115, 575, 135, 535, 225)
            ..cubicTo(585, 290, 500, 325, 450, 260)
            ..close(),
          const Color(0xFFD8EEFF),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(270, 270)
            ..quadraticBezierTo(350, 390, 410, 285)
            ..close(),
          const Color(0xFFD2F2DC),
        ),
        _ColoringRegion(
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
        _ColoringRegion(
          Path()
            ..moveTo(300, 92)
            ..cubicTo(120, 95, 105, 355, 300, 395)
            ..close(),
          const Color(0xFFFF6B53),
        ),
        _ColoringRegion(
          Path()
            ..moveTo(300, 92)
            ..cubicTo(480, 95, 495, 355, 300, 395)
            ..close(),
          const Color(0xFFFF6B53),
        ),
        _ColoringRegion(oval(215, 42, 385, 170), const Color(0xFF8A6D5E)),
        _ColoringRegion(oval(190, 150, 245, 205), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(355, 150, 410, 205), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(165, 250, 225, 310), const Color(0xFFD8EEFF)),
        _ColoringRegion(oval(375, 250, 435, 310), const Color(0xFFD8EEFF)),
      ];
    case ColoringTemplate.snail:
      return [
        _ColoringRegion(
          Path()
            ..moveTo(210, 280)
            ..cubicTo(315, 255, 390, 290, 460, 285)
            ..cubicTo(540, 280, 555, 355, 475, 375)
            ..lineTo(155, 375)
            ..cubicTo(100, 370, 105, 320, 210, 280)
            ..close(),
          const Color(0xFFFFEAB0),
        ),
        _ColoringRegion(oval(95, 65, 365, 335), const Color(0xFFFFD8D0)),
        _ColoringRegion(oval(155, 125, 305, 275), const Color(0xFFD8EEFF)),
        _ColoringRegion(oval(410, 180, 535, 310), const Color(0xFFFFEAB0)),
        _ColoringRegion(oval(425, 138, 465, 180), Colors.white),
        _ColoringRegion(oval(500, 138, 540, 180), Colors.white),
      ];
  }
}

class ColoringPage extends StatefulWidget {
  const ColoringPage({super.key, required this.onBack, required this.onSaved});

  final VoidCallback onBack;
  final Future<void> Function(String title, Uint8List pngBytes) onSaved;

  @override
  State<ColoringPage> createState() => _ColoringPageState();
}

class _ColoringPageState extends State<ColoringPage> {
  final _canvasKey = GlobalKey();
  final Map<ColoringTemplate, Map<int, Color>> _fills = {};
  ColoringTemplate _template = ColoringTemplate.butterfly;
  Color _selectedColor = _orange;
  bool _saving = false;

  Map<int, Color> get _currentFills =>
      _fills.putIfAbsent(_template, () => <int, Color>{});

  void _fillAt(Offset localPosition) {
    final renderBox = _canvasKey.currentContext?.findRenderObject();
    if (renderBox is! RenderBox || !renderBox.hasSize) return;
    final point = Offset(
      localPosition.dx * 600 / renderBox.size.width,
      localPosition.dy * 440 / renderBox.size.height,
    );
    final regions = _coloringRegions(_template);
    for (var index = regions.length - 1; index >= 0; index--) {
      if (regions[index].path.contains(point)) {
        setState(() => _currentFills[index] = _selectedColor);
        return;
      }
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final boundary = _canvasKey.currentContext?.findRenderObject();
      if (boundary is! RenderRepaintBoundary) return;
      final image = await boundary.toImage(
        pixelRatio: AppConstants.exportPixelRatio,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('无法生成涂色作品');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await widget.onSaved(_template.title, bytes);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const LocalizedText('🌟', style: TextStyle(fontSize: 48)),
          title: const LocalizedText('太棒啦！'),
          content: LocalizedText('「${_template.title}」已经保存到作品集，获得一颗创作星星！'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const LocalizedText('继续创作'),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: LocalizedText('保存失败，请检查设备存储空间')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: '涂色乐园',
      onBack: widget.onBack,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 800;
          final picker = ColoringTemplatePicker(
            selected: _template,
            horizontal: !isWide,
            onSelected: (template) => setState(() => _template = template),
          );
          final palette = ColoringPalette(
            selected: _selectedColor,
            horizontal: !isWide,
            saving: _saving,
            onSelected: (color) => setState(() => _selectedColor = color),
            onUndo: _currentFills.isEmpty
                ? null
                : () => setState(
                    () => _currentFills.remove(_currentFills.keys.last),
                  ),
            onClear: _currentFills.isEmpty
                ? null
                : () => setState(_currentFills.clear),
            onSave: _save,
          );
          final canvas = RepaintBoundary(
            key: _canvasKey,
            child: GestureDetector(
              key: const ValueKey('coloring-canvas'),
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => _fillAt(details.localPosition),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: ColoredBox(
                  color: Colors.white,
                  child: CustomPaint(
                    painter: ColoringPainter(
                      template: _template,
                      fills: Map.of(_currentFills),
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
          );

          if (isWide) {
            return Row(
              children: [
                SizedBox(width: 170, child: picker),
                const SizedBox(width: 14),
                Expanded(child: canvas),
                const SizedBox(width: 14),
                SizedBox(width: 158, child: palette),
              ],
            );
          }
          return Column(
            children: [
              SizedBox(height: 70, child: picker),
              const SizedBox(height: 10),
              Expanded(child: canvas),
              const SizedBox(height: 10),
              SizedBox(height: 108, child: palette),
            ],
          );
        },
      ),
    );
  }
}

class ColoringTemplatePicker extends StatelessWidget {
  const ColoringTemplatePicker({
    super.key,
    required this.selected,
    required this.horizontal,
    required this.onSelected,
  });

  final ColoringTemplate selected;
  final bool horizontal;
  final ValueChanged<ColoringTemplate> onSelected;

  @override
  Widget build(BuildContext context) {
    Widget templateItem(ColoringTemplate template) => InkWell(
      key: ValueKey('coloring-template-${template.name}'),
      borderRadius: BorderRadius.circular(17),
      onTap: () => onSelected(template),
      child: Container(
        width: horizontal ? 76 : double.infinity,
        height: horizontal ? double.infinity : 58,
        decoration: BoxDecoration(
          color: selected == template
              ? const Color(0xFFFFE3DC)
              : const Color(0xFFF8F1E8),
          borderRadius: BorderRadius.circular(17),
          border: selected == template
              ? Border.all(color: _orange, width: 2)
              : null,
        ),
        child: horizontal
            ? Center(
                child: LocalizedText(
                  template.emoji,
                  style: const TextStyle(fontSize: 25),
                ),
              )
            : Row(
                children: [
                  const SizedBox(width: 10),
                  LocalizedText(
                    template.emoji,
                    style: const TextStyle(fontSize: 28),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LocalizedText(
                      template.title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: horizontal
          ? ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ColoringTemplate.values.length,
              separatorBuilder: (context, index) => const SizedBox(width: 7),
              itemBuilder: (context, index) =>
                  templateItem(ColoringTemplate.values[index]),
            )
          : Column(
              children: [
                const LocalizedText(
                  '选一幅画',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    itemCount: ColoringTemplate.values.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 8),
                    itemBuilder: (context, index) =>
                        templateItem(ColoringTemplate.values[index]),
                  ),
                ),
              ],
            ),
    );
  }
}

class ColoringPalette extends StatelessWidget {
  const ColoringPalette({
    super.key,
    required this.selected,
    required this.horizontal,
    required this.saving,
    required this.onSelected,
    required this.onUndo,
    required this.onClear,
    required this.onSave,
  });

  final Color selected;
  final bool horizontal;
  final bool saving;
  final ValueChanged<Color> onSelected;
  final VoidCallback? onUndo;
  final VoidCallback? onClear;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    const colors = [
      _orange,
      Color(0xFFFFA600),
      Color(0xFFFF79A8),
      Color(0xFF20B26B),
      Color(0xFF45A7E8),
      Color(0xFF8C63E8),
      Color(0xFF3A1D10),
      Color(0xFFFFFFFF),
    ];
    final colorButtons = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final color in colors)
          InkWell(
            onTap: () => onSelected(color),
            borderRadius: BorderRadius.circular(99),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected == color ? _ink : const Color(0xFFE8D9CA),
                  width: selected == color ? 3 : 1,
                ),
              ),
            ),
          ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(26),
      ),
      child: horizontal
          ? Row(
              children: [
                Expanded(child: colorButtons),
                IconButton(
                  onPressed: onUndo,
                  icon: const Icon(Icons.undo_rounded),
                ),
                IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
                FilledButton.icon(
                  onPressed: saving ? null : onSave,
                  icon: const Icon(Icons.star_rounded),
                  label: LocalizedText(saving ? '保存中' : '完成'),
                ),
              ],
            )
          : Column(
              children: [
                const LocalizedText(
                  '选颜色',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                colorButtons,
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      onPressed: onUndo,
                      icon: const Icon(Icons.undo_rounded),
                    ),
                    IconButton(
                      onPressed: onClear,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('coloring-save'),
                    onPressed: saving ? null : onSave,
                    icon: const Icon(Icons.star_rounded),
                    label: LocalizedText(saving ? '保存中…' : '完成作品'),
                  ),
                ),
              ],
            ),
    );
  }
}

class ColoringPainter extends CustomPainter {
  const ColoringPainter({required this.template, required this.fills});

  final ColoringTemplate template;
  final Map<int, Color> fills;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _coloringPaperColor);
    canvas.save();
    canvas.scale(size.width / 600, size.height / 440);
    final regions = _coloringRegions(template);
    for (var index = 0; index < regions.length; index++) {
      final region = regions[index];
      canvas.drawPath(
        region.path,
        // Keep a fresh coloring sheet white. A region only gains color after
        // the child deliberately chooses a color and taps it.
        Paint()..color = fills[index] ?? _coloringPaperColor,
      );
      canvas.drawPath(
        region.path,
        Paint()
          ..color = _ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeJoin = StrokeJoin.round,
      );
    }
    final detail = Paint()
      ..color = _ink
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
        canvas.drawCircle(const Offset(257, 183), 7, Paint()..color = _ink);
        canvas.drawCircle(const Offset(343, 183), 7, Paint()..color = _ink);
        canvas.drawPath(
          Path()
            ..moveTo(290, 215)
            ..lineTo(310, 215)
            ..lineTo(300, 229)
            ..close(),
          Paint()..color = _orange,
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
        canvas.drawCircle(const Offset(138, 143), 7, Paint()..color = _ink);
        canvas.drawCircle(const Offset(90, 202), 5, Paint()..color = _ink);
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
        canvas.drawCircle(const Offset(250, 132), 6, Paint()..color = _ink);
        canvas.drawCircle(const Offset(350, 132), 6, Paint()..color = _ink);
        canvas.drawArc(
          const Rect.fromLTRB(270, 205, 330, 252),
          0,
          math.pi,
          false,
          detail,
        );
      case ColoringTemplate.fish:
        canvas.drawCircle(const Offset(187, 201), 7, Paint()..color = _ink);
        canvas.drawArc(
          const Rect.fromLTRB(120, 220, 185, 275),
          -.8,
          1.55,
          false,
          detail,
        );
      case ColoringTemplate.flower:
        canvas.drawCircle(const Offset(275, 190), 7, Paint()..color = _ink);
        canvas.drawCircle(const Offset(325, 190), 7, Paint()..color = _ink);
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
        canvas.drawCircle(const Offset(250, 175), 7, Paint()..color = _ink);
        canvas.drawCircle(const Offset(350, 175), 7, Paint()..color = _ink);
        canvas.drawPath(
          Path()
            ..moveTo(290, 215)
            ..lineTo(310, 215)
            ..lineTo(300, 230)
            ..close(),
          Paint()..color = _orange,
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
        canvas.drawCircle(const Offset(255, 172), 7, Paint()..color = _ink);
        canvas.drawCircle(const Offset(345, 172), 7, Paint()..color = _ink);
        canvas.drawOval(
          const Rect.fromLTRB(280, 210, 320, 238),
          Paint()..color = _ink,
        );
        canvas.drawArc(
          const Rect.fromLTRB(267, 225, 333, 274),
          0,
          math.pi,
          false,
          detail,
        );
      case ColoringTemplate.dinosaur:
        canvas.drawCircle(const Offset(460, 145), 7, Paint()..color = _ink);
        canvas.drawArc(
          const Rect.fromLTRB(440, 160, 500, 205),
          0,
          math.pi,
          false,
          detail,
        );
        canvas.drawCircle(const Offset(210, 220), 6, Paint()..color = _ink);
        canvas.drawCircle(const Offset(275, 250), 6, Paint()..color = _ink);
        canvas.drawCircle(const Offset(340, 215), 6, Paint()..color = _ink);
      case ColoringTemplate.turtle:
        canvas.drawCircle(const Offset(500, 215), 7, Paint()..color = _ink);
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
        canvas.drawCircle(const Offset(250, 163), 13, Paint()..color = _ink);
        canvas.drawCircle(const Offset(350, 163), 13, Paint()..color = _ink);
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
        canvas.drawCircle(const Offset(165, 205), 8, Paint()..color = _ink);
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
        canvas.drawCircle(const Offset(215, 18), 7, Paint()..color = _ink);
        canvas.drawCircle(const Offset(385, 18), 7, Paint()..color = _ink);
        canvas.drawCircle(const Offset(265, 105), 6, Paint()..color = _ink);
        canvas.drawCircle(const Offset(335, 105), 6, Paint()..color = _ink);
      case ColoringTemplate.snail:
        canvas.drawLine(const Offset(445, 200), const Offset(445, 155), detail);
        canvas.drawLine(const Offset(515, 200), const Offset(520, 155), detail);
        canvas.drawCircle(const Offset(445, 158), 5, Paint()..color = _ink);
        canvas.drawCircle(const Offset(520, 158), 5, Paint()..color = _ink);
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

class DailyChallengePage extends StatefulWidget {
  const DailyChallengePage({
    super.key,
    required this.challenge,
    required this.onBack,
    required this.onSaved,
    required this.store,
    required this.audio,
    required this.soundEnabled,
    required this.rewardClaimedToday,
  });

  final DailyChallenge challenge;
  final VoidCallback onBack;
  final Future<void> Function(
    DailyChallenge challenge,
    Uint8List pngBytes,
    Map<String, Object?> replayData,
  )
  onSaved;
  final ArtistStore store;
  final StudioAudio audio;
  final bool soundEnabled;
  final bool rewardClaimedToday;

  @override
  State<DailyChallengePage> createState() => _DailyChallengePageState();
}

class _DailyChallengePageState extends State<DailyChallengePage> {
  final _canvasKey = GlobalKey();
  final _strokes = <DrawingStroke>[];
  final _redoStack = <DrawingStroke>[];
  final _activePointers = <int, Offset>{};
  DrawingStroke? _activeStroke;
  int? _activePointer;
  CanvasViewTransform _canvasView = const CanvasViewTransform();
  double? _gestureStartDistance;
  Offset? _gestureStartCenter;
  double _gestureStartScale = 1;
  Offset _gestureStartOffset = Offset.zero;
  DrawingTool _tool = DrawingTool.crayon;
  Color _color = _orange;
  double _width = 10;
  bool _showGuide = true;
  bool _saving = false;
  bool _rewardClaimed = false;
  late int _magicTaskIndex;
  Timer? _autosaveTimer;

  bool get _canUndo => _strokes.isNotEmpty;
  bool get _canRedo => _redoStack.isNotEmpty;
  String get _draftKey =>
      'daily-challenge-${_localDateKey(DateTime.now())}-${widget.challenge.id}';

  @override
  void initState() {
    super.initState();
    _rewardClaimed = widget.rewardClaimedToday;
    final dayIndex = DateTime.now().difference(DateTime(2024)).inDays.abs();
    _magicTaskIndex =
        (dayIndex + widget.challenge.id.length) % _challengeMagicTasks.length;
    _restoreDraft();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakPrompt());
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    if (_strokes.isNotEmpty) _ignoreStorageError(_persistDraft());
    super.dispose();
  }

  Future<void> _restoreDraft() async {
    final draft = await widget.store.loadDraft(_draftKey);
    if (!mounted || draft == null) return;
    final restored = strokesFromDraft(draft);
    setState(() {
      _strokes
        ..clear()
        ..addAll(restored);
      _magicTaskIndex =
          ((draft['magicTaskIndex'] as num?)?.toInt() ?? _magicTaskIndex).clamp(
            0,
            _challengeMagicTasks.length - 1,
          );
    });
    if (restored.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocalizedText('已恢复今天的挑战草稿'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _persistDraft() async {
    if (_strokes.isEmpty) {
      await widget.store.deleteDraft(_draftKey);
      return;
    }
    await widget.store.saveDraft(_draftKey, {
      ...draftFromStrokes(_strokes),
      'challengeId': widget.challenge.id,
      'magicTaskIndex': _magicTaskIndex,
    });
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(AppConstants.autosaveDelay, _persistDraft);
  }

  void _speakPrompt() {
    if (!widget.soundEnabled || !mounted) return;
    unawaited(
      widget.audio.speak(
        '${context.tr(widget.challenge.story)} '
        '${context.tr(widget.challenge.prompt)} '
        '${context.tr('神奇任务卡')}：'
        '${context.tr(_challengeMagicTasks[_magicTaskIndex])}',
      ),
    );
  }

  double _pressure(PointerEvent event) {
    if (event.kind != ui.PointerDeviceKind.stylus &&
        event.kind != ui.PointerDeviceKind.invertedStylus) {
      return 1;
    }
    if (event.pressureMax <= event.pressureMin) return 1;
    return ((event.pressure - event.pressureMin) /
            (event.pressureMax - event.pressureMin))
        .clamp(.35, 1.4);
  }

  bool _isPalmTouch(PointerDownEvent event) {
    if (event.kind == ui.PointerDeviceKind.stylus ||
        event.kind == ui.PointerDeviceKind.invertedStylus) {
      return false;
    }
    return event.radiusMajor >= 30 || event.radiusMinor >= 24;
  }

  Offset _toCanvasPosition(Offset localPosition) =>
      _canvasView.toCanvasPosition(localPosition);

  void _beginViewportGesture() {
    if (_activePointers.length < 2) return;
    final points = _activePointers.values.take(2).toList();
    _gestureStartDistance = (points[1] - points[0]).distance;
    _gestureStartCenter = Offset.lerp(points[0], points[1], .5);
    _gestureStartScale = _canvasView.scale;
    _gestureStartOffset = _canvasView.offset;
  }

  void _updateViewportGesture() {
    if (_activePointers.length < 2) return;
    if (_gestureStartDistance == null || _gestureStartCenter == null) {
      _beginViewportGesture();
      return;
    }
    final points = _activePointers.values.take(2).toList();
    final distance = (points[1] - points[0]).distance;
    final center = Offset.lerp(points[0], points[1], .5)!;
    setState(() {
      _canvasView = _canvasView.updateFromGesture(
        startDistance: _gestureStartDistance!,
        startCenter: _gestureStartCenter!,
        startScale: _gestureStartScale,
        startOffset: _gestureStartOffset,
        currentDistance: distance,
        currentCenter: center,
      );
    });
  }

  void _resetCanvasView() {
    setState(() {
      _canvasView = _canvasView.reset();
      _gestureStartDistance = null;
      _gestureStartCenter = null;
    });
  }

  void _startStroke(PointerDownEvent event) {
    if (_isPalmTouch(event)) return;
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length > 1) {
      if (_activeStroke != null && _activeStroke!.points.length <= 1) {
        setState(() => _strokes.remove(_activeStroke));
      } else {
        setState(() => simplifyStrokeInPlace(_activeStroke));
      }
      _activePointer = null;
      _activeStroke = null;
      _beginViewportGesture();
      return;
    }
    if (_activePointer != null) return;
    final stroke = DrawingStroke(
      tool: _tool,
      color: _tool == DrawingTool.eraser ? Colors.white : _color,
      baseWidth: _tool == DrawingTool.eraser ? _width * 2.4 : _width,
      points: [
        DrawingPoint(_toCanvasPosition(event.localPosition), _pressure(event)),
      ],
    );
    setState(() {
      _redoStack.clear();
      _strokes.add(stroke);
      if (_tool.isDiscrete) {
        _activePointer = null;
        _activeStroke = null;
      } else {
        _activePointer = event.pointer;
        _activeStroke = stroke;
      }
    });
    if (_tool.isDiscrete) _scheduleAutosave();
  }

  void _extendStroke(PointerMoveEvent event) {
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length > 1) {
      _updateViewportGesture();
      return;
    }
    if (event.pointer != _activePointer || _tool.isDiscrete) return;
    setState(
      () => _activeStroke?.points.add(
        DrawingPoint(_toCanvasPosition(event.localPosition), _pressure(event)),
      ),
    );
  }

  void _endStroke(PointerEvent event) {
    _activePointers.remove(event.pointer);
    if (_activePointers.length < 2) {
      _gestureStartDistance = null;
      _gestureStartCenter = null;
    } else {
      _beginViewportGesture();
    }
    if (event.pointer != _activePointer) return;
    setState(() => simplifyStrokeInPlace(_activeStroke));
    _activePointer = null;
    _activeStroke = null;
    _scheduleAutosave();
  }

  void _undo() {
    if (!_canUndo) return;
    setState(() => _redoStack.add(_strokes.removeLast()));
    _scheduleAutosave();
  }

  void _redo() {
    if (!_canRedo) return;
    setState(() => _strokes.add(_redoStack.removeLast()));
    _scheduleAutosave();
  }

  Future<void> _clear() async {
    if (_strokes.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocalizedText('清空挑战画布吗？'),
        content: const LocalizedText('清空后还可以使用撤销找回来。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const LocalizedText('继续画'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const LocalizedText('清空'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _redoStack
        ..clear()
        ..addAll(_strokes);
      _strokes.clear();
    });
    _scheduleAutosave();
  }

  void _shuffleMagicTask() {
    setState(
      () =>
          _magicTaskIndex = (_magicTaskIndex + 1) % _challengeMagicTasks.length,
    );
    _scheduleAutosave();
    _speakPrompt();
  }

  Future<void> _finishChallenge() async {
    if (_saving) return;
    if (_strokes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocalizedText('先画几笔，让故事继续吧！'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final earnedDailyBonus = !_rewardClaimed;
    try {
      final renderObject = _canvasKey.currentContext?.findRenderObject();
      final size = renderObject is RenderBox && renderObject.hasSize
          ? renderObject.size
          : const Size(720, 520);
      final pngBytes = await _renderDrawingPng(_strokes, size);
      final replayData = {
        ...draftFromStrokes(_strokes, canvasSize: size),
        'challengeId': widget.challenge.id,
        'magicTask': _challengeMagicTasks[_magicTaskIndex],
      };
      await widget.onSaved(widget.challenge, pngBytes, replayData);
      await widget.store.deleteDraft(_draftKey);
      _rewardClaimed = true;
      if (widget.soundEnabled && mounted) {
        unawaited(widget.audio.success(context.tr('挑战完成，想象力大爆发！')));
      }
      if (!mounted) return;
      final action = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (context) => ChallengeResultDialog(
          challenge: widget.challenge,
          strokes: List<DrawingStroke>.unmodifiable(_strokes),
          canvasSize: size,
          earnedDailyBonus: earnedDailyBonus,
        ),
      );
      if (!mounted) return;
      if (action == 'again') {
        setState(() {
          _strokes.clear();
          _redoStack.clear();
        });
      } else if (action == 'home') {
        widget.onBack();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: LocalizedText('挑战作品保存失败，请再试一次')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: '今日挑战 · ${widget.challenge.title}',
      onBack: widget.onBack,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final sideBySide =
              constraints.maxWidth >= 760 && constraints.maxHeight >= 500;
          final canvas = _buildCanvas();
          final mission = _buildMissionPanel();
          if (sideBySide) {
            return Row(
              children: [
                Expanded(child: canvas),
                const SizedBox(width: 16),
                SizedBox(width: 300, child: mission),
              ],
            );
          }
          return ListView(
            children: [
              SizedBox(
                height: math.max(350, constraints.maxHeight * .70),
                child: canvas,
              ),
              const SizedBox(height: 14),
              SizedBox(height: 520, child: mission),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCanvas() {
    const colors = [
      _orange,
      Color(0xFFFFA600),
      Color(0xFF20B26B),
      Color(0xFF45A7E8),
      Color(0xFF8C63E8),
      _ink,
    ];
    return Column(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Listener(
                  key: const ValueKey('daily-challenge-canvas'),
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _startStroke,
                  onPointerMove: _extendStroke,
                  onPointerUp: _endStroke,
                  onPointerCancel: _endStroke,
                  child: Transform.translate(
                    offset: _canvasView.offset,
                    child: Transform.scale(
                      scale: _canvasView.scale,
                      alignment: Alignment.topLeft,
                      child: CustomPaint(
                        key: _canvasKey,
                        painter: NativeCanvasPainter(
                          strokes: _strokes,
                          guide: _showGuide
                              ? ChallengeGuidePainter(widget.challenge.guide)
                              : null,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
                if (_canvasView.scale > 1.01)
                  Positioned(
                    right: 14,
                    top: 72,
                    child: Material(
                      color: const Color(0xFFFFF8D9).withValues(alpha: .94),
                      borderRadius: BorderRadius.circular(99),
                      child: IconButton(
                        key: const ValueKey('daily-challenge-reset-view'),
                        tooltip: context.tr('复位画布'),
                        onPressed: _resetCanvasView,
                        icon: const Icon(Icons.center_focus_strong_rounded),
                        color: _brown,
                      ),
                    ),
                  ),
                Positioned(
                  left: 14,
                  top: 14,
                  child: StoryPaper(
                    color: const Color(0xFFFFF8D9).withValues(alpha: .94),
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    shadow: false,
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.gesture_rounded, size: 17, color: _orange),
                        SizedBox(width: 6),
                        LocalizedText(
                          '虚线是故事开头，你画的线会保持实线',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.only(left: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .94),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const LocalizedText(
                          '显示提示',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Switch(
                          value: _showGuide,
                          activeTrackColor: _mint,
                          onChanged: (value) =>
                              setState(() => _showGuide = value),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 64,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ToolChip(
                  icon: Icons.edit_rounded,
                  selected: _tool == DrawingTool.crayon,
                  onTap: () => setState(() => _tool = DrawingTool.crayon),
                  tooltip: '蜡笔',
                ),
                const SizedBox(width: 5),
                ToolChip(
                  icon: Icons.cleaning_services_rounded,
                  selected: _tool == DrawingTool.eraser,
                  onTap: () => setState(() => _tool = DrawingTool.eraser),
                  tooltip: '橡皮',
                ),
                const SizedBox(width: 5),
                ToolChip(
                  icon: Icons.pets_rounded,
                  selected: _tool == DrawingTool.stamp,
                  onTap: () => setState(() => _tool = DrawingTool.stamp),
                  tooltip: '印章',
                ),
                const SizedBox(width: 5),
                ToolChip(
                  icon: Icons.emoji_emotions_rounded,
                  selected: _tool == DrawingTool.sticker,
                  onTap: () => setState(() => _tool = DrawingTool.sticker),
                  tooltip: '贴纸',
                ),
                const SizedBox(width: 5),
                ToolChip(
                  icon: Icons.undo_rounded,
                  selected: false,
                  onTap: _canUndo ? _undo : null,
                  tooltip: '撤销',
                ),
                const SizedBox(width: 5),
                ToolChip(
                  icon: Icons.redo_rounded,
                  selected: false,
                  onTap: _canRedo ? _redo : null,
                  tooltip: '重做',
                ),
                const SizedBox(width: 8),
                for (final color in colors) ...[
                  InkWell(
                    borderRadius: BorderRadius.circular(99),
                    onTap: () => setState(() {
                      _color = color;
                      if (_tool == DrawingTool.eraser) {
                        _tool = DrawingTool.crayon;
                      }
                    }),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _color == color && _tool != DrawingTool.eraser
                              ? _ink
                              : Colors.white,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
                SizedBox(
                  width: 110,
                  child: Slider(
                    value: _width,
                    min: 4,
                    max: 24,
                    divisions: 10,
                    activeColor: _color,
                    onChanged: (value) => setState(() => _width = value),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: context.tr('清空画布'),
                  onPressed: _strokes.isEmpty ? null : _clear,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMissionPanel() {
    final challenge = widget.challenge;
    return StoryPaper(
      color: const Color(0xFFFFFCF2),
      borderRadius: 30,
      padding: const EdgeInsets.all(18),
      child: ListView(
        children: [
          Row(
            children: [
              Expanded(
                child: BrushStrokeBadge(
                  label: context.tr('今日创意任务'),
                  icon: Icons.auto_awesome_rounded,
                  fontSize: 15,
                  color: const Color(0xFFFFE4A6),
                ),
              ),
              const SizedBox(width: 6),
              LocalizedText(
                '${DateTime.now().month} 月 ${DateTime.now().day} 日',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: LocalizedText(
              challenge.emoji,
              style: const TextStyle(fontSize: 50),
            ),
          ),
          const SizedBox(height: 6),
          LocalizedText(
            challenge.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: _ink,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          LocalizedText(
            challenge.story,
            style: const TextStyle(
              color: _muted,
              height: 1.35,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          LocalizedText(
            challenge.prompt,
            style: const TextStyle(
              color: _ink,
              height: 1.35,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFDDF4E7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lightbulb_rounded,
                  color: Color(0xFF1B7655),
                  size: 19,
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: LocalizedText(
                    challenge.hint,
                    style: const TextStyle(
                      color: Color(0xFF245C49),
                      fontSize: 12,
                      height: 1.35,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE8DEFF),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFB89EEB)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.style_rounded,
                      size: 19,
                      color: Color(0xFF5D3F9D),
                    ),
                    SizedBox(width: 7),
                    Expanded(
                      child: LocalizedText(
                        '神奇任务卡',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Color(0xFF5D3F9D),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                LocalizedText(
                  _challengeMagicTasks[_magicTaskIndex],
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: const ValueKey('challenge-shuffle-task'),
                    onPressed: _shuffleMagicTask,
                    icon: const Icon(Icons.casino_rounded, size: 18),
                    label: const LocalizedText('换一张'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LocalizedText(
            _rewardClaimed ? '再次完成可获得 1 颗星星' : '完成奖励：3 颗创意星星',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF8A5310),
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            key: const ValueKey('challenge-finish'),
            onPressed: _saving ? null : _finishChallenge,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: _orange,
            ),
            icon: Icon(
              _saving ? Icons.hourglass_top_rounded : Icons.celebration_rounded,
            ),
            label: LocalizedText(_saving ? '正在保存…' : '完成挑战'),
          ),
        ],
      ),
    );
  }
}

class ChallengeResultDialog extends StatelessWidget {
  const ChallengeResultDialog({
    super.key,
    required this.challenge,
    required this.strokes,
    required this.canvasSize,
    required this.earnedDailyBonus,
  });

  final DailyChallenge challenge;
  final List<DrawingStroke> strokes;
  final Size canvasSize;
  final bool earnedDailyBonus;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 10),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.elasticOut,
              builder: (context, value, child) => Transform.translate(
                offset: Offset(0, (1 - value) * 55),
                child: Transform.scale(scale: .55 + value * .45, child: child),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 310,
                    height: 190,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFFFD36A),
                        width: 4,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: SizedBox(
                          width: canvasSize.width,
                          height: canvasSize.height,
                          child: CustomPaint(
                            painter: NativeCanvasPainter(strokes: strokes),
                            child: const SizedBox.expand(),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    left: -18,
                    top: -18,
                    child: Text('⭐', style: TextStyle(fontSize: 34)),
                  ),
                  const Positioned(
                    right: -20,
                    top: 8,
                    child: Text('🎉', style: TextStyle(fontSize: 38)),
                  ),
                  const Positioned(
                    right: 24,
                    bottom: -20,
                    child: Text('✨', style: TextStyle(fontSize: 34)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const LocalizedText(
              '挑战完成！',
              style: TextStyle(
                color: _ink,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            const LocalizedText(
              '你的想象力让故事有了新的结局。',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            LocalizedText(
              earnedDailyBonus ? '作品已保存，获得 3 颗创意星星！' : '作品已保存，获得 1 颗创意星星！',
              style: const TextStyle(
                color: Color(0xFF8A5310),
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, 'again'),
          child: const LocalizedText('再挑战一次'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, 'home'),
          child: const LocalizedText('返回首页'),
        ),
      ],
    );
  }
}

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
      ..color = _orange.withValues(alpha: .58)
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
        _drawChallengeDashedPath(
          canvas,
          oval(const Rect.fromLTWH(420, 60, 105, 128)),
          dashed,
        );
        _drawChallengeDashedPath(
          canvas,
          Path()
            ..moveTo(472, 188)
            ..quadraticBezierTo(420, 245, 470, 310),
          dashed,
        );
      case ChallengeGuideKind.dinosaurEgg:
        _drawChallengeDashedPath(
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
        _drawChallengeDashedPath(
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
          _drawChallengeDashedPath(canvas, oval(rect), dashed);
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
        _drawChallengeDashedPath(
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
        _drawChallengeDashedPath(canvas, cloud, dashed);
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
        _drawChallengeDashedPath(canvas, wing, dashed);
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
        _drawChallengeDashedPath(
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
        _drawChallengeDashedPath(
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
        _drawChallengeDashedPath(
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
        _drawChallengeDashedPath(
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
        _drawChallengeDashedPath(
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
        _drawChallengeDashedPath(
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
          _drawChallengeDashedPath(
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

void _drawChallengeDashedPath(Canvas canvas, Path path, Paint paint) {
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

class DrawPage extends StatefulWidget {
  const DrawPage({
    super.key,
    required this.onBack,
    required this.onSaved,
    required this.onUpdated,
    required this.store,
    this.editingArtwork,
  });
  final VoidCallback onBack;
  final Future<void> Function(Uint8List, Map<String, Object?>) onSaved;
  final Future<void> Function(
    GalleryArtwork artwork,
    Uint8List pngBytes,
    Map<String, Object?> replayData,
  )
  onUpdated;
  final ArtistStore store;
  final GalleryArtwork? editingArtwork;

  @override
  State<DrawPage> createState() => _DrawPageState();
}

class _DrawPageState extends State<DrawPage> {
  final _canvasKey = GlobalKey();
  final _strokes = <DrawingStroke>[];
  final _undoStack = <List<DrawingStroke>>[];
  final _redoStack = <List<DrawingStroke>>[];
  final _activePointers = <int, Offset>{};
  DrawingStroke? _activeStroke;
  int? _activePointer;
  int? _selectedStickerIndex;
  Offset? _lastStickerPosition;
  bool _movingSticker = false;
  bool _stickerHistoryCaptured = false;
  double? _stickerGestureStartDistance;
  double _stickerStartWidth = 1;
  CanvasViewTransform _canvasView = const CanvasViewTransform();
  double? _gestureStartDistance;
  Offset? _gestureStartCenter;
  double _gestureStartScale = 1;
  Offset _gestureStartOffset = Offset.zero;
  DrawingTool _tool = DrawingTool.crayon;
  DrawingLayer _activeLayer = DrawingLayer.artwork;
  Color _color = _orange;
  double _width = AppConstants.defaultStrokeWidth;
  DrawSaveStatus _saveStatus = DrawSaveStatus.idle;
  Timer? _autosaveTimer;
  Timer? _savedIndicatorTimer;
  bool _draftRestored = false;

  bool get _canUndo => _undoStack.isNotEmpty;
  bool get _canRedo => _redoStack.isNotEmpty;
  bool get _isEditing => widget.editingArtwork != null;
  String get _draftKey => _isEditing
      ? 'free-drawing-edit-${widget.editingArtwork!.id}'
      : 'free-drawing';

  @override
  void initState() {
    super.initState();
    _restoreDraft();
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _savedIndicatorTimer?.cancel();
    if (_strokes.isNotEmpty) _ignoreStorageError(_persistDraft());
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant DrawPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.editingArtwork?.id != widget.editingArtwork?.id) {
      _restoreDraft();
    }
  }

  Future<void> _restoreDraft() async {
    final draft =
        await widget.store.loadDraft(_draftKey) ??
        widget.editingArtwork?.replayData;
    if (!mounted) return;
    final restored = strokesFromDraft(draft);
    setState(() {
      _strokes
        ..clear()
        ..addAll(restored);
      _draftRestored = restored.isNotEmpty;
      _undoStack.clear();
      _redoStack.clear();
      _selectedStickerIndex = null;
    });
    if (_draftRestored) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LocalizedText('已恢复上次自动保存的草稿'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      });
    }
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _setSaveStatus(DrawSaveStatus.saving);
    _autosaveTimer = Timer(AppConstants.autosaveDelay, _persistDraft);
  }

  Future<void> _persistDraft() async {
    try {
      if (_strokes.isEmpty) {
        await widget.store.deleteDraft(_draftKey);
        _setSaveStatus(DrawSaveStatus.idle);
        return;
      }
      await widget.store.saveDraft(_draftKey, draftFromStrokes(_strokes));
      _setSaveStatus(DrawSaveStatus.saved);
    } catch (_) {
      _setSaveStatus(DrawSaveStatus.error);
    }
  }

  void _setSaveStatus(DrawSaveStatus status) {
    if (!mounted) return;
    _savedIndicatorTimer?.cancel();
    setState(() => _saveStatus = status);
    if (status == DrawSaveStatus.saved) {
      _savedIndicatorTimer = Timer(const Duration(seconds: 2), () {
        if (mounted && _saveStatus == DrawSaveStatus.saved) {
          setState(() => _saveStatus = DrawSaveStatus.idle);
        }
      });
    }
  }

  List<DrawingStroke> _copyStrokes() => [
    for (final stroke in _strokes) stroke.copy(),
  ];

  void _rememberHistory() {
    _undoStack.add(_copyStrokes());
    if (_undoStack.length > 80) _undoStack.removeAt(0);
    _redoStack.clear();
  }

  void _restoreHistorySnapshot(List<DrawingStroke> snapshot) {
    _strokes
      ..clear()
      ..addAll([for (final stroke in snapshot) stroke.copy()]);
    _selectedStickerIndex = null;
    _activeStroke = null;
    _activePointer = null;
    _movingSticker = false;
    _lastStickerPosition = null;
  }

  Offset _toCanvasPosition(Offset localPosition) =>
      _canvasView.toCanvasPosition(localPosition);

  DrawingLayer _layerForNewStroke() =>
      _tool == DrawingTool.fill || _tool == DrawingTool.sticker
      ? _tool.defaultLayer
      : _activeLayer;

  int? _hitSticker(Offset canvasPosition) {
    for (var index = _strokes.length - 1; index >= 0; index--) {
      final stroke = _strokes[index];
      if (stroke.tool != DrawingTool.sticker || stroke.points.isEmpty) {
        continue;
      }
      final radius = math.max(18.0, stroke.baseWidth * 2.5);
      if ((stroke.points.first.offset - canvasPosition).distance <= radius) {
        return index;
      }
    }
    return null;
  }

  void _moveSelectedSticker(Offset canvasPosition) {
    final index = _selectedStickerIndex;
    final previous = _lastStickerPosition;
    if (index == null || previous == null || index >= _strokes.length) return;
    if (!_stickerHistoryCaptured) {
      _rememberHistory();
      _stickerHistoryCaptured = true;
    }
    final delta = canvasPosition - previous;
    final stroke = _strokes[index];
    setState(() {
      for (var i = 0; i < stroke.points.length; i++) {
        final point = stroke.points[i];
        stroke.points[i] = DrawingPoint(point.offset + delta, point.pressure);
      }
      _lastStickerPosition = canvasPosition;
    });
  }

  void _scaleSelectedSticker() {
    final index = _selectedStickerIndex;
    if (index == null ||
        index >= _strokes.length ||
        _activePointers.length < 2) {
      return;
    }
    final points = _activePointers.values.take(2).toList();
    final distance = (points[1] - points[0]).distance;
    if (distance <= 0) return;
    if (_stickerGestureStartDistance == null) {
      _stickerGestureStartDistance = distance;
      _stickerStartWidth = _strokes[index].baseWidth;
    }
    if (!_stickerHistoryCaptured) {
      _rememberHistory();
      _stickerHistoryCaptured = true;
    }
    final startDistance = math.max(1, _stickerGestureStartDistance!);
    setState(() {
      _strokes[index].baseWidth =
          (_stickerStartWidth * distance / startDistance).clamp(8.0, 48.0);
    });
  }

  void _beginViewportGesture() {
    if (_activePointers.length < 2) return;
    final points = _activePointers.values.take(2).toList();
    _gestureStartDistance = (points[1] - points[0]).distance;
    _gestureStartCenter = Offset.lerp(points[0], points[1], .5);
    _gestureStartScale = _canvasView.scale;
    _gestureStartOffset = _canvasView.offset;
  }

  void _cancelActiveStrokeForViewportGesture() {
    final stroke = _activeStroke;
    setState(() {
      if (stroke != null && stroke.points.length <= 1) {
        _strokes.remove(stroke);
      } else {
        simplifyStrokeInPlace(stroke);
      }
      _activePointer = null;
      _activeStroke = null;
    });
  }

  void _updateViewportGesture() {
    if (_activePointers.length < 2) return;
    if (_gestureStartDistance == null || _gestureStartCenter == null) {
      _beginViewportGesture();
      return;
    }
    final points = _activePointers.values.take(2).toList();
    final distance = (points[1] - points[0]).distance;
    final center = Offset.lerp(points[0], points[1], .5)!;
    setState(() {
      _canvasView = _canvasView.updateFromGesture(
        startDistance: _gestureStartDistance!,
        startCenter: _gestureStartCenter!,
        startScale: _gestureStartScale,
        startOffset: _gestureStartOffset,
        currentDistance: distance,
        currentCenter: center,
      );
    });
  }

  void _resetCanvasView() {
    setState(() {
      _canvasView = _canvasView.reset();
      _gestureStartDistance = null;
      _gestureStartCenter = null;
    });
  }

  void _startStroke(PointerDownEvent event) {
    if (_isPalmTouch(event)) return;
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length > 1) {
      if (_selectedStickerIndex != null && _movingSticker) {
        _stickerGestureStartDistance = null;
        _scaleSelectedSticker();
      } else {
        _cancelActiveStrokeForViewportGesture();
        _beginViewportGesture();
      }
      return;
    }
    if (_activePointer != null) return;
    final canvasPosition = _toCanvasPosition(event.localPosition);
    if (_tool == DrawingTool.sticker) {
      final stickerIndex = _hitSticker(canvasPosition);
      if (stickerIndex != null) {
        setState(() {
          _selectedStickerIndex = stickerIndex;
          _movingSticker = true;
          _stickerHistoryCaptured = false;
          _lastStickerPosition = canvasPosition;
          _activePointer = event.pointer;
        });
        return;
      }
    }
    _rememberHistory();
    final stroke = DrawingStroke(
      tool: _tool,
      color: _tool == DrawingTool.eraser ? Colors.white : _color,
      baseWidth: _tool == DrawingTool.eraser
          ? _width * AppConstants.eraserWidthMultiplier
          : _width,
      layerId: _layerForNewStroke().id,
      points: [DrawingPoint(canvasPosition, _pressure(event))],
    );
    setState(() {
      _activePointer = event.pointer;
      _selectedStickerIndex = _tool == DrawingTool.sticker
          ? _strokes.length
          : null;
      _activeStroke = _tool.isDiscrete ? null : stroke;
      _strokes.add(stroke);
    });
    if (_tool.isDiscrete) {
      _activePointer = null;
      _scheduleAutosave();
    }
  }

  void _extendStroke(PointerMoveEvent event) {
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length > 1) {
      if (_selectedStickerIndex != null && _movingSticker) {
        _scaleSelectedSticker();
      } else {
        _updateViewportGesture();
      }
      return;
    }
    if (_movingSticker && event.pointer == _activePointer) {
      _moveSelectedSticker(_toCanvasPosition(event.localPosition));
      return;
    }
    if (event.pointer != _activePointer || _tool.isDiscrete) {
      return;
    }
    final point = DrawingPoint(
      _toCanvasPosition(event.localPosition),
      _pressure(event),
    );
    final stroke = _activeStroke;
    if (stroke == null || !_shouldAppendPoint(stroke, point, event.kind)) {
      return;
    }
    setState(() => stroke.points.add(point));
  }

  void _endStroke(PointerEvent event) {
    _activePointers.remove(event.pointer);
    if (_activePointers.length < 2) {
      _gestureStartDistance = null;
      _gestureStartCenter = null;
      _stickerGestureStartDistance = null;
    } else {
      _beginViewportGesture();
    }
    if (event.pointer != _activePointer) return;
    if (_movingSticker) {
      _activePointer = null;
      _movingSticker = false;
      _lastStickerPosition = null;
      _stickerHistoryCaptured = false;
      _scheduleAutosave();
      return;
    }
    setState(() => simplifyStrokeInPlace(_activeStroke));
    _activePointer = null;
    _activeStroke = null;
    _scheduleAutosave();
  }

  bool _isPalmTouch(PointerDownEvent event) {
    if (event.kind == ui.PointerDeviceKind.stylus ||
        event.kind == ui.PointerDeviceKind.invertedStylus) {
      return false;
    }
    return event.radiusMajor >= 30 || event.radiusMinor >= 24;
  }

  bool _shouldAppendPoint(
    DrawingStroke stroke,
    DrawingPoint point,
    ui.PointerDeviceKind kind,
  ) {
    if (stroke.points.isEmpty) return true;
    final last = stroke.points.last.offset;
    final minDistance =
        kind == ui.PointerDeviceKind.stylus ||
            kind == ui.PointerDeviceKind.invertedStylus
        ? math.max(.8, stroke.baseWidth * .08)
        : math.max(1.5, stroke.baseWidth * .14);
    return (point.offset - last).distance >= minDistance;
  }

  double _pressure(PointerEvent event) {
    if (event.kind != ui.PointerDeviceKind.stylus &&
        event.kind != ui.PointerDeviceKind.invertedStylus) {
      return 1;
    }
    if (event.pressureMax <= event.pressureMin) {
      return 1;
    }
    return ((event.pressure - event.pressureMin) /
            (event.pressureMax - event.pressureMin))
        .clamp(.35, 1.4);
  }

  void _undo() {
    if (!_canUndo) return;
    setState(() {
      _redoStack.add(_copyStrokes());
      _restoreHistorySnapshot(_undoStack.removeLast());
    });
    _scheduleAutosave();
  }

  void _redo() {
    if (!_canRedo) return;
    setState(() {
      _undoStack.add(_copyStrokes());
      _restoreHistorySnapshot(_redoStack.removeLast());
    });
    _scheduleAutosave();
  }

  void _clear() {
    if (_strokes.isEmpty) return;
    _rememberHistory();
    setState(() {
      _strokes.clear();
      _selectedStickerIndex = null;
    });
    _scheduleAutosave();
  }

  Future<void> _savePreview({bool saveAsCopy = false}) async {
    if (_strokes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocalizedText('先画一点东西再保存吧'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final boundary =
        _canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final image = await boundary.toImage(
      pixelRatio: AppConstants.exportPixelRatio,
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (!mounted) return;
    if (data == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: LocalizedText('保存失败，请再试一次')));
      return;
    }
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    try {
      final replayData = draftFromStrokes(_strokes, canvasSize: boundary.size);
      if (_isEditing && !saveAsCopy) {
        await widget.onUpdated(widget.editingArtwork!, bytes, replayData);
      } else {
        await widget.onSaved(bytes, replayData);
      }
      await widget.store.deleteDraft(_draftKey);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: LocalizedText('保存失败，请检查设备存储空间')));
      return;
    }
    if (!mounted) return;
    final sizeKb = (data.lengthInBytes / 1024).round();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LocalizedText(
          _isEditing && !saveAsCopy
              ? '已更新原作品'
              : sizeKb > 0
              ? '已保存到作品集，约 $sizeKb KB'
              : '已保存到作品集',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      _orange,
      const Color(0xFFFF9D00),
      const Color(0xFF20B26B),
      const Color(0xFF45A7E8),
      const Color(0xFF8C63E8),
      const Color(0xFF3A1D10),
    ];
    return AppPage(
      title: _isEditing ? '继续画「${widget.editingArtwork!.title}」' : '自由画画',
      onBack: widget.onBack,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 780;
          final tools = DrawingToolPanel(
            tool: _tool,
            activeLayer: _activeLayer,
            color: _color,
            width: _width,
            colors: colors,
            canUndo: _canUndo,
            canRedo: _canRedo,
            isEditing: _isEditing,
            onTool: (tool) => setState(() => _tool = tool),
            onLayer: (layer) => setState(() => _activeLayer = layer),
            onColor: (color) => setState(() {
              _color = color;
              if (_tool == DrawingTool.eraser) _tool = DrawingTool.crayon;
            }),
            onWidth: (width) => setState(() => _width = width),
            onUndo: _undo,
            onRedo: _redo,
            onClear: _clear,
            onSave: () => _savePreview(),
            onSaveAs: _isEditing ? () => _savePreview(saveAsCopy: true) : null,
          );

          final drawingSurface = ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: Listener(
              key: const ValueKey('free-drawing-canvas'),
              behavior: HitTestBehavior.opaque,
              onPointerDown: _startStroke,
              onPointerMove: _extendStroke,
              onPointerUp: _endStroke,
              onPointerCancel: _endStroke,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform.translate(
                      offset: _canvasView.offset,
                      child: Transform.scale(
                        scale: _canvasView.scale,
                        alignment: Alignment.topLeft,
                        child: RepaintBoundary(
                          key: _canvasKey,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: CustomPaint(
                              painter: NativeCanvasPainter(strokes: _strokes),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (_canvasView.scale > 1.01)
                      Positioned(
                        right: 14,
                        top: 14,
                        child: Material(
                          color: const Color(0xFFFFF8D9).withValues(alpha: .94),
                          borderRadius: BorderRadius.circular(99),
                          child: IconButton(
                            key: const ValueKey('free-drawing-reset-view'),
                            tooltip: context.tr('复位画布'),
                            onPressed: _resetCanvasView,
                            icon: const Icon(Icons.center_focus_strong_rounded),
                            color: _brown,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
          final canvas = Stack(
            children: [
              Positioned.fill(child: drawingSurface),
              Positioned(
                left: 16,
                top: 16,
                child: DrawStatusPill(
                  status: _saveStatus,
                  isEditing: _isEditing,
                ),
              ),
            ],
          );

          return Flex(
            direction: isWide ? Axis.horizontal : Axis.vertical,
            children: [
              Expanded(child: canvas),
              SizedBox(width: isWide ? 16 : 0, height: isWide ? 0 : 14),
              SizedBox(width: isWide ? 232 : double.infinity, child: tools),
            ],
          );
        },
      ),
    );
  }
}

enum DrawSaveStatus { idle, saving, saved, error }

class DrawStatusPill extends StatelessWidget {
  const DrawStatusPill({
    super.key,
    required this.status,
    required this.isEditing,
  });

  final DrawSaveStatus status;
  final bool isEditing;

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      DrawSaveStatus.saving => '自动保存中…',
      DrawSaveStatus.saved => '已自动保存',
      DrawSaveStatus.error => '自动保存失败',
      DrawSaveStatus.idle => isEditing ? '编辑中' : '自动保存已开启',
    };
    final color = switch (status) {
      DrawSaveStatus.saving => _butter,
      DrawSaveStatus.saved => _mint,
      DrawSaveStatus.error => const Color(0xFFFFE1DC),
      DrawSaveStatus.idle => Colors.white.withValues(alpha: .86),
    };
    final icon = switch (status) {
      DrawSaveStatus.saving => Icons.sync_rounded,
      DrawSaveStatus.saved => Icons.check_circle_rounded,
      DrawSaveStatus.error => Icons.error_rounded,
      DrawSaveStatus.idle => Icons.cloud_done_rounded,
    };
    return StoryPaper(
      color: color,
      borderRadius: 99,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shadow: false,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: _brown),
          const SizedBox(width: 6),
          LocalizedText(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: _ink,
            ),
          ),
        ],
      ),
    );
  }
}

Future<Uint8List> _renderDrawingPng(
  List<DrawingStroke> strokes,
  Size size,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.scale(2);
  NativeCanvasPainter(strokes: strokes).paint(canvas, size);
  final picture = recorder.endRecording();
  final image = await picture.toImage(
    math.max(1, (size.width * 2).round()),
    math.max(1, (size.height * 2).round()),
  );
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  picture.dispose();
  if (data == null) throw StateError('无法生成作品图片');
  return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
}

class DrawingToolPanel extends StatelessWidget {
  const DrawingToolPanel({
    super.key,
    required this.tool,
    required this.activeLayer,
    required this.color,
    required this.width,
    required this.colors,
    required this.canUndo,
    required this.canRedo,
    required this.isEditing,
    required this.onTool,
    required this.onLayer,
    required this.onColor,
    required this.onWidth,
    required this.onUndo,
    required this.onRedo,
    required this.onClear,
    required this.onSave,
    this.onSaveAs,
  });

  final DrawingTool tool;
  final DrawingLayer activeLayer;
  final Color color;
  final double width;
  final List<Color> colors;
  final bool canUndo;
  final bool canRedo;
  final bool isEditing;
  final ValueChanged<DrawingTool> onTool;
  final ValueChanged<DrawingLayer> onLayer;
  final ValueChanged<Color> onColor;
  final ValueChanged<double> onWidth;
  final VoidCallback onUndo;
  final VoidCallback onRedo;
  final VoidCallback onClear;
  final VoidCallback onSave;
  final VoidCallback? onSaveAs;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontal = constraints.maxWidth > 420;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: .07),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Flex(
            direction: horizontal ? Axis.horizontal : Axis.vertical,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  ToolChip(
                    icon: Icons.edit_rounded,
                    selected: tool == DrawingTool.crayon,
                    onTap: () => onTool(DrawingTool.crayon),
                    tooltip: '蜡笔',
                  ),
                  ToolChip(
                    icon: Icons.water_drop_rounded,
                    selected: tool == DrawingTool.watercolor,
                    onTap: () => onTool(DrawingTool.watercolor),
                    tooltip: '水彩',
                  ),
                  ToolChip(
                    icon: Icons.colorize_rounded,
                    selected: tool == DrawingTool.marker,
                    onTap: () => onTool(DrawingTool.marker),
                    tooltip: '马克笔',
                  ),
                  ToolChip(
                    icon: Icons.edit_note_rounded,
                    selected: tool == DrawingTool.pencil,
                    onTap: () => onTool(DrawingTool.pencil),
                    tooltip: '铅笔',
                  ),
                  ToolChip(
                    icon: Icons.auto_awesome_rounded,
                    selected: tool == DrawingTool.glow,
                    onTap: () => onTool(DrawingTool.glow),
                    tooltip: '闪光笔',
                  ),
                  ToolChip(
                    icon: Icons.cleaning_services_rounded,
                    selected: tool == DrawingTool.eraser,
                    onTap: () => onTool(DrawingTool.eraser),
                    tooltip: '橡皮',
                  ),
                  ToolChip(
                    icon: Icons.blur_on_rounded,
                    selected: tool == DrawingTool.spray,
                    onTap: () => onTool(DrawingTool.spray),
                    tooltip: '喷枪',
                  ),
                  ToolChip(
                    icon: Icons.texture_rounded,
                    selected: tool == DrawingTool.pattern,
                    onTap: () => onTool(DrawingTool.pattern),
                    tooltip: '图案笔',
                  ),
                  ToolChip(
                    icon: Icons.pets_rounded,
                    selected: tool == DrawingTool.stamp,
                    onTap: () => onTool(DrawingTool.stamp),
                    tooltip: '印章',
                  ),
                  ToolChip(
                    icon: Icons.emoji_emotions_rounded,
                    selected: tool == DrawingTool.sticker,
                    onTap: () => onTool(DrawingTool.sticker),
                    tooltip: '贴纸',
                  ),
                  ToolChip(
                    icon: Icons.format_color_fill_rounded,
                    selected: tool == DrawingTool.fill,
                    onTap: () => onTool(DrawingTool.fill),
                    tooltip: '填色桶',
                  ),
                  ToolChip(
                    icon: Icons.undo_rounded,
                    selected: false,
                    onTap: canUndo ? onUndo : null,
                    tooltip: '撤销',
                  ),
                  ToolChip(
                    icon: Icons.redo_rounded,
                    selected: false,
                    onTap: canRedo ? onRedo : null,
                    tooltip: '重做',
                  ),
                  ToolChip(
                    icon: Icons.delete_outline_rounded,
                    selected: false,
                    onTap: onClear,
                    tooltip: '清空',
                  ),
                  ToolChip(
                    icon: Icons.save_rounded,
                    selected: false,
                    onTap: onSave,
                    tooltip: isEditing ? '更新原作品' : '保存预览',
                  ),
                  if (onSaveAs != null)
                    ToolChip(
                      icon: Icons.copy_rounded,
                      selected: false,
                      onTap: onSaveAs,
                      tooltip: '另存一份',
                    ),
                ],
              ),
              SizedBox(width: horizontal ? 10 : 0, height: horizontal ? 0 : 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: [
                  ToolChip(
                    key: const ValueKey('drawing-layer-background'),
                    icon: Icons.wallpaper_rounded,
                    selected: activeLayer == DrawingLayer.background,
                    onTap: () => onLayer(DrawingLayer.background),
                    tooltip: '背景层',
                  ),
                  ToolChip(
                    key: const ValueKey('drawing-layer-artwork'),
                    icon: Icons.brush_rounded,
                    selected: activeLayer == DrawingLayer.artwork,
                    onTap: () => onLayer(DrawingLayer.artwork),
                    tooltip: '绘画层',
                  ),
                  ToolChip(
                    key: const ValueKey('drawing-layer-stickers'),
                    icon: Icons.emoji_emotions_rounded,
                    selected: activeLayer == DrawingLayer.stickers,
                    onTap: () => onLayer(DrawingLayer.stickers),
                    tooltip: '贴纸层',
                  ),
                ],
              ),
              SizedBox(width: horizontal ? 14 : 0, height: horizontal ? 0 : 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final c in colors)
                    InkWell(
                      borderRadius: BorderRadius.circular(99),
                      onTap: () => onColor(c),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color == c && tool != DrawingTool.eraser
                                ? _ink
                                : Colors.white,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(width: horizontal ? 10 : 0, height: horizontal ? 0 : 8),
              SizedBox(
                width: horizontal ? 132 : double.infinity,
                child: Slider(
                  value: width,
                  min: 4,
                  max: 24,
                  divisions: 10,
                  activeColor: color,
                  onChanged: onWidth,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ToolChip extends StatelessWidget {
  const ToolChip({
    super.key,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.tooltip,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      tooltip: context.tr(tooltip),
      isSelected: selected,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: selected
            ? const Color(0xFFFFE3DC)
            : const Color(0xFFF7F0E6),
        foregroundColor: selected ? _orange : _brown,
        disabledBackgroundColor: const Color(0xFFF1E9DE),
        disabledForegroundColor: _brown.withValues(alpha: .35),
      ),
      icon: Icon(icon),
    );
  }
}

class NativeCanvasPainter extends CustomPainter {
  NativeCanvasPainter({required this.strokes, this.guide});

  final List<DrawingStroke> strokes;
  final CustomPainter? guide;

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
  bool shouldRepaint(covariant NativeCanvasPainter oldDelegate) => true;
}

enum LessonArt { cat, dinosaur, car, lantern }

class LessonStep {
  const LessonStep(
    this.title,
    this.description,
    this.tip, {
    required this.storyBeat,
    required this.response,
  });

  final String title;
  final String description;
  final String tip;
  final String storyBeat;
  final String response;
}

class DrawingLesson {
  const DrawingLesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.duration,
    required this.color,
    required this.icon,
    required this.art,
    required this.steps,
    required this.storyTitle,
    required this.storyIntro,
    required this.storyPrompt,
    required this.completionTitle,
    required this.completionStory,
    this.ageGroup = '6-8岁',
    this.difficulty = '入门',
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String duration;
  final Color color;
  final IconData icon;
  final LessonArt art;
  final List<LessonStep> steps;
  final String storyTitle;
  final String storyIntro;
  final String storyPrompt;
  final String completionTitle;
  final String completionStory;
  final String ageGroup;
  final String difficulty;
}

const _drawingLessons = [
  DrawingLesson(
    id: 'round-cat',
    title: '圆脸小猫',
    subtitle: '用圆形和三角形画一只萌萌的小猫',
    category: '可爱动物',
    duration: '约 6 分钟',
    color: _mint,
    icon: Icons.pets_rounded,
    art: LessonArt.cat,
    storyTitle: '月光窗台音乐会',
    storyIntro: '今晚窗台上有一场很小很小的音乐会，圆脸小猫想第一个登台。',
    storyPrompt: '帮小猫准备好圆圆的脸、软软的耳朵和开心的笑容。',
    completionTitle: '小猫登台啦',
    completionStory: '月光落在窗台上，小猫带着你画出的笑脸唱起了第一首歌。',
    ageGroup: '3-5岁',
    difficulty: '入门',
    steps: [
      LessonStep(
        '画一个大圆',
        '先画一个大大的圆，做小猫的脑袋。',
        '慢慢转动手腕，圆不需要特别完美。',
        storyBeat: '小猫从月光里探出圆圆的脑袋。',
        response: '画室伙伴点点头：这个圆像一颗暖暖的小月亮。',
      ),
      LessonStep(
        '添上三角耳朵',
        '在圆形上方画两个小三角形。',
        '两只耳朵一高一低也很可爱。',
        storyBeat: '小猫竖起耳朵，听见远处的铃声。',
        response: '太好了，小猫已经听见音乐会开始的声音。',
      ),
      LessonStep(
        '画弯弯的眼睛',
        '加上眼睛和一个小鼻子。',
        '像画两个月牙一样画眼睛。',
        storyBeat: '它眯起眼睛，准备唱第一句。',
        response: '这双眼睛真温柔，故事开始有表情了。',
      ),
      LessonStep(
        '加上笑脸和胡须',
        '最后画嘴巴和三根长胡须。',
        '选喜欢的颜色，再加一点腮红吧。',
        storyBeat: '胡须轻轻摆动，小猫向观众鞠躬。',
        response: '完成啦，小猫已经准备好登上窗台。',
      ),
    ],
  ),
  DrawingLesson(
    id: 'little-dinosaur',
    title: '快乐小恐龙',
    subtitle: '从椭圆开始，画一只温柔的小恐龙',
    category: '恐龙世界',
    duration: '约 8 分钟',
    color: _peach,
    icon: Icons.park_rounded,
    art: LessonArt.dinosaur,
    storyTitle: '小恐龙去找星星',
    storyIntro: '山谷黑下来以后，小恐龙听说有一颗星星掉在了草地上。',
    storyPrompt: '陪它长出身体、脖子、脚步和勇敢的笑脸，一起出发找星星。',
    completionTitle: '星星被找到了',
    completionStory: '小恐龙抬头一看，原来最亮的星星就藏在你的画里。',
    ageGroup: '6-8岁',
    difficulty: '进阶',
    steps: [
      LessonStep(
        '画椭圆身体',
        '横着画一个胖胖的椭圆。',
        '椭圆越饱满，小恐龙越可爱。',
        storyBeat: '小恐龙背起小包，圆圆的身体装满勇气。',
        response: '这一步很稳，小恐龙已经站在故事开头了。',
      ),
      LessonStep(
        '加上脑袋和脖子',
        '从身体向上画长脖子和小脑袋。',
        '用一条柔软的弧线连接身体。',
        storyBeat: '它伸长脖子，想看见草地尽头的星光。',
        response: '好棒，这条弧线让小恐龙真的抬起头了。',
      ),
      LessonStep(
        '添四条腿和尾巴',
        '画短短的腿，再加一条长尾巴。',
        '脚掌可以画成圆圆的小方块。',
        storyBeat: '四只小脚踩过草叶，尾巴轻轻保持平衡。',
        response: '现在它可以出发了，每一步都很勇敢。',
      ),
      LessonStep(
        '画背刺和表情',
        '沿背部加三角背刺，再画笑脸。',
        '背刺可以大小不一样。',
        storyBeat: '它笑着发现：星星正在前方闪呀闪。',
        response: '故事亮起来了，小恐龙看见星星了。',
      ),
    ],
  ),
  DrawingLesson(
    id: 'tiny-car',
    title: '出发吧小汽车',
    subtitle: '组合方形和圆形，画自己的小汽车',
    category: '交通工具',
    duration: '约 7 分钟',
    color: _butter,
    icon: Icons.directions_car_rounded,
    art: LessonArt.car,
    storyTitle: '彩虹信件快快送',
    storyIntro: '清晨的小路上，有一封彩虹信要送到山坡另一边。',
    storyPrompt: '画出车身、车顶、轮子和灯光，让小汽车把惊喜送到朋友手里。',
    completionTitle: '彩虹信送到啦',
    completionStory: '小汽车按响轻轻的喇叭，朋友打开信，彩虹从纸里跑了出来。',
    ageGroup: '6-8岁',
    difficulty: '入门',
    steps: [
      LessonStep(
        '画长方形车身',
        '先画一个圆角长方形。',
        '车头可以稍微高一点。',
        storyBeat: '小汽车把彩虹信放进车厢，准备出发。',
        response: '车身画好了，彩虹信有地方坐了。',
      ),
      LessonStep(
        '加上车顶',
        '在车身上画一个梯形车顶。',
        '给车顶留出两扇窗的位置。',
        storyBeat: '车顶挡住晨雾，窗户看见弯弯的小路。',
        response: '这个车顶很可靠，旅程不怕小雨了。',
      ),
      LessonStep(
        '画两个轮子',
        '在车身下方画两个圆形轮子。',
        '让两个轮子差不多大。',
        storyBeat: '轮子转起来，石子路也变成节奏。',
        response: '出发！两个轮子正在带故事往前走。',
      ),
      LessonStep(
        '装饰车窗和车灯',
        '画上车窗、车灯和喜欢的花纹。',
        '给小汽车取一个名字吧。',
        storyBeat: '车灯亮起，彩虹信马上就要送到。',
        response: '小汽车有了自己的性格，像真正的故事主角。',
      ),
    ],
  ),
  DrawingLesson(
    id: 'red-lantern',
    title: '圆圆红灯笼',
    subtitle: '用弧线画一个喜气洋洋的小灯笼',
    category: '节日快乐',
    duration: '约 6 分钟',
    color: _rose,
    icon: Icons.celebration_rounded,
    art: LessonArt.lantern,
    storyTitle: '点亮节日夜',
    storyIntro: '节日夜的街角有一点暗，小画室伙伴想挂起一盏会讲故事的灯笼。',
    storyPrompt: '用弧线、提绳、流苏和花纹，把夜晚一点一点照亮。',
    completionTitle: '灯笼讲起故事',
    completionStory: '灯笼亮了起来，街角的人都停下脚步，看见光里有你的线条。',
    ageGroup: '9-12岁',
    difficulty: '挑战',
    steps: [
      LessonStep(
        '画灯笼肚子',
        '画一个竖着的胖椭圆。',
        '上下稍窄，中间圆鼓鼓。',
        storyBeat: '灯笼先有了一个能装下光的肚子。',
        response: '这个形状很饱满，里面好像已经有一点亮了。',
      ),
      LessonStep(
        '加上顶盖和底座',
        '在椭圆上下各画一个小长方形。',
        '让顶盖和底座对齐。',
        storyBeat: '顶盖轻轻扣上，光就不会跑丢。',
        response: '结构站稳了，这盏灯笼可以被挂起来。',
      ),
      LessonStep(
        '画提绳和流苏',
        '上面添提绳，下面添长流苏。',
        '流苏可以画得轻轻摆动。',
        storyBeat: '晚风一吹，流苏开始替灯笼跳舞。',
        response: '流苏让画面动起来了，像一页真正的绘本。',
      ),
      LessonStep(
        '加花纹和光芒',
        '在灯笼上画弧线，再添几颗小星星。',
        '最后涂上最喜庆的颜色。',
        storyBeat: '花纹亮起，整条街都看见了温暖的光。',
        response: '完成啦，你把节日夜点亮了。',
      ),
    ],
  ),
];

class LessonsPage extends StatefulWidget {
  const LessonsPage({
    super.key,
    required this.onBack,
    required this.progress,
    required this.onProgress,
    required this.onArtworkSaved,
    required this.store,
    required this.audio,
    required this.soundEnabled,
    required this.ageGroup,
    required this.difficulty,
  });
  final VoidCallback onBack;
  final Map<String, int> progress;
  final void Function(String lessonId, int completedSteps) onProgress;
  final Future<void> Function(DrawingLesson lesson, Uint8List pngBytes)
  onArtworkSaved;
  final ArtistStore store;
  final StudioAudio audio;
  final bool soundEnabled;
  final String ageGroup;
  final String difficulty;

  @override
  State<LessonsPage> createState() => _LessonsPageState();
}

class _LessonsPageState extends State<LessonsPage> {
  String _category = '全部';
  DrawingLesson? _activeLesson;

  int _progressFor(DrawingLesson lesson) =>
      math.min(widget.progress[lesson.id] ?? 0, lesson.steps.length);

  void _openLesson(DrawingLesson lesson) =>
      setState(() => _activeLesson = lesson);

  void _updateProgress(DrawingLesson lesson, int completedSteps) {
    widget.onProgress(lesson.id, completedSteps.clamp(0, lesson.steps.length));
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _activeLesson;
    return AppPage(
      title: lesson == null ? '跟着学画' : '跟着学画 · ${lesson.title}',
      onBack: lesson == null
          ? widget.onBack
          : () => setState(() => _activeLesson = null),
      child: lesson == null
          ? LessonCatalog(
              category: _category,
              progress: widget.progress,
              onCategory: (category) => setState(() => _category = category),
              onOpen: _openLesson,
              ageGroup: widget.ageGroup,
              difficulty: widget.difficulty,
            )
          : GuidedLessonWorkspace(
              key: ValueKey(lesson.id),
              lesson: lesson,
              initialStep: math.min(
                _progressFor(lesson),
                lesson.steps.length - 1,
              ),
              onProgress: (completedSteps) =>
                  _updateProgress(lesson, completedSteps),
              onFinish: () => setState(() => _activeLesson = null),
              onArtworkSaved: (pngBytes) =>
                  widget.onArtworkSaved(lesson, pngBytes),
              store: widget.store,
              audio: widget.audio,
              soundEnabled: widget.soundEnabled,
            ),
    );
  }
}

class LessonCatalog extends StatelessWidget {
  const LessonCatalog({
    super.key,
    required this.category,
    required this.progress,
    required this.onCategory,
    required this.onOpen,
    required this.ageGroup,
    required this.difficulty,
  });

  final String category;
  final Map<String, int> progress;
  final ValueChanged<String> onCategory;
  final ValueChanged<DrawingLesson> onOpen;
  final String ageGroup;
  final String difficulty;

  int _progressFor(DrawingLesson lesson) =>
      math.min(progress[lesson.id] ?? 0, lesson.steps.length);

  @override
  Widget build(BuildContext context) {
    const categories = ['全部', '可爱动物', '恐龙世界', '交通工具', '节日快乐'];
    final matchingCategory = category == '全部'
        ? _drawingLessons
        : _drawingLessons
              .where((lesson) => lesson.category == category)
              .toList();
    final visibleLessons = [...matchingCategory]
      ..sort((a, b) {
        final aScore =
            (a.ageGroup == ageGroup ? 2 : 0) +
            (a.difficulty == difficulty ? 1 : 0);
        final bScore =
            (b.ageGroup == ageGroup ? 2 : 0) +
            (b.difficulty == difficulty ? 1 : 0);
        return bScore.compareTo(aScore);
      });
    final completedCount = _drawingLessons
        .where((lesson) => _progressFor(lesson) == lesson.steps.length)
        .length;
    final continueLesson = _drawingLessons.firstWhere(
      (lesson) =>
          _progressFor(lesson) > 0 &&
          _progressFor(lesson) < lesson.steps.length,
      orElse: () => _drawingLessons.first,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 760;
        return ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            LessonWelcomeBanner(
              lesson: continueLesson,
              completedSteps: _progressFor(continueLesson),
              completedLessons: completedCount,
              onTap: () => onOpen(continueLesson),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(Icons.recommend_rounded, color: _orange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LocalizedText(
                      '已优先推荐 $ageGroup · $difficulty 课程',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in categories) ...[
                    ChoiceChip(
                      label: LocalizedText(item),
                      selected: category == item,
                      selectedColor: _mint,
                      side: BorderSide.none,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: _ink,
                      ),
                      onSelected: (_) => onCategory(item),
                    ),
                    const SizedBox(width: 9),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const LocalizedText(
                  '挑一幅开始吧',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const Spacer(),
                LocalizedText(
                  '${visibleLessons.length} 节课',
                  style: const TextStyle(
                    color: _muted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: twoColumns ? 2 : 1,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: twoColumns ? 170 : 156,
              ),
              itemCount: visibleLessons.length,
              itemBuilder: (context, index) {
                final lesson = visibleLessons[index];
                return LessonCourseCard(
                  lesson: lesson,
                  completedSteps: _progressFor(lesson),
                  onTap: () => onOpen(lesson),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class LessonWelcomeBanner extends StatelessWidget {
  const LessonWelcomeBanner({
    super.key,
    required this.lesson,
    required this.completedSteps,
    required this.completedLessons,
    required this.onTap,
  });

  final DrawingLesson lesson;
  final int completedSteps;
  final int completedLessons;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasProgress = completedSteps > 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
      decoration: BoxDecoration(
        color: _mint,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _brown.withValues(alpha: .12),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showPreview = constraints.maxWidth >= 460;
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .78),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: LocalizedText(
                            '已完成 $completedLessons 幅',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: _ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const LocalizedText(
                          '今天也要开心画画',
                          style: TextStyle(
                            color: _muted,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LocalizedText(
                      hasProgress ? '继续画「${lesson.title}」' : '从一笔开始，画出大世界',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    LocalizedText(
                      hasProgress ? lesson.storyPrompt : lesson.storyIntro,
                      style: const TextStyle(
                        color: _muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const ValueKey('lesson-continue'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: onTap,
                      icon: Icon(
                        hasProgress
                            ? Icons.play_arrow_rounded
                            : Icons.auto_awesome_rounded,
                      ),
                      label: LocalizedText(
                        hasProgress ? '继续第 ${completedSteps + 1} 步' : '开始第一课',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
              if (showPreview) ...[
                const SizedBox(width: 14),
                Container(
                  width: 158,
                  height: 128,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: CustomPaint(
                    painter: LessonGuidePainter(
                      art: lesson.art,
                      visibleSteps: lesson.steps.length,
                      accent: lesson.color,
                      preview: true,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class LessonCourseCard extends StatelessWidget {
  const LessonCourseCard({
    super.key,
    required this.lesson,
    required this.completedSteps,
    required this.onTap,
  });

  final DrawingLesson lesson;
  final int completedSteps;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = completedSteps / lesson.steps.length;
    final status = completedSteps == 0
        ? '未开始'
        : completedSteps == lesson.steps.length
        ? '已完成'
        : '$completedSteps / ${lesson.steps.length} 步';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        key: ValueKey('lesson-card-${lesson.id}'),
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 126,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: lesson.color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomPaint(
                  painter: LessonGuidePainter(
                    art: lesson.art,
                    visibleSteps: lesson.steps.length,
                    accent: lesson.color,
                    preview: true,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: LocalizedText(
                            lesson.storyTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: _orange,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    LocalizedText(
                      lesson.storyPrompt,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _muted,
                        fontSize: 13,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      height: 18,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.signal_cellular_alt_rounded,
                              size: 15,
                              color: _brown,
                            ),
                            const SizedBox(width: 4),
                            LocalizedText(
                              lesson.difficulty,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _muted,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: _brown,
                            ),
                            const SizedBox(width: 4),
                            LocalizedText(
                              lesson.duration,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: _muted,
                              ),
                            ),
                            const SizedBox(width: 10),
                            LocalizedText(
                              status,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: _orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFF3E9DC),
                        color: _orange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GuidedLessonWorkspace extends StatefulWidget {
  const GuidedLessonWorkspace({
    super.key,
    required this.lesson,
    required this.initialStep,
    required this.onProgress,
    required this.onFinish,
    required this.onArtworkSaved,
    required this.store,
    required this.audio,
    required this.soundEnabled,
  });

  final DrawingLesson lesson;
  final int initialStep;
  final ValueChanged<int> onProgress;
  final VoidCallback onFinish;
  final Future<void> Function(Uint8List pngBytes) onArtworkSaved;
  final ArtistStore store;
  final StudioAudio audio;
  final bool soundEnabled;

  @override
  State<GuidedLessonWorkspace> createState() => _GuidedLessonWorkspaceState();
}

class _GuidedLessonWorkspaceState extends State<GuidedLessonWorkspace> {
  final _canvasKey = GlobalKey();
  final _strokes = <DrawingStroke>[];
  final _redoStack = <DrawingStroke>[];
  final _activePointers = <int, Offset>{};
  DrawingStroke? _activeStroke;
  int? _activePointer;
  CanvasViewTransform _canvasView = const CanvasViewTransform();
  double? _gestureStartDistance;
  Offset? _gestureStartCenter;
  double _gestureStartScale = 1;
  Offset _gestureStartOffset = Offset.zero;
  late int _stepIndex;
  DrawingTool _tool = DrawingTool.crayon;
  Color _color = _orange;
  double _width = 10;
  bool _showGuide = true;
  Timer? _autosaveTimer;
  bool _isCompleting = false;
  bool _suppressDraftSave = false;
  int _guideAnimationKey = 0;

  bool get _canUndo => _strokes.isNotEmpty;
  bool get _canRedo => _redoStack.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _stepIndex = widget.initialStep;
    _restoreDraft();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakCurrentStep());
  }

  void _speakCurrentStep() {
    if (!widget.soundEnabled) return;
    final step = widget.lesson.steps[_stepIndex];
    final stepLabel = context.tr(
      '第 ${_stepIndex + 1} / ${widget.lesson.steps.length} 步',
    );
    final storyLead = _stepIndex == 0
        ? '${context.tr(widget.lesson.storyIntro)}. '
        : '';
    unawaited(
      widget.audio.speak(
        '$storyLead$stepLabel. ${context.tr(step.storyBeat)}. ${context.tr(step.title)}. '
        '${context.tr(step.description)}. ${context.tr(step.tip)}',
      ),
    );
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    if (_strokes.isNotEmpty && !_suppressDraftSave) {
      _ignoreStorageError(_persistDraft());
    }
    super.dispose();
  }

  String get _draftKey => 'lesson-${widget.lesson.id}';

  Future<void> _restoreDraft() async {
    final draft = await widget.store.loadDraft(_draftKey);
    if (!mounted || draft == null) return;
    final strokes = strokesFromDraft(draft);
    final savedStep = (draft['stepIndex'] as num?)?.toInt();
    setState(() {
      _strokes
        ..clear()
        ..addAll(strokes);
      if (savedStep != null) {
        _stepIndex = savedStep.clamp(0, widget.lesson.steps.length - 1);
      }
    });
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(AppConstants.autosaveDelay, _persistDraft);
  }

  Future<void> _persistDraft() async {
    try {
      if (_strokes.isEmpty && _stepIndex == 0) {
        await widget.store.deleteDraft(_draftKey);
        return;
      }
      await widget.store.saveDraft(
        _draftKey,
        draftFromStrokes(_strokes, stepIndex: _stepIndex),
      );
    } catch (_) {
      // A failed autosave must never interrupt the lesson.
    }
  }

  double _pressure(PointerEvent event) {
    if (event.kind != ui.PointerDeviceKind.stylus &&
        event.kind != ui.PointerDeviceKind.invertedStylus) {
      return 1;
    }
    if (event.pressureMax <= event.pressureMin) return 1;
    return ((event.pressure - event.pressureMin) /
            (event.pressureMax - event.pressureMin))
        .clamp(.35, 1.4);
  }

  Offset _toCanvasPosition(Offset localPosition) =>
      _canvasView.toCanvasPosition(localPosition);

  void _beginViewportGesture() {
    if (_activePointers.length < 2) return;
    final points = _activePointers.values.take(2).toList();
    _gestureStartDistance = (points[1] - points[0]).distance;
    _gestureStartCenter = Offset.lerp(points[0], points[1], .5);
    _gestureStartScale = _canvasView.scale;
    _gestureStartOffset = _canvasView.offset;
  }

  void _updateViewportGesture() {
    if (_activePointers.length < 2) return;
    if (_gestureStartDistance == null || _gestureStartCenter == null) {
      _beginViewportGesture();
      return;
    }
    final points = _activePointers.values.take(2).toList();
    final distance = (points[1] - points[0]).distance;
    final center = Offset.lerp(points[0], points[1], .5)!;
    setState(() {
      _canvasView = _canvasView.updateFromGesture(
        startDistance: _gestureStartDistance!,
        startCenter: _gestureStartCenter!,
        startScale: _gestureStartScale,
        startOffset: _gestureStartOffset,
        currentDistance: distance,
        currentCenter: center,
      );
    });
  }

  void _resetCanvasView() {
    setState(() {
      _canvasView = _canvasView.reset();
      _gestureStartDistance = null;
      _gestureStartCenter = null;
    });
  }

  void _startStroke(PointerDownEvent event) {
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length > 1) {
      if (_activeStroke != null && _activeStroke!.points.length <= 1) {
        setState(() => _strokes.remove(_activeStroke));
      } else {
        setState(() => simplifyStrokeInPlace(_activeStroke));
      }
      _activePointer = null;
      _activeStroke = null;
      _beginViewportGesture();
      return;
    }
    if (_activePointer != null) return;
    final stroke = DrawingStroke(
      tool: _tool,
      color: _tool == DrawingTool.eraser ? Colors.white : _color,
      baseWidth: _tool == DrawingTool.eraser ? _width * 2.4 : _width,
      points: [
        DrawingPoint(_toCanvasPosition(event.localPosition), _pressure(event)),
      ],
    );
    setState(() {
      _activePointer = event.pointer;
      _activeStroke = stroke;
      _redoStack.clear();
      _strokes.add(stroke);
    });
  }

  void _extendStroke(PointerMoveEvent event) {
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length > 1) {
      _updateViewportGesture();
      return;
    }
    if (event.pointer != _activePointer) return;
    setState(
      () => _activeStroke?.points.add(
        DrawingPoint(_toCanvasPosition(event.localPosition), _pressure(event)),
      ),
    );
  }

  void _endStroke(PointerEvent event) {
    _activePointers.remove(event.pointer);
    if (_activePointers.length < 2) {
      _gestureStartDistance = null;
      _gestureStartCenter = null;
    } else {
      _beginViewportGesture();
    }
    if (event.pointer != _activePointer) return;
    setState(() => simplifyStrokeInPlace(_activeStroke));
    _activePointer = null;
    _activeStroke = null;
    _scheduleAutosave();
  }

  void _undo() {
    if (!_canUndo) return;
    setState(() => _redoStack.add(_strokes.removeLast()));
    _scheduleAutosave();
  }

  void _redo() {
    if (!_canRedo) return;
    setState(() => _strokes.add(_redoStack.removeLast()));
    _scheduleAutosave();
  }

  Future<void> _confirmClear() async {
    if (_strokes.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocalizedText('清空这张画吗？'),
        content: const LocalizedText('清空后还可以用“撤销”找回来。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const LocalizedText('继续画'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const LocalizedText('清空'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _redoStack
        ..clear()
        ..addAll(_strokes);
      _strokes.clear();
    });
    _scheduleAutosave();
  }

  void _previousStep() {
    if (_stepIndex == 0) return;
    setState(() {
      _stepIndex--;
      _guideAnimationKey++;
    });
    _scheduleAutosave();
    _speakCurrentStep();
  }

  void _nextStep() {
    if (_stepIndex < widget.lesson.steps.length - 1) {
      final response = widget.lesson.steps[_stepIndex].response;
      widget.onProgress(_stepIndex + 1);
      setState(() {
        _stepIndex++;
        _guideAnimationKey++;
      });
      _scheduleAutosave();
      _showBuddyResponse(response);
      _speakCurrentStep();
      return;
    }
    widget.onProgress(widget.lesson.steps.length);
    _completeLesson();
  }

  void _showBuddyResponse(String response) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LocalizedText(response),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1500),
      ),
    );
    if (widget.soundEnabled) {
      unawaited(widget.audio.success(context.tr(response)));
    }
  }

  Future<void> _completeLesson() async {
    if (_isCompleting) return;
    final successMessage = context.tr('太棒啦，完成得真好！');
    setState(() => _isCompleting = true);
    var saved = false;
    try {
      final renderObject = _canvasKey.currentContext?.findRenderObject();
      final size = renderObject is RenderBox && renderObject.hasSize
          ? renderObject.size
          : const Size(720, 520);
      final pngBytes = await _renderDrawingPng(_strokes, size);
      await widget.onArtworkSaved(pngBytes);
      await widget.store.deleteDraft(_draftKey);
      _suppressDraftSave = true;
      saved = true;
      unawaited(widget.audio.success(successMessage));
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    setState(() => _isCompleting = false);
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => LessonStoryResultDialog(
        lesson: widget.lesson,
        strokes: List<DrawingStroke>.unmodifiable(_strokes),
        saved: saved,
      ),
    );
    if (!mounted) return;
    if (result == 'restart') {
      setState(() {
        _stepIndex = 0;
        _strokes.clear();
        _redoStack.clear();
        _suppressDraftSave = false;
      });
      widget.onProgress(0);
      _ignoreStorageError(widget.store.deleteDraft(_draftKey));
    } else if (result == 'catalog') {
      widget.onFinish();
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 760 && constraints.maxHeight >= 520;
        final canvas = _buildCanvas();
        final steps = _buildStepPanel();
        if (sideBySide) {
          return Row(
            children: [
              Expanded(child: canvas),
              const SizedBox(width: 16),
              SizedBox(width: 300, child: steps),
            ],
          );
        }
        return ListView(
          children: [
            SizedBox(
              height: math.max(330, constraints.maxHeight * .72),
              child: canvas,
            ),
            const SizedBox(height: 14),
            SizedBox(height: 430, child: steps),
          ],
        );
      },
    );
  }

  Widget _buildCanvas() {
    final colors = [
      (_orange, '橙色'),
      (const Color(0xFFFFA600), '黄色'),
      (const Color(0xFF20B26B), '绿色'),
      (const Color(0xFF45A7E8), '蓝色'),
      (const Color(0xFF8C63E8), '紫色'),
      (_ink, '深棕色'),
    ];
    return Column(
      children: [
        Expanded(
          child: RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TweenAnimationBuilder<double>(
                    key: ValueKey('lesson-guide-$_guideAnimationKey'),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 620),
                    curve: Curves.easeOutBack,
                    builder: (context, value, child) {
                      return Listener(
                        key: const ValueKey('lesson-guided-canvas'),
                        behavior: HitTestBehavior.opaque,
                        onPointerDown: _startStroke,
                        onPointerMove: _extendStroke,
                        onPointerUp: _endStroke,
                        onPointerCancel: _endStroke,
                        child: Transform.translate(
                          offset: _canvasView.offset,
                          child: Transform.scale(
                            scale: _canvasView.scale,
                            alignment: Alignment.topLeft,
                            child: RepaintBoundary(
                              key: _canvasKey,
                              child: CustomPaint(
                                painter: NativeCanvasPainter(
                                  strokes: _strokes,
                                  guide: _showGuide
                                      ? LessonGuidePainter(
                                          art: widget.lesson.art,
                                          visibleSteps: _stepIndex + 1,
                                          accent: widget.lesson.color,
                                          animationProgress: value.clamp(0, 1),
                                        )
                                      : null,
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    child: const SizedBox.expand(),
                  ),
                  if (_canvasView.scale > 1.01)
                    Positioned(
                      right: 14,
                      top: 72,
                      child: Material(
                        color: const Color(0xFFFFF8D9).withValues(alpha: .94),
                        borderRadius: BorderRadius.circular(99),
                        child: IconButton(
                          key: const ValueKey('lesson-reset-view'),
                          tooltip: context.tr('复位画布'),
                          onPressed: _resetCanvasView,
                          icon: const Icon(Icons.center_focus_strong_rounded),
                          color: _brown,
                        ),
                      ),
                    ),
                  Positioned(
                    left: 14,
                    top: 14,
                    child: StoryPaper(
                      color: Colors.white.withValues(alpha: .88),
                      borderRadius: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shadow: false,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const StudioBuddy(size: 30),
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 260),
                            child: LocalizedText(
                              widget.lesson.steps[_stepIndex].storyBeat,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _ink,
                                fontWeight: FontWeight.w900,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.only(left: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .94),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.visibility_outlined,
                            size: 18,
                            color: _brown,
                          ),
                          const SizedBox(width: 5),
                          const LocalizedText(
                            '显示提示',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: _ink,
                            ),
                          ),
                          Switch(
                            value: _showGuide,
                            activeTrackColor: _mint,
                            activeThumbColor: const Color(0xFF07523E),
                            onChanged: (value) =>
                                setState(() => _showGuide = value),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          height: 62,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ToolChip(
                  icon: Icons.edit_rounded,
                  selected: _tool == DrawingTool.crayon,
                  onTap: () => setState(() => _tool = DrawingTool.crayon),
                  tooltip: '蜡笔',
                ),
                const SizedBox(width: 5),
                ToolChip(
                  icon: Icons.cleaning_services_rounded,
                  selected: _tool == DrawingTool.eraser,
                  onTap: () => setState(() => _tool = DrawingTool.eraser),
                  tooltip: '橡皮',
                ),
                const SizedBox(width: 5),
                ToolChip(
                  icon: Icons.undo_rounded,
                  selected: false,
                  onTap: _canUndo ? _undo : null,
                  tooltip: '撤销',
                ),
                const SizedBox(width: 5),
                ToolChip(
                  icon: Icons.redo_rounded,
                  selected: false,
                  onTap: _canRedo ? _redo : null,
                  tooltip: '重做',
                ),
                const SizedBox(width: 10),
                for (final item in colors) ...[
                  Tooltip(
                    message: item.$2,
                    child: Semantics(
                      button: true,
                      selected:
                          _color == item.$1 && _tool != DrawingTool.eraser,
                      label: context.tr('选择${item.$2}'),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(99),
                        onTap: () => setState(() {
                          _color = item.$1;
                          _tool = DrawingTool.crayon;
                        }),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: item.$1,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  _color == item.$1 &&
                                      _tool != DrawingTool.eraser
                                  ? _ink
                                  : Colors.white,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
                SizedBox(
                  width: 120,
                  child: Slider(
                    value: _width,
                    min: 4,
                    max: 24,
                    divisions: 10,
                    activeColor: _color,
                    onChanged: (value) => setState(() => _width = value),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: context.tr('清空画布'),
                  onPressed: _strokes.isEmpty ? null : _confirmClear,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStepPanel() {
    final step = widget.lesson.steps[_stepIndex];
    final isLast = _stepIndex == widget.lesson.steps.length - 1;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .07),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: widget.lesson.color,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: LocalizedText(
                  '第 ${_stepIndex + 1} / ${widget.lesson.steps.length} 步',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: _ink,
                  ),
                ),
              ),
              const Spacer(),
              IconButton.filledTonal(
                key: const ValueKey('lesson-speak-step'),
                tooltip: context.tr('朗读本步骤'),
                onPressed: widget.soundEnabled ? _speakCurrentStep : null,
                icon: Icon(
                  widget.soundEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: (_stepIndex + 1) / widget.lesson.steps.length,
              minHeight: 7,
              backgroundColor: const Color(0xFFF3E9DC),
              color: _orange,
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LessonStoryCallout(
                    lesson: widget.lesson,
                    step: step,
                    isFirstStep: _stepIndex == 0,
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 145,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: widget.lesson.color.withValues(alpha: .72),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: CustomPaint(
                      painter: LessonGuidePainter(
                        art: widget.lesson.art,
                        visibleSteps: _stepIndex + 1,
                        accent: widget.lesson.color,
                        preview: true,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  LocalizedText(
                    step.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 7),
                  LocalizedText(
                    step.description,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: _muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4D6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_rounded,
                          color: Color(0xFFE49A00),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: LocalizedText(
                            step.tip,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.35,
                              color: _ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              OutlinedButton.icon(
                key: const ValueKey('lesson-previous-step'),
                onPressed: _stepIndex == 0 ? null : _previousStep,
                icon: const Icon(Icons.arrow_back_rounded),
                label: const LocalizedText('上一步'),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('lesson-next-step'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isCompleting ? null : _nextStep,
                  icon: _isCompleting
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          isLast
                              ? Icons.celebration_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                  label: LocalizedText(
                    _isCompleting ? '正在保存…' : (isLast ? '完成课程' : '下一步'),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LessonStoryCallout extends StatelessWidget {
  const LessonStoryCallout({
    super.key,
    required this.lesson,
    required this.step,
    required this.isFirstStep,
  });

  final DrawingLesson lesson;
  final LessonStep step;
  final bool isFirstStep;

  @override
  Widget build(BuildContext context) {
    return StoryPaper(
      color: lesson.color.withValues(alpha: .58),
      borderRadius: 22,
      padding: const EdgeInsets.all(12),
      shadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StudioBuddy(size: 42),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LocalizedText(
                  isFirstStep ? lesson.storyTitle : step.storyBeat,
                  style: const TextStyle(
                    color: _ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                LocalizedText(
                  isFirstStep ? lesson.storyIntro : step.response,
                  style: const TextStyle(
                    color: _muted,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LessonStoryResultDialog extends StatelessWidget {
  const LessonStoryResultDialog({
    super.key,
    required this.lesson,
    required this.strokes,
    required this.saved,
  });

  final DrawingLesson lesson;
  final List<DrawingStroke> strokes;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(22),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: StoryPaper(
          color: StudioVisuals.paper,
          borderRadius: 30,
          padding: const EdgeInsets.all(20),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 560;
              final preview = AspectRatio(
                aspectRatio: 1.26,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: CustomPaint(
                    painter: NativeCanvasPainter(
                      strokes: strokes,
                      guide: strokes.isEmpty
                          ? LessonGuidePainter(
                              art: lesson.art,
                              visibleSteps: lesson.steps.length,
                              accent: lesson.color,
                              preview: true,
                            )
                          : null,
                    ),
                    child: const SizedBox.expand(),
                  ),
                ),
              );
              final story = Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const StudioBuddy(size: 58),
                  const SizedBox(height: 10),
                  const LocalizedText(
                    '画好啦！',
                    style: TextStyle(
                      fontSize: 22,
                      color: _ink,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  BrushStrokeBadge(
                    label: context.tr(lesson.completionTitle),
                    icon: Icons.auto_stories_rounded,
                    fontSize: 20,
                    color: lesson.color,
                  ),
                  const SizedBox(height: 12),
                  LocalizedText(
                    lesson.completionStory,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      color: _ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LocalizedText(
                    saved
                        ? '每一笔都很特别，作品已经自动保存到作品集啦！'
                        : '故事完成了，但作品保存失败，请检查设备存储空间。',
                    style: const TextStyle(
                      color: _muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              );
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (wide)
                    Row(
                      children: [
                        Expanded(child: preview),
                        const SizedBox(width: 18),
                        Expanded(child: story),
                      ],
                    )
                  else ...[
                    preview,
                    const SizedBox(height: 14),
                    story,
                  ],
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, 'restart'),
                        child: const LocalizedText('再画一次'),
                      ),
                      const SizedBox(width: 10),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, 'catalog'),
                        child: const LocalizedText('返回课程'),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class LessonGuidePainter extends CustomPainter {
  LessonGuidePainter({
    required this.art,
    required this.visibleSteps,
    required this.accent,
    this.preview = false,
    this.animationProgress = 1,
  });

  final LessonArt art;
  final int visibleSteps;
  final Color accent;
  final bool preview;
  final double animationProgress;

  Paint _linePaint(int stage, double scale) {
    final isCurrent = stage == visibleSteps - 1;
    final currentProgress = preview || !isCurrent ? 1.0 : animationProgress;
    final currentAlpha = .25 + .75 * currentProgress;
    return Paint()
      ..color = preview
          ? _ink.withValues(alpha: .78)
          : (isCurrent
                ? _orange.withValues(alpha: .58 * currentAlpha)
                : _brown.withValues(alpha: .24))
      ..strokeWidth =
          (preview ? 4 : 5) *
          scale *
          (isCurrent ? .86 + .14 * currentProgress : 1)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
  }

  Paint _dotPaint(int stage) => Paint()
    ..color = preview
        ? _ink.withValues(alpha: .82)
        : (stage == visibleSteps - 1
              ? _orange.withValues(alpha: .62 * (.25 + .75 * animationProgress))
              : _brown.withValues(alpha: .28));

  void _strokePath(Canvas canvas, Path path, Paint paint, double scale) {
    if (preview) {
      canvas.drawPath(path, paint);
      return;
    }
    final dashed = Path();
    final dashLength = 12 * scale;
    final gapLength = 10 * scale;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dashLength, metric.length);
        dashed.addPath(metric.extractPath(distance, end), Offset.zero);
        distance = end + gapLength;
      }
    }
    canvas.drawPath(dashed, paint);
  }

  void _strokeCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
    double scale,
  ) => _strokePath(
    canvas,
    Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
    paint,
    scale,
  );

  void _strokeOval(Canvas canvas, Rect rect, Paint paint, double scale) =>
      _strokePath(canvas, Path()..addOval(rect), paint, scale);

  void _strokeRRect(Canvas canvas, RRect rect, Paint paint, double scale) =>
      _strokePath(canvas, Path()..addRRect(rect), paint, scale);

  void _strokeArc(
    Canvas canvas,
    Rect rect,
    double startAngle,
    double sweepAngle,
    Paint paint,
    double scale,
  ) => _strokePath(
    canvas,
    Path()..addArc(rect, startAngle, sweepAngle),
    paint,
    scale,
  );

  void _strokeLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint,
    double scale,
  ) => _strokePath(
    canvas,
    Path()
      ..moveTo(start.dx, start.dy)
      ..lineTo(end.dx, end.dy),
    paint,
    scale,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final unit = math.min(size.width, size.height);
    final scale = unit / 300;
    final center = Offset(size.width / 2, size.height / 2 + 7 * scale);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    switch (art) {
      case LessonArt.cat:
        _paintCat(canvas, scale);
      case LessonArt.dinosaur:
        _paintDinosaur(canvas, scale);
      case LessonArt.car:
        _paintCar(canvas, scale);
      case LessonArt.lantern:
        _paintLantern(canvas, scale);
    }
    canvas.restore();
  }

  void _paintCat(Canvas canvas, double s) {
    if (visibleSteps >= 1) {
      _strokeCircle(canvas, Offset(0, 4 * s), 72 * s, _linePaint(0, s), s);
    }
    if (visibleSteps >= 2) {
      final leftEar = Path()
        ..moveTo(-58 * s, -39 * s)
        ..lineTo(-47 * s, -102 * s)
        ..lineTo(-12 * s, -62 * s);
      final rightEar = Path()
        ..moveTo(58 * s, -39 * s)
        ..lineTo(47 * s, -102 * s)
        ..lineTo(12 * s, -62 * s);
      _strokePath(canvas, leftEar, _linePaint(1, s), s);
      _strokePath(canvas, rightEar, _linePaint(1, s), s);
    }
    if (visibleSteps >= 3) {
      final paint = _linePaint(2, s);
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(-27 * s, -3 * s),
          width: 25 * s,
          height: 18 * s,
        ),
        .12,
        math.pi * .78,
        paint,
        s,
      );
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(27 * s, -3 * s),
          width: 25 * s,
          height: 18 * s,
        ),
        .12,
        math.pi * .78,
        paint,
        s,
      );
      canvas.drawCircle(Offset(0, 18 * s), 5 * s, _dotPaint(2));
    }
    if (visibleSteps >= 4) {
      final paint = _linePaint(3, s);
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(-8 * s, 28 * s),
          width: 18 * s,
          height: 14 * s,
        ),
        0,
        math.pi,
        paint,
        s,
      );
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(8 * s, 28 * s),
          width: 18 * s,
          height: 14 * s,
        ),
        0,
        math.pi,
        paint,
        s,
      );
      for (final y in [19.0, 31.0, 43.0]) {
        _strokeLine(
          canvas,
          Offset(-18 * s, y * s),
          Offset(-84 * s, (y - 8) * s),
          paint,
          s,
        );
        _strokeLine(
          canvas,
          Offset(18 * s, y * s),
          Offset(84 * s, (y - 8) * s),
          paint,
          s,
        );
      }
    }
  }

  void _paintDinosaur(Canvas canvas, double s) {
    if (visibleSteps >= 1) {
      _strokeOval(
        canvas,
        Rect.fromCenter(
          center: Offset(-15 * s, 18 * s),
          width: 142 * s,
          height: 92 * s,
        ),
        _linePaint(0, s),
        s,
      );
    }
    if (visibleSteps >= 2) {
      final neck = Path()
        ..moveTo(36 * s, -5 * s)
        ..quadraticBezierTo(63 * s, -29 * s, 63 * s, -66 * s);
      _strokePath(canvas, neck, _linePaint(1, s), s);
      _strokeCircle(
        canvas,
        Offset(68 * s, -77 * s),
        31 * s,
        _linePaint(1, s),
        s,
      );
    }
    if (visibleSteps >= 3) {
      final paint = _linePaint(2, s);
      _strokeLine(
        canvas,
        Offset(-58 * s, 48 * s),
        Offset(-64 * s, 91 * s),
        paint,
        s,
      );
      _strokeLine(
        canvas,
        Offset(5 * s, 57 * s),
        Offset(10 * s, 91 * s),
        paint,
        s,
      );
      final tail = Path()
        ..moveTo(-82 * s, 4 * s)
        ..quadraticBezierTo(-122 * s, -3 * s, -130 * s, -38 * s);
      _strokePath(canvas, tail, paint, s);
    }
    if (visibleSteps >= 4) {
      final paint = _linePaint(3, s);
      for (var i = 0; i < 4; i++) {
        final x = (-58 + i * 30) * s;
        final spike = Path()
          ..moveTo(x, -25 * s)
          ..lineTo(x + 13 * s, -54 * s)
          ..lineTo(x + 24 * s, -24 * s);
        _strokePath(canvas, spike, paint, s);
      }
      canvas.drawCircle(Offset(78 * s, -83 * s), 4 * s, _dotPaint(3));
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(76 * s, -66 * s),
          width: 22 * s,
          height: 13 * s,
        ),
        0,
        math.pi,
        paint,
        s,
      );
    }
  }

  void _paintCar(Canvas canvas, double s) {
    if (visibleSteps >= 1) {
      _strokeRRect(
        canvas,
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, 18 * s),
            width: 188 * s,
            height: 66 * s,
          ),
          Radius.circular(17 * s),
        ),
        _linePaint(0, s),
        s,
      );
    }
    if (visibleSteps >= 2) {
      final roof = Path()
        ..moveTo(-58 * s, -15 * s)
        ..lineTo(-30 * s, -61 * s)
        ..lineTo(43 * s, -61 * s)
        ..lineTo(72 * s, -15 * s);
      _strokePath(canvas, roof, _linePaint(1, s), s);
    }
    if (visibleSteps >= 3) {
      final paint = _linePaint(2, s);
      _strokeCircle(canvas, Offset(-56 * s, 55 * s), 24 * s, paint, s);
      _strokeCircle(canvas, Offset(57 * s, 55 * s), 24 * s, paint, s);
      canvas.drawCircle(Offset(-56 * s, 55 * s), 7 * s, _dotPaint(2));
      canvas.drawCircle(Offset(57 * s, 55 * s), 7 * s, _dotPaint(2));
    }
    if (visibleSteps >= 4) {
      final paint = _linePaint(3, s);
      _strokeLine(
        canvas,
        Offset(3 * s, -57 * s),
        Offset(3 * s, -16 * s),
        paint,
        s,
      );
      _strokeLine(
        canvas,
        Offset(-28 * s, -55 * s),
        Offset(-49 * s, -17 * s),
        paint,
        s,
      );
      canvas.drawCircle(Offset(80 * s, 15 * s), 8 * s, _dotPaint(3));
      _strokeLine(
        canvas,
        Offset(-88 * s, 12 * s),
        Offset(-70 * s, 12 * s),
        paint,
        s,
      );
    }
  }

  void _paintLantern(Canvas canvas, double s) {
    if (visibleSteps >= 1) {
      _strokeOval(
        canvas,
        Rect.fromCenter(
          center: Offset(0, -8 * s),
          width: 126 * s,
          height: 150 * s,
        ),
        _linePaint(0, s),
        s,
      );
    }
    if (visibleSteps >= 2) {
      final paint = _linePaint(1, s);
      _strokeRRect(
        canvas,
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -87 * s),
            width: 72 * s,
            height: 18 * s,
          ),
          Radius.circular(5 * s),
        ),
        paint,
        s,
      );
      _strokeRRect(
        canvas,
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, 71 * s),
            width: 72 * s,
            height: 18 * s,
          ),
          Radius.circular(5 * s),
        ),
        paint,
        s,
      );
    }
    if (visibleSteps >= 3) {
      final paint = _linePaint(2, s);
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(0, -106 * s),
          width: 70 * s,
          height: 58 * s,
        ),
        math.pi,
        math.pi,
        paint,
        s,
      );
      _strokeLine(canvas, Offset(0, 81 * s), Offset(0, 123 * s), paint, s);
      for (final x in [-18.0, 0.0, 18.0]) {
        _strokeLine(
          canvas,
          Offset(x * s, 123 * s),
          Offset(x * s, 148 * s),
          paint,
          s,
        );
      }
    }
    if (visibleSteps >= 4) {
      final paint = _linePaint(3, s);
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(0, -8 * s),
          width: 72 * s,
          height: 148 * s,
        ),
        -math.pi / 2,
        math.pi,
        paint,
        s,
      );
      _strokeArc(
        canvas,
        Rect.fromCenter(
          center: Offset(0, -8 * s),
          width: 72 * s,
          height: 148 * s,
        ),
        math.pi / 2,
        math.pi,
        paint,
        s,
      );
      for (final offset in [
        const Offset(-90, -58),
        const Offset(92, -30),
        const Offset(-86, 36),
      ]) {
        canvas.drawCircle(offset * s, 5 * s, _dotPaint(3));
      }
    }
  }

  @override
  bool shouldRepaint(covariant LessonGuidePainter oldDelegate) {
    return oldDelegate.art != art ||
        oldDelegate.visibleSteps != visibleSteps ||
        oldDelegate.accent != accent ||
        oldDelegate.preview != preview ||
        oldDelegate.animationProgress != animationProgress;
  }
}

enum GalleryFilter { all, recent, favorite }

class GalleryPage extends StatefulWidget {
  const GalleryPage({
    super.key,
    required this.artworks,
    required this.onBack,
    required this.onCreateNew,
    required this.onEditArtwork,
    required this.onToggleFavorite,
    required this.onRename,
    required this.onDelete,
  });

  final List<GalleryArtwork> artworks;
  final VoidCallback onBack;
  final VoidCallback onCreateNew;
  final ValueChanged<GalleryArtwork> onEditArtwork;
  final ValueChanged<String> onToggleFavorite;
  final void Function(String id, String title) onRename;
  final ValueChanged<String> onDelete;

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  GalleryFilter _filter = GalleryFilter.all;
  String _query = '';
  String? _selectedArtworkId;

  GalleryArtwork? get _selectedArtwork {
    for (final artwork in widget.artworks) {
      if (artwork.id == _selectedArtworkId) return artwork;
    }
    return null;
  }

  List<GalleryArtwork> get _visibleArtworks {
    final filtered = switch (_filter) {
      GalleryFilter.all => widget.artworks,
      GalleryFilter.recent =>
        widget.artworks
            .where((artwork) => artwork.createdLabel != '上周')
            .toList(),
      GalleryFilter.favorite =>
        widget.artworks.where((artwork) => artwork.isFavorite).toList(),
    };
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return filtered;
    return filtered.where((artwork) {
      return artwork.title.toLowerCase().contains(query) ||
          artwork.createdLabel.toLowerCase().contains(query) ||
          _artworkSourceLabel(artwork).toLowerCase().contains(query);
    }).toList();
  }

  Future<void> _rename(GalleryArtwork artwork) async {
    var draftTitle = artwork.title;
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocalizedText('给作品换个名字'),
        content: TextFormField(
          key: const ValueKey('gallery-rename-field'),
          initialValue: artwork.title,
          autofocus: true,
          maxLength: 20,
          decoration: InputDecoration(
            labelText: context.tr('作品名称'),
            border: const OutlineInputBorder(),
          ),
          onChanged: (value) => draftTitle = value,
          onFieldSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const LocalizedText('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, draftTitle),
            child: const LocalizedText('保存名字'),
          ),
        ],
      ),
    );
    final trimmed = title?.trim();
    if (trimmed == null || trimmed.isEmpty || !mounted) return;
    widget.onRename(artwork.id, trimmed);
  }

  Future<void> _delete(GalleryArtwork artwork) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocalizedText('删除这幅作品吗？'),
        content: LocalizedText('「${artwork.title}」删除后无法恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const LocalizedText('保留作品'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB33A2B),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const LocalizedText('确认删除'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _selectedArtworkId = null);
    widget.onDelete(artwork.id);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedArtwork;
    return AppPage(
      title: selected == null ? '我的作品集' : '作品详情 · ${selected.title}',
      onBack: selected == null
          ? widget.onBack
          : () => setState(() => _selectedArtworkId = null),
      child: selected == null
          ? GalleryOverview(
              artworks: _visibleArtworks,
              totalCount: widget.artworks.length,
              favoriteCount: widget.artworks
                  .where((artwork) => artwork.isFavorite)
                  .length,
              createdCount: widget.artworks
                  .where((artwork) => artwork.isUserCreated)
                  .length,
              filter: _filter,
              query: _query,
              onFilter: (filter) => setState(() => _filter = filter),
              onQueryChanged: (query) => setState(() => _query = query),
              onOpen: (artwork) =>
                  setState(() => _selectedArtworkId = artwork.id),
              onCreateNew: widget.onCreateNew,
              onToggleFavorite: widget.onToggleFavorite,
            )
          : GalleryArtworkDetail(
              artwork: selected,
              onFavorite: () => widget.onToggleFavorite(selected.id),
              onCreateNew: widget.onCreateNew,
              onEdit: selected.source == 'free' && selected.replayData != null
                  ? () => widget.onEditArtwork(selected)
                  : null,
              onRename: selected.isUserCreated ? () => _rename(selected) : null,
              onDelete: selected.isUserCreated ? () => _delete(selected) : null,
            ),
    );
  }
}

class GalleryOverview extends StatelessWidget {
  const GalleryOverview({
    super.key,
    required this.artworks,
    required this.totalCount,
    required this.favoriteCount,
    required this.createdCount,
    required this.filter,
    required this.query,
    required this.onFilter,
    required this.onQueryChanged,
    required this.onOpen,
    required this.onCreateNew,
    required this.onToggleFavorite,
  });

  final List<GalleryArtwork> artworks;
  final int totalCount;
  final int favoriteCount;
  final int createdCount;
  final GalleryFilter filter;
  final String query;
  final ValueChanged<GalleryFilter> onFilter;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<GalleryArtwork> onOpen;
  final VoidCallback onCreateNew;
  final ValueChanged<String> onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxExtent = constraints.maxWidth >= 760 ? 250.0 : 230.0;
        return ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            GalleryHero(
              artworks: artworks.isEmpty ? const [] : artworks.take(3).toList(),
              totalCount: totalCount,
              favoriteCount: favoriteCount,
              createdCount: createdCount,
              onCreateNew: onCreateNew,
            ),
            const SizedBox(height: 18),
            TextFormField(
              key: const ValueKey('gallery-search'),
              initialValue: query,
              onChanged: onQueryChanged,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search_rounded),
                hintText: context.tr('搜索作品'),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        GalleryFilterChip(
                          label: '全部',
                          filter: GalleryFilter.all,
                          selected: filter == GalleryFilter.all,
                          onTap: onFilter,
                        ),
                        const SizedBox(width: 9),
                        GalleryFilterChip(
                          label: '最近',
                          filter: GalleryFilter.recent,
                          selected: filter == GalleryFilter.recent,
                          onTap: onFilter,
                        ),
                        const SizedBox(width: 9),
                        GalleryFilterChip(
                          label: '收藏',
                          filter: GalleryFilter.favorite,
                          selected: filter == GalleryFilter.favorite,
                          onTap: onFilter,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                LocalizedText(
                  '${artworks.length} 幅作品',
                  style: const TextStyle(
                    color: _muted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (artworks.isEmpty)
              GalleryEmptyState(
                isFavorite: filter == GalleryFilter.favorite,
                onCreateNew: onCreateNew,
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: maxExtent,
                  mainAxisExtent: 250,
                  mainAxisSpacing: 14,
                  crossAxisSpacing: 14,
                ),
                itemCount: artworks.length,
                itemBuilder: (context, index) {
                  final artwork = artworks[index];
                  return GalleryArtworkCard(
                    artwork: artwork,
                    onTap: () => onOpen(artwork),
                    onFavorite: () => onToggleFavorite(artwork.id),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class GalleryFilterChip extends StatelessWidget {
  const GalleryFilterChip({
    super.key,
    required this.label,
    required this.filter,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final GalleryFilter filter;
  final bool selected;
  final ValueChanged<GalleryFilter> onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      key: ValueKey('gallery-filter-$label'),
      label: LocalizedText(label),
      avatar: Icon(
        filter == GalleryFilter.favorite
            ? Icons.favorite_rounded
            : filter == GalleryFilter.recent
            ? Icons.schedule_rounded
            : Icons.grid_view_rounded,
        size: 18,
      ),
      selected: selected,
      selectedColor: _butter,
      side: BorderSide.none,
      labelStyle: const TextStyle(color: _ink, fontWeight: FontWeight.w900),
      onSelected: (_) => onTap(filter),
    );
  }
}

class GalleryHero extends StatelessWidget {
  const GalleryHero({
    super.key,
    required this.artworks,
    required this.totalCount,
    required this.favoriteCount,
    required this.createdCount,
    required this.onCreateNew,
  });

  final List<GalleryArtwork> artworks;
  final int totalCount;
  final int favoriteCount;
  final int createdCount;
  final VoidCallback onCreateNew;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
      decoration: BoxDecoration(
        color: _butter,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _brown.withValues(alpha: .12),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showPreview =
              constraints.maxWidth >= 560 && artworks.isNotEmpty;
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const LocalizedText(
                      '米娅的小画展',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const LocalizedText(
                      '每一幅画，都是独一无二的小故事。',
                      style: TextStyle(
                        color: _muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        GalleryStat(
                          icon: Icons.photo_library_rounded,
                          text: '$totalCount 幅作品',
                        ),
                        GalleryStat(
                          icon: Icons.favorite_rounded,
                          text: '$favoriteCount 个收藏',
                        ),
                        GalleryStat(
                          icon: Icons.brush_rounded,
                          text: '$createdCount 幅新画',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const ValueKey('gallery-create-new'),
                      style: FilledButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: onCreateNew,
                      icon: const Icon(Icons.add_rounded),
                      label: const LocalizedText(
                        '画一幅新的',
                        style: TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
              if (showPreview) ...[
                const SizedBox(width: 18),
                SizedBox(
                  width: 230,
                  height: 132,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (var i = 0; i < artworks.length; i++)
                        Transform.translate(
                          offset: Offset((i - 1) * 44, i.isEven ? -3 : 5),
                          child: Transform.rotate(
                            angle: (i - 1) * .08,
                            child: Container(
                              width: 108,
                              height: 116,
                              padding: const EdgeInsets.all(7),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: .12),
                                    blurRadius: 12,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: ArtworkThumbnail(artwork: artworks[i]),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class GalleryStat extends StatelessWidget {
  const GalleryStat({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: _brown, size: 16),
          const SizedBox(width: 5),
          LocalizedText(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: _ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class GalleryArtworkCard extends StatelessWidget {
  const GalleryArtworkCard({
    super.key,
    required this.artwork,
    required this.onTap,
    required this.onFavorite,
  });

  final GalleryArtwork artwork;
  final VoidCallback onTap;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        key: ValueKey('gallery-card-${artwork.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(child: ArtworkThumbnail(artwork: artwork)),
                    Positioned(
                      top: 7,
                      right: 7,
                      child: IconButton.filled(
                        key: ValueKey('gallery-favorite-${artwork.id}'),
                        tooltip: context.tr(
                          artwork.isFavorite ? '取消收藏' : '收藏作品',
                        ),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white.withValues(alpha: .92),
                          foregroundColor: artwork.isFavorite
                              ? _orange
                              : _brown,
                        ),
                        onPressed: onFavorite,
                        icon: Icon(
                          artwork.isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              LocalizedText(
                artwork.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(
                    artwork.isUserCreated
                        ? Icons.brush_rounded
                        : Icons.auto_awesome_rounded,
                    size: 14,
                    color: _muted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: LocalizedText(
                      '${_artworkSourceLabel(artwork)} · ${artwork.createdLabel}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: _muted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: _orange,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ArtworkThumbnail extends StatelessWidget {
  const ArtworkThumbnail({super.key, required this.artwork});

  final GalleryArtwork artwork;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(
        color: artwork.color,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: artwork.pngBytes != null
              ? Image.memory(
                  artwork.pngBytes!,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                )
              : CustomPaint(
                  painter: SketchPainter(artwork.kind ?? SketchKind.sun),
                  child: const SizedBox.expand(),
                ),
        ),
      ),
    );
  }
}

class GalleryArtworkDetail extends StatefulWidget {
  const GalleryArtworkDetail({
    super.key,
    required this.artwork,
    required this.onFavorite,
    required this.onCreateNew,
    this.onEdit,
    this.onRename,
    this.onDelete,
  });

  final GalleryArtwork artwork;
  final VoidCallback onFavorite;
  final VoidCallback onCreateNew;
  final VoidCallback? onEdit;
  final VoidCallback? onRename;
  final VoidCallback? onDelete;

  @override
  State<GalleryArtworkDetail> createState() => _GalleryArtworkDetailState();
}

class _GalleryArtworkDetailState extends State<GalleryArtworkDetail> {
  final _previewKey = GlobalKey();

  Future<void> _exportPreview() async {
    final boundary =
        _previewKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return;
    try {
      final image = await boundary.toImage(
        pixelRatio: AppConstants.exportPixelRatio,
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('Unable to export artwork preview');
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      await GalleryExportService.savePng(
        bytes,
        name: 'little_artist_${DateTime.now().millisecondsSinceEpoch}',
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocalizedText('PNG 已导出到相册'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocalizedText('导出失败，请确认相册权限已开启'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final artwork = widget.artwork;
    return LayoutBuilder(
      builder: (context, constraints) {
        final sideBySide =
            constraints.maxWidth >= 720 && constraints.maxHeight >= 500;
        final preview = RepaintBoundary(
          key: _previewKey,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
            ),
            child: ArtworkThumbnail(artwork: artwork),
          ),
        );
        final details = Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: artwork.color,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: LocalizedText(
                      artwork.isUserCreated ? '我的创作' : '画室示例',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: _ink,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    key: ValueKey('gallery-detail-favorite-${artwork.id}'),
                    tooltip: context.tr(artwork.isFavorite ? '取消收藏' : '收藏作品'),
                    onPressed: widget.onFavorite,
                    icon: Icon(
                      artwork.isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: artwork.isFavorite ? _orange : _brown,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              LocalizedText(
                artwork.title,
                style: const TextStyle(
                  fontSize: 29,
                  height: 1.1,
                  fontWeight: FontWeight.w900,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              LocalizedText(
                '${artwork.createdLabel}完成',
                style: const TextStyle(
                  color: _muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4D6),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.auto_awesome_rounded, color: _orange, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: LocalizedText(
                        '每一次创作都值得被好好收藏。给喜欢的作品点一颗爱心吧！',
                        style: TextStyle(
                          height: 1.4,
                          color: _ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const LocalizedText(
                '作品信息',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 8),
              GalleryInfoRow(
                icon: Icons.schedule_rounded,
                label: '完成时间',
                value: artwork.createdLabel,
              ),
              const SizedBox(height: 8),
              GalleryInfoRow(
                icon: Icons.palette_rounded,
                label: '创作工具',
                value: _artworkSourceLabel(artwork),
              ),
              const SizedBox(height: 8),
              const GalleryInfoRow(
                icon: Icons.crop_landscape_rounded,
                label: '画布形式',
                value: '横屏画布',
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _orange,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: widget.onCreateNew,
                  icon: const Icon(Icons.brush_rounded),
                  label: const LocalizedText(
                    '再画一幅',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              if (widget.onEdit != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const ValueKey('gallery-continue-edit'),
                    onPressed: widget.onEdit,
                    icon: const Icon(Icons.draw_rounded),
                    label: const LocalizedText('继续编辑原作品'),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const ValueKey('gallery-export-png'),
                  onPressed: _exportPreview,
                  icon: const Icon(Icons.download_rounded),
                  label: const LocalizedText('导出 PNG 到相册'),
                ),
              ),
              if (widget.onRename != null || widget.onDelete != null) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (widget.onRename != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('gallery-rename'),
                          onPressed: widget.onRename,
                          icon: const Icon(Icons.edit_rounded),
                          label: const LocalizedText('重命名'),
                        ),
                      ),
                    if (widget.onRename != null && widget.onDelete != null)
                      const SizedBox(width: 10),
                    if (widget.onDelete != null)
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('gallery-delete'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFFB33A2B),
                          ),
                          onPressed: widget.onDelete,
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const LocalizedText('删除'),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );

        if (sideBySide) {
          return Row(
            children: [
              Expanded(child: preview),
              const SizedBox(width: 16),
              SizedBox(width: 330, child: details),
            ],
          );
        }
        return ListView(
          children: [
            SizedBox(height: 340, child: preview),
            const SizedBox(height: 14),
            SizedBox(height: artwork.isUserCreated ? 505 : 395, child: details),
          ],
        );
      },
    );
  }
}

class GalleryInfoRow extends StatelessWidget {
  const GalleryInfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: _brown),
        const SizedBox(width: 8),
        LocalizedText(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: _muted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        LocalizedText(
          value,
          style: const TextStyle(
            fontSize: 13,
            color: _ink,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}

class GalleryEmptyState extends StatelessWidget {
  const GalleryEmptyState({
    super.key,
    required this.isFavorite,
    required this.onCreateNew,
  });

  final bool isFavorite;
  final VoidCallback onCreateNew;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 240),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isFavorite
                ? Icons.favorite_border_rounded
                : Icons.photo_library_outlined,
            size: 52,
            color: _brown,
          ),
          const SizedBox(height: 12),
          LocalizedText(
            isFavorite ? '还没有收藏作品' : '作品集还是空的',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: _ink,
            ),
          ),
          const SizedBox(height: 6),
          LocalizedText(
            isFavorite ? '看到喜欢的作品，就点亮右上角的爱心。' : '去画板完成第一幅作品吧！',
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          if (!isFavorite)
            FilledButton.icon(
              onPressed: onCreateNew,
              icon: const Icon(Icons.brush_rounded),
              label: const LocalizedText('开始画画'),
            ),
        ],
      ),
    );
  }
}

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

const _theaterStories = <TheaterStoryTemplate>[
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
    storyId: json['storyId'] as String? ?? _theaterStories.first.id,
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

class AnimationPage extends StatefulWidget {
  const AnimationPage({
    super.key,
    required this.onBack,
    required this.artworks,
    required this.audio,
    required this.store,
    required this.onDirectorPremiere,
  });

  final VoidCallback onBack;
  final List<GalleryArtwork> artworks;
  final StudioAudio audio;
  final ArtistStore store;
  final Future<bool> Function(String projectId) onDirectorPremiere;

  @override
  State<AnimationPage> createState() => _AnimationPageState();
}

class _AnimationPageState extends State<AnimationPage>
    with SingleTickerProviderStateMixin {
  static const _draftKey = 'animation-theater-project';
  static const _actDuration = Duration(seconds: 5);

  late final AnimationController _controller;
  final Stopwatch _recordingClock = Stopwatch();
  Timer? _recordingTimer;
  Timer? _autosaveTimer;
  TheaterProject? _project;
  TheaterScreen _screen = TheaterScreen.lobby;
  late String _selectedArtworkId;
  bool _loading = true;
  bool _recording = false;
  bool _cinemaFinished = false;
  bool _earnedDirectorReward = false;
  int _cinemaActIndex = 0;
  int _lastPlaybackMilliseconds = 0;

  TheaterStoryTemplate get _story => _theaterStories.firstWhere(
    (story) => story.id == _project!.storyId,
    orElse: () => _theaterStories.first,
  );

  TheaterActProject get _activeAct => _project!.acts[_project!.activeActIndex];

  TheaterActProject get _playingAct => _screen == TheaterScreen.cinema
      ? _project!.acts[_cinemaActIndex]
      : _activeAct;

  GalleryArtwork get _selectedArtwork => widget.artworks.firstWhere(
    (artwork) => artwork.id == (_project?.artworkId ?? _selectedArtworkId),
    orElse: () => widget.artworks.first,
  );

  @override
  void initState() {
    super.initState();
    _selectedArtworkId = widget.artworks.first.id;
    _controller = AnimationController(vsync: this, duration: _actDuration)
      ..addListener(_onPlaybackTick)
      ..addStatusListener(_onPlaybackStatus);
    _restoreProject();
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _autosaveTimer?.cancel();
    _recordingClock.stop();
    if (_project != null) _ignoreStorageError(_persistProject());
    _controller.dispose();
    super.dispose();
  }

  Future<void> _restoreProject() async {
    final draft = await widget.store.loadDraft(_draftKey);
    TheaterProject? restored;
    if (draft != null) {
      try {
        final candidate = TheaterProject.fromJson(draft);
        final validStory = _theaterStories.any(
          (story) => story.id == candidate.storyId,
        );
        if (validStory && candidate.acts.length == 3) restored = candidate;
      } catch (_) {
        restored = null;
      }
    }
    if (!mounted) return;
    setState(() {
      _project = restored;
      if (restored != null &&
          widget.artworks.any((item) => item.id == restored!.artworkId)) {
        _selectedArtworkId = restored.artworkId;
      }
      _loading = false;
    });
  }

  Future<void> _persistProject() async {
    final project = _project;
    if (project == null) return;
    await widget.store.saveDraft(_draftKey, project.toJson());
  }

  void _scheduleAutosave() {
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 450), _persistProject);
  }

  void _startStory(TheaterStoryTemplate story) {
    _stopRecording();
    _controller.stop();
    setState(() {
      _project = TheaterProject(
        id: 'theater-${DateTime.now().microsecondsSinceEpoch}',
        storyId: story.id,
        artworkId: _selectedArtworkId,
        acts: [
          for (var index = 0; index < 3; index++)
            TheaterActProject(background: story.background),
        ],
      );
      _screen = TheaterScreen.studio;
      _cinemaFinished = false;
      _earnedDirectorReward = false;
    });
    _scheduleAutosave();
    unawaited(widget.audio.speak(context.tr(story.subtitle)));
  }

  void _continueProject() {
    if (_project == null) return;
    setState(() => _screen = TheaterScreen.studio);
  }

  void _selectAct(int index) {
    _stopRecording();
    _controller.stop();
    setState(() {
      _project!.activeActIndex = index;
      _lastPlaybackMilliseconds = 0;
    });
    _scheduleAutosave();
  }

  void _startRecording() {
    _controller.stop();
    final act = _activeAct;
    setState(() {
      act.points
        ..clear()
        ..add(const TheaterMotionPoint(milliseconds: 0, x: .5, y: .56));
      act.cues.clear();
      _recording = true;
    });
    _recordingClock
      ..reset()
      ..start();
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(milliseconds: 80), (_) {
      if (_recordingClock.elapsed >= _actDuration) _stopRecording();
    });
    unawaited(widget.audio.theaterEffect('premiere'));
  }

  void _stopRecording() {
    if (!_recording) return;
    _recordingTimer?.cancel();
    _recordingClock.stop();
    if (mounted) setState(() => _recording = false);
    _scheduleAutosave();
  }

  void _recordPosition(Offset localPosition, Size size) {
    if (!_recording || size.isEmpty) return;
    final milliseconds = _recordingClock.elapsedMilliseconds.clamp(
      0,
      _actDuration.inMilliseconds,
    );
    final point = TheaterMotionPoint(
      milliseconds: milliseconds,
      x: (localPosition.dx / size.width).clamp(.10, .90),
      y: (localPosition.dy / size.height).clamp(.14, .86),
    );
    final points = _activeAct.points;
    if (points.isNotEmpty && milliseconds - points.last.milliseconds < 16) {
      return;
    }
    setState(() => points.add(point));
  }

  void _addAction(TheaterAction action) {
    if (!_recording) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocalizedText('先点击“开始表演”，再加入动作贴纸'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final milliseconds = _recordingClock.elapsedMilliseconds.clamp(
      0,
      _actDuration.inMilliseconds,
    );
    setState(
      () => _activeAct.cues.add(
        TheaterActionCue(milliseconds: milliseconds, action: action),
      ),
    );
    _scheduleAutosave();
    unawaited(widget.audio.theaterEffect(action.name));
  }

  void _playActiveAct() {
    _stopRecording();
    if (!_activeAct.hasPerformance) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: LocalizedText('先录一段表演再回放吧！')));
      return;
    }
    setState(() {
      _lastPlaybackMilliseconds = 0;
      _cinemaFinished = false;
    });
    _controller.forward(from: 0);
  }

  Future<void> _openCinema() async {
    _stopRecording();
    _controller.stop();
    final project = _project!;
    await _persistProject();
    final earned = await widget.onDirectorPremiere(project.id);
    if (!mounted) return;
    setState(() {
      _screen = TheaterScreen.cinema;
      _cinemaActIndex = 0;
      _cinemaFinished = false;
      _earnedDirectorReward = earned;
      _lastPlaybackMilliseconds = 0;
    });
    unawaited(widget.audio.theaterEffect('premiere'));
    _controller.forward(from: 0);
  }

  void _onPlaybackTick() {
    if (_project == null || !_controller.isAnimating) return;
    final current = (_controller.value * _actDuration.inMilliseconds).round();
    if (current < _lastPlaybackMilliseconds) _lastPlaybackMilliseconds = 0;
    for (final cue in _playingAct.cues) {
      if (cue.milliseconds > _lastPlaybackMilliseconds &&
          cue.milliseconds <= current) {
        unawaited(widget.audio.theaterEffect(cue.action.name));
      }
    }
    _lastPlaybackMilliseconds = current;
  }

  void _onPlaybackStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    if (_screen == TheaterScreen.cinema && _cinemaActIndex < 2) {
      setState(() {
        _cinemaActIndex++;
        _lastPlaybackMilliseconds = 0;
      });
      _controller.forward(from: 0);
    } else if (_screen == TheaterScreen.cinema) {
      setState(() => _cinemaFinished = true);
      unawaited(widget.audio.success(context.tr('首映成功，掌声送给小导演！')));
    }
  }

  Offset _positionAt(TheaterActProject act, int milliseconds) {
    if (act.points.isEmpty) return const Offset(.5, .56);
    if (act.points.length == 1 ||
        milliseconds <= act.points.first.milliseconds) {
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

  (TheaterAction, double)? _activeCueAt(
    TheaterActProject act,
    int milliseconds,
  ) {
    for (final cue in act.cues.reversed) {
      final distance = (milliseconds - cue.milliseconds).abs();
      if (distance <= 420) {
        return (cue.action, 1 - distance / 420);
      }
    }
    return null;
  }

  Widget _actorWithAction(Widget actor, (TheaterAction, double)? cue) {
    if (cue == null) return actor;
    final action = cue.$1;
    final value = Curves.easeOut.transform(cue.$2.clamp(0, 1));
    return switch (action) {
      TheaterAction.jump => Transform.translate(
        offset: Offset(0, -math.sin(value * math.pi) * 70),
        child: actor,
      ),
      TheaterAction.blink => Transform.scale(
        scaleY: value > .35 ? .12 : 1,
        child: actor,
      ),
      TheaterAction.spin => Transform.rotate(
        angle: value * math.pi * 2,
        child: actor,
      ),
      TheaterAction.fly => Transform.translate(
        offset: Offset(0, -math.sin(value * math.pi) * 45),
        child: Transform.rotate(
          angle: math.sin(value * math.pi) * .18,
          child: actor,
        ),
      ),
      TheaterAction.magic => Transform.scale(
        scale: 1 + math.sin(value * math.pi) * .22,
        child: actor,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return AppPage(
        title: '动画小剧场',
        onBack: widget.onBack,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    return switch (_screen) {
      TheaterScreen.lobby => _buildLobby(),
      TheaterScreen.studio => _buildStudio(),
      TheaterScreen.cinema => _buildCinema(),
    };
  }

  Widget _buildLobby() {
    return AppPage(
      title: '动画小剧场',
      onBack: widget.onBack,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 760 ? 3 : 2;
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              StoryPaper(
                color: const Color(0xFFE8DEFF),
                borderRadius: 30,
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const StudioBuddy(size: 74),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LocalizedText(
                            '让你的画演一场故事',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 5),
                          LocalizedText(
                            '选演员、布舞台，再用手指亲自导演三幕动画。',
                            style: TextStyle(
                              color: _muted,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.movie_creation_rounded,
                      size: 54,
                      color: Color(0xFF5D3F9D),
                    ),
                  ],
                ),
              ),
              if (_project != null) ...[
                const SizedBox(height: 16),
                Material(
                  color: const Color(0xFFFFE9AD),
                  borderRadius: BorderRadius.circular(24),
                  child: InkWell(
                    key: const ValueKey('theater-continue-project'),
                    borderRadius: BorderRadius.circular(24),
                    onTap: _continueProject,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Icon(Icons.play_circle_fill_rounded, size: 38),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const LocalizedText(
                                  '继续上次的小剧场',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 17,
                                  ),
                                ),
                                LocalizedText(
                                  _story.title,
                                  style: const TextStyle(color: _muted),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              const LocalizedText(
                '第一步 · 选择演员',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: math.min(widget.artworks.length, 8),
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final artwork = widget.artworks[index];
                    final selected = artwork.id == _selectedArtworkId;
                    return InkWell(
                      key: ValueKey('theater-actor-${artwork.id}'),
                      borderRadius: BorderRadius.circular(20),
                      onTap: () =>
                          setState(() => _selectedArtworkId = artwork.id),
                      child: Container(
                        width: 112,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? _orange : const Color(0xFFE4D7CB),
                            width: selected ? 3 : 1,
                          ),
                        ),
                        child: ArtworkThumbnail(artwork: artwork),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 22),
              const LocalizedText(
                '第二步 · 选择故事',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisExtent: 158,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: _theaterStories.length,
                itemBuilder: (context, index) {
                  final story = _theaterStories[index];
                  return Material(
                    color: index.isEven
                        ? const Color(0xFFDDF4E7)
                        : const Color(0xFFDCEFFF),
                    borderRadius: BorderRadius.circular(25),
                    child: InkWell(
                      key: ValueKey('theater-story-${story.id}'),
                      borderRadius: BorderRadius.circular(25),
                      onTap: () => _startStory(story),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LocalizedText(
                              story.emoji,
                              style: const TextStyle(fontSize: 34),
                            ),
                            const Spacer(),
                            LocalizedText(
                              story.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 17,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 3),
                            LocalizedText(
                              story.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: _muted,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStudio() {
    return AppPage(
      title: '动画小剧场 · ${_story.title}',
      onBack: () {
        _stopRecording();
        _controller.stop();
        setState(() => _screen = TheaterScreen.lobby);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 780;
          final stage = _buildStage(cinema: false);
          final controls = _buildDirectorPanel();
          if (wide) {
            return Row(
              children: [
                Expanded(child: stage),
                const SizedBox(width: 16),
                SizedBox(width: 320, child: controls),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: stage),
              const SizedBox(height: 12),
              SizedBox(height: 315, child: controls),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStage({required bool cinema}) {
    final actIndex = cinema ? _cinemaActIndex : _project!.activeActIndex;
    final act = _project!.acts[actIndex];
    final scene = _story.scenes[actIndex];
    return LayoutBuilder(
      builder: (context, constraints) {
        final stageSize = constraints.biggest;
        return ClipRRect(
          borderRadius: BorderRadius.circular(cinema ? 34 : 30),
          child: GestureDetector(
            key: ValueKey(cinema ? 'theater-cinema-stage' : 'theater-stage'),
            behavior: HitTestBehavior.opaque,
            onPanStart: _recording
                ? (details) => _recordPosition(details.localPosition, stageSize)
                : null,
            onPanUpdate: _recording
                ? (details) => _recordPosition(details.localPosition, stageSize)
                : null,
            child: CustomPaint(
              painter: TheaterStagePainter(act.background),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      final milliseconds = _controller.isAnimating
                          ? (_controller.value * _actDuration.inMilliseconds)
                                .round()
                          : act.points.isEmpty
                          ? 0
                          : act.points.last.milliseconds;
                      final position = _positionAt(act, milliseconds);
                      final cue = _activeCueAt(act, milliseconds);
                      final width = cinema ? 184.0 : 158.0;
                      final height = cinema ? 160.0 : 138.0;
                      final actor = Container(
                        width: width,
                        height: height,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .94),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: .18),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(19),
                          child: ArtworkThumbnail(artwork: _selectedArtwork),
                        ),
                      );
                      return Positioned(
                        left: position.dx * stageSize.width - width / 2,
                        top: position.dy * stageSize.height - height / 2,
                        child: IgnorePointer(
                          child: _actorWithAction(actor, cue),
                        ),
                      );
                    },
                  ),
                  Positioned(
                    left: 14,
                    top: 14,
                    child: StoryPaper(
                      color: Colors.white.withValues(alpha: .90),
                      borderRadius: 19,
                      shadow: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${actIndex + 1}',
                            style: const TextStyle(
                              color: _orange,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 6),
                          LocalizedText(
                            scene.title,
                            style: const TextStyle(
                              color: _ink,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_recording)
                    const Positioned(
                      right: 14,
                      top: 14,
                      child: _RecordingBadge(),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDirectorPanel() {
    final activeIndex = _project!.activeActIndex;
    final scene = _story.scenes[activeIndex];
    return StoryPaper(
      color: Colors.white,
      borderRadius: 28,
      padding: const EdgeInsets.all(15),
      child: ListView(
        key: const ValueKey('theater-director-panel'),
        children: [
          const LocalizedText(
            '三幕故事卡',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var index = 0; index < 3; index++) ...[
                Expanded(
                  child: InkWell(
                    key: ValueKey('theater-act-$index'),
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _selectAct(index),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: activeIndex == index
                            ? const Color(0xFFFFE3DC)
                            : const Color(0xFFF5EFE7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: activeIndex == index
                              ? _orange
                              : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: activeIndex == index ? _orange : _brown,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Icon(
                            _project!.acts[index].hasPerformance
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 16,
                            color: _project!.acts[index].hasPerformance
                                ? const Color(0xFF1B7655)
                                : _muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (index < 2) const SizedBox(width: 6),
              ],
            ],
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(
                Icons.cloud_done_rounded,
                size: 16,
                color: Color(0xFF1B7655),
              ),
              SizedBox(width: 6),
              LocalizedText(
                '本地自动保存已开启',
                style: TextStyle(
                  color: Color(0xFF1B7655),
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 11),
          LocalizedText(
            scene.title,
            style: const TextStyle(
              color: _ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          LocalizedText(
            scene.prompt,
            style: const TextStyle(
              color: _muted,
              fontSize: 12,
              height: 1.35,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          const LocalizedText(
            '选择舞台背景',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final background in TheaterBackground.values)
                ChoiceChip(
                  key: ValueKey('theater-background-${background.name}'),
                  selected: _activeAct.background == background,
                  selectedColor: const Color(0xFFDDF4E7),
                  avatar: Icon(background.icon, size: 17),
                  label: LocalizedText(
                    background.label,
                    style: const TextStyle(fontSize: 11),
                  ),
                  onSelected: (_) {
                    setState(() => _activeAct.background = background);
                    _scheduleAutosave();
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          const LocalizedText(
            '动作贴纸与音效',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final action in TheaterAction.values)
                ActionChip(
                  key: ValueKey('theater-action-${action.name}'),
                  avatar: Icon(action.icon, size: 18),
                  label: LocalizedText(action.label),
                  onPressed: () => _addAction(action),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _recording
                  ? const Color(0xFFFFE1DC)
                  : const Color(0xFFFFF5D6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: LocalizedText(
              _recording ? '正在录制：拖动演员，并点击动作贴纸！' : '点击开始表演，再用手指拖着演员走。',
              style: const TextStyle(
                color: _ink,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const ValueKey('theater-record-toggle'),
            onPressed: _recording ? _stopRecording : _startRecording,
            style: FilledButton.styleFrom(
              backgroundColor: _recording ? const Color(0xFFB33A2B) : _orange,
            ),
            icon: Icon(
              _recording ? Icons.stop_rounded : Icons.fiber_manual_record,
            ),
            label: LocalizedText(_recording ? '停止录制' : '开始表演'),
          ),
          const SizedBox(height: 7),
          OutlinedButton.icon(
            key: const ValueKey('theater-play-act'),
            onPressed: _playActiveAct,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const LocalizedText('回放这一幕'),
          ),
          const SizedBox(height: 7),
          FilledButton.icon(
            key: const ValueKey('theater-premiere'),
            onPressed: _openCinema,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF5D3F9D),
            ),
            icon: const Icon(Icons.theaters_rounded),
            label: const LocalizedText('进入小小电影院'),
          ),
        ],
      ),
    );
  }

  Widget _buildCinema() {
    return AppPage(
      title: '小小电影院 · ${_story.title}',
      onBack: () {
        _controller.stop();
        setState(() => _screen = TheaterScreen.studio);
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF2E1738),
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: const Color(0xFFFFD66B), width: 5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: _buildStage(cinema: true),
            ),
          ),
          Positioned(
            left: 28,
            right: 28,
            bottom: 22,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < 3; index++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: index == _cinemaActIndex ? 34 : 12,
                    height: 12,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: index <= _cinemaActIndex
                          ? const Color(0xFFFFD66B)
                          : Colors.white38,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
              ],
            ),
          ),
          if (_cinemaFinished)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: .52),
                child: Center(
                  child: StoryPaper(
                    color: const Color(0xFFFFF8D9),
                    borderRadius: 30,
                    padding: const EdgeInsets.all(24),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🎬🌟🎉', style: TextStyle(fontSize: 45)),
                          const SizedBox(height: 8),
                          const LocalizedText(
                            '首映成功！',
                            style: TextStyle(
                              color: _ink,
                              fontSize: 27,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          LocalizedText(
                            _earnedDirectorReward
                                ? '获得 5 颗小导演星星！'
                                : '这部小剧场已经获得过导演奖励啦！',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: _muted,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              OutlinedButton.icon(
                                key: const ValueKey('theater-cinema-replay'),
                                onPressed: () {
                                  setState(() {
                                    _cinemaActIndex = 0;
                                    _cinemaFinished = false;
                                    _lastPlaybackMilliseconds = 0;
                                  });
                                  _controller.forward(from: 0);
                                },
                                icon: const Icon(Icons.replay_rounded),
                                label: const LocalizedText('再放一遍'),
                              ),
                              const SizedBox(width: 10),
                              FilledButton.icon(
                                key: const ValueKey('theater-back-to-edit'),
                                onPressed: () => setState(
                                  () => _screen = TheaterScreen.studio,
                                ),
                                icon: const Icon(Icons.edit_rounded),
                                label: const LocalizedText('继续导演'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecordingBadge extends StatelessWidget {
  const _RecordingBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
    decoration: BoxDecoration(
      color: const Color(0xFFB33A2B),
      borderRadius: BorderRadius.circular(99),
    ),
    child: const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.fiber_manual_record, size: 14, color: Colors.white),
        SizedBox(width: 5),
        LocalizedText(
          '表演录制中',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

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

enum ArtworkMotion { jump, blink, fly, replay }

extension ArtworkMotionInfo on ArtworkMotion {
  String get label => switch (this) {
    ArtworkMotion.jump => '跳一跳',
    ArtworkMotion.blink => '眨眼',
    ArtworkMotion.fly => '飞起来',
    ArtworkMotion.replay => '笔画回放',
  };

  IconData get icon => switch (this) {
    ArtworkMotion.jump => Icons.swap_vert_rounded,
    ArtworkMotion.blink => Icons.visibility_rounded,
    ArtworkMotion.fly => Icons.flight_takeoff_rounded,
    ArtworkMotion.replay => Icons.gesture_rounded,
  };
}

class LegacyAnimationPage extends StatefulWidget {
  const LegacyAnimationPage({
    super.key,
    required this.onBack,
    required this.artworks,
    required this.audio,
  });

  final VoidCallback onBack;
  final List<GalleryArtwork> artworks;
  final StudioAudio audio;

  @override
  State<LegacyAnimationPage> createState() => _LegacyAnimationPageState();
}

class _LegacyAnimationPageState extends State<LegacyAnimationPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  ArtworkMotion _motion = ArtworkMotion.jump;
  String? _selectedId;

  GalleryArtwork get _selected => widget.artworks.firstWhere(
    (item) => item.id == _selectedId,
    orElse: () => widget.artworks.first,
  );

  @override
  void initState() {
    super.initState();
    _selectedId = widget.artworks.first.id;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _animatedArtwork() => AnimatedBuilder(
    animation: _controller,
    child: ArtworkThumbnail(artwork: _selected),
    builder: (context, child) {
      final value = _controller.value;
      final replayData = _selected.replayData;
      return switch (_motion) {
        ArtworkMotion.jump => Transform.translate(
          offset: Offset(0, -math.sin(value * math.pi).abs() * 90),
          child: child,
        ),
        ArtworkMotion.blink => Transform.scale(
          scaleY: value > .42 && value < .52 ? .10 : 1,
          child: child,
        ),
        ArtworkMotion.fly => Transform.translate(
          offset: Offset((value - .5) * 250, -math.sin(value * math.pi) * 80),
          child: Transform.rotate(angle: (value - .5) * .15, child: child),
        ),
        ArtworkMotion.replay when replayData != null => CustomPaint(
          painter: StrokeReplayPainter(
            replayData: replayData,
            progress: Curves.easeInOut.transform(value),
          ),
          child: const SizedBox.expand(),
        ),
        ArtworkMotion.replay => ClipRect(
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: Curves.easeInOut.transform(value).clamp(.04, 1),
            child: child,
          ),
        ),
      };
    },
  );

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: '动画故事',
      onBack: widget.onBack,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          final stage = Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE7E0FF), Color(0xFFD8F5FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(32),
            ),
            child: Stack(
              children: [
                const Positioned(
                  top: 28,
                  left: 36,
                  child: LocalizedText(
                    '✦',
                    style: TextStyle(fontSize: 35, color: _orange),
                  ),
                ),
                const Positioned(
                  bottom: 34,
                  right: 42,
                  child: LocalizedText(
                    '✧',
                    style: TextStyle(fontSize: 46, color: Color(0xFF8C63E8)),
                  ),
                ),
                Center(
                  child: SizedBox(
                    width: 280,
                    height: 250,
                    child: _animatedArtwork(),
                  ),
                ),
                Positioned(
                  right: 14,
                  top: 14,
                  child: IconButton.filled(
                    key: const ValueKey('animation-play-toggle'),
                    tooltip: context.tr(
                      _controller.isAnimating ? '暂停动画' : '播放动画',
                    ),
                    onPressed: () => setState(() {
                      if (_controller.isAnimating) {
                        _controller.stop();
                      } else {
                        _controller.repeat();
                      }
                    }),
                    icon: Icon(
                      _controller.isAnimating
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                    ),
                  ),
                ),
              ],
            ),
          );
          final controls = Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
            ),
            child: ListView(
              children: [
                const LocalizedText(
                  '选择一幅作品',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 86,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: math.min(widget.artworks.length, 8),
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final artwork = widget.artworks[index];
                      return InkWell(
                        key: ValueKey('animation-artwork-${artwork.id}'),
                        onTap: () => setState(() => _selectedId = artwork.id),
                        child: Container(
                          width: 86,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _selectedId == artwork.id
                                  ? _orange
                                  : const Color(0xFFE8D9CA),
                              width: _selectedId == artwork.id ? 3 : 1,
                            ),
                          ),
                          child: ArtworkThumbnail(artwork: artwork),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                const LocalizedText(
                  '选择动画',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                for (final motion in ArtworkMotion.values)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: ChoiceChip(
                      key: ValueKey('animation-motion-${motion.name}'),
                      selected: _motion == motion,
                      selectedColor: _rose,
                      avatar: Icon(motion.icon, size: 19),
                      label: LocalizedText(motion.label),
                      onSelected: (_) {
                        setState(() => _motion = motion);
                        _controller.repeat(period: _controller.duration);
                        unawaited(widget.audio.tap());
                      },
                    ),
                  ),
              ],
            ),
          );
          if (wide) {
            return Row(
              children: [
                Expanded(child: stage),
                const SizedBox(width: 16),
                SizedBox(width: 300, child: controls),
              ],
            );
          }
          return Column(
            children: [
              Expanded(child: stage),
              const SizedBox(height: 12),
              SizedBox(height: 245, child: controls),
            ],
          );
        },
      ),
    );
  }
}

class StrokeReplayPainter extends CustomPainter {
  StrokeReplayPainter({required this.replayData, required this.progress});

  final Map<String, Object?> replayData;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final strokes = strokesFromDraft(replayData);
    if (strokes.isEmpty) return;
    final sourceSize = Size(
      (replayData['canvasWidth'] as num?)?.toDouble() ?? size.width,
      (replayData['canvasHeight'] as num?)?.toDouble() ?? size.height,
    );
    final pointCount = strokes.fold<int>(
      0,
      (total, stroke) => total + stroke.points.length,
    );
    var remaining = math.max(1, (pointCount * progress).ceil());
    final visible = <DrawingStroke>[];
    for (final stroke in strokes) {
      if (remaining <= 0) break;
      final count = math.min(remaining, stroke.points.length);
      visible.add(
        DrawingStroke(
          tool: stroke.tool,
          color: stroke.color,
          baseWidth: stroke.baseWidth,
          points: stroke.points.take(count).toList(),
        ),
      );
      remaining -= count;
    }

    final scale = math.min(
      size.width / sourceSize.width,
      size.height / sourceSize.height,
    );
    final paintedSize = Size(
      sourceSize.width * scale,
      sourceSize.height * scale,
    );
    canvas.save();
    canvas.translate(
      (size.width - paintedSize.width) / 2,
      (size.height - paintedSize.height) / 2,
    );
    canvas.scale(scale);
    NativeCanvasPainter(strokes: visible).paint(canvas, sourceSize);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant StrokeReplayPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.replayData != replayData;
}

class ParentPage extends StatefulWidget {
  const ParentPage({
    super.key,
    required this.onBack,
    required this.usageSeconds,
    required this.artworkCount,
    required this.favoriteCount,
    required this.completedLessons,
    required this.soundEnabled,
    required this.ageGroup,
    required this.difficulty,
    required this.localeMode,
    required this.onSoundChanged,
    required this.onAgeChanged,
    required this.onDifficultyChanged,
    required this.onLocaleModeChanged,
  });

  final VoidCallback onBack;
  final int usageSeconds;
  final int artworkCount;
  final int favoriteCount;
  final int completedLessons;
  final bool soundEnabled;
  final String ageGroup;
  final String difficulty;
  final String localeMode;
  final ValueChanged<bool> onSoundChanged;
  final ValueChanged<String> onAgeChanged;
  final ValueChanged<String> onDifficultyChanged;
  final ValueChanged<String> onLocaleModeChanged;

  @override
  State<ParentPage> createState() => _ParentPageState();
}

class _ParentPageState extends State<ParentPage> {
  /// 连续答错这么多次后进入冷却，阻止孩子穷举 0-107 的所有答案。
  static const int _maxAttempts = 3;

  /// 冷却秒数。既能挡住穷举，又不会让家长真的被锁在外面。
  static const int _lockoutSeconds = 30;

  final math.Random _random = math.Random();

  bool _verified = false;

  /// 算式左右两个加数，每次进入页面与每次答错都会重新随机生成。
  /// 不使用固定题目 / 固定选项，否则 Apple Kids Category 会以
  /// 「parental gate 可被儿童反复通过」为由拒审（App Review 1.3 / 5.1.4）。
  late int _left;
  late int _right;

  /// 家长通过数字键盘输入的答案，不提供任何候选项。
  String _input = '';

  int _failedAttempts = 0;
  int _lockoutRemaining = 0;
  Timer? _lockoutTimer;

  @override
  void initState() {
    super.initState();
    _rollChallenge();
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    super.dispose();
  }

  /// 生成一道「两位数 + 两位数且必然进位」的加法题。
  /// 3-8 岁的目标用户无法心算进位加法，家长则毫无负担。
  void _rollChallenge() {
    _left = 11 + _random.nextInt(39); // 11..49
    _right = 11 + _random.nextInt(39); // 11..49
    final unitsSum = (_left % 10) + (_right % 10);
    if (unitsSum < 10) {
      _right += 10 - unitsSum; // 强制产生进位
    }
    _input = '';
  }

  int get _expectedAnswer => _left + _right;

  bool get _locked => _lockoutRemaining > 0;

  void _appendDigit(String digit) {
    if (_locked || _input.length >= 3) return;
    setState(() => _input += digit);
  }

  void _clearInput() {
    if (_locked || _input.isEmpty) return;
    setState(() => _input = '');
  }

  void _submitAnswer() {
    if (_locked || _input.isEmpty) return;
    if (int.tryParse(_input) == _expectedAnswer) {
      _lockoutTimer?.cancel();
      setState(() {
        _failedAttempts = 0;
        _verified = true;
      });
      return;
    }
    _failedAttempts += 1;
    final tooMany = _failedAttempts >= _maxAttempts;
    setState(() {
      _rollChallenge(); // 答错立刻换题，避免试错法逼近答案
      if (tooMany) {
        _failedAttempts = 0;
        _startLockout();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LocalizedText(
          tooMany ? '错误次数过多，请稍后再试' : '答案不对，已经换了一道新题',
        ),
      ),
    );
  }

  void _startLockout() {
    _lockoutRemaining = _lockoutSeconds;
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _lockoutRemaining -= 1;
        if (_lockoutRemaining <= 0) {
          timer.cancel();
          _rollChallenge();
        }
      });
    });
  }

  String get _usageLabel {
    final minutes = widget.usageSeconds ~/ 60;
    return minutes < 1 ? '不足 1 分钟' : '$minutes 分钟';
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: '家长中心',
      onBack: widget.onBack,
      child: _verified ? _dashboard() : _gate(),
    );
  }

  Widget _gate() => Center(
    child: SingleChildScrollView(
      child: Container(
        width: 430,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(34),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_user_rounded, size: 54, color: _brown),
            const SizedBox(height: 14),
            const LocalizedText(
              '请家长回答',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            const LocalizedText(
              '这里是家长设置，请输入算式结果继续',
              textAlign: TextAlign.center,
              style: TextStyle(color: _muted, fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (_locked)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: LocalizedText(
                  '请 $_lockoutRemaining 秒后再试',
                  key: const ValueKey('parent-gate-lockout'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: _orange,
                  ),
                ),
              )
            else ...[
              Text(
                '$_left + $_right = ?',
                key: const ValueKey('parent-gate-question'),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: _ink,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                key: const ValueKey('parent-gate-input'),
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _bg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _peach, width: 2),
                ),
                child: Text(
                  _input.isEmpty ? '—' : _input,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: _input.isEmpty ? _muted : _ink,
                    letterSpacing: 4,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _keypad(),
            ],
          ],
        ),
      ),
    ),
  );

  /// 纯数字键盘：不出现候选答案，孩子无法靠记忆按钮位置通过。
  Widget _keypad() {
    Widget key(String label, {VoidCallback? onTap, Color? color}) => SizedBox(
      width: 108,
      height: 54,
      child: FilledButton.tonal(
        key: ValueKey('parent-key-$label'),
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
      ),
    );

    return Column(
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final digit in row) ...[
                  key(digit, onTap: () => _appendDigit(digit)),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 108,
              height: 54,
              child: FilledButton.tonal(
                key: const ValueKey('parent-key-clear'),
                onPressed: _input.isEmpty ? null : _clearInput,
                style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                child: const Icon(Icons.backspace_rounded, size: 20),
              ),
            ),
            const SizedBox(width: 8),
            key('0', onTap: () => _appendDigit('0')),
            const SizedBox(width: 8),
            SizedBox(
              width: 108,
              height: 54,
              child: FilledButton(
                key: const ValueKey('parent-key-submit'),
                onPressed: _input.isEmpty ? null : _submitAnswer,
                style: FilledButton.styleFrom(
                  backgroundColor: _orange,
                  padding: EdgeInsets.zero,
                ),
                child: const LocalizedText(
                  '确定',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dashboard() => ListView(
    children: [
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          ParentStat(
            icon: Icons.schedule_rounded,
            label: '累计使用',
            value: _usageLabel,
          ),
          ParentStat(
            icon: Icons.photo_library_rounded,
            label: '孩子作品',
            value: '${widget.artworkCount} 幅',
          ),
          ParentStat(
            icon: Icons.menu_book_rounded,
            label: '课程完成数',
            value: '${widget.completedLessons} 节',
          ),
          ParentStat(
            icon: Icons.favorite_rounded,
            label: '收藏作品',
            value: '${widget.favoriteCount} 幅',
          ),
        ],
      ),
      const SizedBox(height: 16),
      Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              SwitchListTile(
                title: const LocalizedText(
                  '语音提示与音效',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                subtitle: const LocalizedText('课程朗读、点击声和完成鼓励'),
                value: widget.soundEnabled,
                onChanged: widget.onSoundChanged,
              ),
              const Divider(),
              ListTile(
                title: const LocalizedText(
                  '显示语言',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                trailing: DropdownButton<String>(
                  key: const ValueKey('parent-language-mode'),
                  value: widget.localeMode,
                  items: const [
                    DropdownMenuItem(
                      value: 'system',
                      child: LocalizedText('跟随系统'),
                    ),
                    DropdownMenuItem(value: 'zh', child: LocalizedText('简体中文')),
                    DropdownMenuItem(
                      value: 'en',
                      child: LocalizedText('English'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) widget.onLocaleModeChanged(value);
                  },
                ),
              ),
              ListTile(
                title: const LocalizedText(
                  '推荐年龄',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                trailing: DropdownButton<String>(
                  value: widget.ageGroup,
                  items: ['3-5岁', '6-8岁', '9-12岁']
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: LocalizedText(value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) widget.onAgeChanged(value);
                  },
                ),
              ),
              ListTile(
                title: const LocalizedText(
                  '课程难度',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
                trailing: DropdownButton<String>(
                  value: widget.difficulty,
                  items: ['入门', '进阶', '挑战']
                      .map(
                        (value) => DropdownMenuItem(
                          value: value,
                          child: LocalizedText(value),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) widget.onDifficultyChanged(value);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class ParentStat extends StatelessWidget {
  const ParentStat({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    width: 210,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Icon(icon, color: _orange, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LocalizedText(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              LocalizedText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: _muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.onBack,
    required this.child,
  });
  final String title;
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton.filledTonal(
                key: const ValueKey('app-page-back'),
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: BrushStrokeBadge(
                  label: context.tr(title),
                  icon: Icons.brush_rounded,
                  fontSize: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Expanded(child: child),
        ],
      ),
    );
  }
}
