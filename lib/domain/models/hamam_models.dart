import 'dart:math';
import 'dart:ui';

import '../mechanics/throw_mechanics.dart';
import '../../ui/features/game/view_models/game_view_model.dart';

/// Hamam revak çemberindeki tek bir mermer sütunun perspektif geometrisi.
class HamamColumnDefinition {
  const HamamColumnDefinition({
    required this.x,
    required this.capitalY,
    required this.baseY,
    required this.width,
  });

  final double x;
  final double capitalY;
  final double baseY;
  final double width;

  Offset get capital => Offset(x, capitalY);
  Offset get base => Offset(x, baseY);
}

/// Hamamdaki tek bir mermer kurnanın konumu, bağlı olduğu iki sütun ve 1–2 kişilik oturma noktaları.
class HamamKurnaDefinition {
  const HamamKurnaDefinition({
    required this.id,
    required this.leftColIndex,
    required this.rightColIndex,
    required this.angleRadians,
    required this.kurnaPos,
    required this.singleSeat,
    required this.pairSeats,
    required this.isLeftSide,
    this.isTopArch = false,
  });

  final int id;

  /// Bu kurna kabinini çerçeveleyen sol ve sağ mermer sütun indeksleri (`HamamLayout.columns`).
  final int leftColIndex;
  final int rightColIndex;

  /// Yuvarlak hamam merkezinden bu mermer kabine uzanan açı (radyan).
  final double angleRadians;
  final Offset kurnaPos;
  final Offset singleSeat;
  final List<Offset> pairSeats;
  final bool isLeftSide;
  final bool isTopArch;
}

/// Klasik kubbeli, sütunlu revaklı ve ortasında sekizgen mermer havuzlu Türk Hamamı geometrisi.
/// Tek mimari geometri: 6 mermer sütun yarım daire revak oluşturur, 5 kemer açıklığının
/// HER BİRİNİN TAM ORTASINDA kendi mermer kabiniyle 1 kurna yer alır; merkezde sekizgen havuz bulunur.
class HamamLayout {
  HamamLayout._();

  static const Offset rotundaCenter = Offset(195, 430);
  static const double poolRadiusX = 70.0;
  static const double poolRadiusY = 48.0;
  static const Offset poolCenter = rotundaCenter;
  static const Rect poolRect = Rect.fromLTWH(
    195 - poolRadiusX,
    430 - poolRadiusY,
    poolRadiusX * 2,
    poolRadiusY * 2,
  );

  /// Soldan sağa 6 orantılı mermer sütun (gerçek eliptik zemin çemberi + dengeli yükseklik/kalınlık oranı).
  static const List<HamamColumnDefinition> columns = [
    HamamColumnDefinition(x: 17, capitalY: 130, baseY: 438, width: 25),
    HamamColumnDefinition(x: 64, capitalY: 158, baseY: 331, width: 16),
    HamamColumnDefinition(x: 146, capitalY: 174, baseY: 293, width: 12),
    HamamColumnDefinition(x: 244, capitalY: 174, baseY: 293, width: 12),
    HamamColumnDefinition(x: 326, capitalY: 158, baseY: 331, width: 16),
    HamamColumnDefinition(x: 373, capitalY: 130, baseY: 438, width: 25),
  ];

