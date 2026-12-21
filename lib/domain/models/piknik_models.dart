import 'dart:math';
import 'dart:ui';

import '../mechanics/throw_mechanics.dart';
import '../../ui/features/game/view_models/game_view_model.dart';

/// Göl Kenarı Pikniği sahnesindeki tüm sabit ve hareketli bölgelerin geometrisi.
/// Tüm hedef noktaları `SharedThrowMechanics.playerPos` (195, 626) konumundan
/// `maxThrowDistance` (485 px) menzili içinde kalacak şekilde ayarlanmıştır.
class PiknikLayout {
  PiknikLayout._();

  /// Göl su şeridi (daha yakın ve geniş göl yüzeyi).
  static const double lakeTopY = 112.0;
  static const double lakeBottomY = 252.0;
  static const double watermelonSwimY = 214.0;
  static const double watermelonMinX = 56.0;
  static const double watermelonMaxX = 304.0;

  /// Hamak ALT ALTA iki ağaç arasında (üst-orta çimen bandı);
  /// dayı bu iki dikey ağaç arasında sağa sola salınır.
  static const Offset hammockTopPost = Offset(202.0, 272.0);
  static const Offset hammockBottomPost = Offset(202.0, 368.0);
  static const Offset hammockCenter = Offset(202.0, 320.0);
  static const double hammockSwingRangeX = 46.0;

  /// Sade, markasız/logosuz/plakasız arka plan beyaz kombi araç konumu (bagaj açık).
  static const Offset carCenter = Offset(66.0, 286.0);

  /// Sağ tarafta mangal yakan enişte ve seviye 5+'da GÖLE ÇOK YAKIN kıyıda semaver yakan genç çocuk.
  static const Offset enistePos = Offset(318.0, 448.0);
  static const Offset mangalPos = Offset(352.0, 468.0);
  static const Offset semaverBoyPos = Offset(324.0, 266.0);
  static const Offset semaverPos = Offset(358.0, 272.0);
  static const Offset watermelonDropOrigin = Offset(306.0, 250.0);

  /// Sol tarafta yere serili piknik örtüsü (sofra).
  static const Rect blanketRect = Rect.fromLTWH(24.0, 392.0, 114.0, 112.0);
  static const Offset blanketCenter = Offset(81.0, 448.0);

  /// Örtü etrafındaki 5 oturma noktası:
  /// - [0]: Örtüdeki teyze (Seviye 1'den itibaren)
  /// - [1]: Seviye 2'de açılır
  /// - [2]: Seviye 4'te açılır
  /// - [3]: Seviye 6'da açılır
  /// - [4]: Seviye 8'de açılır (toplam sofrada en fazla 5 kişi)
  static const List<Offset> blanketSeats = [
    Offset(70.0, 486.0), // 0: Teyze (Seviye 1+)
    Offset(48.0, 418.0), // 1: Amca (Seviye 2+)
    Offset(108.0, 388.0), // 2: Genç (Seviye 4+)
    Offset(120.0, 500.0), // 3: Çocuklu anne (Seviye 6+)
    Offset(48.0, 360.0), // 4: Komşu abla (Seviye 8+)
  ];

  /// Ortada top oynayan çocukların yatay koşu şeritleri (Seviye 6: 2 çocuk, Seviye 9: 3 çocuk).
  static const double kidsMinX = 140.0;
  static const double kidsMaxX = 266.0;
  static const List<double> kidsLaneYs = [416.0, 462.0, 506.0];

  static bool isInsideLake(Offset pt) =>
      pt.dy >= lakeTopY && pt.dy <= lakeBottomY;
}

/// Piknik hedef türleri.
enum PiknikTargetKind {
  eniste,
  teyze,
  blanketGuest,
  hammockUncle,
  playingChild,
}

enum PiknikTargetStatus { waiting, served, left }

/// Piknikteki gerçekçi, farklı yaş ve kıyafetlerdeki karakter profilleri.
class PiknikCharacterProfile {
  const PiknikCharacterProfile({
    required this.name,
    required this.skinColor,
    required this.hairColor,
    required this.shirtColor,
    required this.accentColor,
    this.isFemale = false,
    this.hasMustache = false,
    this.hasHeadscarf = false,
    this.isChild = false,
    this.isStripedPajamas = false,
    this.hasBabyOnLap = false,
    this.isTankTop = false,
  });

