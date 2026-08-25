import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/core/constants/app_constants.dart';

import 'package:lovable_little_artist/features/coloring/coloring_data.dart';
import 'package:lovable_little_artist/features/coloring/coloring_painter.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/widgets/app_page.dart';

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
  Color _selectedColor = kOrange;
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
    final regions = coloringRegions(_template);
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
              ? Border.all(color: kOrange, width: 2)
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
      kOrange,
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
                  color: selected == color ? kInk : const Color(0xFFE8D9CA),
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
