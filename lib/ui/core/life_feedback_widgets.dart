import 'package:flutter/material.dart';

/// Bölüm boyunca kaybedilen her canın sebebini ve anlık kırmızı uyarı bandı
/// sayacını tek merkezde tutar (tüm 10 bölüm tarafından ortak kullanılır).
class LifeLossTracker extends ChangeNotifier {
  static const double bannerDurationSeconds = 1.8;

  final List<String> _reasons = <String>[];
  String? _activeReason;
  double _flashTimer = 0.0;

  List<String> get reasons => List<String>.unmodifiable(_reasons);
  String? get activeReason => _flashTimer > 0 ? _activeReason : null;
  double get flashTimer => _flashTimer;
  bool get hasActiveFlash => _flashTimer > 0 && _activeReason != null;

  /// Ham oyun içi mesajı temizleyip okunaklı sebep olarak kaydeder ve 1,8 sn
  /// sürecek anlık uyarı şeridini başlatır.
  void record(String rawReason) {
    final cleaned = _sanitizeReason(rawReason);
    _reasons.add(cleaned);
    _activeReason = cleaned;
    _flashTimer = bannerDurationSeconds;
    notifyListeners();
  }

  /// Her karede anlık uyarı bandının süresini azaltır.
  /// Döndürdüğü değer `true` ise üst arayüzün yenilenmesi gerekir.
  bool tick(double dt) {
    if (_flashTimer <= 0) return false;
    final prev = _flashTimer;
    _flashTimer = (_flashTimer - dt).clamp(0.0, bannerDurationSeconds);
    notifyListeners();
    return prev > 0;
  }

  /// Ödüllü reklamla canlanınca aktif kırmızı bandı temizler (geçmiş korunur).
  void clearActiveBanner() {
    _flashTimer = 0.0;
    _activeReason = null;
    notifyListeners();
  }

  void reset() {
    _reasons.clear();
    _activeReason = null;
    _flashTimer = 0.0;
    notifyListeners();
  }

  static String _sanitizeReason(String raw) {
    var s = raw.trim();
    // Sonundaki "-1 ♥", "-1 ❤️", "(-1 can)" gibi tekrarlı ekleri temizle.
    s = s.replaceAll(RegExp(r'\s*[-•]\s*1\s*(?:♥|❤|❤️|can|hak)?\s*$', caseSensitive: false), '');
    s = s.replaceAll(RegExp(r'\s*\(-1\s*(?:♥|❤|❤️|can|hak)?\)\s*$', caseSensitive: false), '');
    s = s.replaceAll('!', '').trim();
    if (s.isEmpty) return 'Can hakkı kaybedildi';
    return '$s!';
  }
}

/// Tüm 10 bölümün üst HUD barında kullanılan kapsüllü, evrensel kırmızı kalpli
/// "Can" göstergesi (1 can kaldığında "SON CAN!" kırmızı alarmına geçer).
class HudLivesHearts extends StatelessWidget {
  const HudLivesHearts({
    super.key,
    required this.lives,
    this.baseMaxLives = 3,
    this.iconSize = 19.5,
    this.labelColor = const Color(0xFFFCA5A5),
  });

  final int lives;
  final int baseMaxLives;
  final double iconSize;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    final count = lives > baseMaxLives ? lives : baseMaxLives;
    final isDanger = lives <= 1;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: isDanger
            ? const Color(0xFF991B1B).withValues(alpha: 0.94)
            : const Color(0xFF3B1219).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDanger
              ? const Color(0xFFF87171)
              : const Color(0xFFEF4444).withValues(alpha: 0.70),
          width: isDanger ? 2.0 : 1.3,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(count, (index) {
              final alive = index < lives;
              final isBonus = index >= baseMaxLives;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.0),
                child: Icon(
                  alive ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  size: iconSize,
                  color: alive
                      ? (isBonus
                          ? const Color(0xFF4ADE80)
                          : const Color(0xFFFF4D6D))
                      : const Color(0xFF94A3B8).withValues(alpha: 0.45),
                ),
              );
            }),
          ),
          const SizedBox(height: 1.5),
          Text(
            lives <= 0
                ? 'CAN BİTTİ'
                : (isDanger ? 'SON CAN!' : '$lives Can'),
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: isDanger
                  ? const Color(0xFFFFF1F2)
                  : labelColor.withValues(alpha: 0.95),
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }
}

/// Puanın yanında canlı olarak dolan 3 minik yıldız göstergesi (★ ★ ☆).
class HudLiveStars extends StatelessWidget {
  const HudLiveStars({
    super.key,
    required this.score,
    required this.twoStarScore,
    required this.threeStarScore,
    this.size = 16.5,
  });