  final String name;
  final Color skinColor;
  final Color hairColor;
  final Color shirtColor;
  final Color accentColor;
  final bool isFemale;
  final bool hasMustache;
  final bool hasHeadscarf;
  final bool isChild;
  final bool isStripedPajamas;
  final bool hasBabyOnLap;
  final bool isTankTop;

  static const PiknikCharacterProfile eniste = PiknikCharacterProfile(
    name: 'Mangalcı Enişte',
    skinColor: Color(0xFFEAB68F),
    hairColor: Color(0xFF292524),
    shirtColor: Color(0xFFF8FAFC),
    accentColor: Color(0xFF334155),
    hasMustache: true,
    isTankTop: true,
  );

  static const PiknikCharacterProfile teyze = PiknikCharacterProfile(
    name: 'Sofra Teyze',
    skinColor: Color(0xFFF3C5A2),
    hairColor: Color(0xFF4B5563),
    shirtColor: Color(0xFF0D9488),
    accentColor: Color(0xFFFDE68A),
    isFemale: true,
    hasHeadscarf: true,
  );

  static const List<PiknikCharacterProfile> blanketGuests = [
    PiknikCharacterProfile(
      name: 'Remzi Amca',
      skinColor: Color(0xFFF1BE99),
      hairColor: Color(0xFFE5E7EB),
      shirtColor: Color(0xFF2563EB),
      accentColor: Color(0xFF93C5FD),
      hasMustache: true,
    ),
    PiknikCharacterProfile(
      name: 'Mert',
      skinColor: Color(0xFFF5C9A8),
      hairColor: Color(0xFF3F2312),
      shirtColor: Color(0xFFEA580C),
      accentColor: Color(0xFFFED7AA),
    ),
    PiknikCharacterProfile(
      name: 'Zeynep Anne',
      skinColor: Color(0xFFF4C7A6),
      hairColor: Color(0xFF451A03),
      shirtColor: Color(0xFF9333EA),
      accentColor: Color(0xFFFBCFE8),
      isFemale: true,
      hasBabyOnLap: true,
    ),
    PiknikCharacterProfile(
      name: 'Ayşe Abla',
      skinColor: Color(0xFFF3C5A2),
      hairColor: Color(0xFF1F2937),
      shirtColor: Color(0xFFDC2626),
      accentColor: Color(0xFFFEF08A),
      isFemale: true,
      hasHeadscarf: true,
    ),
  ];

  static const PiknikCharacterProfile hammockUncle = PiknikCharacterProfile(
    name: 'Hamak Dayı',
    skinColor: Color(0xFFEEC19E),
    hairColor: Color(0xFFD1D5DB),
    shirtColor: Color(0xFF60A5FA),
    accentColor: Color(0xFFFFFFFF),
    hasMustache: true,
    isStripedPajamas: true,
  );

  static const List<PiknikCharacterProfile> kids = [
    PiknikCharacterProfile(
      name: 'Ali',
      skinColor: Color(0xFFF6CBAE),
      hairColor: Color(0xFF292524),
      shirtColor: Color(0xFFEF4444),
      accentColor: Color(0xFFFEF08A),
      isChild: true,
    ),
    PiknikCharacterProfile(
      name: 'Ece',
      skinColor: Color(0xFFF7D0B5),
      hairColor: Color(0xFF5C3A21),
      shirtColor: Color(0xFF22C55E),
      accentColor: Color(0xFFFFFFFF),
      isChild: true,
    ),
    PiknikCharacterProfile(
      name: 'Can',
      skinColor: Color(0xFFF1C09C),
      hairColor: Color(0xFF1F2937),
      shirtColor: Color(0xFFF59E0B),
      accentColor: Color(0xFF1D4ED8),
      isChild: true,
    ),
  ];
}

/// Sahnedeki simit bekleyen bir piknik hedefi (sabit veya hareketli).
class PiknikTargetInstance {
  PiknikTargetInstance({
    required this.id,
    required this.kind,
    required this.profile,
    required this.position,
    required this.patienceMax,
    required this.patienceLeft,
    this.seatSlot = 0,
    this.moveDirX = 1.0,
    this.moveSpeed = 0.0,
    this.swingPhase = 0.0,
    this.hitRadius = 31.0,
    this.status = PiknikTargetStatus.waiting,
    this.stateTimer = 0.0,
    this.speech = '',
    this.speechTimer = 0.0,
  }) : basePosition = position;

