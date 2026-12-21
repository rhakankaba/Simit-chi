import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/life_feedback_widgets.dart';
import 'package:flutter/services.dart';

import '../../../../data/mahalle_maci_level_catalog.dart';
import '../../../../data/mahalle_maci_voice_lines.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/mahalle_maci_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/mahalle_maci_models.dart';
import '../../game/view_models/game_view_model.dart';

part 'mahalle_maci_events_controller.dart';

/// "Mahalle Maçı" (9. Ana Bölüm) oynanış durumu, hareketli/sabit hedefler,
/// 4 mahalle engeli (toz bulutu, top çarpması, mahalle abisi, annesi yemeğe çağırdı)
/// ve bonus salçalı ekmek (+1 can) yönetimi.
class MahalleMaciViewModel extends ChangeNotifier {
  MahalleMaciViewModel({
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
    hudNotifier = ValueNotifier<MahalleMaciHudSnapshot>(_buildHudSnapshot());
    if (enableMechanicTips) {
      _loadTipFlags();
    }
  }

  static const double minObstacleGapSeconds = 3.0;
  static const double abiPatienceSlowFactor = 0.5;
  static const double perTargetSpeechCooldownSeconds = 2.3;

  final MahalleMaciLevelDefinition level;
  final ProgressRepository? progressRepository;
  final MahalleMaciAudioPlayer? audioPlayer;
  final CosmeticLoadout cosmetics;
  final bool enableHaptics;
  final bool enableMechanicTips;
  final Random _rng;

  late final ValueNotifier<MahalleMaciHudSnapshot> hudNotifier;
  final SimitTrayController _tray = SimitTrayController();

  final Map<String, double> _lastSpokenByTargetKey = {};
  final Map<String, int> _lastLineIndexByBucket = {};

  GamePhase _phase = GamePhase.ready;
  int _score = 0;
  int _lives = SharedThrowMechanics.maxLives;
  final LifeLossTracker lifeLossTracker = LifeLossTracker();
  int _combo = 0;
  int _bestCombo = 0;
  bool _comboLifeBonusGranted = false;
  int _servedCount = 0;
  int _missedCount = 0;
  int _dustSpawnsCount = 0;
  int _ballHitSpawnsCount = 0;
  int _abiSpawnsCount = 0;
  int _abiHitCount = 0;
  int _momCalledHomeCount = 0;
  int _salcaliCaughtCount = 0;
  int _throwsCount = 0;
  int _earnedStars = 0;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedServedToTotal = 0;

  double _shiftTimeRemaining = 45.0;
  double _elapsedTime = 0.0;
  double _spawnCooldown = 1.2;
  double _dustCooldown = 0.0;
  double _ballHitCooldown = 0.0;
  double _abiCooldown = 0.0;
  double _momCallCooldown = 0.0;
  double _salcaliCooldown = 0.0;
  int _plannedSalcaliSpawns = 0;
  int _salcaliSpawnedCount = 0;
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

  final MahalleMatchBall _matchBall = MahalleMatchBall();
  final List<MahalleTargetInstance> _targets = [];
  final List<MahalleFlyingSimit> _simits = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];

  DustCloudEvent? _activeDust;
  BallHitHeroEvent? _activeBallHit;
  MahalleAbisiEvent? _activeAbi;
  MomDinnerCallEvent? _activeMomCall;
  SalcaliEkmekBonusEvent? _activeSalcaliEkmek;
  MahalleTopNotice? _topNotice;

  MahalleMechanicTip? _activeTip;
  final Set<String> _seenTips = {};

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get missedCount => _missedCount;
  int get dustSpawnsCount => _dustSpawnsCount;
  int get ballHitSpawnsCount => _ballHitSpawnsCount;
  int get abiSpawnsCount => _abiSpawnsCount;
  int get abiHitCount => _abiHitCount;
  int get momCalledHomeCount => _momCalledHomeCount;
  int get salcaliCaughtCount => _salcaliCaughtCount;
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
  MahalleMechanicTip? get activeTip => _activeTip;

