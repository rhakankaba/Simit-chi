import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/sfx_audio_service.dart';
import '../../../../data/services/voice_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/level_definition.dart';
import '../../../../domain/models/seat_slot.dart';
import '../../../../domain/models/uncle_archetype.dart';
import '../../../core/life_feedback_widgets.dart';

part 'game_simit_resolution.dart';
part 'game_events_controller.dart';

/// Oyun ekranının anlık yaşam döngüsü durumu.
enum GamePhase { ready, playing, paused, won, lost }

/// Üst HUD ve katmanların yalnızca gerçek bir değer değiştiğinde yenilenmesi için
/// kullanılan değişmez durum anlık görüntüsü (60fps gereksiz widget rebuild'lerini önler).
class HudSnapshot {
  const HudSnapshot({
    required this.phase,
    required this.score,
    required this.lives,
    required this.combo,
    required this.displaySeconds,
    required this.endlessWave,
    required this.aimAssist,
    required this.soundEnabled,
    required this.showTutorial,
    required this.earnedStars,
    required this.servedCount,
    required this.missedCount,
    required this.expiredTeaCount,
    required this.bestCombo,
    required this.levelNumber,
    required this.canUseRewardedRevive,
  });

  final GamePhase phase;
  final int score;
  final int lives;
  final int combo;
  final int displaySeconds;
  final int endlessWave;
  final bool aimAssist;
  final bool soundEnabled;
  final bool showTutorial;
  final int earnedStars;
  final int servedCount;
  final int missedCount;
  final int expiredTeaCount;
  final int bestCombo;
  final int levelNumber;
  final bool canUseRewardedRevive;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is HudSnapshot &&
        other.phase == phase &&
        other.score == score &&
        other.lives == lives &&
        other.combo == combo &&
        other.displaySeconds == displaySeconds &&
        other.endlessWave == endlessWave &&
        other.aimAssist == aimAssist &&
        other.soundEnabled == soundEnabled &&
        other.showTutorial == showTutorial &&
        other.earnedStars == earnedStars &&
        other.servedCount == servedCount &&
        other.missedCount == missedCount &&
        other.expiredTeaCount == expiredTeaCount &&
        other.bestCombo == bestCombo &&
        other.levelNumber == levelNumber &&
        other.canUseRewardedRevive == canUseRewardedRevive;
  }

  @override
  int get hashCode => Object.hash(
    phase,
    score,
    lives,
    combo,
    displaySeconds,
    endlessWave,
    aimAssist,
    soundEnabled,
    showTutorial,
    earnedStars,
    servedCount,
    missedCount,
    expiredTeaCount,
    bestCombo,
    levelNumber,
    canUseRewardedRevive,
  );
}

/// Bölüm içinde rastgele zamanda tetiklenen tek bir pervane esintisi planı.
class ScheduledFanGust {
  ScheduledFanGust({
    required this.triggerAtElapsed,
    required this.direction,
    this.triggered = false,
  });

  /// Vardiyanın kaçıncı saniyesinde başlayacağı.
  final double triggerAtElapsed;

  /// Esinti yönü: -1 (sola savurur) veya +1 (sağa savurur).
  final int direction;

  bool triggered;
}

/// Kıraathane Engeli 1 (Sv 3+): Masadan fırlayan okey taşı kafaya çarpar,
/// 3 saniye boyunca nişangâh ve güç çubuğu sarsılır (can kaybı YOK!).
enum OkeyTilePhase { warning, dazed }

class OkeyTileBonkEvent {
  OkeyTileBonkEvent({
    required this.startPos,
    this.warningRemaining = 1.0,
    this.dazeRemaining = 3.0,
    this.phase = OkeyTilePhase.warning,
  });

  final Offset startPos;
  double warningRemaining;
  double dazeRemaining;
  OkeyTilePhase phase;
  double wobblePhase = 0.0;

  double get approachProgress => (1.0 - warningRemaining).clamp(0.0, 1.0);

  double get aimWobbleRadians =>
      phase == OkeyTilePhase.dazed ? sin(wobblePhase * 7.8) * 0.34 : 0.0;

  double get chargeWobbleDelta =>
      phase == OkeyTilePhase.dazed ? sin(wobblePhase * 10.5) * 0.14 : 0.0;
}

/// Kıraathane Engeli 2 (Sv 5+): "101 hesabı ödeyecek bu amcaya dikkat!"
/// 1,5 sn ön uyarıdan sonra koridordan geçer; simit çarparsa -1 Can gider!
enum BillUnclePhase { warning, crossing }

