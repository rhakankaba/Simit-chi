import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/life_feedback_widgets.dart';
import 'package:flutter/services.dart';

import '../../../../data/altin_gunu_level_catalog.dart';
import '../../../../data/altin_gunu_voice_lines.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/altin_gunu_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/altin_gunu_models.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/game_entities.dart';
import '../../game/view_models/game_view_model.dart';

part 'altin_gunu_events_controller.dart';

/// "Altın Günü" (8. Ana Bölüm) oynanış durumu, hedefleri, 4 salon engeli
/// (anne terliği, tül, çaydanlık buharı, çay dağıtan gelin), simit kapan çocuklar
/// ve bonus çeyrek altın (+1 can) yönetimi.
class AltinGunuViewModel extends ChangeNotifier {
  AltinGunuViewModel({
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
    hudNotifier = ValueNotifier<AltinGunuHudSnapshot>(_buildHudSnapshot());
    if (enableMechanicTips) {
      _loadTipFlags();
    }
  }

  static const double minObstacleGapSeconds = 3.0;
  static const double tulleSlowFactor = 0.5;
  static const double teaBridePatienceSlowFactor = 0.5;
  static const double tulleDismissSwipePx = 52.0;
  static const double perTargetSpeechCooldownSeconds = 2.4;

  final AltinGunuLevelDefinition level;
  final ProgressRepository? progressRepository;
  final AltinGunuAudioPlayer? audioPlayer;
  final CosmeticLoadout cosmetics;
  final bool enableHaptics;
  final bool enableMechanicTips;
  final Random _rng;

  late final ValueNotifier<AltinGunuHudSnapshot> hudNotifier;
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
  int _tableMissCount = 0;
  int _slipperSpawnsCount = 0;
  int _tulleSpawnsCount = 0;
  int _tulleSwipedDismissCount = 0;
  int _steamSpawnsCount = 0;
  int _teaBrideSpawnsCount = 0;
  int _teaBrideHitCount = 0;
  int _quarterGoldCaughtCount = 0;
  int _kidsSnatchCount = 0;
  int _throwsCount = 0;
  int _earnedStars = 0;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedServedToTotal = 0;

  double _shiftTimeRemaining = 45.0;
  double _elapsedTime = 0.0;
  double _spawnCooldown = 1.0;
  double _slipperCooldown = 0.0;
  double _tulleCooldown = 0.0;
  double _steamCooldown = 0.0;
  double _teaBrideCooldown = 0.0;
  double _quarterGoldCooldown = 0.0;
  int _plannedQuarterGolds = 0;
  int _quarterGoldsSpawnedCount = 0;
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

  // Tül aşağı kaydırma izleme (peştemal/uçurtma ile birebir aynı — atış sayılmaz!)
  double? _tulleSwipeStartY;
  bool _tulleSwipeBySecondary = false;

  double _playerThrowPoseTimer = 0.0;
  double _playerHappyTimer = 0.0;
  double _playerSadTimer = 0.0;

  final List<AltinGunuTargetInstance> _targets = [];
  final List<AltinGunuKidAgent> _kids = [];
  final List<AltinGunuFlyingSimit> _simits = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];

  MotherSlipperEvent? _activeSlipper;
  TulleCurtainEvent? _activeTulle;
  TeapotSteamEvent? _activeSteam;
  TeaServingBrideEvent? _activeTeaBride;
  QuarterGoldBonusEvent? _activeQuarterGold;
  AltinGunuTopNotice? _topNotice;

  AltinGunuMechanicTip? _activeTip;
  final Set<String> _seenTips = {};

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get missedCount => _missedCount;
  int get tableMissCount => _tableMissCount;
  int get slipperSpawnsCount => _slipperSpawnsCount;
  int get tulleSpawnsCount => _tulleSpawnsCount;
  int get tulleSwipedDismissCount => _tulleSwipedDismissCount;
  int get steamSpawnsCount => _steamSpawnsCount;
  int get teaBrideSpawnsCount => _teaBrideSpawnsCount;
  int get teaBrideHitCount => _teaBrideHitCount;
  int get quarterGoldCaughtCount => _quarterGoldCaughtCount;
  int get kidsSnatchCount => _kidsSnatchCount;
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
  AltinGunuMechanicTip? get activeTip => _activeTip;

  List<AltinGunuTargetInstance> get targets => _targets;
  List<AltinGunuKidAgent> get kids => _kids;
  List<AltinGunuFlyingSimit> get simits => _simits;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  MotherSlipperEvent? get activeSlipper => _activeSlipper;
  TulleCurtainEvent? get activeTulle => _activeTulle;
  TeapotSteamEvent? get activeSteam => _activeSteam;
  TeaServingBrideEvent? get activeTeaBride => _activeTeaBride;
  QuarterGoldBonusEvent? get activeQuarterGold => _activeQuarterGold;
  AltinGunuTopNotice? get topNotice => _topNotice;

  bool get isSlipperDazed =>
      _activeSlipper?.phase == SlipperObstaclePhase.dazed;
  bool get isTulleCovered => _activeTulle?.phase == TulleObstaclePhase.covered;
  bool get isSteamActive => _activeSteam?.phase == TeapotSteamPhase.active;
  bool get isTeaBrideCrossing =>
      _activeTeaBride?.phase == TeaBridePhase.crossing;

