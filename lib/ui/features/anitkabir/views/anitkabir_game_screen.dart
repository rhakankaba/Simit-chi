import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/anitkabir_audio_service.dart';
import '../../../../data/services/background_music_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/anitkabir_models.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../core/single_touch_arena.dart';
import '../../../core/theme.dart';
import '../view_models/anitkabir_view_model.dart';
import 'anitkabir_painter.dart';

/// Final: Anıtkabir oyun ve veda ekranı.
/// Süre, can, engel, ceza, puan kaybı ve reklam YOKTUR.
/// Geri tuşu ve arka plana geçişte duraklar.
class AnitkabirGameScreen extends StatefulWidget {
  const AnitkabirGameScreen({
    super.key,
    required this.progressRepository,
    required this.initialTotalStars,
    required this.initialTotalSimitsServed,
    required this.initialAimAssist,
    required this.initialSoundEnabled,
    this.cosmetics = CosmeticLoadout.defaultLoadout,
    this.initialPlayerUsername = '',
  });

  final ProgressRepository progressRepository;
  final int initialTotalStars;
  final int initialTotalSimitsServed;
  final bool initialAimAssist;
  final bool initialSoundEnabled;
  final CosmeticLoadout cosmetics;
  final String initialPlayerUsername;

  @override
  State<AnitkabirGameScreen> createState() => _AnitkabirGameScreenState();
}

