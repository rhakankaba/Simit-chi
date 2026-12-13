import 'dart:math';
import 'dart:ui';

import '../../ui/features/game/view_models/game_view_model.dart';

/// "Altın Günü" (8. Ana Bölüm) büyük salon sahnesindeki tüm sabit ve hareketli
/// bölgelerin geometrisi.
/// Tüm hedef ve bonus noktaları `SharedThrowMechanics.playerPos` (195, 626)
/// konumundan `maxThrowDistance` (485 px) menzili içinde kalır.
class AltinGunuLayout {
  AltinGunuLayout._();

  /// Salonun üst-orta bölgesindeki sabit büyük yemek masası (kısır, börek, sarma,
  /// mantı, salata, kek, kurabiye, tatlı tepsileri, çay bardakları, ayran).
  /// Simit hedefe isabet etmeden masadaki yemeklere düşerse ıska sayılır!
  static const Rect diningTableRect = Rect.fromLTWH(116.0, 248.0, 158.0, 86.0);

  /// Ev sahibi (orta yaşlı kadın) — yemek masasının üst-orta arkasında (Seviye 1+).
  static const Offset hostPos = Offset(195.0, 218.0);

  /// Kayınvalide (yaşlı, bastonlu) — sol üst vitrin köşesinde özel koltukta (Seviye 5+).
  static const Offset motherInLawPos = Offset(104.0, 224.0);

  /// Genç kadın (telefonla fotoğraf çeken) — sağ üst pencere/masa kenarında (Seviye 3+).
  static const Offset youngWomanPos = Offset(286.0, 224.0);

  /// Masa etrafında ve yan koltuklarda oturan teyzeler (Seviye 1'de 2, en fazla 6 kişi).
  static const List<Offset> teyzeSeats = [
    Offset(62.0, 290.0), // 0: Sol masa yanı (Seviye 1+)
    Offset(328.0, 290.0), // 1: Sağ masa yanı (Seviye 1+)
    Offset(56.0, 384.0), // 2: Sol koltuk (Seviye 2+)
    Offset(334.0, 384.0), // 3: Sağ koltuk (Seviye 6+)
    Offset(62.0, 476.0), // 4: Ön-sol koltuk (Seviye 8+)
    Offset(328.0, 476.0), // 5: Ön-sağ koltuk (Seviye 10)
  ];

  /// Salon ortasındaki halı alanı — göbek atan teyzeler (Seviye 4: 2, Sv 7: 3, Sv 8+: 4).
  static const double danceMinX = 116.0;
  static const double danceMaxX = 274.0;
  static const List<double> danceLaneYs = [396.0, 438.0, 478.0, 512.0];

  /// Seviye 9 (2 kişi) ve Seviye 10 (3 kişi) göbek atan teyzelerin arasında oynayan
  /// ve havadaki simidi kapıp kaçan çocuklar!
  static const double kidsMinX = 96.0;
  static const double kidsMaxX = 294.0;
  static const List<double> kidsLaneYs = [408.0, 446.0, 484.0];

  /// Tepsiyle çay dağıtan gelin koridoru (Seviye 7+ — hareketli engel, çarparsa -1 Can!).
  static const double teaBrideLaneY = 354.0;

  /// Havada süzülen bonus çeyrek altın uçuş yüksekliği (Seviye 6+ — +1 Can!).
  static const double quarterGoldY = 296.0;
  static const double quarterGoldMinX = 56.0;
  static const double quarterGoldMaxX = 334.0;

  static bool isOnDiningTable(Offset pt) => diningTableRect.contains(pt);
}

/// Altın Günü hedef türleri. (Çay dağıtan gelin ve çocuklar hedef DEĞİLDİR.)
enum AltinGunuTargetKind { host, teyze, youngWoman, motherInLaw, dancingTeyze }

enum AltinGunuTargetStatus { waiting, served, left }

/// Altın Günü karakter profilleri (tamamı kadın ve çocuk; saygılı, neşeli, renkli).
class AltinGunuCharacterProfile {
  const AltinGunuCharacterProfile({
    required this.name,
    required this.skinColor,
    required this.hairColor,
    required this.outfitColor,
    required this.accentColor,
    this.hasHeadscarf = false,
    this.hasCane = false,
    this.hasPhone = false,
    this.isElderly = false,
    this.isChild = false,
  });

