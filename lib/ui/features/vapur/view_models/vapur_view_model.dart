import 'dart:math';

import 'package:flutter/material.dart';

import '../../../core/life_feedback_widgets.dart';
import 'package:flutter/services.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/services/vapur_audio_service.dart';
import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/game_entities.dart';
import '../../../../domain/models/vapur_models.dart';
import '../../../../domain/models/vapur_rewards.dart';
import '../../game/view_models/game_view_model.dart';

part 'vapur_simit_resolution.dart';
part 'vapur_events_controller.dart';

/// Vapur üst barının yalnızca değer değiştiğinde yenilenmesi için durum anlık görüntüsü.
class VapurHudSnapshot {
  const VapurHudSnapshot({
    required this.phase,
    required this.score,
    required this.lives,
    required this.combo,
    required this.displaySeconds,
    required this.aimAssist,
    required this.soundEnabled,
    required this.earnedStars,
    required this.servedCount,
    required this.missedCount,
    required this.lostLivesCount,
    required this.bestCombo,
    required this.levelNumber,
    required this.isBonusRush,
    required this.activeMechanicTutorial,
  });

  final GamePhase phase;
  final int score;
  final int lives;
  final int combo;
  final int displaySeconds;
  final bool aimAssist;
  final bool soundEnabled;
  final int earnedStars;
  final int servedCount;
  final int missedCount;
  final int lostLivesCount;
  final int bestCombo;
  final int levelNumber;
  final bool isBonusRush;
  final VapurMechanicTutorial? activeMechanicTutorial;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VapurHudSnapshot &&
        other.phase == phase &&
        other.score == score &&
        other.lives == lives &&
        other.combo == combo &&
        other.displaySeconds == displaySeconds &&
        other.aimAssist == aimAssist &&
        other.soundEnabled == soundEnabled &&
        other.earnedStars == earnedStars &&
        other.servedCount == servedCount &&
        other.missedCount == missedCount &&
        other.lostLivesCount == lostLivesCount &&
        other.bestCombo == bestCombo &&
        other.levelNumber == levelNumber &&
        other.isBonusRush == isBonusRush &&
        other.activeMechanicTutorial == activeMechanicTutorial;
  }

  @override
  int get hashCode => Object.hash(
    phase,
    score,
    lives,
    combo,
    displaySeconds,
    aimAssist,
    soundEnabled,
    earnedStars,
    servedCount,
    missedCount,
    lostLivesCount,
    bestCombo,
    levelNumber,
    isBonusRush,
    activeMechanicTutorial,
  );
}

/// Kadıköy–Beşiktaş vapur kıçında martılara simit fırlatma motoru.
class VapurViewModel extends ChangeNotifier {
  VapurViewModel({
    required this.level,
    this._progressRepository,
    this._audioPlayer,
    this._cosmetics = CosmeticLoadout.defaultLoadout,
    bool initialAimAssist = true,
    bool initialSoundEnabled = true,
    this._enableMechanicTutorials = false,
    bool initialCoupleTutorialSeen = false,
    bool initialRodTutorialSeen = false,
    String? companionName,
    SeagullType companionType = SeagullType.acemi,
    Random? random,
    this.enableHaptics = true,
  }) : _aimAssist = initialAimAssist,
       _soundEnabled = initialSoundEnabled,
       _coupleTutorialSeen = initialCoupleTutorialSeen,
       _rodTutorialSeen = initialRodTutorialSeen,
       _initialCompanionName = companionName,
       _initialCompanionType = companionType,
       _rng = random ?? Random() {
    _audioPlayer?.enabled = _soundEnabled;
    _resetInternal(startPlaying: false);
    hudNotifier = ValueNotifier<VapurHudSnapshot>(_buildHudSnapshot());
    if (_initialCompanionName == null && _progressRepository != null) {
      _loadCompanionFromAlbum();
    }
    if (_enableMechanicTutorials && _progressRepository != null) {
      _loadTutorialFlags();
    }
  }

  static const double minHazardGapSeconds = 3.0;
  static const double rodWarningSeconds = 1.5;
  static const int coupleBeatBonus = 120;
  static const int rodRescueBonus = 150;
  static const int airCatchBonus = 60;
  static const int maxConcurrentHazards = 2;
  static const double goldenBuffDurationSeconds = 10.0;
  static const double goldenHitRadiusBonus = 16.0;
  static const double bonusRushDurationSeconds = 8.0;
  static const int childFeedBonus = 120;
  static const int catShooBonus = 30;
  static const double musicianComboBonus = 0.35;
  static const int companionBonusPoints = 150;

  final VapurLevelDefinition level;
  final ProgressRepository? _progressRepository;
  final VapurAudioPlayer? _audioPlayer;
  final CosmeticLoadout _cosmetics;
  final String? _initialCompanionName;
  final SeagullType _initialCompanionType;
  final Random _rng;
  final bool enableHaptics;

  final SimitTrayController _tray = SimitTrayController();
  late final ValueNotifier<VapurHudSnapshot> hudNotifier;

  GamePhase _phase = GamePhase.ready;
  int _score = 0;
  int _lives = SharedThrowMechanics.maxLives;
  final LifeLossTracker lifeLossTracker = LifeLossTracker();
  int _combo = 0;
  int _bestCombo = 0;
  bool _comboLifeBonusGranted = false;
  int _servedCount = 0;
  int _missedCount = 0;
  int _lostLivesCount = 0;
  int _earnedStars = 0;
  bool _rewardedReviveUsed = false;
  int _reportedServedToQuest = 0;
  int _reportedServedToTotal = 0;
  int _nextSeagullId = 1;
  int _coupleBeatsCount = 0;
  int _rodRescuesCount = 0;
  int _thiefStealsCount = 0;
  int _reisSpawnedCount = 0;
  int _airCatchesCount = 0;
  int _cayciBlockedThrowsCount = 0;
  int _childFedCount = 0;
  int _catsShooedCount = 0;
  int _companionHelpsCount = 0;
  String? _loadedCompanionName;
  SeagullType _loadedCompanionType = SeagullType.acemi;

