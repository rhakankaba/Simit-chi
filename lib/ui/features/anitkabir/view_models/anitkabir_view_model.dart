import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/anitkabir_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/anitkabir_models.dart';
import '../../../../domain/models/cosmetics.dart';

/// Bonus Pack — Son Bölüm: "Final: Anıtkabir" ViewModel'i.
/// - Süre, can, engel, ceza, puan kaybı ve reklam YOK.
/// - Nişan yalnızca Hayri Amca'nın çevresinde kalır (askerler, bayrak ve yapı hedef olamaz).
/// - 3 isabetli simit -> Hayri Amca simidi ikiye bölüp yarısını çocuğa uzatır ->
///   Kamera gökyüzüne ve bayrağa yükselir -> 5 mekân anı fotoğrafı -> Veda ekranı.
class AnitkabirViewModel extends ChangeNotifier {
  AnitkabirViewModel({
    this.progressRepository,
    this.audioPlayer,
    int initialTotalStars = 0,
    int initialTotalSimitsServed = 0,
    bool initialAimAssist = true,
    bool initialSoundEnabled = true,
    this.cosmetics = CosmeticLoadout.defaultLoadout,
    this.enableHaptics = true,
  }) : _totalStars = initialTotalStars,
       _totalSimitsServed = initialTotalSimitsServed,
       _aimAssist = initialAimAssist,
       _soundEnabled = initialSoundEnabled {
    audioPlayer?.enabled = _soundEnabled;
    hudNotifier = ValueNotifier<AnitkabirHudSnapshot>(_buildHudSnapshot());
  }

  static const String hayriHitLine = 'Ne Mutlu Türküm Diyene!';
  static const String hayriShareLine =
      'Hep sen dağıttın evlat, bu da senin hakkın.';
  static const String farewellMessage =
      'Yolun açık olsun simitçi. Oynadığın için teşekkürler!';

  /// Oyuncunun kullanıcı adına göre kişiselleştirilmiş veda cümlesini üretir.
  static String farewellMessageFor(String? username) {
    final cleaned = (username ?? '').trim();
    final target = cleaned.isEmpty ? 'simitçi' : cleaned;
    return 'Yolun açık olsun $target. Oynadığın için teşekkürler!';
  }

  static const double hitBeatSeconds = 2.2;
  static const double sharingDurationSeconds = 6.8;
  static const double memoryPerCardSeconds = 3.2;

  final ProgressRepository? progressRepository;
  final AnitkabirAudioPlayer? audioPlayer;
  final CosmeticLoadout cosmetics;
  final bool enableHaptics;

  late final ValueNotifier<AnitkabirHudSnapshot> hudNotifier;

  AnitkabirPhase _phase = AnitkabirPhase.playing;
  AnitkabirPhase _phaseBeforePause = AnitkabirPhase.playing;

  int _hitsCount = 0;
  int _traySimits = AnitkabirLayout.requiredHits;
  int _softReturnsCount = 0;
  final int _totalStars;
  int _totalSimitsServed;
  bool _recordedFinalSimits = false;
  bool _shareVoicePlayed = false;

  bool _aimAssist;
  bool _soundEnabled;
  bool _isCharging = false;
  bool _isThrowCancelled = false;
  double _chargeValue = 0.0;
  int _chargeDir = 1;
  double _aimAngle = -pi / 2;
  final RelativeAimController _aimController = RelativeAimController();

  double _elapsedTime = 0.0;
  double _phaseElapsed = 0.0;
  double _playerThrowPoseTimer = 0.0;
  double _hayriSpeechTimer = 0.0;
  String _hayriSpeech = '';

  GentleAnitkabirSimit? _activeSimit;

  // Salt okunur getter'lar
  AnitkabirPhase get phase => _phase;
  int get hitsCount => _hitsCount;
  int get traySimits => _traySimits;
  int get softReturnsCount => _softReturnsCount;
  int get totalStars => _totalStars;
  int get totalSimitsServed => _totalSimitsServed;
  bool get aimAssist => _aimAssist;
  bool get soundEnabled => _soundEnabled;
  bool get isCharging => _isCharging;
  bool get isThrowCancelled => _isThrowCancelled;
  double get chargeValue => _chargeValue;
  double get aimAngle => _aimAngle;
  double get elapsedTime => _elapsedTime;
  double get phaseElapsed => _phaseElapsed;
  String get hayriSpeech => _hayriSpeech;
  double get hayriSpeechTimer => _hayriSpeechTimer;
  GentleAnitkabirSimit? get activeSimit => _activeSimit;

