import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/life_feedback_widgets.dart';
import 'package:flutter/services.dart';

import '../../../../data/dugun_level_catalog.dart';
import '../../../../data/dugun_voice_lines.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/dugun_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/dugun_models.dart';
import '../../../../domain/models/game_entities.dart';
import '../../game/view_models/game_view_model.dart';

part 'dugun_events_controller.dart';

/// "Köy Düğünü" (6. Ana Bölüm) oynanış durumu, hedefleri, 4 düğün engeli ve skor yönetimi.
/// Diğer bölümlerle birebir aynı tek dokunuş / basılı tut-bırak atış, can, yıldız,
/// duraklatma ve ikinci parmakla ekran engelini aşağı kaydırma mantığını uygular.
class DugunViewModel extends ChangeNotifier {
  DugunViewModel({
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
    hudNotifier = ValueNotifier<DugunHudSnapshot>(_buildHudSnapshot());
    if (enableMechanicTips) {
      _loadTipFlags();
    }
  }

  static const double minObstacleGapSeconds = 3.0;
  static const double moneySlowFactor = 0.5;
  static const double sisterPatienceSlowFactor = 0.5;
  static const double moneyDismissSwipePx = 52.0;

  /// Aynı hedefin art arda çok sık konuşmasını engelleyen bekleme süresi.
  static const double perTargetSpeechCooldownSeconds = 2.4;

  final Map<String, double> _lastSpokenByTargetKey = {};
  final Map<String, int> _lastLineIndexByBucket = {};

  final DugunLevelDefinition level;
  final ProgressRepository? progressRepository;
  final DugunAudioPlayer? audioPlayer;
  final CosmeticLoadout cosmetics;
  final bool enableHaptics;
  final bool enableMechanicTips;
  final Random _rng;

  late final ValueNotifier<DugunHudSnapshot> hudNotifier;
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
  int _sisterSpawnsCount = 0;
  int _sisterHitCount = 0;
  int _tipsySpawnsCount = 0;
  int _moneySwipedDismissCount = 0;
  int _runawayKidsSpawnsCount = 0;
  int _kidsSnatchCount = 0;
  int _bouquetCaughtCount = 0;
  int _throwsCount = 0;
  int _earnedStars = 0;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedServedToTotal = 0;

  double _shiftTimeRemaining = 45.0;
  double _elapsedTime = 0.0;
  double _halayPhase = 0.0;
  double _spawnCooldown = 1.0;
  double _sisterCooldown = 0.0;
  double _tipsyCooldown = 0.0;
  double _moneyCooldown = 0.0;
  double _runawayKidsCooldown = 0.0;
  double _bouquetCooldown = 0.0;
  int _plannedBouquets = 0;
  int _bouquetsSpawnedCount = 0;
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

  // Alna yapışan para aşağı kaydırma izleme (atış sayılmaz, 2. parmak destekli!)
  double? _moneySwipeStartY;
  bool _moneySwipeBySecondary = false;

  double _playerThrowPoseTimer = 0.0;
  double _playerHappyTimer = 0.0;
  double _playerSadTimer = 0.0;

  final List<DugunTargetInstance> _targets = [];
  final List<DugunFlyingSimit> _simits = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];

  BrideSisterEvent? _activeBrideSister;
  TipsyFriendsEvent? _activeTipsyFriends;
  UncleMoneyEvent? _activeUncleMoney;
  RunawayKidsEvent? _activeRunawayKids;
  BrideBouquetEvent? _activeBouquet;
  DugunTopNotice? _topNotice;

  DugunMechanicTip? _activeTip;
  final Set<String> _seenTips = {};

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get missedCount => _missedCount;
  int get sisterSpawnsCount => _sisterSpawnsCount;
  int get sisterHitCount => _sisterHitCount;
  int get tipsySpawnsCount => _tipsySpawnsCount;
  int get moneySwipedDismissCount => _moneySwipedDismissCount;
  int get runawayKidsSpawnsCount => _runawayKidsSpawnsCount;
  int get kidsSnatchCount => _kidsSnatchCount;
  int get bouquetCaughtCount => _bouquetCaughtCount;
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
  double get halayPhase => _halayPhase;
  bool get aimAssist => _aimAssist;
  bool get soundEnabled => _soundEnabled;
  bool get isCharging => _isCharging;
  bool get isThrowCancelled => _isThrowCancelled;
  double get chargeValue => _chargeValue;
  double get aimAngle => _aimAngle;
  DugunMechanicTip? get activeTip => _activeTip;

