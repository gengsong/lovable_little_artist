import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/studio_localizations.dart';

import 'package:lovable_little_artist/data/models/gallery_artwork.dart';
import 'package:lovable_little_artist/features/parent/growth_report.dart';
import 'package:lovable_little_artist/services/analytics_service.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/widgets/app_page.dart';

class ParentPage extends StatefulWidget {
  const ParentPage({
    super.key,
    required this.onBack,
    required this.usageSeconds,
    required this.artworks,
    required this.completedLessons,
    required this.soundEnabled,
    required this.ageGroup,
    required this.difficulty,
    required this.localeMode,
    required this.onSoundChanged,
    required this.onAgeChanged,
    required this.onDifficultyChanged,
    required this.onLocaleModeChanged,
    this.onAnalyticsEnabledChanged,
    this.analytics,
  });

  final VoidCallback onBack;
  final int usageSeconds;
  final List<GalleryArtwork> artworks;
  final int completedLessons;
  final bool soundEnabled;
  final String ageGroup;
  final String difficulty;
  final String localeMode;
  final ValueChanged<bool> onSoundChanged;
  final ValueChanged<String> onAgeChanged;
  final ValueChanged<String> onDifficultyChanged;
  final ValueChanged<String> onLocaleModeChanged;

  /// Persists the recording switch so it survives a restart.
  ///
  /// Without persistence a parent who turns recording off would silently get
  /// it back on next launch — the opposite of what the setting promises.
  final ValueChanged<bool>? onAnalyticsEnabledChanged;

  /// Injected in tests; production uses the shared on-device recorder.
  final AnalyticsService? analytics;

  int get artworkCount =>
      artworks.where((artwork) => artwork.isUserCreated).length;

  int get favoriteCount =>
      artworks.where((artwork) => artwork.isFavorite).length;

  @override
  State<ParentPage> createState() => _ParentPageState();
}

class _ParentPageState extends State<ParentPage> {
  static const int _maxAttempts = 3;
  static const int _lockoutSeconds = 30;

  final math.Random _random = math.Random();

  bool _verified = false;
  bool _challengeInitialized = false;
  late int _left;
  late int _right;
  String _input = '';
  int _failedAttempts = 0;
  int _lockoutRemaining = 0;
  Timer? _lockoutTimer;

  AnalyticsService get _analytics =>
      widget.analytics ?? AnalyticsService.shared;

  @override
  void initState() {
    super.initState();
    _rollChallenge();
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    super.dispose();
  }

  void _rollChallenge() {
    final previousLeft = _challengeInitialized ? _left : null;
    final previousRight = _challengeInitialized ? _right : null;
    do {
      _left = 11 + _random.nextInt(39);
      _right = 11 + _random.nextInt(39);
      final unitsSum = (_left % 10) + (_right % 10);
      if (unitsSum < 10) {
        _right += 10 - unitsSum;
      }
    } while (_left == previousLeft && _right == previousRight);
    _challengeInitialized = true;
    _input = '';
  }

  int get _expectedAnswer => _left + _right;

  bool get _locked => _lockoutRemaining > 0;

  void _appendDigit(String digit) {
    if (_locked || _input.length >= 3) return;
    setState(() => _input += digit);
  }

  void _clearInput() {
    if (_locked || _input.isEmpty) return;
    setState(() => _input = '');
  }

