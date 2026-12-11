import 'package:flutter/material.dart';

import '../../core/models/learning_models.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';

class LevelExamScreen extends StatefulWidget {
  const LevelExamScreen({required this.state, required this.level, super.key});

  final AppState state;
  final CourseLevel level;

  @override
  State<LevelExamScreen> createState() => _LevelExamScreenState();
}

class _LevelExamScreenState extends State<LevelExamScreen> {
  final Map<int, int> _answers = {};
  bool _submitted = false;
  bool? _passed;
  int _score = 0;

  Future<void> _submit() async {
    if (_answers.length < widget.level.finalExam.length) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Davom etishdan oldin barcha savollarga javob bering.')));
      return;
    }
    final score = widget.level.finalExam.asMap().entries.where((entry) => _answers[entry.key] == entry.value.correctIndex).length;
    final passed = await widget.state.completeLevelExam(widget.level, score, widget.level.finalExam.length);
    if (!mounted) return;
    setState(() {
      _submitted = true;
      _passed = passed;
      _score = score;
    });
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.level.finalExam;
    final percentage = questions.isEmpty ? 0 : (_score * 100 / questions.length).round();
    return Scaffold(
      appBar: AppBar(title: Text('${widget.level.code} yakuniy imtihon')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 35),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GradientPanel(
                    colors: const [Color(0xFF2F3372), Color(0xFF615CF4)],
                    child: Row(
                      children: [
                        const Icon(Icons.workspace_premium_rounded, color: Color(0xFFFFD76B), size: 38),
                        const SizedBox(width: 13),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${widget.level.code} · yakuniy sinov', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)), const SizedBox(height: 4), const Text('Keyingi bosqichni ochish uchun kamida 80% oling.', style: TextStyle(color: Colors.white70, fontSize: 12))])),
                      ],
                    ),
                  ),
                  const SizedBox(height: 21),
                  ...questions.asMap().entries.map((entry) {
                    final index = entry.key;
                    final question = entry.value;
                    final selected = _answers[index];
                    final isCorrect = selected == question.correctIndex;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('SAVOL ${index + 1}', style: const TextStyle(color: AppTheme.brand, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1)),
                              const SizedBox(height: 8),
                              Text(question.prompt, style: const TextStyle(fontWeight: FontWeight.w800, height: 1.4)),
                              const SizedBox(height: 12),
                              ...question.options.asMap().entries.map((optionEntry) {
                                final optionIndex = optionEntry.key;
                                final isSelected = selected == optionIndex;
                                final showCorrect = _submitted && optionIndex == question.correctIndex;
                                final showWrong = _submitted && isSelected && !isCorrect;
                                final color = showCorrect ? AppTheme.mint : showWrong ? const Color(0xFFE26D6D) : isSelected ? AppTheme.brand : Theme.of(context).dividerColor;
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 7),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(13),
                                    onTap: _submitted ? null : () => setState(() => _answers[index] = optionIndex),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 180),
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: isSelected || showCorrect ? 0.09 : 0),
                                        borderRadius: BorderRadius.circular(13),
                                        border: Border.all(color: color.withValues(alpha: isSelected || showCorrect ? 0.7 : 0.25)),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(showCorrect ? Icons.check_circle_rounded : showWrong ? Icons.cancel_rounded : isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, color: color, size: 19),
                                          const SizedBox(width: 10),
                                          Expanded(child: Text(optionEntry.value, style: const TextStyle(fontSize: 13, height: 1.3))),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }),
                              if (_submitted)
                                Padding(
                                  padding: const EdgeInsets.only(top: 5),
                                  child: Text(question.explanation, style: const TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.4)),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  if (_submitted)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: InfoNote(
                        icon: _passed == true ? Icons.celebration_rounded : Icons.lightbulb_outline_rounded,
                        text: _passed == true
                            ? widget.level.code == 'C2'
                                ? 'Natija: $_score/${questions.length} ($percentage%). Ajoyib — C2 bosqichini muvaffaqiyatli yakunladingiz!'
                                : 'Natija: $_score/${questions.length} ($percentage%). Tabriklaymiz — keyingi daraja ochildi!'
                            : 'Natija: $_score/${questions.length} ($percentage%). Keyingi darajani ochish uchun 80% kerak. Darslarni qaytaring va yana urinib ko‘ring.',
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _submitted ? () => Navigator.of(context).pop() : _submit,
                      icon: Icon(_submitted ? Icons.check_rounded : Icons.fact_check_rounded),
                      label: Text(_submitted ? 'Tugatish' : 'Javoblarni tekshirish'),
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