  final String name;
  final Color skinColor;
  final Color hairColor;
  final Color outfitColor;
  final Color accentColor;
  final bool hasHeadscarf;
  final bool hasCane;
  final bool hasPhone;
  final bool isElderly;
  final bool isChild;

  static const AltinGunuCharacterProfile host = AltinGunuCharacterProfile(
    name: 'Ev Sahibi',
    skinColor: Color(0xFFF3C6A5),
    hairColor: Color(0xFF451A03),
    outfitColor: Color(0xFF9F1239),
    accentColor: Color(0xFFFDE68A),
  );

  static const AltinGunuCharacterProfile motherInLaw =
      AltinGunuCharacterProfile(
        name: 'Kayınvalide',
        skinColor: Color(0xFFEEC19E),
        hairColor: Color(0xFFE5E7EB),
        outfitColor: Color(0xFF581C87),
        accentColor: Color(0xFFF5D0FE),
        hasHeadscarf: true,
        hasCane: true,
        isElderly: true,
      );

  static const AltinGunuCharacterProfile youngWoman = AltinGunuCharacterProfile(
    name: 'Genç Komşu',
    skinColor: Color(0xFFF6CBAE),
    hairColor: Color(0xFF292524),
    outfitColor: Color(0xFF0284C7),
    accentColor: Color(0xFFBAE6FD),
    hasPhone: true,
  );

  static const List<AltinGunuCharacterProfile> teyzeler = [
    AltinGunuCharacterProfile(
      name: 'Meliha Teyze',
      skinColor: Color(0xFFF3C5A2),
      hairColor: Color(0xFF4B5563),
      outfitColor: Color(0xFF0D9488),
      accentColor: Color(0xFFCCFBF1),
      hasHeadscarf: true,
    ),
    AltinGunuCharacterProfile(
      name: 'Nuran Teyze',
      skinColor: Color(0xFFF4C8A8),
      hairColor: Color(0xFF5C3A21),
      outfitColor: Color(0xFFD97706),
      accentColor: Color(0xFFFEF3C7),
    ),
    AltinGunuCharacterProfile(
      name: 'Sevim Teyze',
      skinColor: Color(0xFFEFC19E),
      hairColor: Color(0xFF6B7280),
      outfitColor: Color(0xFF7C3AED),
      accentColor: Color(0xFFE9D5FF),
      hasHeadscarf: true,
    ),
    AltinGunuCharacterProfile(
      name: 'Gülsüm Teyze',
      skinColor: Color(0xFFF2C4A2),
      hairColor: Color(0xFF3F2312),
      outfitColor: Color(0xFF15803D),
      accentColor: Color(0xFFBBF7D0),
    ),
    AltinGunuCharacterProfile(
      name: 'Fikriye Teyze',
      skinColor: Color(0xFFF3C6A5),
      hairColor: Color(0xFFD1D5DB),
      outfitColor: Color(0xFFBE185D),
      accentColor: Color(0xFFFBCFE8),
      hasHeadscarf: true,
    ),
    AltinGunuCharacterProfile(
      name: 'Şükran Teyze',
      skinColor: Color(0xFFF0C29F),
      hairColor: Color(0xFF44403C),
      outfitColor: Color(0xFF1D4ED8),
      accentColor: Color(0xFFBFDBFE),
    ),
  ];