  /// Bayrak ve Anıtkabir vedada da yerinde sabit ve vakur kalır (göğe yükselmez!).
  double get cameraRiseProgress => 0.0;

  /// Paylaşma aşamasındaki ilerleme (`0..1`): önce "Ne Mutlu Türküm Diyene!" ardından simidi bölüp çocuğa uzatır.
  double get shareProgress {
    if (_phase == AnitkabirPhase.sharingSimit ||
        (_phase == AnitkabirPhase.paused &&
            _phaseBeforePause == AnitkabirPhase.sharingSimit)) {
      if (_phaseElapsed <= hitBeatSeconds) return 0.0;
      return ((_phaseElapsed - hitBeatSeconds) /
              (sharingDurationSeconds - hitBeatSeconds))
          .clamp(0.0, 1.0);
    }
    return _phase == AnitkabirPhase.playing ? 0.0 : 1.0;
  }

  /// Anı fotoğrafı indeksi (`0..4`) ve o fotoğrafın içindeki ilerleme (`0..1`).
  int get currentMemoryIndex {
    if (_phase != AnitkabirPhase.memories &&
        !(_phase == AnitkabirPhase.paused &&
            _phaseBeforePause == AnitkabirPhase.memories)) {
      return 0;
    }
    final idx = (_phaseElapsed / memoryPerCardSeconds).floor();
    return idx.clamp(0, FarewellMemoryCard.all.length - 1);
  }

  double get currentMemoryProgress {
    if (_phase != AnitkabirPhase.memories &&
        !(_phase == AnitkabirPhase.paused &&
            _phaseBeforePause == AnitkabirPhase.memories)) {
      return 0.0;
    }
    final local = _phaseElapsed - currentMemoryIndex * memoryPerCardSeconds;
    return (local / memoryPerCardSeconds).clamp(0.0, 1.0);
  }

  SimitciPose get playerPose {
    if (_isCharging && !_isThrowCancelled) return SimitciPose.charge;
    if (_playerThrowPoseTimer > 0) return SimitciPose.throwPose;
    if (_phase == AnitkabirPhase.sharingSimit) return SimitciPose.happy;
    return SimitciPose.idle;
  }

  /// Nişan noktası — KESİNLİKLE yalnızca Hayri Amca'nın çevresinde kalır!
  /// Askerler, bayrak ve Anıtkabir yapısı asla hedef olamaz.
  Offset get predictedLandingPoint =>
      AnitkabirLayout.clampLandingPoint(_aimAngle, _chargeValue);

  bool get isLockedOnHayri {
    if (!_isCharging || _isThrowCancelled) return false;
    return (predictedLandingPoint - AnitkabirLayout.hayriPos).distance <=
        AnitkabirLayout.hayriHitRadius;
  }

  void startScene() {
    audioPlayer?.startAmbienceAndMusic();
    notifyListeners();
  }

  void toggleAimAssist() {
    _aimAssist = !_aimAssist;
    progressRepository?.setAimAssist(_aimAssist);
    notifyListeners();
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    audioPlayer?.enabled = _soundEnabled;
    progressRepository?.setSoundEnabled(_soundEnabled);
    notifyListeners();
  }

  bool _farewellAudioPausedForBackground = false;

  void onAppBackgrounded() {
    if (_phase == AnitkabirPhase.farewell) {
      _farewellAudioPausedForBackground = true;
      audioPlayer?.stopAmbienceAndMusic();
      return;
    }
    pauseGame();
  }

  void onAppResumed() {
    if (_farewellAudioPausedForBackground &&
        _phase == AnitkabirPhase.farewell) {
      _farewellAudioPausedForBackground = false;
      audioPlayer?.startAmbienceAndMusic();
    }
  }

