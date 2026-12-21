import 'dart:math';
import 'dart:ui';

import '../mechanics/throw_mechanics.dart';
import '../../ui/features/game/view_models/game_view_model.dart';

/// Semt Pazarı'ndaki 4 giyim tezgahının türü.
enum PazarStallKind {
  salvar, // Sol 1: rengarenk kadın şalvarları
  abiye, // Sol 2: abiye elbiseler
  icCamasiri, // Sağ 1: iç çamaşırı ("İkizlere takke")
  corap, // Sağ 2: çorapçı ("Tanesi 40, üç tanesi 100")
}

/// Semt Pazarı'ndaki tek bir giyim tezgahının sabit yerleşimi, pazarcısı ve el yazısı tabelası.
class PazarStallDefinition {
  const PazarStallDefinition({
    required this.id,
    required this.kind,
    required this.isLeftSide,
    required this.rect,
    required this.signText,
    required this.title,
    required this.awningPrimary,
    required this.awningSecondary,
    required this.singleSpot,
    required this.pairSpots,
    required this.vendorSpot,
    required this.vendorName,
    required this.vendorShirtColor,
    required this.vendorApronColor,
    this.vendorIsFemale = false,
    this.vendorHasMustache = true,
  });

  final int id;
  final PazarStallKind kind;
  final bool isLeftSide;
  final Rect rect;
  final String signText;
  final String title;
  final Color awningPrimary;
  final Color awningSecondary;
  final Offset singleSpot;
  final List<Offset> pairSpots;
  final Offset vendorSpot;
  final String vendorName;
  final Color vendorShirtColor;
  final Color vendorApronColor;
  final bool vendorIsFemale;
  final bool vendorHasMustache;
}

/// Açık pazar yeri yerleşimi: ortada yol, karşılıklı ikişer giyim tezgahı.
class PazarLayout {
  PazarLayout._();

  static const double roadLeft = 114.0;
  static const double roadRight = 276.0;
  static const double roadCenterX = 195.0;

  static const List<PazarStallDefinition> stalls = [
    // Sol 1. tezgah (yakın/ön sol): rengarenk kadın şalvarları
    PazarStallDefinition(
      id: 0,
      kind: PazarStallKind.salvar,
      isLeftSide: true,
      rect: Rect.fromLTWH(10, 344, 102, 134),
      signText: 'Evde aynısından\nkendim kullanıyorum',
      title: 'Şalvar Tezgahı',
      awningPrimary: Color(0xFFD97706),
      awningSecondary: Color(0xFFFEF3C7),
      singleSpot: Offset(128, 404),
      pairSpots: [Offset(128, 376), Offset(128, 428)],
      vendorSpot: Offset(96, 480),
      vendorName: 'Şalvarcı Abla',
      vendorShirtColor: Color(0xFF9D174D),
      vendorApronColor: Color(0xFFFDE68A),
      vendorIsFemale: true,
      vendorHasMustache: false,
    ),
    // Sol 2. tezgah (uzak/arka sol): abiye elbiseler
    PazarStallDefinition(
      id: 1,
      kind: PazarStallKind.abiye,
      isLeftSide: true,
      rect: Rect.fromLTWH(10, 174, 102, 134),
      signText: 'Al giy,\nenişteyi sevindir',
      title: 'Abiye Tezgahı',
      awningPrimary: Color(0xFFBE185D),
      awningSecondary: Color(0xFFFCE7F3),
      singleSpot: Offset(128, 234),
      pairSpots: [Offset(128, 206), Offset(128, 258)],
      vendorSpot: Offset(96, 306),
      vendorName: 'Abiyeci Genç',
      vendorShirtColor: Color(0xFF2563EB),
      vendorApronColor: Color(0xFF1E293B),
      vendorHasMustache: false,
    ),
    // Sağ 1. tezgah (yakın/ön sağ): iç çamaşırı
    PazarStallDefinition(
      id: 2,
      kind: PazarStallKind.icCamasiri,
      isLeftSide: false,
      rect: Rect.fromLTWH(278, 344, 102, 134),
      signText: 'İkizlere\ntakke',
      title: 'İç Çamaşırı',
      awningPrimary: Color(0xFF0284C7),
      awningSecondary: Color(0xFFE0F2FE),
      singleSpot: Offset(262, 404),
      pairSpots: [Offset(262, 376), Offset(262, 428)],
      vendorSpot: Offset(294, 480),
      vendorName: 'Takkeci Abi',
      vendorShirtColor: Color(0xFF0F766E),
      vendorApronColor: Color(0xFFE0F2FE),
      vendorHasMustache: true,
    ),
    // Sağ 2. tezgah (uzak/arka sağ): çorapçı
    PazarStallDefinition(
      id: 3,
      kind: PazarStallKind.corap,
      isLeftSide: false,
      rect: Rect.fromLTWH(278, 174, 102, 134),
      signText: 'Tanesi 40,\nüç tanesi 100',
      title: 'Çorapçı',
      awningPrimary: Color(0xFF15803D),
      awningSecondary: Color(0xFFDCFCE7),
      singleSpot: Offset(262, 234),
      pairSpots: [Offset(262, 206), Offset(262, 258)],
      vendorSpot: Offset(294, 306),
      vendorName: 'Çorapçı Dayı',
      vendorShirtColor: Color(0xFF78350F),
      vendorApronColor: Color(0xFFBBF7D0),
      vendorHasMustache: true,
    ),
  ];
}