class _AnitkabirGameScreenState extends State<AnitkabirGameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnitkabirViewModel _vm;
  late final AnitkabirAudioService _audio;
  late final Ticker _ticker;
  Duration? _lastElapsed;
  String _playerUsername = '';
  Size _canvasSize = const Size(
    SharedThrowMechanics.worldWidth,
    SharedThrowMechanics.worldHeight,
  );

  @override
  void initState() {
    super.initState();
    _playerUsername = widget.initialPlayerUsername.trim();
    if (_playerUsername.isEmpty) {
      _loadPlayerUsername();
    }
    BackgroundMusicService.instance.setSuppressed(true);
    WidgetsBinding.instance.addObserver(this);
    _audio = AnitkabirAudioService(enabled: widget.initialSoundEnabled);
    _vm = AnitkabirViewModel(
      progressRepository: widget.progressRepository,
      audioPlayer: _audio,
      initialTotalStars: widget.initialTotalStars,
      initialTotalSimitsServed: widget.initialTotalSimitsServed,
      initialAimAssist: widget.initialAimAssist,
      initialSoundEnabled: widget.initialSoundEnabled,
      cosmetics: widget.cosmetics,
    );
    _vm.startScene();
    _ticker = createTicker(_onTick)..start();
  }

  Future<void> _loadPlayerUsername() async {
    final saved = await widget.progressRepository.getPlayerUsername();
    if (!mounted || saved.isEmpty) return;
    setState(() => _playerUsername = saved);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _vm.onAppBackgrounded();
    } else if (state == AppLifecycleState.resumed) {
      _vm.onAppResumed();
    }
  }

  void _onTick(Duration elapsed) {
    if (_lastElapsed == null) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = (elapsed - _lastElapsed!).inMicroseconds / 1000000.0;
    _lastElapsed = elapsed;
    _vm.tick(dt);
  }

  @override
  void dispose() {
    BackgroundMusicService.instance.setSuppressed(false);
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    _vm.dispose();
    _audio.dispose();
    super.dispose();
  }

  Offset _toWorld(Offset local) {
    final sx =
        SharedThrowMechanics.worldWidth /
        (_canvasSize.width <= 0
            ? SharedThrowMechanics.worldWidth
            : _canvasSize.width);
    final sy =
        SharedThrowMechanics.worldHeight /
        (_canvasSize.height <= 0
            ? SharedThrowMechanics.worldHeight
            : _canvasSize.height);
    return Offset(local.dx * sx, local.dy * sy);
  }

  void _handleBackButton() {
    if (_vm.phase == AnitkabirPhase.playing ||
        _vm.phase == AnitkabirPhase.sharingSimit ||
        _vm.phase == AnitkabirPhase.cameraRise ||
        _vm.phase == AnitkabirPhase.memories) {
      _vm.pauseGame();
      return;
    }
    Navigator.of(context).pop(true);
  }

  void _goToHomeMenu() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBackButton();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1A2536),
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
                        child: RepaintBoundary(
                          child: CustomPaint(
                            painter: AnitkabirPainter(vm: _vm),
                            isComplex: true,
                            willChange: true,
                          ),
                        ),
                      ),
                      ValueListenableBuilder<AnitkabirHudSnapshot>(
                        valueListenable: _vm.hudNotifier,
                        builder: (context, hud, _) {
                          final shouldMuteTicker =
                              hud.phase == AnitkabirPhase.paused;
                          if (_ticker.muted != shouldMuteTicker) {
                            _ticker.muted = shouldMuteTicker;
                            if (!shouldMuteTicker) {
                              _lastElapsed = null;
                            }
                          }
                          return Stack(
                            children: [
                              if (hud.phase == AnitkabirPhase.playing)
                                Positioned(
                                  top: 8,
                                  left: 10,
                                  right: 10,
                                  child: _buildCalmTopBar(hud),
                                ),
                              if (hud.isFarewellSequence)
                                Positioned(
                                  top: 10,
                                  right: 10,
                                  child: _buildSkipButton(),
                                ),
                              if (hud.phase == AnitkabirPhase.paused)
                                _buildPauseOverlay(),
                              if (hud.phase == AnitkabirPhase.farewell)
                                _buildFarewellOverlay(hud),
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

  Widget _buildCalmTopBar(AnitkabirHudSnapshot hud) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFFDE68A).withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: _handleBackButton,
            child: const Icon(
              Icons.arrow_back_rounded,
              size: 20,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Final',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: Color(0xFFFFFBEB),
              ),
            ),
          ),
          // Sakin 3 simit ilerleme noktası (süre / can / skor / ceza yok!)
          Row(
            children: List.generate(
              AnitkabirLayout.requiredHits,
              (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < hud.hitsCount
                      ? const Color(0xFFF59E0B)
                      : Colors.white24,
                  border: Border.all(
                    color: const Color(0xFFFEF3C7),
                    width: 1.2,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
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
              color: hud.aimAssist ? const Color(0xFFFDE047) : Colors.white38,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkipButton() {
    return TextButton.icon(
      key: const Key('anitkabir_skip_farewell_button'),
      style: TextButton.styleFrom(
        backgroundColor: const Color(0xFF0F172A).withValues(alpha: 0.55),
        foregroundColor: const Color(0xFFFFFBEB),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: const Color(0xFFFDE68A).withValues(alpha: 0.55),
          ),
        ),
      ),
      onPressed: _vm.skipFarewell,
      icon: const Icon(Icons.skip_next_rounded, size: 17),
      label: const Text(
        'Vedayı Atla',
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.62),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Final',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: KiraathaneTheme.creamText,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Duraklatıldı',
                style: TextStyle(fontSize: 13, color: Colors.white70),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _vm.resumeGame,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Devam Et'),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Ana Menüye Dön'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFarewellOverlay(AnitkabirHudSnapshot hud) {
    final hasStars = hud.totalStars > 0;
    final hasSimits = hud.totalSimitsServed > 0;

    return Container(
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 34),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B).withValues(alpha: 0.88),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFFDE68A).withValues(alpha: 0.85),
            width: 1.6,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AnitkabirViewModel.farewellMessageFor(_playerUsername),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFFFBEB),
                  height: 1.38,
                ),
              ),
              if (hasStars || hasSimits) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      if (hasStars)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 18,
                                color: Color(0xFFFACC15),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Toplam Yıldız: ${hud.totalStars} ★',
                                key: const Key('farewell_total_stars_text'),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFFEF08A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (hasSimits)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.bakery_dining_rounded,
                                size: 18,
                                color: Color(0xFFFDBA74),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Dağıtılan Toplam Simit: ${hud.totalSimitsServed}',
                                key: const Key('farewell_total_simits_text'),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFFFFEDD5),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('farewell_home_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KiraathaneTheme.amberGold,
                    foregroundColor: const Color(0xFF1C120B),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                  onPressed: _goToHomeMenu,
                  icon: const Icon(Icons.home_rounded),
                  label: const Text(
                    'Ana Menü',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: const Key('farewell_replay_button'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFFFBEB),
                    side: const BorderSide(color: Color(0xFFFDE68A)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: _vm.replayFarewell,
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text(
                    'Vedayı Tekrar İzle',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