  static const List<AltinGunuCharacterProfile> dancingTeyzeler = [
    AltinGunuCharacterProfile(
      name: 'Neşeli Teyze 1',
      skinColor: Color(0xFFF4C7A6),
      hairColor: Color(0xFF3F2312),
      outfitColor: Color(0xFFE11D48),
      accentColor: Color(0xFFFDE047),
    ),
    AltinGunuCharacterProfile(
      name: 'Neşeli Teyze 2',
      skinColor: Color(0xFFF3C5A2),
      hairColor: Color(0xFF4B5563),
      outfitColor: Color(0xFF0F766E),
      accentColor: Color(0xFFFED7AA),
      hasHeadscarf: true,
    ),
    AltinGunuCharacterProfile(
      name: 'Neşeli Teyze 3',
      skinColor: Color(0xFFF5C9A8),
      hairColor: Color(0xFF5C3A21),
      outfitColor: Color(0xFF9333EA),
      accentColor: Color(0xFFFEF08A),
    ),
    AltinGunuCharacterProfile(
      name: 'Neşeli Teyze 4',
      skinColor: Color(0xFFF1C2A0),
      hairColor: Color(0xFF1F2937),
      outfitColor: Color(0xFFEA580C),
      accentColor: Color(0xFFFEF3C7),
      hasHeadscarf: true,
    ),
  ];

  static const List<AltinGunuCharacterProfile> kids = [
    AltinGunuCharacterProfile(
      name: 'Ece',
      skinColor: Color(0xFFF7D0B5),
      hairColor: Color(0xFF451A03),
      outfitColor: Color(0xFFF43F5E),
      accentColor: Color(0xFFFEF08A),
      isChild: true,
    ),
    AltinGunuCharacterProfile(
      name: 'Defne',
      skinColor: Color(0xFFF6CBAE),
      hairColor: Color(0xFF292524),
      outfitColor: Color(0xFF10B981),
      accentColor: Color(0xFFFFFFFF),
      isChild: true,
    ),
    AltinGunuCharacterProfile(
      name: 'Yusuf',
      skinColor: Color(0xFFF3C6A5),
      hairColor: Color(0xFF3F2312),
      outfitColor: Color(0xFF3B82F6),
      accentColor: Color(0xFFFDE047),
      isChild: true,
    ),
  ];
}

/// Sahnedeki simit bekleyen bir Altın Günü hedefi (sabit veya ortada göbek atan).
class AltinGunuTargetInstance {
  AltinGunuTargetInstance({
    required this.id,
    required this.kind,
    required this.profile,
    required this.position,
    required this.patienceMax,
    required this.patienceLeft,
    this.seatSlot = 0,
    this.moveDirX = 1.0,
    this.moveSpeed = 0.0,
    this.dancePhase = 0.0,
    this.hitRadius = 31.0,
    this.status = AltinGunuTargetStatus.waiting,
    this.stateTimer = 0.0,
    this.speech = '',
    this.speechTimer = 0.0,
  }) : basePosition = position;

  final int id;
  final AltinGunuTargetKind kind;
  final AltinGunuCharacterProfile profile;
  final int seatSlot;
  final Offset basePosition;
  final double hitRadius;

  Offset position;
  double moveDirX;
  double moveSpeed;
  double dancePhase;
  double patienceMax;
  double patienceLeft;
  AltinGunuTargetStatus status;
  double stateTimer;
  String speech;
  double speechTimer;
  double animPhase = 0.0;

  bool get isMoving => kind == AltinGunuTargetKind.dancingTeyze;

  double get patienceRatio =>
      patienceMax > 0 ? (patienceLeft / patienceMax).clamp(0.0, 1.0) : 0.0;

  bool get isUrgent =>
      status == AltinGunuTargetStatus.waiting && patienceRatio < 0.35;
}

/// Seviye 9 (2 kişi) ve Seviye 10 (3 kişi) göbek atan teyzelerle oynayan çocuklar.
/// Hedef DEĞİLDİR; havadaki simit yaklaşınca simidi kapıp kısa bir kaçış animasyonu yapar!
class AltinGunuKidAgent {
  AltinGunuKidAgent({
    required this.index,
    required this.profile,
    required this.laneY,
    required this.position,
    required this.dirX,
    required this.speed,
  });

  final int index;
  final AltinGunuCharacterProfile profile;
  final double laneY;
  final double interceptRadius = 18.0;

  Offset position;
  double dirX;
  double speed;
  double runPhase = 0.0;
  double snatchEscapeTimer = 0.0;
  String speech = '';
  double speechTimer = 0.0;

  bool get isEscaping => snatchEscapeTimer > 0;
}

