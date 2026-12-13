import 'package:flutter/material.dart';

import '../../../core/theme.dart';

/// 1. bölüm ilk açıldığında "basılı tut, bırak" mekaniğini gösteren el animasyonlu öğretici.
class TutorialHandOverlay extends StatefulWidget {
  const TutorialHandOverlay({super.key, required this.onDismiss});

  final VoidCallback onDismiss;

  @override
  State<TutorialHandOverlay> createState() => _TutorialHandOverlayState();
}

class _TutorialHandOverlayState extends State<TutorialHandOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Animasyonlu el & dalga (dokunuşları alttaki oyun alanına geçirir!)
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                // 0.0..0.62: basılı tutuyor & halka büyüyor, 0.62..1.0: el kalkıyor ("Bırak!")
                final holding = t < 0.62;
                final holdProgress = holding ? (t / 0.62) : 1.0;
                final handScale = holding ? 0.86 : 1.06;
                final handOffsetY = holding ? 4.0 : -10.0;

                return Align(
                  alignment: const Alignment(0.0, 0.28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 96,
                        height: 96,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Büyüyen basılı tutma halkası
                            Container(
                              width: 30 + holdProgress * 54,
                              height: 30 + holdProgress * 54,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    (holding
                                            ? const Color(0xFFFBBF24)
                                            : const Color(0xFF4ADE80))
                                        .withValues(
                                          alpha:
                                              (1 - holdProgress * 0.65) * 0.45,
                                        ),
                                border: Border.all(
                                  color: holding
                                      ? const Color(0xFFFBBF24)
                                      : const Color(0xFF4ADE80),
                                  width: 2.4,
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: Offset(0, handOffsetY),
                              child: Transform.scale(
                                scale: handScale,
                                child: const Icon(
                                  Icons.touch_app_rounded,
                                  size: 46,
                                  color: Color(0xFFFEF3C7),
                                  shadows: [
                                    Shadow(
                                      color: Colors.black87,
                                      blurRadius: 10,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xE61C120B),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: holding
                                ? KiraathaneTheme.amberGold
                                : const Color(0xFF4ADE80),
                          ),
                        ),
                        child: Text(
                          holding ? 'BASILI TUT...' : 'ŞİMDİ BIRAK!',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: holding
                                ? KiraathaneTheme.creamText
                                : const Color(0xFF86EFAC),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        // Üst bilgi şeridi + "Anladım" kapatma düğmesi
        Positioned(
          left: 14,
          right: 14,
          top: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xEB24160D),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: KiraathaneTheme.amberGold, width: 1.4),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Masaya doğru basılı tut, halka yeşil olunca bırak! İptal için aşağı sürükle.',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFEF3C7),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: KiraathaneTheme.amberGold,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: widget.onDismiss,
                  child: const Text(
                    'Anladım',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
