import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/core/visual/studio_visual_identity.dart';
import 'package:lovable_little_artist/data/models/gallery_artwork.dart';
import 'package:lovable_little_artist/data/models/studio_tab.dart';

import 'package:lovable_little_artist/features/challenge/challenge_data.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/widgets/sketch_painter.dart';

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
                  color: kInk,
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
                    iconColor: kOrange,
                    color: kPeach,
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
                    color: kMint,
                    onTap: () => onOpen(StudioTab.lessons),
                  ),
                  ActionTile(
                    key: const ValueKey('daily-challenge-home'),
                    title: '今日挑战',
                    subtitle: challengeCompletedToday
                        ? '今天已完成，明天再来'
                        : challengeForDate(DateTime.now()).title,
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
                    color: kRose,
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
                        color: kOrange,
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
                    color: kMuted,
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
                    color: kInk,
                  ),
                ),
              ],
            ),
          ),
          if (streak > 0) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: kButter,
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
              foregroundColor: kInk,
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
              foregroundColor: kBrown,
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
                            color: kInk,
                          ),
                        ),
                        SizedBox(height: compact ? 2 : 5),
                        LocalizedText(
                          subtitle,
                          maxLines: compact ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: compact ? 12 : 17,
                            color: kMuted,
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
