import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/theme.dart';

/// 1. bölüm ilk açıldığında "basılı tut → nişanı kaydır → bırak" mekaniğini
/// gösteren el animasyonlu görsel öğretici.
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
      duration: const Duration(milliseconds: 2600),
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
        // Animasyonlu el, yatay nişan kaydırma ve güç halkası (dokunuşları alttaki oyun alanına geçirir!)
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                // 0.0..0.68: basılı tutup sağa-sola nişan kaydırıyor, 0.68..1.0: el kalkıyor ("Bırak!")
                final holding = t < 0.68;
                final holdProgress = holding ? (t / 0.68) : 1.0;
                final handScale = holding ? 0.88 : 1.06;
                final handOffsetX = holding
                    ? sin(holdProgress * pi * 2.0) * 32.0
                    : 0.0;
                final handOffsetY = holding ? 4.0 : -12.0;

                return Align(
                  alignment: const Alignment(0.0, 0.36),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Yatay nişan kaydırma ipucu
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xD90F172A),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: holding
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFF4ADE80),
                            width: 1.4,
                          ),
                        ),
                        child: Text(
                          holding ? '◄   Nişanı kaydır   ►' : 'ŞİMDİ BIRAK!',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w900,
                            color: holding
                                ? const Color(0xFFFEF08A)
                                : const Color(0xFF86EFAC),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 150,
                        height: 92,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Büyüyen basılı tutma halkası
                            Transform.translate(
                              offset: Offset(handOffsetX, 0),
                              child: Container(
                                width: 32 + holdProgress * 54,
                                height: 32 + holdProgress * 54,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color:
                                      (holding
                                              ? const Color(0xFFFBBF24)
                                              : const Color(0xFF4ADE80))
                                          .withValues(
                                            alpha:
                                                (1 - holdProgress * 0.65) *
                                                0.42,
                                          ),
                                  border: Border.all(
                                    color: holding
                                        ? const Color(0xFFFBBF24)
                                        : const Color(0xFF4ADE80),
                                    width: 2.5,
                                  ),
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: Offset(handOffsetX, handOffsetY),
                              child: Transform.scale(
                                scale: handScale,
                                child: const Icon(
                                  Icons.touch_app_rounded,
                                  size: 48,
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
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xCC0F172A),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: const Color(0x8094A3B8),
                            width: 1.0,
                          ),
                        ),
                        child: const Text(
                          'İlk atışında otomatik kapanır',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE2E8F0),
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xEB0F172A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: KiraathaneTheme.amberGold, width: 1.6),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Nasıl Oynanır?',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFFFDE047),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Ekrana basılı tut → Parmağını kaydırıp nişan al · Güç dolunca bırak!',
                        style: TextStyle(
                          fontSize: 11.2,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF8FAFC),
                        ),
                      ),
                    ],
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