class BillPayingUncleEvent {
  BillPayingUncleEvent({
    required this.fromLeft,
    this.warningRemaining = 1.5,
    this.phase = BillUnclePhase.warning,
    this.speed = 86.0,
    this.hitRadius = 30.0,
    this.wasHit = false,
  }) : position = Offset(fromLeft ? -26.0 : 416.0, 356.0);

  final bool fromLeft;
  double warningRemaining;
  BillUnclePhase phase;
  Offset position;
  final double speed;
  final double hitRadius;
  bool wasHit;
  double walkPhase = 0.0;

  bool get isOffScreen =>
      phase == BillUnclePhase.crossing &&
      (fromLeft ? position.dx > 420.0 : position.dx < -30.0);
}

/// Kıraathane simit fırlatma oyununun tüm 60fps simülasyonunu yöneten ViewModel.
class GameViewModel extends ChangeNotifier {
  GameViewModel({
    required this.level,
    this._progressRepository,
    this._voicePlayer,
    this._sfxPlayer,
    this._cosmetics = CosmeticLoadout.defaultLoadout,
    bool initialAimAssist = true,
    bool initialSoundEnabled = true,
    bool initialShowTutorial = false,
    Random? random,
    this.enableHaptics = true,
  }) : _aimAssist = initialAimAssist,
       _soundEnabled = initialSoundEnabled,
       _showTutorial = initialShowTutorial && level.levelNumber == 1,
       _rng = random ?? Random() {
    _voicePlayer?.enabled = _soundEnabled;
    _sfxPlayer?.enabled = _soundEnabled;
    _resetInternal(startPlaying: false);
    hudNotifier = ValueNotifier<HudSnapshot>(_buildHudSnapshot());
  }

  /// Üst bar ve menü katmanlarını yalnızca değer değişince yenileyen bildirici.
  late final ValueNotifier<HudSnapshot> hudNotifier;

  HudSnapshot _buildHudSnapshot() {
    return HudSnapshot(
      phase: _phase,
      score: _score,
      lives: _lives,
      combo: _combo,
      displaySeconds: level.isEndless
          ? _endlessElapsed.floor()
          : _shiftTimeRemaining.ceil(),
      endlessWave: endlessWave,
      aimAssist: _aimAssist,
      soundEnabled: _soundEnabled,
      showTutorial: showTutorial,
      earnedStars: _earnedStars,
      servedCount: _servedCount,
      missedCount: _missedCount,
      expiredTeaCount: _expiredTeaCount,
      bestCombo: _bestCombo,
      levelNumber: level.levelNumber,
      canUseRewardedRevive: canUseRewardedRevive,
    );
  }

  @override
  void notifyListeners() {
    hudNotifier.value = _buildHudSnapshot();
    super.notifyListeners();
  }

  @override
  void dispose() {
    _sfxPlayer?.stopAmbience();
    _voicePlayer?.stopAll();
    hudNotifier.dispose();
    super.dispose();
  }

  // Sabit mantıksal mobil dünya boyutları (9:16 dikey).
  static const double worldWidth = 390.0;
  static const double worldHeight = 690.0;
  static const Offset playerPos = Offset(195.0, 626.0);
  static const double minThrowDistance = 95.0;
  static const double maxThrowDistance = 485.0;
  static const double chargeDurationSeconds = 1.35;
  static const int maxLives = 3;
  static const int maxLivesWithBonus = 5;
  static const int simitsForBonusTea = 2;
  static const int gustsPerLevel = 2;
  static const double gustWarningSeconds = 1.5;
  static const double gustDurationSeconds = 4.2;
  static const double gustPushSpeedPerSecond = 110.0;
  static const int maxTraySimits = 6;
  static const double simitRefillIntervalSeconds = 1.1;
  static const double throwCooldownSeconds = 0.28;
  static const double cancelDragBelowPlayerOffset = 14.0;
  static const int cayciBasePoints = 150; // Hareketli çaycı 2x = 300 baz puan!
  static const Offset cayOcagiPoint = Offset(66.0, 140.0);
  static const Offset playerTeaDropPoint = Offset(228.0, 594.0);

  final LevelDefinition level;
  final ProgressRepository? _progressRepository;
  final UncleVoicePlayer? _voicePlayer;
  final GameSfxPlayer? _sfxPlayer;
  final CosmeticLoadout _cosmetics;
  final Random _rng;
  final bool enableHaptics;