enum PazarCustomerKind { stallFront, roadWalker, sideBySide, vendor }

enum PazarCustomerStatus { waiting, served, left }

/// Sevimli ve saygılı pazar teyzesi görünüm paleti.
class PazarTeyzeStyle {
  const PazarTeyzeStyle({
    required this.name,
    required this.scarfColor,
    required this.cardiganColor,
    required this.bagColor,
  });

  final String name;
  final Color scarfColor;
  final Color cardiganColor;
  final Color bagColor;

  static const List<PazarTeyzeStyle> all = [
    PazarTeyzeStyle(
      name: 'Ayşe Teyze',
      scarfColor: Color(0xFFFDE68A),
      cardiganColor: Color(0xFF0F766E),
      bagColor: Color(0xFFD97706),
    ),
    PazarTeyzeStyle(
      name: 'Fatma Teyze',
      scarfColor: Color(0xFFFBCFE8),
      cardiganColor: Color(0xFF7E22CE),
      bagColor: Color(0xFFEA580C),
    ),
    PazarTeyzeStyle(
      name: 'Hatice Teyze',
      scarfColor: Color(0xFFBAE6FD),
      cardiganColor: Color(0xFF1D4ED8),
      bagColor: Color(0xFFB45309),
    ),
    PazarTeyzeStyle(
      name: 'Sevim Teyze',
      scarfColor: Color(0xFFBBF7D0),
      cardiganColor: Color(0xFF9F1239),
      bagColor: Color(0xFF047857),
    ),
  ];
}

/// Pazarda simit bekleyen veya orta yoldan geçen tek bir teyze.
class PazarCustomerInstance {
  PazarCustomerInstance({
    required this.id,
    required this.kind,
    required this.style,
    required this.position,
    required this.patienceMax,
    required this.patienceLeft,
    this.stallId,
    this.slotIndex = 0,
    this.facingLeft = false,
    this.walkSpeed = 0.0,
    this.walkDirY = 1.0,
    this.hitRadius = 32.0,
    this.status = PazarCustomerStatus.waiting,
    this.stateTimer = 0.0,
    this.speech = '',
    this.speechTimer = 0.0,
    this.bobPhase = 0.0,
  });

  final int id;
  final PazarCustomerKind kind;
  final PazarTeyzeStyle style;
  final int? stallId;
  final int slotIndex;
  final bool facingLeft;
  final double walkSpeed;
  final double walkDirY; // +1 aşağı doğru, -1 yukarı doğru
  final double hitRadius;

  Offset position;
  double patienceMax;
  double patienceLeft;
  PazarCustomerStatus status;
  double stateTimer;
  String speech;
  double speechTimer;
  double bobPhase;

  double get patienceRatio =>
      patienceMax > 0 ? (patienceLeft / patienceMax).clamp(0.0, 1.0) : 0.0;

