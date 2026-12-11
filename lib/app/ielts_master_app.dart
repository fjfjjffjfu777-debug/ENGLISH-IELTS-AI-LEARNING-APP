import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import '../core/state/app_state.dart';
import '../core/theme/app_theme.dart';
import '../features/onboarding/onboarding_screen.dart';
import 'app_shell.dart';

class IeltsMasterApp extends StatefulWidget {
  const IeltsMasterApp({required this.state, super.key});

  final AppState state;

  @override
  State<IeltsMasterApp> createState() => _IeltsMasterAppState();
}

class _IeltsMasterAppState extends State<IeltsMasterApp> {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    widget.state.initialize();
    _appLinks = AppLinks();
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) => widget.state.handleAuthCallback(uri),
      onError: (_) {},
    );
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) widget.state.handleAuthCallback(uri);
    }).catchError((Object _) {});
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    widget.state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) => MaterialApp(
        title: 'IELTS MASTER AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: widget.state.themeMode,
        home: !widget.state.isReady
            ? const _LoadingScreen()
            : widget.state.onboardingComplete
                ? AppShell(state: widget.state)
                : OnboardingScreen(state: widget.state),
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 30, height: 30, child: CircularProgressIndicator()),
            SizedBox(height: 16),
            Text('IELTS MASTER AI'),
          ],
        ),
      ),
    );
  }
}