  // Durum değişkenleri
  GamePhase _phase = GamePhase.ready;
  int _score = 0;
  int _lives = SharedThrowMechanics.startingLives;
  final LifeLossTracker lifeLossTracker = LifeLossTracker();
  int _combo = 0;
  int _bestCombo = 0;
  bool _comboLifeBonusGranted = false;
  int _servedCount = 0;
  int _missedCount = 0;
  int _expiredTeaCount = 0;
  int _earnedStars = 0;
  double _shiftTimeRemaining = 45.0;
  double _endlessElapsed = 0.0;
  double _nextEndlessGustAt = 18.0;
  double _elapsedTime = 0.0;
  double _fanAngle = 0.0;
  double _spawnCooldown = 0.0;
  bool _aimAssist;
  bool _soundEnabled;
  bool _showTutorial;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedCayciToQuest = 0;
  int _reportedServedToTotal = 0;

  // Özel olaylar (Altın Simit, Masaya Zıplayan Kedi, Muhtar Ziyareti)
  int _throwsSinceGolden = 0;
  bool _nextSimitIsGolden = false;
  TableCatEvent? _activeCat;
  double _nextCatCooldown = 16.0;
  double _nextMuhtarCooldown = 20.0;
  int _muhtarServedCount = 0;
  int _goldenServedCount = 0;

  // Tepsi simit limiti & atış bekleme süresi
  int _traySimits = maxTraySimits;
  double _simitRefillTimer = 0.0;
  double _throwCooldownRemaining = 0.0;
  double _playerThrowPoseTimer = 0.0;
  double _playerHappyTimer = 0.0;
  double _playerSadTimer = 0.0;

  // Basılı tut-bırak (Hold-to-Charge) kontrol durumu
  bool _isCharging = false;
  bool _isThrowCancelled = false;
  double _chargeValue = 0.0; // 0..1
  int _chargeDir = 1; // +1 yükseliyor, -1 geri salınıyor
  double _aimAngle = -pi / 2; // Radyan (-155°..-25°)
  final RelativeAimController _aimController = RelativeAimController();

  // Pervane esintisi (4. bölümden itibaren her bölümde 2 kez + 1,5 sn ön uyarı)
  final List<ScheduledFanGust> _scheduledGusts = [];
  double _gustWarningRemaining = 0.0;
  double _gustTimeRemaining = 0.0;
  int _gustDirection = 1; // -1 sol, +1 sağ
  int _gustsTriggeredCount = 0;

  // Kıraathane yeni engelleri: Okey taşı (Sv 3+) & 101 hesabı ödeyecek amca (Sv 5+)
  OkeyTileBonkEvent? _activeOkeyTile;
  double _okeyTileCooldown = 11.0;
  BillPayingUncleEvent? _activeBillUncle;
  double _billUncleCooldown = 15.0;
  double _lastObstacleElapsed = -10.0;
  String? _topAlertText;
  double _topAlertTimer = 0.0;
  Color _topAlertColor = const Color(0xFFFCA5A5);

  // Aktif sahne varlıkları
  late List<TableInstance> _tables;
  late CayciCharacter _cayci;
  final List<Offset> _cayciWaypoints = [];
  int _cayciWaypointIndex = 0;
  int _cayciHitsCount = 0;
  final List<FlyingSimit> _simits = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get missedCount => _missedCount;
  int get expiredTeaCount => _expiredTeaCount;
  int get earnedStars => _earnedStars;
  int get traySimits => _traySimits;
  double get simitRefillProgress => _traySimits >= maxTraySimits
      ? 1.0
      : (_simitRefillTimer / simitRefillIntervalSeconds).clamp(0.0, 1.0);
  double get throwCooldownRemaining => _throwCooldownRemaining;
  bool get canThrowNow => _traySimits > 0 && _throwCooldownRemaining <= 0.0;
  double get shiftTimeRemaining => _shiftTimeRemaining;
  double get elapsedTime => _elapsedTime;
  double get fanAngle => _fanAngle;
  bool get aimAssist => _aimAssist;
  bool get soundEnabled => _soundEnabled;
  bool get showTutorial => _showTutorial && _phase == GamePhase.playing;
  bool get rewardedReviveUsed => _rewardedReviveUsed;
  bool get canUseRewardedRevive => _phase == GamePhase.lost;
  CosmeticLoadout get cosmetics => _cosmetics;
  bool get isEndless => level.isEndless;
  double get endlessElapsed => _endlessElapsed;
  int get endlessWave => 1 + (_endlessElapsed ~/ 20);
  bool get nextSimitIsGolden => _nextSimitIsGolden;
  TableCatEvent? get activeCat => _activeCat;
  int get muhtarServedCount => _muhtarServedCount;
  int get goldenServedCount => _goldenServedCount;
  bool get isCharging => _isCharging;
  bool get isThrowCancelled => _isThrowCancelled;
  double get chargeValue => _chargeValue;
  double get aimAngle => _aimAngle;

