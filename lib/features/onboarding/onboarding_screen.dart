import 'package:flutter/material.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.state, super.key});

  final AppState state;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  final TextEditingController _nameController = TextEditingController();
  int _page = 0;
  String _goal = '7.0';

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    if (_page < 2) {
      await _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await widget.state.finishOnboarding(
      name: _nameController.text,
      goal: _goal,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _page == 2;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF6F6FF), Color(0xFFF9FBFF), Color(0xFFEEF9F7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                child: Row(
                  children: [
                    const _BrandLockup(),
                    const Spacer(),
                    TextButton(
                      onPressed: () => widget.state.finishOnboarding(),
                      child: const Text('O‘tkazib yuborish'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView(
                  controller: _controller,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (index) => setState(() => _page = index),
                  children: [
                    _IntroPage(
                      icon: Icons.auto_awesome_rounded,
                      eyebrow: 'SIZNING SHAXSIY ENGLISH COACHINGIZ',
                      title: 'Ingliz tilini\nishon bilan o‘rganing',
                      description: 'Noldan C2 gacha bosqichma-bosqich darslar, '
                          'har kuni oz-ozdan mashq va IELTS uchun aniq reja.',
                      accent: AppTheme.brand,
                      visual: const _LevelJourney(),
                    ),
                    _IntroPage(
                      icon: Icons.psychology_alt_rounded,
                      eyebrow: 'SIZGA MOS SUR’ATDA',
                      title: 'O‘rganing. Mashq qiling.\nNatijani ko‘ring.',
                      description: 'So‘zlarni interval bilan takrorlang, '
                          'ko‘nikmalarni sinang va AI ustozdan tushunarli fikr oling.',
                      accent: AppTheme.mint,
                      visual: const _FeatureTiles(),
                    ),
                    _GoalPage(
                      nameController: _nameController,
                      goal: _goal,
                      onGoalChanged: (value) => setState(() => _goal = value),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 26),
                child: Row(
                  children: [
                    Row(
                      children: List.generate(
                        3,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.only(right: 6),
                          width: _page == index ? 24 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: _page == index ? AppTheme.brand : const Color(0xFFD5D8E5),
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 164,
                      child: FilledButton.icon(
                        onPressed: _continue,
                        icon: Icon(isLastPage ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded, size: 18),
                        label: Text(isLastPage ? 'Boshlash' : 'Davom etish'),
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

class _BrandLockup extends StatelessWidget {
  const _BrandLockup();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppTheme.brand, Color(0xFF8580FF)]),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.school_rounded, color: Colors.white, size: 21),
        ),
        const SizedBox(width: 10),
        const Text('IELTS MASTER AI', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 0.2)),
      ],
    );
  }
}

class _IntroPage extends StatelessWidget {
  const _IntroPage({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.accent,
    required this.visual,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String description;
  final Color accent;
  final Widget visual;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 24, 26, 10),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                width: width < 380 ? 238 : 280,
                height: width < 380 ? 218 : 255,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.75),
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: const [BoxShadow(color: Color(0x102B3A6B), blurRadius: 30, offset: Offset(0, 12))],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(top: 22, right: 23, child: Icon(Icons.auto_awesome, color: accent.withValues(alpha: 0.45), size: 21)),
                    Positioned(bottom: 24, left: 22, child: Icon(Icons.circle, color: accent.withValues(alpha: 0.15), size: 18)),
                    visual,
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 16, color: accent),
                  const SizedBox(width: 7),
                  Text(eyebrow, style: TextStyle(color: accent, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                ],
              ),
              const SizedBox(height: 13),
              Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, height: 1.08)),
              const SizedBox(height: 14),
              Text(description, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppTheme.muted, height: 1.55)),
            ],
          ),
        ),
      ),
    );
  }
}

class _LevelJourney extends StatelessWidget {
  const _LevelJourney();

  @override
  Widget build(BuildContext context) {
    const levels = ['Pre-A1', 'A1', 'A2', 'B1', 'B2', 'C1', 'C2'];
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(color: AppTheme.brand, borderRadius: BorderRadius.circular(24), boxShadow: const [BoxShadow(color: Color(0x405B57F2), blurRadius: 22, offset: Offset(0, 9))]),
          child: const Icon(Icons.school_rounded, color: Colors.white, size: 36),
        ),
        const SizedBox(height: 19),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: levels.map((level) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(color: level == 'A1' ? AppTheme.brand : const Color(0xFFF0F1FF), borderRadius: BorderRadius.circular(12)),
            child: Text(level, style: TextStyle(color: level == 'A1' ? Colors.white : AppTheme.brand, fontWeight: FontWeight.w800, fontSize: 12)),
          )).toList(),
        ),
        const SizedBox(height: 10),
        const Text('BIR QADAMDAN BOSHLANG', style: TextStyle(fontSize: 9, letterSpacing: 1, fontWeight: FontWeight.w800, color: AppTheme.muted)),
      ],
    );
  }
}

class _FeatureTiles extends StatelessWidget {
  const _FeatureTiles();

  @override
  Widget build(BuildContext context) {
    const features = [
      (Icons.auto_awesome_rounded, 'AI ustoz', Color(0xFF5B57F2)),
      (Icons.style_rounded, 'Flashcards', Color(0xFF27B89A)),
      (Icons.headphones_rounded, 'IELTS', Color(0xFFFF9B55)),
      (Icons.insights_rounded, 'Progress', Color(0xFF4B9FF4)),
    ];
    return Padding(
      padding: const EdgeInsets.all(26),
      child: GridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        children: features.map((feature) => Container(
          decoration: BoxDecoration(color: feature.$3.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(20)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(feature.$1, color: feature.$3, size: 31),
              const SizedBox(height: 8),
              Text(feature.$2, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        )).toList(),
      ),
    );
  }
}

class _GoalPage extends StatelessWidget {
  const _GoalPage({required this.nameController, required this.goal, required this.onGoalChanged});

  final TextEditingController nameController;
  final String goal;
  final ValueChanged<String> onGoalChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 30, 26, 12),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(color: AppTheme.mint.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(27)),
                child: const Icon(Icons.flag_rounded, color: AppTheme.mint, size: 40),
              ),
              const SizedBox(height: 22),
              Text('Maqsadingizni belgilang', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 9),
              const Text('Reja sizga mos bo‘lishi uchun qisqacha tanishtiring. Bu ma’lumotni keyin o‘zgartirishingiz mumkin.', style: TextStyle(color: AppTheme.muted, height: 1.5)),
              const SizedBox(height: 25),
              TextField(
                controller: nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Ismingiz', hintText: 'Masalan, Aziza', prefixIcon: Icon(Icons.person_outline_rounded)),
              ),
              const SizedBox(height: 17),
              DropdownButtonFormField<String>(
                initialValue: goal,
                decoration: const InputDecoration(labelText: 'IELTS maqsad bandi', prefixIcon: Icon(Icons.track_changes_rounded)),
                items: const ['6.0', '6.5', '7.0', '7.5', '8.0', '8.5'].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                onChanged: (value) {
                  if (value != null) onGoalChanged(value);
                },
              ),
              const SizedBox(height: 18),
              const Text('Tavsiya: kuniga 20 daqiqa — muntazamlik muhim.', style: TextStyle(color: AppTheme.muted, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
