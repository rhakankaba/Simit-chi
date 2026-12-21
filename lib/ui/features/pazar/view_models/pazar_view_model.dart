import 'dart:math';

import '../../../core/life_feedback_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../data/pazar_level_catalog.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/pazar_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/pazar_models.dart';
import '../../game/view_models/game_view_model.dart';

part 'pazar_events_controller.dart';

/// "Simit-chi" — 3. Ana Bölüm: Semt Pazarı ViewModel'i.
/// Ortak `SharedThrowMechanics` ve `SimitTrayController` kurallarını kullanır.
class PazarViewModel extends ChangeNotifier {
  PazarViewModel({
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
    hudNotifier = ValueNotifier<PazarHudSnapshot>(_buildHudSnapshot());
  }

  static const int maxConcurrentObstacles = 2;
  static const int streetKidShooBonus = 40;
  static const int catFeedBonus = 100;
  static const double zabitaPatienceSlowFactor = 0.5;

  final PazarLevelDefinition level;
  final ProgressRepository? progressRepository;
  final PazarAudioPlayer? audioPlayer;
  final CosmeticLoadout cosmetics;
  final Random _rng;
  final bool enableHaptics;

  late final ValueNotifier<PazarHudSnapshot> hudNotifier;
  final SimitTrayController _tray = SimitTrayController();

  GamePhase _phase = GamePhase.ready;
  int _score = 0;
  int _lives = SharedThrowMechanics.maxLives;
  final LifeLossTracker lifeLossTracker = LifeLossTracker();
  int _combo = 0;
  int _bestCombo = 0;
  bool _comboLifeBonusGranted = false;
  int _servedCount = 0;
  int _vendorsServedCount = 0;
  int _missedCount = 0;
  int _earnedStars = 0;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedServedToTotal = 0;
  int _zabitaHitsCount = 0;
  int _streetKidsShooedCount = 0;
  int _streetKidStealsCount = 0;
  int _catsFedCount = 0;
  int _throwsCount = 0;

  double _shiftTimeRemaining = 0.0;
  double _elapsedTime = 0.0;
  double _spawnCooldown = 0.0;
  double _zabitaCooldown = 0.0;
  double _streetKidCooldown = 0.0;
  double _windCooldown = 0.0;
  double _vendorShoutCooldown = 0.0;
  bool _catScheduledThisShift = false;
  bool _catSpawnedThisShift = false;
  double _catTriggerElapsed = 0.0;
  int _nextCustomerId = 1;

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

  int? _activeVendorStallId;
  String _vendorBubbleText = '';
  double _vendorBubbleTimer = 0.0;
  String? _lastTeyzeThanksAsset;
  String? _lastVendorThanksAsset;
  String? _lastMissAsset;
  String? _lastVendorShoutAsset;

  final List<PazarCustomerInstance> _customers = [];
  final List<PazarFlyingSimit> _simits = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];

  ZabitaEvent? _activeZabita;
  StreetKidEvent? _activeStreetKid;
  PazarWindEvent? _activeWind;
  PazarMarketCartEvent? _activeCart;
  double _cartCooldown = 10.5;
  PazarCatEvent? _activeCat;
  PazarTopNotice? _topNotice;

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get vendorsServedCount => _vendorsServedCount;
  int get missedCount => _missedCount;
  int get earnedStars => _earnedStars;
  bool get rewardedReviveUsed => _rewardedReviveUsed;
  bool get canUseRewardedRevive =>
      _phase == GamePhase.lost && !_rewardedReviveUsed;
  int get zabitaHitsCount => _zabitaHitsCount;
  int get streetKidsShooedCount => _streetKidsShooedCount;
  int get streetKidStealsCount => _streetKidStealsCount;
  int get catsFedCount => _catsFedCount;
  int get throwsCount => _throwsCount;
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

  int? get activeVendorStallId => _activeVendorStallId;
  String get vendorBubbleText => _vendorBubbleText;
  double get vendorBubbleTimer => _vendorBubbleTimer;

  List<PazarCustomerInstance> get customers => _customers;
  List<PazarFlyingSimit> get simits => _simits;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  ZabitaEvent? get activeZabita => _activeZabita;
  StreetKidEvent? get activeStreetKid => _activeStreetKid;
  PazarWindEvent? get activeWind => _activeWind;
  PazarMarketCartEvent? get activeCart => _activeCart;
  bool get isCartDazed => _activeCart?.phase == PazarCartPhase.dazed;
  PazarCatEvent? get activeCat => _activeCat;
  PazarTopNotice? get topNotice => _topNotice;

