import 'dart:math';
import 'dart:ui';

/// Kadıköy-Beşiktaş hattındaki 5 martı türü.
enum SeagullType { acemi, obur, hizli, hirsiz, reis }

/// Bir martı türünün sabit özellikleri.
class SeagullArchetype {
  const SeagullArchetype({
    required this.type,
    required this.name,
    required this.description,
    required this.patienceSeconds,
    required this.basePoints,
    required this.moveSpeed,
    required this.simitsRequired,
    required this.canStealSimit,
    required this.scale,
    required this.wingTint,
    required this.beakColor,
  });

  final SeagullType type;
  final String name;
  final String description;
  final double patienceSeconds;
  final int basePoints;
  final double moveSpeed;
  final int simitsRequired;
  final bool canStealSimit;
  final double scale;
  final Color wingTint;
  final Color beakColor;
}

class SeagullCatalog {
  SeagullCatalog._();

  static const SeagullArchetype acemi = SeagullArchetype(
    type: SeagullType.acemi,
    name: 'Acemi Martı',
    description: 'Yavaş süzülür, sabırlıdır',
    patienceSeconds: 13.5,
    basePoints: 100,
    moveSpeed: 20.0,
    simitsRequired: 1,
    canStealSimit: false,
    scale: 1.0,
    wingTint: Color(0xFF94A3B8),
    beakColor: Color(0xFFF59E0B),
  );

  static const SeagullArchetype obur = SeagullArchetype(
    type: SeagullType.obur,
    name: 'Obur Martı',
    description: 'Çabuk sabırsızlanır, yüksek puan verir',
    patienceSeconds: 7.5,
    basePoints: 180,
    moveSpeed: 26.0,
    simitsRequired: 1,
    canStealSimit: false,
    scale: 1.18,
    wingTint: Color(0xFF64748B),
    beakColor: Color(0xFFEA580C),
  );

  static const SeagullArchetype hizli = SeagullArchetype(
    type: SeagullType.hizli,
    name: 'Hızlı Martı',
    description: 'Boğaz rüzgarında hızla süzülür',
    patienceSeconds: 9.8,
    basePoints: 145,
    moveSpeed: 56.0,
    simitsRequired: 1,
    canStealSimit: false,
    scale: 0.94,
    wingTint: Color(0xFF475569),
    beakColor: Color(0xFFFBBF24),
  );

  static const SeagullArchetype hirsiz = SeagullArchetype(
    type: SeagullType.hirsiz,
    name: 'Hırsız Martı',
    description: 'Başka martıya atılan simidi havada kapabilir!',
    patienceSeconds: 10.5,
    basePoints: 165,
    moveSpeed: 42.0,
    simitsRequired: 1,
    canStealSimit: true,
    scale: 1.02,
    wingTint: Color(0xFF334155),
    beakColor: Color(0xFFDC2626),
  );

  static const SeagullArchetype reis = SeagullArchetype(
    type: SeagullType.reis,
    name: 'Reis Martı',
    description: 'Nadir ve iri — 2 simit ulaştırırsan +1 Can verir!',
    patienceSeconds: 14.5,
    basePoints: 320,
    moveSpeed: 30.0,
    simitsRequired: 2,
    canStealSimit: false,
    scale: 1.32,
    wingTint: Color(0xFF1E293B),
    beakColor: Color(0xFFD97706),
  );

  static const List<SeagullArchetype> all = [acemi, obur, hizli, hirsiz, reis];
}

enum SeagullStatus { flying, fed, fled, hooked, takenByCouple }

