import 'dart:math';

import '../../../core/life_feedback_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../data/hamam_level_catalog.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/hamam_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/hamam_models.dart';
import '../../game/view_models/game_view_model.dart';

part 'hamam_events_controller.dart';

/// "Simit-chi" — 4. Ana Bölüm: Türk Hamamı ViewModel'i.
/// Ortak `SharedThrowMechanics` ve `SimitTrayController` kurallarını kullanır.
class HamamViewModel extends ChangeNotifier {
  HamamViewModel({
    required this.level,
    this.progressRepository,
    this.audioPlayer,
    bool initialAimAssist = true,
    bool initialSoundEnabled = true,
    this.cosmetics = CosmeticLoadout.defaultLoadout,
    Random? random,
    this.enableHaptics = true,
  }) : _aimAssist = initialAimAssist,
       _soundEnabled = initialSoundEnabled,
       _rng = random ?? Random() {
    audioPlayer?.enabled = _soundEnabled;
    _resetInternal(startPlaying: false);
    hudNotifier = ValueNotifier<HamamHudSnapshot>(_buildHudSnapshot());
  }

  static const int maxConcurrentObstacles = 2;
  static const double minObstacleGapSeconds = 3.0;
  static const double pestemalSlowFactor = 0.5;
  static const double pestemalDismissSwipePx = 52.0;
  static const int agasiFullLifeBonus = 250;
  static const int swimmerBasePoints = 190;

  static const List<(String, String)> _thanksLines = [
    ('Eline sağlık delikanlı!', 'audio/hamam/hamam_thanks_1.mp3'),
    ('Hamamda simit başka!', 'audio/hamam/hamam_thanks_2.mp3'),
    ('Sağ olasın aslanım!', 'audio/hamam/hamam_thanks_3.mp3'),
    ('Çıtır çıtır, helal!', 'audio/hamam/hamam_thanks_4.mp3'),
    ('Bereketli olsun evlat!', 'audio/hamam/hamam_thanks_5.mp3'),
    ('Allah razı olsun evladım!', 'audio/hamam/hamam_thanks_6.mp3'),
    ('Keskin nişancı mübarek!', 'audio/hamam/hamam_thanks_7.mp3'),
    ('Aferin hergele!', 'audio/hamam/hamam_thanks_8.mp3'),
    ('Bereketini gör toprağım!', 'audio/hamam/hamam_thanks_9.mp3'),
    ('Hacım eyvallah!', 'audio/hamam/hamam_thanks_10.mp3'),
    ('Eyvallah gardaş!', 'audio/hamam/hamam_thanks_11.mp3'),
  ];

  static const List<(String, String)> _missLines = [
    ('Yavaş ulan!', 'audio/hamam/hamam_miss_1.mp3'),
    ('Ben orda mıyım?!', 'audio/hamam/hamam_miss_2.mp3'),
    ('Simitler ıslandı!', 'audio/hamam/hamam_miss_3.mp3'),
    ('Dikkat et zırtapoz!', 'audio/hamam/hamam_miss_4.mp3'),
    ('Beklemekten buruştum!', 'audio/hamam/hamam_miss_5.mp3'),
    ('Susamlar her yere yapıştı!', 'audio/hamam/hamam_miss_6.mp3'),
  ];

  int _lastThanksIdx = -1;
  int _lastMissIdx = -1;

  final HamamLevelDefinition level;
  final ProgressRepository? progressRepository;
  final HamamAudioPlayer? audioPlayer;
  final CosmeticLoadout cosmetics;
  final Random _rng;
  final bool enableHaptics;

  late final ValueNotifier<HamamHudSnapshot> hudNotifier;
  final SimitTrayController _tray = SimitTrayController();

  GamePhase _phase = GamePhase.ready;
  int _score = 0;
  int _lives = SharedThrowMechanics.maxLives;
  final LifeLossTracker lifeLossTracker = LifeLossTracker();
  int _combo = 0;
  int _bestCombo = 0;
  bool _comboLifeBonusGranted = false;
  int _servedCount = 0;
  int _swimmersServedCount = 0;
  int _agasiFedCount = 0;
  int _missedCount = 0;
  int _poolSplashesCount = 0;
  int _tellakHitsCount = 0;
  int _pestemalSwipedDismissCount = 0;
  int _soapSpawnsCount = 0;
  int _throwsCount = 0;
  int _earnedStars = 0;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedServedToTotal = 0;