  static const List<HamamKurnaDefinition> kurnas = [
    // 0: Sol ön kemer kabini — C0(17,438) ve C1(64,331) tam ortasında!
    HamamKurnaDefinition(
      id: 0,
      leftColIndex: 0,
      rightColIndex: 1,
      angleRadians: 3.12,
      kurnaPos: Offset(42, 388),
      singleSeat: Offset(74, 404),
      pairSeats: [Offset(68, 378), Offset(76, 432)],
      isLeftSide: true,
    ),
    // 1: Sağ ön kemer kabini — C4(326,331) ve C5(373,438) tam ortasında!
    HamamKurnaDefinition(
      id: 1,
      leftColIndex: 4,
      rightColIndex: 5,
      angleRadians: 0.02,
      kurnaPos: Offset(348, 388),
      singleSeat: Offset(316, 404),
      pairSeats: [Offset(322, 378), Offset(314, 432)],
      isLeftSide: false,
    ),
    // 2: Sol arka kemer kabini — C1(64,331) ve C2(146,293) tam ortasında!
    HamamKurnaDefinition(
      id: 2,
      leftColIndex: 1,
      rightColIndex: 2,
      angleRadians: -2.35,
      kurnaPos: Offset(102, 312),
      singleSeat: Offset(114, 338),
      pairSeats: [Offset(92, 344), Offset(132, 322)],
      isLeftSide: true,
    ),
    // 3: Sağ arka kemer kabini — C3(244,293) ve C4(326,331) tam ortasında!
    HamamKurnaDefinition(
      id: 3,
      leftColIndex: 3,
      rightColIndex: 4,
      angleRadians: -0.79,
      kurnaPos: Offset(288, 312),
      singleSeat: Offset(276, 338),
      pairSeats: [Offset(298, 344), Offset(258, 322)],
      isLeftSide: false,
    ),
    // 4: Arka orta ana kemer kabini — C2(146,293) ve C3(244,293) tam ortasında (yıldız madalyon altı)!
    HamamKurnaDefinition(
      id: 4,
      leftColIndex: 2,
      rightColIndex: 3,
      angleRadians: -1.5708,
      kurnaPos: Offset(195, 290),
      singleSeat: Offset(195, 318),
      pairSeats: [Offset(170, 318), Offset(220, 318)],
      isLeftSide: true,
      isTopArch: true,
    ),
  ];

  static bool isInsidePool(Offset pt) {
    final nx = (pt.dx - poolCenter.dx) / (poolRadiusX - 6.0);
    final ny = (pt.dy - poolCenter.dy) / (poolRadiusY - 6.0);
    return (nx * nx + ny * ny) <= 1.0;
  }
}

/// Hamamdaki yetişkin erkek müşteri tipleri (genç, orta yaşlı, yaşlı — tümü yetişkin!).
enum HamamAgeGroup { youngAdult, middleAged, elder }

enum HamamFacialHair { none, trimmedMustache, walrusMustache, fullBeard }

class HamamAdultProfile {
  const HamamAdultProfile({
    required this.name,
    required this.ageGroup,
    required this.skinColor,
    required this.hairColor,
    required this.isBalding,
    required this.facialHair,
    required this.bodyWidthScale,
    required this.pestemalPrimary,
    required this.pestemalStripe,
  });

  final String name;
  final HamamAgeGroup ageGroup;
  final Color skinColor;
  final Color hairColor;
  final bool isBalding;
  final HamamFacialHair facialHair;
  final double bodyWidthScale;
  final Color pestemalPrimary;
  final Color pestemalStripe;

