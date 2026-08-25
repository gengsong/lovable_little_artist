import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/core/constants/app_constants.dart';
import 'package:lovable_little_artist/data/models/gallery_artwork.dart';
import 'package:lovable_little_artist/services/analytics_service.dart';
import 'package:lovable_little_artist/services/gallery_export_service.dart';

import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/widgets/app_page.dart';
import 'package:lovable_little_artist/shared/widgets/sketch_painter.dart';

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
          artworkSourceLabel(artwork).toLowerCase().contains(query);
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
                    color: kMuted,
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
      selectedColor: kButter,
      side: BorderSide.none,
      labelStyle: const TextStyle(color: kInk, fontWeight: FontWeight.w900),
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
        color: kButter,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: kBrown.withValues(alpha: .12),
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
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const LocalizedText(
                      '每一幅画，都是独一无二的小故事。',
                      style: TextStyle(
                        color: kMuted,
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
                        backgroundColor: kOrange,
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
          Icon(icon, color: kBrown, size: 16),
          const SizedBox(width: 5),
          LocalizedText(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: kInk,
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
                              ? kOrange
                              : kBrown,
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
                  color: kInk,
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
                    color: kMuted,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: LocalizedText(
                      '${artworkSourceLabel(artwork)} · ${artwork.createdLabel}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: kMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: kOrange,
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
      unawaited(
        AnalyticsService.shared.log(
          StudioEvent.artworkExported,
          properties: const {'format': 'png'},
        ),
      );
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
                        color: kInk,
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
                      color: artwork.isFavorite ? kOrange : kBrown,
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
                  color: kInk,
                ),
              ),
              const SizedBox(height: 8),
              LocalizedText(
                '${artwork.createdLabel}完成',
                style: const TextStyle(
                  color: kMuted,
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
                    Icon(Icons.auto_awesome_rounded, color: kOrange, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: LocalizedText(
                        '每一次创作都值得被好好收藏。给喜欢的作品点一颗爱心吧！',
                        style: TextStyle(
                          height: 1.4,
                          color: kInk,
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
                  color: kInk,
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
                value: artworkSourceLabel(artwork),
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
                    backgroundColor: kOrange,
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
        Icon(icon, size: 18, color: kBrown),
        const SizedBox(width: 8),
        LocalizedText(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: kMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        LocalizedText(
          value,
          style: const TextStyle(
            fontSize: 13,
            color: kInk,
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
            color: kBrown,
          ),
          const SizedBox(height: 12),
          LocalizedText(
            isFavorite ? '还没有收藏作品' : '作品集还是空的',
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: kInk,
            ),
          ),
          const SizedBox(height: 6),
          LocalizedText(
            isFavorite ? '看到喜欢的作品，就点亮右上角的爱心。' : '去画板完成第一幅作品吧！',
            textAlign: TextAlign.center,
            style: const TextStyle(color: kMuted, fontWeight: FontWeight.w700),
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