  double _shiftTimeRemaining = 40.0;
  double _elapsedTime = 0.0;
  double _spawnCooldown = 0.0;
  double _coupleCooldown = 6.0;
  double _rodCooldown = 7.0;
  double _lastHazardEndElapsed = -10.0;
  double _passengerCheerCooldown = 9.0;
  double _visibilityCooldown = 10.0;
  double _passingFerryCooldown = 12.0;
  double _goldenSpawnCooldown = 11.0;
  double _goldenBuffRemaining = 0.0;
  bool _nextSimitGolden = false;
  bool _isBonusRush = false;
  double _bonusRushRemaining = 0.0;
  double _deckCayciCooldown = 11.0;
  double _curiousChildCooldown = 9.5;
  double _deckMusicianCooldown = 13.0;
  double _deckCatCooldown = 12.5;
  double _advisorCooldown = 6.5;
  double _dolphinCooldown = 8.5;

  bool _aimAssist;
  bool _soundEnabled;
  final bool _enableMechanicTutorials;
  bool _coupleTutorialSeen;
  bool _rodTutorialSeen;
  VapurMechanicTutorial? _activeMechanicTutorial;
  bool _isCharging = false;
  bool _isThrowCancelled = false;
  double _chargeValue = 0.0;
  int _chargeDir = 1;
  double _aimAngle = -pi / 2;
  final RelativeAimController _aimController = RelativeAimController();
  double _playerThrowPoseTimer = 0.0;
  double _playerHappyTimer = 0.0;
  double _playerSadTimer = 0.0;

  String _playerSpeech = '';
  double _playerSpeechTimer = 0.0;
  String _passengerSpeech = '';
  double _passengerSpeechTimer = 0.0;
  final List<VapurPassengerLine> _passengerBag = [];
  String? _lastPassengerAsset;
  String? _lastPassengerVoiceGroup;
  String? _lastAdvisorAsset;

  final List<SeagullInstance> _seagulls = [];
  final List<VapurFlyingSimit> _simits = [];
  final List<FloatingWaterSimit> _waterSimits = [];
  final List<DolphinJumpEvent> _dolphins = [];
  final List<SesameParticle> _particles = [];
  final List<FloatingBanner> _banners = [];
  late RivalCoupleState _rivalCouple;
  FishingRodEvent? _activeRod;
  VisibilityHazardEvent? _activeVisibilityHazard;
  PassingFerryEvent? _activePassingFerry;
  DeckCayciEvent? _activeDeckCayci;
  CuriousChildEvent? _activeCuriousChild;
  DeckMusicianEvent? _activeDeckMusician;
  DeckCatEvent? _activeDeckCat;
  late AdvisorUncleState _advisorUncle;
  NamedCompanionState? _companion;
  VapurTopNotice? _topNotice;

  // Salt okunur getter'lar
  GamePhase get phase => _phase;
  int get score => _score;
  int get lives => _lives;
  int get combo => _combo;
  int get bestCombo => _bestCombo;
  int get servedCount => _servedCount;
  int get missedCount => _missedCount;
  int get lostLivesCount => _lostLivesCount;
  int get earnedStars => _earnedStars;
  bool get rewardedReviveUsed => _rewardedReviveUsed;
  bool get canUseRewardedRevive =>
      _phase == GamePhase.lost && !_rewardedReviveUsed;
  int get coupleBeatsCount => _coupleBeatsCount;
  int get rodRescuesCount => _rodRescuesCount;
  int get thiefStealsCount => _thiefStealsCount;
  int get reisSpawnedCount => _reisSpawnedCount;
  int get airCatchesCount => _airCatchesCount;
  int get cayciBlockedThrowsCount => _cayciBlockedThrowsCount;
  int get childFedCount => _childFedCount;
  int get catsShooedCount => _catsShooedCount;
  int get companionHelpsCount => _companionHelpsCount;
  NamedCompanionState? get companion => _companion;
  bool get isMusicianPlaying => _activeDeckMusician != null;
  double get currentComboMultiplier =>
      SharedThrowMechanics.comboMultiplier(_combo) +
      (isMusicianPlaying ? musicianComboBonus : 0.0);
  int get traySimits => _tray.count;
  double get simitRefillProgress => _tray.refillProgress;
  bool get canThrowNow => _tray.canThrow;
  double get shiftTimeRemaining => _shiftTimeRemaining;
  double get elapsedTime => _elapsedTime;
  bool get nextSimitGolden => _nextSimitGolden;
  double get goldenBuffRemaining => _goldenBuffRemaining;
  bool get isGoldenBuffActive => _goldenBuffRemaining > 0;
  double get activeHitRadiusBonus =>
      isGoldenBuffActive ? goldenHitRadiusBonus : 0.0;
  bool get isBonusRush => _isBonusRush;
  double get bonusRushRemaining => _bonusRushRemaining;
  bool get aimAssist => _aimAssist;
  bool get soundEnabled => _soundEnabled;
  VapurMechanicTutorial? get activeMechanicTutorial => _activeMechanicTutorial;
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

  CosmeticLoadout get cosmetics => _cosmetics;
  String get playerSpeech => _playerSpeech;
  double get playerSpeechTimer => _playerSpeechTimer;
  String get passengerSpeech => _passengerSpeech;
  double get passengerSpeechTimer => _passengerSpeechTimer;
  List<SeagullInstance> get seagulls => _seagulls;
  List<VapurFlyingSimit> get simits => _simits;
  List<FloatingWaterSimit> get waterSimits => _waterSimits;
  List<DolphinJumpEvent> get dolphins => _dolphins;
  List<SesameParticle> get particles => _particles;
  List<FloatingBanner> get banners => _banners;
  RivalCoupleState get rivalCouple => _rivalCouple;
  FishingRodEvent? get activeRod => _activeRod;
  VisibilityHazardEvent? get activeVisibilityHazard => _activeVisibilityHazard;
  PassingFerryEvent? get activePassingFerry => _activePassingFerry;
  DeckCayciEvent? get activeDeckCayci => _activeDeckCayci;
  CuriousChildEvent? get activeCuriousChild => _activeCuriousChild;
  DeckMusicianEvent? get activeDeckMusician => _activeDeckMusician;
  DeckCatEvent? get activeDeckCat => _activeDeckCat;
  AdvisorUncleState get advisorUncle => _advisorUncle;
  VapurTopNotice? get topNotice => _topNotice;