  static const List<HamamAdultProfile> all = [
    HamamAdultProfile(
      name: 'Kerem Bey',
      ageGroup: HamamAgeGroup.youngAdult,
      skinColor: Color(0xFFF3C5A2),
      hairColor: Color(0xFF292524),
      isBalding: false,
      facialHair: HamamFacialHair.none,
      bodyWidthScale: 0.96,
      pestemalPrimary: Color(0xFFB91C1C),
      pestemalStripe: Color(0xFFFEF3C7),
    ),
    HamamAdultProfile(
      name: 'Orhan Abi',
      ageGroup: HamamAgeGroup.middleAged,
      skinColor: Color(0xFFEAB68F),
      hairColor: Color(0xFF3F2312),
      isBalding: false,
      facialHair: HamamFacialHair.walrusMustache,
      bodyWidthScale: 1.12,
      pestemalPrimary: Color(0xFF1D4ED8),
      pestemalStripe: Color(0xFFDBEAFE),
    ),
    HamamAdultProfile(
      name: 'Hakkı Amca',
      ageGroup: HamamAgeGroup.elder,
      skinColor: Color(0xFFF5C9A8),
      hairColor: Color(0xFFE5E7EB),
      isBalding: true,
      facialHair: HamamFacialHair.walrusMustache,
      bodyWidthScale: 1.08,
      pestemalPrimary: Color(0xFF0F766E),
      pestemalStripe: Color(0xFFCCFBF1),
    ),
    HamamAdultProfile(
      name: 'Selim Bey',
      ageGroup: HamamAgeGroup.middleAged,
      skinColor: Color(0xFFDFAA82),
      hairColor: Color(0xFF1F2937),
      isBalding: true,
      facialHair: HamamFacialHair.fullBeard,
      bodyWidthScale: 1.15,
      pestemalPrimary: Color(0xFF9F1239),
      pestemalStripe: Color(0xFFFFE4E6),
    ),
    HamamAdultProfile(
      name: 'Emre',
      ageGroup: HamamAgeGroup.youngAdult,
      skinColor: Color(0xFFF6CBAE),
      hairColor: Color(0xFF5C3A21),
      isBalding: false,
      facialHair: HamamFacialHair.trimmedMustache,
      bodyWidthScale: 0.94,
      pestemalPrimary: Color(0xFF15803D),
      pestemalStripe: Color(0xFFDCFCE7),
    ),
    HamamAdultProfile(
      name: 'Rıza Dede',
      ageGroup: HamamAgeGroup.elder,
      skinColor: Color(0xFFEEC19E),
      hairColor: Color(0xFFF3F4F6),
      isBalding: false,
      facialHair: HamamFacialHair.fullBeard,
      bodyWidthScale: 1.02,
      pestemalPrimary: Color(0xFF7C2D12),
      pestemalStripe: Color(0xFFFEF3C7),
    ),
  ];
}

enum HamamBatherStatus { waiting, served, left }

/// Kurnalarda oturan veya havuzda yüzen yetişkin hamam müşterisi.
class HamamBatherInstance {
  HamamBatherInstance({
    required this.id,
    required this.profile,
    required this.position,
    required this.patienceMax,
    required this.patienceLeft,
    this.kurnaId,
    this.seatSlot = 0,
    this.isSwimmer = false,
    this.swimDirX = 1.0,
    this.swimSpeed = 36.0,
    this.hitRadius = 30.0,
    this.status = HamamBatherStatus.waiting,
    this.stateTimer = 0.0,
    this.speech = '',
    this.speechTimer = 0.0,
  });

  final int id;
  final HamamAdultProfile profile;
  final int? kurnaId;
  final int seatSlot;
  final bool isSwimmer;
  double swimDirX;
  final double swimSpeed;
  final double hitRadius;

  Offset position;
  double patienceMax;
  double patienceLeft;
  HamamBatherStatus status;
  double stateTimer;
  String speech;
  double speechTimer;
  double animPhase = 0.0;
  double swimElapsed = 0.0;
  double swimDuration = 8.5;

  double get patienceRatio =>
      patienceMax > 0 ? (patienceLeft / patienceMax).clamp(0.0, 1.0) : 0.0;

  double get swimRatio => swimDuration > 0
      ? (1.0 - (swimElapsed / swimDuration)).clamp(0.0, 1.0)
      : 0.0;

  bool get isUrgent =>
      !isSwimmer && status == HamamBatherStatus.waiting && patienceRatio < 0.35;
}

/// Havuza düşüp yüzen ıska simit ("Simit banyo yaptı!").
class PoolFloatingSimit {
  PoolFloatingSimit({required this.position, this.life = 2.6}) : maxLife = life;

  final Offset position;
  final double maxLife;
  double life;
}

enum SoapSlipPhase { warning, slipping }

/// ENGEL 1 — SABUN: 1 sn önceden görünür, basılınca 3 sn denge bozulur (atış yine yapılabilir).
class SoapSlipEvent {
  SoapSlipEvent({
    this.warningRemaining = 1.0,
    this.slipRemaining = 3.0,
    this.phase = SoapSlipPhase.warning,
  });

  double warningRemaining;
  double slipRemaining;
  SoapSlipPhase phase;
  double wobblePhase = 0.0;

  double get aimWobbleRadians =>
      phase == SoapSlipPhase.slipping ? sin(wobblePhase * 7.8) * 0.34 : 0.0;

  double get chargeWobbleDelta =>
      phase == SoapSlipPhase.slipping ? sin(wobblePhase * 10.5) * 0.14 : 0.0;
}