/// Vapur arkasında süzülen tek bir martı örneği.
class SeagullInstance {
  SeagullInstance({
    required this.id,
    required this.archetype,
    required this.position,
    required this.velocity,
    required this.minX,
    required this.maxX,
    required this.baseY,
    required this.patienceMax,
    required this.patienceLeft,
    this.hitRadius = 38.0,
    this.shadowOffsetY = 30.0,
    this.status = SeagullStatus.flying,
    this.simitsReceived = 0,
    this.wingPhase = 0.0,
    this.stateTimer = 0.0,
    this.targetedByCouple = false,
    this.targetedByRod = false,
    this.stealCooldown = 0.0,
    this.isDashingToSteal = false,
    this.stealDashTarget,
  });

  final int id;
  final SeagullArchetype archetype;
  Offset position;
  Offset velocity;
  final double minX;
  final double maxX;
  final double baseY;
  double patienceMax;
  double patienceLeft;
  final double hitRadius;
  final double shadowOffsetY;

  SeagullStatus status;
  int simitsReceived;
  double wingPhase;
  double stateTimer;
  bool targetedByCouple;
  bool targetedByRod;
  double stealCooldown;
  bool isDashingToSteal;
  Offset? stealDashTarget;

  /// Martının altındaki hedef gölgesi noktası (oyuncunun nişan referansı).
  Offset get targetShadowCenter =>
      Offset(position.dx, position.dy + shadowOffsetY);

  double get patienceRatio =>
      patienceMax > 0 ? (patienceLeft / patienceMax).clamp(0.0, 1.0) : 0.0;

  bool get isUrgent => status == SeagullStatus.flying && patienceRatio < 0.35;

  int get simitsRemaining => (archetype.simitsRequired - simitsReceived).clamp(
    0,
    archetype.simitsRequired,
  );
}

enum RivalCouplePhase { idle, preparing, throwing, cooldown }

/// Oyuncunun yanında martılara simit atan yetişkin rakip çift.
class RivalCoupleState {
  RivalCoupleState({this.position = const Offset(312, 622)});

  final Offset position;
  RivalCouplePhase phase = RivalCouplePhase.idle;
  int? targetSeagullId;
  double timer = 0.0;
  double prepareDuration = 1.75;
  double windupProgress = 0.0; // 0..1 hazırlanma hareketi
  String speech = '';
  double speechTimer = 0.0;
}

enum FishingRodPhase { warning, pulling }

/// Rakip Çift ve Olta ilk kez çıktığında gösterilen kısa öğretici türü.
enum VapurMechanicTutorial { rivalCouple, fishingRod }

/// Ekranın sağından veya solundan uzanan olta engeli (çizgi film tarzı, kansız).
class FishingRodEvent {
  FishingRodEvent({
    required this.fromRight,
    required this.targetSeagullId,
    this.warningRemaining = 1.5,
    this.phase = FishingRodPhase.warning,
    this.pullProgress = 0.0,
  });

  final bool fromRight;
  final int targetSeagullId;
  double warningRemaining;
  FishingRodPhase phase;
  double pullProgress; // 0..1 martıyı ekrandan çekme animasyonu
}

/// Vapurda havada süzülen simit (oyuncudan veya rakip çiftten).
class VapurFlyingSimit {
  VapurFlyingSimit({
    required this.start,
    required this.target,
    required this.duration,
    required this.peakZ,
    required this.rotationSpeed,
    required this.windDriftX,
    this.fromRivalCouple = false,
    this.isGolden = false,
    this.rivalTargetSeagullId,
    this.intendedTargetSeagullId,
    this.aimedAtThief = false,
    this.progress = 0.0,
    this.rotation = 0.0,
  });

  final Offset start;
  final Offset target;
  final double duration;
  final double peakZ;
  final double rotationSpeed;
  final double windDriftX;
  final bool fromRivalCouple;
  final bool isGolden;
  final int? rivalTargetSeagullId;
  final int? intendedTargetSeagullId;
  final bool aimedAtThief;
  double progress;
  double rotation;

  Offset get landingPoint => Offset(target.dx + windDriftX, target.dy);

