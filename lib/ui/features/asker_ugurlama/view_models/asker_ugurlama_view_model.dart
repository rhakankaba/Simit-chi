import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/life_feedback_widgets.dart';
import 'package:flutter/services.dart';

import '../../../../data/asker_ugurlama_level_catalog.dart';
import '../../../../data/asker_ugurlama_voice_lines.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/asker_ugurlama_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/asker_ugurlama_models.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/game_entities.dart';
import '../../game/view_models/game_view_model.dart';

part 'asker_ugurlama_events_controller.dart';

/// "Asker Uğurlaması" (10. ve Son Ana Bölüm) Otogar oynanış durumu, hedefleri
/// (kırmızı tüllü asker, anne-baba, akrabalar, halay çeken arkadaşlar, bagaja
/// bavul taşıyan muavin, davulcu, zurnacı), 4 engel (meşale dumanı, ay-yıldızlı
/// tül, asker konvoyu, kına tepsisi taşıyan yenge) ve bonus enişteden harçlık (+1 can).
class AskerUgurlamaViewModel extends ChangeNotifier {
  AskerUgurlamaViewModel({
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
    hudNotifier = ValueNotifier<AskerUgurlamaHudSnapshot>(_buildHudSnapshot());
    if (enableMechanicTips) {
      _loadTipFlags();
    }
  }

  static const double minObstacleGapSeconds = 3.0;
  static const double tulleSlowFactor = 0.5;
  static const double yengePatienceSlowFactor = 0.5;
  static const double tulleDismissSwipePx = 52.0;
  static const double perTargetSpeechCooldownSeconds = 2.3;

  final AskerUgurlamaLevelDefinition level;
  final ProgressRepository? progressRepository;
  final AskerUgurlamaAudioPlayer? audioPlayer;
  final CosmeticLoadout cosmetics;
  final bool enableHaptics;
  final bool enableMechanicTips;
  final Random _rng;

  late final ValueNotifier<AskerUgurlamaHudSnapshot> hudNotifier;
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
  int _flareSpawnsCount = 0;
  int _tulleSpawnsCount = 0;
  int _tulleSwipedDismissCount = 0;
  int _convoySpawnsCount = 0;
  int _yengeSpawnsCount = 0;
  int _yengeHitCount = 0;
  int _harclikCaughtCount = 0;
  int _throwsCount = 0;
  int _earnedStars = 0;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedServedToTotal = 0;

  double _shiftTimeRemaining = 45.0;
  double _elapsedTime = 0.0;
  double _spawnCooldown = 1.2;
  double _flareCooldown = 0.0;
  double _tulleCooldown = 0.0;
  double _convoyCooldown = 0.0;
  double _yengeCooldown = 0.0;
  double _harclikCooldown = 0.0;
  int _plannedHarclikSpawns = 0;
  int _harclikSpawnedCount = 0;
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

  // Ay-yıldızlı tül aşağı kaydırma takibi (atış sayılmaz!)
  double? _tulleSwipeStartY;
  bool _tulleSwipeBySecondary = false;

  double _playerThrowPoseTimer = 0.0;
  double _playerHappyTimer = 0.0;
  double _playerSadTimer = 0.0;

  final OtogarPassingBus _bus = OtogarPassingBus();
  final List<AskerTargetInstance> _targets = [];
  final List<AskerFlyingSimit> _simits = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];

  FlareSmokeEvent? _activeFlare;
  CrescentTulleEvent? _activeTulle;
  ConvoyShakeEvent? _activeConvoy;
  HennaTrayYengeEvent? _activeYenge;
  UncleHarclikBonusEvent? _activeHarclik;
  AskerTopNotice? _topNotice;

  AskerMechanicTip? _activeTip;
  final Set<String> _seenTips = {};

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get missedCount => _missedCount;
  int get flareSpawnsCount => _flareSpawnsCount;
  int get tulleSpawnsCount => _tulleSpawnsCount;
  int get tulleSwipedDismissCount => _tulleSwipedDismissCount;
  int get convoySpawnsCount => _convoySpawnsCount;
  int get yengeSpawnsCount => _yengeSpawnsCount;
  int get yengeHitCount => _yengeHitCount;
  int get harclikCaughtCount => _harclikCaughtCount;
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
  AskerMechanicTip? get activeTip => _activeTip;

  OtogarPassingBus get bus => _bus;
  List<AskerTargetInstance> get targets => _targets;
  List<AskerFlyingSimit> get simits => _simits;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  FlareSmokeEvent? get activeFlare => _activeFlare;
  CrescentTulleEvent? get activeTulle => _activeTulle;
  ConvoyShakeEvent? get activeConvoy => _activeConvoy;
  HennaTrayYengeEvent? get activeYenge => _activeYenge;
  UncleHarclikBonusEvent? get activeHarclik => _activeHarclik;
  AskerTopNotice? get topNotice => _topNotice;

  bool get isFlareActive => _activeFlare?.phase == FlareSmokePhase.active;
  bool get isTulleCovered => _activeTulle?.phase == CrescentTullePhase.covered;
  bool get isConvoyShaking => _activeConvoy?.phase == ConvoyShakePhase.shaking;
  bool get isYengeCrossing => _activeYenge?.phase == HennaYengePhase.crossing;

  int get activeObstacleCount {
    var count = 0;
    if (_activeFlare != null) count++;
    if (_activeTulle != null) count++;
    if (_activeConvoy != null) count++;
    if (_activeYenge != null) count++;
    return count;
  }

  double get currentTimeFlowFactor => isTulleCovered ? tulleSlowFactor : 1.0;