  final int id;
  final PiknikTargetKind kind;
  final PiknikCharacterProfile profile;
  final int seatSlot;
  final Offset basePosition;
  final double hitRadius;

  Offset position;
  double moveDirX;
  double moveSpeed;
  double swingPhase;
  double patienceMax;
  double patienceLeft;
  PiknikTargetStatus status;
  double stateTimer;
  String speech;
  double speechTimer;
  double animPhase = 0.0;

  bool get isMoving =>
      kind == PiknikTargetKind.hammockUncle ||
      kind == PiknikTargetKind.playingChild;

  double get patienceRatio =>
      patienceMax > 0 ? (patienceLeft / patienceMax).clamp(0.0, 1.0) : 0.0;

  bool get isUrgent =>
      status == PiknikTargetStatus.waiting && patienceRatio < 0.35;
}

/// ENGEL 1 — SİS / MANGAL DUMANI (Seviye 3+):
/// Enişte mangalı devirir, yarı saydam gri duman ekranın büyük kısmını kaplar.
/// Ceza yok, yalnızca nişan çizgisi ve hedefler zor görünür; birkaç saniyede dağılır.
enum MangalSmokePhase { warning, active }

class MangalSmokeEvent {
  MangalSmokeEvent({
    this.warningRemaining = 1.2,
    this.activeDuration = 4.6,
    this.phase = MangalSmokePhase.warning,
  }) : activeRemaining = activeDuration;

  double warningRemaining;
  final double activeDuration;
  double activeRemaining;
  MangalSmokePhase phase;
  double driftPhase = 0.0;

  /// Dumanın anlık yoğunluğu (yumuşak giriş ve dağılma).
  double get density {
    if (phase == MangalSmokePhase.warning) return 0.14;
    final elapsed = activeDuration - activeRemaining;
    if (elapsed < 0.6) return (elapsed / 0.6).clamp(0.0, 1.0);
    if (activeRemaining < 1.2) return (activeRemaining / 1.2).clamp(0.0, 1.0);
    return 1.0;
  }

  /// Yoğun mangal dumanı gözü yakarak nişan açısını ve gücünü hafifçe kaydırır.
  double get aimDriftRadians => phase == MangalSmokePhase.active
      ? sin(driftPhase * 3.1) * 0.14 * density
      : 0.0;

  double get chargeDriftDelta => phase == MangalSmokePhase.active
      ? cos(driftPhase * 2.6) * 0.06 * density
      : 0.0;
}

/// ENGEL 2 — TOP KAFAYA ÇARPMASI (Seviye 6+, çocuklarla aynı seviyede açılır!):
/// Çocukların topu kahramanın kafasına çarpar; hamamdaki sabun etkisine benzer şekilde
/// 3 sn nişan/güç doldurma sarsılır, kısa süre sonra düzelir.
enum BallBonkPhase { warning, dazed }

class BallBonkEvent {
  BallBonkEvent({
    this.warningRemaining = 1.0,
    this.dazeRemaining = 3.0,
    this.phase = BallBonkPhase.warning,
    required this.startPos,
  });

  double warningRemaining;
  double dazeRemaining;
  BallBonkPhase phase;
  final Offset startPos;
  double wobblePhase = 0.0;

  /// Uyarı aşamasında topun oyuncuya doğru uçuş ilerlemesi (0..1).
  double get approachProgress => (1.0 - warningRemaining).clamp(0.0, 1.0);

  double get aimWobbleRadians =>
      phase == BallBonkPhase.dazed ? sin(wobblePhase * 7.8) * 0.34 : 0.0;

  double get chargeWobbleDelta =>
      phase == BallBonkPhase.dazed ? sin(wobblePhase * 10.5) * 0.14 : 0.0;
}

/// ENGEL 3 — ALÇALAN UÇURTMA (Seviye 7+):
/// Hamamdaki peştemal ile birebir aynı aşağı kaydırma etkileşimi!
/// Kaldırılana kadar görüş kapalıdır, süre ve sabır yarı hızda akar.
enum KiteObstaclePhase { warning, covered }

class FlyingKiteEvent {
  FlyingKiteEvent({
    this.warningRemaining = 1.0,
    this.coverRemaining = 3.0,
    this.phase = KiteObstaclePhase.warning,
  });