  Offset get groundPosition {
    final t = progress.clamp(0.0, 1.0);
    return Offset(
      start.dx + (target.dx - start.dx) * t + windDriftX * t * t,
      start.dy + (target.dy - start.dy) * t,
    );
  }

  double get currentZ {
    final t = progress.clamp(0.0, 1.0);
    return 4.0 * peakZ * t * (1.0 - t);
  }

  /// Havadaki görsel merkez konumu ("Havada kaptı!" çarpışma hesabı için).
  Offset get visualPosition {
    final gp = groundPosition;
    return Offset(gp.dx, gp.dy - currentZ * 0.58);
  }
}

/// Iskalanıp denize düşen simidi kapan görsel su canlısı.
enum WaterCritterType { duck, fish }

/// Suda yüzen ıskalanmış simit ve onu kapan ördek/balık (yalnızca görsel).
class FloatingWaterSimit {
  FloatingWaterSimit({
    required this.position,
    required this.critterType,
    required this.approachFromRight,
    this.age = 0.0,
    this.maxAge = 2.6,
    this.snatched = false,
    this.isGolden = false,
  });

  final Offset position;
  final WaterCritterType critterType;
  final bool approachFromRight;
  double age;
  final double maxAge;
  bool snatched;
  final bool isGolden;

  /// 0..1 canlının simide yaklaşma ilerlemesi (0.65 sn'de gelmeye başlar, 1.65 sn'de kapar).
  double get critterApproachProgress => ((age - 0.55) / 1.1).clamp(0.0, 1.0);

  /// 0..1 kaptıktan sonra uzaklaşma/kaybolma ilerlemesi.
  double get exitProgress => ((age - 1.65) / (maxAge - 1.65)).clamp(0.0, 1.0);
}

/// Görüşü kısa süre azaltan Boğaz hava/köprü olayı.
enum VisibilityHazardType { fog, bridgeShadow }

class VisibilityHazardEvent {
  VisibilityHazardEvent({
    required this.type,
    this.duration = 5.0,
    this.elapsed = 0.0,
  });

  final VisibilityHazardType type;
  final double duration;
  double elapsed;

  bool get isFinished => elapsed >= duration;

  /// Yumuşak giriş ve çıkışlı 0..1 yoğunluk (0.8 sn giriş, 1.0 sn çıkış).
  double get intensity {
    if (elapsed < 0.8) return (elapsed / 0.8).clamp(0.0, 1.0);
    if (elapsed > duration - 1.0) {
      return ((duration - elapsed) / 1.0).clamp(0.0, 1.0);
    }
    return 1.0;
  }

  /// Köprü gölgesi için üstten alta tarama ilerlemesi (0..1).
  double get sweepProgress => (elapsed / duration).clamp(0.0, 1.0);
}

/// Karşıdan geçen vapur: düdük ve dalgayla nişanı kısa süre sallar.
class PassingFerryEvent {
  PassingFerryEvent({
    required this.fromRight,
    this.warningDuration = 0.8,
    this.wakeDuration = 3.0,
    this.duration = 4.6,
    this.elapsed = 0.0,
    this.hornPlayed = false,
  });

  final bool fromRight;
  final double warningDuration;
  final double wakeDuration;
  final double duration;
  double elapsed;
  bool hornPlayed;

  bool get isFinished => elapsed >= duration;
  bool get isWarning => elapsed < warningDuration;
  bool get isWaking =>
      elapsed >= warningDuration && elapsed < warningDuration + wakeDuration;

  /// 0..1 vapurun yatay geçiş oranı.
  double get progress => (elapsed / duration).clamp(0.0, 1.0);

  /// Vapurun dalga etkisi: 0.8 sn düdük uyarısının ardından tam 3.0 sn güçlü sallantı!
  double get wakeStrength {
    if (!isWaking) return 0.0;
    final t = elapsed - warningDuration;
    if (t < 0.25) return (t / 0.25).clamp(0.0, 1.0);
    if (t > wakeDuration - 0.45) {
      return ((wakeDuration - t) / 0.45).clamp(0.0, 1.0);
    }
    return 1.0;
  }