  /// Simitçi çocuğun atış ve sonuç durumuna göre aktif görsel pozu.
  SimitciPose get simitciPose {
    if (_isCharging && !_isThrowCancelled) return SimitciPose.charge;
    if (_playerThrowPoseTimer > 0) return SimitciPose.throwPose;
    if (_phase == GamePhase.won || _playerHappyTimer > 0) {
      return SimitciPose.happy;
    }
    if (_phase == GamePhase.lost || _playerSadTimer > 0) return SimitciPose.sad;
    return SimitciPose.idle;
  }

  List<TableInstance> get tables => _tables;
  CayciCharacter get cayci => _cayci;
  int get cayciHitsCount => _cayciHitsCount;
  List<FlyingSimit> get simits => _simits;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  bool get isFanGustWarning => _gustWarningRemaining > 0.0;
  double get gustWarningRemaining => _gustWarningRemaining;
  bool get isFanGustActive => _gustTimeRemaining > 0.0;
  double get gustTimeRemaining => _gustTimeRemaining;
  int get gustDirection => _gustDirection;
  int get gustsTriggeredCount => _gustsTriggeredCount;
  List<ScheduledFanGust> get scheduledGusts =>
      List.unmodifiable(_scheduledGusts);
  OkeyTileBonkEvent? get activeOkeyTile => _activeOkeyTile;
  BillPayingUncleEvent? get activeBillUncle => _activeBillUncle;
  bool get isOkeyTileDazed => _activeOkeyTile?.phase == OkeyTilePhase.dazed;
  String? get topAlertText => _topAlertTimer > 0 ? _topAlertText : null;
  Color get topAlertColor => _topAlertColor;
  double get effectiveAimAngle =>
      (_aimAngle + (_activeOkeyTile?.aimWobbleRadians ?? 0.0)).clamp(
        -pi * 0.86,
        -pi * 0.14,
      );
  double get effectiveChargeValue =>
      (_chargeValue + (_activeOkeyTile?.chargeWobbleDelta ?? 0.0)).clamp(
        0.02,
        1.0,
      );

  /// Anlık tavan vantilatörü rüzgarı (yalnızca rüzgarlı bölümlerde sıfırdan farklı).
  double get currentWindX {
    if (level.windStrength <= 0) return 0.0;
    return sin(_elapsedTime * 0.75) * level.windStrength;
  }

  /// Mevcut şarj değerine göre fırlatma mesafesi (px).
  double get currentThrowDistance =>
      minThrowDistance +
      effectiveChargeValue * (maxThrowDistance - minThrowDistance);

  /// Mevcut şarj değerine göre tahmini uçuş süresi (sn).
  double get currentFlightDuration => 0.36 + effectiveChargeValue * 0.34;

  /// Mevcut nişan ve şarj ile simitin ineceği tahmini nokta (esinti kayması dahil!).
  Offset get predictedLandingPoint {
    final dist = currentThrowDistance;
    final flightDur = currentFlightDuration;
    var expectedGustDrift = 0.0;
    if (isFanGustActive) {
      final activeFlightTime = min(_gustTimeRemaining, flightDur);
      expectedGustDrift =
          _gustDirection * gustPushSpeedPerSecond * activeFlightTime;
    } else if (isFanGustWarning && _gustWarningRemaining < flightDur) {
      final overlap = flightDur - _gustWarningRemaining;
      expectedGustDrift = _gustDirection * gustPushSpeedPerSecond * overlap;
    }
    return Offset(
      playerPos.dx +
          cos(effectiveAimAngle) * dist +
          currentWindX * effectiveChargeValue +
          expectedGustDrift,
      playerPos.dy + sin(effectiveAimAngle) * dist,
    );
  }

  /// Şarj esnasında nişanın kilitlendiği aktif koltuk (varsa).
  SeatInstance? get lockedSeat {
    if (!_isCharging || _isThrowCancelled) return null;
    if (isLockedOnCayci) return null;
    return findHitSeat(predictedLandingPoint);
  }

