import 'dart:math';
import 'dart:ui';

import '../mechanics/throw_mechanics.dart';
import '../../ui/features/game/view_models/game_view_model.dart';

/// Bayram Sabahı (7. Ana Bölüm) mahalle sokağındaki tüm sabit ve hareketli konumlar.
/// Tüm hedefler `SharedThrowMechanics.playerPos` (195, 626) noktasından
/// `maxThrowDistance` (485 px) menzili içinde kalır.
class BayramLayout {
  BayramLayout._();

  /// Karşıdaki mahalle camisi kapısı (cemaatin dağıldığı nokta).
  static const Offset mosqueGatePos = Offset(195.0, 178.0);

  /// Sol ve sağ apartman balkonlarında duran teyzeler & iple sarkıttıkları sepet konumları.
  static const List<Offset> balconyTeyzePositions = [
    Offset(46.0, 224.0), // Sol orta apartman balkonu
    Offset(344.0, 224.0), // Sağ orta apartman balkonu
  ];
  static const List<Offset> balconyBasketTargets = [
    Offset(82.0, 302.0), // Sol sarkıtılan hasır sepet (menzil: 343 px)
    Offset(308.0, 302.0), // Sağ sarkıtılan hasır sepet (menzil: 343 px)
  ];

  /// Sağ ve sol kaldırımdaki bakkal ve apartman kapı önü komşuları.
  static const List<Offset> sidewalkSpots = [
    Offset(62.0, 392.0), // 0: Sol Bakkal Amca (Sv 1+)
    Offset(328.0, 392.0), // 1: Sağ Kapı Önü Komşu Teyze (Sv 1+)
    Offset(62.0, 480.0), // 2: Sol Apartman Önü Dede (Sv 3+)
    Offset(328.0, 480.0), // 3: Sağ Bahçe Kapısı Komşu (Sv 3+)
  ];

  /// Orta sokak hareketli hedefler koridoru (camiye yetişen adam, dağılan cemaat, imam).
  static const double streetMinY = 224.0;
  static const double streetMaxY = 432.0;
  static const List<double> congregationLaneXs = [142.0, 195.0, 248.0];

  /// Engel 1 — Şeker toplayan çocukların torpil attığı orta sokak noktası.
  static const Offset torpilBlastPos = Offset(195.0, 362.0);

  /// Engel 3 — Acemi kasabın (eli sargılı) yatay geçiş şeridi.
  static const double butcherLaneY = 446.0;

  /// Bonus — Bölüm boyunca geçen Baklava Tepsisi (+1 Can).
  static const double baklavaY = 248.0;
  static const double baklavaMinX = 96.0;
  static const double baklavaMaxX = 294.0;
}

/// Bayram Sabahı hedef türleri.
enum BayramTargetKind {
  /// Kaldırım / bakkal / kapı önü komşuları (sabit).
  sidewalkNeighbor,

  /// Teyzenin balkondan iple sarkıttığı hasır sepet!
  balconyBasket,

  /// İlk bölümlerde camiye yetişmeye çalışan hareketli adam.
  hurryingMan,

  /// İlerleyen bölümlerde camiden dağılan cemaat (aynı cemaatten 2–3 hedef aynı anda!).
  congregant,

  /// Cemaatin arasından çıkan İmam (yüksek puanlı özel hareketli hedef!).
  imam,
}

enum BayramTargetStatus { waiting, served, left }

class BayramCharacterProfile {
  const BayramCharacterProfile({
    required this.name,
    required this.skinColor,
    required this.hairColor,
    required this.outfitColor,
    required this.accentColor,
    this.isFemale = false,
    this.hasHeadscarf = false,
    this.hasMustache = false,
    this.hasSkullcap = false,
    this.isImam = false,
    this.isBakkal = false,
  });

  final String name;
  final Color skinColor;
  final Color hairColor;
  final Color outfitColor;
  final Color accentColor;
  final bool isFemale;
  final bool hasHeadscarf;
  final bool hasMustache;
  final bool hasSkullcap;
  final bool isImam;
  final bool isBakkal;