  void pauseGame() {
    if (_phase == AnitkabirPhase.paused || _phase == AnitkabirPhase.farewell) {
      return;
    }
    _phaseBeforePause = _phase;
    _phase = AnitkabirPhase.paused;
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    audioPlayer?.stopAmbienceAndMusic();
    notifyListeners();
  }

  void resumeGame() {
    if (_phase != AnitkabirPhase.paused) return;
    _phase = _phaseBeforePause;
    audioPlayer?.startAmbienceAndMusic();
    notifyListeners();
  }

  /// Veda sekansını atlayıp doğrudan son veda ekranına geçer.
  void skipFarewell() {
    if (_phase == AnitkabirPhase.sharingSimit ||
        _phase == AnitkabirPhase.cameraRise ||
        _phase == AnitkabirPhase.memories) {
      _enterFarewellScreen();
    }
  }

  /// "Vedayı Tekrar İzle" — simidin paylaşılmasından itibaren vedayı baştan oynatır.
  void replayFarewell() {
    _phase = AnitkabirPhase.sharingSimit;
    _phaseElapsed = hitBeatSeconds;
    _shareVoicePlayed = true;
    _hayriSpeech = hayriShareLine;
    _hayriSpeechTimer = sharingDurationSeconds - hitBeatSeconds;
    audioPlayer?.startAmbienceAndMusic();
    audioPlayer?.playHayriShareLine();
    notifyListeners();
  }

  void onPointerDown(Offset worldPoint) {
    if (_phase != AnitkabirPhase.playing) return;
    if (_activeSimit != null || _traySimits <= 0) return;

    _isThrowCancelled = SharedThrowMechanics.isCancelPoint(worldPoint);
    if (!_isThrowCancelled) {
      final raw = _aimController.onDown(worldPoint);
      _aimAngle = raw.clamp(
        AnitkabirLayout.minAimAngle,
        AnitkabirLayout.maxAimAngle,
      );
    }
    _isCharging = true;
    _chargeValue = 0.08;
    _chargeDir = 1;
    notifyListeners();
  }

  void onPointerMove(Offset worldPoint) {
    if (_phase != AnitkabirPhase.playing || !_isCharging) return;
    _isThrowCancelled = SharedThrowMechanics.isCancelPoint(worldPoint);
    if (!_isThrowCancelled) {
      final raw = _aimController.onMove(worldPoint);
      _aimAngle = raw.clamp(
        AnitkabirLayout.minAimAngle,
        AnitkabirLayout.maxAimAngle,
      );
    }
    notifyListeners();
  }

  void onPointerUp() {
    if (!_isCharging || _phase != AnitkabirPhase.playing) return;
    if (_isThrowCancelled || _traySimits <= 0) {
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _chargeDir = 1;
      notifyListeners();
      return;
    }

    final target = predictedLandingPoint;
    final willHit =
        (target - AnitkabirLayout.hayriPos).distance <=
        AnitkabirLayout.hayriHitRadius;

    _traySimits--;
    // Hafif ve nazik bir yayla uçar!
    _activeSimit = GentleAnitkabirSimit(
      start: Offset(
        SharedThrowMechanics.playerPos.dx,
        SharedThrowMechanics.playerPos.dy - 14,
      ),
      target: willHit ? AnitkabirLayout.hayriPos : target,
      duration: 0.72 + _chargeValue * 0.16,
      peakZ: 54.0 + _chargeValue * 30.0,
      willHitHayri: willHit,
    );
    audioPlayer?.playGentleThrow();
    if (enableHaptics) {
      HapticFeedback.selectionClick();
    }

    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _playerThrowPoseTimer = 0.36;
    notifyListeners();
  }

  void onPointerCancel() {
    if (_isCharging) {
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _chargeDir = 1;
      notifyListeners();
    }
  }

