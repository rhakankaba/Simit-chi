import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/life_feedback_widgets.dart';
import 'package:flutter/services.dart';

import '../../../../data/piknik_level_catalog.dart';
import '../../../../data/piknik_voice_lines.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/piknik_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/piknik_models.dart';
import '../../game/view_models/game_view_model.dart';

part 'piknik_events_controller.dart';

/// "Göl Kenarı Pikniği" (5. Ana Bölüm) oynanış durumu, hedefleri, engelleri ve skor yönetimi.
/// Hamam bölümüyle birebir aynı tek dokunuş / güç doldurarak atış, can, yıldız, duraklatma
/// ve ikinci parmakla engel kaldırma mantığını uygular.
class PiknikViewModel extends ChangeNotifier {
  PiknikViewModel({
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
    hudNotifier = ValueNotifier<PiknikHudSnapshot>(_buildHudSnapshot());
    if (enableMechanicTips) {
      _loadTipFlags();
    }
  }

  static const double minObstacleGapSeconds = 3.0;
  static const double kiteSlowFactor = 0.5;
  static const double kiteDismissSwipePx = 52.0;

  /// Aynı hedefin art arda çok sık konuşmasını engelleyen hedef başına kısa bekleme süresi.
  static const double perTargetSpeechCooldownSeconds = 2.4;

  final Map<String, double> _lastSpokenByTargetKey = {};
  final Map<String, int> _lastLineIndexByBucket = {};

  final PiknikLevelDefinition level;
  final ProgressRepository? progressRepository;
  final PiknikAudioPlayer? audioPlayer;
  final CosmeticLoadout cosmetics;
  final bool enableHaptics;
  final bool enableMechanicTips;
  final Random _rng;

  late final ValueNotifier<PiknikHudSnapshot> hudNotifier;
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
  int _watermelonRescuedCount = 0;
  int _smokeSpawnsCount = 0;
  int _ballBonkSpawnsCount = 0;
  int _kiteSwipedDismissCount = 0;
  int _throwsCount = 0;
  int _earnedStars = 0;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedServedToTotal = 0;

  double _shiftTimeRemaining = 45.0;
  double _elapsedTime = 0.0;
  double _spawnCooldown = 1.0;
  double _smokeCooldown = 0.0;
  double _ballBonkCooldown = 0.0;
  double _kiteCooldown = 0.0;
  double _watermelonCooldown = 0.0;
  int _plannedWatermelons = 0;
  int _watermelonsSpawnedCount = 0;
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

  // Alçalan uçurtma aşağı kaydırma izleme (hamam peştemaliyle birebir aynı — atış sayılmaz!)
  double? _kiteSwipeStartY;
  bool _kiteSwipeBySecondary = false;

  double _playerThrowPoseTimer = 0.0;
  double _playerHappyTimer = 0.0;
  double _playerSadTimer = 0.0;

  final List<PiknikTargetInstance> _targets = [];
  final List<PiknikFlyingSimit> _simits = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];

  MangalSmokeEvent? _activeSmoke;
  BallBonkEvent? _activeBallBonk;
  FlyingKiteEvent? _activeKite;
  WingTrayDayiEvent? _activeWingDayi;
  double _wingDayiCooldown = 14.0;
  LakeWatermelonEvent? _activeWatermelon;
  PiknikTopNotice? _topNotice;

  PiknikMechanicTip? _activeTip;
  final Set<String> _seenTips = {};

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get missedCount => _missedCount;
  int get watermelonRescuedCount => _watermelonRescuedCount;
  int get smokeSpawnsCount => _smokeSpawnsCount;
  int get ballBonkSpawnsCount => _ballBonkSpawnsCount;
  int get kiteSwipedDismissCount => _kiteSwipedDismissCount;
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
  PiknikMechanicTip? get activeTip => _activeTip;

  List<PiknikTargetInstance> get targets => _targets;
  List<PiknikFlyingSimit> get simits => _simits;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  MangalSmokeEvent? get activeSmoke => _activeSmoke;
  BallBonkEvent? get activeBallBonk => _activeBallBonk;
  FlyingKiteEvent? get activeKite => _activeKite;
  WingTrayDayiEvent? get activeWingDayi => _activeWingDayi;
  LakeWatermelonEvent? get activeWatermelon => _activeWatermelon;
  PiknikTopNotice? get topNotice => _topNotice;

  bool get isSmokeActive => _activeSmoke?.phase == MangalSmokePhase.active;
  bool get isDazed => _activeBallBonk?.phase == BallBonkPhase.dazed;
  bool get isKiteCovered => _activeKite?.phase == KiteObstaclePhase.covered;
  bool get isKiteActive => _activeKite != null;

  /// Aktif engel sayısı (ikisi aynı anda başlamaz!).
  int get activeObstacleCount {
    var count = 0;
    if (_activeSmoke != null) count++;
    if (_activeBallBonk != null) count++;
    if (_activeKite != null) count++;
    if (_activeWingDayi != null) count++;
    return count;
  }