  static const hurryingMan = BayramCharacterProfile(
    name: 'Aceleci Komşu',
    skinColor: Color(0xFFEEC19E),
    hairColor: Color(0xFF292524),
    outfitColor: Color(0xFF1D4ED8),
    accentColor: Color(0xFFFDE68A),
    hasMustache: true,
    hasSkullcap: true,
  );

  static const imam = BayramCharacterProfile(
    name: 'Mahalle İmamı',
    skinColor: Color(0xFFF3C7A4),
    hairColor: Color(0xFFE5E7EB),
    outfitColor: Color(0xFF1E293B),
    accentColor: Color(0xFFF8FAFC),
    hasMustache: true,
    isImam: true,
  );

  static const List<BayramCharacterProfile> balconyAunties = [
    BayramCharacterProfile(
      name: 'Balkonlu Teyze',
      skinColor: Color(0xFFF5C9A8),
      hairColor: Color(0xFF6B7280),
      outfitColor: Color(0xFFDB2777),
      accentColor: Color(0xFFFDE68A),
      isFemale: true,
      hasHeadscarf: true,
    ),
    BayramCharacterProfile(
      name: 'Balkonlu Amca',
      skinColor: Color(0xFFEEC19E),
      hairColor: Color(0xFFD1D5DB),
      outfitColor: Color(0xFF0D9488),
      accentColor: Color(0xFFFEF3C7),
      isFemale: false,
      hasMustache: true,
    ),
  ];

  static const List<BayramCharacterProfile> sidewalkNeighbors = [
    BayramCharacterProfile(
      name: 'Bakkal Amca',
      skinColor: Color(0xFFEAB791),
      hairColor: Color(0xFF374151),
      outfitColor: Color(0xFF0369A1),
      accentColor: Color(0xFFF8FAFC),
      hasMustache: true,
      isBakkal: true,
    ),
    BayramCharacterProfile(
      name: 'Kolonyacı Teyze',
      skinColor: Color(0xFFF4C6A3),
      hairColor: Color(0xFF6B7280),
      outfitColor: Color(0xFF9333EA),
      accentColor: Color(0xFFFDE047),
      isFemale: true,
      hasHeadscarf: true,
    ),
    BayramCharacterProfile(
      name: 'Bayramlık Dede',
      skinColor: Color(0xFFEEC09B),
      hairColor: Color(0xFFE5E7EB),
      outfitColor: Color(0xFF57534E),
      accentColor: Color(0xFFD6D3D1),
      hasMustache: true,
      hasSkullcap: true,
    ),
    BayramCharacterProfile(
      name: 'Şekerci Komşu',
      skinColor: Color(0xFFF5C9A8),
      hairColor: Color(0xFF451A03),
      outfitColor: Color(0xFF15803D),
      accentColor: Color(0xFFDCFCE7),
      isFemale: true,
      hasHeadscarf: true,
    ),
  ];

  static const List<BayramCharacterProfile> congregants = [
    BayramCharacterProfile(
      name: 'Cemaat Amca',
      skinColor: Color(0xFFEBB790),
      hairColor: Color(0xFFD1D5DB),
      outfitColor: Color(0xFF334155),
      accentColor: Color(0xFFE2E8F0),
      hasMustache: true,
      hasSkullcap: true,
    ),
    BayramCharacterProfile(
      name: 'Cemaat Teyze',
      skinColor: Color(0xFFF4C6A3),
      hairColor: Color(0xFF6B7280),
      outfitColor: Color(0xFF0F766E),
      accentColor: Color(0xFFFEF3C7),
      isFemale: true,
      hasHeadscarf: true,
    ),
    BayramCharacterProfile(
      name: 'Hacı Dayı',
      skinColor: Color(0xFFE9B48C),
      hairColor: Color(0xFFF3F4F6),
      outfitColor: Color(0xFF78350F),
      accentColor: Color(0xFFFEF3C7),
      hasMustache: true,
      hasSkullcap: true,
    ),
  ];
}

class BayramTargetInstance {
  BayramTargetInstance({
    required this.id,
    required this.kind,
    required this.profile,
    required this.position,
    required this.patienceMax,
    required this.patienceLeft,
    this.seatSlot = 0,
    this.moveSpeed = 0.0,
    this.moveDirY = 1.0,
    this.swayPhase = 0.0,
    this.hitRadius = 31.0,
    this.status = BayramTargetStatus.waiting,
    this.stateTimer = 0.0,
    this.speech = '',
    this.speechTimer = 0.0,
  }) : basePosition = position;

