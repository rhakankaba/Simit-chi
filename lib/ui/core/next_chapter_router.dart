import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/altin_gunu_level_catalog.dart';
import '../../data/asker_ugurlama_level_catalog.dart';
import '../../data/bayram_level_catalog.dart';
import '../../data/dugun_level_catalog.dart';
import '../../data/hamam_level_catalog.dart';
import '../../data/mahalle_maci_level_catalog.dart';
import '../../data/pazar_level_catalog.dart';
import '../../data/piknik_level_catalog.dart';
import '../../data/repositories/daily_wheel_repository.dart';
import '../../data/repositories/progress_repository.dart';
import '../../data/services/analytics_service.dart';
import '../../data/services/interstitial_ad_service.dart';
import '../../data/services/rewarded_ad_service.dart';
import '../../data/services/store_review_service.dart';
import '../../data/vapur_level_catalog.dart';
import '../../domain/models/cosmetics.dart';
import '../../domain/models/daily_wheel_models.dart';
import 'daily_wheel_dialog.dart';
import '../features/altin_gunu/views/altin_gunu_game_screen.dart';
import '../features/asker_ugurlama/views/asker_ugurlama_game_screen.dart';
import '../features/bayram/views/bayram_game_screen.dart';
import '../features/dugun/views/dugun_game_screen.dart';
import '../features/hamam/views/hamam_game_screen.dart';
import '../features/mahalle_maci/views/mahalle_maci_game_screen.dart';
import '../features/pazar/views/pazar_game_screen.dart';
import '../features/piknik/views/piknik_game_screen.dart';
import '../features/vapur/views/vapur_game_screen.dart';

/// 10 ana mekânın resmi ilerleme sırası.
enum SimitChapterId {
  kiraathane,
  vapur,
  pazar,
  hamam,
  piknik,
  dugun,
  bayram,
  altinGunu,
  mahalleMaci,
  askerUgurlama,
}

/// Bir mekânın 10. kısmı tamamlandığında haritaya geri dönmeden doğrudan
/// yeni açılan mekânın 1. kısmına geçişi yönetir.
class NextChapterRouter {
  NextChapterRouter._();

  static SimitChapterId? nextChapterAfter(SimitChapterId current) {
    final idx = SimitChapterId.values.indexOf(current);
    if (idx < 0 || idx + 1 >= SimitChapterId.values.length) return null;
    return SimitChapterId.values[idx + 1];
  }

  static String displayName(SimitChapterId chapter) {
    return switch (chapter) {
      SimitChapterId.kiraathane => 'Kıraathane',
      SimitChapterId.vapur => 'Vapur',
      SimitChapterId.pazar => 'Semt Pazarı',
      SimitChapterId.hamam => 'Türk Hamamı',
      SimitChapterId.piknik => 'Göl Kenarı Pikniği',
      SimitChapterId.dugun => 'Köy Düğünü',
      SimitChapterId.bayram => 'Bayram Sabahı',
      SimitChapterId.altinGunu => 'Altın Günü',
      SimitChapterId.mahalleMaci => 'Mahalle Maçı',
      SimitChapterId.askerUgurlama => 'Asker Uğurlaması',
    };
  }

  static Future<bool> isNextChapterUnlocked(
    SimitChapterId current,
    ProgressRepository repo,
  ) async {
    final next = nextChapterAfter(current);
    if (next == null) return false;
    return switch (next) {
      SimitChapterId.kiraathane => true,
      SimitChapterId.vapur => repo.isVapurChapterUnlocked(),
      SimitChapterId.pazar => repo.isPazarChapterUnlocked(),
      SimitChapterId.hamam => repo.isHamamChapterUnlocked(),
      SimitChapterId.piknik => repo.isPiknikChapterUnlocked(),
      SimitChapterId.dugun => repo.isDugunChapterUnlocked(),
      SimitChapterId.bayram => repo.isBayramChapterUnlocked(),
      SimitChapterId.altinGunu => repo.isAltinGunuChapterUnlocked(),
      SimitChapterId.mahalleMaci => repo.isMahalleMaciChapterUnlocked(),
      SimitChapterId.askerUgurlama => repo.isAskerUgurlamaChapterUnlocked(),
    };
  }