  /// Uçurtma ekranı kapattığında süre ve sabır yarı hızda akar (hamam peştemaliyle aynı!).
  double get currentTimeFlowFactor => isKiteCovered ? kiteSlowFactor : 1.0;

  /// Simitçi çocuğun aktif pozu.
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
    final bonkWobble = _activeBallBonk?.aimWobbleRadians ?? 0.0;
    final smokeDrift = _activeSmoke?.aimDriftRadians ?? 0.0;
    return (_aimAngle + bonkWobble + smokeDrift).clamp(-pi * 0.89, -pi * 0.11);
  }

  double get effectiveChargeValue {
    final bonkDelta = _activeBallBonk?.chargeWobbleDelta ?? 0.0;
    final smokeDelta = _activeSmoke?.chargeDriftDelta ?? 0.0;
    return (_chargeValue + bonkDelta + smokeDelta).clamp(0.03, 1.0);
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

  bool get isLockedOnWatermelon {
    if (!_isCharging || _isThrowCancelled) return false;
    final melon = _activeWatermelon;
    if (melon == null || melon.rescued) return false;
    return (predictedLandingPoint - melon.position).distance <= melon.hitRadius;
  }

  PiknikTargetInstance? get lockedTarget {
    if (!_isCharging || _isThrowCancelled || isLockedOnWatermelon) return null;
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
    progressRepository?.markPiknikTipSeen(tip.name);
    notifyListeners();
  }

  Future<void> _loadTipFlags() async {
    for (final tip in PiknikMechanicTip.values) {
      if (await progressRepository?.hasSeenPiknikTip(tip.name) ?? false) {
        _seenTips.add(tip.name);
      }
    }
  }

  void _maybeShowTip(PiknikMechanicTip tip) {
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
    // Seviye başında yeni açılan hedefler için tek seferlik ipucu göster.
    if (level.levelNumber == 4) {
      _maybeShowTip(PiknikMechanicTip.hammock);
    } else if (level.levelNumber == 6) {
      _maybeShowTip(PiknikMechanicTip.kidsAndBall);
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
      _kiteSwipeStartY = null;
      _kiteSwipeBySecondary = false;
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

  /// İkinci parmakla alçalan uçurtmayı atışı bozmadan aşağı kaydırma.
  void onSecondaryPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing || _activeTip != null) return;
    if (isKiteCovered) {
      _kiteSwipeStartY = worldPoint.dy;
      _kiteSwipeBySecondary = true;
      _activeKite!.swipeOffsetY = 0.0;
      notifyListeners();
    }
  }

  void onSecondaryPointerMove(Offset worldPoint) {
    if (_phase != GamePhase.playing ||
        _activeTip != null ||
        !_kiteSwipeBySecondary) {
      return;
    }
    _advanceKiteSwipe(worldPoint);
  }

  void onSecondaryPointerUp() {
    if (!_kiteSwipeBySecondary) return;
    _kiteSwipeStartY = null;
    _kiteSwipeBySecondary = false;
    if (_activeKite != null) {
      _activeKite!.swipeOffsetY = 0.0;
    }
    notifyListeners();
  }

  void _advanceKiteSwipe(Offset worldPoint) {
    if (!isKiteCovered || _kiteSwipeStartY == null) return;
    final dy = worldPoint.dy - _kiteSwipeStartY!;
    _activeKite!.swipeOffsetY = max(0.0, dy);
    if (dy >= kiteDismissSwipePx) {
      _activeKite = null;
      _kiteSwipeStartY = null;
      _kiteSwipeBySecondary = false;
      _kiteSwipedDismissCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _kiteCooldown = level.kiteIntervalSeconds;
      _addBanner(
        const Offset(195, 340),
        'Uçurtma kaldırıldı!',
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
    if (_phase != GamePhase.playing || _activeTip != null) return;

    // 1. Alçalan uçurtma ekranı kapattıysa aşağı kaydırma başlat — ATIŞ SAYILMAZ!
    if (isKiteCovered) {
      _kiteSwipeStartY = worldPoint.dy;
      _kiteSwipeBySecondary = false;
      _activeKite!.swipeOffsetY = 0.0;
      notifyListeners();
      return;
    }

    // 2. Normal basılı tut-bırak atış (top çarpması sarsıntısında da atış yapılabilir!)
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

    if (isKiteCovered && _kiteSwipeStartY != null && !_kiteSwipeBySecondary) {
      _advanceKiteSwipe(worldPoint);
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
    if (_kiteSwipeStartY != null && !_kiteSwipeBySecondary) {
      _kiteSwipeStartY = null;
      if (_activeKite != null) {
        _activeKite!.swipeOffsetY = 0.0;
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
    final flightDuration = SharedThrowMechanics.flightDurationForCharge(
      effCharge,
    );
    final peakZ = SharedThrowMechanics.peakHeightForCharge(effCharge);

    _simits.add(
      PiknikFlyingSimit(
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
    if (!_kiteSwipeBySecondary) {
      _kiteSwipeStartY = null;
      if (_activeKite != null) {
        _activeKite!.swipeOffsetY = 0.0;
      }
    }
    if (_isCharging) {
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _chargeDir = 1;
    }
    notifyListeners();
  }

  PiknikTargetInstance? findHitTarget(
    Offset land, {
    double radiusOffset = 0.0,
  }) {
    PiknikTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != PiknikTargetStatus.waiting) continue;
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
    final flowDt = safeDt * currentTimeFlowFactor;

    _elapsedTime += safeDt;
    _shiftTimeRemaining = max(0.0, _shiftTimeRemaining - flowDt);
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

    // 2. Engeller (sis/duman, top kafaya çarpması, uçurtma, kanat tepsili dayı — ikisi aynı anda başlamaz!)
    _updateSmoke(safeDt);
    _updateBallBonk(safeDt);
    _updateKite(safeDt);
    _updateWingTrayDayi(safeDt);

    // 3. Bonus gölde karpuz (+1 can, Seviye 5+)
    _updateWatermelon(safeDt);

    // 4. Havadaki simitler
    final landed = <PiknikFlyingSimit>[];
    final intercepted = <PiknikFlyingSimit>[];
    for (final s in _simits) {
      s.progress += safeDt / s.duration;
      s.rotation += s.rotationSpeed * safeDt;
      // Havada kanat tepsisi taşıyan dayıya çarpma kontrolü (-1 Can!)
      final wd = _activeWingDayi;
      if (wd != null &&
          wd.phase == WingTrayDayiPhase.crossing &&
          !wd.wasHit &&
          s.progress >= 0.25 &&
          s.progress <= 0.94 &&
          (s.groundPosition - wd.position).distance <= wd.hitRadius) {
        _handleWingDayiHit(wd);
        intercepted.add(s);
        continue;
      }
      if (s.progress >= 1.0) {
        s.progress = 1.0;
        landed.add(s);
      }
    }
    for (final s in intercepted) {
      _simits.remove(s);
    }
    for (final s in landed) {
      _simits.remove(s);
      _resolveSimitLand(s);
    }

    // 5. Hedeflerin animasyon, hareket ve sabır güncellemesi
    for (var i = _targets.length - 1; i >= 0; i--) {
      final t = _targets[i];
      t.animPhase += safeDt * 5.0;
      if (t.speechTimer > 0) t.speechTimer = max(0.0, t.speechTimer - safeDt);

      // Hareketli hedefler: hamak dayısı ve top oynayan çocuklar
      if (t.status == PiknikTargetStatus.waiting) {
        if (t.kind == PiknikTargetKind.hammockUncle) {
          t.swingPhase += safeDt * t.moveSpeed;
          final offsetX = sin(t.swingPhase) * PiknikLayout.hammockSwingRangeX;
          final dipY = cos(t.swingPhase * 2).abs() * 4.0;
          t.position = Offset(
            PiknikLayout.hammockCenter.dx + offsetX,
            PiknikLayout.hammockCenter.dy + dipY,
          );
        } else if (t.kind == PiknikTargetKind.playingChild) {
          var nx = t.position.dx + t.moveDirX * t.moveSpeed * safeDt;
          if (nx < PiknikLayout.kidsMinX) {
            nx = PiknikLayout.kidsMinX;
            t.moveDirX = 1.0;
          } else if (nx > PiknikLayout.kidsMaxX) {
            nx = PiknikLayout.kidsMaxX;
            t.moveDirX = -1.0;
          }
          final hopY = sin(t.animPhase * 2.2).abs() * 3.5;
          t.position = Offset(nx, t.basePosition.dy - hopY);
        }

        t.patienceLeft -= flowDt * SharedThrowMechanics.globalTempoEase;
        if (t.patienceLeft <= 0) {
          t.patienceLeft = 0;
          t.status = PiknikTargetStatus.left;
          t.stateTimer = 0.9;
          audioPlayer?.playMiss();
          _speakForTarget(t, PiknikVoiceMood.miss);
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

    // 6. Yeni simit bekleyen hedef çıkar (tahta boşsa hemen çıkar!)
    _spawnCooldown -= flowDt;
    if ((_spawnCooldown <= 0 || activeWaitingCount == 0) &&
        activeWaitingCount < level.maxConcurrentTargets) {
      _spawnNextTarget();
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
      _targets.where((t) => t.status == PiknikTargetStatus.waiting).length;

  PiknikHudSnapshot _buildHudSnapshot() {
    return PiknikHudSnapshot(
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
      isSmokeActive: isSmokeActive,
      isDazed: isDazed,
      isKiteCovered: isKiteCovered,
      hasWatermelon: _activeWatermelon != null && !_activeWatermelon!.rescued,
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