  final int id;
  final BayramTargetKind kind;
  final BayramCharacterProfile profile;
  final int seatSlot;
  final Offset basePosition;
  final double moveSpeed;
  final double hitRadius;

  Offset position;
  double moveDirY;
  double swayPhase;
  double patienceMax;
  double patienceLeft;
  BayramTargetStatus status;
  double stateTimer;
  String speech;
  double speechTimer;
  double animPhase = 0.0;

  bool get isMoving =>
      kind == BayramTargetKind.hurryingMan ||
      kind == BayramTargetKind.congregant ||
      kind == BayramTargetKind.imam;

  double get patienceRatio =>
      patienceMax > 0 ? (patienceLeft / patienceMax).clamp(0.0, 1.0) : 0.0;
}

/// ENGEL 1 — TORPİL PATLATAN ÇOCUKLAR (Seviye 3+):
/// Şeker toplayan çocuklar ortaya torpil atar -> 1,2 sn fitil uyarısı sonrası patlar ve
/// Piknik'teki mangal devrilmesi gibi ekranı yoğun barut dumanına/sise boğar!
enum TorpilSmokePhase { warning, active }

class TorpilSmokeEvent {
  TorpilSmokeEvent({
    required this.fromLeft,
    this.warningRemaining = 1.2,
    this.activeRemaining = 3.8,
  });

  final bool fromLeft;
  double warningRemaining;
  double activeRemaining;
  TorpilSmokePhase phase = TorpilSmokePhase.warning;
  double driftPhase = 0.0;

  /// Aktifken yoğun duman opaklığı (0..1); görüşü azaltır ve nişan çizgisini soluklaştırır.
  double get density {
    if (phase == TorpilSmokePhase.warning) return 0.0;
    if (activeRemaining < 0.8) {
      return (activeRemaining / 0.8).clamp(0.0, 1.0);
    }
    return 1.0;
  }

  /// Duman içindeyken nişan almayı zorlaştıran yumuşak açı kayması (radyan).
  double get aimDriftRadians => phase == TorpilSmokePhase.active
      ? sin(driftPhase * 3.8) * 0.16 * density
      : 0.0;

  /// Duman içindeyken güç çubuğunda hafif mesafe dalgalanması.
  double get chargeDriftDelta => phase == TorpilSmokePhase.active
      ? cos(driftPhase * 4.5) * 0.06 * density
      : 0.0;
}

/// ENGEL 2 — KAÇAN KURBANLIK KOYUN (Seviye 4+):
/// Kırmızı kurdeleli kurbanlık koyun sokaktan kahramana koşup çarpar;
/// "Kaçan kurbanlık koyun sana çarptı!" uyarısıyla 3 sn nişangâh bozulur.
enum EscapedSheepPhase { approaching, bumped }

class EscapedSheepEvent {
  EscapedSheepEvent({
    required this.fromLeft,
    this.approachRemaining = 1.15,
    this.dazeRemaining = 3.0,
  }) : startPos = Offset(fromLeft ? 88.0 : 302.0, 276.0),
       position = Offset(fromLeft ? 88.0 : 302.0, 276.0);

  final bool fromLeft;
  final Offset startPos;
  double approachRemaining;
  double dazeRemaining;
  EscapedSheepPhase phase = EscapedSheepPhase.approaching;
  Offset position;
  double wobblePhase = 0.0;

  double get approachProgress =>
      (1.0 - approachRemaining / 1.15).clamp(0.0, 1.0);

  double get aimWobbleRadians =>
      phase == EscapedSheepPhase.bumped ? sin(wobblePhase * 7.8) * 0.35 : 0.0;

  double get chargeWobbleDelta =>
      phase == EscapedSheepPhase.bumped ? sin(wobblePhase * 10.4) * 0.14 : 0.0;
}

/// ENGEL 3 — ACEMİ KASAP ELİNİ KESTİ (Seviye 5+):
/// Eli kocaman sargılı acemi kasap 1,5 sn ön uyarıyla ekranın ortasından geçer;
/// ona simit çarparsa -1 can! Geçerken sabır yarı hızda akar.
enum AmateurButcherPhase { warning, crossing }