  /// Diğer bölümlerdeki (Hamam, Piknik, Düğün, Mahalle Maçı, Asker Uğurlaması)
  /// nişangâh kaydıran engellerle birebir aynı süre ve şiddette açı salınımı.
  double get aimWobbleRadians {
    final w = wakeStrength;
    if (w <= 0.0) return 0.0;
    final t = elapsed - warningDuration;
    return sin(t * 7.8) * 0.30 * (0.45 + 0.55 * w);
  }

  /// Aynı dalga süresince güç doldurma çubuğunda da hissedilir salınım.
  double get chargeWobbleDelta {
    final w = wakeStrength;
    if (w <= 0.0) return 0.0;
    final t = elapsed - warningDuration;
    return sin(t * 10.2) * 0.12 * (0.45 + 0.55 * w);
  }
}

/// Üst gökyüzü bandında (martıları ve nişanı kapatmadan) gösterilen tek satır uyarı.
class VapurTopNotice {
  VapurTopNotice({
    required this.text,
    required this.accentColor,
    required this.duration,
  }) : remaining = duration;

  final String text;
  final Color accentColor;
  final double duration;
  double remaining;
}

/// Aşama 2: "Tost, ayran, çay!" diye atış yolundan geçen vapur çaycısı.
class DeckCayciEvent {
  DeckCayciEvent({
    required this.fromRight,
    this.duration = 4.2,
    this.elapsed = 0.0,
    this.blockedThrows = 0,
  });

  final bool fromRight;
  final double duration;
  double elapsed;
  int blockedThrows;

  bool get isFinished => elapsed >= duration;
  double get progress => (elapsed / duration).clamp(0.0, 1.0);

  /// Çaycının güverte korkuluğu boyunca güncel konumu (atış yolu y=556).
  Offset positionForWidth(double worldWidth) {
    final p = progress;
    final x = fromRight
        ? (worldWidth + 30) - p * (worldWidth + 60)
        : -30 + p * (worldWidth + 60);
    return Offset(x, 556.0);
  }
}

/// Aşama 2: Simit isteyen meraklı çocuk (verirsen bonus, vermezsen ceza yok).
class CuriousChildEvent {
  CuriousChildEvent({
    this.position = const Offset(112, 578),
    this.duration = 8.5,
    this.elapsed = 0.0,
    this.fed = false,
    this.happyTimer = 0.0,
  });

  final Offset position;
  final double duration;
  double elapsed;
  bool fed;
  double happyTimer;

  bool get isFinished => fed ? happyTimer <= 0 : elapsed >= duration;
  double get patienceRatio =>
      duration > 0 ? (1.0 - elapsed / duration).clamp(0.0, 1.0) : 0.0;
}

/// Aşama 2: Çaldığı sürede seri puanını artıran sokak müzisyeni.
class DeckMusicianEvent {
  DeckMusicianEvent({
    this.position = const Offset(48, 612),
    this.duration = 9.0,
    this.elapsed = 0.0,
  });

  final Offset position;
  final double duration;
  double elapsed;

  bool get isFinished => elapsed >= duration;
  double get remaining => (duration - elapsed).clamp(0.0, duration);
}

/// Aşama 2: Simit tepsisine yaklaşan güverte kedisi (dokunarak kovalanır, atış sayılmaz).
enum DeckCatPhase { approaching, shooed, snatched }

class DeckCatEvent {
  DeckCatEvent({
    required this.position,
    required this.targetTrayPos,
    this.phase = DeckCatPhase.approaching,
    this.exitTimer = 0.0,
    this.walkPhase = 0.0,
  });

  Offset position;
  final Offset targetTrayPos;
  DeckCatPhase phase;
  double exitTimer;
  double walkPhase;