  final int score;
  final int twoStarScore;
  final int threeStarScore;
  final double size;

  int get _stars {
    if (score >= threeStarScore) return 3;
    if (score >= twoStarScore) return 2;
    if (score > 0) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final filled = _stars;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final on = i < filled;
        return Icon(
          on ? Icons.star_rounded : Icons.star_border_rounded,
          size: size,
          color: on
              ? const Color(0xFFFACC15)
              : const Color(0xFFFDE68A).withValues(alpha: 0.35),
        );
      }),
    );
  }
}

/// Üst HUD barının en alt kenarında soldan sağa dolan parlak vardiya ilerleme
/// çubuğu (oyuncu süreye bakmadan bölümün ne kadarının bittiğini görür).
class HudShiftProgressBar extends StatelessWidget {
  const HudShiftProgressBar({
    super.key,
    required this.progress,
    this.accentColor = const Color(0xFFF59E0B),
  });

  /// 0.0 (başlangıç) -> 1.0 (vardiya tamamlandı).
  final double progress;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return Container(
      height: 6.0,
      width: double.infinity,
      color: Colors.black.withValues(alpha: 0.45),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: clamped,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                accentColor,
                const Color(0xFF4ADE80),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.65),
                blurRadius: 4,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Can kaybedildiği anda 1,8 sn boyunca ekran kenarında hafif kırmızı parlama
/// ve üstte net "💔 -1 CAN • sebep" şeridi gösterir (tıklamaları engellemez).
class LifeLossBannerOverlay extends StatelessWidget {
  const LifeLossBannerOverlay({
    super.key,
    required this.reason,
    required this.remainingSeconds,
  });

  final String? reason;
  final double remainingSeconds;

  @override
  Widget build(BuildContext context) {
    if (reason == null || remainingSeconds <= 0) {
      return const SizedBox.shrink();
    }
    final opacity = (remainingSeconds * 2.2).clamp(0.0, 1.0);
    final edgeAlpha = ((remainingSeconds / LifeLossTracker.bannerDurationSeconds)
            .clamp(0.0, 1.0) *
        0.42);

    return IgnorePointer(
      child: Stack(
        children: [
          // Hafif kırmızı ekran kenarı uyarısı
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: const Color(0xFFEF4444).withValues(alpha: edgeAlpha),
                  width: 5,
                ),
              ),
            ),
          ),
          // Üstte net "-1 CAN • <sebep>" bandı
          Positioned(
            top: 8,
            left: 12,
            right: 12,
            child: Opacity(
              opacity: opacity,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF7F1D1D).withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFFCA5A5),
                      width: 1.4,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x88000000),
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.heart_broken_rounded,
                        size: 16,
                        color: Color(0xFFFECACA),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          '-1 CAN • $reason',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFFFFF1F2),
                            letterSpacing: 0.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LifeLossOverlayListener extends StatelessWidget {
  const LifeLossOverlayListener({super.key, required this.tracker});

  final LifeLossTracker tracker;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tracker,
      builder: (context, _) => LifeLossBannerOverlay(
        reason: tracker.activeReason,
        remainingSeconds: tracker.flashTimer,
      ),
    );
  }
}

/// Bölüm başlangıç kartında "Vardiyaya Başla" butonunun hemen üstünde
/// kazanma kuralını ve varsa +1 Can bonus ipucunu açıkça anlatır.
class ShiftGoalBanner extends StatelessWidget {
  const ShiftGoalBanner({
    super.key,
    this.isEndless = false,
    this.bonusTip,
  });

  final bool isEndless;
  final String? bonusTip;

