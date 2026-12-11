import 'package:flutter/material.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';
import 'ielts_types.dart';
import 'skill_practice_screen.dart';

class IeltsScreen extends StatefulWidget {
  const IeltsScreen({required this.state, super.key});
  final AppState state;

  @override
  State<IeltsScreen> createState() => _IeltsScreenState();
}

class _IeltsScreenState extends State<IeltsScreen> {
  bool _academic = true;

  void _openSkill(IeltsSkill skill) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => SkillPracticeScreen(
        state: widget.state,
        skill: skill,
        academic: _academic,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('IELTS tayyorgarligi', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                const Text('To‘rt ko‘nikmani original mashqlar bilan rivojlantiring.', style: TextStyle(color: AppTheme.muted)),
                const SizedBox(height: 17),
                GradientPanel(
                  colors: const [Color(0xFF272B69), Color(0xFF615CF4)],
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('SIZNING IELTS MAQSADINGIZ', style: TextStyle(color: Colors.white70, fontSize: 10, letterSpacing: 0.8, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 5),
                            Text('Band ${widget.state.targetBand}', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 5),
                            Text('Hozirgi ingliz tili: ${widget.state.currentLevel.code}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
                        child: const Icon(Icons.track_changes_rounded, color: Color(0xFFFFD76B), size: 30),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const InfoNote(text: 'Ushbu ilovadagi barcha IELTS baholari taxminiy, o‘quv maqsadidagi fikr-mulohazadir. Ular rasmiy IELTS imtihoni natijasi yoki sertifikati hisoblanmaydi.', icon: Icons.verified_user_outlined),
                const SizedBox(height: 18),
                const Text('Test turi', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 9),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Academic'), icon: Icon(Icons.school_outlined)),
                    ButtonSegment(value: false, label: Text('General Training'), icon: Icon(Icons.work_outline_rounded)),
                  ],
                  selected: {_academic},
                  onSelectionChanged: (value) => setState(() => _academic = value.first),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Ko‘nikmani tanlang', subtitle: 'Mashqlar natijangiz qurilmada saqlanadi'),
                const SizedBox(height: 13),
                ...IeltsSkill.values.map((skill) => Padding(
                      padding: const EdgeInsets.only(bottom: 11),
                      child: _IeltsModuleCard(skill: skill, academic: _academic, onTap: () => _openSkill(skill)),
                    )),
                const SizedBox(height: 10),
                GradientPanel(
                  colors: const [Color(0xFF188C7D), Color(0xFF27B89A)],
                  padding: const EdgeInsets.all(17),
                  onTap: () => _openSkill(IeltsSkill.listening),
                  child: Row(
                    children: [
                      const Icon(Icons.bolt_rounded, color: Color(0xFFFFE88A), size: 31),
                      const SizedBox(width: 11),
                      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Bugungi challenge', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)), SizedBox(height: 4), Text('Audio xabarni tinglang va 4 savolga javob bering', style: TextStyle(color: Colors.white70, fontSize: 12))])),
                      const Icon(Icons.arrow_forward_rounded, color: Colors.white),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Center(child: Text('Akademik va General mashqlar original o‘quv materiali asosida tuzilgan.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.muted))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IeltsModuleCard extends StatelessWidget {
  const _IeltsModuleCard({required this.skill, required this.academic, required this.onTap});
  final IeltsSkill skill;
  final bool academic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final detail = switch (skill) {
      IeltsSkill.reading => 'Matn, sarlavha moslashtirish, True/False/Not Given va vaqt bilan ishlash',
      IeltsSkill.listening => 'Audio, form/note completion, xarita va dictation mashqlari',
      IeltsSkill.writing => 'Task 1 va Task 2 · tuzilma va til bo‘yicha fikr-mulohaza',
      IeltsSkill.speaking => 'Part 1–3 · mikrofon, transkript va AI bilan tahlil',
    };
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(
            children: [
              IconBadge(icon: skill.icon, color: skill.color, size: 48),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(skill.label, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                        const SizedBox(width: 7),
                        Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3), decoration: BoxDecoration(color: skill.color.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(6)), child: Text(academic ? 'ACADEMIC' : 'GENERAL', style: TextStyle(color: skill.color, fontSize: 8, fontWeight: FontWeight.w900))),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(detail, style: const TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.35)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios_rounded, size: 16, color: skill.color),
            ],
          ),
        ),
      ),
    );
  }
}