  bool get isFinished =>
      (phase == DeckCatPhase.shooed || phase == DeckCatPhase.snatched) &&
      exitTimer <= 0;
}

/// Aşama 2: Duruma uygun ipucu veren akıl veren amca.
class AdvisorUncleState {
  AdvisorUncleState({this.position = const Offset(348, 616)});

  final Offset position;
  String tip = '';
  double tipTimer = 0.0;

  bool get hasActiveTip => tip.isNotEmpty && tipTimer > 0;
}

/// Aşama 3: Vapur hava durumu (10 ana bölüm açık; 2 isteğe bağlı özel bölüm yağmur/kar).
enum VapurWeather { clear, rain, snow }

/// Aşama 3: Ara sıra Boğaz'da kavis çizerek zıplayan yunus (yalnızca görsel).
class DolphinJumpEvent {
  DolphinJumpEvent({
    required this.startX,
    required this.baseY,
    required this.movingRight,
    this.duration = 2.0,
    this.elapsed = 0.0,
  });

  final double startX;
  final double baseY;
  final bool movingRight;
  final double duration;
  double elapsed;

  bool get isFinished => elapsed >= duration;
  double get progress => (elapsed / duration).clamp(0.0, 1.0);
}

/// Kadıköy-Beşiktaş vapurundaki tek bir bölümün tanımı.
class VapurLevelDefinition {
  const VapurLevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.maxConcurrentSeagulls,
    required this.initialSeagulls,
    required this.spawnIntervalSeconds,
    required this.speedMultiplier,
    required this.allowedSeagulls,
    required this.hasRivalCouple,
    required this.hasFishingRod,
    required this.boatSwayStrength,
    required this.windStrength,
    required this.isSunset,
    required this.bosphorusProgress,
    required this.threeStarScore,
    required this.twoStarScore,
    required this.isPilotReady,
    this.coupleIntervalSeconds = 11.0,
    this.rodIntervalSeconds = 13.0,
    this.pairedSpawn = false,
    this.hasVisibilityHazard = false,
    this.hasPassingFerry = false,
    this.hasGoldenSimit = false,
    this.hasBonusRush = true,
    this.hasDeckCayci = false,
    this.hasCuriousChild = false,
    this.hasDeckMusician = false,
    this.hasDeckCat = false,
    this.hasAdvisorUncle = false,
    this.weather = VapurWeather.clear,
    this.isSpecialOptional = false,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final double shiftDurationSeconds;
  final int maxConcurrentSeagulls;
  final int initialSeagulls;
  final double spawnIntervalSeconds;
  final double speedMultiplier;
  final List<SeagullArchetype> allowedSeagulls;
  final bool hasRivalCouple;
  final bool hasFishingRod;
  final double boatSwayStrength;
  final double windStrength;
  final bool isSunset;

  /// 0.0 = Kadıköy İskelesi, 0.5 = Kız Kulesi, 1.0 = Beşiktaş Yanaşma
  final double bosphorusProgress;
  final int threeStarScore;
  final int twoStarScore;

  /// Tüm 10 bölüm aktiftir.
  final bool isPilotReady;
  final double coupleIntervalSeconds;
  final double rodIntervalSeconds;
  final bool pairedSpawn;

  /// Aşama 1 kademeli mekanikler (1–2. bölümler sade kalır).
  final bool hasVisibilityHazard;
  final bool hasPassingFerry;
  final bool hasGoldenSimit;
  final bool hasBonusRush;

  /// Aşama 2 güverte karakterleri (1–2. bölümler sade kalır).
  final bool hasDeckCayci;
  final bool hasCuriousChild;
  final bool hasDeckMusician;
  final bool hasDeckCat;
  final bool hasAdvisorUncle;

  /// Aşama 3 hava durumu ve isteğe bağlı özel bölüm bayrağı.
  final VapurWeather weather;
  final bool isSpecialOptional;
}
