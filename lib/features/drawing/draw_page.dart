import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:lovable_little_artist/local_artist_store.dart';
import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/core/constants/app_constants.dart';
import 'package:lovable_little_artist/core/utils/canvas_view_transform.dart';
import 'package:lovable_little_artist/core/visual/studio_visual_identity.dart';
import 'package:lovable_little_artist/data/models/drawing_stroke.dart';
import 'package:lovable_little_artist/data/models/gallery_artwork.dart';

import 'package:lovable_little_artist/features/drawing/drawing_tool_panel.dart';
import 'package:lovable_little_artist/features/drawing/native_canvas_painter.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/utils/storage_guard.dart';
import 'package:lovable_little_artist/shared/widgets/app_page.dart';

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
  final _activePointerKinds = <int, ui.PointerDeviceKind>{};
  final _ignoredPointers = <int>{};
  final _stylusPointers = <int>{};
  List<DrawingStroke>? _pendingStrokeHistory;
  DrawingStroke? _activeStroke;
  int? _activePointer;
  int _strokeStartMs = 0;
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
  Color _color = kOrange;
  double _width = AppConstants.defaultStrokeWidth;
  DrawSaveStatus _saveStatus = DrawSaveStatus.idle;
  Timer? _autosaveTimer;
  Timer? _savedIndicatorTimer;
  Future<void> _draftWrites = Future.value();
  int _draftRevision = 0;
  int _strokeRevision = 0;
  int _restoreGeneration = 0;
  bool _draftDirty = false;
  bool _restoringDraft = true;
  bool _savingPreview = false;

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
    if (_draftDirty) ignoreStorageError(_persistDraft());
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
    final generation = ++_restoreGeneration;
    final draftKey = _draftKey;
    final editingReplay = widget.editingArtwork?.replayData;
    if (mounted && !_restoringDraft) {
      setState(() => _restoringDraft = true);
    }
    Map<String, Object?>? savedDraft;
    var restoreFailed = false;
    try {
      savedDraft = await widget.store.loadDraft(draftKey);
    } catch (_) {
      restoreFailed = true;
    }
    final draft = savedDraft ?? editingReplay;
    if (!mounted || generation != _restoreGeneration) return;
    final restored = strokesFromDraft(draft);
    setState(() {
      _strokes
        ..clear()
        ..addAll(restored);
      _undoStack.clear();
      _redoStack.clear();
      _pendingStrokeHistory = null;
      _selectedStickerIndex = null;
      _activePointers.clear();
      _activePointerKinds.clear();
      _ignoredPointers.clear();
      _stylusPointers.clear();
      _activeStroke = null;
      _activePointer = null;
      _draftRevision = 0;
      _strokeRevision++;
      _draftDirty = false;
      _restoringDraft = false;
      if (restoreFailed) _saveStatus = DrawSaveStatus.error;
    });
    if (savedDraft != null && restored.isNotEmpty) {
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
    _draftRevision++;
    _draftDirty = true;
    _autosaveTimer?.cancel();
    _setSaveStatus(DrawSaveStatus.saving);
    _autosaveTimer = Timer(
      AppConstants.autosaveDelay,
      () => unawaited(_persistDraft()),
    );
  }

  Future<void> _persistDraft() async {
    final revision = _draftRevision;
    final draftKey = _draftKey;
    final draft = _strokes.isEmpty ? null : draftFromStrokes(_copyStrokes());
    final operation = _draftWrites.then((_) async {
      if (draft == null) {
        await widget.store.deleteDraft(draftKey);
      } else {
        await widget.store.saveDraft(draftKey, draft);
      }
    });
    _draftWrites = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    try {
      await operation;
      if (revision == _draftRevision && draftKey == _draftKey) {
        _draftDirty = false;
        _setSaveStatus(
          draft == null ? DrawSaveStatus.idle : DrawSaveStatus.saved,
        );
      }
    } catch (_) {
      if (revision == _draftRevision && draftKey == _draftKey) {
        _setSaveStatus(DrawSaveStatus.error);
      }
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
    _pendingStrokeHistory = null;
    _undoStack.add(_copyStrokes());
    if (_undoStack.length > 80) _undoStack.removeAt(0);
    _redoStack.clear();
  }

  void _stageStrokeHistory() {
    _pendingStrokeHistory ??= _copyStrokes();
  }

  void _commitStrokeHistory() {
    final snapshot = _pendingStrokeHistory;
    if (snapshot == null) return;
    _undoStack.add(snapshot);
    if (_undoStack.length > 80) _undoStack.removeAt(0);
    _redoStack.clear();
    _pendingStrokeHistory = null;
  }

  void _discardStrokeHistory() {
    _pendingStrokeHistory = null;
  }

  void _restoreHistorySnapshot(List<DrawingStroke> snapshot) {
    _strokeRevision++;
    _strokes
      ..clear()
      ..addAll([for (final stroke in snapshot) stroke.copy()]);
    _selectedStickerIndex = null;
    _activeStroke = null;
    _activePointer = null;
    _discardStrokeHistory();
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
      _strokeRevision++;
      for (var i = 0; i < stroke.points.length; i++) {
        final point = stroke.points[i];
        stroke.points[i] = DrawingPoint(
          point.offset + delta,
          point.pressure,
          point.elapsedMs,
        );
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
      return;
    }
    final startDistance = math.max(1, _stickerGestureStartDistance!);
    final nextWidth = (_stickerStartWidth * distance / startDistance).clamp(
      8.0,
      48.0,
    );
    if ((nextWidth - _strokes[index].baseWidth).abs() < .15) return;
    if (!_stickerHistoryCaptured) {
      _rememberHistory();
      _stickerHistoryCaptured = true;
    }
    setState(() {
      _strokeRevision++;
      _strokes[index].baseWidth = nextWidth;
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
      if (stroke != null) _strokeRevision++;
      if (stroke != null) _strokes.remove(stroke);
      if (_selectedStickerIndex != null && !_movingSticker) {
        _selectedStickerIndex = null;
      }
      _activePointer = null;
      _activeStroke = null;
      _discardStrokeHistory();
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
    if (_activePointers.isNotEmpty) return;
    setState(() {
      _canvasView = _canvasView.reset();
      _gestureStartDistance = null;
      _gestureStartCenter = null;
    });
  }

  void _letStylusTakeOver() {
    final touchPointers = [
      for (final entry in _activePointerKinds.entries)
        if (entry.value == ui.PointerDeviceKind.touch) entry.key,
    ];
    if (touchPointers.isEmpty) return;

    final activeTouch =
        _activePointer != null && touchPointers.contains(_activePointer);
    final changedSticker =
        activeTouch && _movingSticker && _stickerHistoryCaptured;
    for (final pointer in touchPointers) {
      _activePointers.remove(pointer);
      _activePointerKinds.remove(pointer);
      _ignoredPointers.add(pointer);
    }
    _gestureStartDistance = null;
    _gestureStartCenter = null;
    _stickerGestureStartDistance = null;

    if (!activeTouch) return;
    if (_movingSticker) {
      setState(() {
        _activePointer = null;
        _movingSticker = false;
        _lastStickerPosition = null;
        _stickerHistoryCaptured = false;
      });
      if (changedSticker) _scheduleAutosave();
      return;
    }
    _cancelActiveStrokeForViewportGesture();
  }

  void _startStroke(PointerDownEvent event) {
    if (_restoringDraft || _savingPreview) {
      _ignoredPointers.add(event.pointer);
      return;
    }
    if (event.kind == ui.PointerDeviceKind.touch &&
        (_stylusPointers.isNotEmpty || _isPalmTouch(event))) {
      _ignoredPointers.add(event.pointer);
      return;
    }
    if (_isStylus(event.kind)) {
      _stylusPointers.add(event.pointer);
      _letStylusTakeOver();
    }
    _activePointers[event.pointer] = event.localPosition;
    _activePointerKinds[event.pointer] = event.kind;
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
    _stageStrokeHistory();
    _strokeStartMs = DateTime.now().millisecondsSinceEpoch;
    final stroke = DrawingStroke(
      tool: _tool,
      color: _tool == DrawingTool.eraser ? Colors.white : _color,
      baseWidth: _tool == DrawingTool.eraser
          ? _width * AppConstants.eraserWidthMultiplier
          : _width,
      layerId: _layerForNewStroke().id,
      startedAtMs: _strokeStartMs,
      points: [DrawingPoint(canvasPosition, _pressure(event), 0)],
    );
    setState(() {
      _strokeRevision++;
      _activePointer = event.pointer;
      _selectedStickerIndex = _tool == DrawingTool.sticker
          ? _strokes.length
          : null;
      _activeStroke = stroke;
      _strokes.add(stroke);
    });
  }

  void _extendStroke(PointerMoveEvent event) {
    if (_ignoredPointers.contains(event.pointer)) return;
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
    if (event.pointer != _activePointer ||
        _activeStroke?.tool.isDiscrete == true) {
      return;
    }
    final point = DrawingPoint(
      _toCanvasPosition(event.localPosition),
      _pressure(event),
      DateTime.now().millisecondsSinceEpoch - _strokeStartMs,
    );
    final stroke = _activeStroke;
    if (stroke == null || !_shouldAppendPoint(stroke, point, event.kind)) {
      return;
    }
    setState(() {
      _strokeRevision++;
      stroke.points.add(point);
    });
  }

  void _endStroke(PointerEvent event) {
    if (_ignoredPointers.remove(event.pointer)) {
      _stylusPointers.remove(event.pointer);
      return;
    }
    _stylusPointers.remove(event.pointer);
    _activePointers.remove(event.pointer);
    _activePointerKinds.remove(event.pointer);
    if (_activePointers.length < 2) {
      _gestureStartDistance = null;
      _gestureStartCenter = null;
      _stickerGestureStartDistance = null;
    } else {
      _beginViewportGesture();
    }
    if (_movingSticker &&
        _activePointer != null &&
        _activePointers.length == 1) {
      final pointerPosition = _activePointers[_activePointer];
      if (pointerPosition != null) {
        _lastStickerPosition = _toCanvasPosition(pointerPosition);
      }
    }
    if (event.pointer != _activePointer) return;
    if (_movingSticker) {
      final contentChanged = _stickerHistoryCaptured;
      _activePointer = null;
      _movingSticker = false;
      _lastStickerPosition = null;
      _stickerHistoryCaptured = false;
      if (contentChanged) _scheduleAutosave();
      return;
    }
    setState(() {
      _strokeRevision++;
      if (_activeStroke?.tool.isDiscrete != true) {
        simplifyStrokeInPlace(_activeStroke);
      }
      _commitStrokeHistory();
      _activePointer = null;
      _activeStroke = null;
    });
    _scheduleAutosave();
  }

  bool _isPalmTouch(PointerDownEvent event) {
    if (event.kind != ui.PointerDeviceKind.touch) return false;
    return event.radiusMajor >= 30 || event.radiusMinor >= 24;
  }

  bool _isStylus(ui.PointerDeviceKind kind) =>
      kind == ui.PointerDeviceKind.stylus ||
      kind == ui.PointerDeviceKind.invertedStylus;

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
    if (!_canUndo || _activePointers.isNotEmpty || _savingPreview) return;
    setState(() {
      _redoStack.add(_copyStrokes());
      _restoreHistorySnapshot(_undoStack.removeLast());
    });
    _scheduleAutosave();
  }

  void _redo() {
    if (!_canRedo || _activePointers.isNotEmpty || _savingPreview) return;
    setState(() {
      _undoStack.add(_copyStrokes());
      _restoreHistorySnapshot(_redoStack.removeLast());
    });
    _scheduleAutosave();
  }

  Future<void> _clear() async {
    if (_strokes.isEmpty || _activePointers.isNotEmpty || _savingPreview) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocalizedText('清空这张画吗？'),
        content: const LocalizedText('清空后还可以用“撤销”找回来。'),
        actions: [
          TextButton(
            key: const ValueKey('drawing-clear-cancel'),
            onPressed: () => Navigator.pop(context, false),
            child: const LocalizedText('继续画'),
          ),
          FilledButton(
            key: const ValueKey('drawing-clear-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: const LocalizedText('清空'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _rememberHistory();
    setState(() {
      _strokeRevision++;
      _strokes.clear();
      _selectedStickerIndex = null;
    });
    _scheduleAutosave();
  }

  Future<void> _savePreview({bool saveAsCopy = false}) async {
    if (_savingPreview || _restoringDraft || _activePointers.isNotEmpty) return;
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
    setState(() => _savingPreview = true);
    final saveRevision = _draftRevision;
    final draftKey = _draftKey;
    ui.Image? image;
    try {
      image = await boundary.toImage(pixelRatio: AppConstants.exportPixelRatio);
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
      final replayData = draftFromStrokes(
        _copyStrokes(),
        canvasSize: boundary.size,
      );
      if (_isEditing && !saveAsCopy) {
        await widget.onUpdated(widget.editingArtwork!, bytes, replayData);
      } else {
        await widget.onSaved(bytes, replayData);
      }
      _autosaveTimer?.cancel();
      await _draftWrites;
      if (saveRevision == _draftRevision && draftKey == _draftKey) {
        await widget.store.deleteDraft(draftKey);
        _draftDirty = false;
        _setSaveStatus(DrawSaveStatus.idle);
      } else if (_draftDirty) {
        unawaited(_persistDraft());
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
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: LocalizedText('保存失败，请检查设备存储空间')));
    } finally {
      image?.dispose();
      if (mounted) setState(() => _savingPreview = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      kOrange,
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
            canClear: _strokes.isNotEmpty,
            isEditing: _isEditing,
            isSaving: _savingPreview,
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
            child: Stack(
              fit: StackFit.expand,
              children: [
                Listener(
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
                    child: Transform.translate(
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
                              painter: NativeCanvasPainter(
                                strokes: _strokes,
                                revision: _strokeRevision,
                              ),
                              child: const SizedBox.expand(),
                            ),
                          ),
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
                        color: kBrown,
                      ),
                    ),
                  ),
                if (_restoringDraft)
                  const Positioned.fill(
                    child: AbsorbPointer(
                      child: ColoredBox(
                        color: Color(0x99FFFFFF),
                        child: Center(
                          child: CircularProgressIndicator(color: kOrange),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
          final canvas = Stack(
            children: [
              Positioned.fill(child: drawingSurface),
              Positioned(
                left: 16,
                top: 16,
                child: IgnorePointer(
                  child: DrawStatusPill(
                    status: _saveStatus,
                    isEditing: _isEditing,
                  ),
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
      DrawSaveStatus.saving => kButter,
      DrawSaveStatus.saved => kMint,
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
          Icon(icon, size: 16, color: kBrown),
          const SizedBox(width: 6),
          LocalizedText(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
        ],
      ),
    );
  }
}