  double _shiftTimeRemaining = 0.0;
  double _elapsedTime = 0.0;
  double _spawnCooldown = 0.0;
  double _swimmerCooldown = 0.0;
  double _soapCooldown = 0.0;
  double _pestemalCooldown = 0.0;
  double _tellakCooldown = 0.0;
  double _tasAmbienceCooldown = 0.0;
  double _lastObstacleEventElapsed = -10.0;
  int _nextBatherId = 1;

  bool _aimAssist;
  bool _soundEnabled;
  bool _isCharging = false;
  bool _isThrowCancelled = false;
  double _chargeValue = 0.0;
  int _chargeDir = 1;
  double _aimAngle = -pi / 2;
  final RelativeAimController _aimController = RelativeAimController();

  // Peştemal kaydırma izleme (atış sayılmaz!)
  double? _pestemalSwipeStartY;
  bool _pestemalSwipeBySecondary = false;

  double _playerThrowPoseTimer = 0.0;
  double _playerHappyTimer = 0.0;
  double _playerSadTimer = 0.0;

  final List<HamamBatherInstance> _bathers = [];
  final List<HamamFlyingSimit> _simits = [];
  final List<PoolFloatingSimit> _poolSimits = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];

  SoapSlipEvent? _activeSoap;
  FlyingPestemalEvent? _activePestemal;
  TellakEvent? _activeTellak;
  HamamAgasiEvent? _activeAgasi;
  HamamTopNotice? _topNotice;

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get swimmersServedCount => _swimmersServedCount;
  int get agasiFedCount => _agasiFedCount;
  int get missedCount => _missedCount;
  int get poolSplashesCount => _poolSplashesCount;
  int get tellakHitsCount => _tellakHitsCount;
  int get pestemalSwipedDismissCount => _pestemalSwipedDismissCount;
  int get soapSpawnsCount => _soapSpawnsCount;
  int get throwsCount => _throwsCount;
  int get earnedStars => _earnedStars;
  bool get rewardedReviveUsed => _rewardedReviveUsed;
  bool get canUseRewardedRevive =>
      _phase == GamePhase.lost && !_rewardedReviveUsed;
  int get traySimits => _tray.count;
  double get simitRefillProgress => _tray.refillProgress;
  bool get canThrowNow => _tray.canThrow;
  double get shiftTimeRemaining => _shiftTimeRemaining;
  double get elapsedTime => _elapsedTime;
  bool get aimAssist => _aimAssist;
  bool get soundEnabled => _soundEnabled;
  bool get isCharging => _isCharging;
  bool get isThrowCancelled => _isThrowCancelled;
  double get chargeValue => _chargeValue;
  double get aimAngle => _aimAngle;

  List<HamamBatherInstance> get bathers => _bathers;
  List<HamamFlyingSimit> get simits => _simits;
  List<PoolFloatingSimit> get poolSimits => _poolSimits;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  SoapSlipEvent? get activeSoap => _activeSoap;
  FlyingPestemalEvent? get activePestemal => _activePestemal;
  TellakEvent? get activeTellak => _activeTellak;
  HamamAgasiEvent? get activeAgasi => _activeAgasi;
  HamamTopNotice? get topNotice => _topNotice;

  bool get isSlipping => _activeSoap?.phase == SoapSlipPhase.slipping;
  bool get isPestemalCovered => _activePestemal?.phase == PestemalPhase.covered;
  bool get isPestemalActive => _activePestemal != null;
  bool get isTellakActive => _activeTellak != null;
  bool get isTellakPassing => _activeTellak?.phase == TellakPhase.passing;

  /// Aktif engel sayısı (Sabun, Peştemal, Tellak — en fazla 2 olabilir).
  int get activeObstacleCount {
    var count = 0;
    if (_activeSoap != null) count++;
    if (_activePestemal != null) count++;
    if (_activeTellak != null) count++;
    return count;
  }

  /// Peştemal ekranı kapatmışken süre ve sabır yarı hızda akar!
  double get currentTimeFlowFactor =>
      isPestemalCovered ? pestemalSlowFactor : 1.0;

  /// Peştemal kapalıyken veya Tellak geçerken kurna sabrı yarı hızda akar.
  double get currentPatienceFlowFactor =>
      (isPestemalCovered || _activeTellak?.phase == TellakPhase.passing)
      ? pestemalSlowFactor
      : 1.0;

  double get currentComboMultiplier =>
      SharedThrowMechanics.comboMultiplier(_combo);

  SimitciPose get simitciPose {
    if (_isCharging && !_isThrowCancelled) return SimitciPose.charge;
    if (_playerThrowPoseTimer > 0) return SimitciPose.throwPose;
    if (_playerSadTimer > 0 || isSlipping) return SimitciPose.sad;
    if (_playerHappyTimer > 0) return SimitciPose.happy;
    return SimitciPose.idle;
  }

  /// Sabun kayması sırasındaki sallantılı nişan açısı (radyan).
  double get effectiveAimAngle {
    final wobble = _activeSoap?.aimWobbleRadians ?? 0.0;
    return (_aimAngle + wobble).clamp(-pi * 0.89, -pi * 0.11);
  }

  /// Sabun kayması sırasındaki sallantılı güç oranı (`0.03..1.0`).
  double get effectiveChargeValue {
    final delta = _activeSoap?.chargeWobbleDelta ?? 0.0;
    return (_chargeValue + delta).clamp(0.03, 1.0);
  }

  double get currentThrowDistance =>
      SharedThrowMechanics.throwDistanceForCharge(effectiveChargeValue);

  Offset get predictedLandingPoint {
    final dist = currentThrowDistance;
    final ang = effectiveAimAngle;
    return Offset(
      SharedThrowMechanics.playerPos.dx + cos(ang) * dist,
      SharedThrowMechanics.playerPos.dy + sin(ang) * dist,
    );
  }

  bool get isLockedOnAgasi {
    if (!_isCharging || _isThrowCancelled) return false;
    final aga = _activeAgasi;
    if (aga == null || aga.fed) return false;
    return (predictedLandingPoint - aga.position).distance <= aga.hitRadius;
  }

  HamamBatherInstance? get lockedBather {
    if (!_isCharging || _isThrowCancelled || isLockedOnAgasi) return null;
    return findHitBather(predictedLandingPoint);
  }

  int get activeKurnaBatherCount => _bathers
      .where((b) => !b.isSwimmer && b.status == HamamBatherStatus.waiting)
      .length;

  int get activeSwimmerCount => _bathers
      .where((b) => b.isSwimmer && b.status == HamamBatherStatus.waiting)
      .length;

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

  void startLevel() {
    lifeLossTracker.reset();
    if (_phase == GamePhase.ready) {
      _phase = GamePhase.playing;
    } else {
      _resetInternal(startPlaying: true);
    }
    audioPlayer?.startWaterAmbience();
    audioPlayer?.playTasSplash();
    notifyListeners();
  }

  void restartLevel() {
    lifeLossTracker.reset();
    _resetInternal(startPlaying: true);
    audioPlayer?.startWaterAmbience();
    audioPlayer?.playTasSplash();
    notifyListeners();
  }

  void pauseGame() {
    if (_phase == GamePhase.playing) {
      _phase = GamePhase.paused;
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _pestemalSwipeStartY = null;
      _pestemalSwipeBySecondary = false;
      audioPlayer?.stopWaterAmbience();
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_phase == GamePhase.paused) {
      _phase = GamePhase.playing;
      audioPlayer?.startWaterAmbience();
      notifyListeners();
    }
  }

  /// Birinci parmak güç doldururken ikinci parmakla ekrana yapışan peştemali
  /// atışı iptal etmeden veya nişanı değiştirmeden aşağı kaydırmayı sağlar.
  void onSecondaryPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing) return;
    if (isPestemalCovered) {
      _pestemalSwipeStartY = worldPoint.dy;
      _pestemalSwipeBySecondary = true;
      _activePestemal!.swipeOffsetY = 0.0;
      notifyListeners();
    }
  }

  void onSecondaryPointerMove(Offset worldPoint) {
    if (_phase != GamePhase.playing) return;
    if (!_pestemalSwipeBySecondary) return;
    _advancePestemalSwipe(worldPoint);
  }

  void onSecondaryPointerUp() {
    if (!_pestemalSwipeBySecondary) return;
    _pestemalSwipeStartY = null;
    _pestemalSwipeBySecondary = false;
    if (_activePestemal != null) {
      _activePestemal!.swipeOffsetY = 0.0;
    }
    notifyListeners();
  }

  void _advancePestemalSwipe(Offset worldPoint) {
    if (!isPestemalCovered || _pestemalSwipeStartY == null) return;
    final dy = worldPoint.dy - _pestemalSwipeStartY!;
    _activePestemal!.swipeOffsetY = max(0.0, dy);
    if (dy >= pestemalDismissSwipePx) {
      _activePestemal = null;
      _pestemalSwipeStartY = null;
      _pestemalSwipeBySecondary = false;
      _pestemalSwipedDismissCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _pestemalCooldown = level.pestemalIntervalSeconds;
      _addBanner(
        const Offset(195, 340),
        'Peştemal açıldı!',
        const Color(0xFF86EFAC),
        1.0,
      );
      if (enableHaptics) {
        HapticFeedback.lightImpact();
      }
    }
    notifyListeners();
  }

  void onPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing) return;

    // 1. Peştemal ekranı kapattıysa aşağı kaydırma başlat — ATIŞ SAYILMAZ!
    if (isPestemalCovered) {
      _pestemalSwipeStartY = worldPoint.dy;
      _pestemalSwipeBySecondary = false;
      _activePestemal!.swipeOffsetY = 0.0;
      notifyListeners();
      return;
    }

    // 2. Normal basılı tut-bırak atış (sabuna basıldığında da atış yapılabilir!)
    if (!canThrowNow) return;
    _isThrowCancelled = SharedThrowMechanics.isCancelPoint(worldPoint);
    if (!_isThrowCancelled) {
      _aimAngle = _aimController.onDown(worldPoint);
    }
    _isCharging = true;
    _chargeValue = 0.04;
    _chargeDir = 1;
    notifyListeners();
  }

  void onPointerMove(Offset worldPoint) {
    if (_phase != GamePhase.playing) return;

    // Peştemal aşağı kaydırılınca hemen düşer (atış sayılmaz!)
    if (isPestemalCovered &&
        _pestemalSwipeStartY != null &&
        !_pestemalSwipeBySecondary) {
      _advancePestemalSwipe(worldPoint);
      return;
    }

    if (!_isCharging) return;
    _isThrowCancelled = SharedThrowMechanics.isCancelPoint(worldPoint);
    if (!_isThrowCancelled) {
      _aimAngle = _aimController.onMove(worldPoint);
    }
    notifyListeners();
  }

  void onPointerUp() {
    if (_pestemalSwipeStartY != null && !_pestemalSwipeBySecondary) {
      _pestemalSwipeStartY = null;
      _pestemalSwipeBySecondary = false;
      if (_activePestemal != null) {
        _activePestemal!.swipeOffsetY = 0.0;
      }
      notifyListeners();
      return;
    }

    if (!_isCharging || _phase != GamePhase.playing) return;
    if (_isThrowCancelled || !_tray.consumeOne()) {
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _chargeDir = 1;
      notifyListeners();
      return;
    }

    final target = predictedLandingPoint;
    final effCharge = effectiveChargeValue;
    final spinSign = _rng.nextBool() ? 1.0 : -1.0;

    _throwsCount++;
    _simits.add(
      HamamFlyingSimit(
        start: Offset(
          SharedThrowMechanics.playerPos.dx,
          SharedThrowMechanics.playerPos.dy - 14,
        ),
        target: target,
        duration: SharedThrowMechanics.flightDurationForCharge(effCharge),
        peakZ: SharedThrowMechanics.peakHeightForCharge(effCharge),
        rotationSpeed: spinSign * (10.0 + effCharge * 6.0),
      ),
    );
    audioPlayer?.playThrow();
    if (enableHaptics) {
      HapticFeedback.selectionClick();
    }

    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _playerThrowPoseTimer = 0.38;
    notifyListeners();
  }

  void onPointerCancel() {
    if (!_pestemalSwipeBySecondary) {
      _pestemalSwipeStartY = null;
      if (_activePestemal != null) _activePestemal!.swipeOffsetY = 0.0;
    }
    if (_isCharging) {
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _chargeDir = 1;
    }
    notifyListeners();
  }

  /// İniş noktasına en yakın bekleyen hamam müşterisini (kurna veya yüzücü) bulur.
  HamamBatherInstance? findHitBather(Offset land, {double radiusOffset = 0.0}) {
    HamamBatherInstance? best;
    var bestDist = double.infinity;
    for (final b in _bathers) {
      if (b.status != HamamBatherStatus.waiting) continue;
      final d = (land - b.position).distance;
      if (d <=
              b.hitRadius * SharedThrowMechanics.globalHitRadiusMultiplier +
                  radiusOffset &&
          d < bestDist) {
        bestDist = d;
        best = b;
      }
    }
    return best;
  }

  void tick(double dt) {
    if (_phase != GamePhase.playing) return;
    final safeDt = dt.clamp(0.0, 0.05);
    lifeLossTracker.tick(safeDt);
    _elapsedTime += safeDt;

    // Peştemal ekranı kapatmışken süre ve sabır yarı hızda akar!
    final flowFactor = currentTimeFlowFactor;
    final patienceFactor = currentPatienceFlowFactor;

    // 0. Tepsi stoğu, poz sayaçları, bildirimler ve ara sıra bakır tas sesi
    _tray.tick(safeDt);
    if (_playerThrowPoseTimer > 0) {
      _playerThrowPoseTimer = max(0.0, _playerThrowPoseTimer - safeDt);
    }
    if (_playerHappyTimer > 0) {
      _playerHappyTimer = max(0.0, _playerHappyTimer - safeDt);
    }
    if (_playerSadTimer > 0) {
      _playerSadTimer = max(0.0, _playerSadTimer - safeDt);
    }
    if (_topNotice != null) {
      _topNotice!.remaining -= safeDt;
      if (_topNotice!.remaining <= 0) _topNotice = null;
    }
    _tasAmbienceCooldown -= safeDt;
    if (_tasAmbienceCooldown <= 0) {
      _tasAmbienceCooldown = 9.0 + _rng.nextDouble() * 6.0;
      audioPlayer?.playTasSplash();
    }

    // 1. Vardiya süresi (peştemal kapalıyken yarı hız!)
    _shiftTimeRemaining = max(0.0, _shiftTimeRemaining - safeDt * flowFactor);
    if (_shiftTimeRemaining <= 0) {
      _completeVictory();
      return;
    }

    // 2. Basılı tutma şarjı
    if (_isCharging && !_isThrowCancelled) {
      _chargeValue +=
          (safeDt / SharedThrowMechanics.chargeDurationSeconds) * _chargeDir;
      if (_chargeValue >= 1.0) {
        _chargeValue = 1.0;
        _chargeDir = -1;
      } else if (_chargeValue <= 0.03 && _chargeDir == -1) {
        _chargeValue = 0.03;
        _chargeDir = 1;
      }
    }

    // 3. Havadaki simitler (Tellak çarpışması kontrolü dâhil!)
    for (var i = _simits.length - 1; i >= 0; i--) {
      final simit = _simits[i];
      simit.progress += safeDt / simit.duration;
      simit.rotation += simit.rotationSpeed * safeDt;

      // Tellak geçerken simit ona değerse 1 can gider!
      final tellak = _activeTellak;
      if (tellak != null &&
          tellak.phase == TellakPhase.passing &&
          !tellak.wasHit &&
          simit.progress >= 0.15 &&
          (simit.groundPosition - tellak.position).distance <=
              tellak.hitRadius) {
        tellak.wasHit = true;
        _tellakHitsCount++;
        _simits.removeAt(i);
        _spawnBurst(tellak.position, 14, golden: false);
        audioPlayer?.playTellakDestuur();
        _loseLife(
          Offset(tellak.position.dx, tellak.position.dy - 26),
          'Tellağa çarptı! -1 ♥',
        );
        if (_phase != GamePhase.playing) return;
        continue;
      }

      if (simit.progress >= 1.0) {
        _resolveSimitLand(simit);
        _simits.removeAt(i);
        if (_phase != GamePhase.playing) return;
      }
    }

    // 4. Engeller (Sabun, Peştemal, Tellak + Hamam Ağası)
    // Denge kuralları: en fazla 2 engel, peştemal kapalıyken tellak gelmez, engeller arası en az 3 sn!
    _updateSoap(safeDt);
    _updatePestemal(safeDt);
    _updateTellakAndAgasi(safeDt);

    // 5. Kurna müşterileri ve havuz yüzücüleri
    for (var i = _bathers.length - 1; i >= 0; i--) {
      final b = _bathers[i];
      b.animPhase += safeDt * (b.isSwimmer ? 7.5 : 3.2);
      if (b.speechTimer > 0) b.speechTimer = max(0.0, b.speechTimer - safeDt);

      switch (b.status) {
        case HamamBatherStatus.waiting:
          if (b.isSwimmer) {
            // Ortadaki sekizgen havuz yüzücüsü: çıkıp giderse CAN GİTMEZ!
            b.swimElapsed += safeDt * flowFactor;
            final ny =
                (b.position.dy - HamamLayout.poolCenter.dy) /
                (HamamLayout.poolRadiusY - 14.0);
            final chordHalf =
                (HamamLayout.poolRadiusX - 22.0) *
                sqrt(max(0.25, 1.0 - ny * ny));
            final minX = HamamLayout.poolCenter.dx - chordHalf;
            final maxX = HamamLayout.poolCenter.dx + chordHalf;
            var nx = b.position.dx + b.swimDirX * b.swimSpeed * safeDt;
            if (nx < minX) {
              nx = minX;
              b.swimDirX = 1.0;
            } else if (nx > maxX) {
              nx = maxX;
              b.swimDirX = -1.0;
            }
            b.position = Offset(nx, b.position.dy);
            if (b.swimElapsed >= b.swimDuration) {
              b.status = HamamBatherStatus.left;
              b.stateTimer = 0.5;
            }
          } else {
            // Kurna müşterisi: sabrı biterse 1 can gider (peştemal/tellak varken yarı hız!)
            b.patienceLeft -=
            safeDt * patienceFactor * SharedThrowMechanics.globalTempoEase;
            if (b.patienceLeft <= 0) {
              b.patienceLeft = 0;
              b.status = HamamBatherStatus.left;
              b.stateTimer = 0.85;
              b.speech = 'Beklemekten buruştum!';
              b.speechTimer = 0.85;
              audioPlayer?.playBatherMiss('audio/hamam/hamam_miss_5.mp3');
              _loseLife(
                Offset(b.position.dx, b.position.dy - 20),
                'Beklemekten buruştum! -1 ♥',
              );
              if (_phase != GamePhase.playing) return;
            }
          }
        case HamamBatherStatus.served:
        case HamamBatherStatus.left:
          b.stateTimer -= safeDt;
          if (b.stateTimer <= 0) {
            _bathers.removeAt(i);
          }
      }
    }

    // 6. Yeni kurna müşterileri & havuz yüzücüleri
    _spawnCooldown -= safeDt * flowFactor;
    final activeKurna = activeKurnaBatherCount;
    if (activeKurna < level.maxConcurrentBathers &&
        (_spawnCooldown <= 0 || activeKurna == 0)) {
      _spawnKurnaBather();
      _spawnCooldown = activeKurna == 0 ? 0.85 : level.spawnIntervalSeconds;
    }

    if (level.maxSwimmers > 0) {
      _swimmerCooldown -= safeDt * flowFactor;
      if (_swimmerCooldown <= 0 && activeSwimmerCount < level.maxSwimmers) {
        _spawnSwimmer();
        _swimmerCooldown = level.swimmerIntervalSeconds;
      }
    }

    // 7. Havuzda yüzen ıska simitler, parçacıklar ve yazılar
    for (var i = _poolSimits.length - 1; i >= 0; i--) {
      _poolSimits[i].life -= safeDt;
      if (_poolSimits[i].life <= 0) _poolSimits.removeAt(i);
    }
    for (var i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.position = Offset(
        p.position.dx + p.velocity.dx * safeDt,
        p.position.dy + p.velocity.dy * safeDt,
      );
      p.velocity = Offset(p.velocity.dx, p.velocity.dy + 110 * safeDt);
      p.life -= safeDt;
      if (p.life <= 0) _particles.removeAt(i);
    }
    for (var i = _banners.length - 1; i >= 0; i--) {
      final b = _banners[i];
      b.position = Offset(b.position.dx, b.position.dy - 26 * safeDt);
      b.life -= safeDt;
      if (b.life <= 0) _banners.removeAt(i);
    }

    notifyListeners();
  }

  HamamHudSnapshot _buildHudSnapshot() {
    return HamamHudSnapshot(
      phase: _phase,
      score: _score,
      lives: _lives,
      combo: _combo,
      displaySeconds: _shiftTimeRemaining.ceil(),
      aimAssist: _aimAssist,
      soundEnabled: _soundEnabled,
      earnedStars: _earnedStars,
      servedCount: _servedCount,
      traySimits: _tray.count,
      isSlipping: isSlipping,
      isPestemalCovered: isPestemalCovered,
      isTellakActive: isTellakActive,
      hasAgasi: _activeAgasi != null && !_activeAgasi!.fed,
      topNoticeText: _topNotice?.text ?? '',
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
    audioPlayer?.stopWaterAmbience();
    hudNotifier.dispose();
    super.dispose();
  }
}
