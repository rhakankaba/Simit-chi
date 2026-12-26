import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../data/hamam_level_catalog.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/menu_music_service.dart';
import '../../../../data/services/hamam_audio_service.dart';
import '../../../../data/services/interstitial_ad_service.dart';
import '../../../../data/services/rewarded_ad_service.dart';
import '../../../../data/services/score_share_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/hamam_models.dart';
import '../../../core/life_feedback_widgets.dart';
import '../../../core/next_chapter_router.dart';
import '../../../core/rewarded_revive_button.dart';
import '../../../core/single_touch_arena.dart';
import '../../../core/theme.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/hamam_view_model.dart';
import 'hamam_painter.dart';

/// "Türk Hamamı" oynanış ekranı — geri tuşu ve arka plana geçişte otomatik duraklatır.
class HamamGameScreen extends StatefulWidget {
  const HamamGameScreen({
    super.key,
    required this.level,
    required this.progressRepository,
    required this.initialAimAssist,
    required this.initialSoundEnabled,
    this.cosmetics = CosmeticLoadout.defaultLoadout,
  });

  final HamamLevelDefinition level;
  final ProgressRepository progressRepository;
  final bool initialAimAssist;
  final bool initialSoundEnabled;
  final CosmeticLoadout cosmetics;

  @override
  State<HamamGameScreen> createState() => _HamamGameScreenState();
}

