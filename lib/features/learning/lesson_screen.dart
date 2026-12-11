import 'package:flutter/material.dart';

import '../../core/models/learning_models.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';
import '../ai_teacher/ai_teacher_screen.dart';

class LessonScreen extends StatefulWidget {
  const LessonScreen({required this.state, required this.lesson, super.key});

  final AppState state;
  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  int? _selectedAnswer;
  bool _checked = false;
  bool _saving = false;

  bool get _isCorrect => _selectedAnswer == widget.lesson.question.correctIndex;
  bool get _isCompleted => widget.state.completedLessons.contains(widget.lesson.id);

  Future<void> _checkAnswer() async {
    if (_selectedAnswer == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Avval javob variantini tanlang.')));
      return;
    }
    setState(() => _checked = true);
    if (_isCorrect && !_isCompleted) {
      setState(() => _saving = true);
      await widget.state.completeLesson(widget.lesson);
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    return Scaffold(
      appBar: AppBar(
        title: Text(lesson.levelCode),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 18),
            child: Center(child: Text('${lesson.minutes} daq', style: const TextStyle(color: AppTheme.muted, fontSize: 12, fontWeight: FontWeight.w600))),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 35),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: AppTheme.brand.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                    child: Text('${lesson.levelCode.toUpperCase()}  ·  MINI DARS', style: const TextStyle(color: AppTheme.brand, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
                  ),
                  const SizedBox(height: 13),
                  Text(lesson.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, height: 1.15)),
                  const SizedBox(height: 6),
                  Text(lesson.subtitle, style: const TextStyle(color: AppTheme.muted, fontSize: 14)),
                  const SizedBox(height: 18),
                  GradientPanel(
                    colors: const [Color(0xFF272B69), Color(0xFF5654AE)],
                    padding: const EdgeInsets.all(17),
                    child: Row(
                      children: [
                        const Icon(Icons.track_changes_rounded, color: Color(0xFFFFD76B), size: 28),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Dars maqsadi', style: TextStyle(color: Colors.white70, fontSize: 11)), const SizedBox(height: 4), Text(lesson.focus, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, height: 1.35))])),
                      ],
                    ),
                  ),
                  const SizedBox(height: 23),
                  const SectionHeader(title: 'Qoidani tushunib oling'),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(17),
                      child: Text(lesson.body, style: const TextStyle(height: 1.62, fontSize: 14)),
                    ),
                  ),
                  const SizedBox(height: 21),
                  const SectionHeader(title: 'Misollar'),
                  const SizedBox(height: 10),
                  ...lesson.examples.asMap().entries.map((entry) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _ExampleTile(index: entry.key + 1, text: entry.value),
                      )),
                  const SizedBox(height: 15),
                  const SectionHeader(title: 'Dars lug‘ati'),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: lesson.words.map((word) => Chip(
                      avatar: const Icon(Icons.translate_rounded, size: 15),
                      label: Text(word),
                    )).toList(),
                  ),
                  const SizedBox(height: 15),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => AiTeacherScreen(
                        state: widget.state,
                        initialPrompt: '“${lesson.focus}” mavzusini sodda o‘zbek tilida tushuntirib, yana bitta misol keltir.',
                      ),
                    )),
                    icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                    label: const Text('AI ustozdan izoh so‘rash'),
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Tezkor mashq', subtitle: 'To‘g‘ri javobni tanlang'),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(17),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(lesson.question.prompt, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, height: 1.45)),
                          const SizedBox(height: 13),
                          ...lesson.question.options.asMap().entries.map((entry) {
                            final isSelected = _selectedAnswer == entry.key;
                            final isRight = _checked && entry.key == lesson.question.correctIndex;
                            final isWrongSelected = _checked && isSelected && !_isCorrect;
                            final color = isRight ? AppTheme.mint : isWrongSelected ? const Color(0xFFE36B6B) : isSelected ? AppTheme.brand : Theme.of(context).dividerColor;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: _checked && _isCorrect ? null : () => setState(() {
                                  _selectedAnswer = entry.key;
                                  _checked = false;
                                }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: isSelected || isRight ? 0.08 : 0),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(color: color.withValues(alpha: isSelected || isRight ? 0.65 : 0.25)),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(isRight ? Icons.check_circle_rounded : isWrongSelected ? Icons.cancel_rounded : isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, color: color, size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(child: Text(entry.value, style: const TextStyle(fontSize: 13, height: 1.35))),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                          if (_checked)
                            Padding(
                              padding: const EdgeInsets.only(top: 5, bottom: 8),
                              child: InfoNote(
                                icon: _isCorrect ? Icons.check_circle_outline_rounded : Icons.lightbulb_outline_rounded,
                                text: _isCorrect
                                    ? 'To‘g‘ri! ${lesson.question.explanation}${_isCompleted ? ' Bu dars avval bajarilgan.' : ' +25 XP qo‘shildi.'}'
                                    : 'Yana urinib ko‘ring. ${lesson.question.explanation}',
                              ),
                            ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: _saving
                                  ? null
                                  : _checked && _isCorrect
                                      ? () => Navigator.of(context).pop()
                                      : _checkAnswer,
                              icon: _saving
                                  ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                  : Icon(_checked && _isCorrect ? Icons.check_rounded : Icons.task_alt_rounded),
                              label: Text(_checked && _isCorrect ? 'Darsni tugatish' : 'Javobni tekshirish'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExampleTile extends StatelessWidget {
  const _ExampleTile({required this.index, required this.text});
  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: AppTheme.mint.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(8)),
              child: Text('$index', style: const TextStyle(color: AppTheme.mint, fontWeight: FontWeight.w900, fontSize: 11)),
            ),
            const SizedBox(width: 11),
            Expanded(child: Text(text, style: const TextStyle(height: 1.45, fontSize: 13, fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}
