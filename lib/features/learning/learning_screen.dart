import 'package:flutter/material.dart';

import '../../core/data/course_catalog.dart';
import '../../core/models/learning_models.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';
import '../vocabulary/vocabulary_screen.dart';
import 'lesson_screen.dart';
import 'level_exam_screen.dart';

class LearningScreen extends StatefulWidget {
  const LearningScreen({required this.state, super.key});
  final AppState state;

  @override
  State<LearningScreen> createState() => _LearningScreenState();
}

class _LearningScreenState extends State<LearningScreen> {
  late final Set<int> _expandedLevels = {widget.state.unlockedLevel};

  void _openLesson(Lesson lesson) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => LessonScreen(state: widget.state, lesson: lesson),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 19, 20, 110),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('O‘quv yo‘lingiz', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 7),
                const Text('Har bosqichni dars, mashq va yakuniy imtihon bilan mustahkamlang.', style: TextStyle(color: AppTheme.muted, height: 1.45)),
                const SizedBox(height: 18),
                GradientPanel(
                  colors: const [Color(0xFF2F3372), Color(0xFF615CF4)],
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    children: [
                      const Icon(Icons.route_rounded, color: Color(0xFFB9B5FF), size: 32),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Sizning yo‘lingiz', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text('Pre-A1 dan C2 gacha · 7 bosqich', style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 12))])),
                      Text('${widget.state.unlockedLevel + 1}/7', style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ...CourseCatalog.levels.asMap().entries.map((entry) {
                  final index = entry.key;
                  final level = entry.value;
                  final unlocked = widget.state.isLevelUnlocked(index);
                  final expanded = _expandedLevels.contains(index);
                  final completed = level.lessons.where((lesson) => widget.state.completedLessons.contains(lesson.id)).length;
                  final progress = level.lessons.isEmpty ? 0.0 : completed / level.lessons.length;
                  final isCurrent = index == widget.state.unlockedLevel;
                  final allLessonsDone = widget.state.isLevelReadyForExam(level);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 11),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          InkWell(
                            onTap: unlocked ? () => setState(() => expanded ? _expandedLevels.remove(index) : _expandedLevels.add(index)) : null,
                            child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Row(
                                children: [
                                  _LevelBadge(index: index, unlocked: unlocked, current: isCurrent),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(level.code, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                                            if (isCurrent) ...[
                                              const SizedBox(width: 8),
                                              Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: AppTheme.brand.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(7)), child: const Text('HOZIRGI', style: TextStyle(color: AppTheme.brand, fontSize: 8, fontWeight: FontWeight.w900))),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(level.title, style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                                        const SizedBox(height: 8),
                                        Row(
                                          children: [
                                            Expanded(child: ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: unlocked ? progress : 0, minHeight: 5, color: AppTheme.mint, backgroundColor: AppTheme.mint.withValues(alpha: 0.12)))),
                                            const SizedBox(width: 8),
                                            Text(unlocked ? '$completed/${level.lessons.length}' : 'Qulflangan', style: const TextStyle(color: AppTheme.muted, fontSize: 10, fontWeight: FontWeight.w600)),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(unlocked ? (expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded) : Icons.lock_outline_rounded, color: unlocked ? AppTheme.brand : AppTheme.muted),
                                ],
                              ),
                            ),
                          ),
                          if (expanded && unlocked) ...[
                            const Divider(height: 1),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 11, 14, 14),
                              child: Column(
                                children: [
                                  ...level.lessons.map((lesson) {
                                    final done = widget.state.completedLessons.contains(lesson.id);
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: Material(
                                        color: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF202638) : const Color(0xFFF7F8FC),
                                        borderRadius: BorderRadius.circular(15),
                                        child: ListTile(
                                          onTap: () => _openLesson(lesson),
                                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 1),
                                          leading: IconBadge(icon: done ? Icons.check_rounded : Icons.play_lesson_rounded, color: done ? AppTheme.mint : AppTheme.brand, size: 38),
                                          title: Text(lesson.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                                          subtitle: Text('${lesson.minutes} daqiqa · ${lesson.focus}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AppTheme.muted)),
                                          trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                                        ),
                                      ),
                                    );
                                  }),
                                  SizedBox(
                                    width: double.infinity,
                                    child: OutlinedButton.icon(
                                      onPressed: allLessonsDone
                                          ? () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LevelExamScreen(state: widget.state, level: level)))
                                          : null,
                                      icon: const Icon(Icons.workspace_premium_outlined, size: 18),
                                      label: Text(allLessonsDone ? 'Yakuniy imtihonni boshlash' : 'Imtihon uchun barcha darslarni tugating'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 11),
                Card(
                  child: ListTile(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => VocabularyScreen(state: widget.state))),
                    leading: const IconBadge(icon: Icons.style_rounded, color: AppTheme.mint),
                    title: const Text('Lug‘at va flashcards', style: TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text('${widget.state.masteredWordCount} so‘z mustahkamlangan · interval takrorlash', style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                    trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                  ),
                ),
                const SizedBox(height: 14),
                const InfoNote(text: 'Darslar ilova uchun original yaratilgan. Daraja keyingi bosqichga faqat barcha darslarni tugatib, yakuniy sinovdan 80% yoki undan yuqori natija olganda ochiladi.'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LevelBadge extends StatelessWidget {
  const _LevelBadge({required this.index, required this.unlocked, required this.current});
  final int index;
  final bool unlocked;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final colors = [const Color(0xFFFFA35C), const Color(0xFF5B57F2), const Color(0xFF34A7A0), const Color(0xFF4C91E8), const Color(0xFF9464DB), const Color(0xFFE36B8D), const Color(0xFF243353)];
    final color = unlocked ? colors[index] : AppTheme.muted;
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: unlocked ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: current ? Border.all(color: color.withValues(alpha: 0.42), width: 1.2) : null,
      ),
      child: unlocked ? Text('${index + 1}', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 18)) : const Icon(Icons.lock_rounded, color: AppTheme.muted, size: 20),
    );
  }
}