  MahalleMatchBall get matchBall => _matchBall;
  List<MahalleTargetInstance> get targets => _targets;
  List<MahalleFlyingSimit> get simits => _simits;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  DustCloudEvent? get activeDust => _activeDust;
  BallHitHeroEvent? get activeBallHit => _activeBallHit;
  MahalleAbisiEvent? get activeAbi => _activeAbi;
  MomDinnerCallEvent? get activeMomCall => _activeMomCall;
  SalcaliEkmekBonusEvent? get activeSalcaliEkmek => _activeSalcaliEkmek;
  MahalleTopNotice? get topNotice => _topNotice;

  bool get isDustActive => _activeDust?.phase == DustCloudPhase.active;
  bool get isBallDazed => _activeBallHit?.phase == BallHitPhase.dazed;
  bool get isAbiCrossing => _activeAbi?.phase == MahalleAbisiPhase.crossing;
  bool get isMomCalling => _activeMomCall != null;

  /// "Annesi yemeğe çağırdı!" ile ceza olmadan kaybolan hedefler, yıldız hesabının
  /// adil kalması için eşik puanından orantılı biçimde düşülür.
  int get effectiveTwoStarScore =>
      max(300, level.twoStarScore - _momCalledHomeCount * 65);

  int get effectiveThreeStarScore => max(
    effectiveTwoStarScore + 180,
    level.threeStarScore - _momCalledHomeCount * 95,
  );

  /// Aktif engel sayısı (iki engel asla aynı anda başlamaz!).
  int get activeObstacleCount {
    var count = 0;
    if (_activeDust != null) count++;
    if (_activeBallHit != null) count++;
    if (_activeAbi != null) count++;
    if (_activeMomCall != null) count++;
    return count;
  }

  /// Mahalle Abisi geçerken hedef sabrı yarı hızda akar (adil bekleme süresi).
  double get currentPatienceFlowFactor =>
      isAbiCrossing ? abiPatienceSlowFactor : 1.0;

  SimitciPose get simitciPose {
    if (_isCharging && !_isThrowCancelled) return SimitciPose.charge;
    if (_playerThrowPoseTimer > 0) return SimitciPose.throwPose;
    if (_playerSadTimer > 0 || isBallDazed) return SimitciPose.sad;
    if (_playerHappyTimer > 0) return SimitciPose.happy;
    return SimitciPose.idle;
  }

  double get currentComboMultiplier =>
      SharedThrowMechanics.comboMultiplier(_combo);

  double get effectiveAimAngle {
    final ballWobble = _activeBallHit?.aimWobbleRadians ?? 0.0;
    final dustDrift = _activeDust?.aimDriftRadians ?? 0.0;
    return (_aimAngle + ballWobble + dustDrift).clamp(-pi * 0.89, -pi * 0.11);
  }

