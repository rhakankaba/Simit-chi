import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../data/asker_ugurlama_level_catalog.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/menu_music_service.dart';
import '../../../../data/services/asker_ugurlama_audio_service.dart';
import '../../../../data/services/interstitial_ad_service.dart';
import '../../../../data/services/rewarded_ad_service.dart';
import '../../../../data/services/score_share_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/asker_ugurlama_models.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../core/rewarded_revive_button.dart';
import '../../../core/single_touch_arena.dart';
import '../../../core/theme.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/asker_ugurlama_view_model.dart';
import 'asker_ugurlama_painter.dart';

/// "Asker Uğurlaması" (10. ve Son Ana Bölüm) Otogar oynanış ekranı.
class AskerUgurlamaGameScreen extends StatefulWidget {
  const AskerUgurlamaGameScreen({
    super.key,
    required this.level,
    required this.progressRepository,
    required this.initialAimAssist,
    required this.initialSoundEnabled,
    this.cosmetics = CosmeticLoadout.defaultLoadout,
  });

  final AskerUgurlamaLevelDefinition level;
  final ProgressRepository progressRepository;
  final bool initialAimAssist;
  final bool initialSoundEnabled;
  final CosmeticLoadout cosmetics;

  @override
  State<AskerUgurlamaGameScreen> createState() =>
      _AskerUgurlamaGameScreenState();
}