/// ENGEL 1 — ANNE TERLİĞİ (Seviye 3+):
/// Sevimli, çizgi film tonunda zararsız terlik ekrandan kahramana doğru uçar;
/// çarpınca nişangâh birkaç saniye kayar/sallanır sonra düzelir.
enum SlipperObstaclePhase { warning, dazed }

class MotherSlipperEvent {
  MotherSlipperEvent({
    required this.fromLeft,
    this.warningDuration = 0.95,
    this.dazeDuration = 2.8,
  }) : warningRemaining = warningDuration,
       dazeRemaining = dazeDuration,
       startPos = Offset(fromLeft ? 34.0 : 356.0, 355.0);

  final bool fromLeft;
  final double warningDuration;
  final double dazeDuration;
  final Offset startPos;

  SlipperObstaclePhase phase = SlipperObstaclePhase.warning;
  double warningRemaining;
  double dazeRemaining;
  double wobblePhase = 0.0;

  double get approachProgress =>
      (1.0 - (warningRemaining / warningDuration)).clamp(0.0, 1.0);

  double get aimWobbleRadians {
    if (phase != SlipperObstaclePhase.dazed) return 0.0;
    final fade = (dazeRemaining / dazeDuration).clamp(0.0, 1.0);
    return sin(wobblePhase * 7.8) * 0.25 * (0.45 + 0.55 * fade);
  }

  double get chargeWobbleDelta {
    if (phase != SlipperObstaclePhase.dazed) return 0.0;
    return cos(wobblePhase * 6.0) * 0.07;
  }
}

/// ENGEL 2 — TÜL PERDE (Seviye 5+):
/// Peştemal (Hamam) ve Uçurtma (Piknik) engelinin AYNI mekaniği:
/// ekranı kaplar, aşağı kaydırarak/silerek kaldırılır (kaldırılana kadar görüş kapalı,
/// zaman ve sabır yarı hızda akar).
enum TulleObstaclePhase { warning, covered }

class TulleCurtainEvent {
  TulleCurtainEvent({this.warningDuration = 1.0, this.coverDuration = 3.4})
    : warningRemaining = warningDuration,
      coverRemaining = coverDuration;

  final double warningDuration;
  final double coverDuration;

  TulleObstaclePhase phase = TulleObstaclePhase.warning;
  double warningRemaining;
  double coverRemaining;
  double swipeOffsetY = 0.0;
  double flutterPhase = 0.0;
}

/// ENGEL 3 — TAŞAN ÇAYDANLIK BUHARI (Seviye 6+):
/// Piknikteki mangal dumanı mantığı: yumuşak, solgun, yarı saydam buhar ekranı kaplar
/// ve birkaç saniye sonra kendiliğinden dağılır. Sert beyaz flaş KULLANILMAZ.
enum TeapotSteamPhase { warning, active }

class TeapotSteamEvent {
  TeapotSteamEvent({this.warningDuration = 1.0, this.activeDuration = 4.2})
    : warningRemaining = warningDuration,
      activeRemaining = activeDuration;

  final double warningDuration;
  final double activeDuration;

  TeapotSteamPhase phase = TeapotSteamPhase.warning;
  double warningRemaining;
  double activeRemaining;
  double driftPhase = 0.0;

  double get density {
    if (phase == TeapotSteamPhase.warning) {
      return (1.0 - (warningRemaining / warningDuration)).clamp(0.0, 1.0) *
          0.22;
    }
    final elapsed = activeDuration - activeRemaining;
    if (elapsed < 0.6) return (elapsed / 0.6).clamp(0.0, 1.0);
    if (activeRemaining < 1.0) return (activeRemaining / 1.0).clamp(0.0, 1.0);
    return 1.0;
  }

  double get aimDriftRadians {
    if (phase != TeapotSteamPhase.active) return 0.0;
    return sin(driftPhase * 2.1) * 0.14 * density;
  }

  double get chargeDriftDelta {
    if (phase != TeapotSteamPhase.active) return 0.0;
    return cos(driftPhase * 1.7) * 0.05 * density;
  }
}