  List<DugunTargetInstance> get targets => _targets;
  List<DugunFlyingSimit> get simits => _simits;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  BrideSisterEvent? get activeBrideSister => _activeBrideSister;
  TipsyFriendsEvent? get activeTipsyFriends => _activeTipsyFriends;
  UncleMoneyEvent? get activeUncleMoney => _activeUncleMoney;
  RunawayKidsEvent? get activeRunawayKids => _activeRunawayKids;
  BrideBouquetEvent? get activeBouquet => _activeBouquet;
  DugunTopNotice? get topNotice => _topNotice;

  bool get isSisterCrossing =>
      _activeBrideSister?.phase == BrideSisterPhase.crossing;
  bool get isDazed => _activeTipsyFriends?.phase == TipsyFriendsPhase.bumped;
  bool get isMoneyCovered =>
      _activeUncleMoney?.phase == UncleMoneyPhase.covered;
  bool get isRunawayKidsActive => _activeRunawayKids != null;

  /// Aktif engel sayısı (ikisi asla aynı anda başlamaz!).
  int get activeObstacleCount {
    var count = 0;
    if (_activeBrideSister != null) count++;
    if (_activeTipsyFriends != null) count++;
    if (_activeUncleMoney != null) count++;
    if (_activeRunawayKids != null) count++;
    return count;
  }

  /// Alna para yapıştırıldığında bölüm süresi yarı hızda akar.
  double get currentTimeFlowFactor => isMoneyCovered ? moneySlowFactor : 1.0;

