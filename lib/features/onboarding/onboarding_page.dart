
import 'package:flutter/material.dart';

import 'package:lovable_little_artist/studio_localizations.dart';

import 'package:lovable_little_artist/shared/theme/palette.dart';

class LittleArtistOnboarding extends StatefulWidget {
  const LittleArtistOnboarding({super.key});

  @override
  State<LittleArtistOnboarding> createState() => _LittleArtistOnboardingState();
}

class _LittleArtistOnboardingState extends State<LittleArtistOnboarding> {
  int _page = 0;

  static const _pages = [
    ('🎨', '欢迎来到小小画室', '自由画画、趣味涂色和分步课程，都可以离线使用。'),
    ('✨', '每次创作都有惊喜', '完成作品会获得创作星星，还能让自己的画跳舞、飞行和回放。'),
    ('🛡️', '专为孩子安心设计', '没有广告和外部链接；语音提示、年龄推荐都由家长管理。'),
  ];

  @override
  Widget build(BuildContext context) {
    final page = _pages[_page];
    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(30, 28, 30, 16),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LocalizedText(page.$1, style: const TextStyle(fontSize: 72)),
            const SizedBox(height: 12),
            LocalizedText(
              page.$2,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            LocalizedText(
              page.$3,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: kMuted,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < _pages.length; index++)
                  Container(
                    width: index == _page ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: index == _page ? kOrange : const Color(0xFFE4D7CB),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        if (_page > 0)
          TextButton(
            onPressed: () => setState(() => _page--),
            child: const LocalizedText('上一步'),
          ),
        FilledButton(
          key: const ValueKey('onboarding-next'),
          onPressed: () {
            if (_page == _pages.length - 1) {
              Navigator.pop(context);
            } else {
              setState(() => _page++);
            }
          },
          child: LocalizedText(_page == _pages.length - 1 ? '开始创作' : '下一步'),
        ),
      ],
    );
  }
}