  static Widget? buildFirstLevelScreen(
    SimitChapterId chapter, {
    required ProgressRepository progressRepository,
    required bool initialAimAssist,
    required bool initialSoundEnabled,
    required CosmeticLoadout cosmetics,
  }) {
    return switch (chapter) {
      SimitChapterId.kiraathane => null,
      SimitChapterId.vapur => VapurGameScreen(
        level: VapurLevelCatalog.byNumber(1),
        progressRepository: progressRepository,
        initialAimAssist: initialAimAssist,
        initialSoundEnabled: initialSoundEnabled,
        cosmetics: cosmetics,
      ),
      SimitChapterId.pazar => PazarGameScreen(
        level: PazarLevelCatalog.byNumber(1),
        progressRepository: progressRepository,
        initialAimAssist: initialAimAssist,
        initialSoundEnabled: initialSoundEnabled,
        cosmetics: cosmetics,
      ),
      SimitChapterId.hamam => HamamGameScreen(
        level: HamamLevelCatalog.byNumber(1),
        progressRepository: progressRepository,
        initialAimAssist: initialAimAssist,
        initialSoundEnabled: initialSoundEnabled,
        cosmetics: cosmetics,
      ),
      SimitChapterId.piknik => PiknikGameScreen(
        level: PiknikLevelCatalog.byNumber(1),
        progressRepository: progressRepository,
        initialAimAssist: initialAimAssist,
        initialSoundEnabled: initialSoundEnabled,
        cosmetics: cosmetics,
      ),
      SimitChapterId.dugun => DugunGameScreen(
        level: DugunLevelCatalog.byNumber(1),
        progressRepository: progressRepository,
        initialAimAssist: initialAimAssist,
        initialSoundEnabled: initialSoundEnabled,
        cosmetics: cosmetics,
      ),
      SimitChapterId.bayram => BayramGameScreen(
        level: BayramLevelCatalog.byNumber(1),
        progressRepository: progressRepository,
        initialAimAssist: initialAimAssist,
        initialSoundEnabled: initialSoundEnabled,
        cosmetics: cosmetics,
      ),
      SimitChapterId.altinGunu => AltinGunuGameScreen(
        level: AltinGunuLevelCatalog.byNumber(1),
        progressRepository: progressRepository,
        initialAimAssist: initialAimAssist,
        initialSoundEnabled: initialSoundEnabled,
        cosmetics: cosmetics,
      ),
      SimitChapterId.mahalleMaci => MahalleMaciGameScreen(
        level: MahalleMaciLevelCatalog.byNumber(1),
        progressRepository: progressRepository,
        initialAimAssist: initialAimAssist,
        initialSoundEnabled: initialSoundEnabled,
        cosmetics: cosmetics,
      ),
      SimitChapterId.askerUgurlama => AskerUgurlamaGameScreen(
        level: AskerUgurlamaLevelCatalog.byNumber(1),
        progressRepository: progressRepository,
        initialAimAssist: initialAimAssist,
        initialSoundEnabled: initialSoundEnabled,
        cosmetics: cosmetics,
      ),
    };
  }

  static Future<void> openNextChapter(
    BuildContext context, {
    required SimitChapterId current,
    required ProgressRepository progressRepository,
    required bool initialAimAssist,
    required bool initialSoundEnabled,
    required CosmeticLoadout cosmetics,
  }) async {
    final next = nextChapterAfter(current);
    if (next == null) {
      Navigator.of(context).pop(true);
      return;
    }
    final screen = buildFirstLevelScreen(
      next,
      progressRepository: progressRepository,
      initialAimAssist: initialAimAssist,
      initialSoundEnabled: initialSoundEnabled,
      cosmetics: cosmetics,
    );
    if (screen == null) {
      Navigator.of(context).pop(true);
      return;
    }
    await InterstitialAdGate.instance.onLevelCompleted();
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute<bool>(builder: (_) => screen));
  }
}

/// Zafer kartı açıldığında:
/// 1) Mutlu anda yerel iOS/Android puanlama penceresini tetikler.
/// 2) Firebase Analytics `level_victory` olayını kaydeder.
/// 3) Arka planda Günlük Görev Çarkı ilerlemesini günceller ve görev bittiyse
///    zafer kartının içinde parlayan "Hediye Çarkını Çevir" butonunu gösterir!
class VictoryReviewHook extends StatefulWidget {
  const VictoryReviewHook({
    super.key,
    required this.levelNumber,
    required this.earnedStars,
    this.chapterSlug = 'any',
    this.servedSimits = 0,
    this.bestCombo = 0,
    this.score = 0,
    this.lostAnyLife = false,
  });

  final int levelNumber;
  final int earnedStars;
  final String chapterSlug;
  final int servedSimits;
  final int bestCombo;
  final int score;
  final bool lostAnyLife;

