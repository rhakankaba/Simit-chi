import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../home/views/home_screen.dart';
import 'intro_screen.dart';
import 'username_setup_screen.dart';

/// Kısa tam ekran açılış sayfası (dokunarak anında geçilebilir).
/// - İlk açılışta (`intro_seen == false`) tanıtım ekranına (`IntroScreen`) geçer.
/// - Tanıtım görülmüş ama kullanıcı adı belirlenmemişse (`UsernameSetupScreen`) açılır.
/// - Sonraki açılışlarda doğrudan ana menüye (`HomeScreen`) geçer.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.progressRepository,
    this.duration = const Duration(milliseconds: 1600),
  });

  static const String splashAssetPath = 'assets/branding/splash_screen.jpg';

  final ProgressRepository progressRepository;
  final Duration duration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.duration, _goNext);
  }

  Future<void> _goNext() async {
    if (!mounted || _navigated) return;
    _navigated = true;
    _timer?.cancel();
    final introSeen = await widget.progressRepository.getIntroSeen();
    final hasUsername = await widget.progressRepository.hasPlayerUsername();
    if (!mounted) return;
    final Widget nextScreen = !introSeen
        ? IntroScreen(progressRepository: widget.progressRepository)
        : (!hasUsername
              ? UsernameSetupScreen(
                  progressRepository: widget.progressRepository,
                )
              : HomeScreen(progressRepository: widget.progressRepository));
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 320),
        pageBuilder: (_, _, _) => nextScreen,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1C120B),
      body: GestureDetector(
        key: const Key('splash_tap_to_skip'),
        behavior: HitTestBehavior.opaque,
        onTap: _goNext,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final isPortraitPhone =
                    constraints.maxHeight > 0 &&
                    (constraints.maxWidth / constraints.maxHeight) < 0.72;
                return SizedBox.expand(
                  child: Image.asset(
                    SplashScreen.splashAssetPath,
                    key: const Key('splash_screen_image'),
                    fit: isPortraitPhone ? BoxFit.cover : BoxFit.contain,
                    alignment: Alignment.center,
                  ),
                );
              },
            ),
            SafeArea(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'Geçmek için dokun',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