class _AskerUgurlamaGameScreenState extends State<AskerUgurlamaGameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late AskerUgurlamaAudioService _audioService;
  late GoogleRewardedAdService _rewardedAdService;
  bool _advancing = false;
  late AskerUgurlamaViewModel _vm;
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
    _audioService = AskerUgurlamaAudioService(
      enabled: widget.initialSoundEnabled,
    );
    _rewardedAdService = GoogleRewardedAdService();
    unawaited(_rewardedAdService.preload());
    _vm = AskerUgurlamaViewModel(
      level: widget.level,
      progressRepository: widget.progressRepository,
      audioPlayer: _audioService,
      initialAimAssist: widget.initialAimAssist,
      initialSoundEnabled: widget.initialSoundEnabled,
      cosmetics: widget.cosmetics,
      enableMechanicTips: true,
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
    if (nextNum > AskerUgurlamaLevelCatalog.levels.length) {
      Navigator.of(context).pop(true);
      return;
    }
    final nextDef = AskerUgurlamaLevelCatalog.byNumber(nextNum);
    _advancing = true;
    await InterstitialAdGate.instance.onLevelCompleted();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<bool>(
        builder: (_) => AskerUgurlamaGameScreen(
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
          'Simit-chi — Asker Uğurlaması Bölüm ${widget.level.levelNumber} (${widget.level.name}): '
          '${_vm.score} puan $starsStr • ${_vm.servedCount} kişiye sıcacık simit ulaştırdım!',
      sharePositionOrigin: ScoreShareService.originFromContext(context),
    );
    if (!mounted || usedNativeSheet) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Asker Uğurlaması skorun panoya kopyalandı!'),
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
        backgroundColor: const Color(0xFF170B0E),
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
                            painter: AskerUgurlamaPainter(vm: _vm),
                            isComplex: true,
                            willChange: true,
                          ),
                        ),
                      ),
                      ValueListenableBuilder<AskerUgurlamaHudSnapshot>(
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
                              if (hud.phase == GamePhase.playing &&
                                  hud.activeTip != null)
                                _buildTipOverlay(hud.activeTip!),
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

  Widget _buildHudBar(AskerUgurlamaHudSnapshot hud) {
    final heartSlots = hud.lives > SharedThrowMechanics.maxLives
        ? hud.lives
        : SharedThrowMechanics.maxLives;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xD9240D12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEF4444)),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: _handleBackButton,
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Asker Uğurlaması B${widget.level.levelNumber}: ${widget.level.name}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFEF3C7),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${hud.score} p',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFFACC15),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (hud.combo >= 2)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 1,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDC2626),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${hud.combo}x',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    ...List.generate(
                      heartSlots,
                      (i) => Padding(
                        padding: const EdgeInsets.only(left: 1.5),
                        child: Icon(
                          i < hud.lives
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 13.5,
                          color: i < hud.lives
                              ? const Color(0xFFEF4444)
                              : Colors.white30,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: hud.displaySeconds <= 10
                  ? const Color(0xFF7F1D1D)
                  : const Color(0xFFDC2626),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Text(
              '${hud.displaySeconds}s',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: _vm.toggleSound,
            child: Icon(
              hud.soundEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              size: 19,
              color: Colors.white70,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: _vm.toggleAimAssist,
            child: Icon(
              hud.aimAssist ? Icons.gps_fixed_rounded : Icons.gps_off_rounded,
              size: 19,
              color: hud.aimAssist ? const Color(0xFFFACC15) : Colors.white38,
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: hud.phase == GamePhase.playing ? _vm.pauseGame : null,
            child: const Icon(
              Icons.pause_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipOverlay(AskerMechanicTip tip) {
    final (title, body, icon) = switch (tip) {
      AskerMechanicTip.davulcuAndFriends => (
        'Davulcu & Kalabalık Peron',
        'Kenarda davulcu ritmi tutuyor, akrabalar ve hareketli arkadaşlar çoğaldı! Herkese sırayla sıcak simit yetiştir.',
        Icons.music_note_rounded,
      ),
      AskerMechanicTip.flareAndMuavin => (
        'Muavin & Meşale Dumanı',
        'Muavin otobüs bagajına bavul taşıyor! Arkadaşlar meşale yakınca duman birkaç saniyede kendiliğinden dağılır.',
        Icons.local_fire_department_rounded,
      ),
      AskerMechanicTip.halayAndZurnaci => (
        'Zurnacı & Halay Ekibi',
        'Zurnacı da katıldı, arkadaşlar peron ortasında halaya durdu! Hareket yönünü takip edip tam isabet at.',
        Icons.celebration_rounded,
      ),
      AskerMechanicTip.tulleTossAndHarclik => (
        'Omuzda Asker, Ay-Yıldızlı Tül & Harçlık (+1 ♥)',
        'Asker omuzlarda havaya atılıyor! Ay-yıldızlı tül yüzüne gelirse AŞAĞI KAYDIRARAK kaldır; uçan harçlığı vurursan +1 can kazanırsın!',
        Icons.payments_rounded,
      ),
      AskerMechanicTip.convoyShake => (
        'Asker Konvoyu Ortalığı Salladı!',
        'Otobüs arkasından kornalarla geçen konvoy birkaç saniye nişangâhını sallar, sonra kendiliğinden düzelir!',
        Icons.directions_car_rounded,
      ),
      AskerMechanicTip.hennaYenge => (
        'Kına Tepsisi Taşıyan Yenge',
        'Yenge elinde kına tepsisiyle geçerken sakın simit çarpma (-1 can)! Geçmesini bekle!',
        Icons.warning_amber_rounded,
      ),
    };

    return Container(
      color: Colors.black.withValues(alpha: 0.68),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(22),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF280F16),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFEF4444), width: 1.8),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: const Color(0xFFFACC15), size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: KiraathaneTheme.creamText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.8,
                  color: Color(0xFFFEF3C7),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                  ),
                  onPressed: _vm.dismissActiveTip,
                  child: const Text('Anladım!'),
                ),
              ),
            ],
          ),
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
          color: const Color(0xFF280F16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEF4444), width: 1.8),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'ASKER UĞURLAMASI — BÖLÜM ${widget.level.levelNumber}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: Color(0xFFFCA5A5),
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
                style: const TextStyle(fontSize: 13, color: Color(0xFFFEE2E2)),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFDC2626),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: _vm.startLevel,
                  icon: const Icon(Icons.directions_bus_rounded),
                  label: const Text('Uğurlama Başlasın!'),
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
          color: const Color(0xFF280F16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFEF4444)),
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
                    backgroundColor: const Color(0xFFDC2626),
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
                child: const Text('Asker Uğurlaması Bölümlerine Dön'),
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
          color: const Color(0xFF280F16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: won ? const Color(0xFFFACC15) : const Color(0xFFEF4444),
            width: 1.8,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                won ? 'Hayırlı Teskereler!' : 'Canlar Bitti!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: won
                      ? const Color(0xFFFDE047)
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
              Text(
                'Skor: ${_vm.score} • Servis: ${_vm.servedCount} kişi • En İyi Seri: ${_vm.bestCombo}x',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFFFEF3C7),
                ),
              ),
              const SizedBox(height: 16),
              if (won) ...[
                if (widget.level.levelNumber <
                    AskerUgurlamaLevelCatalog.levels.length) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFDC2626),
                      ),
                      onPressed: _openNextLevel,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(
                        'Sonraki Bölüm (${widget.level.levelNumber + 1})',
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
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
                  label: 'Reklam İzle · +1 Hak (1 Kez)',
                ),
                const SizedBox(height: 8),
              ],
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _vm.restartLevel,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Tekrar Oyna'),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(context).pop(won),
                child: const Text('Asker Uğurlaması Bölümlerine Dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