  bool get isUrgent =>
      status == PazarCustomerStatus.waiting && patienceRatio < 0.35;
}

enum ZabitaPhase { warning, passing }

/// 1,5 sn uyarıdan sonra orta yoldan hızla geçen Zabıta engeli.
/// Geçerken simit değerse 1 can gider; bu sırada teyzelerin sabrı yarı hızda azalır.
class ZabitaEvent {
  ZabitaEvent({
    required this.fromTop,
    this.warningRemaining = 1.5,
    this.phase = ZabitaPhase.warning,
    this.hitRadius = 32.0,
    this.speed = 235.0,
    this.hitTriggered = false,
  }) : position = Offset(PazarLayout.roadCenterX, fromTop ? 132.0 : 558.0);

  final bool fromTop;
  double warningRemaining;
  ZabitaPhase phase;
  Offset position;
  final double hitRadius;
  final double speed;
  bool hitTriggered;
  double walkPhase = 0.0;

  bool get isFinished =>
      phase == ZabitaPhase.passing &&
      (fromTop ? position.dy > 576.0 : position.dy < 118.0);
}

enum StreetKidPhase { approaching, shooed, stolen }

/// Simitçinin yanına gelip kovulmazsa 3 simit çalıp seriyi sıfırlayan sokak çocuğu.
/// Üzerine dokunup kovmak atış sayılmaz.
class StreetKidEvent {
  StreetKidEvent({
    required this.fromLeft,
    this.phase = StreetKidPhase.approaching,
    this.stealAmount = 3,
    this.exitTimer = 0.0,
  }) : position = Offset(fromLeft ? 34.0 : 356.0, 622.0),
       targetPos = Offset(fromLeft ? 148.0 : 242.0, 622.0);

  final bool fromLeft;
  Offset position;
  final Offset targetPos;
  StreetKidPhase phase;
  final int stealAmount;
  double exitTimer;
  double walkPhase = 0.0;

  bool get isFinished => phase != StreetKidPhase.approaching && exitTimer <= 0;
}

enum PazarWindPhase { warning, active }

/// 1,5 sn uyarı, 4 sn etki süreli şiddetli rüzgar engeli (atışı yana iter).
class PazarWindEvent {
  PazarWindEvent({
    required this.direction,
    this.strength = 62.0,
    this.warningRemaining = 1.5,
    this.activeRemaining = 4.0,
    this.phase = PazarWindPhase.warning,
  });

  final int direction; // -1 sol, +1 sağ
  final double strength;
  double warningRemaining;
  double activeRemaining;
  PazarWindPhase phase;

  double get signedDrift =>
      phase == PazarWindPhase.active ? direction * strength : 0.0;
}

/// Semt Pazarı Engeli (Sv 3+): "Pazar arabası ayağına çarptı!"
/// Tekerlekli pazar arabası oyuncunun ayağına çarpar, 3 sn nişangâh/güç şaşar (can gitmez!).
enum PazarCartPhase { warning, dazed }

class PazarMarketCartEvent {
  PazarMarketCartEvent({
    required this.fromLeft,
    this.warningRemaining = 1.0,
    this.dazeRemaining = 3.0,
    this.phase = PazarCartPhase.warning,
  });

  final bool fromLeft;
  double warningRemaining;
  double dazeRemaining;
  PazarCartPhase phase;
  double wobblePhase = 0.0;

  double get approachProgress => (1.0 - warningRemaining).clamp(0.0, 1.0);

  double get aimWobbleRadians =>
      phase == PazarCartPhase.dazed ? sin(wobblePhase * 7.8) * 0.34 : 0.0;

  double get chargeWobbleDelta =>
      phase == PazarCartPhase.dazed ? sin(wobblePhase * 10.5) * 0.14 : 0.0;
}

enum PazarCatPhase { entering, waiting, fed, leaving }