  /// Aktif engel sayısı (çift, olta, rüzgâr, sis/köprü gölgesi, karşı vapur, çaycı).
  /// Denge kuralı gereği aynı anda en fazla 2 engel aktif olur.
  int get activeHazardCount {
    var count = _nonWindHazardCount;
    if (level.windStrength > 0 && currentWindX.abs() >= 14.0) {
      count++;
    }
    return count;
  }

  int get _nonWindHazardCount {
    var count = 0;
    if (_rivalCouple.phase == RivalCouplePhase.preparing ||
        _rivalCouple.phase == RivalCouplePhase.throwing) {
      count++;
    }
    if (_activeRod != null) count++;
    if (_activeVisibilityHazard != null) count++;
    if (_activePassingFerry != null) count++;
    if (_activeDeckCayci != null) count++;
    return count;
  }

  /// Vapur dalga sallantısı (ortam deniz sallantısı + geçen vapurun 3 sn dalgası).
  double get boatSwayValue {
    var sway = level.boatSwayStrength > 0
        ? sin(_elapsedTime * 1.45) * level.boatSwayStrength
        : 0.0;
    final ferry = _activePassingFerry;
    if (ferry != null && ferry.wakeStrength > 0) {
      sway += sin(_elapsedTime * 7.8) * ferry.wakeStrength * 1.6;
    }
    return sway;
  }

  /// Karşıdan geçen vapur dalgası şu an nişangâhı sallıyor mu?
  bool get isWakeShaking => (_activePassingFerry?.wakeStrength ?? 0.0) > 0.05;

  double get effectiveAimAngle {
    final ambientSway = level.boatSwayStrength > 0
        ? sin(_elapsedTime * 1.45) * level.boatSwayStrength * 0.055
        : 0.0;
    final ferryWobble = _activePassingFerry?.aimWobbleRadians ?? 0.0;
    return (_aimAngle + ambientSway + ferryWobble).clamp(-pi * 0.89, -pi * 0.11);
  }

  /// Geçen vapur dalgası sırasındaki sallantılı güç oranı (`0.03..1.0`).
  double get effectiveChargeValue {
    final ferryDelta = _activePassingFerry?.chargeWobbleDelta ?? 0.0;
    return (_chargeValue + ferryDelta).clamp(0.03, 1.0);
  }

  /// Poyraz rüzgârı: zaten 2 farklı engel aktifse veya Martı Akını'ndaysak geçici sakinleşir.
  double get currentWindX {
    if (_isBonusRush || level.windStrength <= 0) return 0.0;
    if (_nonWindHazardCount >= maxConcurrentHazards) return 0.0;
    return sin(_elapsedTime * 0.8) * level.windStrength;
  }

  double get currentThrowDistance =>
      SharedThrowMechanics.throwDistanceForCharge(effectiveChargeValue);

  Offset get rawAimPoint {
    final dist = currentThrowDistance;
    final ang = effectiveAimAngle;
    return Offset(
      SharedThrowMechanics.playerPos.dx + cos(ang) * dist,
      SharedThrowMechanics.playerPos.dy + sin(ang) * dist,
    );
  }

  Offset get predictedLandingPoint {
    final raw = rawAimPoint;
    return Offset(
      raw.dx + currentWindX * effectiveChargeValue,
      raw.dy,
    );
  }

  SeagullInstance? get lockedSeagull {
    if (!_isCharging || _isThrowCancelled) return null;
    return findHitSeagull(predictedLandingPoint, radiusOffset: -4.0);
  }

  int get activeFlyingCount =>
      _seagulls.where((g) => g.status == SeagullStatus.flying).length;