  void _submitAnswer() {
    if (_locked || _input.isEmpty) return;
    if (int.tryParse(_input) == _expectedAnswer) {
      _lockoutTimer?.cancel();
      setState(() {
        _failedAttempts = 0;
        _verified = true;
      });
      return;
    }

    _failedAttempts += 1;
    final tooMany = _failedAttempts >= _maxAttempts;
    setState(() {
      _rollChallenge();
      if (tooMany) {
        _failedAttempts = 0;
        _startLockout();
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: LocalizedText(tooMany ? '错误次数过多，请稍后再试' : '答案不对，已经换了一道新题'),
      ),
    );
  }

  void _startLockout() {
    _lockoutRemaining = _lockoutSeconds;
    _lockoutTimer?.cancel();
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _lockoutRemaining -= 1;
        if (_lockoutRemaining <= 0) {
          timer.cancel();
          _rollChallenge();
        }
      });
    });
  }

  String get _usageLabel {
    final minutes = widget.usageSeconds ~/ 60;
    return minutes < 1 ? '不足 1 分钟' : '$minutes 分钟';
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: '家长中心',
      onBack: widget.onBack,
      child: _verified ? _dashboard() : _gate(),
    );
  }

  Widget _gate() => Center(
    child: SingleChildScrollView(
      child: Container(
        width: 430,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(34),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.verified_user_rounded, size: 54, color: kBrown),
            const SizedBox(height: 14),
            const LocalizedText(
              '请家长回答',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            const LocalizedText(
              '这里是家长设置，请输入算式结果继续',
              textAlign: TextAlign.center,
              style: TextStyle(color: kMuted, fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (_locked)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: LocalizedText(
                  '请 $_lockoutRemaining 秒后再试',
                  key: const ValueKey('parent-gate-lockout'),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: kOrange,
                  ),
                ),
              )
            else ...[
              Text(
                '$_left + $_right = ?',
                key: const ValueKey('parent-gate-question'),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  color: kInk,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                key: const ValueKey('parent-gate-input'),
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: kBg,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: kPeach, width: 2),
                ),
                child: Text(
                  _input.isEmpty ? '—' : _input,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: _input.isEmpty ? kMuted : kInk,
                    letterSpacing: 4,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _keypad(),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _keypad() {
    Widget key(String label, {VoidCallback? onTap, Color? color}) => SizedBox(
      width: 108,
      height: 54,
      child: FilledButton.tonal(
        key: ValueKey('parent-key-$label'),
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          padding: EdgeInsets.zero,
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
        ),
      ),
    );

    return Column(
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final digit in row) ...[
                  key(digit, onTap: () => _appendDigit(digit)),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 108,
              height: 54,
              child: FilledButton.tonal(
                key: const ValueKey('parent-key-clear'),
                onPressed: _input.isEmpty ? null : _clearInput,
                style: FilledButton.styleFrom(padding: EdgeInsets.zero),
                child: const Icon(Icons.backspace_rounded, size: 20),
              ),
            ),
            const SizedBox(width: 8),
            key('0', onTap: () => _appendDigit('0')),
            const SizedBox(width: 8),
            SizedBox(
              width: 108,
              height: 54,
              child: FilledButton(
                key: const ValueKey('parent-key-submit'),
                onPressed: _input.isEmpty ? null : _submitAnswer,
                style: FilledButton.styleFrom(
                  backgroundColor: kOrange,
                  padding: EdgeInsets.zero,
                ),
                child: const LocalizedText(
                  '确定',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dashboard() {
    final report = buildGrowthReport(widget.artworks);
    return ListView(
      children: [
        // Growth first, counters after. Counts answer "how much did they use
        // the app", which is not what a parent opens this page to learn.
        _growthCard(report),
        const SizedBox(height: 16),
        _usageCard(),
        const SizedBox(height: 16),
        _privacyCard(),
        const SizedBox(height: 16),
        _settingsCard(),
      ],
    );
  }

  /// Raw counters, kept as supporting context below the growth report.
  Widget _usageCard() => _card(
    children: [
      _sectionTitle('使用概况', '仅供参考，数量多少不代表画得好不好'),
      const SizedBox(height: 14),
      Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          ParentStat(
            icon: Icons.schedule_rounded,
            label: '累计使用',
            value: _usageLabel,
          ),
          ParentStat(
            icon: Icons.photo_library_rounded,
            label: '孩子作品',
            value: '${widget.artworkCount} 幅',
          ),
          ParentStat(
            icon: Icons.menu_book_rounded,
            label: '课程完成数',
            value: '${widget.completedLessons} 节',
          ),
          ParentStat(
            icon: Icons.favorite_rounded,
            label: '收藏作品',
            value: '${widget.favoriteCount} 幅',
          ),
        ],
      ),
    ],
  );

  Widget _card({required List<Widget> children}) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(28),
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    ),
  );

  Widget _sectionTitle(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LocalizedText(
        title,
        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
      ),
      const SizedBox(height: 4),
      LocalizedText(
        subtitle,
        style: const TextStyle(color: kMuted, fontSize: 13),
      ),
    ],
  );

  Widget _growthCard(GrowthReport report) => _card(
    children: [
      _sectionTitle('成长观察', '根据孩子自己的画作生成，不与任何人比较'),
      const SizedBox(height: 14),
      if (!report.isReady)
        Row(
          key: const ValueKey('growth-report-empty'),
          children: [
            const Icon(Icons.auto_awesome_rounded, color: kOrange, size: 26),
            const SizedBox(width: 12),
            const Expanded(
              child: LocalizedText(
                '再多画几幅就能看到成长观察了',
                style: TextStyle(fontSize: 14),
              ),
            ),
          ],
        )
      else ...[
        _headline(report),
        const SizedBox(height: 16),
        for (final dimension in report.dimensions) ...[
          _GrowthRow(dimension: dimension),
          const SizedBox(height: 14),
        ],
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: kBg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LocalizedText(
                '画画的日子 ${report.activeDays} 天',
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              LocalizedText(
                '累计专注 ${report.focusMinutes} 分钟',
                style: const TextStyle(color: kMuted, fontSize: 13),
              ),
              if (report.trend != null) ...[
                const SizedBox(height: 4),
                LocalizedText(
                  report.trend!,
                  style: const TextStyle(color: kMuted, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );

  /// The one-sentence verdict, shown above the per-dimension bars.
  ///
  /// Also states how many drawings it came from: a conclusion drawn from three
  /// drawings deserves less weight than one drawn from thirty, and hiding the
  /// sample size would make both look equally certain.
  Widget _headline(GrowthReport report) => Container(
    key: const ValueKey('growth-headline'),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: kOrange.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      children: [
        const Icon(Icons.emoji_events_rounded, color: kOrange, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LocalizedText(
                report.headline!,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              LocalizedText(
                '来自 ${report.timedArtworkCount} 幅带记录的画',
                style: const TextStyle(color: kMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _privacyCard() => _card(
    children: [
      _sectionTitle('隐私与数据', '所有记录只保存在这台设备，从不联网上传'),
      const SizedBox(height: 6),
      SwitchListTile(
        key: const ValueKey('parent-analytics-toggle'),
        contentPadding: EdgeInsets.zero,
        title: const LocalizedText(
          '记录使用情况',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: const LocalizedText('关闭后不再记录，成长观察将停止更新'),
        value: _analytics.isEnabled,
        onChanged: (value) {
          setState(() => _analytics.setEnabled(value));
          widget.onAnalyticsEnabledChanged?.call(value);
        },
      ),
      const Divider(),
      ListTile(
        key: const ValueKey('parent-analytics-clear'),
        contentPadding: EdgeInsets.zero,
        title: const LocalizedText(
          '清空使用记录',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: const LocalizedText('删除本机保存的全部使用记录，作品不受影响'),
        trailing: const Icon(Icons.delete_outline_rounded, color: kBrown),
        onTap: _confirmClear,
      ),
    ],
  );

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LocalizedText('清空使用记录？'),
        content: const LocalizedText('删除后成长观察会重新开始积累，孩子的画作不会被删除'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const LocalizedText('取消'),
          ),
          FilledButton(
            key: const ValueKey('parent-analytics-clear-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const LocalizedText('确认清空'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    // Fire-and-forget: clear() swallows every error, so awaiting it cannot
    // report success — it would only delay the parent's confirmation.
    unawaited(_analytics.clear());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: LocalizedText('使用记录已清空'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _settingsCard() => _card(
    children: [
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const LocalizedText(
          '语音提示与音效',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        subtitle: const LocalizedText('课程朗读、点击声和完成鼓励'),
        value: widget.soundEnabled,
        onChanged: widget.onSoundChanged,
      ),
      const Divider(),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const LocalizedText(
          '显示语言',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        trailing: DropdownButton<String>(
          key: const ValueKey('parent-language-mode'),
          value: widget.localeMode,
          items: const [
            DropdownMenuItem(value: 'system', child: LocalizedText('跟随系统')),
            DropdownMenuItem(value: 'zh', child: LocalizedText('简体中文')),
            DropdownMenuItem(value: 'en', child: LocalizedText('English')),
          ],
          onChanged: (value) {
            if (value != null) widget.onLocaleModeChanged(value);
          },
        ),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const LocalizedText(
          '推荐年龄',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        trailing: DropdownButton<String>(
          value: widget.ageGroup,
          items: ['3-5岁', '6-8岁', '9-12岁']
              .map(
                (value) =>
                    DropdownMenuItem(value: value, child: LocalizedText(value)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) widget.onAgeChanged(value);
          },
        ),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const LocalizedText(
          '课程难度',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        trailing: DropdownButton<String>(
          value: widget.difficulty,
          items: ['入门', '进阶', '挑战']
              .map(
                (value) =>
                    DropdownMenuItem(value: value, child: LocalizedText(value)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) widget.onDifficultyChanged(value);
          },
        ),
      ),
    ],
  );
}

class _GrowthRow extends StatelessWidget {
  const _GrowthRow({required this.dimension});

  final GrowthDimension dimension;

  @override
  Widget build(BuildContext context) => Column(
    key: ValueKey('growth-${dimension.id}'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: LocalizedText(
              dimension.title,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
            ),
          ),
          LocalizedText(
            dimension.value,
            style: const TextStyle(color: kMuted, fontSize: 12),
          ),
        ],
      ),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: LinearProgressIndicator(
          value: dimension.progress,
          minHeight: 8,
          backgroundColor: kBg,
          valueColor: const AlwaysStoppedAnimation(kOrange),
        ),
      ),
      const SizedBox(height: 6),
      LocalizedText(
        dimension.detail,
        style: const TextStyle(color: kMuted, fontSize: 13),
      ),
    ],
  );
}

class ParentStat extends StatelessWidget {
  const ParentStat({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    width: 210,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        Icon(icon, color: kOrange, size: 30),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LocalizedText(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              LocalizedText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: kMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
