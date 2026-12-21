import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/life_feedback_widgets.dart';
import 'package:flutter/services.dart';

import '../../../../data/bayram_level_catalog.dart';
import '../../../../data/bayram_voice_lines.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/bayram_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/bayram_models.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/game_entities.dart';
import '../../game/view_models/game_view_model.dart';

part 'bayram_events_controller.dart';

/// "Bayram Sabahı" (7. Ana Bölüm) oynanış durumu, mahalle sokağı hedefleri,
/// 3 sokak engeli (torpil sisi, kaçan koyun, eli sargılı acemi kasap) ve baklava tepsisi bonusu.
class BayramViewModel extends ChangeNotifier {
  BayramViewModel({
    required this.level,
    this.progressRepository,
    this.audioPlayer,
    this.cosmetics = CosmeticLoadout.defaultLoadout,
    bool initialAimAssist = true,
    bool initialSoundEnabled = true,
    this.enableHaptics = true,
    this.enableMechanicTips = false,
    Random? random,
  }) : _aimAssist = initialAimAssist,
       _soundEnabled = initialSoundEnabled,
       _rng = random ?? Random() {
    audioPlayer?.enabled = initialSoundEnabled;
    _resetInternal(startPlaying: false);
    hudNotifier = ValueNotifier<BayramHudSnapshot>(_buildHudSnapshot());
    if (enableMechanicTips) {
      _loadTipFlags();
    }
  }

  static const double minObstacleGapSeconds = 3.0;
  static const double butcherPatienceSlowFactor = 0.5;
  static const double perTargetSpeechCooldownSeconds = 2.4;

  final BayramLevelDefinition level;
  final ProgressRepository? progressRepository;
  final BayramAudioPlayer? audioPlayer;
  final CosmeticLoadout cosmetics;
  final bool enableHaptics;
  final bool enableMechanicTips;
  final Random _rng;

  late final ValueNotifier<BayramHudSnapshot> hudNotifier;
  final SimitTrayController _tray = SimitTrayController();

  GamePhase _phase = GamePhase.ready;
  int _score = 0;
  int _lives = SharedThrowMechanics.maxLives;
  final LifeLossTracker lifeLossTracker = LifeLossTracker();
  int _combo = 0;
  int _bestCombo = 0;
  bool _comboLifeBonusGranted = false;
  int _servedCount = 0;
  int _missedCount = 0;
  int _torpilSpawnsCount = 0;
  int _sheepSpawnsCount = 0;
  int _butcherSpawnsCount = 0;
  int _butcherHitCount = 0;
  int _baklavaCaughtCount = 0;
  int _congregationWavesSpawned = 0;
  int _imamSpawnedCount = 0;
  int _throwsCount = 0;
  int _earnedStars = 0;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedServedToTotal = 0;

  double _shiftTimeRemaining = 45.0;
  double _elapsedTime = 0.0;
  double _spawnCooldown = 1.0;
  double _torpilCooldown = 0.0;
  double _sheepCooldown = 0.0;
  double _butcherCooldown = 0.0;
  double _baklavaCooldown = 0.0;
  int _plannedBaklavas = 0;
  int _baklavasSpawnedCount = 0;
  double _lastObstacleEventElapsed = -10.0;
  int _nextTargetId = 1;

  bool _aimAssist;
  bool _soundEnabled;
  bool _isCharging = false;
  bool _isThrowCancelled = false;
  double _chargeValue = 0.0;
  int _chargeDir = 1;
  double _aimAngle = -pi / 2;
  final RelativeAimController _aimController = RelativeAimController();

  double _playerThrowPoseTimer = 0.0;
  double _playerHappyTimer = 0.0;
  double _playerSadTimer = 0.0;

