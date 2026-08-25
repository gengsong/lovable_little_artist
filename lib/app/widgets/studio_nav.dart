import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/studio_localizations.dart';
import 'package:lovable_little_artist/core/visual/studio_visual_identity.dart';
import 'package:lovable_little_artist/data/models/studio_tab.dart';

import 'package:lovable_little_artist/shared/theme/palette.dart';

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
              Icon(icon, color: selected ? kOrange : kBrown, size: 28),
              const SizedBox(height: 4),
              LocalizedText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? kOrange : kBrown,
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
              icon: Icon(item.$2, color: kBrown),
              selectedIcon: Icon(item.$2, color: kOrange),
              label: context.tr(item.$3),
            ),
        ],
      ),
    );
  }
}
