import 'dart:async';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/data/course_catalog.dart';
import '../../core/models/learning_models.dart';
import '../../core/services/speech_service.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';
import 'ielts_types.dart';

class SkillPracticeScreen extends StatefulWidget {
  const SkillPracticeScreen({
    required this.state,
    required this.skill,
    this.academic = true,
    super.key,
  });

  final AppState state;
  final IeltsSkill skill;
  final bool academic;

  @override
  State<SkillPracticeScreen> createState() => _SkillPracticeScreenState();
}

class _SkillPracticeScreenState extends State<SkillPracticeScreen> {
  final Map<int, int> _answers = {};
  final TextEditingController _writingController = TextEditingController();
  final TextEditingController _dictationController = TextEditingController();
  final TextEditingController _transcriptController = TextEditingController();
  final SpeechService _speaker = SpeechService();
  final SpeechToText _recognizer = SpeechToText();
  final List<String> _speakingPrompts = const [
    'What do you enjoy doing in your free time?',
    'Describe a place in your country that you would recommend to visitors.',
    'How can cities encourage people to use public transport?',
  ];

  bool _submitted = false;
  bool _listening = false;
  bool _speechAvailable = false;
  bool _busy = false;
  bool _showListeningScript = false;
  bool _dictationChecked = false;
  bool? _dictationCorrect;
  String? _feedback;
  bool _onlineFeedback = false;
  String _writingTask = 'Task 2';
  int _speakingPart = 0;
  int _remainingSeconds = 20 * 60;
  int _elapsedSeconds = 0;
  Timer? _timer;

  List<PracticeQuestion> get _questions => widget.skill == IeltsSkill.reading
      ? widget.academic
          ? CourseCatalog.readingQuestions
          : CourseCatalog.generalReadingQuestions
      : CourseCatalog.listeningQuestions;

  String get _currentPrompt {
    if (widget.skill == IeltsSkill.writing) {
      if (_writingTask == 'Task 1') {
        return widget.academic
            ? 'The table shows the number of visitors to three local museums in 2022 and 2025. Summarise the information by selecting and reporting the main features, and make comparisons where relevant.'
            : 'You recently attended a local event that you enjoyed. Write a letter to a friend describing the event, explaining why you liked it, and inviting your friend to the next one.';
      }
      return 'Some people believe that online learning is more effective than studying in a classroom. To what extent do you agree or disagree? Give reasons for your answer and include relevant examples.';
    }
    return _speakingPrompts[_speakingPart];
  }