class AmateurButcherEvent {
  AmateurButcherEvent({
    required this.fromLeft,
    this.warningRemaining = 1.5,
    this.speed = 112.0,
    this.hitRadius = 30.0,
    this.laneY = BayramLayout.butcherLaneY,
  }) : position = Offset(
         fromLeft ? -34.0 : SharedThrowMechanics.worldWidth + 34.0,
         laneY,
       );

  final bool fromLeft;
  final double speed;
  final double hitRadius;
  final double laneY;
  double warningRemaining;
  AmateurButcherPhase phase = AmateurButcherPhase.warning;
  Offset position;
  double walkPhase = 0.0;
  bool wasHit = false;

  bool get isFinished => fromLeft
      ? position.dx > SharedThrowMechanics.worldWidth + 42.0
      : position.dx < -42.0;
}

/// BONUS — BAKLAVA TEPSİSİ (+1 CAN, Seviye 2+):
/// Sokaktan geçen fıstıklı baklava tepsisini simitle vurursan +1 can (maks 5,
/// skor/hedef sayacına eklenmez, kaçırılırsa ceza yok).
class BaklavaTrayEvent {
  BaklavaTrayEvent({
    required this.fromLeft,
    this.speed = 46.0,
    this.hitRadius = 30.0,
  }) : position = Offset(
         fromLeft
             ? BayramLayout.baklavaMinX - 18.0
             : BayramLayout.baklavaMaxX + 18.0,
         BayramLayout.baklavaY,
       );

  final bool fromLeft;
  final double speed;
  final double hitRadius;
  Offset position;
  bool caught = false;
  double caughtAnimTimer = 0.0;
  double bobPhase = 0.0;

  bool get isOffScreen => fromLeft
      ? position.dx > BayramLayout.baklavaMaxX + 26.0
      : position.dx < BayramLayout.baklavaMinX - 26.0;
}

enum BayramMechanicTip {
  balconyAndBaklava,
  torpilSmoke,
  congregationAndSheep,
  amateurButcher,
  imamArrival,
}

class BayramFlyingSimit {
  BayramFlyingSimit({
    required this.start,
    required this.target,
    required this.duration,
    required this.peakZ,
    required this.rotationSpeed,
  });

  final Offset start;
  final Offset target;
  final double duration;
  final double peakZ;
  final double rotationSpeed;

  double progress = 0.0;
  double rotation = 0.0;
  bool intercepted = false;

  Offset get groundPosition =>
      Offset.lerp(start, target, progress.clamp(0.0, 1.0))!;
  Offset get landingPoint => target;
  double get currentZ => sin(progress.clamp(0.0, 1.0) * pi) * peakZ;
  Offset get visualPosition =>
      Offset(groundPosition.dx, groundPosition.dy - currentZ * 0.56);
  double get scale => 1.0 + currentZ * 0.0052;
}

class BayramTopNotice {
  BayramTopNotice({
    required this.text,
    required this.accentColor,
    required double duration,
  }) : remaining = duration;

  final String text;
  final Color accentColor;
  double remaining;
}

class BayramHudSnapshot {
  const BayramHudSnapshot({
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
    required this.isTorpilSmokeActive,
    required this.isDazed,
    required this.isButcherCrossing,
    required this.hasBaklava,
    required this.topNoticeText,
    required this.activeTip,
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
  final bool isTorpilSmokeActive;
  final bool isDazed;
  final bool isButcherCrossing;
  final bool hasBaklava;
  final String topNoticeText;
  final BayramMechanicTip? activeTip;

  @override
  bool operator ==(Object other) {
    return other is BayramHudSnapshot &&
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
        other.isTorpilSmokeActive == isTorpilSmokeActive &&
        other.isDazed == isDazed &&
        other.isButcherCrossing == isButcherCrossing &&
        other.hasBaklava == hasBaklava &&
        other.topNoticeText == topNoticeText &&
        other.activeTip == activeTip;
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
    isTorpilSmokeActive,
    isDazed,
    isButcherCrossing,
    hasBaklava,
    topNoticeText,
    activeTip,
  );
}