  bool get isZabitaActive => _activeZabita != null;
  bool get isZabitaPassing => _activeZabita?.phase == ZabitaPhase.passing;
  bool get isWindWarning => _activeWind?.phase == PazarWindPhase.warning;
  bool get isWindActive => _activeWind?.phase == PazarWindPhase.active;
  int get windDirection => _activeWind?.direction ?? 0;

  /// Şu anda sahnede aktif olan toplam engel sayısı (Zabıta, Sokak Çocuğu, Şiddetli Rüzgar).
  /// Kural gereği hiçbir zaman `maxConcurrentObstacles` (2) değerini aşmaz.
  int get activeObstacleCount {
    var count = 0;
    if (_activeZabita != null) count++;
    if (_activeStreetKid != null) count++;
    if (_activeWind != null) count++;
    if (_activeCart != null) count++;
    return count;
  }

  /// Teyzelerin güncel sabır azalma çarpanı (Zabıta aktifken yarı hız!).
  double get currentPatienceDecayFactor =>
      isZabitaActive ? zabitaPatienceSlowFactor : 1.0;

  /// Aktif rüzgarın yatay sürükleme değeri (px).
  double get currentWindDriftX => _activeWind?.signedDrift ?? 0.0;

  double get currentComboMultiplier =>
      SharedThrowMechanics.comboMultiplier(_combo);

  SimitciPose get simitciPose {
    if (_isCharging && !_isThrowCancelled) return SimitciPose.charge;
    if (_playerThrowPoseTimer > 0) return SimitciPose.throwPose;
    if (_playerSadTimer > 0) return SimitciPose.sad;
    if (_playerHappyTimer > 0) return SimitciPose.happy;
    return SimitciPose.idle;
  }

  double get effectiveAimAngle =>
      (_aimAngle + (_activeCart?.aimWobbleRadians ?? 0.0)).clamp(
        -pi * 0.86,
        -pi * 0.14,
      );

  double get effectiveChargeValue =>
      (_chargeValue + (_activeCart?.chargeWobbleDelta ?? 0.0)).clamp(
        0.02,
        1.0,
      );

  double get currentThrowDistance =>
      SharedThrowMechanics.throwDistanceForCharge(effectiveChargeValue);

  /// Rüzgar kayması uygulanmadan saf nişan noktası.
  Offset get rawAimPoint {
    final dist = currentThrowDistance;
    return Offset(
      SharedThrowMechanics.playerPos.dx + cos(effectiveAimAngle) * dist,
      SharedThrowMechanics.playerPos.dy + sin(effectiveAimAngle) * dist,
    );
  }

  /// Rüzgar kayması dâhil tahminî düşüş noktası (nişan halkası kaymayı gösterir!).
  Offset get predictedLandingPoint {
    final raw = rawAimPoint;
    final drift = currentWindDriftX * effectiveChargeValue.clamp(0.25, 1.0);
    return Offset(raw.dx + drift, raw.dy);
  }

  PazarCustomerInstance? get lockedCustomer {
    if (!_isCharging || _isThrowCancelled) return null;
    if (isLockedOnCat) return null;
    return findHitCustomer(predictedLandingPoint);
  }

  bool get isLockedOnCat {
    if (!_isCharging || _isThrowCancelled) return false;
    final cat = _activeCat;
    if (cat == null || !cat.canReceiveSimit) return false;
    return (predictedLandingPoint - cat.position).distance <= cat.hitRadius;
  }