  void toggleAimAssist() {
    _aimAssist = !_aimAssist;
    _progressRepository?.setAimAssist(_aimAssist);
    notifyListeners();
  }

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    _audioPlayer?.enabled = _soundEnabled;
    _progressRepository?.setSoundEnabled(_soundEnabled);
    notifyListeners();
  }

  void startLevel() {
    if (_phase == GamePhase.ready) {
      _phase = GamePhase.playing;
    } else {
      _resetInternal(startPlaying: true);
    }
    final openLine =
        VapurAudioService.simitciStartLines[_rng.nextInt(
          VapurAudioService.simitciStartLines.length,
        )];
    _playerSpeech = openLine.text;
    _playerSpeechTimer = 2.0;
    _audioPlayer?.playFerryHorn();
    _audioPlayer?.playTazeSimit(openLine.assetPath);
    _audioPlayer?.startWavesAmbience();
    notifyListeners();
  }

  void restartLevel() {
    _resetInternal(startPlaying: true);
    final openLine =
        VapurAudioService.simitciStartLines[_rng.nextInt(
          VapurAudioService.simitciStartLines.length,
        )];
    _playerSpeech = openLine.text;
    _playerSpeechTimer = 2.0;
    _audioPlayer?.playTazeSimit(openLine.assetPath);
    _audioPlayer?.startWavesAmbience();
    notifyListeners();
  }

  void pauseGame() {
    if (_phase == GamePhase.playing) {
      _phase = GamePhase.paused;
      _isCharging = false;
      _isThrowCancelled = false;
      _chargeValue = 0.0;
      _audioPlayer?.stopWavesAmbience();
      notifyListeners();
    }
  }

  void resumeGame() {
    if (_phase == GamePhase.paused) {
      _phase = GamePhase.playing;
      _audioPlayer?.startWavesAmbience();
      notifyListeners();
    }
  }

  void dismissMechanicTutorial() {
    final active = _activeMechanicTutorial;
    if (active == null) return;
    _activeMechanicTutorial = null;
    if (active == VapurMechanicTutorial.rivalCouple) {
      _coupleTutorialSeen = true;
      _progressRepository?.setVapurCoupleTutorialSeen(true);
    } else if (active == VapurMechanicTutorial.fishingRod) {
      _rodTutorialSeen = true;
      _progressRepository?.setVapurRodTutorialSeen(true);
    }
    notifyListeners();
  }

  Future<void> _loadTutorialFlags() async {
    final coupleSeen =
        await _progressRepository?.getVapurCoupleTutorialSeen() ?? false;
    final rodSeen =
        await _progressRepository?.getVapurRodTutorialSeen() ?? false;
    if (coupleSeen) _coupleTutorialSeen = true;
    if (rodSeen) _rodTutorialSeen = true;
  }

  /// Birinci parmak güç doldururken ikinci parmakla kedi kovalama / çocuk
  /// besleme gibi engel etkileşimlerini atışı bozmadan çalıştırır.
  bool onSecondaryPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing || _activeMechanicTutorial != null) {
      return false;
    }
    return _tryHandleObstacleTap(worldPoint);
  }

  bool _tryHandleObstacleTap(Offset worldPoint) {
    // 1) Güverte kedisine dokunup kovalama — DOKUNUŞ ATIŞ SAYILMAZ!
    final cat = _activeDeckCat;
    if (cat != null &&
        cat.phase == DeckCatPhase.approaching &&
        (worldPoint - cat.position).distance <= 40.0) {
      cat.phase = DeckCatPhase.shooed;
      cat.exitTimer = 0.75;
      _catsShooedCount++;
      _score += catShooBonus;
      _audioPlayer?.playCatMeow();
      _spawnBurst(cat.position, 8, golden: true);
      _addBanner(
        Offset(cat.position.dx, cat.position.dy - 24),
        'Pışt tekir! +$catShooBonus',
        const Color(0xFF86EFAC),
        0.98,
      );
      notifyListeners();
      return true;
    }

    // 2) Meraklı çocuğa dokunarak elden simit uzatma (atış başlatmaz; bonus verir)
    final child = _activeCuriousChild;
    if (child != null &&
        !child.fed &&
        (worldPoint - child.position).distance <= 34.0) {
      if (_tray.consumeOne()) {
        _feedCuriousChild(child);
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  void onPointerDown(Offset worldPoint) {
    if (_phase != GamePhase.playing || _activeMechanicTutorial != null) return;
    if (_tryHandleObstacleTap(worldPoint)) return;

    if (!canThrowNow) {
      if (_tray.count <= 0) {
        _addBanner(
          Offset(
            SharedThrowMechanics.playerPos.dx,
            SharedThrowMechanics.playerPos.dy - 36,
          ),
          'Tepsi doluyor...',
          const Color(0xFFFBBF24),
          0.9,
        );
        notifyListeners();
      }
      return;
    }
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

    final effCharge = effectiveChargeValue;
    final dist = currentThrowDistance;
    final ang = effectiveAimAngle;
    final rawTarget = Offset(
      SharedThrowMechanics.playerPos.dx + cos(ang) * dist,
      SharedThrowMechanics.playerPos.dy + sin(ang) * dist,
    );
    final windDrift = currentWindX * effCharge;
    final spinSign = _rng.nextBool() ? 1.0 : -1.0;
    final goldenThrow = _nextSimitGolden;
    _nextSimitGolden = false;
    final intendedLand = Offset(rawTarget.dx + windDrift, rawTarget.dy);
    final intendedGull = findHitSeagull(intendedLand, radiusOffset: 10.0);

    _simits.add(
      VapurFlyingSimit(
        start: Offset(
          SharedThrowMechanics.playerPos.dx,
          SharedThrowMechanics.playerPos.dy - 14,
        ),
        target: rawTarget,
        duration: SharedThrowMechanics.flightDurationForCharge(effCharge),
        peakZ: SharedThrowMechanics.peakHeightForCharge(effCharge),
        rotationSpeed: spinSign * (10.0 + effCharge * 6.0),
        windDriftX: windDrift,
        isGolden: goldenThrow,
        intendedTargetSeagullId: intendedGull?.id,
        aimedAtThief: intendedGull?.archetype.canStealSimit ?? false,
      ),
    );
    _audioPlayer?.playThrow();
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

  void tick(double dt) {
    if (_phase != GamePhase.playing || _activeMechanicTutorial != null) {
      return;
    }
    final safeDt = dt.clamp(0.0, 0.05);
    lifeLossTracker.tick(safeDt);
    _elapsedTime += safeDt;

    // 0. Tepsi stoğu, bekleme süresi, Altın Simit buff'ı, poz sayaçları ve baloncuklar
    _tray.tick(_isBonusRush ? safeDt * 2.0 : safeDt);
    if (_playerThrowPoseTimer > 0) {
      _playerThrowPoseTimer = max(0.0, _playerThrowPoseTimer - safeDt);
    }
    if (_playerHappyTimer > 0) {
      _playerHappyTimer = max(0.0, _playerHappyTimer - safeDt);
    }
    if (_playerSadTimer > 0) {
      _playerSadTimer = max(0.0, _playerSadTimer - safeDt);
    }
    if (_goldenBuffRemaining > 0) {
      _goldenBuffRemaining = max(0.0, _goldenBuffRemaining - safeDt);
    }
    if (_topNotice != null) {
      _topNotice!.remaining -= safeDt;
      if (_topNotice!.remaining <= 0) {
        _topNotice = null;
      }
    }
    if (_playerSpeechTimer > 0) {
      _playerSpeechTimer = max(0.0, _playerSpeechTimer - safeDt);
    }
    if (_passengerSpeechTimer > 0) {
      _passengerSpeechTimer = max(0.0, _passengerSpeechTimer - safeDt);
    }
    if (_rivalCouple.speechTimer > 0) {
      _rivalCouple.speechTimer = max(0.0, _rivalCouple.speechTimer - safeDt);
    }

    // Altın simit üretimi (3. bölümden itibaren, Martı Akını'nda değilken)
    if (level.hasGoldenSimit && !_isBonusRush && !_nextSimitGolden) {
      _goldenSpawnCooldown -= safeDt;
      if (_goldenSpawnCooldown <= 0) {
        _nextSimitGolden = true;
        _goldenSpawnCooldown = 14.0 + _rng.nextDouble() * 5.0;
        _showTopNotice(
          'ALTIN SİMİT HAZIR! 10 sn geniş isabet',
          const Color(0xFFFACC15),
          duration: 2.4,
        );
      }
    }

    // Yolculardan arada 8 farklı ses karakterli vapur muhabbeti (torba karıştırma:
    // tüm farklı sesler dönmeden aynı ses tekrar gelmez; akıl veren dayıyla çakışmaz!)
    _passengerCheerCooldown -= safeDt;
    if (_passengerCheerCooldown <= 0 && !_advisorUncle.hasActiveTip) {
      _passengerCheerCooldown = 10.0 + _rng.nextDouble() * 5.5;
      final picked = _drawNextPassengerLine();
      _passengerSpeech = picked.text;
      _passengerSpeechTimer = 2.6;
      _audioPlayer?.playPassengerCheer(picked.assetPath);
    }

    // 1. Vardiya geri sayımı -> Bölüm sonunda 8 sn'lik hak kayıpsız Martı Akını!
    if (!_isBonusRush) {
      _shiftTimeRemaining -= safeDt;
      if (_shiftTimeRemaining <= 0) {
        _shiftTimeRemaining = 0;
        if (level.hasBonusRush) {
          _startBonusRush();
        } else {
          _completeVictory();
          return;
        }
      }
    } else {
      _bonusRushRemaining -= safeDt;
      if (_bonusRushRemaining <= 0) {
        _bonusRushRemaining = 0;
        _isBonusRush = false;
        _completeVictory();
        return;
      }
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

    // 3. Havadaki simitleri güncelle (oyuncu + rakip çift)
    // Not: Oyuncu simidi rakip çiftin hedeflediği martıyı vurduğunda
    // _cancelRivalCoupleAttack() _simits içinden çiftin simidini anında siler;
    // bu yüzden indeks kayması / RangeError kilitlenmesi olmaması için kopya
    // liste üzerinden dolaşılır ve _simits.remove(simit) kullanılır.
    final activeSimits = List<VapurFlyingSimit>.of(_simits);
    for (final simit in activeSimits) {
      if (!_simits.contains(simit)) continue;
      simit.progress += safeDt / simit.duration;
      simit.rotation += simit.rotationSpeed * safeDt;

      // Çaycı "Tost, ayran, çay!" geçerken atış yolunu kısa süre kapatır!
      if (!simit.fromRivalCouple &&
          _activeDeckCayci != null &&
          simit.progress >= 0.06 &&
          simit.progress <= 0.36) {
        final cayciPos = _activeDeckCayci!.positionForWidth(
          SharedThrowMechanics.worldWidth,
        );
        if ((simit.groundPosition - cayciPos).distance <= 34.0) {
          _activeDeckCayci!.blockedThrows++;
          _cayciBlockedThrowsCount++;
          _spawnBurst(cayciPos, 8, golden: false);
          _addBanner(
            Offset(cayciPos.dx, cayciPos.dy - 28),
            'Tost, ayran, çay! Yol kapalı!',
            const Color(0xFFFDE68A),
            0.96,
          );
          _simits.remove(simit);
          continue;
        }
      }

      // Meraklı çocuk kısa mesafe atılan simidi yakalarsa bonus verir!
      if (!simit.fromRivalCouple &&
          _activeCuriousChild != null &&
          !_activeCuriousChild!.fed &&
          simit.progress >= 0.35) {
        if ((simit.groundPosition - _activeCuriousChild!.position).distance <=
            36.0) {
          _feedCuriousChild(_activeCuriousChild!);
          _simits.remove(simit);
          continue;
        }
      }

      // Hırsız martı başka martıya atılan simidi görünce ani hızlanıp kapmaya gider!
      if (!simit.fromRivalCouple) {
        final dashingThief = _seagulls
            .where(
              (g) =>
                  g.status == SeagullStatus.flying &&
                  g.archetype.canStealSimit &&
                  g.stealCooldown <= 0 &&
                  g.isDashingToSteal &&
                  ((g.position - simit.visualPosition).distance <= 36.0 ||
                      (simit.progress >= 0.42 &&
                          (g.position - simit.landingPoint).distance <= 36.0)),
            )
            .firstOrNull;
        if (dashingThief != null) {
          _resolveThiefSteal(dashingThief, simit);
          _simits.remove(simit);
          continue;
        }
        if (simit.progress >= 0.78) {
          final thief = _findNearbyThiefSeagull(simit);
          if (thief != null) {
            _resolveThiefSteal(thief, simit);
            _simits.remove(simit);
            continue;
          }
        }
      }

      // Martı simidi uçarken yakalarsa "Havada kaptı!" bonusu!
      if (!simit.fromRivalCouple &&
          simit.progress >= 0.35 &&
          simit.progress <= 0.88) {
        final airHit = findAirCatchSeagull(simit.visualPosition);
        if (airHit != null) {
          _simits.remove(simit);
          _resolvePlayerSimitHit(airHit, simit, airCatch: true);
          if (_phase != GamePhase.playing) return;
          continue;
        }
      }

      if (simit.progress >= 1.0) {
        _simits.remove(simit);
        if (simit.fromRivalCouple) {
          _resolveRivalCoupleSimitLand(simit);
        } else {
          _resolvePlayerSimitLand(simit);
        }
        if (_phase != GamePhase.playing) return;
      }
    }

    // 4. Martı hareketleri ve sabır çubukları
    // Önce aktif oyuncu simitleri için Hırsız Martı ani hızlanma hedeflerini belirle.
    for (final g in _seagulls) {
      g.isDashingToSteal = false;
      g.stealDashTarget = null;
    }
    for (final simit in _simits) {
      if (simit.fromRivalCouple || simit.progress >= 0.96) continue;
      final interceptor = _findThiefInterceptor(simit);
      if (interceptor != null && !interceptor.isDashingToSteal) {
        interceptor.isDashingToSteal = true;
        interceptor.stealDashTarget = Offset.lerp(
          simit.visualPosition,
          simit.landingPoint,
          0.45,
        );
      }
    }

    final shiftProgress =
        1.0 -
        (_shiftTimeRemaining / level.shiftDurationSeconds).clamp(0.0, 1.0);
    final tempoScale = level.speedMultiplier * (1.0 + shiftProgress * 0.25);

    for (var i = _seagulls.length - 1; i >= 0; i--) {
      final g = _seagulls[i];
      final wingRate = g.status == SeagullStatus.flying
          ? (g.isDashingToSteal ? 19.0 : 8.5)
          : 13.0;
      g.wingPhase += safeDt * wingRate;
      if (g.stealCooldown > 0) {
        g.stealCooldown = max(0.0, g.stealCooldown - safeDt);
      }

      switch (g.status) {
        case SeagullStatus.flying:
          if (g.isDashingToSteal && g.stealDashTarget != null) {
            // Hırsız martı başka martıya atılan simidi kapmak için bir anda hızlanır!
            const dashSpeed = 365.0;
            final delta = g.stealDashTarget! - g.position;
            final dist = delta.distance;
            if (dist > 1.0) {
              final step = min(dist, dashSpeed * safeDt);
              final nextPos = g.position + (delta / dist) * step;
              g.position = Offset(
                nextPos.dx.clamp(g.minX, g.maxX),
                nextPos.dy.clamp(165.0, 490.0),
              );
              final dirSign = delta.dx >= 0 ? 1.0 : -1.0;
              g.velocity = Offset(dirSign * g.archetype.moveSpeed, 0);
            }
          } else {
            final nextX = g.position.dx + g.velocity.dx * tempoScale * safeDt;
            var vx = g.velocity.dx;
            var clampedX = nextX;
            if (nextX < g.minX) {
              clampedX = g.minX;
              vx = vx.abs();
            } else if (nextX > g.maxX) {
              clampedX = g.maxX;
              vx = -vx.abs();
            }
            final targetY = g.baseY + sin(g.wingPhase * 0.45 + g.id) * 6.0;
            final nextY = (g.position.dy - targetY).abs() > 8.0
                ? g.position.dy +
                      (targetY - g.position.dy) * min(1.0, safeDt * 7.0)
                : targetY;
            g.position = Offset(clampedX, nextY);
            g.velocity = Offset(vx, 0);
          }

          // Sabır çubuğu azalır (Martı Akını bonus turunda hak kaybı olmaz!)
          g.patienceLeft -= safeDt * SharedThrowMechanics.globalTempoEase;
          if (g.patienceLeft <= 0) {
            g.patienceLeft = 0;
            g.status = SeagullStatus.fled;
            g.stateTimer = 0.85;
            _clearHazardsTargeting(g.id);
            if (!_isBonusRush) {
              _loseLife(
                Offset(g.position.dx, g.position.dy - 18),
                'Martı uçup gitti! -1 ♥',
              );
              if (_phase != GamePhase.playing) return;
            }
          }
        case SeagullStatus.fed:
        case SeagullStatus.fled:
        case SeagullStatus.takenByCouple:
          g.stateTimer -= safeDt;
          g.position = Offset(
            g.position.dx + g.velocity.dx * safeDt,
            g.position.dy - 42 * safeDt,
          );
          if (g.stateTimer <= 0) {
            _seagulls.removeAt(i);
          }
        case SeagullStatus.hooked:
          // Olta animasyonu tarafından yönetilir
          break;
      }
    }

    // 5. Engeller (en fazla 2 engel aynı anda; çift ve olta arası en az 3 sn!)
    if (!_isBonusRush) {
      _updateRivalCouple(safeDt);
      if (_phase != GamePhase.playing) return;
      _updateFishingRod(safeDt);
      if (_phase != GamePhase.playing) return;
      _updateVisibilityHazard(safeDt);
      _updatePassingFerry(safeDt);
      _updateDeckCayci(safeDt);
      _updateCuriousChild(safeDt);
      _updateDeckCat(safeDt);
    }
    _updateDeckMusician(safeDt);
    _updateAdvisorUncle(safeDt);
    _updateNamedCompanion(safeDt, shiftProgress);

    // 5b. Suda yüzen ıskalanmış simitler & ara sıra zıplayan Boğaz yunusları (görsel)
    _updateWaterSimits(safeDt);
    _updateDolphins(safeDt);

    // 6. Yeni martılar gelsin (yavaş başlar, zamanla hızlanır; Bölüm 10'da Reis garanti gelir)
    _spawnCooldown -= safeDt;
    final active = activeFlyingCount;
    final maxAllowed = _isBonusRush
        ? level.maxConcurrentSeagulls + 2
        : level.maxConcurrentSeagulls;
    final hasReisInPool = level.allowedSeagulls.any(
      (a) => a.type == SeagullType.reis,
    );
    final hasActiveReis = _seagulls.any(
      (g) =>
          g.status == SeagullStatus.flying &&
          g.archetype.type == SeagullType.reis,
    );
    final shouldGuaranteeReis =
        !_isBonusRush &&
        hasReisInPool &&
        !hasActiveReis &&
        ((_reisSpawnedCount == 0 && _elapsedTime >= 9.0) ||
            (_reisSpawnedCount == 1 && _elapsedTime >= 32.0));

    if (shouldGuaranteeReis && active < maxAllowed + 1) {
      _spawnSeagull(forcedArchetype: SeagullCatalog.reis);
      _spawnCooldown = level.spawnIntervalSeconds;
    } else if (active < maxAllowed && (_spawnCooldown <= 0 || active == 0)) {
      final toSpawn =
          (_isBonusRush || level.pairedSpawn) && active + 2 <= maxAllowed
          ? 2
          : 1;
      for (var k = 0; k < toSpawn; k++) {
        _spawnSeagull();
      }
      _spawnCooldown = _isBonusRush
          ? 0.85
          : (active == 0 ? 0.9 : level.spawnIntervalSeconds);
    }

    // 7. Parçacık ve bildirimler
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

  void _showTopNotice(String text, Color accentColor, {double duration = 2.4}) {
    _topNotice = VapurTopNotice(
      text: text,
      accentColor: accentColor,
      duration: duration,
    );
  }

  SeagullInstance? _pickHazardCandidateSeagull() {
    final eligible = _seagulls
        .where(
          (g) =>
              g.status == SeagullStatus.flying &&
              !g.targetedByCouple &&
              !g.targetedByRod &&
              g.patienceLeft > 3.2,
        )
        .toList();
    if (eligible.isEmpty) return null;
    return eligible[_rng.nextInt(eligible.length)];
  }

  SeagullInstance? _findSeagullById(int? id) {
    if (id == null) return null;
    for (final g in _seagulls) {
      if (g.id == id) return g;
    }
    return null;
  }

  void _clearHazardsTargeting(int seagullId) {
    if (_rivalCouple.targetSeagullId == seagullId) {
      _cancelRivalCoupleAttack();
    }
    if (_activeRod?.targetSeagullId == seagullId) {
      _activeRod = null;
      _lastHazardEndElapsed = _elapsedTime;
      _rodCooldown = level.rodIntervalSeconds;
    }
  }

  void _loseLife(Offset bannerPos, String text) {
    _combo = 0;
    _lives--;
    lifeLossTracker.record(text);
    _lostLivesCount++;
    _playerSadTimer = 0.85;
    _playerHappyTimer = 0.0;
    _addBanner(bannerPos, text, const Color(0xFFF87171), 1.02);
    if (enableHaptics) {
      HapticFeedback.heavyImpact();
    }
    if (_lives <= 0) {
      _phase = GamePhase.lost;
      _isCharging = false;
      _audioPlayer?.stopWavesAmbience();
      _flushQuestAndServed(completedShift: false);
      notifyListeners();
    }
  }

  /// İsteğe bağlı ödüllü reklam sonrası bölüm başına EN FAZLA 1 kez +1 hak verir.
  bool reviveWithRewardedLife() {
    if (!canUseRewardedRevive) return false;
    _rewardedReviveUsed = true;
    _lives = 1;
    lifeLossTracker.clearActiveBanner();
    _phase = GamePhase.playing;
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _tray.reset();
    _activeRod = null;
    _rivalCouple = RivalCoupleState();
    _simits.removeWhere((s) => s.fromRivalCouple);
    for (final g in _seagulls) {
      g.targetedByRod = false;
      g.targetedByCouple = false;
      if (g.status == SeagullStatus.flying && g.patienceLeft < 3.5) {
        g.patienceLeft = min(g.patienceMax, 4.5);
      }
    }
    _audioPlayer?.startWavesAmbience();
    _addBanner(
      const Offset(195, 310),
      '+1 EKSTRA HAK!',
      const Color(0xFF4ADE80),
      1.15,
    );
    notifyListeners();
    return true;
  }

  void _flushQuestAndServed({required bool completedShift}) {
    final questDelta = _servedCount - _reportedServedToQuest;
    final totalDelta = _servedCount - _reportedServedToTotal;
    if (questDelta > 0) _reportedServedToQuest = _servedCount;
    if (totalDelta > 0) {
      _reportedServedToTotal = _servedCount;
      _progressRepository?.recordServedSimits(totalDelta);
    }
    _progressRepository?.recordDailyQuestProgress(
      servedDelta: questDelta > 0 ? questDelta : 0,
      bestCombo: _bestCombo,
      completedShift: completedShift,
    );
  }

  void _completeVictory() {
    _phase = GamePhase.won;
    _isCharging = false;
    _audioPlayer?.stopWavesAmbience();
    _earnedStars = SharedThrowMechanics.calculateStars(
      lives: _lives,
      score: _score,
      twoStarScore: level.twoStarScore,
      threeStarScore: level.threeStarScore,
    );
    _progressRepository?.saveVapurLevelResult(
      levelNumber: level.levelNumber,
      stars: _earnedStars,
      score: _score,
    );
    _flushQuestAndServed(completedShift: true);
    if (enableHaptics) {
      HapticFeedback.mediumImpact();
    }
    notifyListeners();
  }

  void _spawnSeagull({
    SeagullArchetype? forcedArchetype,
    int? forcedLaneIndex,
  }) {
    // 3 derinlik şeridi (yakın, orta, uzak Boğaz gökyüzü)
    const lanesY = [438.0, 324.0, 212.0];
    final laneIdx = forcedLaneIndex != null
        ? forcedLaneIndex % lanesY.length
        : _rng.nextInt(lanesY.length);
    final laneY = lanesY[laneIdx] + (_rng.nextDouble() - 0.5) * 24;

    SeagullArchetype archetype;
    if (forcedArchetype != null) {
      archetype = forcedArchetype;
    } else {
      // Reis ve Hırsız nadirdir; sahnede aynı anda en fazla 1 Reis ve 1 Hırsız olsun.
      final hasActiveReis = _seagulls.any(
        (g) =>
            g.status == SeagullStatus.flying &&
            g.archetype.type == SeagullType.reis,
      );
      final hasActiveHirsiz = _seagulls.any(
        (g) =>
            g.status == SeagullStatus.flying &&
            g.archetype.type == SeagullType.hirsiz,
      );
      final pool = level.allowedSeagulls.where((a) {
        if (hasActiveReis && a.type == SeagullType.reis) return false;
        if (hasActiveHirsiz && a.type == SeagullType.hirsiz) return false;
        return true;
      }).toList();
      final effectivePool = pool.isEmpty ? level.allowedSeagulls : pool;
      var picked = effectivePool[_rng.nextInt(effectivePool.length)];
      if (picked.type == SeagullType.reis && _rng.nextDouble() > 0.35) {
        final nonReis = effectivePool
            .where((a) => a.type != SeagullType.reis)
            .toList();
        if (nonReis.isNotEmpty) {
          picked = nonReis[_rng.nextInt(nonReis.length)];
        }
      } else if (picked.type == SeagullType.hirsiz &&
          _rng.nextDouble() > 0.32) {
        final nonHirsiz = effectivePool
            .where((a) => a.type != SeagullType.hirsiz)
            .toList();
        if (nonHirsiz.isNotEmpty) {
          picked = nonHirsiz[_rng.nextInt(nonHirsiz.length)];
        }
      }
      archetype = picked;
    }

    final startX =
        68.0 + _rng.nextDouble() * (SharedThrowMechanics.worldWidth - 136.0);
    final dir = _rng.nextBool() ? 1.0 : -1.0;
    final patience =
        archetype.patienceSeconds * (0.92 + _rng.nextDouble() * 0.16);

    if (archetype.type == SeagullType.reis) {
      _reisSpawnedCount++;
      _addBanner(
        Offset(startX, laneY - 26),
        'REİS MARTI GELDİ! (2 simit ister)',
        const Color(0xFFFEF08A),
        1.06,
      );
      _audioPlayer?.playSeagull();
    }

    _seagulls.add(
      SeagullInstance(
        id: _nextSeagullId++,
        archetype: archetype,
        position: Offset(startX, laneY),
        velocity: Offset(dir * archetype.moveSpeed, 0),
        minX: 54.0,
        maxX: SharedThrowMechanics.worldWidth - 54.0,
        baseY: laneY,
        patienceMax: patience,
        patienceLeft: patience,
      ),
    );
  }

  void _spawnBurst(Offset center, int count, {required bool golden}) {
    for (var i = 0; i < count; i++) {
      final ang = _rng.nextDouble() * pi * 2;
      final spd = 30 + _rng.nextDouble() * 90;
      _particles.add(
        SesameParticle(
          position: center,
          velocity: Offset(cos(ang) * spd, sin(ang) * spd - 16),
          life: 0.45 + _rng.nextDouble() * 0.3,
          maxLife: 0.75,
          size: golden
              ? 2.4 + _rng.nextDouble() * 2.0
              : 1.8 + _rng.nextDouble() * 1.5,
          color: golden
              ? (_rng.nextBool()
                    ? const Color(0xFFFDE68A)
                    : const Color(0xFFF59E0B))
              : const Color(0xFFDBEAFE),
        ),
      );
    }
  }

  void _addBanner(Offset pos, String text, Color color, double scale) {
    // Uyarı yazıları üst üste binmesin ve üst gökyüzü bandına/nişana taşmasın.
    var x = pos.dx.clamp(64.0, SharedThrowMechanics.worldWidth - 64.0);
    var y = pos.dy.clamp(92.0, 520.0);
    for (final existing in _banners) {
      if ((existing.position.dx - x).abs() < 95.0 &&
          (existing.position.dy - y).abs() < 24.0) {
        y = max(86.0, existing.position.dy - 24.0);
      }
    }
    if (_banners.length >= 4) {
      _banners.removeAt(0);
    }
    _banners.add(
      FloatingBanner(
        position: Offset(x, y),
        text: text,
        color: color,
        scale: scale,
      ),
    );
  }

  void _resetInternal({required bool startPlaying}) {
    lifeLossTracker.reset();
    _score = 0;
    _lives = SharedThrowMechanics.maxLives;
    _combo = 0;
    _bestCombo = 0;
    _comboLifeBonusGranted = false;
    _servedCount = 0;
    _missedCount = 0;
    _lostLivesCount = 0;
    _earnedStars = 0;
    _rewardedReviveUsed = false;
    _reportedServedToQuest = 0;
    _reportedServedToTotal = 0;
    _coupleBeatsCount = 0;
    _rodRescuesCount = 0;
    _thiefStealsCount = 0;
    _reisSpawnedCount = 0;
    _airCatchesCount = 0;
    _cayciBlockedThrowsCount = 0;
    _childFedCount = 0;
    _catsShooedCount = 0;
    _companionHelpsCount = 0;
    _shiftTimeRemaining = level.shiftDurationSeconds;
    _elapsedTime = 0.0;
    _spawnCooldown = 1.1;
    _coupleCooldown = 4.5;
    _rodCooldown = 5.5;
    _visibilityCooldown = 9.0;
    _passingFerryCooldown = 11.0;
    _goldenSpawnCooldown = 10.5;
    _goldenBuffRemaining = 0.0;
    _nextSimitGolden = false;
    _isBonusRush = false;
    _bonusRushRemaining = 0.0;
    _deckCayciCooldown = 10.5;
    _curiousChildCooldown = 8.5;
    _deckMusicianCooldown = 12.0;
    _deckCatCooldown = 11.5;
    _advisorCooldown = 6.0;
    _dolphinCooldown = 8.5;
    _lastHazardEndElapsed = -10.0;
    _passengerCheerCooldown = 8.0;
    _isCharging = false;
    _isThrowCancelled = false;
    _chargeValue = 0.0;
    _chargeDir = 1;
    _aimAngle = -pi / 2;
    _playerThrowPoseTimer = 0.0;
    _playerHappyTimer = 0.0;
    _playerSadTimer = 0.0;
    _playerSpeech = '';
    _playerSpeechTimer = 0.0;
    _passengerSpeech = '';
    _passengerSpeechTimer = 0.0;
    _tray.reset();
    _seagulls.clear();
    _simits.clear();
    _waterSimits.clear();
    _dolphins.clear();
    _particles.clear();
    _banners.clear();
    _rivalCouple = RivalCoupleState();
    _activeRod = null;
    _activeVisibilityHazard = null;
    _activePassingFerry = null;
    _activeDeckCayci = null;
    _activeCuriousChild = null;
    _activeDeckMusician = null;
    _activeDeckCat = null;
    _advisorUncle = AdvisorUncleState();
    _activeMechanicTutorial = null;
    final activeCompName = _initialCompanionName ?? _loadedCompanionName;
    final activeCompType = _initialCompanionName != null
        ? _initialCompanionType
        : _loadedCompanionType;
    _companion = activeCompName != null
        ? NamedCompanionState(name: activeCompName, type: activeCompType)
        : null;
    _topNotice = null;

    for (var i = 0; i < level.initialSeagulls; i++) {
      _spawnSeagull(forcedLaneIndex: i);
    }

    _phase = startPlaying ? GamePhase.playing : GamePhase.ready;
  }

  VapurHudSnapshot _buildHudSnapshot() {
    return VapurHudSnapshot(
      phase: _phase,
      score: _score,
      lives: _lives,
      combo: _combo,
      displaySeconds: _isBonusRush
          ? _bonusRushRemaining.ceil()
          : _shiftTimeRemaining.ceil(),
      aimAssist: _aimAssist,
      soundEnabled: _soundEnabled,
      earnedStars: _earnedStars,
      servedCount: _servedCount,
      missedCount: _missedCount,
      lostLivesCount: _lostLivesCount,
      bestCombo: _bestCombo,
      levelNumber: level.levelNumber,
      isBonusRush: _isBonusRush,
      activeMechanicTutorial: _activeMechanicTutorial,
    );
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (_disposed) return;
    hudNotifier.value = _buildHudSnapshot();
    super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _audioPlayer?.stopWavesAmbience();
    hudNotifier.dispose();
    super.dispose();
  }
}
