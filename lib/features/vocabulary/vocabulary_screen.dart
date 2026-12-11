import 'package:flutter/material.dart';

import '../../core/data/course_catalog.dart';
import '../../core/models/learning_models.dart';
import '../../core/services/speech_service.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';

class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({required this.state, super.key});
  final AppState state;

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  final SpeechService _speech = SpeechService();
  String _filter = 'Bugungi';
  int _index = 0;
  bool _revealed = false;
  bool _speaking = false;

  List<VocabularyWord> get _words {
    switch (_filter) {
      case 'Takrorlash':
        return widget.state.dueWords;
      case 'Sevimlilar':
        return CourseCatalog.words.where((word) => widget.state.favoriteWords.contains(word.id)).toList();
      case 'Barchasi':
        return CourseCatalog.words;
      default:
        return widget.state.todayWords;
    }
  }

  VocabularyWord? get _currentWord {
    final words = _words;
    if (words.isEmpty) return null;
    final safeIndex = _index % words.length;
    return words[safeIndex];
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  void _changeFilter(String filter) {
    setState(() {
      _filter = filter;
      _index = 0;
      _revealed = false;
    });
  }

  Future<void> _speak(String text) async {
    setState(() => _speaking = true);
    try {
      await _speech.speak(text);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Talaffuzni o‘qish uchun qurilmadagi English TTS ovozini yoqing.')));
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  Future<void> _review(bool remembered) async {
    final word = _currentWord;
    if (word == null) return;
    await widget.state.reviewWord(word, remembered: remembered);
    if (!mounted) return;
    setState(() {
      final remaining = _words.length;
      _index = remaining == 0 ? 0 : (_index + 1) % remaining;
      _revealed = false;
    });
  }

  void _selectWord(VocabularyWord word) {
    setState(() {
      _filter = 'Barchasi';
      _index = CourseCatalog.words.indexOf(word);
      _revealed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final word = _currentWord;
    final progress = word == null ? null : widget.state.reviewProgress[word.id];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lug‘at'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: Text('${widget.state.masteredWordCount} yodlangan', style: const TextStyle(color: AppTheme.muted, fontSize: 11, fontWeight: FontWeight.w600))),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('So‘z boyligingizni oshiring', style: TextStyle(color: AppTheme.muted, height: 1.45)),
                  const SizedBox(height: 15),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: ['Bugungi', 'Takrorlash', 'Sevimlilar', 'Barchasi'].map((filter) => ChoiceChip(
                      label: Text(filter),
                      selected: _filter == filter,
                      onSelected: (_) => _changeFilter(filter),
                      avatar: filter == 'Takrorlash' ? const Icon(Icons.replay_rounded, size: 15) : null,
                    )).toList(),
                  ),
                  const SizedBox(height: 15),
                  if (word == null)
                    Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(children: [const Icon(Icons.bookmark_border_rounded, size: 38, color: AppTheme.muted), const SizedBox(height: 9), Text(_filter == 'Sevimlilar' ? 'Hozircha sevimli so‘z yo‘q.' : 'Bu bo‘limda hozircha so‘z yo‘q.', style: const TextStyle(fontWeight: FontWeight.w700)), const SizedBox(height: 6), const Text('Barchasi bo‘limidan so‘z tanlang yoki yulduzchani bosing.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 12))]))),
                  if (word != null) ...[
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: Theme.of(context).brightness == Brightness.dark ? const [Color(0xFF292F4A), Color(0xFF242845)] : const [Color(0xFFF0F0FF), Color(0xFFF6FBFF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Text('${word.levelCode}  ·  ${(_index % _words.length) + 1}/${_words.length}', style: const TextStyle(color: AppTheme.muted, fontSize: 11, fontWeight: FontWeight.w700)),
                                    const Spacer(),
                                    IconButton(
                                      tooltip: widget.state.favoriteWords.contains(word.id) ? 'Sevimlilardan olib tashlash' : 'Sevimliga qo‘shish',
                                      onPressed: () => widget.state.toggleFavorite(word),
                                      icon: Icon(widget.state.favoriteWords.contains(word.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: widget.state.favoriteWords.contains(word.id) ? const Color(0xFFE56B84) : AppTheme.muted),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(word.english, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: 0.2)),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(word.pronunciation, style: const TextStyle(color: AppTheme.muted, fontSize: 13)),
                                    const SizedBox(width: 5),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: _speaking ? null : () => _speak(word.english),
                                      icon: Icon(_speaking ? Icons.volume_up_rounded : Icons.play_circle_fill_rounded, color: AppTheme.brand, size: 24),
                                    ),
                                  ],
                                ),
                                AnimatedCrossFade(
                                  duration: const Duration(milliseconds: 220),
                                  crossFadeState: _revealed ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                                  firstChild: Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: TextButton.icon(onPressed: () => setState(() => _revealed = true), icon: const Icon(Icons.visibility_rounded, size: 17), label: const Text('Tarjimani ko‘rish')),
                                  ),
                                  secondChild: Column(
                                    children: [
                                      const SizedBox(height: 8),
                                      Text(word.uzbek, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.brand, fontSize: 19, fontWeight: FontWeight.w900)),
                                      const SizedBox(height: 12),
                                      Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(14)), child: Text(word.example, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, height: 1.45, fontStyle: FontStyle.italic))),
                                      if (word.synonyms.isNotEmpty || word.antonyms.isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        Wrap(
                                          alignment: WrapAlignment.center,
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: [
                                            ...word.synonyms.map((item) => Chip(avatar: const Icon(Icons.swap_horiz_rounded, size: 14), label: Text(item), visualDensity: VisualDensity.compact)),
                                            ...word.antonyms.map((item) => Chip(avatar: const Icon(Icons.compare_arrows_rounded, size: 14), label: Text(item), visualDensity: VisualDensity.compact)),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                if (progress?.nextReview != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Text(progress!.mastered ? 'Mustahkamlangan · 30 kunlik interval' : 'Keyingi takrorlash: ${_formatDate(progress.nextReview!)}', style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
                                  ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _revealed ? () => _review(false) : () => setState(() => _revealed = true),
                                        icon: const Icon(Icons.replay_rounded, size: 17),
                                        label: Text(_revealed ? 'Takrorlayman' : 'Ko‘rish'),
                                      ),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: _revealed ? () => _review(true) : () => setState(() => _revealed = true),
                                        icon: const Icon(Icons.check_rounded, size: 17),
                                        label: Text(_revealed ? 'Esimda bor' : 'Javobni ochish'),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(child: _VocabStat(label: 'Bugun', value: '${widget.state.todayWords.length}', icon: Icons.today_rounded, color: AppTheme.brand)),
                      const SizedBox(width: 9),
                      Expanded(child: _VocabStat(label: 'Takrorlash', value: '${widget.state.dueWords.length}', icon: Icons.replay_rounded, color: const Color(0xFFF08C4A))),
                      const SizedBox(width: 9),
                      Expanded(child: _VocabStat(label: 'Sevimli', value: '${widget.state.favoriteWordCount}', icon: Icons.favorite_rounded, color: const Color(0xFFE56B84))),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Card(
                    child: ExpansionTile(
                      leading: const Icon(Icons.list_alt_rounded, color: AppTheme.brand),
                      title: const Text('So‘zlar ro‘yxati', style: TextStyle(fontWeight: FontWeight.w800)),
                      subtitle: Text('${CourseCatalog.words.length} original so‘z · barcha darajalar', style: const TextStyle(fontSize: 11, color: AppTheme.muted)),
                      children: CourseCatalog.words.map((item) => ListTile(
                        onTap: () => _selectWord(item),
                        title: Text(item.english, style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text('${item.uzbek} · ${item.levelCode}', style: const TextStyle(fontSize: 12)),
                        trailing: widget.state.favoriteWords.contains(item.id) ? const Icon(Icons.favorite_rounded, color: Color(0xFFE56B84), size: 18) : const Icon(Icons.chevron_right_rounded),
                      )).toList(),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const InfoNote(text: 'Interval takrorlash: so‘zni bilmasangiz ertaga, eslasangiz esa asta-sekin uzoqroq oraliqda qaytadi. Bu o‘quv yordamchisi, natijalar qurilmangizda saqlanadi.'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) => '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
}

class _VocabStat extends StatelessWidget {
  const _VocabStat({required this.label, required this.value, required this.icon, required this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 7),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            Text(label, style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