  int get activeWaitingCount =>
      _customers.where((c) => c.status == PazarCustomerStatus.waiting).length;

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
    audioPlayer?.startMarketAmbience();
    _triggerVendorShout();
    notifyListeners();
  }

  void restartLevel() {
    lifeLossTracker.reset();
    _resetInternal(startPlaying: true);
    audioPlayer?.startMarketAmbience();
    _triggerVendorShout();
    notifyListeners();
  }

  void pauseGame() {
    if (_phase == GamePhase.playing) {
      _phase = GamePhase.paused;
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      audioPlayer?.stopMarketAmbience();
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_phase == GamePhase.paused) {
      _phase = GamePhase.playing;
      audioPlayer?.startMarketAmbience();
      notifyListeners();
    }
  }

  /// Birinci parmak güç doldururken ikinci parmakla sokak çocuğunu
  /// atışı iptal etmeden veya nişanı değiştirmeden kovmayı sağlar.
  bool onSecondaryPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing) return false;
    return _tryHandleObstacleTap(worldPoint);
  }

  bool _tryHandleObstacleTap(Offset worldPoint) {
    // 1. ÖNCE Sokak Çocuğu kovma dokunuşu — ATIŞ SAYILMAZ!
    final kid = _activeStreetKid;
    if (kid != null &&
        kid.phase == StreetKidPhase.approaching &&
        (worldPoint - kid.position).distance <= 44.0) {
      kid.phase = StreetKidPhase.shooed;
      kid.exitTimer = 0.72;
      _streetKidsShooedCount++;
      _score += streetKidShooBonus;
      audioPlayer?.playStreetKidShoo();
      _spawnBurst(kid.position, 10, golden: true);
      _addBanner(
        Offset(kid.position.dx, kid.position.dy - 28),
        'Afacan kovuldu! +$streetKidShooBonus',
        const Color(0xFF86EFAC),
        1.0,
      );
      if (enableHaptics) {
        HapticFeedback.lightImpact();
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  void onPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing) return;
    if (_tryHandleObstacleTap(worldPoint)) return;

    // 2. Normal basılı tut-bırak simit atışı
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
    if (_phase != GamePhase.playing || !_isCharging) return;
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

    final rawTarget = rawAimPoint;
    final windDrift = currentWindDriftX * _chargeValue.clamp(0.25, 1.0);
    final spinSign = _rng.nextBool() ? 1.0 : -1.0;

    _throwsCount++;
    _simits.add(
      PazarFlyingSimit(
        start: Offset(
          SharedThrowMechanics.playerPos.dx,
          SharedThrowMechanics.playerPos.dy - 14,
        ),
        target: rawTarget,
        duration: SharedThrowMechanics.flightDurationForCharge(_chargeValue),
        peakZ: SharedThrowMechanics.peakHeightForCharge(_chargeValue),
        rotationSpeed: spinSign * (10.0 + _chargeValue * 6.0),
        windDriftX: windDrift,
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
    if (_isCharging) {
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _chargeDir = 1;
      notifyListeners();
    }
  }

  /// İniş noktasına en yakın bekleyen teyzeyi bulur.
  PazarCustomerInstance? findHitCustomer(
    Offset land, {
    double radiusOffset = 0.0,
  }) {
    PazarCustomerInstance? best;
    var bestDist = double.infinity;
    for (final c in _customers) {
      if (c.status != PazarCustomerStatus.waiting) continue;
      final d = (land - c.position).distance;
      if (d <=
              c.hitRadius * SharedThrowMechanics.globalHitRadiusMultiplier +
                  radiusOffset &&
          d < bestDist) {
        bestDist = d;
        best = c;
      }
    }
    return best;
  }

  void tick(double dt) {
    if (_phase != GamePhase.playing) return;
    final safeDt = dt.clamp(0.0, 0.05);
    lifeLossTracker.tick(safeDt);
    _elapsedTime += safeDt;

    // 0. Tepsi stoğu, poz sayaçları ve bildirimler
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
    if (_vendorBubbleTimer > 0) {
      _vendorBubbleTimer = max(0.0, _vendorBubbleTimer - safeDt);
      if (_vendorBubbleTimer <= 0) {
        _activeVendorStallId = null;
        _vendorBubbleText = '';
      }
    }
    if (_topNotice != null) {
      _topNotice!.remaining -= safeDt;
      if (_topNotice!.remaining <= 0) _topNotice = null;
    }

    // Periyodik satıcı bağırışları
    _vendorShoutCooldown -= safeDt;
    if (_vendorShoutCooldown <= 0) {
      _triggerVendorShout();
    }

    // 1. Vardiya süresi
    _shiftTimeRemaining = max(0.0, _shiftTimeRemaining - safeDt);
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

    // 3. Havadaki simitler (Zabıta çarpışma kontrolü dâhil!)
    for (var i = _simits.length - 1; i >= 0; i--) {
      final simit = _simits[i];
      simit.progress += safeDt / simit.duration;
      simit.rotation += simit.rotationSpeed * safeDt;

      // Zabıta yoldan geçerken simit zabıtaya gelirse 1 can gider!
      final zabita = _activeZabita;
      if (zabita != null &&
          zabita.phase == ZabitaPhase.passing &&
          !zabita.hitTriggered &&
          simit.progress >= 0.18 &&
          (simit.groundPosition - zabita.position).distance <=
              zabita.hitRadius) {
        zabita.hitTriggered = true;
        _zabitaHitsCount++;
        _simits.removeAt(i);
        _spawnBurst(zabita.position, 14, golden: false);
        audioPlayer?.playZabitaWhistle();
        _loseLife(
          Offset(zabita.position.dx, zabita.position.dy - 26),
          'Zabıtaya çarptı! -1 ♥',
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

    // 4. Engeller (Zabıta & Rüzgar asla çakışmaz; toplam en fazla 2 engel!)
    _updateZabita(safeDt);
    _updateStreetKid(safeDt);
    _updateWind(safeDt);
    _updateMarketCart(safeDt);
    // 4b. Zor ve son bölümlerde uğrayan dost +1 hak kedisi (engel sayılmaz!)
    _updateBonusCat(safeDt);

    // 5. Müşteri teyzeler (Zabıta aktifken sabırları yarı hızda azalır!)
    final patienceFactor = currentPatienceDecayFactor;
    for (var i = _customers.length - 1; i >= 0; i--) {
      final c = _customers[i];
      c.bobPhase +=
          safeDt * (c.kind == PazarCustomerKind.roadWalker ? 8.0 : 3.2);
      if (c.speechTimer > 0) c.speechTimer = max(0.0, c.speechTimer - safeDt);

      switch (c.status) {
        case PazarCustomerStatus.waiting:
          if (c.kind == PazarCustomerKind.roadWalker) {
            // Zabıta geçerken yolcular kenarda biraz yavaşlar
            final walkFactor = isZabitaPassing ? 0.55 : 1.0;
            c.position = Offset(
              c.position.dx,
              c.position.dy + c.walkDirY * c.walkSpeed * walkFactor * safeDt,
            );
            final walkedOff = c.walkDirY > 0
                ? c.position.dy > 548.0
                : c.position.dy < 148.0;
            if (walkedOff) {
              c.status = PazarCustomerStatus.left;
              c.stateTimer = 0.55;
              final missLine = _pickMissLine();
              audioPlayer?.playMissReaction(missLine.assetPath);
              _loseLife(
                Offset(c.position.dx, c.position.dy.clamp(170.0, 520.0)),
                '${missLine.text} -1 ♥',
              );
              if (_phase != GamePhase.playing) return;
              continue;
            }
          }

          c.patienceLeft -=
            safeDt * patienceFactor * SharedThrowMechanics.globalTempoEase;
          if (c.patienceLeft <= 0) {
            c.patienceLeft = 0;
            c.status = PazarCustomerStatus.left;
            c.stateTimer = 0.7;
            final missLine = _pickMissLine();
            audioPlayer?.playMissReaction(missLine.assetPath);
            _loseLife(
              Offset(c.position.dx, c.position.dy - 20),
              '${missLine.text} -1 ♥',
            );
            if (_phase != GamePhase.playing) return;
          }
        case PazarCustomerStatus.served:
        case PazarCustomerStatus.left:
          c.stateTimer -= safeDt;
          if (c.stateTimer <= 0) {
            _customers.removeAt(i);
          }
      }
    }

    // 6. Yeni müşteri teyzeler
    _spawnCooldown -= safeDt;
    final active = activeWaitingCount;
    if (active < level.maxConcurrentCustomers &&
        (_spawnCooldown <= 0 || active == 0)) {
      _spawnNextCustomer();
      _spawnCooldown = active == 0 ? 0.85 : level.spawnIntervalSeconds;
    }

    // 7. Parçacıklar ve uçan yazılar
    for (var i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.position = Offset(
        p.position.dx + p.velocity.dx * safeDt,
        p.position.dy + p.velocity.dy * safeDt,
      );
      p.velocity = Offset(p.velocity.dx, p.velocity.dy + 115 * safeDt);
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

  PazarHudSnapshot _buildHudSnapshot() {
    return PazarHudSnapshot(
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
      isZabitaActive: isZabitaActive,
      isWindWarning: isWindWarning,
      isWindActive: isWindActive,
      windDirection: windDirection,
      hasStreetKid: _activeStreetKid != null,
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
    audioPlayer?.stopMarketAmbience();
    hudNotifier.dispose();
    super.dispose();
  }
}