  final List<BayramTargetInstance> _targets = [];
  final List<BayramFlyingSimit> _simits = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];
  final Map<String, double> _lastSpokenByTargetKey = {};
  final Map<String, int> _lastLineIndexByBucket = {};

  TorpilSmokeEvent? _activeTorpilSmoke;
  EscapedSheepEvent? _activeEscapedSheep;
  AmateurButcherEvent? _activeAmateurButcher;
  BaklavaTrayEvent? _activeBaklava;
  BayramTopNotice? _topNotice;

  BayramMechanicTip? _activeTip;
  final Set<String> _seenTips = {};

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get missedCount => _missedCount;
  int get torpilSpawnsCount => _torpilSpawnsCount;
  int get sheepSpawnsCount => _sheepSpawnsCount;
  int get butcherSpawnsCount => _butcherSpawnsCount;
  int get butcherHitCount => _butcherHitCount;
  int get baklavaCaughtCount => _baklavaCaughtCount;
  int get congregationWavesSpawned => _congregationWavesSpawned;
  int get imamSpawnedCount => _imamSpawnedCount;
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
  BayramMechanicTip? get activeTip => _activeTip;

  List<BayramTargetInstance> get targets => _targets;
  List<BayramFlyingSimit> get simits => _simits;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  TorpilSmokeEvent? get activeTorpilSmoke => _activeTorpilSmoke;
  EscapedSheepEvent? get activeEscapedSheep => _activeEscapedSheep;
  AmateurButcherEvent? get activeAmateurButcher => _activeAmateurButcher;
  BaklavaTrayEvent? get activeBaklava => _activeBaklava;
  BayramTopNotice? get topNotice => _topNotice;

  bool get isTorpilSmokeActive =>
      _activeTorpilSmoke?.phase == TorpilSmokePhase.active;
  bool get isDazed => _activeEscapedSheep?.phase == EscapedSheepPhase.bumped;
  bool get isButcherCrossing =>
      _activeAmateurButcher?.phase == AmateurButcherPhase.crossing;

  /// Aktif engel sayısı (ikisi asla aynı anda başlamaz!).
  int get activeObstacleCount {
    var count = 0;
    if (_activeTorpilSmoke != null) count++;
    if (_activeEscapedSheep != null) count++;
    if (_activeAmateurButcher != null) count++;
    return count;
  }

  /// Acemi kasap ortadan geçerken hedef sabrı yarı hızda akar.
  double get currentPatienceFlowFactor =>
      isButcherCrossing ? butcherPatienceSlowFactor : 1.0;

  SimitciPose get simitciPose {
    if (_isCharging && !_isThrowCancelled) return SimitciPose.charge;
    if (_playerThrowPoseTimer > 0) return SimitciPose.throwPose;
    if (_playerSadTimer > 0 || isDazed) return SimitciPose.sad;
    if (_playerHappyTimer > 0) return SimitciPose.happy;
    return SimitciPose.idle;
  }

  double get currentComboMultiplier =>
      SharedThrowMechanics.comboMultiplier(_combo);

  double get effectiveAimAngle {
    final sheepWobble = _activeEscapedSheep?.aimWobbleRadians ?? 0.0;
    final smokeDrift = _activeTorpilSmoke?.aimDriftRadians ?? 0.0;
    return (_aimAngle + sheepWobble + smokeDrift).clamp(-pi * 0.89, -pi * 0.11);
  }

  double get effectiveChargeValue {
    final sheepDelta = _activeEscapedSheep?.chargeWobbleDelta ?? 0.0;
    final smokeDelta = _activeTorpilSmoke?.chargeDriftDelta ?? 0.0;
    return (_chargeValue + sheepDelta + smokeDelta).clamp(0.03, 1.0);
  }

  Offset get predictedLandingPoint {
    final dist = SharedThrowMechanics.throwDistanceForCharge(
      effectiveChargeValue,
    );
    final ang = effectiveAimAngle;
    return Offset(
      SharedThrowMechanics.playerPos.dx + cos(ang) * dist,
      SharedThrowMechanics.playerPos.dy + sin(ang) * dist,
    );
  }

  bool get isLockedOnBaklava {
    if (!_isCharging || _isThrowCancelled) return false;
    final b = _activeBaklava;
    if (b == null || b.caught) return false;
    return (predictedLandingPoint - b.position).distance <= b.hitRadius;
  }

  BayramTargetInstance? get lockedTarget {
    if (!_isCharging || _isThrowCancelled || isLockedOnBaklava) return null;
    return findHitTarget(predictedLandingPoint);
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

  void dismissActiveTip() {
    final tip = _activeTip;
    if (tip == null) return;
    _activeTip = null;
    _seenTips.add(tip.name);
    progressRepository?.markBayramTipSeen(tip.name);
    notifyListeners();
  }

  Future<void> _loadTipFlags() async {
    for (final tip in BayramMechanicTip.values) {
      if (await progressRepository?.hasSeenBayramTip(tip.name) ?? false) {
        _seenTips.add(tip.name);
      }
    }
  }

  void _maybeShowTip(BayramMechanicTip tip) {
    if (!enableMechanicTips ||
        _activeTip != null ||
        _seenTips.contains(tip.name)) {
      return;
    }
    _activeTip = tip;
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
  }

  void startLevel() {
    lifeLossTracker.reset();
    if (_phase == GamePhase.ready) {
      _phase = GamePhase.playing;
    } else {
      _resetInternal(startPlaying: true);
    }
    audioPlayer?.startAmbience();
    if (level.levelNumber == 2) {
      _maybeShowTip(BayramMechanicTip.balconyAndBaklava);
    } else if (level.levelNumber == 6) {
      _maybeShowTip(BayramMechanicTip.imamArrival);
    }
    notifyListeners();
  }

  void restartLevel() {
    lifeLossTracker.reset();
    _resetInternal(startPlaying: true);
    audioPlayer?.startAmbience();
    notifyListeners();
  }

  void pauseGame() {
    if (_phase == GamePhase.playing) {
      _phase = GamePhase.paused;
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      audioPlayer?.stopAmbience();
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_phase == GamePhase.paused) {
      _phase = GamePhase.playing;
      audioPlayer?.startAmbience();
      notifyListeners();
    }
  }

  void onPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing || _activeTip != null) return;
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
    if (_phase != GamePhase.playing || _activeTip != null) return;
    if (!_isCharging) return;
    _isThrowCancelled = SharedThrowMechanics.isCancelPoint(worldPoint);
    if (!_isThrowCancelled) {
      _aimAngle = _aimController.onMove(worldPoint);
    }
    notifyListeners();
  }

  void onPointerUp() {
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
    final flightDuration = SharedThrowMechanics.flightDurationForCharge(
      effCharge,
    );
    final peakZ = SharedThrowMechanics.peakHeightForCharge(effCharge);

    _simits.add(
      BayramFlyingSimit(
        start: SharedThrowMechanics.playerPos.translate(0, -14),
        target: target,
        duration: flightDuration,
        peakZ: peakZ,
        rotationSpeed: (_rng.nextBool() ? 1 : -1) * (9.5 + effCharge * 5.0),
      ),
    );
    _throwsCount++;
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _playerThrowPoseTimer = 0.30;

    audioPlayer?.playThrow();
    if (enableHaptics) {
      HapticFeedback.selectionClick();
    }
    notifyListeners();
  }

  void onPointerCancel() {
    if (!_isCharging) return;
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    notifyListeners();
  }

  BayramTargetInstance? findHitTarget(
    Offset land, {
    double radiusOffset = 0.0,
  }) {
    BayramTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != BayramTargetStatus.waiting) continue;
      final d = (land - t.position).distance;
      if (d <=
              t.hitRadius * SharedThrowMechanics.globalHitRadiusMultiplier +
                  radiusOffset &&
          d < bestDist) {
        bestDist = d;
        best = t;
      }
    }
    return best;
  }

  void tick(double dt) {
    if (_phase != GamePhase.playing || _activeTip != null) return;
    final safeDt = dt.clamp(0.0, 0.05);
    lifeLossTracker.tick(safeDt);
    final patienceDt = safeDt * currentPatienceFlowFactor;

    _elapsedTime += safeDt;
    _shiftTimeRemaining = max(0.0, _shiftTimeRemaining - safeDt);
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

    // 1. Basılı tut-bırak şarj ilerlemesi
    if (_isCharging && !_isThrowCancelled) {
      _chargeValue +=
          _chargeDir * (safeDt / SharedThrowMechanics.chargeDurationSeconds);
      if (_chargeValue >= 1.0) {
        _chargeValue = 1.0;
        _chargeDir = -1;
      } else if (_chargeValue <= 0.03) {
        _chargeValue = 0.03;
        _chargeDir = 1;
      }
    }

    // 2. 3 Bayram Sokağı Engeli (ikisi asla aynı anda başlamaz!)
    _updateTorpilSmoke(safeDt);
    _updateEscapedSheep(safeDt);
    _updateAmateurButcher(safeDt);

    // 3. Bonus Baklava Tepsisi (+1 Can, Seviye 2+)
    _updateBaklava(safeDt);

    // 4. Havadaki simitler (havada Acemi Kasap'a çarpabilir!)
    final landed = <BayramFlyingSimit>[];
    final interceptedSimits = <BayramFlyingSimit>[];
    for (final s in _simits) {
      s.progress += safeDt / s.duration;
      s.rotation += s.rotationSpeed * safeDt;
      if (s.progress < 1.0 && _checkMidFlightButcherHit(s)) {
        interceptedSimits.add(s);
        continue;
      }
      if (s.progress >= 1.0) {
        s.progress = 1.0;
        landed.add(s);
      }
    }
    for (final s in interceptedSimits) {
      _simits.remove(s);
    }
    for (final s in landed) {
      _simits.remove(s);
      if (_phase == GamePhase.playing) {
        _resolveSimitLand(s);
      }
    }

    if (_phase != GamePhase.playing) {
      notifyListeners();
      return;
    }

    // 5. Hedeflerin animasyon, sokak hareketi ve sabır güncellemesi
    for (var i = _targets.length - 1; i >= 0; i--) {
      final t = _targets[i];
      t.animPhase += safeDt * 5.0;
      if (t.speechTimer > 0) t.speechTimer = max(0.0, t.speechTimer - safeDt);

      if (t.status == BayramTargetStatus.waiting) {
        if (t.kind == BayramTargetKind.balconyBasket) {
          // Balkon sepeti ipte hafifçe salınır
          final swayX = sin(t.animPhase * 0.75 + t.seatSlot) * 3.0;
          final bobY = cos(t.animPhase * 0.9 + t.seatSlot) * 2.5;
          t.position = Offset(
            t.basePosition.dx + swayX,
            t.basePosition.dy + bobY,
          );
        } else if (t.isMoving) {
          // Camiye yetişmeye çalışan adam, dağılan cemaat ve İmam orta sokakta yürür
          var ny = t.position.dy + t.moveDirY * t.moveSpeed * safeDt;
          if (ny < BayramLayout.streetMinY) {
            ny = BayramLayout.streetMinY;
            t.moveDirY = 1.0;
          } else if (ny > BayramLayout.streetMaxY) {
            ny = BayramLayout.streetMaxY;
            t.moveDirY = -1.0;
          }
          t.swayPhase += safeDt * 2.2;
          final weaveAmp = t.kind == BayramTargetKind.hurryingMan ? 16.0 : 8.0;
          final nx = (t.basePosition.dx + sin(t.swayPhase) * weaveAmp).clamp(
            124.0,
            266.0,
          );
          t.position = Offset(nx, ny);
        }

        t.patienceLeft -= patienceDt * SharedThrowMechanics.globalTempoEase;
        if (t.patienceLeft <= 0) {
          t.patienceLeft = 0;
          t.status = BayramTargetStatus.left;
          t.stateTimer = 0.9;
          audioPlayer?.playMiss();
          _speakForTarget(t, BayramVoiceMood.miss);
          _loseLife(
            Offset(t.position.dx, t.position.dy - 24),
            'Beklemekten yoruldu! -1 ♥',
          );
          if (_phase != GamePhase.playing) return;
        }
      } else {
        t.stateTimer -= safeDt;
        if (t.stateTimer <= 0) {
          _targets.removeAt(i);
        }
      }
    }

    // 6. Yeni simit bekleyen hedef (veya aynı cemaatten 2–3'lü grup!) çıkar
    _spawnCooldown -= safeDt;
    if ((_spawnCooldown <= 0 || activeWaitingCount == 0) &&
        activeWaitingCount < level.maxConcurrentTargets) {
      _spawnNextTargetOrCongregation();
      _spawnCooldown = level.spawnIntervalSeconds;
    }

    // 7. Parçacık ve uçan yazılar
    for (var i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.life -= safeDt;
      p.position = Offset(
        p.position.dx + p.velocity.dx * safeDt,
        p.position.dy + p.velocity.dy * safeDt,
      );
      if (p.life <= 0) _particles.removeAt(i);
    }
    for (var i = _banners.length - 1; i >= 0; i--) {
      final b = _banners[i];
      b.life -= safeDt;
      b.position = Offset(b.position.dx, b.position.dy - 26 * safeDt);
      if (b.life <= 0) _banners.removeAt(i);
    }

    // 8. Süre dolunca zafer!
    if (_phase == GamePhase.playing && _shiftTimeRemaining <= 0) {
      _completeVictory();
      return;
    }

    notifyListeners();
  }

  int get activeWaitingCount =>
      _targets.where((t) => t.status == BayramTargetStatus.waiting).length;

  BayramHudSnapshot _buildHudSnapshot() {
    return BayramHudSnapshot(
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
      isTorpilSmokeActive: isTorpilSmokeActive,
      isDazed: isDazed,
      isButcherCrossing: isButcherCrossing,
      hasBaklava: _activeBaklava != null && !_activeBaklava!.caught,
      topNoticeText: _topNotice?.text ?? '',
      activeTip: _activeTip,
    );
  }

  @override
  void notifyListeners() {
    final next = _buildHudSnapshot();
    if (hudNotifier.value != next) {
      hudNotifier.value = next;
    }
    super.notifyListeners();
  }

  @override
  void dispose() {
    audioPlayer?.stopAmbience();
    hudNotifier.dispose();
    super.dispose();
  }
}