  @override
  State<VictoryReviewHook> createState() => _VictoryReviewHookState();
}

class _VictoryReviewHookState extends State<VictoryReviewHook> {
  bool _giftWheelReady = false;
  bool _grandRewardUnlocked = false;
  final DailyWheelRepository _wheelRepo = DailyWheelRepository();

  @override
  void initState() {
    super.initState();
    unawaited(
      AnalyticsService.instance.logLevelVictory(
        levelNumber: widget.levelNumber,
        earnedStars: widget.earnedStars,
      ),
    );
    unawaited(
      StoreReviewService.instance.maybeRequestReviewOnVictory(
        levelNumber: widget.levelNumber,
        earnedStars: widget.earnedStars,
      ),
    );
    unawaited(_syncDailyWheel());
  }

  Future<void> _syncDailyWheel() async {
    await _wheelRepo.consumeOnePerkLevel();
    await _wheelRepo.recordGameplayResult(
      chapterSlug: widget.chapterSlug,
      servedSimits: widget.servedSimits,
      earnedStars: widget.earnedStars,
      bestCombo: widget.bestCombo,
      score: widget.score,
      won: true,
      lostAnyLife: widget.lostAnyLife,
    );
    final st = await _wheelRepo.loadState();
    if (!mounted) return;
    final showGrand = st.grandRewardJustUnlocked;
    if (showGrand) {
      unawaited(_wheelRepo.consumeGrandRewardBanner());
    }
    if (st.phase == DailyWheelPhase.completedAwaitingGift || showGrand) {
      setState(() {
        _giftWheelReady = st.phase == DailyWheelPhase.completedAwaitingGift;
        _grandRewardUnlocked = showGrand;
      });
    }
  }

