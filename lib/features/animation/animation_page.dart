import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/local_artist_store.dart';
import 'package:lovable_little_artist/studio_audio.dart';
import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/core/visual/studio_visual_identity.dart';
import 'package:lovable_little_artist/data/models/gallery_artwork.dart';

import 'package:lovable_little_artist/features/animation/theater_film_renderer.dart';
import 'package:lovable_little_artist/features/animation/theater_gif_encoder.dart';
import 'package:lovable_little_artist/features/animation/theater_models.dart';
import 'package:lovable_little_artist/features/animation/theater_stage_painter.dart';
import 'package:lovable_little_artist/features/gallery/gallery_page.dart';
import 'package:lovable_little_artist/services/analytics_service.dart';
import 'package:lovable_little_artist/services/gallery_export_service.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/utils/storage_guard.dart';
import 'package:lovable_little_artist/shared/widgets/app_page.dart';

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
  static const _actDuration = theaterActDuration;

  late final AnimationController _controller;
  final Stopwatch _recordingClock = Stopwatch();

  /// Anchors the iPad/macOS share popover to the button that was tapped.
  final GlobalKey _shareButtonKey = GlobalKey();
  Timer? _recordingTimer;
  Timer? _autosaveTimer;
  TheaterProject? _project;
  TheaterScreen _screen = TheaterScreen.lobby;
  late String _selectedArtworkId;
  bool _loading = true;
  bool _recording = false;
  bool _cinemaFinished = false;
  bool _earnedDirectorReward = false;
  bool _exporting = false;
  int _cinemaActIndex = 0;
  int _lastPlaybackMilliseconds = 0;

  TheaterStoryTemplate get _story => theaterStories.firstWhere(
    (story) => story.id == _project!.storyId,
    orElse: () => theaterStories.first,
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
    if (_project != null) ignoreStorageError(_persistProject());
    _controller.dispose();
    super.dispose();
  }

  Future<void> _restoreProject() async {
    final draft = await widget.store.loadDraft(_draftKey);
    TheaterProject? restored;
    if (draft != null) {
      try {
        final candidate = TheaterProject.fromJson(draft);
        final validStory = theaterStories.any(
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

  Rect? _shareOrigin() {
    final box = _shareButtonKey.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  /// Renders the three acts to a GIF and hands it to the OS share sheet.
  ///
  /// Share sheet rather than "save to album": the goal is a parent posting the
  /// film into a family chat, and an extra trip through the photo library is
  /// exactly where that intent gets lost.
  Future<void> _shareFilm(Rect? origin) async {
    final project = _project;
    if (project == null || _exporting) return;
    if (!project.acts.any((act) => act.hasPerformance)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: LocalizedText('先导演一段表演才能分享哦！')),
      );
      return;
    }

    _controller.stop();
    setState(() => _exporting = true);
    ui.Image? actor;
    try {
      actor = await TheaterFilmRenderer.actorImage(_selectedArtwork);
      final film = await TheaterFilmRenderer.render(
        project: project,
        actor: actor,
      );
      final bytes = await TheaterGifEncoder.encode(film);
      final path = await GalleryExportService.writeShareableFile(
        bytes,
        fileName: 'little_artist_film_'
            '${DateTime.now().millisecondsSinceEpoch}.gif',
      );
      if (!mounted) return;
      final shared = await GalleryExportService.shareFile(
        path,
        mimeType: 'image/gif',
        text: context.tr('${_story.title} —— 我家小导演的作品'),
        subject: context.tr('小小画家动画'),
        origin: origin,
      );
      unawaited(
        AnalyticsService.shared.log(
          StudioEvent.artworkExported,
          properties: {
            'format': 'gif',
            'frames': film.frames.length,
            'bytes': bytes.length,
            'shared': shared,
          },
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocalizedText(shared ? '动画已发出去啦！' : '动画已准备好，随时可以分享'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocalizedText('动画导出失败，请稍后再试'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      actor?.dispose();
      if (mounted) setState(() => _exporting = false);
    }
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

  Offset _positionAt(TheaterActProject act, int milliseconds) =>
      theaterPositionAt(act, milliseconds);

  (TheaterAction, double)? _activeCueAt(
    TheaterActProject act,
    int milliseconds,
  ) => theaterCueAt(act, milliseconds);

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
                              color: kInk,
                              fontSize: 25,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          SizedBox(height: 5),
                          LocalizedText(
                            '选演员、布舞台，再用手指亲自导演三幕动画。',
                            style: TextStyle(
                              color: kMuted,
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
                                  style: const TextStyle(color: kMuted),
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
                            color: selected ? kOrange : const Color(0xFFE4D7CB),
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
                itemCount: theaterStories.length,
                itemBuilder: (context, index) {
                  final story = theaterStories[index];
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
                                color: kInk,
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
                                color: kMuted,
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
                              color: kOrange,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 6),
                          LocalizedText(
                            scene.title,
                            style: const TextStyle(
                              color: kInk,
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
                              ? kOrange
                              : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: activeIndex == index ? kOrange : kBrown,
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
                                : kMuted,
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
              color: kInk,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          LocalizedText(
            scene.prompt,
            style: const TextStyle(
              color: kMuted,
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
                color: kInk,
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
              backgroundColor: _recording ? const Color(0xFFB33A2B) : kOrange,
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
                              color: kInk,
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
                              color: kMuted,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Share leads: this dialog is the one moment the film
                          // is fresh and the child is proud of it, which is
                          // when a parent will actually send it to family.
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              FilledButton.icon(
                                key: _shareButtonKey,
                                onPressed: _exporting
                                    ? null
                                    : () => _shareFilm(_shareOrigin()),
                                icon: _exporting
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.4,
                                        ),
                                      )
                                    : const Icon(Icons.ios_share_rounded),
                                label: LocalizedText(
                                  _exporting ? '正在生成动画…' : '分享动画',
                                ),
                              ),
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
                              OutlinedButton.icon(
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
