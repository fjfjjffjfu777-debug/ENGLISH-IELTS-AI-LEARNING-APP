import 'package:flutter/material.dart';

import '../../core/models/learning_models.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';
import '../ielts/ielts_types.dart';
import '../ielts/skill_practice_screen.dart';
import '../learning/lesson_screen.dart';
import '../vocabulary/vocabulary_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.state,
    required this.onOpenTab,
    required this.onOpenAi,
    super.key,
  });

  final AppState state;
  final ValueChanged<int> onOpenTab;
  final VoidCallback onOpenAi;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Xayrli tong';
    if (hour < 18) return 'Xayrli kun';
    return 'Xayrli kech';
  }

  Lesson get _continueLesson {
    final lessons = state.currentLevel.lessons;
    return lessons.firstWhere(
      (lesson) => !state.completedLessons.contains(lesson.id),
      orElse: () => lessons.first,
    );
  }

  void _openLesson(BuildContext context, Lesson lesson) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => LessonScreen(state: state, lesson: lesson),
    ));
  }

  void _openSkill(BuildContext context, IeltsSkill skill) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SkillPracticeScreen(state: state, skill: skill),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _continueLesson;
    final words = state.todayWords;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 115),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$_greeting,', style: const TextStyle(color: AppTheme.muted, fontSize: 14)),
                          const SizedBox(height: 2),
                          Text('${state.displayName} 👋', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                    Material(
                      color: Theme.of(context).colorScheme.surface,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => onOpenTab(3),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Badge(
                            smallSize: 9,
                            backgroundColor: AppTheme.mint,
                            child: Icon(state.isSignedIn ? Icons.person_rounded : Icons.person_outline_rounded, color: AppTheme.brand),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _DailyGoalCard(state: state),
                const SizedBox(height: 16),
                GradientPanel(
                  onTap: () => onOpenTab(1),
                  colors: const [Color(0xFF292A67), Color(0xFF5555B7)],
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                              child: Text('HOZIRGI DARAJA  ·  ${state.currentLevel.code}', style: const TextStyle(color: Colors.white, fontSize: 10, letterSpacing: 0.7, fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(height: 14),
                            Text(state.currentLevel.title, style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 5),
                            Text(state.currentLevel.tagline, style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 13)),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(Icons.menu_book_rounded, color: Colors.white70, size: 16),
                                const SizedBox(width: 6),
                                Text('${state.currentLevelCompletedLessons}/${state.currentLevelLessonCount} dars tugadi', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                const SizedBox(width: 10),
                                const Icon(Icons.bolt_rounded, color: Color(0xFFFFD76B), size: 16),
                                Text('${state.xp} XP', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      ProgressRing(
                        progress: state.currentLevelProgress,
                        label: '${(state.currentLevelProgress * 100).round()}%',
                        size: 72,
                        stroke: 7,
                        color: const Color(0xFF72E3C5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                SectionHeader(title: 'Davom ettiring', actionLabel: 'Barcha darslar', onAction: () => onOpenTab(1)),
                const SizedBox(height: 12),
                _ContinueLessonCard(lesson: lesson, isDone: state.completedLessons.contains(lesson.id), onTap: () => _openLesson(context, lesson)),
                const SizedBox(height: 26),
                SectionHeader(title: 'IELTS ko‘nikmalari', actionLabel: 'Barchasi', onAction: () => onOpenTab(2)),
                const SizedBox(height: 12),
                LayoutBuilder(builder: (context, constraints) {
                  final spacing = 11.0;
                  final cardWidth = (constraints.maxWidth - spacing) / 2;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: IeltsSkill.values.map((skill) => SizedBox(
                      width: cardWidth,
                      child: _SkillTile(skill: skill, onTap: () => _openSkill(context, skill)),
                    )).toList(),
                  );
                }),
                const SizedBox(height: 20),
                GradientPanel(
                  onTap: onOpenAi,
                  colors: const [Color(0xFF5B57F2), Color(0xFF8B83FF)],
                  padding: const EdgeInsets.fromLTRB(18, 17, 16, 17),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(17)),
                        child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 25),
                      ),
                      const SizedBox(width: 13),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('AI English Teacher', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                            SizedBox(height: 3),
                            Text('Savolingizni bering — o‘zbekcha tushuntiradi', style: TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Bugungi so‘zlar',
                  subtitle: '5 ta yangi so‘z bilan lug‘atingizni boyiting',
                  actionLabel: 'Lug‘at',
                  onAction: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => VocabularyScreen(state: state))),
                ),
                const SizedBox(height: 11),
                _DailyWordsCard(words: words, onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => VocabularyScreen(state: state)))),
                const SizedBox(height: 25),
                SectionHeader(title: 'Haftalik progress', subtitle: 'Muntazamlik — eng kuchli strategiya'),
                const SizedBox(height: 13),
                _WeeklyChart(values: state.weeklyStudyMinutes),
                const SizedBox(height: 15),
                Row(
                  children: [
                    _MiniStat(icon: Icons.local_fire_department_rounded, color: const Color(0xFFFF914D), label: 'Streak', value: '${state.streakDays} kun'),
                    const SizedBox(width: 10),
                    _MiniStat(icon: Icons.check_circle_outline_rounded, color: AppTheme.mint, label: 'Tugatilgan dars', value: '${state.totalCompletedLessons}'),
                    const SizedBox(width: 10),
                    _MiniStat(icon: Icons.style_rounded, color: AppTheme.brand, label: 'Yodlangan so‘z', value: '${state.masteredWordCount}'),
                  ],
                ),
                const SizedBox(height: 8),
                if (!state.isSignedIn)
                  TextButton.icon(
                    onPressed: () => onOpenTab(3),
                    icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                    label: const Text('Progressni hisobga sinxronlash uchun kiring'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyGoalCard extends StatelessWidget {
  const _DailyGoalCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          children: [
            Row(
              children: [
                const IconBadge(icon: Icons.flag_rounded, color: AppTheme.mint, size: 42),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Kunlik maqsad', style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 3),
                      Text('${state.studyMinutesToday} / ${state.dailyGoalMinutes} daqiqa', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                    ],
                  ),
                ),
                Text('${(state.dailyGoalProgress * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.brand, fontSize: 15)),
              ],
            ),
            const SizedBox(height: 13),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(value: state.dailyGoalProgress, minHeight: 8, color: AppTheme.mint, backgroundColor: AppTheme.mint.withValues(alpha: 0.14)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContinueLessonCard extends StatelessWidget {
  const _ContinueLessonCard({required this.lesson, required this.isDone, required this.onTap});
  final Lesson lesson;
  final bool isDone;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(color: const Color(0xFFFFF3E9), borderRadius: BorderRadius.circular(18)),
                child: const Icon(Icons.play_lesson_rounded, color: Color(0xFFF08C4A), size: 27),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${lesson.levelCode}  ·  ${lesson.minutes} daqiqa', style: const TextStyle(color: AppTheme.muted, fontSize: 11, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(lesson.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 3),
                    Text(lesson.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(isDone ? Icons.check_circle_rounded : Icons.arrow_circle_right_rounded, color: isDone ? AppTheme.mint : AppTheme.brand, size: 29),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkillTile extends StatelessWidget {
  const _SkillTile({required this.skill, required this.onTap});
  final IeltsSkill skill;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              IconBadge(icon: skill.icon, color: skill.color, size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(skill.label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                    const SizedBox(height: 2),
                    Text(skill.uzbekLabel, style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 19, color: AppTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _DailyWordsCard extends StatelessWidget {
  const _DailyWordsCard({required this.words, required this.onTap});
  final List<VocabularyWord> words;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final word = words.isEmpty ? null : words.first;
    if (word == null) return const SizedBox.shrink();
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            children: [
              Container(
                width: 53,
                height: 53,
                decoration: BoxDecoration(color: const Color(0xFFE8F7F3), borderRadius: BorderRadius.circular(17)),
                child: const Icon(Icons.translate_rounded, color: AppTheme.mint, size: 25),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(word.english, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
                    Text('${word.pronunciation}  ·  ${word.uzbek}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                    const SizedBox(height: 5),
                    Text(word.example, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppTheme.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.values});
  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<int>(0, (max, value) => value > max ? value : max);
    const days = ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(17, 16, 17, 12),
        child: SizedBox(
          height: 114,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              final value = values.length > index ? values[index] : 0;
              final fraction = maxValue == 0 ? 0.12 : (value / maxValue).clamp(0.12, 1.0).toDouble();
              final isToday = DateTime.now().weekday - 1 == index;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(value == 0 ? '' : '${value}m', style: const TextStyle(fontSize: 9, color: AppTheme.muted)),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: fraction,
                            child: Container(
                              width: 20,
                              decoration: BoxDecoration(
                                color: isToday ? AppTheme.brand : AppTheme.brand.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(9),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(days[index], style: TextStyle(fontSize: 10, fontWeight: isToday ? FontWeight.w800 : FontWeight.w500, color: isToday ? AppTheme.brand : AppTheme.muted)),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.icon, required this.color, required this.label, required this.value});
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(height: 6),
              Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.muted, fontSize: 9)),
            ],
          ),
        ),
      ),
    );
  }
}
