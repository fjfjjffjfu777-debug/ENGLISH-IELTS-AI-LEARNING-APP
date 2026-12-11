import 'package:flutter/material.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';
import '../authentication/auth_screen.dart';

class AiTeacherScreen extends StatefulWidget {
  const AiTeacherScreen({required this.state, this.initialPrompt, super.key});

  final AppState state;
  final String? initialPrompt;

  @override
  State<AiTeacherScreen> createState() => _AiTeacherScreenState();
}

class _AiTeacherScreenState extends State<AiTeacherScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    _messages.add(const _ChatMessage(
      text: 'Salom! Men sizning AI English teacheringizman. Ingliz tili grammatikasi, lug‘at, IELTS yoki yozgan javobingiz haqida so‘rang. Kerak bo‘lsa, o‘zbek tilida tushuntiraman.\n\nMaslahat: xatoni aniq ko‘rsatish uchun o‘zingiz yozgan gapni ham yuboring.',
      fromUser: false,
      online: false,
    ));
    final prompt = widget.initialPrompt;
    if (prompt != null && prompt.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _send(text: prompt);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send({String? text}) async {
    final messageText = (text ?? _controller.text).trim();
    if (messageText.isEmpty || _waiting) return;
    _controller.clear();
    final history = _messages
        .where((message) => message.text.isNotEmpty)
        .map((message) => <String, String>{
              'role': message.fromUser ? 'user' : 'assistant',
              'content': message.text,
            })
        .toList();
    setState(() {
      _messages.add(_ChatMessage(text: messageText, fromUser: true, online: false));
      _waiting = true;
    });
    _scrollToBottom();
    try {
      final reply = await widget.state.askAi(message: messageText, history: history);
      if (!mounted) return;
      setState(() {
        _messages.add(_ChatMessage(text: reply.text, fromUser: false, online: reply.online));
        _waiting = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages.add(const _ChatMessage(text: 'Javob olishda xatolik yuz berdi. Iltimos, yana urinib ko‘ring.', fromUser: false, online: false));
        _waiting = false;
      });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            Container(width: 37, height: 37, decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppTheme.brand, Color(0xFF8B83FF)]), borderRadius: BorderRadius.circular(13)), child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20)),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('AI English Teacher', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)), Text(widget.state.canUseOnlineAi ? 'Onlayn · ${widget.state.currentLevel.code} daraja' : 'Offline yordamchi · ${widget.state.currentLevel.code}', style: const TextStyle(fontSize: 10, color: AppTheme.muted))])),
          ],
        ),
        actions: [
          if (!widget.state.isSignedIn)
            IconButton(
              tooltip: 'Hisobga kirish',
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AuthScreen(state: widget.state))),
              icon: const Icon(Icons.person_add_alt_1_rounded),
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!widget.state.canUseOnlineAi)
              const Padding(
                padding: EdgeInsets.fromLTRB(14, 0, 14, 8),
                child: InfoNote(text: 'Shaxsiy AI javoblarini yoqish uchun Supabase Edge Function sozlab, hisobga kiring. AI_API_KEY mobil ilovaga qo‘shilmaydi.', icon: Icons.lock_outline_rounded),
              ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(15, 10, 15, 15),
                itemCount: _messages.length + (_waiting ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_waiting && index == _messages.length) return const _TypingBubble();
                  return _MessageBubble(message: _messages[index]);
                },
              ),
            ),
            if (_messages.length <= 1)
              SizedBox(
                height: 44,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _PromptChip(label: 'Present Perfect nima?', onTap: () => _send(text: 'Present Perfect zamonini o‘zbek tilida misollar bilan tushuntir.')),
                    _PromptChip(label: 'Speaking maslahat', onTap: () => _send(text: 'IELTS Speaking Part 2 uchun ravon javob tuzish usulini tushuntir.')),
                    _PromptChip(label: 'Xatolarimni tekshir', onTap: () => _send(text: 'I have went to school yesterday. Shu gapdagi xatoni tushuntir.')),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Savolingizni yozing…',
                        prefixIcon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 50,
                    width: 50,
                    child: IconButton.filled(
                      onPressed: _waiting ? null : () => _send(),
                      style: IconButton.styleFrom(backgroundColor: AppTheme.brand, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                      icon: const Icon(Icons.arrow_upward_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({required this.text, required this.fromUser, required this.online});
  final String text;
  final bool fromUser;
  final bool online;
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});
  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.fromUser;
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 11),
          child: Column(
            crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!isUser)
                Padding(
                  padding: const EdgeInsets.only(left: 3, bottom: 5),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.auto_awesome_rounded, size: 12, color: AppTheme.brand), const SizedBox(width: 4), Text(message.online ? 'AI USTOZ' : 'O‘QUV YORDAMCHI', style: const TextStyle(fontSize: 9, color: AppTheme.muted, fontWeight: FontWeight.w900, letterSpacing: 0.6))]),
                ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isUser ? AppTheme.brand : Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 5),
                    bottomRight: Radius.circular(isUser ? 5 : 18),
                  ),
                  boxShadow: isUser ? null : const [BoxShadow(color: Color(0x0A101828), blurRadius: 8, offset: Offset(0, 2))],
                ),
                child: Text(message.text, style: TextStyle(color: isUser ? Colors.white : null, fontSize: 13, height: 1.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(mainAxisSize: MainAxisSize.min, children: [const SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2)), const SizedBox(width: 9), Text('AI o‘ylayapti…', style: Theme.of(context).textTheme.bodySmall)]),
        ),
      ),
    );
  }
}

class _PromptChip extends StatelessWidget {
  const _PromptChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 7),
      child: ActionChip(
        onPressed: onTap,
        avatar: const Icon(Icons.bolt_rounded, size: 15, color: AppTheme.brand),
        label: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
