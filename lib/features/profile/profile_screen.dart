import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';
import '../authentication/auth_screen.dart';
import '../vocabulary/vocabulary_screen.dart';
import 'leaderboard_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.state, super.key});
  final AppState state;

  Future<void> _chooseGoal(BuildContext context) async {
    final options = ['6.0', '6.5', '7.0', '7.5', '8.0', '8.5'];
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Maqsad bandi', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              const Text('Tayyorgarlik rejangiz uchun mo‘ljal tanlang.', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
              const SizedBox(height: 14),
              Wrap(spacing: 9, runSpacing: 8, children: options.map((value) => ChoiceChip(label: Text(value), selected: value == state.targetBand, onSelected: (_) => Navigator.pop(context, value))).toList()),
            ],
          ),
        ),
      ),
    );
    if (selected != null) await state.setTargetBand(selected);
  }

  Future<void> _chooseDailyGoal(BuildContext context) async {
    const options = [10, 15, 20, 30, 45, 60];
    final selected = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kunlik maqsad', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              const Text('Har kuni qancha vaqt o‘rganishni rejalashtirasiz?', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
              const SizedBox(height: 14),
              Wrap(spacing: 9, runSpacing: 8, children: options.map((value) => ChoiceChip(label: Text('$value daqiqa'), selected: value == state.dailyGoalMinutes, onSelected: (_) => Navigator.pop(context, value))).toList()),
            ],
          ),
        ),
      ),
    );
    if (selected != null) await state.setDailyGoal(selected);
  }

  Future<void> _signOut(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hisobdan chiqasizmi?'),
        content: const Text('Mehmon rejimida bu qurilmadagi darslar saqlanib qoladi.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Bekor qilish')), FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Chiqish'))],
      ),
    );
    if (confirm == true) await state.signOut();
  }

  void _openAuth(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AuthScreen(state: state)));
  }

  void _openVocabulary(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => VocabularyScreen(state: state)));
  }

  void _openLeaderboard(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => LeaderboardScreen(state: state)));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = state.themeMode == ThemeMode.dark;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 110),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Profil va sozlamalar', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 6),
                const Text('Maqsadlaringizni va o‘quv progressini boshqaring.', style: TextStyle(color: AppTheme.muted)),
                const SizedBox(height: 17),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(17),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.brand, Color(0xFF8A83FF)]), borderRadius: BorderRadius.circular(20)),
                          child: Text(state.displayName.isEmpty ? 'D' : state.displayName.substring(0, 1).toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
                        ),
                        const SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(state.displayName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                              const SizedBox(height: 3),
                              Text(state.isSignedIn ? (state.accountEmail ?? 'Hisob ulandi') : 'Mehmon rejimi · faqat shu qurilmada', style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                            ],
                          ),
                        ),
                        if (state.isSignedIn)
                          IconButton(onPressed: () => _signOut(context), tooltip: 'Hisobdan chiqish', icon: const Icon(Icons.logout_rounded, color: AppTheme.muted))
                        else
                          FilledButton.tonal(onPressed: () => _openAuth(context), child: const Text('Kirish')),
                      ],
                    ),
                  ),
                ),
                if (!state.isSignedIn) ...[
                  const SizedBox(height: 12),
                  const InfoNote(text: 'Hisob yaratsangiz progress, so‘zlar va test natijalari Supabase bazasiga sinxronlanadi. Mehmon sifatida ilova lokal ishlaydi.', icon: Icons.cloud_sync_outlined),
                ],
                const SizedBox(height: 21),
                const SectionHeader(title: 'O‘quv statistikasi'),
                const SizedBox(height: 11),
                LayoutBuilder(builder: (context, constraints) {
                  final cardWidth = (constraints.maxWidth - 10) / 2;
                  return Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      SizedBox(width: cardWidth, child: _ProfileStat(icon: Icons.bolt_rounded, color: const Color(0xFFFFA545), label: 'Jami XP', value: '${state.xp}')),
                      SizedBox(width: cardWidth, child: _ProfileStat(icon: Icons.local_fire_department_rounded, color: const Color(0xFFEF6E65), label: 'Streak', value: '${state.streakDays} kun')),
                      SizedBox(width: cardWidth, child: _ProfileStat(icon: Icons.menu_book_rounded, color: AppTheme.brand, label: 'Bajarilgan dars', value: '${state.totalCompletedLessons}')),
                      SizedBox(width: cardWidth, child: _ProfileStat(icon: Icons.style_rounded, color: AppTheme.mint, label: 'Yodlangan so‘z', value: '${state.masteredWordCount}')),
                    ],
                  );
                }),
                const SizedBox(height: 22),
                const SectionHeader(title: 'O‘quv tarixi', subtitle: 'So‘nggi mashg‘ulotlaringiz'),
                const SizedBox(height: 10),
                Card(
                  child: state.studyHistory.isEmpty
                      ? const ListTile(
                          leading: Icon(Icons.history_rounded, color: AppTheme.muted),
                          title: Text('Hozircha tarix yo‘q', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          subtitle: Text('Dars yoki mashq bajarganingizdan keyin bu yerda ko‘rinadi.', style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                        )
                      : Column(
                          children: state.studyHistory.take(5).toList().asMap().entries.map((entry) {
                            final item = entry.value;
                            return Column(
                              children: [
                                ListTile(
                                  leading: IconBadge(
                                    icon: item.title.toLowerCase().contains('dars') ? Icons.menu_book_rounded : Icons.fact_check_rounded,
                                    color: item.title.toLowerCase().contains('muvaffaqiyatli') ? AppTheme.mint : AppTheme.brand,
                                    size: 39,
                                  ),
                                  title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                                  subtitle: Text('${item.detail} · ${_formatHistoryDate(item.occurredAt)}', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
                                ),
                                if (entry.key < state.studyHistory.take(5).length - 1) const Divider(height: 1, indent: 64, endIndent: 15),
                              ],
                            );
                          }).toList(),
                        ),
                ),
                const SizedBox(height: 22),
                const SectionHeader(title: 'Maqsadlar'),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        onTap: () => _chooseGoal(context),
                        leading: const IconBadge(icon: Icons.track_changes_rounded, color: AppTheme.brand, size: 41),
                        title: const Text('IELTS maqsad bandi', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: Text('Band ${state.targetBand}', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                      const Divider(height: 1, indent: 15, endIndent: 15),
                      ListTile(
                        onTap: () => _chooseDailyGoal(context),
                        leading: const IconBadge(icon: Icons.flag_rounded, color: AppTheme.mint, size: 41),
                        title: const Text('Kunlik o‘quv maqsadi', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: Text('${state.dailyGoalMinutes} daqiqa · bugun ${state.studyMinutesToday} daqiqa', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                      const Divider(height: 1, indent: 15, endIndent: 15),
                      ListTile(
                        onTap: () => _openVocabulary(context),
                        leading: const IconBadge(icon: Icons.favorite_rounded, color: Color(0xFFE56B84), size: 41),
                        title: const Text('Saqlangan so‘zlar', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: Text('${state.favoriteWordCount} ta sevimli so‘z', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 11),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        onTap: () => _openLeaderboard(context),
                        leading: const IconBadge(icon: Icons.leaderboard_rounded, color: Color(0xFFFFA545), size: 41),
                        title: const Text('Reyting jadvali', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: Text('${state.leaderboardEntries.length} nafar ixtiyoriy ishtirokchi', style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
                        trailing: const Icon(Icons.chevron_right_rounded),
                      ),
                      const Divider(height: 1, indent: 15, endIndent: 15),
                      SwitchListTile(
                        value: state.leaderboardOptIn,
                        onChanged: state.isSignedIn ? (value) => state.setLeaderboardOptIn(value) : null,
                        secondary: const IconBadge(icon: Icons.privacy_tip_outlined, color: AppTheme.brand, size: 41),
                        title: const Text('Reytingda qatnashish', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: Text(state.isSignedIn ? 'Faqat ism, XP va daraja ko‘rinadi' : 'Qatnashish uchun hisobga kiring', style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 21),
                const SectionHeader(title: 'Yutuqlar'),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      _AchievementRow(icon: Icons.rocket_launch_rounded, title: 'Birinchi qadam', description: 'Birinchi darsni yakunlang', unlocked: state.totalCompletedLessons >= 1),
                      const Divider(height: 1, indent: 65, endIndent: 15),
                      _AchievementRow(icon: Icons.local_fire_department_rounded, title: 'Muntazamlik', description: '3 kunlik streak', unlocked: state.streakDays >= 3),
                      const Divider(height: 1, indent: 65, endIndent: 15),
                      _AchievementRow(icon: Icons.style_rounded, title: 'So‘z ustasi', description: '10 ta so‘zni mustahkamlang', unlocked: state.masteredWordCount >= 10),
                    ],
                  ),
                ),
                const SizedBox(height: 21),
                const SectionHeader(title: 'Ilova sozlamalari'),
                const SizedBox(height: 10),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        value: isDark,
                        onChanged: (value) => state.setThemeMode(value ? ThemeMode.dark : ThemeMode.light),
                        secondary: IconBadge(icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded, color: const Color(0xFF7F75D9), size: 40),
                        title: const Text('Tungi rejim', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: const Text('Interfeys ranglarini almashtirish', style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                      ),
                      const Divider(height: 1, indent: 15, endIndent: 15),
                      ListTile(
                        leading: const IconBadge(icon: Icons.cloud_done_outlined, color: AppTheme.mint, size: 40),
                        title: const Text('Backend holati', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: Text(AppConfig.hasSupabase ? 'Supabase URL va public key ulangan' : 'Offline rejim · Supabase sozlanmagan', style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                        trailing: Icon(AppConfig.hasSupabase ? Icons.check_circle_rounded : Icons.info_outline_rounded, color: AppConfig.hasSupabase ? AppTheme.mint : AppTheme.muted),
                      ),
                      const Divider(height: 1, indent: 15, endIndent: 15),
                      const ListTile(
                        leading: IconBadge(icon: Icons.translate_rounded, color: AppTheme.brand, size: 40),
                        title: Text('Interfeys: O‘zbekcha', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        subtitle: Text('O‘rganiladigan til: English', style: TextStyle(color: AppTheme.muted, fontSize: 11)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),
                const InfoNote(text: 'IELTS bandlari va AI tavsiyalari faqat o‘quv uchun taxminiy. Rasmiy imtihon natijasi emas. IELTS nomi tegishli tashkilotlarning savdo belgisi; ushbu ilova ularga aloqador emas.'),
                const SizedBox(height: 14),
                Center(child: Text('IELTS MASTER AI · 1.0.0', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.muted))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.icon, required this.color, required this.label, required this.value});
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            IconBadge(icon: icon, color: color, size: 39),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)), Text(label, style: const TextStyle(color: AppTheme.muted, fontSize: 10))])),
          ],
        ),
      ),
    );
  }
}

class _AchievementRow extends StatelessWidget {
  const _AchievementRow({required this.icon, required this.title, required this.description, required this.unlocked});
  final IconData icon;
  final String title;
  final String description;
  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(width: 42, height: 42, alignment: Alignment.center, decoration: BoxDecoration(color: unlocked ? const Color(0xFFFFF1D4) : const Color(0xFFF1F2F6), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: unlocked ? const Color(0xFFEC9A27) : AppTheme.muted, size: 21)),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: unlocked ? null : AppTheme.muted)),
      subtitle: Text(description, style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
      trailing: Icon(unlocked ? Icons.check_circle_rounded : Icons.lock_outline_rounded, color: unlocked ? AppTheme.mint : AppTheme.muted, size: 19),
    );
  }
}

String _formatHistoryDate(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}.${value.month.toString().padLeft(2, '0')} · ${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
