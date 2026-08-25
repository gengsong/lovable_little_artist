import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:lovable_little_artist/local_artist_store.dart';
import 'package:lovable_little_artist/studio_audio.dart';
import 'package:lovable_little_artist/studio_localizations.dart';

import 'package:lovable_little_artist/features/lessons/guided_lesson_workspace.dart';
import 'package:lovable_little_artist/features/lessons/lesson_data.dart';
import 'package:lovable_little_artist/features/lessons/lesson_guide_painter.dart';
import 'package:lovable_little_artist/shared/theme/palette.dart';
import 'package:lovable_little_artist/shared/widgets/app_page.dart';

class LessonsPage extends StatefulWidget {
  const LessonsPage({
    super.key,
    required this.onBack,
    required this.progress,
    required this.onProgress,
    required this.onArtworkSaved,
    required this.store,
    required this.audio,
    required this.soundEnabled,
    required this.ageGroup,
    required this.difficulty,
  });
  final VoidCallback onBack;
  final Map<String, int> progress;
  final void Function(String lessonId, int completedSteps) onProgress;
  final Future<void> Function(DrawingLesson lesson, Uint8List pngBytes)
  onArtworkSaved;
  final ArtistStore store;
  final StudioAudio audio;
  final bool soundEnabled;
  final String ageGroup;
  final String difficulty;

  @override
  State<LessonsPage> createState() => _LessonsPageState();
}

class _LessonsPageState extends State<LessonsPage> {
  String _category = '全部';
  DrawingLesson? _activeLesson;

  int _progressFor(DrawingLesson lesson) =>
      math.min(widget.progress[lesson.id] ?? 0, lesson.steps.length);

  void _openLesson(DrawingLesson lesson) =>
      setState(() => _activeLesson = lesson);

  void _updateProgress(DrawingLesson lesson, int completedSteps) {
    widget.onProgress(lesson.id, completedSteps.clamp(0, lesson.steps.length));
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _activeLesson;
    return AppPage(
      title: lesson == null ? '跟着学画' : '跟着学画 · ${lesson.title}',
      onBack: lesson == null
          ? widget.onBack
          : () => setState(() => _activeLesson = null),
      child: lesson == null
          ? LessonCatalog(
              category: _category,
              progress: widget.progress,
              onCategory: (category) => setState(() => _category = category),
              onOpen: _openLesson,
              ageGroup: widget.ageGroup,
              difficulty: widget.difficulty,
            )
          : GuidedLessonWorkspace(
              key: ValueKey(lesson.id),
              lesson: lesson,
              initialStep: math.min(
                _progressFor(lesson),
                lesson.steps.length - 1,
              ),
              onProgress: (completedSteps) =>
                  _updateProgress(lesson, completedSteps),
              onFinish: () => setState(() => _activeLesson = null),
              onArtworkSaved: (pngBytes) =>
                  widget.onArtworkSaved(lesson, pngBytes),
              store: widget.store,
              audio: widget.audio,
              soundEnabled: widget.soundEnabled,
            ),
    );
  }
}

class LessonCatalog extends StatelessWidget {
  const LessonCatalog({
    super.key,
    required this.category,
    required this.progress,
    required this.onCategory,
    required this.onOpen,
    required this.ageGroup,
    required this.difficulty,
  });

  final String category;
  final Map<String, int> progress;
  final ValueChanged<String> onCategory;
  final ValueChanged<DrawingLesson> onOpen;
  final String ageGroup;
  final String difficulty;

  int _progressFor(DrawingLesson lesson) =>
      math.min(progress[lesson.id] ?? 0, lesson.steps.length);

