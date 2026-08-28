import 'package:flutter/material.dart';

import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/data/models/drawing_stroke.dart';

import 'package:lovable_little_artist/shared/theme/palette.dart';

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
    required this.canClear,
    required this.isEditing,
    required this.isSaving,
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
  final bool canClear;
  final bool isEditing;
  final bool isSaving;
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
              if (!horizontal) ...[
                _CurrentToolIndicator(tool: tool, color: color, width: width),
                const SizedBox(height: 10),
              ],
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
                    onTap: canUndo && !isSaving ? onUndo : null,
                    tooltip: '撤销',
                  ),
                  ToolChip(
                    icon: Icons.redo_rounded,
                    selected: false,
                    onTap: canRedo && !isSaving ? onRedo : null,
                    tooltip: '重做',
                  ),
                  ToolChip(
                    icon: Icons.delete_outline_rounded,
                    selected: false,
                    onTap: canClear && !isSaving ? onClear : null,
                    tooltip: '清空',
                  ),
                  ToolChip(
                    icon: Icons.save_rounded,
                    selected: false,
                    onTap: isSaving ? null : onSave,
                    tooltip: isSaving
                        ? '正在保存…'
                        : isEditing
                        ? '更新原作品'
                        : '保存预览',
                  ),
                  if (onSaveAs != null)
                    ToolChip(
                      icon: Icons.copy_rounded,
                      selected: false,
                      onTap: isSaving ? null : onSaveAs,
                      tooltip: isSaving ? '正在保存…' : '另存一份',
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
                  for (var index = 0; index < colors.length; index++)
                    Semantics(
                      button: true,
                      selected:
                          color == colors[index] && tool != DrawingTool.eraser,
                      label: context.tr(_colorName(index)),
                      child: Tooltip(
                        message: context.tr(_colorName(index)),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(99),
                          onTap: () => onColor(colors[index]),
                          child: SizedBox.square(
                            dimension: 44,
                            child: Center(
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: colors[index],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        color == colors[index] &&
                                            tool != DrawingTool.eraser
                                        ? kInk
                                        : Colors.white,
                                    width: 3,
                                  ),
                                ),
                                child:
                                    color == colors[index] &&
                                        tool != DrawingTool.eraser
                                    ? const Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),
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

  String _colorName(int index) => switch (index) {
    0 => '橙色',
    1 => '黄色',
    2 => '绿色',
    3 => '蓝色',
    4 => '紫色',
    _ => '深棕色',
  };
}

class _CurrentToolIndicator extends StatelessWidget {
  const _CurrentToolIndicator({
    required this.tool,
    required this.color,
    required this.width,
  });

  final DrawingTool tool;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    final label = switch (tool) {
      DrawingTool.crayon => '蜡笔',
      DrawingTool.watercolor => '水彩',
      DrawingTool.marker => '马克笔',
      DrawingTool.pencil => '铅笔',
      DrawingTool.glow => '闪光笔',
      DrawingTool.eraser => '橡皮',
      DrawingTool.spray => '喷枪',
      DrawingTool.pattern => '图案笔',
      DrawingTool.stamp => '印章',
      DrawingTool.sticker => '贴纸',
      DrawingTool.fill => '填色桶',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7EB),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: LocalizedText(
              label,
              style: const TextStyle(
                color: kInk,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          Container(
            width: 58,
            height: 24,
            alignment: Alignment.center,
            child: Container(
              width: 58,
              height: width.clamp(4, 18),
              decoration: BoxDecoration(
                color: tool == DrawingTool.eraser ? Colors.white : color,
                borderRadius: BorderRadius.circular(99),
                border: tool == DrawingTool.eraser
                    ? Border.all(color: kBrown.withValues(alpha: .28))
                    : null,
              ),
            ),
          ),
        ],
      ),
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
        foregroundColor: selected ? kOrange : kBrown,
        disabledBackgroundColor: const Color(0xFFF1E9DE),
        disabledForegroundColor: kBrown.withValues(alpha: .35),
      ),
      icon: Icon(icon),
    );
  }
}