  /// Şarj esnasında nişan hareket halindeki çaycıya kilitli mi?
  bool get isLockedOnCayci {
    if (!_isCharging || _isThrowCancelled || !_cayci.canCatchSimit) {
      return false;
    }
    final land = predictedLandingPoint;
    final dCayci = (land - _cayci.position).distance;
    if (dCayci > _cayci.hitRadius) return false;
    final seat = findHitSeat(land);
    if (seat == null) return true;
    return dCayci <= (land - seat.seatCenter).distance;
  }

  /// Aktif olarak çay içen tüm koltukların toplam sayısı.
  int get activeDrinkingCount =>
      _tables.fold<int>(0, (sum, t) => sum + t.activeDrinkingCount);

  void toggleAimAssist() {
    _aimAssist = !_aimAssist;
    _progressRepository?.setAimAssist(_aimAssist);
    notifyListeners();
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    _voicePlayer?.enabled = _soundEnabled;
    _sfxPlayer?.enabled = _soundEnabled;
    _progressRepository?.setSoundEnabled(_soundEnabled);
    notifyListeners();
  }

  void dismissTutorial() {
    if (!_showTutorial) return;
    _showTutorial = false;
    _progressRepository?.setTutorialSeen(true);
    notifyListeners();
  }

  void startLevel() {
    if (_phase == GamePhase.ready) {
      _phase = GamePhase.playing;
      lifeLossTracker.reset();
      _sfxPlayer?.startAmbience();
      notifyListeners();
    } else {
      _resetInternal(startPlaying: true);
      lifeLossTracker.reset();
      _sfxPlayer?.startAmbience();
      notifyListeners();
    }
  }

  void restartLevel() {
    _resetInternal(startPlaying: true);
    lifeLossTracker.reset();
    _sfxPlayer?.startAmbience();
    notifyListeners();
  }

  void pauseGame() {
    if (_phase == GamePhase.playing) {
      _phase = GamePhase.paused;
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _sfxPlayer?.stopAmbience();
      _voicePlayer?.stopAll();
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_phase == GamePhase.paused) {
      _phase = GamePhase.playing;
      _sfxPlayer?.startAmbience();
      notifyListeners();
    }
  }

  /// İsteğe bağlı ödüllü reklam sonrası bölüm başına EN FAZLA 1 kez +1 çay hakkı ile devam eder.
  bool reviveWithRewardedLife() {
    if (!canUseRewardedRevive) return false;
    _rewardedReviveUsed = true;
    _lives = 1;
    lifeLossTracker.clearActiveBanner();
    _phase = GamePhase.playing;
    _traySimits = maxTraySimits;
    _throwCooldownRemaining = 0.0;
    // Mevcut içen amcalara anında bitmemesi için 3 sn nefes payı ver
    for (final t in _tables) {
      for (final s in t.seats) {
        if (s.status == SeatStatus.drinking) {
          s.teaLeft = min(s.teaMax, max(s.teaLeft, s.teaMax * 0.45));
        }
      }
    }
    _addBanner(
      Offset(playerPos.dx, playerPos.dy - 46),
      '+1 ÇAY HAKKI! DEVAM!',
      const Color(0xFF4ADE80),
      1.15,
    );
    _sfxPlayer?.startAmbience();
    notifyListeners();
    return true;
  }