  /// Gelinin kız kardeşi geçerken veya alna para yapıştığında sabır yarı hızda akar.
  double get currentPatienceFlowFactor {
    if (isMoneyCovered) return moneySlowFactor;
    if (isSisterCrossing) return sisterPatienceSlowFactor;
    return 1.0;
  }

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
    final wobble = _activeTipsyFriends?.aimWobbleRadians ?? 0.0;
    return (_aimAngle + wobble).clamp(-pi * 0.89, -pi * 0.11);
  }

  double get effectiveChargeValue {
    final delta = _activeTipsyFriends?.chargeWobbleDelta ?? 0.0;
    return (_chargeValue + delta).clamp(0.03, 1.0);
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

  bool get isLockedOnBouquet {
    if (!_isCharging || _isThrowCancelled) return false;
    final b = _activeBouquet;
    if (b == null || b.caught) return false;
    return (predictedLandingPoint - b.position).distance <= b.hitRadius;
  }

  DugunTargetInstance? get lockedTarget {
    if (!_isCharging || _isThrowCancelled || isLockedOnBouquet) return null;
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
    progressRepository?.markDugunTipSeen(tip.name);
    notifyListeners();
  }

  Future<void> _loadTipFlags() async {
    for (final tip in DugunMechanicTip.values) {
      if (await progressRepository?.hasSeenDugunTip(tip.name) ?? false) {
        _seenTips.add(tip.name);
      }
    }
  }

  void _maybeShowTip(DugunMechanicTip tip) {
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
    if (level.levelNumber == 3) {
      _maybeShowTip(DugunMechanicTip.halayAndSister);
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
      _moneySwipeStartY = null;
      _moneySwipeBySecondary = false;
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

  /// İkinci parmakla alna yapışan paraları atışı bozmadan aşağı kaydırma.
  void onSecondaryPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing || _activeTip != null) return;
    if (isMoneyCovered) {
      _moneySwipeStartY = worldPoint.dy;
      _moneySwipeBySecondary = true;
      _activeUncleMoney!.swipeOffsetY = 0.0;
      notifyListeners();
    }
  }

  void onSecondaryPointerMove(Offset worldPoint) {
    if (_phase != GamePhase.playing ||
        _activeTip != null ||
        !_moneySwipeBySecondary) {
      return;
    }
    _advanceMoneySwipe(worldPoint);
  }

  void onSecondaryPointerUp() {
    if (!_moneySwipeBySecondary) return;
    _moneySwipeStartY = null;
    _moneySwipeBySecondary = false;
    if (_activeUncleMoney != null) {
      _activeUncleMoney!.swipeOffsetY = 0.0;
    }
    notifyListeners();
  }

  void _advanceMoneySwipe(Offset worldPoint) {
    if (!isMoneyCovered || _moneySwipeStartY == null) return;
    final dy = worldPoint.dy - _moneySwipeStartY!;
    _activeUncleMoney!.swipeOffsetY = max(0.0, dy);
    if (dy >= moneyDismissSwipePx) {
      _activeUncleMoney = null;
      _moneySwipeStartY = null;
      _moneySwipeBySecondary = false;
      _moneySwipedDismissCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _moneyCooldown = level.moneyIntervalSeconds;
      _addBanner(
        const Offset(195, 340),
        'Paralar kaldırıldı!',
        const Color(0xFF86EFAC),
        1.02,
      );
      if (enableHaptics) {
        HapticFeedback.lightImpact();
      }
    }
    notifyListeners();
  }

  void onPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing || _activeTip != null) return;

    // 1. Damadın amcası alna para yapıştırdıysa aşağı kaydırma başlat — ATIŞ SAYILMAZ!
    if (isMoneyCovered) {
      _moneySwipeStartY = worldPoint.dy;
      _moneySwipeBySecondary = false;
      _activeUncleMoney!.swipeOffsetY = 0.0;
      notifyListeners();
      return;
    }

    // 2. Normal basılı tut-bırak atış (nişangâh kayarken de atış yapılabilir!)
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

    if (isMoneyCovered &&
        _moneySwipeStartY != null &&
        !_moneySwipeBySecondary) {
      _advanceMoneySwipe(worldPoint);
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
    if (_moneySwipeStartY != null && !_moneySwipeBySecondary) {
      _moneySwipeStartY = null;
      if (_activeUncleMoney != null) {
        _activeUncleMoney!.swipeOffsetY = 0.0;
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
      DugunFlyingSimit(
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
    if (!_moneySwipeBySecondary) {
      _moneySwipeStartY = null;
      if (_activeUncleMoney != null) {
        _activeUncleMoney!.swipeOffsetY = 0.0;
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

  DugunTargetInstance? findHitTarget(Offset land, {double radiusOffset = 0.0}) {
    DugunTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != DugunTargetStatus.waiting) continue;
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
    final patienceDt = safeDt * currentPatienceFlowFactor;

    _elapsedTime += safeDt;
    _shiftTimeRemaining = max(0.0, _shiftTimeRemaining - flowDt);
    _tray.tick(safeDt);

    if (level.halayCount > 0) {
      _halayPhase += safeDt * level.halaySpeed;
    }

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

    // 2. 4 Düğün Engeli (ikisi asla aynı anda başlamaz!)
    _updateBrideSister(safeDt);
    _updateTipsyFriends(safeDt);
    _updateUncleMoney(safeDt);
    _updateRunawayKids(safeDt);

    // 3. Bonus Gelin Çiçeği (+1 Can, Seviye 5+)
    _updateBouquet(safeDt);

    // 4. Havadaki simitler (havada Gelinin Kız Kardeşi veya Çocuklar kesebilir!)
    final landed = <DugunFlyingSimit>[];
    final interceptedSimits = <DugunFlyingSimit>[];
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

    // 5. Hedeflerin animasyon, halay hareketi ve sabır güncellemesi
    for (var i = _targets.length - 1; i >= 0; i--) {
      final t = _targets[i];
      t.animPhase += safeDt * 5.0;
      if (t.speechTimer > 0) t.speechTimer = max(0.0, t.speechTimer - safeDt);

      if (t.kind == DugunTargetKind.halayDancer && level.halayCount > 0) {
        t.position = DugunLayout.halayPositionForIndex(
          t.halayIndex,
          level.halayCount,
          _halayPhase,
        );
      }

      if (t.status == DugunTargetStatus.waiting) {
        t.patienceLeft -= patienceDt * SharedThrowMechanics.globalTempoEase;
        if (t.patienceLeft <= 0) {
          t.patienceLeft = 0;
          t.status = DugunTargetStatus.left;
          t.stateTimer = 0.9;
          audioPlayer?.playMiss();
          _speakForTarget(t, DugunVoiceMood.miss);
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
      _targets.where((t) => t.status == DugunTargetStatus.waiting).length;

  DugunHudSnapshot _buildHudSnapshot() {
    return DugunHudSnapshot(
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
      isSisterCrossing: isSisterCrossing,
      isDazed: isDazed,
      isMoneyCovered: isMoneyCovered,
      isRunawayKidsActive: isRunawayKidsActive,
      hasBouquet: _activeBouquet != null && !_activeBouquet!.caught,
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