  double warningRemaining;
  double coverRemaining;
  KiteObstaclePhase phase;
  double swipeOffsetY = 0.0;
}

/// ENGEL 4 — ELİNDE TEPSİYLE KANAT TAŞIYAN DAYI (Seviye 5+, -1 Can!):
/// Altın Günündeki tepsiyle çay dağıtan gelin gibi 1,5 sn ön uyarıdan sonra
/// piknik alanından elinde dumanı tüten kanat tepsisiyle geçer. Çarparsan -1 Can!
enum WingTrayDayiPhase { warning, crossing }

class WingTrayDayiEvent {
  WingTrayDayiEvent({
    required this.fromLeft,
    this.warningRemaining = 1.5,
    this.phase = WingTrayDayiPhase.warning,
    this.speed = 86.0,
    this.hitRadius = 30.0,
    this.wasHit = false,
  }) : position = Offset(fromLeft ? -26.0 : 416.0, 392.0);

  final bool fromLeft;
  double warningRemaining;
  WingTrayDayiPhase phase;
  Offset position;
  final double speed;
  final double hitRadius;
  bool wasHit;
  double walkPhase = 0.0;

  bool get isOffScreen =>
      phase == WingTrayDayiPhase.crossing &&
      (fromLeft ? position.dx > 420.0 : position.dx < -30.0);
}

/// BONUS — GÖLDE KARPUZ (+1 CAN, Seviye 5+):
/// Göl kıyısındaki semaverci çocuk karpuzu göle kaçırır; kısa bir düşme/sıçrama
/// animasyonundan sonra suda kıyıdan açığa doğru yavaşça süzülür.
/// İsabet ederse "Karpuzu kurtardın!" +1 can (maks. 5 can); skor/yıldız sayacına eklenmez.
class LakeWatermelonEvent {
  LakeWatermelonEvent({
    this.fromLeft = false,
    this.speed = 44.0,
    this.hitRadius = 31.0,
    this.dropDuration = 0.45,
  }) : position = fromLeft
           ? const Offset(
               PiknikLayout.watermelonMinX - 14.0,
               PiknikLayout.watermelonSwimY,
             )
           : PiknikLayout.watermelonDropOrigin,
       dropProgress = fromLeft ? 1.0 : 0.0;

  final bool fromLeft;
  final double speed;
  final double hitRadius;
  final double dropDuration;
  Offset position;
  double dropProgress;
  bool rescued = false;
  double rescueAnimTimer = 0.0;
  double bobPhase = 0.0;

  bool get isDropping => dropProgress < 1.0;

  bool get isOffScreen => fromLeft
      ? position.dx > PiknikLayout.watermelonMaxX + 28.0
      : position.dx < PiknikLayout.watermelonMinX - 28.0;
}

/// Yeni bir piknik hedefi veya engeli ilk kez geldiğinde tek seferlik öğretici ipucu.
enum PiknikMechanicTip { smoke, hammock, watermelon, kidsAndBall, kite }

/// Piknik sahnesinde parabolik uçan simit.
class PiknikFlyingSimit {
  PiknikFlyingSimit({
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

class PiknikTopNotice {
  PiknikTopNotice({
    required this.text,
    required this.accentColor,
    required this.duration,
  }) : remaining = duration;

  final String text;
  final Color accentColor;
  final double duration;
  double remaining;
}

class PiknikHudSnapshot {
  const PiknikHudSnapshot({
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
    required this.isSmokeActive,
    required this.isDazed,
    required this.isKiteCovered,
    required this.hasWatermelon,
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
  final bool isSmokeActive;
  final bool isDazed;
  final bool isKiteCovered;
  final bool hasWatermelon;
  final String topNoticeText;
  final PiknikMechanicTip? activeTip;

  double get comboMultiplier => SharedThrowMechanics.comboMultiplier(combo);

  @override
  bool operator ==(Object other) {
    return other is PiknikHudSnapshot &&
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
        other.isSmokeActive == isSmokeActive &&
        other.isDazed == isDazed &&
        other.isKiteCovered == isKiteCovered &&
        other.hasWatermelon == hasWatermelon &&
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
    isSmokeActive,
    isDazed,
    isKiteCovered,
    hasWatermelon,
    topNoticeText,
    activeTip,
  );
}