  /// Aktif engel sayısı (ikisi asla aynı anda başlamaz!).
  int get activeObstacleCount {
    var count = 0;
    if (_activeSlipper != null) count++;
    if (_activeTulle != null) count++;
    if (_activeSteam != null) count++;
    if (_activeTeaBride != null) count++;
    return count;
  }

  /// Tül ekranı kapattığında vardiya süresi ve hedef sabrı yarı hızda akar!
  double get currentTimeFlowFactor => isTulleCovered ? tulleSlowFactor : 1.0;

  /// Çay dağıtan gelin geçerken de hedef sabrı yarı hızda akar!
  double get currentPatienceFlowFactor {
    if (isTulleCovered) return tulleSlowFactor;
    if (isTeaBrideCrossing) return teaBridePatienceSlowFactor;
    return 1.0;
  }

  SimitciPose get simitciPose {
    if (_isCharging && !_isThrowCancelled) return SimitciPose.charge;
    if (_playerThrowPoseTimer > 0) return SimitciPose.throwPose;
    if (_playerSadTimer > 0 || isSlipperDazed) return SimitciPose.sad;
    if (_playerHappyTimer > 0) return SimitciPose.happy;
    return SimitciPose.idle;
  }

  double get currentComboMultiplier =>
      SharedThrowMechanics.comboMultiplier(_combo);

  double get effectiveAimAngle {
    final slipperWobble = _activeSlipper?.aimWobbleRadians ?? 0.0;
    final steamDrift = _activeSteam?.aimDriftRadians ?? 0.0;
    return (_aimAngle + slipperWobble + steamDrift).clamp(
      -pi * 0.89,
      -pi * 0.11,
    );
  }

  double get effectiveChargeValue {
    final slipperDelta = _activeSlipper?.chargeWobbleDelta ?? 0.0;
    final steamDelta = _activeSteam?.chargeDriftDelta ?? 0.0;
    return (_chargeValue + slipperDelta + steamDelta).clamp(0.03, 1.0);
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

  bool get isLockedOnQuarterGold {
    if (!_isCharging || _isThrowCancelled) return false;
    final gold = _activeQuarterGold;
    if (gold == null || gold.caught) return false;
    return (predictedLandingPoint - gold.position).distance <= gold.hitRadius;
  }

  AltinGunuTargetInstance? get lockedTarget {
    if (!_isCharging || _isThrowCancelled || isLockedOnQuarterGold) return null;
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
    progressRepository?.markAltinGunuTipSeen(tip.name);
    notifyListeners();
  }

  Future<void> _loadTipFlags() async {
    for (final tip in AltinGunuMechanicTip.values) {
      if (await progressRepository?.hasSeenAltinGunuTip(tip.name) ?? false) {
        _seenTips.add(tip.name);
      }
    }
  }

  void _maybeShowTip(AltinGunuMechanicTip tip) {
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
      _maybeShowTip(AltinGunuMechanicTip.slipperAndYoungWoman);
    } else if (level.levelNumber == 4) {
      _maybeShowTip(AltinGunuMechanicTip.dancingTeyzes);
    } else if (level.levelNumber == 5) {
      _maybeShowTip(AltinGunuMechanicTip.tulleAndMotherInLaw);
    } else if (level.levelNumber == 6) {
      _maybeShowTip(AltinGunuMechanicTip.steamAndQuarterGold);
    } else if (level.levelNumber == 7) {
      _maybeShowTip(AltinGunuMechanicTip.teaBride);
    } else if (level.levelNumber == 9) {
      _maybeShowTip(AltinGunuMechanicTip.snatcherKids);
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
      _tulleSwipeStartY = null;
      _tulleSwipeBySecondary = false;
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

  /// İkinci parmakla tül perdeyi atışı bozmadan aşağı kaydırma.
  void onSecondaryPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing || _activeTip != null) return;
    if (isTulleCovered) {
      _tulleSwipeStartY = worldPoint.dy;
      _tulleSwipeBySecondary = true;
      _activeTulle!.swipeOffsetY = 0.0;
      notifyListeners();
    }
  }

  void onSecondaryPointerMove(Offset worldPoint) {
    if (_phase != GamePhase.playing ||
        _activeTip != null ||
        !_tulleSwipeBySecondary) {
      return;
    }
    _advanceTulleSwipe(worldPoint);
  }

  void onSecondaryPointerUp() {
    if (!_tulleSwipeBySecondary) return;
    _tulleSwipeStartY = null;
    _tulleSwipeBySecondary = false;
    if (_activeTulle != null) {
      _activeTulle!.swipeOffsetY = 0.0;
    }
    notifyListeners();
  }

