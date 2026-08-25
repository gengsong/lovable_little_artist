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

import 'package:lovable_little_artist/features/drawing/drawing_export.dart';
import 'package:lovable_little_artist/features/drawing/drawing_tool_panel.dart';
import 'package:lovable_little_artist/features/drawing/native_canvas_painter.dart';
import 'package:lovable_little_artist/features/lessons/lesson_data.dart';
import 'package:lovable_little_artist/features/lessons/lesson_guide_painter.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/utils/storage_guard.dart';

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
  int _strokeStartMs = 0;
  CanvasViewTransform _canvasView = const CanvasViewTransform();
  double? _gestureStartDistance;
  Offset? _gestureStartCenter;
  double _gestureStartScale = 1;
  Offset _gestureStartOffset = Offset.zero;
  late int _stepIndex;
  DrawingTool _tool = DrawingTool.crayon;
  Color _color = kOrange;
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
      ignoreStorageError(_persistDraft());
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
      final pngBytes = await renderDrawingPng(_strokes, size);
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
      ignoreStorageError(widget.store.deleteDraft(_draftKey));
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
      (kOrange, '橙色'),
      (const Color(0xFFFFA600), '黄色'),
      (const Color(0xFF20B26B), '绿色'),
      (const Color(0xFF45A7E8), '蓝色'),
      (const Color(0xFF8C63E8), '紫色'),
      (kInk, '深棕色'),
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
                          color: kBrown,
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
                                color: kInk,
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
                            color: kBrown,
                          ),
                          const SizedBox(width: 5),
                          const LocalizedText(
                            '显示提示',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: kInk,
                            ),
                          ),
                          Switch(
                            value: _showGuide,
                            activeTrackColor: kMint,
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
                                  ? kInk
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
                    color: kInk,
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
              color: kOrange,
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
                      color: kInk,
                    ),
                  ),
                  const SizedBox(height: 7),
                  LocalizedText(
                    step.description,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      color: kMuted,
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
                              color: kInk,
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
                    backgroundColor: kOrange,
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
                    color: kInk,
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                LocalizedText(
                  isFirstStep ? lesson.storyIntro : step.response,
                  style: const TextStyle(
                    color: kMuted,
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
                      color: kInk,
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
                      color: kInk,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LocalizedText(
                    saved
                        ? '每一笔都很特别，作品已经自动保存到作品集啦！'
                        : '故事完成了，但作品保存失败，请检查设备存储空间。',
                    style: const TextStyle(
                      color: kMuted,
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
