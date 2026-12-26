import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/menu_music_service.dart';
import '../../../../data/services/interstitial_ad_service.dart';
import '../../../../data/services/rewarded_ad_service.dart';
import '../../../../data/services/score_share_service.dart';
import '../../../../data/services/vapur_audio_service.dart';
import '../../../../data/vapur_level_catalog.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/vapur_models.dart';
import '../../../../domain/models/vapur_rewards.dart';
import '../../../core/life_feedback_widgets.dart';
import '../../../core/next_chapter_router.dart';
import '../../../core/rewarded_revive_button.dart';
import '../../../core/single_touch_arena.dart';
import '../../../core/theme.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/vapur_view_model.dart';
import 'vapur_painter.dart';

/// Kadıköy–Beşiktaş vapur bölümünü oynatan tam ekran mobil görünüm.
class VapurGameScreen extends StatefulWidget {
  const VapurGameScreen({
    super.key,
    required this.level,
    required this.progressRepository,
    required this.initialAimAssist,
    this.initialSoundEnabled = true,
    this.cosmetics = CosmeticLoadout.defaultLoadout,
  });

  final VapurLevelDefinition level;
  final ProgressRepository progressRepository;
  final bool initialAimAssist;
  final bool initialSoundEnabled;
  final CosmeticLoadout cosmetics;

  @override
  State<VapurGameScreen> createState() => _VapurGameScreenState();
}