  int get _wordCount => _writingController.text.trim().isEmpty
      ? 0
      : _writingController.text.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).length;

  @override
  void initState() {
    super.initState();
    if (widget.skill == IeltsSkill.reading) {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _submitted) return;
        setState(() {
          _elapsedSeconds++;
          _remainingSeconds = (20 * 60 - _elapsedSeconds).clamp(0, 20 * 60).toInt();
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _writingController.dispose();
    _dictationController.dispose();
    _transcriptController.dispose();
    _speaker.stop();
    _recognizer.stop();
    super.dispose();
  }

  Future<void> _playListeningAudio() async {
    try {
      await _speaker.speak(CourseCatalog.listeningScript);
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Audio o‘qilmadi. Qurilmadagi English TTS ovozini tekshiring.')));
    }
  }

  void _checkDictation() {
    final response = _dictationController.text.toLowerCase();
    final correct = response.contains('notebook') && response.contains('water bottle');
    setState(() {
      _dictationChecked = true;
      _dictationCorrect = correct;
    });
  }

  Future<void> _submitQuiz() async {
    if (_answers.length < _questions.length) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Barcha savollarga javob berganingizdan keyin tekshiring.')));
      return;
    }
    final score = _questions.asMap().entries.where((entry) => _answers[entry.key] == entry.value.correctIndex).length;
    _timer?.cancel();
    setState(() => _submitted = true);
    await widget.state.recordPracticeResult(
      testType: 'IELTS ${widget.skill.label}',
      score: score,
      total: _questions.length,
      minutes: widget.skill == IeltsSkill.reading ? (_elapsedSeconds ~/ 60).clamp(1, 20).toInt() : 8,
    );
  }

  void _resetQuiz() {
    setState(() {
      _answers.clear();
      _submitted = false;
      _elapsedSeconds = 0;
      _remainingSeconds = 20 * 60;
    });
    if (widget.skill == IeltsSkill.reading) {
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _submitted) return;
        setState(() {
          _elapsedSeconds++;
          _remainingSeconds = (20 * 60 - _elapsedSeconds).clamp(0, 20 * 60).toInt();
        });
      });
    }
  }

  Future<void> _submitWriting() async {
    final text = _writingController.text.trim();
    if (text.length < 40) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tahlil uchun kamida 40 ta belgi yozing.')));
      return;
    }
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      final reply = await widget.state.evaluateWriting(
        prompt: _currentPrompt,
        responseText: text,
        taskType: '${widget.academic ? 'Academic' : 'General'} $_writingTask',
      );
      await widget.state.recordPracticeResult(
        testType: 'IELTS Writing $_writingTask',
        score: _wordCount >= (_writingTask == 'Task 2' ? 200 : 100) ? 1 : 0,
        total: 1,
        minutes: 12,
      );
      if (!mounted) return;
      setState(() {
        _feedback = reply.text;
        _onlineFeedback = reply.online;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _feedback = 'Tahlil vaqtincha bajarilmadi: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleMicrophone() async {
    if (_listening) {
      await _recognizer.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    try {
      final available = await _recognizer.initialize(
        onStatus: (status) {
          if (mounted && (status == 'done' || status == 'notListening')) {
            setState(() => _listening = false);
          }
        },
        onError: (_) {
          if (mounted) setState(() => _listening = false);
        },
      );
      if (!available) {
        if (mounted) {
          setState(() => _speechAvailable = false);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Qurilmada Speech-to-Text xizmati mavjud emas. Javobni pastdagi maydonga yozishingiz mumkin.')));
        }
        return;
      }
      setState(() {
        _speechAvailable = true;
        _listening = true;
      });
      await _recognizer.listen(
        listenOptions: SpeechListenOptions(localeId: 'en_US'),
        onResult: (result) {
          if (!mounted) return;
          _transcriptController.text = result.recognizedWords;
          setState(() {});
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() => _listening = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mikrofonga ruxsat bering yoki javobni klaviaturada yozing.')));
      }
    }
  }

  Future<void> _submitSpeaking() async {
    final transcript = _transcriptController.text.trim();
    if (transcript.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Avval gapiring yoki javobingizni yozing.')));
      return;
    }
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      final reply = await widget.state.evaluateSpeaking(
        prompt: _currentPrompt,
        transcript: transcript,
      );
      await widget.state.recordPracticeResult(testType: 'IELTS Speaking Part ${_speakingPart + 1}', score: 1, total: 1, minutes: 5);
      if (!mounted) return;
      setState(() {
        _feedback = reply.text;
        _onlineFeedback = reply.online;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _feedback = 'Tahlil vaqtincha bajarilmadi: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(widget.skill.icon, color: widget.skill.color, size: 22),
            const SizedBox(width: 8),
            Text(widget.skill.label),
          ],
        ),
        actions: [
          if (widget.skill == IeltsSkill.reading)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: _TimerBadge(seconds: _remainingSeconds)),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 7, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('${widget.academic ? 'IELTS Academic' : 'IELTS General Training'} · ${widget.skill.uzbekLabel}', style: const TextStyle(color: AppTheme.muted, fontSize: 12, fontWeight: FontWeight.w600))),
                      if (widget.skill == IeltsSkill.reading || widget.skill == IeltsSkill.listening)
                        Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: widget.skill.color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(9)), child: Text('ORIGINAL SET', style: TextStyle(color: widget.skill.color, fontSize: 9, fontWeight: FontWeight.w900))),
                    ],
                  ),
                  const SizedBox(height: 13),
                  if (widget.skill == IeltsSkill.reading) _buildReading(context),
                  if (widget.skill == IeltsSkill.listening) _buildListening(context),
                  if (widget.skill == IeltsSkill.writing) _buildWriting(context),
                  if (widget.skill == IeltsSkill.speaking) _buildSpeaking(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReading(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Practice passage', subtitle: 'Taymer 20 daqiqadan boshlanadi'),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.academic ? 'Small gardens above the city' : 'Riverside Community Library', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
                const SizedBox(height: 10),
                Text(widget.academic ? CourseCatalog.readingPassage : CourseCatalog.generalReadingPassage, style: const TextStyle(height: 1.65, fontSize: 14)),
                const SizedBox(height: 10),
                Text(widget.academic ? 'Academic · original o‘quv matni' : 'General Training · original notice', style: const TextStyle(color: AppTheme.muted, fontSize: 10)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 19),
        const SectionHeader(title: 'Savollar', subtitle: 'To‘g‘ri javoblarni tanlang'),
        const SizedBox(height: 10),
        _buildMultipleChoiceQuestions(context),
      ],
    );
  }

  Widget _buildListening(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Listening practice', subtitle: 'Audio ikki marta tinglab ko‘ring'),
        const SizedBox(height: 10),
        GradientPanel(
          colors: const [Color(0xFF168D81), Color(0xFF36B9A4)],
          child: Row(
            children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.headphones_rounded, color: Colors.white, size: 25)),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Community garden message', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900)), SizedBox(height: 4), Text('TTS orqali inglizcha audio · taxminan 20 soniya', style: TextStyle(color: Colors.white70, fontSize: 11))])),
              IconButton(onPressed: _playListeningAudio, icon: const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 34)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => setState(() => _showListeningScript = !_showListeningScript),
          icon: Icon(_showListeningScript ? Icons.visibility_off_rounded : Icons.article_outlined, size: 17),
          label: Text(_showListeningScript ? 'Audio matnini yashirish' : 'Audio matnini ko‘rish'),
        ),
        if (_showListeningScript)
          Card(child: Padding(padding: const EdgeInsets.all(15), child: Text(CourseCatalog.listeningScript, style: const TextStyle(height: 1.55, fontSize: 13)))),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Savollar', subtitle: 'Multiple choice · Form · Map · Note completion'),
        const SizedBox(height: 10),
        _buildMultipleChoiceQuestions(context),
        const SizedBox(height: 17),
        const SectionHeader(title: 'Dictation', subtitle: 'Audioda eshitgan ikki buyumni yozing'),
        const SizedBox(height: 9),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Please bring a… and a…', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                TextField(controller: _dictationController, decoration: const InputDecoration(hintText: 'Masalan: a notebook and…'), textCapitalization: TextCapitalization.sentences),
                const SizedBox(height: 10),
                OutlinedButton.icon(onPressed: _checkDictation, icon: const Icon(Icons.spellcheck_rounded, size: 18), label: const Text('Dictationni tekshirish')),
                if (_dictationChecked)
                  Padding(
                    padding: const EdgeInsets.only(top: 9),
                    child: InfoNote(icon: _dictationCorrect == true ? Icons.check_circle_outline_rounded : Icons.replay_rounded, text: _dictationCorrect == true ? 'To‘g‘ri — notebook va reusable water bottle.' : 'Yana tinglab ko‘ring. Javobda notebook va water bottle bo‘lishi kerak.'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMultipleChoiceQuestions(BuildContext context) {
    return Column(
      children: [
        ..._questions.asMap().entries.map((entry) {
          final index = entry.key;
          final question = entry.value;
          final selected = _answers[index];
          final isCorrect = selected == question.correctIndex;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(question.kind.toUpperCase(), style: TextStyle(color: widget.skill.color, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
                    const SizedBox(height: 7),
                    Text(question.prompt, style: const TextStyle(fontWeight: FontWeight.w800, height: 1.4)),
                    const SizedBox(height: 10),
                    ...question.options.asMap().entries.map((option) {
                      final isSelected = selected == option.key;
                      final right = _submitted && option.key == question.correctIndex;
                      final wrong = _submitted && isSelected && !isCorrect;
                      final color = right ? AppTheme.mint : wrong ? const Color(0xFFE36B6B) : isSelected ? widget.skill.color : Theme.of(context).dividerColor;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: _submitted ? null : () => setState(() => _answers[index] = option.key),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
                            decoration: BoxDecoration(color: color.withValues(alpha: isSelected || right ? 0.08 : 0), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: isSelected || right ? 0.6 : 0.23))),
                            child: Row(children: [Icon(right ? Icons.check_circle_rounded : wrong ? Icons.cancel_rounded : isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded, size: 18, color: color), const SizedBox(width: 9), Expanded(child: Text(option.value, style: const TextStyle(fontSize: 12, height: 1.3)))]),
                          ),
                        ),
                      );
                    }),
                    if (_submitted) Padding(padding: const EdgeInsets.only(top: 3), child: Text(question.explanation, style: const TextStyle(color: AppTheme.muted, fontSize: 11, height: 1.4))),
                  ],
                ),
              ),
            ),
          );
        }),
        if (_submitted)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: InfoNote(icon: Icons.insights_rounded, text: 'Natija: ${_questions.asMap().entries.where((entry) => _answers[entry.key] == entry.value.correctIndex).length}/${_questions.length}. Bu mashqdagi natija rasmiy IELTS bandiga teng emas.'),
          ),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _submitted ? _resetQuiz : _submitQuiz,
            icon: Icon(_submitted ? Icons.replay_rounded : Icons.fact_check_rounded),
            label: Text(_submitted ? 'Qayta mashq qilish' : 'Javoblarni tekshirish'),
          ),
        ),
      ],
    );
  }

  Widget _buildWriting(BuildContext context) {
    final taskOneLabel = widget.academic ? 'Task 1 · Grafik' : 'Task 1 · Xat';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const InfoNote(text: 'Writing bo‘yicha AI fikr-mulohazasi o‘quv maqsadida. So‘z soni, grammatika, lug‘at, coherence va task response bo‘yicha tavsiya beradi; rasmiy band emas.', icon: Icons.info_outline_rounded),
        const SizedBox(height: 17),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'Task 1', label: Text(taskOneLabel)),
            const ButtonSegment(value: 'Task 2', label: Text('Task 2 · Essay')),
          ],
          selected: {_writingTask},
          onSelectionChanged: (value) => setState(() {
            _writingTask = value.first;
            _feedback = null;
          }),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_writingTask == 'Task 2' ? 'IELTS Writing Task 2' : taskOneLabel, style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.brand)),
                const SizedBox(height: 9),
                Text(_currentPrompt, style: const TextStyle(height: 1.5, fontSize: 13)),
                if (_writingTask == 'Task 1' && widget.academic) ...[
                  const SizedBox(height: 12),
                  _buildDataTable(),
                ],
                const SizedBox(height: 10),
                Text(_writingTask == 'Task 2' ? 'Tavsiya: 250+ so‘z · 40 daqiqa' : 'Tavsiya: Academic 150+ so‘z · General xat uchun 150+ so‘z', style: const TextStyle(color: AppTheme.muted, fontSize: 11)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _writingController,
          minLines: 10,
          maxLines: 18,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            alignLabelWithHint: true,
            labelText: 'Javobingizni ingliz tilida yozing',
            hintText: 'Kirish, asosiy paragraflar va xulosani rejalashtiring…',
            helperText: 'So‘zlar: $_wordCount',
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _busy ? null : _submitWriting,
            icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.rate_review_outlined),
            label: Text(_busy ? 'Tahlil qilinmoqda…' : 'AI bilan tahlil qilish'),
          ),
        ),
        if (_feedback != null) ...[
          const SizedBox(height: 14),
          _FeedbackCard(text: _feedback!, online: _onlineFeedback),
        ],
      ],
    );
  }

  Widget _buildDataTable() {
    const rows = <List<String>>[
      ['Museum', '2022', '2025'],
      ['History', '42,000', '58,000'],
      ['Science', '35,000', '31,000'],
      ['Art', '28,000', '44,000'],
    ];
    return Table(
      border: TableBorder.all(color: const Color(0xFFDDE0EA), borderRadius: BorderRadius.circular(10)),
      children: rows.asMap().entries.map((entry) => TableRow(
        decoration: entry.key == 0 ? const BoxDecoration(color: Color(0xFFF0F1FF)) : null,
        children: entry.value.map((cell) => Padding(padding: const EdgeInsets.all(8), child: Text(cell, style: TextStyle(fontSize: 11, fontWeight: entry.key == 0 ? FontWeight.w800 : FontWeight.w500)))).toList(),
      )).toList(),
    );
  }

  Widget _buildSpeaking(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const InfoNote(text: 'Mikrofon javobingizni Speech-to-Text orqali matnga aylantiradi. AI matn va ravonlik bo‘yicha o‘quv tavsiyasi beradi; talaffuzning akustik tahlili yoki rasmiy band kafolatlanmaydi.', icon: Icons.mic_none_rounded),
        const SizedBox(height: 17),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Part 1')),
            ButtonSegment(value: 1, label: Text('Part 2')),
            ButtonSegment(value: 2, label: Text('Part 3')),
          ],
          selected: {_speakingPart},
          onSelectionChanged: (value) => setState(() {
            _speakingPart = value.first;
            _feedback = null;
          }),
        ),
        const SizedBox(height: 13),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SPEAKING PART ${_speakingPart + 1}', style: const TextStyle(color: AppTheme.brand, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 1)),
                const SizedBox(height: 8),
                Text(_currentPrompt, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.4)),
                if (_speakingPart == 1) ...[
                  const SizedBox(height: 10),
                  const Text('1 daqiqa tayyorlaning, so‘ng 1–2 daqiqa gapiring.', style: TextStyle(color: AppTheme.muted, fontSize: 12)),
                  const SizedBox(height: 8),
                  const Text('• Bu joyni qayerdan bilasiz?\n• U nimasi bilan o‘ziga xos?\n• U yerga qaytishni xohlaysizmi?', style: TextStyle(height: 1.5, fontSize: 12)),
                ],
                const SizedBox(height: 14),
                Center(
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _toggleMicrophone,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(color: _listening ? const Color(0xFFE85F77) : AppTheme.brand, shape: BoxShape.circle, boxShadow: [BoxShadow(color: (_listening ? const Color(0xFFE85F77) : AppTheme.brand).withValues(alpha: 0.25), blurRadius: 14, offset: const Offset(0, 5))]),
                      child: Icon(_listening ? Icons.stop_rounded : Icons.mic_rounded, color: Colors.white, size: 31),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Center(child: Text(_listening ? 'Tinglayapman… tugatish uchun bosing' : 'Mikrofonni bosib javob bering', style: const TextStyle(color: AppTheme.muted, fontSize: 11))),
                if (!_speechAvailable)
                  const Padding(
                    padding: EdgeInsets.only(top: 5),
                    child: Text('Mikrofon xizmati ishlamasa, javobni matn maydoniga yozishingiz mumkin.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.muted, fontSize: 10)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _transcriptController,
          minLines: 4,
          maxLines: 8,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Transkript / javob', alignLabelWithHint: true, hintText: 'Mikrofondan matn tushadi. Xohlasangiz, o‘zingiz tahrirlashingiz mumkin.'),
        ),
        const SizedBox(height: 11),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _busy ? null : _submitSpeaking,
            icon: _busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.auto_awesome_rounded),
            label: Text(_busy ? 'Javob tahlil qilinmoqda…' : 'AI bilan javobni tahlil qilish'),
          ),
        ),
        if (_feedback != null) ...[
          const SizedBox(height: 14),
          _FeedbackCard(text: _feedback!, online: _onlineFeedback),
        ],
      ],
    );
  }
}