  Future<void> _openGiftWheel() async {
    final adService = GoogleRewardedAdService();
    try {
      final res = await showDialog<DailyWheelState>(
        context: context,
        builder: (_) => DailyGiftWheelDialog(
          repository: _wheelRepo,
          adController: adService,
        ),
      );
      if (mounted && res != null && res.phase == DailyWheelPhase.claimed) {
        setState(() => _giftWheelReady = false);
      }
    } finally {
      adService.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_giftWheelReady && !_grandRewardUnlocked) {
      return const SizedBox.shrink();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_grandRewardUnlocked)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xF078350F), Color(0xF0B45309)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFDE047), width: 2.0),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '🏆 30/30 BÜYÜK ÖDÜL KAZANDIN!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFEF08A),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Kalıcı "30 Gün Efsanesi" Altın Rozeti + 3 Gün Geçiş Reklamsız VIP + 5 Bölüm Altın Vardiya hesabına tanımlandı!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFFBEB),
                  ),
                ),
              ],
            ),
          ),
        if (_giftWheelReady)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xE608402E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF4ADE80), width: 1.8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'GÜNÜN GÖREVİ TAMAMLANDI!',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF86EFAC),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _openGiftWheel,
                    icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                    label: const Text(
                      'Hediye Çarkını Çevir!',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Sonsuz Mod bitiş ekranında (can bitince) #30 "Sonsuz Keyif: 500 Puan"
/// günlük görevini kaydeder ve tamamlandıysa Hediye Çarkı butonunu gösterir.
class EndlessDailyWheelHook extends StatefulWidget {
  const EndlessDailyWheelHook({
    super.key,
    required this.score,
    required this.servedSimits,
    required this.bestCombo,
  });

  final int score;
  final int servedSimits;
  final int bestCombo;

  @override
  State<EndlessDailyWheelHook> createState() => _EndlessDailyWheelHookState();
}

class _EndlessDailyWheelHookState extends State<EndlessDailyWheelHook> {
  bool _giftWheelReady = false;
  bool _grandRewardUnlocked = false;
  final DailyWheelRepository _wheelRepo = DailyWheelRepository();

  @override
  void initState() {
    super.initState();
    unawaited(_syncEndlessQuest());
  }

  Future<void> _syncEndlessQuest() async {
    await _wheelRepo.consumeOnePerkLevel();
    await _wheelRepo.recordGameplayResult(
      chapterSlug: 'kiraathane',
      servedSimits: widget.servedSimits,
      earnedStars: 0,
      bestCombo: widget.bestCombo,
      score: widget.score,
      won: false,
      lostAnyLife: true,
      isEndless: true,
    );
    final st = await _wheelRepo.loadState();
    if (!mounted) return;
    final showGrand = st.grandRewardJustUnlocked;
    if (showGrand) {
      unawaited(_wheelRepo.consumeGrandRewardBanner());
    }
    if (st.phase == DailyWheelPhase.completedAwaitingGift || showGrand) {
      setState(() {
        _giftWheelReady = st.phase == DailyWheelPhase.completedAwaitingGift;
        _grandRewardUnlocked = showGrand;
      });
    }
  }

  Future<void> _openGiftWheel() async {
    final adService = GoogleRewardedAdService();
    try {
      final res = await showDialog<DailyWheelState>(
        context: context,
        builder: (_) => DailyGiftWheelDialog(
          repository: _wheelRepo,
          adController: adService,
        ),
      );
      if (mounted && res != null && res.phase == DailyWheelPhase.claimed) {
        setState(() => _giftWheelReady = false);
      }
    } finally {
      adService.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_giftWheelReady && !_grandRewardUnlocked) {
      return const SizedBox.shrink();
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_grandRewardUnlocked)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xF078350F), Color(0xF0B45309)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFFDE047), width: 2.0),
            ),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '🏆 30/30 BÜYÜK ÖDÜL KAZANDIN!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFFEF08A),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Kalıcı "30 Gün Efsanesi" Altın Rozeti + 3 Gün Geçiş Reklamsız VIP + 5 Bölüm Altın Vardiya hesabına tanımlandı!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFFFBEB),
                  ),
                ),
              ],
            ),
          ),
        if (_giftWheelReady)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xE608402E),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF4ADE80), width: 1.8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'GÜNÜN GÖREVİ TAMAMLANDI!',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF86EFAC),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF22C55E),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _openGiftWheel,
                    icon: const Icon(Icons.card_giftcard_rounded, size: 18),
                    label: const Text(
                      'Hediye Çarkını Çevir!',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 10. kısım zafer kartında yeni açılan mekâna tek tıkla geçiş sağlayan kutu ve buton.
class NextChapterUnlockCallout extends StatefulWidget {
  const NextChapterUnlockCallout({
    super.key,
    required this.currentChapter,
    required this.progressRepository,
    required this.aimAssist,
    required this.soundEnabled,
    required this.cosmetics,
  });

  final SimitChapterId currentChapter;
  final ProgressRepository progressRepository;
  final bool aimAssist;
  final bool soundEnabled;
  final CosmeticLoadout cosmetics;

  @override
  State<NextChapterUnlockCallout> createState() =>
      _NextChapterUnlockCalloutState();
}

class _NextChapterUnlockCalloutState extends State<NextChapterUnlockCallout> {
  bool? _unlocked;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    unawaited(_checkUnlock());
  }

  Future<void> _checkUnlock() async {
    // Kayıt işlemi tamamlandıktan hemen sonra kilit durumunu oku.
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final ok = await NextChapterRouter.isNextChapterUnlocked(
      widget.currentChapter,
      widget.progressRepository,
    );
    if (mounted) {
      setState(() => _unlocked = ok);
    }
  }

  Future<void> _handleOpen() async {
    if (_opening) return;
    setState(() => _opening = true);
    await NextChapterRouter.openNextChapter(
      context,
      current: widget.currentChapter,
      progressRepository: widget.progressRepository,
      initialAimAssist: widget.aimAssist,
      initialSoundEnabled: widget.soundEnabled,
      cosmetics: widget.cosmetics,
    );
  }

  @override
  Widget build(BuildContext context) {
    final next = NextChapterRouter.nextChapterAfter(widget.currentChapter);
    if (next == null) return const SizedBox.shrink();
    final nextName = NextChapterRouter.displayName(next);

    if (_unlocked == null) {
      return const SizedBox(height: 8);
    }

    if (!_unlocked!) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0x28F59E0B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0x99F59E0B), width: 1.4),
        ),
        child: Text(
          '$nextName mekânını açmak için önceki kısımlardan birkaç yıldız daha topla!',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12.0,
            fontWeight: FontWeight.w700,
            color: Color(0xFFFDE68A),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xE00F4144),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF2DD4BF), width: 1.8),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'YENİ MEKÂN AÇILDI!',
                style: TextStyle(
                  fontSize: 11.0,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: Color(0xFF5EEAD4),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '$nextName · Bölüm 1 Hazır',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFF0FDFA),
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Geri dönmeden tek tıkla devam et',
                style: TextStyle(fontSize: 11.0, color: Color(0xFFCCFBF1)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: _opening ? null : _handleOpen,
            icon: const Icon(Icons.arrow_forward_rounded, size: 20),
            label: Text(
              'Yeni Mekâna Geç: $nextName',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