class _VapurGameScreenState extends State<VapurGameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late VapurViewModel _vm;
  late VapurAudioService _audioService;
  late GoogleRewardedAdService _rewardedAdService;
  bool _advancing = false;
  late Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    MenuMusicService.instance.enterGameplay();
    WidgetsBinding.instance.addObserver(this);
    _audioService = VapurAudioService(enabled: widget.initialSoundEnabled);
    _rewardedAdService = GoogleRewardedAdService();
    unawaited(_rewardedAdService.preload());
    _vm = _createVm(widget.level);
    _ticker = createTicker(_onTick)..start();
  }

  VapurViewModel _createVm(VapurLevelDefinition level) {
    return VapurViewModel(
      level: level,
      progressRepository: widget.progressRepository,
      audioPlayer: _audioService,
      cosmetics: widget.cosmetics,
      initialAimAssist: widget.initialAimAssist,
      initialSoundEnabled: widget.initialSoundEnabled,
      enableMechanicTutorials: true,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _vm.pauseGame();
    }
  }

  void _onTick(Duration elapsed) {
    if (_vm.phase == GamePhase.paused) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = _lastElapsed == Duration.zero
        ? 0.016
        : (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    if (dt > 0) _vm.tick(dt);
  }

  Future<void> _loadNextLevel() async {
    if (_advancing) return;
    if (_vm.earnedStars < 1) {
      Navigator.of(context).pop(false);
      return;
    }
    if (_vm.level.isSpecialOptional) {
      Navigator.of(context).pop(true);
      return;
    }
    final nextNum = _vm.level.levelNumber + 1;
    if (nextNum > VapurLevelCatalog.levels.length) {
      Navigator.of(context).pop(true);
      return;
    }
    final nextLevel = VapurLevelCatalog.byNumber(nextNum);
    _advancing = true;
    await InterstitialAdGate.instance.onLevelCompleted();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(
        builder: (_) => VapurGameScreen(
          level: nextLevel,
          progressRepository: widget.progressRepository,
          initialAimAssist: _vm.aimAssist,
          initialSoundEnabled: _vm.soundEnabled,
          cosmetics: widget.cosmetics,
        ),
      ),
    );
  }

  @override
  void dispose() {
    MenuMusicService.instance.exitGameplay();
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _vm.dispose();
    _audioService.dispose();
    _rewardedAdService.dispose();
    super.dispose();
  }

  Offset _toWorld(Offset local, Size size) {
    return Offset(
      (local.dx / size.width) * SharedThrowMechanics.worldWidth,
      (local.dy / size.height) * SharedThrowMechanics.worldHeight,
    );
  }

  Future<void> _shareScore() async {
    final starText = _vm.phase == GamePhase.won ? ' (${_vm.earnedStars}★)' : '';
    final text =
        '⛴️🕊️🥯 Simit-chi Kadıköy-Beşiktaş Bölüm ${_vm.level.levelNumber} (${_vm.level.name}) skor: ${_vm.score} puan$starText!';
    final usedNativeSheet = await ScoreShareService().shareScoreText(
      text: text,
      subject: 'Simit-chi Vapur Skorum',
      sharePositionOrigin: ScoreShareService.originFromContext(context),
    );
    if (!mounted || usedNativeSheet) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vapur skorun panoya kopyalandı!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<VapurHudSnapshot>(
      valueListenable: _vm.hudNotifier,
      builder: (context, hud, gameCanvasChild) {
        final shouldMuteTicker = hud.phase == GamePhase.paused;
        if (_ticker.muted != shouldMuteTicker) {
          _ticker.muted = shouldMuteTicker;
          if (!shouldMuteTicker) {
            _lastElapsed = Duration.zero;
          }
        }
        return PopScope(
          canPop: hud.phase != GamePhase.playing,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && hud.phase == GamePhase.playing) {
              _vm.pauseGame();
            }
          },
          child: Scaffold(
            backgroundColor: const Color(0xFF0C192C),
            body: SafeArea(
              child: Column(
                children: [
                  _buildTopHud(context, hud),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio:
                            SharedThrowMechanics.worldWidth /
                            SharedThrowMechanics.worldHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            gameCanvasChild!,
                            LifeLossOverlayListener(
                              tracker: _vm.lifeLossTracker,
                            ),
                            if (hud.phase == GamePhase.ready)
                              _buildReadyOverlay(),
                            if (hud.phase == GamePhase.playing &&
                                hud.activeMechanicTutorial != null)
                              _buildMechanicTutorialOverlay(
                                hud.activeMechanicTutorial!,
                              ),
                            if (hud.phase == GamePhase.paused)
                              _buildPausedOverlay(),
                            if (hud.phase == GamePhase.won)
                              _buildVictoryOverlay(),
                            if (hud.phase == GamePhase.lost)
                              _buildDefeatOverlay(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final canvasSize = Size(constraints.maxWidth, constraints.maxHeight);
          return RepaintBoundary(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SingleTouchArena(
                onDown: (pos) => _vm.onPointerDown(_toWorld(pos, canvasSize)),
                onMove: (pos) => _vm.onPointerMove(_toWorld(pos, canvasSize)),
                onUp: _vm.onPointerUp,
                onCancel: _vm.onPointerCancel,
                onSecondaryDown: (pos) =>
                    _vm.onSecondaryPointerDown(_toWorld(pos, canvasSize)),
                child: CustomPaint(
                  painter: VapurPainter(vm: _vm),
                  size: canvasSize,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopHud(BuildContext context, VapurHudSnapshot hud) {
    final isLowTime =
        hud.displaySeconds <= 10 && hud.phase == GamePhase.playing;
    final shiftProgress = hud.isBonusRush
        ? 1.0
        : (1.0 -
                (_vm.shiftTimeRemaining /
                    _vm.level.shiftDurationSeconds.clamp(1.0, 999.0)))
            .clamp(0.0, 1.0);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F2540),
        border: Border(
          bottom: BorderSide(color: Color(0xFF38BDF8), width: 1.5),
        ),
        boxShadow: [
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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 11),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Row(
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      tooltip: 'Duraklat',
                      icon: const Icon(
                        Icons.pause_rounded,
                        size: 24,
                        color: KiraathaneTheme.creamText,
                      ),
                      onPressed: hud.phase == GamePhase.playing
                          ? _vm.pauseGame
                          : () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _vm.level.isSpecialOptional
                                ? 'Özel · ${_vm.level.name}'
                                : 'Vapur B${_vm.level.levelNumber} · ${_vm.level.name}',
                            style: const TextStyle(
                              fontSize: 13.0,
                              color: Color(0xFFBAE6FD),
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 1),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${hud.score} p',
                                  style: const TextStyle(
                                    fontSize: 19.5,
                                    fontWeight: FontWeight.w900,
                                    color: KiraathaneTheme.creamText,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                HudLiveStars(
                                  score: hud.score,
                                  twoStarScore: _vm.level.twoStarScore,
                                  threeStarScore: _vm.level.threeStarScore,
                                ),
                                if (hud.combo >= 2) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF0284C7),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${hud.combo}x',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFFFEF08A),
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
                    const SizedBox(width: 6),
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
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: hud.isBonusRush
                                    ? const Color(0xFF78350F)
                                    : (isLowTime
                                        ? const Color(0xFF7F1D1D)
                                        : const Color(0xFF1E3A5F)),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: hud.isBonusRush
                                      ? const Color(0xFFFDE047)
                                      : (isLowTime
                                          ? const Color(0xFFEF4444)
                                          : const Color(0xFF38BDF8)),
                                  width: 1.3,
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        hud.isBonusRush
                                            ? Icons.bolt_rounded
                                            : Icons.timer_outlined,
                                        size: 17,
                                        color: hud.isBonusRush
                                            ? const Color(0xFFFEF08A)
                                            : (isLowTime
                                                ? const Color(0xFFFCA5A5)
                                                : KiraathaneTheme.creamText),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${hud.displaySeconds}s',
                                        style: TextStyle(
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.w900,
                                          height: 1.05,
                                          color: hud.isBonusRush
                                              ? const Color(0xFFFEF08A)
                                              : (isLowTime
                                                  ? const Color(0xFFFCA5A5)
                                                  : KiraathaneTheme.creamText),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 1.5),
                                  Text(
                                    hud.isBonusRush ? 'AKIN' : 'Kalan',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.05,
                                      color: (hud.isBonusRush
                                              ? const Color(0xFFFEF08A)
                                              : (isLowTime
                                                  ? const Color(0xFFFCA5A5)
                                                  : const Color(0xFFBAE6FD)))
                                          .withValues(alpha: 0.95),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            HudLivesHearts(
                              lives: hud.lives,
                              baseMaxLives: SharedThrowMechanics.maxLives,
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              icon: Icon(
                                hud.soundEnabled
                                    ? Icons.volume_up_rounded
                                    : Icons.volume_off_rounded,
                                size: 21,
                                color: hud.soundEnabled
                                    ? KiraathaneTheme.creamText
                                    : Colors.white54,
                              ),
                              onPressed: _vm.toggleSound,
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              icon: Icon(
                                hud.aimAssist
                                    ? Icons.gps_fixed_rounded
                                    : Icons.gps_off_rounded,
                                size: 21,
                                color: hud.aimAssist
                                    ? const Color(0xFF4ADE80)
                                    : Colors.white54,
                              ),
                              onPressed: _vm.toggleAimAssist,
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
            accentColor: const Color(0xFF38BDF8),
          ),
        ],
      ),
    );
  }

  Widget _buildReadyOverlay() {
    final l = _vm.level;
    return _VapurModalCard(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF0284C7),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                'KADIKÖY–BEŞİKTAŞ · BÖLÜM ${l.levelNumber}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: KiraathaneTheme.creamText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l.subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFFBAE6FD)),
            ),
            if (l.hasRivalCouple) ...[
              const SizedBox(height: 10),
              const _TipBox(
                text: 'Rakip Çift: Kalpli martıya çiftten önce simit at, bonus kap!',
              ),
            ],
            if (l.hasFishingRod) ...[
              const SizedBox(height: 8),
              const _TipBox(
                text: 'Olta Uyarısı: 1,5 sn içinde işaretli martıya simit ulaştırıp kurtar!',
              ),
            ],
            if (l.windStrength > 0) ...[
              const SizedBox(height: 8),
              const _TipBox(
                text: 'Poyraz Rüzgârı: Sağ üstteki rüzgâr okunu takip et, nişan halkası rüzgârı hesaba katar!',
              ),
            ],
            if (l.allowedSeagulls.any((g) => g.type == SeagullType.reis)) ...[
              const SizedBox(height: 8),
              const _TipBox(
                text: 'Reis Martı (+1 Can): İri Reis martıya 2 simit ulaştırırsan +1 Can kazanırsın!',
              ),
            ],
            const SizedBox(height: 16),
            ShiftGoalBanner(
              bonusTip: l.allowedSeagulls.any((g) => g.type == SeagullType.reis)
                  ? 'Reis Martıya 2 simit & 5x Kombo → +1 Can'
                  : '5x Kombo (üst üste 5 isabet) → +1 Can',
            ),
              const SizedBox(height: 10),
              SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _vm.startLevel,
                child: const Text('Vapur Kalkıyor — Başla!'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMechanicTutorialOverlay(VapurMechanicTutorial type) {
    final isCouple = type == VapurMechanicTutorial.rivalCouple;
    return _VapurModalCard(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCouple
                    ? const Color(0xFF881337)
                    : const Color(0xFF78350F),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCouple ? Icons.favorite_rounded : Icons.phishing_rounded,
                size: 32,
                color: isCouple
                    ? const Color(0xFFFDA4AF)
                    : const Color(0xFFFDE047),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isCouple ? 'Rakip Çift Geldi!' : 'Olta Uyarısı!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: KiraathaneTheme.creamText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isCouple
                  ? 'Yanındaki çift kalpli (❤️) martıya simit atmaya hazırlanıyor.\n\n• Onlardan ÖNCE sen simit ulaştırırsan bonus puan kaparsın!\n• Onlar önce ulaştırırsa 1 hak gider ve seri sıfırlanır.'
                  : 'Ekranın kenarından kırmızı işaretli martıya doğru olta yaklaşıyor.\n\n• 1,5 saniye içinde o martıya simit ulaştırırsan kurtulur ve bonus alırsın!\n• Yetişemezsen acemi balıkçı martıyı çeker ve 1 hak gider.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFFBAE6FD),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _vm.dismissMechanicTutorial,
                child: const Text('Anladım, Devam Et!'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPausedOverlay() {
    return _VapurModalCard(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Güverte Molası',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: KiraathaneTheme.creamText,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _vm.resumeGame,
                child: const Text('Devam Et'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _vm.restartLevel,
                child: const Text('Bölümü Baştan Başlat'),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Vapur Bölümlerine Dön',
                style: TextStyle(color: Color(0xFFBAE6FD)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVictoryOverlay() {
    final hasNext =
        !_vm.level.isSpecialOptional &&
        _vm.level.levelNumber < VapurLevelCatalog.levels.length;
    final unlockedPostcard = _vm.earnedStars >= 3
        ? VapurPostcardCatalog.byLevel(_vm.level.levelNumber)
        : null;
    return _VapurModalCard(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              hasNext ? 'Helal Olsun Kaptan!' : 'Beşiktaş İskelesine Yanaştık!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: Color(0xFF86EFAC),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${_vm.level.name} tamamlandı!',
              style: const TextStyle(fontSize: 12.5, color: Color(0xFFBAE6FD)),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final on = i < _vm.earnedStars;
                return Icon(
                  on ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 36,
                  color: on ? const Color(0xFFFBBF24) : Colors.white24,
                );
              }),
            ),
            if (unlockedPostcard != null) ...[
              const SizedBox(height: 10),
              _TipBox(
                text:
                    'Yeni İstanbul Kartpostalı Açıldı: ${unlockedPostcard.title}!',
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'Skor: ${_vm.score} · Martı: ${_vm.servedCount} · En İyi Seri: ${_vm.bestCombo}x',
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: KiraathaneTheme.creamText,
              ),
            ),
            const SizedBox(height: 16),
            VictoryReviewHook(
                  levelNumber: _vm.level.levelNumber,
                  earnedStars: _vm.earnedStars,
                  chapterSlug: 'vapur',
                  servedSimits: _vm.servedCount,
                  bestCombo: _vm.bestCombo,
                  score: _vm.score,
                  lostAnyLife: _vm.lives < 3,
                ),
            if (hasNext)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _loadNextLevel,
                  child: Text(
                    'Sonraki Bölüme Geç (Bölüm ${_vm.level.levelNumber + 1})',
                  ),
                ),
              )
            else ...[
              NextChapterUnlockCallout(
                currentChapter: SimitChapterId.vapur,
                progressRepository: widget.progressRepository,
                aimAssist: _vm.aimAssist,
                soundEnabled: _vm.soundEnabled,
                cosmetics: widget.cosmetics,
              ),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _loadNextLevel,
                  child: const Text('Vapur Bölümlerine Dön'),
                ),
              ),
            ],
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _shareScore,
                icon: const Icon(Icons.share_rounded, size: 17),
                label: const Text('Skorumu Paylaş'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _vm.restartLevel,
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text('Tekrar Oyna'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefeatOverlay() {
    return _VapurModalCard(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Martılar Kaçtı!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFCA5A5),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Sefer bitimine ${_vm.shiftTimeRemaining.ceil()} sn kala ${_vm.lostLivesCount} hak kaybettin.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFFBAE6FD)),
            ),
            const SizedBox(height: 14),
          DefeatReasonsCard(reasons: _vm.lifeLossTracker.reasons),
          const SizedBox(height: 10),
            Text(
              'Skor: ${_vm.score} · Beslenen Martı: ${_vm.servedCount}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: KiraathaneTheme.creamText,
              ),
            ),
            const SizedBox(height: 16),
            if (_vm.canUseRewardedRevive && _rewardedAdService.isSupported) ...[
              RewardedReviveButton(
                adController: _rewardedAdService,
                onReviveGranted: _vm.reviveWithRewardedLife,
                label: 'Reklam İzle · +1 Canla Devam Et',
              ),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _vm.restartLevel,
                child: const Text('Tekrar Dene'),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'Vapur Bölümlerine Dön',
                style: TextStyle(color: Color(0xFFBAE6FD)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VapurModalCard extends StatelessWidget {
  const _VapurModalCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xDD071222),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF0F2540),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF38BDF8), width: 1.4),
        ),
        child: child,
      ),
    );
  }
}

class _TipBox extends StatelessWidget {
  const _TipBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: const Color(0xFF1E3A5F),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFACC15)),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 11.5, color: Color(0xFFFEF9C3)),
      ),
    );
  }
}