  @override
  Widget build(BuildContext context) {
    final text = isEndless
        ? '3 canın bitmeden olabildiğince yüksek skor yap!'
        : '3 canın bitmeden süreyi tamamla, bölümü kazan!';
    final hasTip = bonusTip != null && bonusTip!.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF451A03).withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: 0.7),
          width: 1.1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.flag_rounded,
                size: 15,
                color: Color(0xFFFDE047),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFEF3C7),
                  ),
                ),
              ),
            ],
          ),
          if (hasTip) ...[
            const SizedBox(height: 5),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4.5),
              decoration: BoxDecoration(
                color: const Color(0xFF064E3B).withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(
                  color: const Color(0xFF34D399).withValues(alpha: 0.75),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 13.5,
                      color: Color(0xFF4ADE80),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      bonusTip!,
                      style: const TextStyle(
                        fontSize: 11.0,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFD1FAE5),
                        height: 1.22,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Yenilgi ekranında oyuncunun canlarını tam olarak hangi olaylarda kaybettiğini
/// madde madde özetler (Alternatif 2).
class DefeatReasonsCard extends StatelessWidget {
  const DefeatReasonsCard({
    super.key,
    required this.reasons,
  });

  final List<String> reasons;

  @override
  Widget build(BuildContext context) {
    if (reasons.isEmpty) return const SizedBox.shrink();
    final visible = reasons.length > 4
        ? reasons.sublist(reasons.length - 4)
        : reasons;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF450A0A).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFF87171).withValues(alpha: 0.55),
          width: 1.1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(
                Icons.heart_broken_rounded,
                size: 14,
                color: Color(0xFFFCA5A5),
              ),
              SizedBox(width: 5),
              Text(
                'Canların Neden Gitti?',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFECACA),
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          for (int i = 0; i < visible.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text(
                '${i + 1}. Can: ${visible[i]}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFFE4E6),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Bölüm 5–10 arası yüzer üst HUD çubukları için ortak, büyütülmüş, canlı yıldızlı,
/// vardiya ilerleme çubuklu ve dar ekranda taşmayan (responsive) HUD bileşeni.
class FloatingChapterHudBar extends StatelessWidget {
  const FloatingChapterHudBar({
    super.key,
    required this.title,
    required this.score,
    required this.twoStarScore,
    required this.threeStarScore,
    required this.combo,
    required this.lives,
    required this.displaySeconds,
    required this.shiftProgress,
    required this.soundEnabled,
    required this.aimAssist,
    required this.canPause,
    required this.onBack,
    required this.onToggleSound,
    required this.onToggleAimAssist,
    required this.onPause,
    required this.backgroundColor,
    required this.borderColor,
    required this.titleColor,
    required this.timerBgColor,
    required this.comboBgColor,
    required this.aimActiveColor,
    this.baseMaxLives = 3,
  });

  final String title;
  final int score;
  final int twoStarScore;
  final int threeStarScore;
  final int combo;
  final int lives;
  final int displaySeconds;
  final double shiftProgress;
  final bool soundEnabled;
  final bool aimAssist;
  final bool canPause;
  final VoidCallback onBack;
  final VoidCallback onToggleSound;
  final VoidCallback onToggleAimAssist;
  final VoidCallback onPause;
  final Color backgroundColor;
  final Color borderColor;
  final Color titleColor;
  final Color timerBgColor;
  final Color comboBgColor;
  final Color aimActiveColor;
  final int baseMaxLives;

  @override
  Widget build(BuildContext context) {
    final isLowTime = displaySeconds <= 10;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.4),
          boxShadow: const [
            BoxShadow(
              color: Color(0x66000000),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Row(
                    children: [
                      InkWell(
                        onTap: onBack,
                        child: const Padding(
                          padding: EdgeInsets.all(3),
                          child: Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: titleColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$score p',
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFFACC15),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  HudLiveStars(
                                    score: score,
                                    twoStarScore: twoStarScore,
                                    threeStarScore: threeStarScore,
                                    size: 14.5,
                                  ),
                                  if (combo >= 2) ...[
                                    const SizedBox(width: 5),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 5.5,
                                        vertical: 1.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: comboBgColor,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${combo}x',
                                        style: const TextStyle(
                                          fontSize: 11.0,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 5),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth * 0.62,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4.5,
                                ),
                                decoration: BoxDecoration(
                                  color: isLowTime
                                      ? const Color(0xFF991B1B)
                                      : timerBgColor,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isLowTime
                                        ? const Color(0xFFEF4444)
                                        : borderColor.withValues(alpha: 0.75),
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${displaySeconds}s',
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w900,
                                        height: 1.05,
                                        color: isLowTime
                                            ? const Color(0xFFFCA5A5)
                                            : Colors.white,
                                      ),
                                    ),
                                    Text(
                                      'Kalan',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.05,
                                        color: isLowTime
                                            ? const Color(0xFFFCA5A5)
                                            : Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 5),
                              HudLivesHearts(
                                lives: lives,
                                baseMaxLives: baseMaxLives,
                              ),
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: onToggleSound,
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: Icon(
                                    soundEnabled
                                        ? Icons.volume_up_rounded
                                        : Icons.volume_off_rounded,
                                    size: 20,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              InkWell(
                                onTap: onToggleAimAssist,
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: Icon(
                                    aimAssist
                                        ? Icons.gps_fixed_rounded
                                        : Icons.gps_off_rounded,
                                    size: 20,
                                    color: aimAssist
                                        ? aimActiveColor
                                        : Colors.white38,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              InkWell(
                                onTap: canPause ? onPause : null,
                                child: const Padding(
                                  padding: EdgeInsets.all(3),
                                  child: Icon(
                                    Icons.pause_rounded,
                                    size: 21,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            HudShiftProgressBar(
              progress: shiftProgress,
              accentColor: borderColor,
            ),
          ],
        ),
      ),
    );
  }
}
