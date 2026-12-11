import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_components.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({required this.state, super.key});

  final AppState state;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isRegister = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _notice;
  bool _noticeIsError = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _notice = null;
      _noticeIsError = false;
    });
    try {
      final result = _isRegister
          ? await widget.state.signUp(
              _nameController.text,
              _emailController.text,
              _passwordController.text,
            )
          : await widget.state.signIn(
              _emailController.text,
              _passwordController.text,
            );
      if (!mounted) return;
      setState(() => _notice = result.message);
      if (result.signedIn) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
        if (mounted) Navigator.of(context).pop();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _notice = error.toString();
        _noticeIsError = true;
      });
    }
  }

  Future<void> _continueWithGoogle() async {
    try {
      final uri = await widget.state.googleSignInUri();
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && mounted) {
        setState(() {
          _notice = 'Google orqali kirish oynasini ochib bo‘lmadi.';
          _noticeIsError = true;
        });
      }
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _notice = error.toString();
        _noticeIsError = true;
      });
    }
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      return 'To‘g‘ri elektron pochta manzilini kiriting';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: const BackButton(), title: const Text('Hisobingiz')),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: widget.state,
          builder: (context, _) => Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 66,
                      height: 66,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [AppTheme.brand, Color(0xFF8B85FF)]),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(Icons.school_rounded, color: Colors.white, size: 33),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _isRegister ? 'Yangi hisob yarating' : 'Xush kelibsiz! 👋',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isRegister
                          ? 'Shaxsiy o‘quv rejangizni saqlash uchun ro‘yxatdan o‘ting.'
                          : 'O‘qish jarayoningizni davom ettirish uchun kiring.',
                      style: const TextStyle(color: AppTheme.muted, height: 1.45),
                    ),
                    const SizedBox(height: 22),
                    if (!AppConfig.hasSupabase)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 16),
                        child: InfoNote(
                          icon: Icons.cloud_off_rounded,
                          text: 'Supabase hali ulanmagan. Ro‘yxatdan o‘tish uchun README dagi backend sozlamalarini va SUPABASE_URL hamda SUPABASE_ANON_KEY build parametrlarini kiriting. Mehmon sifatida darslar va progress qurilmada ishlayveradi.',
                        ),
                      ),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          if (_isRegister) ...[
                            TextFormField(
                              controller: _nameController,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(labelText: 'Ism', prefixIcon: Icon(Icons.person_outline_rounded)),
                              validator: (value) => (value?.trim().length ?? 0) < 2 ? 'Kamida 2 ta belgi kiriting' : null,
                            ),
                            const SizedBox(height: 13),
                          ],
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(labelText: 'Elektron pochta', prefixIcon: Icon(Icons.mail_outline_rounded)),
                            validator: _validateEmail,
                          ),
                          const SizedBox(height: 13),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: _isRegister ? TextInputAction.next : TextInputAction.done,
                            onFieldSubmitted: (_) => _isRegister ? null : _submit(),
                            decoration: InputDecoration(
                              labelText: 'Parol',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                tooltip: _obscurePassword ? 'Parolni ko‘rsatish' : 'Parolni yashirish',
                                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                              ),
                            ),
                            validator: (value) => (value?.length ?? 0) < 8 ? 'Parol kamida 8 ta belgidan iborat bo‘lsin' : null,
                          ),
                          if (_isRegister) ...[
                            const SizedBox(height: 13),
                            TextFormField(
                              controller: _confirmController,
                              obscureText: _obscureConfirm,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) => _submit(),
                              decoration: InputDecoration(
                                labelText: 'Parolni takrorlang',
                                prefixIcon: const Icon(Icons.lock_reset_rounded),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                                  icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                                ),
                              ),
                              validator: (value) => value != _passwordController.text ? 'Parollar mos kelmadi' : null,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (_notice != null) ...[
                      const SizedBox(height: 14),
                      InfoNote(
                        icon: _noticeIsError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                        text: _notice!,
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: widget.state.isBusy ? null : _submit,
                        child: widget.state.isBusy
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                            : Text(_isRegister ? 'Hisob yaratish' : 'Kirish'),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(children: [const Expanded(child: Divider()), Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text('yoki', style: TextStyle(color: Theme.of(context).hintColor))), const Expanded(child: Divider())]),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: AppConfig.hasSupabase ? _continueWithGoogle : null,
                      icon: const Text('G', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppTheme.brand)),
                      label: const Text('Google orqali davom etish'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => setState(() {
                        _isRegister = !_isRegister;
                        _notice = null;
                      }),
                      child: Text(_isRegister ? 'Hisobingiz bormi? Kirish' : 'Hisobingiz yo‘qmi? Ro‘yxatdan o‘tish'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
