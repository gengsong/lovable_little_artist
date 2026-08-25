import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/local_artist_store.dart';
import 'package:lovable_little_artist/studio_audio.dart';
import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/core/constants/app_constants.dart';
import 'package:lovable_little_artist/core/utils/canvas_view_transform.dart';
import 'package:lovable_little_artist/core/visual/studio_visual_identity.dart';
import 'package:lovable_little_artist/data/models/drawing_stroke.dart';

import 'package:lovable_little_artist/features/challenge/challenge_data.dart';
import 'package:lovable_little_artist/features/challenge/challenge_guide_painter.dart';
import 'package:lovable_little_artist/features/drawing/drawing_export.dart';
import 'package:lovable_little_artist/features/drawing/drawing_tool_panel.dart';
import 'package:lovable_little_artist/features/drawing/native_canvas_painter.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/utils/storage_guard.dart';
import 'package:lovable_little_artist/shared/widgets/app_page.dart';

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
  int _strokeStartMs = 0;
  CanvasViewTransform _canvasView = const CanvasViewTransform();
  double? _gestureStartDistance;
  Offset? _gestureStartCenter;
  double _gestureStartScale = 1;
  Offset _gestureStartOffset = Offset.zero;
  DrawingTool _tool = DrawingTool.crayon;
  Color _color = kOrange;
  double _width = 10;
  bool _showGuide = true;
  bool _saving = false;
  bool _rewardClaimed = false;
  late int _magicTaskIndex;
  Timer? _autosaveTimer;

  bool get _canUndo => _strokes.isNotEmpty;
  bool get _canRedo => _redoStack.isNotEmpty;
  String get _draftKey =>
      'daily-challenge-${localDateKey(DateTime.now())}-${widget.challenge.id}';

  @override
  void initState() {
    super.initState();
    _rewardClaimed = widget.rewardClaimedToday;
    final dayIndex = DateTime.now().difference(DateTime(2024)).inDays.abs();
    _magicTaskIndex =
        (dayIndex + widget.challenge.id.length) % challengeMagicTasks.length;
    _restoreDraft();
    WidgetsBinding.instance.addPostFrameCallback((_) => _speakPrompt());
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    if (_strokes.isNotEmpty) ignoreStorageError(_persistDraft());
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
            challengeMagicTasks.length - 1,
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
        '${context.tr(challengeMagicTasks[_magicTaskIndex])}',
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
    _strokeStartMs = DateTime.now().millisecondsSinceEpoch;
    final stroke = DrawingStroke(
      tool: _tool,
      color: _tool == DrawingTool.eraser ? Colors.white : _color,
      baseWidth: _tool == DrawingTool.eraser ? _width * 2.4 : _width,
      startedAtMs: _strokeStartMs,
      points: [
        DrawingPoint(
          _toCanvasPosition(event.localPosition),
          _pressure(event),
          0,
        ),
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
        DrawingPoint(
          _toCanvasPosition(event.localPosition),
          _pressure(event),
          DateTime.now().millisecondsSinceEpoch - _strokeStartMs,
        ),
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
          _magicTaskIndex = (_magicTaskIndex + 1) % challengeMagicTasks.length,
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
      final pngBytes = await renderDrawingPng(_strokes, size);
      final replayData = {
        ...draftFromStrokes(_strokes, canvasSize: size),
        'challengeId': widget.challenge.id,
        'magicTask': challengeMagicTasks[_magicTaskIndex],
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
      kOrange,
      Color(0xFFFFA600),
      Color(0xFF20B26B),
      Color(0xFF45A7E8),
      Color(0xFF8C63E8),
      kInk,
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
                        color: kBrown,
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
                        Icon(Icons.gesture_rounded, size: 17, color: kOrange),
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
                          activeTrackColor: kMint,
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
                              ? kInk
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
                  color: kMuted,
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
              color: kInk,
              fontSize: 23,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          LocalizedText(
            challenge.story,
            style: const TextStyle(
              color: kMuted,
              height: 1.35,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          LocalizedText(
            challenge.prompt,
            style: const TextStyle(
              color: kInk,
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
                  challengeMagicTasks[_magicTaskIndex],
                  style: const TextStyle(
                    color: kInk,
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
              backgroundColor: kOrange,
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
                color: kInk,
                fontSize: 26,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 7),
            const LocalizedText(
              '你的想象力让故事有了新的结局。',
              textAlign: TextAlign.center,
              style: TextStyle(color: kMuted, fontWeight: FontWeight.w800),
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
