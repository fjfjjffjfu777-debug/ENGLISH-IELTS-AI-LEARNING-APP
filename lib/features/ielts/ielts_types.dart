import 'package:flutter/material.dart';

enum IeltsSkill { reading, listening, writing, speaking }

extension IeltsSkillDetails on IeltsSkill {
  String get label => switch (this) {
        IeltsSkill.reading => 'Reading',
        IeltsSkill.listening => 'Listening',
        IeltsSkill.writing => 'Writing',
        IeltsSkill.speaking => 'Speaking',
      };

  String get uzbekLabel => switch (this) {
        IeltsSkill.reading => 'O‘qish',
        IeltsSkill.listening => 'Tinglash',
        IeltsSkill.writing => 'Yozish',
        IeltsSkill.speaking => 'Gapirish',
      };

  IconData get icon => switch (this) {
        IeltsSkill.reading => Icons.menu_book_rounded,
        IeltsSkill.listening => Icons.headphones_rounded,
        IeltsSkill.writing => Icons.edit_note_rounded,
        IeltsSkill.speaking => Icons.mic_rounded,
      };

  Color get color => switch (this) {
        IeltsSkill.reading => const Color(0xFF5B57F2),
        IeltsSkill.listening => const Color(0xFF259B92),
        IeltsSkill.writing => const Color(0xFFF08C4A),
        IeltsSkill.speaking => const Color(0xFF4C91E8),
      };
}