enum PestemalPhase { warning, covered }

/// ENGEL 2 — PEŞTEMAL: 1 sn işaret sonrası yedek peştemal ekranı kapatır.
/// Aşağı kaydırınca açılır (atış sayılmaz!), yoksa 3 sn sonra düşer.
/// Kapalıyken süre ve sabır yarı hızda akar!
class FlyingPestemalEvent {
  FlyingPestemalEvent({
    this.warningRemaining = 1.0,
    this.coverRemaining = 3.0,
    this.phase = PestemalPhase.warning,
  });

  double warningRemaining;
  double coverRemaining;
  PestemalPhase phase;
  double swipeOffsetY = 0.0;
}

enum TellakPhase { warning, passing }

/// ENGEL 3 — TELLAK: "Destuuur!" ile 1,5 sn önceden haber verir, ekrandan geçer.
/// Simit değerse 1 can gider.
class TellakEvent {
  TellakEvent({
    required this.fromLeft,
    this.laneY = 528.0,
    this.warningRemaining = 1.5,
    this.phase = TellakPhase.warning,
    this.speed = 132.0,
    this.hitRadius = 31.0,
  }) : position = Offset(fromLeft ? -26.0 : 416.0, laneY);

  final bool fromLeft;
  final double laneY;
  double warningRemaining;
  TellakPhase phase;
  Offset position;
  final double speed;
  final double hitRadius;
  double walkPhase = 0.0;
  bool wasHit = false;

  bool get isFinished =>
      phase == TellakPhase.passing &&
      (fromLeft ? position.dx > 418.0 : position.dx < -28.0);
}

/// EKSTRA CAN — HAMAM AĞASI: Tellak geçerken ortada kalp işaretiyle dolaşır.
/// Simit verilirse +1 can (5 candaysa +250 bonus). Her geçişte 1 kez, kaçırmanın cezası yok.
class HamamAgasiEvent {
  HamamAgasiEvent({required this.fromLeft, this.hitRadius = 32.0})
    : position = Offset(fromLeft ? 138.0 : 252.0, 352.0);

  final bool fromLeft;
  final double hitRadius;
  Offset position;
  bool fed = false;
  double speechTimer = 0.0;
  double animPhase = 0.0;
  double dirX = 1.0;
}

/// Türk Hamamı'nda havada parabolik uçan simit.
class HamamFlyingSimit {
  HamamFlyingSimit({
    required this.start,
    required this.target,
    required this.duration,
    required this.peakZ,
    required this.rotationSpeed,
    this.progress = 0.0,
    this.rotation = 0.0,
  });

  final Offset start;
  final Offset target;
  final double duration;
  final double peakZ;
  final double rotationSpeed;
  double progress;
  double rotation;

  Offset get landingPoint => target;

  Offset get groundPosition {
    final t = progress.clamp(0.0, 1.0);
    return Offset(
      start.dx + (target.dx - start.dx) * t,
      start.dy + (target.dy - start.dy) * t,
    );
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

class HamamTopNotice {
  HamamTopNotice({
    required this.text,
    required this.accentColor,
    required this.duration,
  }) : remaining = duration;

  final String text;
  final Color accentColor;
  final double duration;
  double remaining;
}

class HamamHudSnapshot {
  const HamamHudSnapshot({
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
    required this.isSlipping,
    required this.isPestemalCovered,
    required this.isTellakActive,
    required this.hasAgasi,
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
  final bool isSlipping;
  final bool isPestemalCovered;
  final bool isTellakActive;
  final bool hasAgasi;
  final String topNoticeText;

  double get comboMultiplier => SharedThrowMechanics.comboMultiplier(combo);

  @override
  bool operator ==(Object other) {
    return other is HamamHudSnapshot &&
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
        other.isSlipping == isSlipping &&
        other.isPestemalCovered == isPestemalCovered &&
        other.isTellakActive == isTellakActive &&
        other.hasAgasi == hasAgasi &&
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
    isSlipping,
    isPestemalCovered,
    isTellakActive,
    hasAgasi,
    topNoticeText,
  );
}
