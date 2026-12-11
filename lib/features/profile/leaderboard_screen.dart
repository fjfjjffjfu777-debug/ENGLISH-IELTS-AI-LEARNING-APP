import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({required this.state, super.key});
  final AppState state;

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _loading = false;

  Future<void> _refresh() async {
    setState(() => _loading = true);
    await widget.state.refreshLeaderboard();
    if (mounted) setState(() => _loading = false);
  }

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final entries = widget.state.leaderboardEntries;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reyting jadvali'),
        actions: [IconButton(onPressed: _loading ? null : _refresh, tooltip: 'Yangilash', icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.refresh_rounded))],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GradientPanel(
                    colors: const [Color(0xFF34346F), Color(0xFF6B66E8)],
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD76B), size: 37),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('O‘rganuvchilar reytingi', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)), const SizedBox(height: 4), Text('XP to‘plang, muntazam o‘qing va maqsadingizga yaqinlashing.', style: TextStyle(color: Colors.white.withValues(alpha: 0.76), fontSize: 11, height: 1.4))])),
                      ],
                    ),
                  ),
                  const SizedBox(height: 13),
                  const InfoNote(text: 'Reytingda faqat ishtirok etishga rozilik bergan foydalanuvchilarning ko‘rsatiladigan ismi, XP va darajasi chiqadi. Email yoki foydalanuvchi ID ko‘rsatilmaydi.', icon: Icons.privacy_tip_outlined),
                  if (!AppConfig.hasSupabase) ...[
                    const SizedBox(height: 13),
                    const InfoNote(text: 'Global jadvalni yoqish uchun Supabase URL va public key sozlanishi kerak. Hozircha o‘z XP ko‘rsatkichingiz Profil sahifasida saqlanadi.', icon: Icons.cloud_off_rounded),
                  ],
                  const SizedBox(height: 20),
                  if (entries.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          children: [
                            const Icon(Icons.leaderboard_outlined, size: 43, color: AppTheme.muted),
                            const SizedBox(height: 10),
                            const Text('Reyting hozircha bo‘sh', style: TextStyle(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 5),
                            const Text('Hisob ochib, Profil sozlamalaridan ommaviy reytingga qo‘shilishga rozilik bering.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.45)),
                            if (_loading) const Padding(padding: EdgeInsets.only(top: 12), child: CircularProgressIndicator()),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    if (entries.length >= 3)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Expanded(child: _PodiumCard(rank: 2, name: _name(entries[1]), xp: _xp(entries[1]), color: const Color(0xFF9CA6BC), height: 98)),
                            const SizedBox(width: 8),
                            Expanded(child: _PodiumCard(rank: 1, name: _name(entries[0]), xp: _xp(entries[0]), color: const Color(0xFFFFBD45), height: 126)),
                            const SizedBox(width: 8),
                            Expanded(child: _PodiumCard(rank: 3, name: _name(entries[2]), xp: _xp(entries[2]), color: const Color(0xFFCD8B62), height: 84)),
                          ],
                        ),
                      ),
                    const SectionHeader(title: 'Top o‘rganuvchilar', subtitle: 'Eng ko‘p XP bo‘yicha'),
                    const SizedBox(height: 10),
                    Card(
                      child: Column(
                        children: entries.asMap().entries.map((entry) {
                          final index = entry.key;
                          final data = entry.value;
                          final isMe = widget.state.isSignedIn && widget.state.leaderboardOptIn && _name(data) == widget.state.displayName;
                          return Column(
                            children: [
                              ListTile(
                                leading: Container(width: 38, height: 38, alignment: Alignment.center, decoration: BoxDecoration(color: index < 3 ? const Color(0xFFFFF3DA) : const Color(0xFFF0F1F6), borderRadius: BorderRadius.circular(13)), child: Text('${index + 1}', style: TextStyle(color: index < 3 ? const Color(0xFFC08A28) : AppTheme.muted, fontWeight: FontWeight.w900))),
                                title: Text('${_name(data)}${isMe ? ' · Siz' : ''}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                                subtitle: Text('${data['level_code'] ?? 'Pre-A1'} daraja', style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
                                trailing: Text('${_xp(data)} XP', style: const TextStyle(color: AppTheme.brand, fontWeight: FontWeight.w900, fontSize: 12)),
                              ),
                              if (index != entries.length - 1) const Divider(height: 1, indent: 62, endIndent: 15),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 15),
                  const InfoNote(text: 'Reyting faqat o‘quv motivatsiyasi uchun. XP natijasi IELTS balli bilan bog‘liq emas.'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _name(Map<String, dynamic> row) => row['display_name'] as String? ?? 'O‘rganuvchi';
  int _xp(Map<String, dynamic> row) => (row['xp'] as num?)?.toInt() ?? 0;
}

class _PodiumCard extends StatelessWidget {
  const _PodiumCard({required this.rank, required this.name, required this.xp, required this.color, required this.height});
  final int rank;
  final String name;
  final int xp;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.emoji_events_rounded, color: color, size: rank == 1 ? 28 : 22),
              const SizedBox(height: 5),
              Text('#$rank', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11)),
              const SizedBox(height: 4),
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11)),
              Text('$xp XP', style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }
}