  /// Parmağı ekrana basınca nişanı ayarlar ve mesafe şarjını başlatır.
  void onPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing) return;
    if (!canThrowNow) {
      if (_traySimits <= 0) {
        _addBanner(
          Offset(playerPos.dx, playerPos.dy - 36),
          'Tepsi doluyor...',
          const Color(0xFFFBBF24),
          0.9,
        );
        notifyListeners();
      }
      return;
    }
    _isThrowCancelled =
        worldPoint.dy > playerPos.dy + cancelDragBelowPlayerOffset;
    if (!_isThrowCancelled) {
      _aimAngle = _aimController.onDown(worldPoint);
    }
    _isCharging = true;
    _chargeValue = 0.04;
    _chargeDir = 1;
    notifyListeners();
  }

  /// Basılı tutarken parmağı hafifçe sürükleyerek koltuk açısı ince ayarı yapılır.
  /// Parmak simitçinin altına sürüklenirse atış iptal moduna geçer.
  void onPointerMove(Offset worldPoint) {
    if (_phase != GamePhase.playing) return;
    if (_isCharging) {
      _isThrowCancelled =
          worldPoint.dy > playerPos.dy + cancelDragBelowPlayerOffset;
      if (!_isThrowCancelled) {
        _aimAngle = _aimController.onMove(worldPoint);
      }
      notifyListeners();
    }
  }

  /// Parmağı bırakınca basılı tutulan süreye göre simiti parabolik fırlatır.
  void onPointerUp() {
    if (!_isCharging || _phase != GamePhase.playing) return;

    if (_isThrowCancelled || !canThrowNow) {
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _chargeDir = 1;
      notifyListeners();
      return;
    }

    final dist = currentThrowDistance;
    final rawTarget = Offset(
      playerPos.dx + cos(effectiveAimAngle) * dist,
      playerPos.dy + sin(effectiveAimAngle) * dist,
    );
    final windDrift = currentWindX * effectiveChargeValue;
    final flightDuration = currentFlightDuration;
    final peakZ = 56.0 + effectiveChargeValue * 86.0;
    final spinSign = _rng.nextBool() ? 1.0 : -1.0;

    _traySimits = max(0, _traySimits - 1);
    _throwCooldownRemaining = throwCooldownSeconds;
    final launchGolden = _nextSimitIsGolden;
    if (launchGolden) {
      _nextSimitIsGolden = false;
      _throwsSinceGolden = 0;
    } else {
      _throwsSinceGolden++;
      if (_throwsSinceGolden >= 5) {
        _nextSimitIsGolden = true;
      }
    }
    _sfxPlayer?.playThrow();
    if (_showTutorial) {
      _showTutorial = false;
      _progressRepository?.setTutorialSeen(true);
    }

    _simits.add(
      FlyingSimit(
        start: Offset(playerPos.dx, playerPos.dy - 14),
        target: rawTarget,
        duration: flightDuration,
        peakZ: peakZ,
        rotationSpeed: spinSign * (10.0 + _chargeValue * 6.0),
        windDriftX: windDrift,
        isGolden: launchGolden,
      ),
    );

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

  /// Ana kare güncelleme fonksiyonu (Ticker tarafından çağrılır).
  void tick(double dt) {
    if (_phase != GamePhase.playing) return;
    final safeDt = dt.clamp(0.0, 0.05);
    lifeLossTracker.tick(safeDt);
    _elapsedTime += safeDt;
    final fanSpeed = isFanGustActive
        ? 11.5
        : (isFanGustWarning ? 5.8 : (level.windStrength > 0 ? 3.2 : 1.1));
    _fanAngle += safeDt * fanSpeed;

    // 0. Tepsi simit yenilenmesi, bekleme süresi ve oyuncu poz sayaçları
    if (_playerThrowPoseTimer > 0) {
      _playerThrowPoseTimer = max(0.0, _playerThrowPoseTimer - safeDt);
    }
    if (_playerHappyTimer > 0) {
      _playerHappyTimer = max(0.0, _playerHappyTimer - safeDt);
    }
    if (_playerSadTimer > 0) {
      _playerSadTimer = max(0.0, _playerSadTimer - safeDt);
    }
    if (_throwCooldownRemaining > 0) {
      _throwCooldownRemaining = max(0.0, _throwCooldownRemaining - safeDt);
    }
    if (_traySimits < maxTraySimits) {
      _simitRefillTimer += safeDt;
      while (_simitRefillTimer >= simitRefillIntervalSeconds &&
          _traySimits < maxTraySimits) {
        _simitRefillTimer -= simitRefillIntervalSeconds;
        _traySimits++;
      }
      if (_traySimits >= maxTraySimits) {
        _simitRefillTimer = 0.0;
      }
    }

    // 1. Vardiya geri sayımı (Sonsuz Modda süre sınırsız, tempo artar!)
    if (level.isEndless) {
      _endlessElapsed += safeDt;
    } else {
      _shiftTimeRemaining -= safeDt;
      if (_shiftTimeRemaining <= 0) {
        _shiftTimeRemaining = 0;
        _completeVictory();
        return;
      }
    }

    // 1b. 4. bölümden itibaren (ve Sonsuz Modda) 1,5 sn ön uyarılı pervane esintisi
    final shiftElapsed = level.isEndless
        ? _endlessElapsed
        : (level.shiftDurationSeconds - _shiftTimeRemaining);
    if (_gustTimeRemaining > 0) {
      _gustTimeRemaining = max(0.0, _gustTimeRemaining - safeDt);
    } else if (_gustWarningRemaining > 0) {
      _gustWarningRemaining = max(0.0, _gustWarningRemaining - safeDt);
      if (_gustWarningRemaining <= 0) {
        _gustsTriggeredCount++;
        _gustTimeRemaining = gustDurationSeconds;
        final arrow = _gustDirection > 0 ? '→→' : '←←';
        _addBanner(
          const Offset(worldWidth / 2, 165),
          'PERVANE ESİNTİSİ! $arrow',
          const Color(0xFF93C5FD),
          1.08,
        );
        if (enableHaptics) {
          HapticFeedback.lightImpact();
        }
      }
    } else if (level.isEndless) {
      if (_endlessElapsed >= _nextEndlessGustAt - gustWarningSeconds) {
        _gustDirection = _rng.nextBool() ? 1 : -1;
        _gustWarningRemaining = gustWarningSeconds;
        _nextEndlessGustAt = _endlessElapsed + 21.0 + _rng.nextDouble() * 7.0;
        final arrow = _gustDirection > 0 ? '→' : '←';
        _addBanner(
          const Offset(worldWidth / 2, 165),
          'Esinti geliyor! $arrow',
          const Color(0xFFFBBF24),
          1.0,
        );
      }
    } else {
      for (final gust in _scheduledGusts) {
        final warningStart = max(
          0.0,
          gust.triggerAtElapsed - gustWarningSeconds,
        );
        if (!gust.triggered && shiftElapsed >= warningStart) {
          gust.triggered = true;
          _gustDirection = gust.direction;
          _gustWarningRemaining = gustWarningSeconds;
          final arrow = _gustDirection > 0 ? '→' : '←';
          _addBanner(
            const Offset(worldWidth / 2, 165),
            'Esinti geliyor! $arrow',
            const Color(0xFFFBBF24),
            1.0,
          );
          break;
        }
      }
    }

    // 1c. Özel olaylar: Masaya zıplayan kedi, Muhtar ziyareti, Okey taşı (Sv 3+) & 101 Amca (Sv 5+)
    _updateSpecialEvents(safeDt);
    _updateKiraathaneObstacles(safeDt);

    // 2. Basılı tutma mesafe şarjı (iptal konumundaysa şarj durur)
    if (_isCharging && !_isThrowCancelled) {
      _chargeValue += (safeDt / chargeDurationSeconds) * _chargeDir;
      if (_chargeValue >= 1.0) {
        _chargeValue = 1.0;
        _chargeDir = -1;
      } else if (_chargeValue <= 0.03 && _chargeDir == -1) {
        _chargeValue = 0.03;
        _chargeDir = 1;
      }
    }

    // 3. Havadaki simitleri ilerlet ve inişleri kontrol et
    for (var i = _simits.length - 1; i >= 0; i--) {
      final simit = _simits[i];
      simit.progress += safeDt / simit.duration;
      simit.rotation += simit.rotationSpeed * safeDt;

      // Aktif pervane esintisi simitleri şiddetle yana savurarak hedefe ulaşmasını engeller!
      if (isFanGustActive) {
        simit.gustOffsetX += _gustDirection * gustPushSpeedPerSecond * safeDt;
        simit.rotation += _gustDirection * 12.0 * safeDt;
      }

      if (_rng.nextDouble() < 0.42) {
        final gp = simit.groundPosition;
        final z = simit.currentZ;
        _particles.add(
          SesameParticle(
            position: Offset(
              gp.dx + (_rng.nextDouble() - 0.5) * 8,
              gp.dy - z * 0.55 + (_rng.nextDouble() - 0.5) * 8,
            ),
            velocity: Offset(
              (_rng.nextDouble() - 0.5) * 18,
              16 + _rng.nextDouble() * 18,
            ),
            life: 0.24,
            maxLife: 0.24,
            size: 1.7,
            color: const Color(0xFFF7E6B7),
          ),
        );
      }

      // Havada 101 hesabı ödeyecek amcaya çarpma kontrolü (-1 Can!)
      final billUncle = _activeBillUncle;
      if (billUncle != null &&
          billUncle.phase == BillUnclePhase.crossing &&
          !billUncle.wasHit &&
          simit.progress >= 0.25 &&
          simit.progress <= 0.94 &&
          (simit.groundPosition - billUncle.position).distance <=
              billUncle.hitRadius) {
        _handleBillUncleHit(billUncle);
        _simits.removeAt(i);
        continue;
      }

      if (simit.progress >= 1.0) {
        _resolveSimitLanding(simit);
        _simits.removeAt(i);
      }
    }

    // 4. Tüm masalardaki koltuk çaylarını güncelle
    for (final table in _tables) {
      for (final seat in table.seats) {
        if (seat.speechTimer > 0) seat.speechTimer -= safeDt;
        if (seat.hitPop > 0) seat.hitPop = max(0.0, seat.hitPop - safeDt * 3.5);

        switch (seat.status) {
          case SeatStatus.drinking:
            seat.teaLeft -= safeDt * SharedThrowMechanics.globalTempoEase;
            _updateUncleBehavior(seat, safeDt);
            if (seat.teaRatio < 0.35 && !seat.warnedUrgent) {
              seat.warnedUrgent = true;
              _sfxPlayer?.playGlassClink();
              final lines = seat.uncle!.urgentLines;
              seat.speech = lines[_rng.nextInt(lines.length)];
              seat.speechTimer = 2.0;
            }
            if (seat.teaLeft <= 0) {
              seat.teaLeft = 0;
              seat.status = SeatStatus.sad;
              seat.hasEmptyGlass = true;
              seat.newspaperWarningTimer = 0.0;
              seat.newspaperBlockTimer = 0.0;
              seat.stateTimer = 1.65;
              _combo = 0;
              _lives--;
              _expiredTeaCount++;
              lifeLossTracker.record('${seat.uncle?.name ?? 'Amca'} çayını bitirdi');
              final lines = seat.uncle!.sadLines;
              seat.speech = lines[_rng.nextInt(lines.length)];
              seat.speechTimer = 1.6;
              _addBanner(
                Offset(seat.seatCenter.dx, seat.seatCenter.dy - 24),
                'Çay Bitti! -1 ♥',
                const Color(0xFFF87171),
                1.05,
              );
              if (enableHaptics) {
                HapticFeedback.heavyImpact();
              }
              if (_lives <= 0) {
                _handleDefeat();
                return;
              }
            }
          case SeatStatus.happy:
          case SeatStatus.sad:
            seat.stateTimer -= safeDt;
            if (seat.stateTimer <= 0) {
              // Biten / boşalan bardak masada kalır, çaycı gelip toplar!
              seat.hasEmptyGlass = true;
              seat.status = SeatStatus.empty;
              seat.uncle = null;
              seat.respawnTimer = 1.6 + _rng.nextDouble() * 1.8;
            }
          case SeatStatus.empty:
            if (seat.respawnTimer > 0) {
              seat.respawnTimer -= safeDt;
            }
        }
      }
    }

    // 5. Gezen çaycıyı hareket ettir ve boş bardakları toplat
    _updateCayci(safeDt);

    // 6. Yeni amcaları oturt (aynı masada 2-3-4 kişi birikecek şekilde!)
    _spawnCooldown -= safeDt;
    final active = activeDrinkingCount;
    final effectiveMaxConcurrent = level.isEndless
        ? min(
            level.totalSeats,
            level.maxConcurrentUncles + (_endlessElapsed ~/ 22),
          )
        : level.maxConcurrentUncles;
    final effectiveSpawnInterval = level.isEndless
        ? max(0.85, level.spawnIntervalSeconds - _endlessElapsed * 0.008)
        : level.spawnIntervalSeconds;
    if (active < effectiveMaxConcurrent &&
        (_spawnCooldown <= 0 || active == 0)) {
      final spawned = _spawnNextUncle();
      if (spawned) {
        _spawnCooldown = active == 0 ? 0.8 : effectiveSpawnInterval;
      }
    }

    // 6. Parçacık ve bildirim yazılarını güncelle
    for (var i = _particles.length - 1; i >= 0; i--) {
      final p = _particles[i];
      p.position = Offset(
        p.position.dx + p.velocity.dx * safeDt,
        p.position.dy + p.velocity.dy * safeDt,
      );
      p.velocity = Offset(p.velocity.dx, p.velocity.dy + 120 * safeDt);
      p.life -= safeDt;
      if (p.life <= 0) _particles.removeAt(i);
    }

    for (var i = _banners.length - 1; i >= 0; i--) {
      final b = _banners[i];
      b.position = Offset(b.position.dx, b.position.dy - 28 * safeDt);
      b.life -= safeDt;
      if (b.life <= 0) _banners.removeAt(i);
    }

    notifyListeners();
  }
}