/// ENGEL 4 — TEPSİYLE ÇAY DAĞITAN GELİN (Seviye 7+):
/// Hedef DEĞİLDİR! Salonun ortasından çay tepsisiyle geçer; simit çarparsa
/// -1 can ve "Çaylar döküldü!" uyarısı! Geçerken sabır yarı hızda akar.
enum TeaBridePhase { warning, crossing }

class TeaServingBrideEvent {
  TeaServingBrideEvent({
    required this.fromLeft,
    this.warningDuration = 1.15,
    this.speed = 110.0,
  }) : warningRemaining = warningDuration,
       position = Offset(
         fromLeft ? -26.0 : 416.0,
         AltinGunuLayout.teaBrideLaneY,
       );

  final bool fromLeft;
  final double warningDuration;
  final double speed;
  final double laneY = AltinGunuLayout.teaBrideLaneY;
  final double hitRadius = 26.0;

  TeaBridePhase phase = TeaBridePhase.warning;
  double warningRemaining;
  Offset position;
  double walkPhase = 0.0;
  bool wasHit = false;

  bool get isFinished =>
      phase == TeaBridePhase.crossing &&
      (fromLeft ? position.dx > 422.0 : position.dx < -32.0);
}

/// BONUS — ÇEYREK ALTIN (+1 Can, Seviye 6+):
/// Havada süzülen babannenin çeyrek altını! Simit isabet ederse +1 can (maks 5)
/// ve "Altın kurtuldu!". Hedef/yıldız sayacına SAYILMAZ; kaçarsa ceza yok!
class QuarterGoldBonusEvent {
  QuarterGoldBonusEvent({required this.fromLeft, this.speed = 68.0})
    : position = Offset(
        fromLeft
            ? AltinGunuLayout.quarterGoldMinX - 24.0
            : AltinGunuLayout.quarterGoldMaxX + 24.0,
        AltinGunuLayout.quarterGoldY,
      );

  final bool fromLeft;
  final double speed;
  final double hitRadius = 30.0;

  Offset position;
  double shimmerPhase = 0.0;
  bool caught = false;
  double caughtAnimTimer = 0.0;

  bool get isOffScreen => fromLeft
      ? position.dx > AltinGunuLayout.quarterGoldMaxX + 40.0
      : position.dx < AltinGunuLayout.quarterGoldMinX - 40.0;
}

class AltinGunuFlyingSimit {
  AltinGunuFlyingSimit({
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

  double get scale => 0.88 + (altitude / max(1.0, peakZ)) * 0.34;

  Offset get landingPoint => target;
}

class AltinGunuTopNotice {
  AltinGunuTopNotice({
    required this.text,
    required this.accentColor,
    required this.duration,
  }) : remaining = duration;

  final String text;
  final Color accentColor;
  final double duration;
  double remaining;
}

/// Altın Günü yeni açılan hedef ve engeller için tek seferlik ipucu türleri.
enum AltinGunuMechanicTip {
  slipperAndYoungWoman,
  dancingTeyzes,
  tulleAndMotherInLaw,
  steamAndQuarterGold,
  teaBride,
  snatcherKids,
}

class AltinGunuHudSnapshot {
  const AltinGunuHudSnapshot({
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
    required this.isSlipperDazed,
    required this.isTulleCovered,
    required this.isSteamActive,
    required this.isTeaBrideCrossing,
    required this.hasQuarterGold,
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
  final bool isSlipperDazed;
  final bool isTulleCovered;
  final bool isSteamActive;
  final bool isTeaBrideCrossing;
  final bool hasQuarterGold;
  final String topNoticeText;
  final AltinGunuMechanicTip? activeTip;

  @override
  bool operator ==(Object other) {
    return other is AltinGunuHudSnapshot &&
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
        other.isSlipperDazed == isSlipperDazed &&
        other.isTulleCovered == isTulleCovered &&
        other.isSteamActive == isSteamActive &&
        other.isTeaBrideCrossing == isTeaBrideCrossing &&
        other.hasQuarterGold == hasQuarterGold &&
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
    isSlipperDazed,
    isTulleCovered,
    isSteamActive,
    isTeaBrideCrossing,
    hasQuarterGold,
    topNoticeText,
    activeTip,
  );
}
