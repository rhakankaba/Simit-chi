import 'package:flutter/material.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../core/theme.dart';
import '../../home/views/home_screen.dart';
import 'username_setup_screen.dart';

/// İlk açılışta gösterilen (ve ana menüden tekrar açılabilen) kısa oyun tanıtım ekranı.
class IntroScreen extends StatelessWidget {
  const IntroScreen({
    super.key,
    required this.progressRepository,
    this.openedFromMenu = false,
  });

  final ProgressRepository progressRepository;
  final bool openedFromMenu;

  Future<void> _continue(BuildContext context) async {
    await progressRepository.setIntroSeen(true);
    if (!context.mounted) return;
    if (openedFromMenu) {
      Navigator.of(context).pop();
      return;
    }
    final hasUsername = await progressRepository.hasPlayerUsername();
    if (!context.mounted) return;
    final Widget nextScreen = hasUsername
        ? HomeScreen(progressRepository: progressRepository)
        : UsernameSetupScreen(progressRepository: progressRepository);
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: openedFromMenu
          ? AppBar(
              title: const Text(
                'Oyun Tanıtımı',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: KiraathaneTheme.cardDark,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: KiraathaneTheme.amberGold,
                    width: 1.8,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Simit-chi',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: KiraathaneTheme.creamText,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tepsindeki sıcacık simitleri vakit dolmadan ulaştırmaya hazır mısın? '
                      'Ekrana basılı tutarak atış mesafesini ayarla, parmağını bırak ve tam isabetle simit dağıt!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.0,
                        color: Color(0xFFF3E3D3),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _IntroInfoRow(
                      icon: Icons.touch_app_rounded,
                      text: 'Tek elle kolay kontrol: basılı tut, nişan al, bırak.',
                    ),
                    const SizedBox(height: 7),
                    const _IntroInfoRow(
                      icon: Icons.explore_rounded,
                      text: '10 ana bölüm: Kıraathane, Vapur, Semt Pazarı, Türk Hamamı, Piknik, Köy Düğünü, Bayram Sabahı, Altın Günü, Mahalle Maçı ve Asker Uğurlaması.',
                    ),
                    const SizedBox(height: 7),
                    const _IntroInfoRow(
                      icon: Icons.local_fire_department_rounded,
                      text: 'Martı, zabıta, tellak, mangal dumanı, halay, bayram, altın günü, mahalle maçı ve otogar engellerini atlat; ekstra can fırsatlarını yakala!',
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        key: const Key('intro_start_button'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: KiraathaneTheme.amberGold,
                          foregroundColor: const Color(0xFF1C120B),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => _continue(context),
                        icon: Icon(
                          openedFromMenu
                              ? Icons.arrow_back_rounded
                              : Icons.play_arrow_rounded,
                          size: 22,
                        ),
                        label: Text(
                          openedFromMenu
                              ? 'Ana Menüye Dön'
                              : 'Hadi Başlayalım!',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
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

class _IntroInfoRow extends StatelessWidget {
  const _IntroInfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 18, color: KiraathaneTheme.amberGold),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12.6,
              color: KiraathaneTheme.warmSubtext,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