class _HamamGameScreenState extends State<HamamGameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late HamamAudioService _audioService;
  late GoogleRewardedAdService _rewardedAdService;
  bool _advancing = false;
  late HamamViewModel _vm;
  late Ticker _ticker;
  Duration _lastElapsed = Duration.zero;
  Size _canvasSize = const Size(
    SharedThrowMechanics.worldWidth,
    SharedThrowMechanics.worldHeight,
  );

  @override
  void initState() {
    super.initState();
    MenuMusicService.instance.enterGameplay();
    WidgetsBinding.instance.addObserver(this);
    _audioService = HamamAudioService(enabled: widget.initialSoundEnabled);
    _rewardedAdService = GoogleRewardedAdService();
    unawaited(_rewardedAdService.preload());
    _vm = HamamViewModel(
      level: widget.level,
      progressRepository: widget.progressRepository,
      audioPlayer: _audioService,
      initialAimAssist: widget.initialAimAssist,
      initialSoundEnabled: widget.initialSoundEnabled,
      cosmetics: widget.cosmetics,
    );
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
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
        : (elapsed - _lastElapsed).inMicroseconds / 1e6;
    _lastElapsed = elapsed;
    _vm.tick(dt);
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

  Offset _toWorld(Offset local) {
    final sx = _canvasSize.width > 0
        ? SharedThrowMechanics.worldWidth / _canvasSize.width
        : 1.0;
    final sy = _canvasSize.height > 0
        ? SharedThrowMechanics.worldHeight / _canvasSize.height
        : 1.0;
    return Offset(local.dx * sx, local.dy * sy);
  }

  void _handleBackButton() {
    if (_vm.phase == GamePhase.playing) {
      _vm.pauseGame();
      return;
    }
    Navigator.of(context).pop(_vm.phase == GamePhase.won);
  }

  Future<void> _openNextLevel() async {
    if (_advancing) return;
    if (_vm.earnedStars < 1) {
      Navigator.of(context).pop(false);
      return;
    }
    final nextNum = widget.level.levelNumber + 1;
    if (nextNum > HamamLevelCatalog.levels.length) {
      Navigator.of(context).pop(true);
      return;
    }
    final nextDef = HamamLevelCatalog.byNumber(nextNum);
    _advancing = true;
    await InterstitialAdGate.instance.onLevelCompleted();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(
        builder: (_) => HamamGameScreen(
          level: nextDef,
          progressRepository: widget.progressRepository,
          initialAimAssist: _vm.aimAssist,
          initialSoundEnabled: _vm.soundEnabled,
          cosmetics: widget.cosmetics,
        ),
      ),
    );
  }

  Future<void> _shareScore() async {
    final starsStr = '★' * _vm.earnedStars;
    final usedNativeSheet = await ScoreShareService().shareScoreText(
      text:
          'Simit-chi — Türk Hamamı Bölüm ${widget.level.levelNumber} (${widget.level.name}): '
          '${_vm.score} puan $starsStr • ${_vm.servedCount} müşteriye sıcacık simit ulaştırdım!',
      sharePositionOrigin: ScoreShareService.originFromContext(context),
    );
    if (!mounted || usedNativeSheet) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Türk Hamamı skorun panoya kopyalandı!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBackButton();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1F1B17),
        body: SafeArea(
          child: Center(
            child: AspectRatio(
              aspectRatio:
                  SharedThrowMechanics.worldWidth /
                  SharedThrowMechanics.worldHeight,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  _canvasSize = constraints.biggest;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      SingleTouchArena(
                        onDown: (pos) => _vm.onPointerDown(_toWorld(pos)),
                        onMove: (pos) => _vm.onPointerMove(_toWorld(pos)),
                        onUp: _vm.onPointerUp,
                        onCancel: _vm.onPointerCancel,
                        onSecondaryDown: (pos) =>
                            _vm.onSecondaryPointerDown(_toWorld(pos)),
                        onSecondaryMove: (pos) =>
                            _vm.onSecondaryPointerMove(_toWorld(pos)),
                        onSecondaryUp: _vm.onSecondaryPointerUp,
                        onSecondaryCancel: _vm.onSecondaryPointerUp,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: HamamPainter(vm: _vm),
                            isComplex: true,
                            willChange: true,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 56,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: LifeLossOverlayListener(
                          tracker: _vm.lifeLossTracker,
                        ),
                      ),
                      ValueListenableBuilder<HamamHudSnapshot>(
                        valueListenable: _vm.hudNotifier,
                        builder: (context, hud, _) {
                          final shouldMuteTicker =
                              hud.phase == GamePhase.paused;
                          if (_ticker.muted != shouldMuteTicker) {
                            _ticker.muted = shouldMuteTicker;
                            if (!shouldMuteTicker) {
                              _lastElapsed = Duration.zero;
                            }
                          }
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              Positioned(
                                top: 6,
                                left: 8,
                                right: 8,
                                child: _buildHudBar(hud),
                              ),
                              if (hud.phase == GamePhase.ready)
                                _buildReadyOverlay(),
                              if (hud.phase == GamePhase.paused)
                                _buildPauseOverlay(),
                              if (hud.phase == GamePhase.won)
                                _buildResultOverlay(won: true),
                              if (hud.phase == GamePhase.lost)
                                _buildResultOverlay(won: false),
                            ],
                          );
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHudBar(HamamHudSnapshot hud) {
    final shiftProgress = (1.0 -
            (_vm.shiftTimeRemaining /
                widget.level.shiftDurationSeconds.clamp(1.0, 999.0)))
        .clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xE61F1B17),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2DD4BF), width: 1.4),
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
                        onTap: _handleBackButton,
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
                              'Hamam B${widget.level.levelNumber}: ${widget.level.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFCCFBF1),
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
                                    '${hud.score} p',
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFFFBBF24),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  HudLiveStars(
                                    score: hud.score,
                                    twoStarScore: widget.level.twoStarScore,
                                    threeStarScore: widget.level.threeStarScore,
                                    size: 14.5,
                                  ),
                                  if (hud.combo >= 2) ...[
                                    const SizedBox(width: 5),
                                    Text(
                                      '${hud.combo}x',
                                      style: const TextStyle(
                                        fontSize: 12.0,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF4ADE80),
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
                                  color: hud.displaySeconds <= 10
                                      ? const Color(0xFF7F1D1D)
                                      : const Color(0xFF134E4A),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: hud.displaySeconds <= 10
                                        ? const Color(0xFFEF4444)
                                        : const Color(0xFF2DD4BF),
                                    width: 1.2,
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${hud.displaySeconds}s',
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w900,
                                        height: 1.05,
                                        color: hud.isPestemalCovered
                                            ? const Color(0xFF7DD3FC)
                                            : (hud.displaySeconds <= 10
                                                ? const Color(0xFFFCA5A5)
                                                : const Color(0xFFCCFBF1)),
                                      ),
                                    ),
                                    Text(
                                      hud.isPestemalCovered ? '½x' : 'Kalan',
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.05,
                                        color: hud.displaySeconds <= 10
                                            ? const Color(0xFFFCA5A5)
                                            : Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 5),
                              HudLivesHearts(
                                lives: hud.lives,
                                baseMaxLives: SharedThrowMechanics.maxLives,
                              ),
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: _vm.toggleSound,
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: Icon(
                                    hud.soundEnabled
                                        ? Icons.volume_up_rounded
                                        : Icons.volume_off_rounded,
                                    size: 20,
                                    color: Colors.white70,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              InkWell(
                                onTap: _vm.toggleAimAssist,
                                child: Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: Icon(
                                    hud.aimAssist
                                        ? Icons.gps_fixed_rounded
                                        : Icons.gps_off_rounded,
                                    size: 20,
                                    color: hud.aimAssist
                                        ? const Color(0xFF4ADE80)
                                        : Colors.white38,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 2),
                              InkWell(
                                onTap: hud.phase == GamePhase.playing
                                    ? _vm.pauseGame
                                    : null,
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
              accentColor: const Color(0xFF2DD4BF),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadyOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.62),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(22),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2A2B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF2DD4BF), width: 1.8),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'TÜRK HAMAMI — BÖLÜM ${widget.level.levelNumber}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: Color(0xFF5EEAD4),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.level.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: KiraathaneTheme.creamText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.level.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: Color(0xFFCCFBF1)),
              ),
              const SizedBox(height: 16),
              ShiftGoalBanner(
                bonusTip: widget.level.levelNumber >= 5
                    ? 'Hamam Ağası & 5x Kombo → +1 Can'
                    : '5x Kombo (üst üste 5 isabet) → +1 Can',
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: _vm.startLevel,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Hamama Başla!'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.65),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2A2B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF2DD4BF)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Duraklatıldı',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: KiraathaneTheme.creamText,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F766E),
                  ),
                  onPressed: _vm.resumeGame,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Devam Et'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _vm.restartLevel,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Yeniden Başla'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Hamam Bölümlerine Dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultOverlay({required bool won}) {
    return Container(
      color: Colors.black.withValues(alpha: 0.72),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(22),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1F2A2B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: won ? const Color(0xFF2DD4BF) : const Color(0xFFEF4444),
            width: 1.8,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                won ? 'Sıhhatler Olsun!' : 'Canlar Bitti!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: won
                      ? const Color(0xFF5EEAD4)
                      : const Color(0xFFFCA5A5),
                ),
              ),
              if (won) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                    (i) => Icon(
                      i < _vm.earnedStars
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 32,
                      color: const Color(0xFFFACC15),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              if (!won) ...[
                DefeatReasonsCard(reasons: _vm.lifeLossTracker.reasons),
                const SizedBox(height: 10),
              ],
              Text(
                'Skor: ${_vm.score} • Servis: ${_vm.servedCount} kişi • En İyi Seri: ${_vm.bestCombo}x',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFFCCFBF1),
                ),
              ),
              const SizedBox(height: 16),
              if (won) ...[
                VictoryReviewHook(
                  levelNumber: widget.level.levelNumber,
                  earnedStars: _vm.earnedStars,
                  chapterSlug: 'hamam',
                  servedSimits: _vm.servedCount,
                  bestCombo: _vm.bestCombo,
                  score: _vm.score,
                  lostAnyLife: _vm.lives < 3,
                ),
                if (widget.level.levelNumber <
                    HamamLevelCatalog.levels.length) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F766E),
                      ),
                      onPressed: _openNextLevel,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        'Sonraki Bölüm (${widget.level.levelNumber + 1})',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ] else
                  NextChapterUnlockCallout(
                    currentChapter: SimitChapterId.hamam,
                    progressRepository: widget.progressRepository,
                    aimAssist: _vm.aimAssist,
                    soundEnabled: _vm.soundEnabled,
                    cosmetics: widget.cosmetics,
                  ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _shareScore,
                    icon: const Icon(Icons.share_rounded, size: 18),
                    label: const Text('Skoru Paylaş'),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (!won &&
                  _vm.canUseRewardedRevive &&
                  _rewardedAdService.isSupported) ...[
                RewardedReviveButton(
                  adController: _rewardedAdService,
                  onReviveGranted: _vm.reviveWithRewardedLife,
                  label: 'Reklam İzle · +1 Canla Devam Et',
                ),
                const SizedBox(height: 8),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _vm.restartLevel,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Tekrar Oyna'),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(context).pop(won),
                child: const Text('Hamam Bölümlerine Dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