  double get currentPatienceFlowFactor {
    if (isTulleCovered) return tulleSlowFactor;
    if (isYengeCrossing) return yengePatienceSlowFactor;
    return 1.0;
  }

  SimitciPose get simitciPose {
    if (_isCharging && !_isThrowCancelled) return SimitciPose.charge;
    if (_playerThrowPoseTimer > 0) return SimitciPose.throwPose;
    if (_playerSadTimer > 0 || isConvoyShaking) return SimitciPose.sad;
    if (_playerHappyTimer > 0) return SimitciPose.happy;
    return SimitciPose.idle;
  }

  double get currentComboMultiplier =>
      SharedThrowMechanics.comboMultiplier(_combo);

  double get effectiveAimAngle {
    final convoyWobble = _activeConvoy?.aimWobbleRadians ?? 0.0;
    final flareDrift = _activeFlare?.aimDriftRadians ?? 0.0;
    return (_aimAngle + convoyWobble + flareDrift).clamp(
      -pi * 0.89,
      -pi * 0.11,
    );
  }

  double get effectiveChargeValue {
    final convoyDelta = _activeConvoy?.chargeWobbleDelta ?? 0.0;
    final flareDelta = _activeFlare?.chargeDriftDelta ?? 0.0;
    return (_chargeValue + convoyDelta + flareDelta).clamp(0.03, 1.0);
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

  bool get isLockedOnHarclik {
    if (!_isCharging || _isThrowCancelled) return false;
    final h = _activeHarclik;
    if (h == null || h.caught) return false;
    return (predictedLandingPoint - h.position).distance <= h.hitRadius;
  }

  AskerTargetInstance? get lockedTarget {
    if (!_isCharging || _isThrowCancelled || isLockedOnHarclik) return null;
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
    progressRepository?.markAskerUgurlamaTipSeen(tip.name);
    notifyListeners();
  }

  Future<void> _loadTipFlags() async {
    for (final tip in AskerMechanicTip.values) {
      if (await progressRepository?.hasSeenAskerUgurlamaTip(tip.name) ??
          false) {
        _seenTips.add(tip.name);
      }
    }
  }

  void _maybeShowTip(AskerMechanicTip tip) {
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
      _maybeShowTip(AskerMechanicTip.davulcuAndFriends);
    } else if (level.levelNumber == 3) {
      _maybeShowTip(AskerMechanicTip.flareAndMuavin);
    } else if (level.levelNumber == 4) {
      _maybeShowTip(AskerMechanicTip.halayAndZurnaci);
    } else if (level.levelNumber == 5) {
      _maybeShowTip(AskerMechanicTip.tulleTossAndHarclik);
    } else if (level.levelNumber == 6) {
      _maybeShowTip(AskerMechanicTip.convoyShake);
    } else if (level.levelNumber == 7) {
      _maybeShowTip(AskerMechanicTip.hennaYenge);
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

    if (isTulleCovered) {
      _tulleSwipeStartY = worldPoint.dy;
      _tulleSwipeBySecondary = false;
      _activeTulle!.swipeOffsetY = 0.0;
      notifyListeners();
      return;
    }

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
      AskerFlyingSimit(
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

  AskerTargetInstance? findHitTarget(Offset land, {double radiusOffset = 0.0}) {
    AskerTargetInstance? best;
    var bestDist = double.infinity;
    for (final t in _targets) {
      if (t.status != AskerTargetStatus.waiting) continue;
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

    // 1. Güç doldurma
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

    // 2. Peronda sabit bekleyen yolcu otobüsü (dörtlü sinyali)
    _updatePassingBus(safeDt);

    // 3. 4 Otogar Engeli (çakışmasız, adil rastgele seçim!)
    _updateActiveObstacles(safeDt);
    _maybeTriggerNextObstacle();

    // 4. Bonus Enişteden Harçlık (+1 Can, Sv 5+, engellerle çakışmaz!)
    _updateHarclikBonus(safeDt);

    // 5. Havadaki simitler (Kına tepsili yenge çarpma kontrolü dâhil!)
    final landed = <AskerFlyingSimit>[];
    final interceptedSimits = <AskerFlyingSimit>[];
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

    // 6. Hedef hareketleri (halay, omuzda asker havaya atma, muavin bavul taşıma) ve sabır
    for (var i = _targets.length - 1; i >= 0; i--) {
      final t = _targets[i];
      t.animPhase += safeDt * 6.0;
      if (t.speechTimer > 0) t.speechTimer = max(0.0, t.speechTimer - safeDt);

      if (t.status == AskerTargetStatus.waiting) {
        _updateTargetMovement(t, safeDt);
        t.patienceLeft -= patienceDt * SharedThrowMechanics.globalTempoEase;
        if (t.patienceLeft <= 0) {
          t.patienceLeft = 0;
          t.status = AskerTargetStatus.left;
          t.stateTimer = 0.85;
          audioPlayer?.playMiss();
          _speakForTarget(t, AskerVoiceMood.miss);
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

    // 7. Yeni hedef çıkar (tahta boşsa hemen çıkar!)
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
      _targets.where((t) => t.status == AskerTargetStatus.waiting).length;

  AskerUgurlamaHudSnapshot _buildHudSnapshot() {
    return AskerUgurlamaHudSnapshot(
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
      isFlareActive: isFlareActive,
      isTulleCovered: isTulleCovered,
      isConvoyShaking: isConvoyShaking,
      isYengeCrossing: isYengeCrossing,
      hasHarclikBonus: _activeHarclik != null && !_activeHarclik!.caught,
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
