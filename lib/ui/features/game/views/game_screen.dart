import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../data/level_catalog.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/menu_music_service.dart';
import '../../../../data/services/interstitial_ad_service.dart';
import '../../../../data/services/rewarded_ad_service.dart';
import '../../../../data/services/score_share_service.dart';
import '../../../../data/services/sfx_audio_service.dart';
import '../../../../data/services/voice_audio_service.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/level_definition.dart';
import '../../../core/life_feedback_widgets.dart';
import '../../../core/next_chapter_router.dart';
import '../../../core/rewarded_revive_button.dart';
import '../../../core/single_touch_arena.dart';
import '../../../core/theme.dart';
import '../view_models/game_view_model.dart';
import 'kiraathane_painter.dart';
import 'tutorial_hand_overlay.dart';

/// Tek bir kıraathane bölümünü oynatan tam ekran mobil oyun görünümü.
class GameScreen extends StatefulWidget {
  const GameScreen({
    super.key,
    required this.level,
    required this.progressRepository,
    required this.initialAimAssist,
    this.initialSoundEnabled = true,
    this.showTutorialOnStart = false,
    this.cosmetics = CosmeticLoadout.defaultLoadout,
  });

  final LevelDefinition level;
  final ProgressRepository progressRepository;
  final bool initialAimAssist;
  final bool initialSoundEnabled;
  final bool showTutorialOnStart;
  final CosmeticLoadout cosmetics;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late GameViewModel _vm;
  late VoiceAudioService _voiceService;
  late SfxAudioService _sfxService;
  late GoogleRewardedAdService _rewardedAdService;
  bool _advancing = false;
  late Ticker _ticker;
  Duration _lastElapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    MenuMusicService.instance.enterGameplay();
    WidgetsBinding.instance.addObserver(this);
    _voiceService = VoiceAudioService(enabled: widget.initialSoundEnabled);
    _sfxService = SfxAudioService(enabled: widget.initialSoundEnabled);
    _rewardedAdService = GoogleRewardedAdService();
    if (_rewardedAdService.isSupported) {
      _rewardedAdService.preload();
    }
    _vm = _createViewModel(widget.level);
    _ticker = createTicker(_onTick)..start();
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

  GameViewModel _createViewModel(LevelDefinition level) {
    return GameViewModel(
      level: level,
      progressRepository: widget.progressRepository,
      voicePlayer: _voiceService,
      sfxPlayer: _sfxService,
      cosmetics: widget.cosmetics,
      initialAimAssist: widget.initialAimAssist,
      initialSoundEnabled: widget.initialSoundEnabled,
      initialShowTutorial: widget.showTutorialOnStart,
    );
  }

  void _onTick(Duration elapsed) {
    if (_vm.phase == GamePhase.paused || _lastElapsed == Duration.zero) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = (elapsed - _lastElapsed).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    if (dt > 0) {
      _vm.tick(dt);
    }
  }