  void tick(double dt) {
    if (_phase == AnitkabirPhase.paused || _phase == AnitkabirPhase.farewell) {
      return;
    }
    final safeDt = dt.clamp(0.0, 0.05);

    _elapsedTime += safeDt;
    if (_playerThrowPoseTimer > 0) {
      _playerThrowPoseTimer = max(0.0, _playerThrowPoseTimer - safeDt);
    }
    if (_hayriSpeechTimer > 0) {
      _hayriSpeechTimer = max(0.0, _hayriSpeechTimer - safeDt);
    }

    switch (_phase) {
      case AnitkabirPhase.playing:
        _tickPlaying(safeDt);
      case AnitkabirPhase.sharingSimit:
        _phaseElapsed += safeDt;
        if (!_shareVoicePlayed && _phaseElapsed >= hitBeatSeconds) {
          _shareVoicePlayed = true;
          _hayriSpeech = hayriShareLine;
          _hayriSpeechTimer = sharingDurationSeconds - hitBeatSeconds;
          audioPlayer?.playHayriShareLine();
        }
        if (_phaseElapsed >= sharingDurationSeconds) {
          _phase = AnitkabirPhase.memories;
          _phaseElapsed = 0.0;
        }
      case AnitkabirPhase.cameraRise:
        _phase = AnitkabirPhase.memories;
        _phaseElapsed = 0.0;
      case AnitkabirPhase.memories:
        _phaseElapsed += safeDt;
        final totalMemDur =
            FarewellMemoryCard.all.length * memoryPerCardSeconds;
        if (_phaseElapsed >= totalMemDur) {
          _enterFarewellScreen();
        }
      case AnitkabirPhase.farewell:
      case AnitkabirPhase.paused:
        break;
    }

    notifyListeners();
  }

  void _tickPlaying(double dt) {
    // Sakin ve rahat şarj hızı
    if (_isCharging && !_isThrowCancelled) {
      final delta = dt / 1.35;
      _chargeValue += _chargeDir * delta;
      if (_chargeValue >= 1.0) {
        _chargeValue = 1.0;
        _chargeDir = -1;
      } else if (_chargeValue <= 0.06) {
        _chargeValue = 0.06;
        _chargeDir = 1;
      }
    }

    final simit = _activeSimit;
    if (simit != null) {
      simit.progress += dt / simit.duration;
      simit.rotation += dt * 4.5;

      // Iska olursa yere düşmeden yumuşakça kaybolur ve tepsiye döner!
      if (!simit.willHitHayri && simit.progress >= 0.86) {
        _activeSimit = null;
        _traySimits = min(AnitkabirLayout.requiredHits, _traySimits + 1);
        _softReturnsCount++;
        return;
      }

      if (simit.willHitHayri && simit.progress >= 1.0) {
        _activeSimit = null;
        _onHayriSimitLanded();
      }
    }
  }

  void _onHayriSimitLanded() {
    _hitsCount++;
    _hayriSpeech = hayriHitLine;
    _hayriSpeechTimer = 2.4;
    audioPlayer?.playHayriHitLine();
    if (enableHaptics) {
      HapticFeedback.lightImpact();
    }

    if (_hitsCount >= AnitkabirLayout.requiredHits) {
      if (!_recordedFinalSimits) {
        _recordedFinalSimits = true;
        if (_totalSimitsServed > 0) {
          _totalSimitsServed += AnitkabirLayout.requiredHits;
        }
        progressRepository?.recordServedSimits(AnitkabirLayout.requiredHits);
        progressRepository?.markAnitkabirCompleted();
      }
      _phase = AnitkabirPhase.sharingSimit;
      _phaseElapsed = 0.0;
      _shareVoicePlayed = false;
      _hayriSpeech = hayriHitLine;
      _hayriSpeechTimer = hitBeatSeconds;
    }
  }

  void _enterFarewellScreen() {
    _phase = AnitkabirPhase.farewell;
    _phaseElapsed = 0.0;
    notifyListeners();
  }

  AnitkabirHudSnapshot _buildHudSnapshot() {
    return AnitkabirHudSnapshot(
      phase: _phase,
      hitsCount: _hitsCount,
      soundEnabled: _soundEnabled,
      aimAssist: _aimAssist,
      memoryIndex: currentMemoryIndex,
      totalStars: _totalStars,
      totalSimitsServed: _totalSimitsServed,
    );
  }

  @override
  void notifyListeners() {
    final nextHud = _buildHudSnapshot();
    if (hudNotifier.value != nextHud) {
      hudNotifier.value = nextHud;
    }
    super.notifyListeners();
  }

  @override
  void dispose() {
    audioPlayer?.stopAmbienceAndMusic();
    hudNotifier.dispose();
    super.dispose();
  }
}