class _TimerBadge extends StatelessWidget {
  const _TimerBadge({required this.seconds});
  final int seconds;

  @override
  Widget build(BuildContext context) {
    final minutes = seconds ~/ 60;
    final remaining = seconds % 60;
    final urgent = seconds < 5 * 60;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: urgent ? const Color(0xFFFFECEC) : AppTheme.brand.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
      child: Row(children: [Icon(Icons.timer_outlined, size: 16, color: urgent ? const Color(0xFFD64F5C) : AppTheme.brand), const SizedBox(width: 5), Text('${minutes.toString().padLeft(2, '0')}:${remaining.toString().padLeft(2, '0')}', style: TextStyle(color: urgent ? const Color(0xFFD64F5C) : AppTheme.brand, fontWeight: FontWeight.w900, fontSize: 12))]),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.text, required this.online});
  final String text;
  final bool online;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [Icon(online ? Icons.auto_awesome_rounded : Icons.lightbulb_outline_rounded, size: 19, color: AppTheme.brand), const SizedBox(width: 8), const Expanded(child: Text('O‘quv tahlili', style: TextStyle(fontWeight: FontWeight.w900))), Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: online ? AppTheme.mint.withValues(alpha: 0.12) : const Color(0xFFFFF1DD), borderRadius: BorderRadius.circular(7)), child: Text(online ? 'AI ONLINE' : 'OFFLINE', style: TextStyle(color: online ? AppTheme.mint : const Color(0xFFB9792D), fontSize: 8, fontWeight: FontWeight.w900)))]),
            const SizedBox(height: 11),
            Text(text, style: const TextStyle(fontSize: 13, height: 1.55)),
            const SizedBox(height: 10),
            const Text('Taxminiy mashq fikri rasmiy IELTS natijasi emas.', style: TextStyle(color: AppTheme.muted, fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