  Future<void> _loadNextLevel() async {
    if (_advancing) return;
    if (_vm.earnedStars < 1) {
      Navigator.of(context).pop(false);
      return;
    }
    final nextNumber = _vm.level.levelNumber + 1;
    if (nextNumber > LevelCatalog.levels.length) {
      Navigator.of(context).pop(true);
      return;
    }
    final nextLevel = LevelCatalog.byNumber(nextNumber);
    _advancing = true;
    await InterstitialAdGate.instance.onLevelCompleted();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(
        builder: (_) => GameScreen(
          level: nextLevel,
          progressRepository: widget.progressRepository,
          initialAimAssist: _vm.aimAssist,
          initialSoundEnabled: _vm.soundEnabled,
          showTutorialOnStart: false,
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
    _voiceService.dispose();
    _sfxService.dispose();
    _rewardedAdService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Oyun alanı CustomPaint doğrudan _vm'i dinleyerek 60fps boyanır;
    // üst HUD ve katmanlar ise yalnızca HudSnapshot değişince yeniden kurulur!
    return ValueListenableBuilder<HudSnapshot>(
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
            backgroundColor: KiraathaneTheme.bgDark,
            body: SafeArea(
              child: Column(
                children: [
                  _buildTopHud(context, hud),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio:
                            GameViewModel.worldWidth /
                            GameViewModel.worldHeight,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            gameCanvasChild!,
                            LifeLossOverlayListener(
                              tracker: _vm.lifeLossTracker,
                            ),
                            if (hud.showTutorial)
                              TutorialHandOverlay(
                                onDismiss: _vm.dismissTutorial,
                              ),
                            if (hud.phase == GamePhase.ready)
                              _buildReadyOverlay(),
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
                child: CustomPaint(
                  painter: KiraathanePainter(vm: _vm),
                  size: canvasSize,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Offset _toWorld(Offset local, Size size) {
    return Offset(
      (local.dx / size.width) * GameViewModel.worldWidth,
      (local.dy / size.height) * GameViewModel.worldHeight,
    );
  }

  Future<void> _shareScore() async {
    final modeText = _vm.isEndless
        ? 'Sonsuz Modda (Dalga ${_vm.endlessWave})'
        : 'Bölüm ${_vm.level.levelNumber}\'de';
    final starText = _vm.phase == GamePhase.won ? ' (${_vm.earnedStars}★)' : '';
    final shareText =
        '☕🥯 Simit-chi $modeText ${_vm.score} puan$starText ve ${_vm.servedCount} simit yetiştirdim! Sen amcaların çayı bitmeden yetişebilir misin?';
    final usedNativeSheet = await ScoreShareService().shareScoreText(
      text: shareText,
      sharePositionOrigin: ScoreShareService.originFromContext(context),
    );
    if (!mounted || usedNativeSheet) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Skorun panoya kopyalandı, istediğin yerde paylaşabilirsin!',
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _buildTopHud(BuildContext context, HudSnapshot hud) {
    final seconds = hud.displaySeconds;
    final isLowTime =
        !_vm.isEndless && seconds <= 10 && hud.phase == GamePhase.playing;

    final shiftProgress = _vm.isEndless
        ? 0.0
        : (1.0 -
                (_vm.shiftTimeRemaining /
                    _vm.level.shiftDurationSeconds.clamp(1.0, 999.0)))
            .clamp(0.0, 1.0);

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF28180E),
        border: Border(
          bottom: BorderSide(color: Color(0xFFD97706), width: 1.5),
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
                    // Geri / Duraklat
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
                      onPressed: _vm.phase == GamePhase.playing
                          ? _vm.pauseGame
                          : () => Navigator.of(context).pop(true),
                    ),
                    const SizedBox(width: 4),
                    // Bölüm & Skor
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _vm.isEndless
                                ? 'Sonsuz Mod · Dalga ${_vm.endlessWave}'
                                : 'Bölüm ${_vm.level.levelNumber} · ${_vm.level.maxPeoplePerTable} Kişi/Masa',
                            style: const TextStyle(
                              fontSize: 13.0,
                              color: KiraathaneTheme.warmSubtext,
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
                                  '${_vm.score} p',
                                  style: const TextStyle(
                                    fontSize: 19.5,
                                    fontWeight: FontWeight.w900,
                                    color: KiraathaneTheme.creamText,
                                  ),
                                ),
                                if (!_vm.isEndless) ...[
                                  const SizedBox(width: 5),
                                  HudLiveStars(
                                    score: _vm.score,
                                    twoStarScore: _vm.level.twoStarScore,
                                    threeStarScore: _vm.level.threeStarScore,
                                  ),
                                ],
                                if (_vm.combo >= 2) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFB45309),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${_vm.combo}x',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFFFEF3C7),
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
                    // Sağ blok: Süre + Can + Ses + Nişan (dar ekranda taşmadan ölçeklenir)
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
                            // Vardiya geri sayım kapsülü
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isLowTime
                                    ? const Color(0xFF7F1D1D)
                                    : const Color(0xFF3A2416),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isLowTime
                                      ? const Color(0xFFEF4444)
                                      : const Color(0xFFD97706),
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
                                        Icons.timer_outlined,
                                        size: 17,
                                        color: isLowTime
                                            ? const Color(0xFFFCA5A5)
                                            : KiraathaneTheme.creamText,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${seconds}s',
                                        style: TextStyle(
                                          fontSize: 17.5,
                                          fontWeight: FontWeight.w900,
                                          height: 1.05,
                                          color: isLowTime
                                              ? const Color(0xFFFCA5A5)
                                              : KiraathaneTheme.creamText,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 1.5),
                                  Text(
                                    _vm.isEndless ? 'Süre' : 'Kalan',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      height: 1.05,
                                      color: (isLowTime
                                              ? const Color(0xFFFCA5A5)
                                              : KiraathaneTheme.warmSubtext)
                                          .withValues(alpha: 0.95),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Evrensel Kırmızı Kalpli Can Göstergesi
                            HudLivesHearts(
                              lives: _vm.lives,
                              baseMaxLives: GameViewModel.maxLives,
                            ),
                            const SizedBox(width: 4),
                            // Ses Aç / Kapa
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              tooltip: _vm.soundEnabled
                                  ? 'Sesleri Kapat'
                                  : 'Sesleri Aç',
                              icon: Icon(
                                _vm.soundEnabled
                                    ? Icons.volume_up_rounded
                                    : Icons.volume_off_rounded,
                                size: 21,
                                color: _vm.soundEnabled
                                    ? KiraathaneTheme.creamText
                                    : KiraathaneTheme.warmSubtext,
                              ),
                              onPressed: _vm.toggleSound,
                            ),
                            // Nişan Yardımı aç/kapa
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 32,
                                minHeight: 32,
                              ),
                              tooltip: _vm.aimAssist
                                  ? 'Nişan Yardımı Açık (Usta Moduna Geç)'
                                  : 'Usta Modu (Nişan Yardımını Aç)',
                              icon: Icon(
                                _vm.aimAssist
                                    ? Icons.gps_fixed_rounded
                                    : Icons.gps_off_rounded,
                                size: 21,
                                color: _vm.aimAssist
                                    ? const Color(0xFF4ADE80)
                                    : KiraathaneTheme.warmSubtext,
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
          if (!_vm.isEndless) HudShiftProgressBar(progress: shiftProgress),
        ],
      ),
    );
  }

  Widget _buildReadyOverlay() {
    final level = _vm.level;
    return _OverlayCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: level.isEndless
                  ? const Color(0xFF7C2D12)
                  : KiraathaneTheme.baizeGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              level.isEndless
                  ? 'SONSUZ MOD · ARTAN ZORLUK'
                  : 'BÖLÜM ${level.levelNumber} · ${level.maxPeoplePerTable} KİŞİ / MASA',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: Color(0xFFDCFCE7),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            level.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: KiraathaneTheme.creamText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            level.subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: KiraathaneTheme.warmSubtext,
            ),
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MiniStat(
                  label: level.isEndless ? 'Süre' : 'Vardiya',
                  value: level.isEndless
                      ? 'Sonsuz'
                      : '${level.shiftDurationSeconds.round()} sn',
                ),
                const SizedBox(width: 8),
                _MiniStat(label: 'Masa', value: '${level.tables.length} adet'),
                const SizedBox(width: 8),
                _MiniStat(label: 'Koltuk', value: '${level.totalSeats} kişi'),
              ],
            ),
          ),
          if (level.maxPeoplePerTable >= 2) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF3A2416),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: KiraathaneTheme.amberGold),
              ),
              child: Text(
                'Koltuk Bazlı Nişan: Aynı masada ${level.maxPeoplePerTable} amca oturabilir. Her amcanın kendi tabağına ayrı ayrı nişan al!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFFFEF3C7),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          ShiftGoalBanner(
            isEndless: _vm.isEndless,
            bonusTip: _vm.level.levelNumber >= 5
                ? 'Çaycıya 2 simit & 5x Kombo → +1 Can'
                : '5x Kombo (üst üste 5 isabet) → +1 Can',
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _vm.startLevel,
              child: const Text('Vardiyaya Başla'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPausedOverlay() {
    return _OverlayCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Çay Molası',
            style: TextStyle(
              fontSize: 22,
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
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: KiraathaneTheme.creamText,
                side: const BorderSide(color: KiraathaneTheme.cardBorder),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
              onPressed: _vm.restartLevel,
              child: const Text('Bölümü Baştan Başlat'),
            ),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Bölüm Seçimine Dön',
              style: TextStyle(color: KiraathaneTheme.warmSubtext),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVictoryOverlay() {
    final hasNext = _vm.level.levelNumber < LevelCatalog.levels.length;
    return _OverlayCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Eline Sağlık Yeğenim!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w900,
              color: Color(0xFF86EFAC),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Bölüm ${_vm.level.levelNumber} vardiyası tamamlandı!',
            style: const TextStyle(
              fontSize: 12.5,
              color: KiraathaneTheme.warmSubtext,
            ),
          ),
          const SizedBox(height: 12),
          // 1-3 Yıldız
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(3, (i) {
              final earned = i < _vm.earnedStars;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  earned ? Icons.star_rounded : Icons.star_outline_rounded,
                  size: 38,
                  color: earned
                      ? const Color(0xFFFBBF24)
                      : Colors.white.withValues(alpha: 0.25),
                ),
              );
            }),
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MiniStat(label: 'Skor', value: '${_vm.score}'),
                const SizedBox(width: 8),
                _MiniStat(label: 'Simit', value: '${_vm.servedCount}'),
                const SizedBox(width: 8),
                _MiniStat(label: 'En İyi Seri', value: '${_vm.bestCombo}x'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          VictoryReviewHook(
                  levelNumber: _vm.level.levelNumber,
                  earnedStars: _vm.earnedStars,
                  chapterSlug: 'kiraathane',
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
                child: const Text('Sonraki Bölüme Geç'),
              ),
            )
          else ...[
            NextChapterUnlockCallout(
              currentChapter: SimitChapterId.kiraathane,
              progressRepository: widget.progressRepository,
              aimAssist: _vm.aimAssist,
              soundEnabled: _vm.soundEnabled,
              cosmetics: widget.cosmetics,
            ),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: KiraathaneTheme.creamText,
                  side: const BorderSide(color: KiraathaneTheme.cardBorder),
                ),
                onPressed: _loadNextLevel,
                child: const Text('Kıraathane Bölümlerine Dön'),
              ),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: KiraathaneTheme.creamText,
                side: const BorderSide(color: KiraathaneTheme.cardBorder),
              ),
              onPressed: _shareScore,
              icon: const Icon(Icons.share_rounded, size: 17),
              label: const Text('Skorumu Paylaş'),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: _vm.restartLevel,
            child: const Text(
              'Daha Fazla Yıldız İçin Tekrar Oyna',
              style: TextStyle(color: KiraathaneTheme.warmSubtext),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDefeatOverlay() {
    return _OverlayCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Çaylar Soğudu!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: Color(0xFFFCA5A5),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _vm.isEndless
                ? 'Sonsuz Modda ${_vm.endlessElapsed.floor()} sn dayandın ve ${_vm.expiredTeaCount} amcanın çayı bitti.'
                : 'Vardiyanın bitmesine ${_vm.shiftTimeRemaining.ceil()} sn kala ${_vm.expiredTeaCount} amcanın çayı bitti.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: KiraathaneTheme.warmSubtext,
            ),
          ),
          const SizedBox(height: 10),
          DefeatReasonsCard(reasons: _vm.lifeLossTracker.reasons),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MiniStat(label: 'Skor', value: '${_vm.score}'),
                const SizedBox(width: 8),
                _MiniStat(label: 'Yetişen', value: '${_vm.servedCount}'),
                const SizedBox(width: 8),
                _MiniStat(label: 'Iska', value: '${_vm.missedCount}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (_vm.isEndless)
            EndlessDailyWheelHook(
              score: _vm.score,
              servedSimits: _vm.servedCount,
              bestCombo: _vm.bestCombo,
            ),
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
              child: const Text('Taze Tepsiyle Tekrar Dene'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: KiraathaneTheme.creamText,
                side: const BorderSide(color: KiraathaneTheme.cardBorder),
              ),
              onPressed: _shareScore,
              icon: const Icon(Icons.share_rounded, size: 17),
              label: const Text('Skorumu Paylaş'),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Bölümlere Dön',
              style: TextStyle(color: KiraathaneTheme.warmSubtext),
            ),
          ),
        ],
      ),
    );
  }
}

class _OverlayCard extends StatelessWidget {
  const _OverlayCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xDD140B06),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: KiraathaneTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: KiraathaneTheme.cardBorder, width: 1.5),
          boxShadow: const [
            BoxShadow(
              color: Colors.black54,
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: SingleChildScrollView(child: child),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1F130C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KiraathaneTheme.cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10.5,
              color: KiraathaneTheme.warmSubtext,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: KiraathaneTheme.creamText,
            ),
          ),
        ],
      ),
    );
  }
}