  double get effectiveChargeValue {
    final ballDelta = _activeBallHit?.chargeWobbleDelta ?? 0.0;
    final dustDelta = _activeDust?.chargeDriftDelta ?? 0.0;
    return (_chargeValue + ballDelta + dustDelta).clamp(0.03, 1.0);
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

  bool get isLockedOnSalcaliEkmek {
    if (!_isCharging || _isThrowCancelled) return false;
    final salcali = _activeSalcaliEkmek;
    if (salcali == null || salcali.caught || salcali.landedOnGround) {
      return false;
    }
    return (predictedLandingPoint - salcali.position).distance <=
        salcali.hitRadius;
  }

  MahalleTargetInstance? get lockedTarget {
    if (!_isCharging || _isThrowCancelled || isLockedOnSalcaliEkmek) {
      return null;
    }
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
    progressRepository?.markMahalleMaciTipSeen(tip.name);
    notifyListeners();
  }

  Future<void> _loadTipFlags() async {
    for (final tip in MahalleMechanicTip.values) {
      if (await progressRepository?.hasSeenMahalleMaciTip(tip.name) ?? false) {
        _seenTips.add(tip.name);
      }
    }
  }

  void _maybeShowTip(MahalleMechanicTip tip) {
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
      _maybeShowTip(MahalleMechanicTip.bakkalAndRetriever);
    } else if (level.levelNumber == 3) {
      _maybeShowTip(MahalleMechanicTip.dustCloud);
    } else if (level.levelNumber == 4) {
      _maybeShowTip(MahalleMechanicTip.firstGoalkeeper);
    } else if (level.levelNumber == 5) {
      _maybeShowTip(MahalleMechanicTip.balconyAuntieAndSalcali);
    } else if (level.levelNumber == 6) {
      _maybeShowTip(MahalleMechanicTip.ballHitHero);
    } else if (level.levelNumber == 7) {
      _maybeShowTip(MahalleMechanicTip.mahalleAbisi);
    } else if (level.levelNumber == 8) {
      _maybeShowTip(MahalleMechanicTip.secondGoalkeeperAndMomCall);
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
      MahalleFlyingSimit(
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

    // Atış SFX'i ayrı kanalda çalar; Mahalle Abisi konuşuyorsa ASLA kesmez!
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

  MahalleTargetInstance? findHitTarget(
    Offset land, {
    double radiusOffset = 0.0,
  }) {
    MahalleTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != MahalleTargetStatus.waiting) continue;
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

    // 1. Basılı tut-bırak güç doldurma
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

    // 2. Sahadaki futbol topunun canlı hareketi
    _updateMatchBall(safeDt);

    // 3. 4 Mahalle Engeli (ikisi asla aynı anda başlamaz, bonusla çakışmaz, adil rastgele seçim!)
    _updateActiveObstacles(safeDt);
    _maybeTriggerNextObstacle();

    // 4. Bonus Salçalı Ekmek (+1 Can, Seviye 5+, engellerle çakışmaz!)
    _updateSalcaliEkmek(safeDt);

    // 5. Havadaki simitler (Mahalle Abisi çarpma kontrolü dâhil!)
    final landed = <MahalleFlyingSimit>[];
    final interceptedSimits = <MahalleFlyingSimit>[];
    for (final s in _simits) {
      s.progress += safeDt / s.duration;
      s.rotation += s.rotationSpeed * safeDt;
      if (s.progress < 1.0 && _checkMidFlightInterception(s)) {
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

    // 6. Hedeflerin koşu/kaleci/top-toplayıcı hareketi ve sabır güncellemesi
    for (var i = _targets.length - 1; i >= 0; i--) {
      final t = _targets[i];
      t.animPhase += safeDt * 6.0;
      if (t.speechTimer > 0) t.speechTimer = max(0.0, t.speechTimer - safeDt);

      if (t.status == MahalleTargetStatus.waiting) {
        _updateTargetMovement(t, safeDt);
        t.patienceLeft -= patienceDt * SharedThrowMechanics.globalTempoEase;
        if (t.patienceLeft <= 0) {
          t.patienceLeft = 0;
          t.status = MahalleTargetStatus.left;
          t.stateTimer = 0.85;
          audioPlayer?.playMiss();
          _speakForTarget(t, MahalleMaciVoiceMood.miss);
          _loseLife(
            Offset(t.position.dx, t.position.dy - 24),
            'Beklemekten sıkıldı! -1 ♥',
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

    // 7. Yeni hedef çıkar (sahada her zaman en az 1 oyuncu kalır!)
    _spawnCooldown -= safeDt;
    if (_spawnCooldown <= 0 &&
        activeWaitingCount < level.maxConcurrentTargets) {
      _spawnNextTarget();
      _spawnCooldown = level.spawnIntervalSeconds;
    } else if (activeWaitingPlayingKidsCount == 0 &&
        activeWaitingCount < level.maxConcurrentTargets) {
      _spawnPlayingKidIfPossible();
    }

    // 8. Parçacık ve uçan yazılar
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

    // 9. Süre dolunca zafer!
    if (_phase == GamePhase.playing && _shiftTimeRemaining <= 0) {
      _completeVictory();
      return;
    }

    notifyListeners();
  }

  int get activeWaitingCount =>
      _targets.where((t) => t.status == MahalleTargetStatus.waiting).length;

  int get activeWaitingPlayingKidsCount => _targets
      .where(
        (t) =>
            t.status == MahalleTargetStatus.waiting &&
            t.kind == MahalleTargetKind.playingKid,
      )
      .length;

  MahalleMaciHudSnapshot _buildHudSnapshot() {
    return MahalleMaciHudSnapshot(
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
      isDustActive: isDustActive,
      isBallDazed: isBallDazed,
      isAbiCrossing: isAbiCrossing,
      isMomCalling: isMomCalling,
      hasSalcaliEkmek:
          _activeSalcaliEkmek != null &&
          !_activeSalcaliEkmek!.caught &&
          !_activeSalcaliEkmek!.landedOnGround,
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
