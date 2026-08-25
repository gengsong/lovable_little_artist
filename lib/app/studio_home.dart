import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/local_artist_store.dart';
import 'package:lovable_little_artist/studio_audio.dart';
import 'package:lovable_little_artist/core/visual/studio_visual_identity.dart';
import 'package:lovable_little_artist/data/models/gallery_artwork.dart';
import 'package:lovable_little_artist/data/models/studio_tab.dart';

import 'package:lovable_little_artist/app/widgets/studio_nav.dart';
import 'package:lovable_little_artist/features/animation/animation_page.dart';
import 'package:lovable_little_artist/features/challenge/challenge_data.dart';
import 'package:lovable_little_artist/features/challenge/challenge_page.dart';
import 'package:lovable_little_artist/features/coloring/coloring_page.dart';
import 'package:lovable_little_artist/features/drawing/draw_page.dart';
import 'package:lovable_little_artist/features/gallery/gallery_page.dart';
import 'package:lovable_little_artist/features/home/dashboard_page.dart';
import 'package:lovable_little_artist/features/lessons/lesson_data.dart';
import 'package:lovable_little_artist/features/lessons/lessons_page.dart';
import 'package:lovable_little_artist/features/onboarding/onboarding_page.dart';
import 'package:lovable_little_artist/features/parent/parent_page.dart';
import 'package:lovable_little_artist/services/analytics_service.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/utils/storage_guard.dart';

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
  final AnalyticsService _analytics = AnalyticsService.shared;
  DateTime _tabEnteredAt = DateTime.now();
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
      color: kButter,
      kind: SketchKind.sun,
    ),
    const GalleryArtwork(
      id: 'house',
      title: '我的小房子',
      createdLabel: '昨天',
      color: kMint,
      kind: SketchKind.house,
    ),
    const GalleryArtwork(
      id: 'cat',
      title: '打瞌睡的小猫',
      createdLabel: '3 天前',
      color: kPeach,
      kind: SketchKind.cat,
    ),
    const GalleryArtwork(
      id: 'rocket',
      title: '月亮火箭',
      createdLabel: '上周',
      color: kRose,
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
    // app_open is logged only after the stored opt-out is restored, otherwise
    // a parent who turned recording off would still get one event per launch.
    _restoreLocalState();
  }

  @override
  void dispose() {
    _usageTicker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _storeElapsedUsage();
    unawaited(
      _analytics.logModuleExit(
        tab.name,
        DateTime.now().difference(_tabEnteredAt),
      ),
    );
    unawaited(_audio.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _storeElapsedUsage();
      unawaited(
        _analytics.logModuleExit(
          tab.name,
          DateTime.now().difference(_tabEnteredAt),
        ),
      );
    } else if (state == AppLifecycleState.resumed) {
      _activeSince = DateTime.now();
      // Background time is not attention time — restart the dwell window.
      _tabEnteredAt = DateTime.now();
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
    _analytics.setEnabled(_preferences['analyticsEnabled'] as bool? ?? true);
    unawaited(_analytics.log(StudioEvent.appOpen));
    unawaited(_analytics.pruneOldLogs());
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

  /// Single funnel for every tab change so dwell time is never lost.
  ///
  /// Records how long the previous module was open before entering the next
  /// one; without a single funnel each nav widget would have to remember to
  /// log, and one miss silently corrupts the growth report.
  void _switchTab(StudioTab next, {bool resetEditing = true}) {
    if (next == tab) return;
    final now = DateTime.now();
    unawaited(_analytics.logModuleExit(tab.name, now.difference(_tabEnteredAt)));
    unawaited(
      _analytics.log(
        StudioEvent.moduleEnter,
        properties: {'module': next.name},
      ),
    );
    if (next == StudioTab.parent) {
      unawaited(_analytics.log(StudioEvent.parentCenterOpened));
    }
    _tabEnteredAt = now;
    setState(() {
      if (resetEditing && next == StudioTab.draw) _editingArtwork = null;
      tab = next;
    });
  }

  void _storeElapsedUsage() {
    final elapsed = DateTime.now().difference(_activeSince).inSeconds;
    if (elapsed <= 0) return;
    _storedUsageSeconds += elapsed;
    _activeSince = DateTime.now();
    _preferences['usageSeconds'] = _storedUsageSeconds;
    ignoreStorageError(widget.store.savePreferences(_preferences));
  }

  void _savePreference(String key, Object? value) {
    setState(() {
      if (value == null) {
        _preferences.remove(key);
      } else {
        _preferences[key] = value;
      }
    });
    ignoreStorageError(widget.store.savePreferences(_preferences));
  }

  Future<void> _showOnboarding() async {
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LittleArtistOnboarding(),
    );
    _preferences['onboardingComplete'] = true;
    ignoreStorageError(widget.store.savePreferences(_preferences));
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
    ignoreStorageError(widget.store.savePreferences(_preferences));
  }

  Future<bool> _recordDirectorPremiere(String projectId) async {
    unawaited(_analytics.log(StudioEvent.animationPlayed));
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

  /// Summarises a saved drawing for the growth report.
  ///
  /// Reads the replay payload rather than the live stroke list so every save
  /// path (free draw, challenge, lesson edit) produces identical shapes.
  /// Returns counts only — no coordinates, keeping the log tiny and anonymous.
  Map<String, Object?> _artworkMetrics(
    String source,
    Map<String, Object?>? replayData,
  ) {
    final strokes =
        (replayData?['strokes'] as List?)?.whereType<Map>().toList() ??
        const <Map>[];
    var points = 0;
    var activeMs = 0;
    for (final stroke in strokes) {
      final strokePoints = (stroke['points'] as List?) ?? const [];
      points += strokePoints.length;
      final last = strokePoints.isEmpty ? null : strokePoints.last;
      if (last is List && last.length > 3) {
        activeMs += (last[3] as num).toInt();
      }
    }
    return {
      'source': source,
      'strokes': strokes.length,
      'points': points,
      'activeSeconds': activeMs ~/ 1000,
    };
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
      color: kMint,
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
    unawaited(
      _analytics.log(
        StudioEvent.artworkSaved,
        properties: _artworkMetrics('free', replayData),
      ),
    );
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
    unawaited(
      _analytics.log(
        StudioEvent.artworkSaved,
        properties: {
          ..._artworkMetrics(current.source, replayData),
          'edit': true,
        },
      ),
    );
  }

  void _editArtwork(GalleryArtwork artwork) {
    if (artwork.source != 'free' || artwork.replayData == null) return;
    setState(() => _editingArtwork = artwork);
    _switchTab(StudioTab.draw, resetEditing: false);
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
      color: kButter,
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
    unawaited(
      _analytics.log(
        StudioEvent.artworkSaved,
        properties: const {'source': 'coloring'},
      ),
    );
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
    final todayKey = localDateKey(now);
    final firstCompletionToday = _preferences['lastChallengeDate'] != todayKey;
    setState(() {
      _nextArtworkNumber++;
      artworks.insert(0, artwork);
    });
    _recordCreation(now);
    unawaited(
      _analytics.log(
        StudioEvent.challengeCompleted,
        properties: {
          ..._artworkMetrics('challenge', replayData),
          'challenge': challenge.id,
          'firstToday': firstCompletionToday,
        },
      ),
    );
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
    unawaited(
      _analytics.log(
        StudioEvent.artworkSaved,
        properties: {'source': 'lesson', 'lesson': lesson.id},
      ),
    );
  }

  void _updateLessonProgress(String lessonId, int completedSteps) {
    final lesson = drawingLessons.firstWhere(
      (item) => item.id == lessonId,
      orElse: () => drawingLessons.first,
    );
    final wasComplete =
        (_lessonProgress[lessonId] ?? 0) >= lesson.steps.length;
    setState(() => _lessonProgress[lessonId] = completedSteps);
    ignoreStorageError(widget.store.saveLessonProgress(_lessonProgress));
    // Only the transition counts — re-opening a finished lesson must not
    // inflate the completion rate.
    if (!wasComplete && completedSteps >= lesson.steps.length) {
      unawaited(
        _analytics.log(
          StudioEvent.lessonCompleted,
          properties: {'lesson': lessonId, 'steps': lesson.steps.length},
        ),
      );
    }
  }

  void _toggleArtworkFavorite(String id) {
    final index = artworks.indexWhere((artwork) => artwork.id == id);
    if (index < 0) return;
    final updated = artworks[index].copyWith(
      isFavorite: !artworks[index].isFavorite,
    );
    setState(() => artworks[index] = updated);
    if (updated.isUserCreated) {
      ignoreStorageError(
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
      ignoreStorageError(
        widget.store.updateArtwork(_storedArtworkFromGallery(updated)),
      );
    }
  }

  void _deleteArtwork(String id) {
    setState(() => artworks.removeWhere((artwork) => artwork.id == id));
    ignoreStorageError(widget.store.deleteArtwork(id));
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
                localDateKey(DateTime.now()),
            onOpen: _switchTab,
            onLanguageToggle: () => _toggleLanguage(context),
          ),
          StudioTab.draw => DrawPage(
            onBack: () => _switchTab(StudioTab.home),
            onSaved: _addArtwork,
            onUpdated: _updateArtworkDrawing,
            store: widget.store,
            editingArtwork: _editingArtwork,
          ),
          StudioTab.coloring => ColoringPage(
            onBack: () => _switchTab(StudioTab.home),
            onSaved: _addColoringArtwork,
          ),
          StudioTab.challenge => DailyChallengePage(
            challenge: challengeForDate(DateTime.now()),
            onBack: () => _switchTab(StudioTab.home),
            onSaved: _addChallengeArtwork,
            store: widget.store,
            audio: _audio,
            soundEnabled: _soundEnabled,
            rewardClaimedToday:
                _preferences['lastChallengeDate'] ==
                localDateKey(DateTime.now()),
          ),
          StudioTab.lessons => LessonsPage(
            onBack: () => _switchTab(StudioTab.home),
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
            onBack: () => _switchTab(StudioTab.home),
            onCreateNew: () => _switchTab(StudioTab.draw),
            onEditArtwork: _editArtwork,
            onToggleFavorite: _toggleArtworkFavorite,
            onRename: _renameArtwork,
            onDelete: _deleteArtwork,
          ),
          StudioTab.animation => AnimationPage(
            onBack: () => _switchTab(StudioTab.home),
            artworks: artworks,
            audio: _audio,
            store: widget.store,
            onDirectorPremiere: _recordDirectorPremiere,
          ),
          StudioTab.parent => ParentPage(
            onBack: () => _switchTab(StudioTab.home),
            usageSeconds: _usageSeconds,
            artworks: artworks,
            completedLessons: drawingLessons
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
            onAnalyticsEnabledChanged: (value) =>
                _savePreference('analyticsEnabled', value),
          ),
        };

        return Scaffold(
          backgroundColor: kBg,
          bottomNavigationBar: isTablet
              ? null
              : StudioBottomNav(selected: tab, onSelect: _switchTab),
          body: StoryScaffoldBackdrop(
            child: SafeArea(
              child: Row(
                children: [
                  if (isTablet)
                    StudioRail(
                      selected: tab,
                      onSelect: _switchTab,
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