/// Zor ve son pazar bölümlerinde uğrayan dost pazar kedisi.
/// Simit verilirse +1 hak (can) kazandırır; beslenmeden giderse ceza yoktur.
class PazarCatEvent {
  PazarCatEvent({
    required this.fromLeft,
    this.waitDuration = 6.5,
    this.hitRadius = 34.0,
  }) : position = Offset(fromLeft ? 124.0 : 266.0, 494.0),
       stopSpot = Offset(fromLeft ? 172.0 : 218.0, 494.0);

  final bool fromLeft;
  final double waitDuration;
  final double hitRadius;
  final Offset stopSpot;

  Offset position;
  PazarCatPhase phase = PazarCatPhase.entering;
  double waitElapsed = 0.0;
  double exitTimer = 0.0;
  double walkPhase = 0.0;

  bool get canReceiveSimit =>
      phase == PazarCatPhase.entering || phase == PazarCatPhase.waiting;

  double get waitRatio => waitDuration > 0
      ? (1.0 - (waitElapsed / waitDuration)).clamp(0.0, 1.0)
      : 0.0;

  bool get isFinished =>
      (phase == PazarCatPhase.fed || phase == PazarCatPhase.leaving) &&
      exitTimer <= 0;
}

/// Semt Pazarı'nda havada parabolik uçan simit.
class PazarFlyingSimit {
  PazarFlyingSimit({
    required this.start,
    required this.target,
    required this.duration,
    required this.peakZ,
    required this.rotationSpeed,
    required this.windDriftX,
    this.progress = 0.0,
    this.rotation = 0.0,
  });

  final Offset start;
  final Offset target;
  final double duration;
  final double peakZ;
  final double rotationSpeed;
  final double windDriftX;
  double progress;
  double rotation;

  Offset get landingPoint => Offset(target.dx + windDriftX, target.dy);

  Offset get groundPosition {
    final t = progress.clamp(0.0, 1.0);
    final x = start.dx + (target.dx - start.dx) * t + windDriftX * t * t;
    final y = start.dy + (target.dy - start.dy) * t;
    return Offset(x, y);
  }

  double get altitude {
    final t = progress.clamp(0.0, 1.0);
    return 4 * peakZ * t * (1 - t);
  }

  Offset get visualPosition {
    final g = groundPosition;
    return Offset(g.dx, g.dy - altitude);
  }

  double get scale => 0.88 + (altitude / max(1.0, peakZ)) * 0.44;
}

class PazarTopNotice {
  PazarTopNotice({
    required this.text,
    required this.accentColor,
    required this.duration,
  }) : remaining = duration;

  final String text;
  final Color accentColor;
  final double duration;
  double remaining;
}

class PazarHudSnapshot {
  const PazarHudSnapshot({
    required this.phase,
    required this.score,
    required this.lives,
    required this.combo,
    required this.displaySeconds,
    required this.aimAssist,
    required this.soundEnabled,
    required this.earnedStars,
    required this.servedCount,
    required this.traySimits,
    required this.isZabitaActive,
    required this.isWindWarning,
    required this.isWindActive,
    required this.windDirection,
    required this.hasStreetKid,
    required this.topNoticeText,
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
  final int traySimits;
  final bool isZabitaActive;
  final bool isWindWarning;
  final bool isWindActive;
  final int windDirection;
  final bool hasStreetKid;
  final String topNoticeText;

  double get comboMultiplier => SharedThrowMechanics.comboMultiplier(combo);

  @override
  bool operator ==(Object other) {
    return other is PazarHudSnapshot &&
        other.phase == phase &&
        other.score == score &&
        other.lives == lives &&
        other.combo == combo &&
        other.displaySeconds == displaySeconds &&
        other.aimAssist == aimAssist &&
        other.soundEnabled == soundEnabled &&
        other.earnedStars == earnedStars &&
        other.servedCount == servedCount &&
        other.traySimits == traySimits &&
        other.isZabitaActive == isZabitaActive &&
        other.isWindWarning == isWindWarning &&
        other.isWindActive == isWindActive &&
        other.windDirection == windDirection &&
        other.hasStreetKid == hasStreetKid &&
        other.topNoticeText == topNoticeText;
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
    traySimits,
    isZabitaActive,
    isWindWarning,
    isWindActive,
    windDirection,
    hasStreetKid,
    topNoticeText,
  );
}