  @override
  Widget build(BuildContext context) {
    const categories = ['全部', '可爱动物', '恐龙世界', '交通工具', '节日快乐'];
    final matchingCategory = category == '全部'
        ? drawingLessons
        : drawingLessons
              .where((lesson) => lesson.category == category)
              .toList();
    final visibleLessons = [...matchingCategory]
      ..sort((a, b) {
        final aScore =
            (a.ageGroup == ageGroup ? 2 : 0) +
            (a.difficulty == difficulty ? 1 : 0);
        final bScore =
            (b.ageGroup == ageGroup ? 2 : 0) +
            (b.difficulty == difficulty ? 1 : 0);
        return bScore.compareTo(aScore);
      });
    final completedCount = drawingLessons
        .where((lesson) => _progressFor(lesson) == lesson.steps.length)
        .length;
    final continueLesson = drawingLessons.firstWhere(
      (lesson) =>
          _progressFor(lesson) > 0 &&
          _progressFor(lesson) < lesson.steps.length,
      orElse: () => drawingLessons.first,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final twoColumns = constraints.maxWidth >= 760;
        return ListView(
          padding: const EdgeInsets.only(bottom: 20),
          children: [
            LessonWelcomeBanner(
              lesson: continueLesson,
              completedSteps: _progressFor(continueLesson),
              completedLessons: completedCount,
              onTap: () => onOpen(continueLesson),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(Icons.recommend_rounded, color: kOrange),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LocalizedText(
                      '已优先推荐 $ageGroup · $difficulty 课程',
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final item in categories) ...[
                    ChoiceChip(
                      label: LocalizedText(item),
                      selected: category == item,
                      selectedColor: kMint,
                      side: BorderSide.none,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                      onSelected: (_) => onCategory(item),
                    ),
                    const SizedBox(width: 9),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const LocalizedText(
                  '挑一幅开始吧',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const Spacer(),
                LocalizedText(
                  '${visibleLessons.length} 节课',
                  style: const TextStyle(
                    color: kMuted,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: twoColumns ? 2 : 1,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: twoColumns ? 170 : 156,
              ),
              itemCount: visibleLessons.length,
              itemBuilder: (context, index) {
                final lesson = visibleLessons[index];
                return LessonCourseCard(
                  lesson: lesson,
                  completedSteps: _progressFor(lesson),
                  onTap: () => onOpen(lesson),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class LessonWelcomeBanner extends StatelessWidget {
  const LessonWelcomeBanner({
    super.key,
    required this.lesson,
    required this.completedSteps,
    required this.completedLessons,
    required this.onTap,
  });

  final DrawingLesson lesson;
  final int completedSteps;
  final int completedLessons;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasProgress = completedSteps > 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 18, 18, 18),
      decoration: BoxDecoration(
        color: kMint,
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
          final showPreview = constraints.maxWidth >= 460;
          return Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: .78),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: LocalizedText(
                            '已完成 $completedLessons 幅',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: kInk,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const LocalizedText(
                          '今天也要开心画画',
                          style: TextStyle(
                            color: kMuted,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LocalizedText(
                      hasProgress ? '继续画「${lesson.title}」' : '从一笔开始，画出大世界',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: kInk,
                      ),
                    ),
                    const SizedBox(height: 5),
                    LocalizedText(
                      hasProgress ? lesson.storyPrompt : lesson.storyIntro,
                      style: const TextStyle(
                        color: kMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      key: const ValueKey('lesson-continue'),
                      style: FilledButton.styleFrom(
                        backgroundColor: kOrange,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: onTap,
                      icon: Icon(
                        hasProgress
                            ? Icons.play_arrow_rounded
                            : Icons.auto_awesome_rounded,
                      ),
                      label: LocalizedText(
                        hasProgress ? '继续第 ${completedSteps + 1} 步' : '开始第一课',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
              if (showPreview) ...[
                const SizedBox(width: 14),
                Container(
                  width: 158,
                  height: 128,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .72),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: CustomPaint(
                    painter: LessonGuidePainter(
                      art: lesson.art,
                      visibleSteps: lesson.steps.length,
                      accent: lesson.color,
                      preview: true,
                    ),
                    child: const SizedBox.expand(),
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

class LessonCourseCard extends StatelessWidget {
  const LessonCourseCard({
    super.key,
    required this.lesson,
    required this.completedSteps,
    required this.onTap,
  });

  final DrawingLesson lesson;
  final int completedSteps;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final progress = completedSteps / lesson.steps.length;
    final status = completedSteps == 0
        ? '未开始'
        : completedSteps == lesson.steps.length
        ? '已完成'
        : '$completedSteps / ${lesson.steps.length} 步';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        key: ValueKey('lesson-card-${lesson.id}'),
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 126,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: lesson.color,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: CustomPaint(
                  painter: LessonGuidePainter(
                    art: lesson.art,
                    visibleSteps: lesson.steps.length,
                    accent: lesson.color,
                    preview: true,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: LocalizedText(
                            lesson.storyTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: kOrange,
                          size: 22,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    LocalizedText(
                      lesson.storyPrompt,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: kMuted,
                        fontSize: 13,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      height: 18,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.signal_cellular_alt_rounded,
                              size: 15,
                              color: kBrown,
                            ),
                            const SizedBox(width: 4),
                            LocalizedText(
                              lesson.difficulty,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: kMuted,
                              ),
                            ),
                            const SizedBox(width: 10),
                            const Icon(
                              Icons.schedule_rounded,
                              size: 15,
                              color: kBrown,
                            ),
                            const SizedBox(width: 4),
                            LocalizedText(
                              lesson.duration,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: kMuted,
                              ),
                            ),
                            const SizedBox(width: 10),
                            LocalizedText(
                              status,
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w900,
                                color: kOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFF3E9DC),
                        color: kOrange,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