  void _advanceTulleSwipe(Offset worldPoint) {
    if (!isTulleCovered || _tulleSwipeStartY == null) return;
    final dy = worldPoint.dy - _tulleSwipeStartY!;
    _activeTulle!.swipeOffsetY = max(0.0, dy);
    if (dy >= tulleDismissSwipePx) {
      _activeTulle = null;
      _tulleSwipeStartY = null;
      _tulleSwipeBySecondary = false;
      _tulleSwipedDismissCount++;
      _lastObstacleEventElapsed = _elapsedTime;
      _tulleCooldown = level.tulleIntervalSeconds;
      _addBanner(
        const Offset(195, 340),
        'Tül kaldırıldı!',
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

    // 1. Tül perde ekranı kapattıysa aşağı kaydırma başlat — ATIŞ SAYILMAZ!
    if (isTulleCovered) {
      _tulleSwipeStartY = worldPoint.dy;
      _tulleSwipeBySecondary = false;
      _activeTulle!.swipeOffsetY = 0.0;
      notifyListeners();
      return;
    }

    // 2. Normal basılı tut-bırak atış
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

    if (isTulleCovered &&
        _tulleSwipeStartY != null &&
        !_tulleSwipeBySecondary) {
      _advanceTulleSwipe(worldPoint);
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
    if (_tulleSwipeStartY != null && !_tulleSwipeBySecondary) {
      _tulleSwipeStartY = null;
      if (_activeTulle != null) {
        _activeTulle!.swipeOffsetY = 0.0;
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
      AltinGunuFlyingSimit(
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
    if (!_tulleSwipeBySecondary) {
      _tulleSwipeStartY = null;
      if (_activeTulle != null) {
        _activeTulle!.swipeOffsetY = 0.0;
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

  AltinGunuTargetInstance? findHitTarget(
    Offset land, {
    double radiusOffset = 0.0,
  }) {
    AltinGunuTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != AltinGunuTargetStatus.waiting) continue;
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
    final timeDt = safeDt * currentTimeFlowFactor;
    final patienceDt = safeDt * currentPatienceFlowFactor;

    _elapsedTime += safeDt;
    _shiftTimeRemaining = max(0.0, _shiftTimeRemaining - timeDt);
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

    // 2. 4 Salon Engeli (ikisi asla aynı anda başlamaz!)
    _updateMotherSlipper(safeDt);
    _updateTulleCurtain(safeDt);
    _updateTeapotSteam(safeDt);
    _updateTeaBride(safeDt);

    // 3. Bonus Çeyrek Altın (+1 Can, Seviye 6+, engellerle çakışmaz!)
    _updateQuarterGold(safeDt);

    // 4. Seviye 9–10'da göbek atan teyzelerle oynayan simit kapan çocuklar
    _updateSnatcherKids(safeDt);

    // 5. Havadaki simitler (çay dağıtan gelin çarpışması + çocukların simit kapması!)
    final landed = <AltinGunuFlyingSimit>[];
    final interceptedSimits = <AltinGunuFlyingSimit>[];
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

    // 6. Hedeflerin animasyon, göbek dansı hareketi ve sabır güncellemesi
    for (var i = _targets.length - 1; i >= 0; i--) {
      final t = _targets[i];
      t.animPhase += safeDt * 5.0;
      if (t.speechTimer > 0) t.speechTimer = max(0.0, t.speechTimer - safeDt);

      if (t.status == AltinGunuTargetStatus.waiting) {
        if (t.kind == AltinGunuTargetKind.dancingTeyze) {
          t.dancePhase += safeDt * 3.8;
          var nx = t.position.dx + t.moveDirX * t.moveSpeed * safeDt;
          if (nx < AltinGunuLayout.danceMinX) {
            nx = AltinGunuLayout.danceMinX;
            t.moveDirX = 1.0;
          } else if (nx > AltinGunuLayout.danceMaxX) {
            nx = AltinGunuLayout.danceMaxX;
            t.moveDirX = -1.0;
          }
          final swayY = sin(t.dancePhase * 1.6) * 4.5;
          t.position = Offset(nx, t.basePosition.dy + swayY);
        }

        t.patienceLeft -= patienceDt * SharedThrowMechanics.globalTempoEase;
        if (t.patienceLeft <= 0) {
          t.patienceLeft = 0;
          t.status = AltinGunuTargetStatus.left;
          t.stateTimer = 0.9;
          audioPlayer?.playMiss();
          _speakForTarget(t, AltinGunuVoiceMood.miss);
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

    // 7. Yeni simit bekleyen hedef çıkar (tahta boşsa hemen çıkar!)
    _spawnCooldown -= timeDt;
    if ((_spawnCooldown <= 0 || activeWaitingCount == 0) &&
        activeWaitingCount < level.maxConcurrentTargets) {
      _spawnNextTarget();
      _spawnCooldown = level.spawnIntervalSeconds;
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
      _targets.where((t) => t.status == AltinGunuTargetStatus.waiting).length;

  AltinGunuHudSnapshot _buildHudSnapshot() {
    return AltinGunuHudSnapshot(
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
      isSlipperDazed: isSlipperDazed,
      isTulleCovered: isTulleCovered,
      isSteamActive: isSteamActive,
      isTeaBrideCrossing: isTeaBrideCrossing,
      hasQuarterGold: _activeQuarterGold != null && !_activeQuarterGold!.caught,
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
