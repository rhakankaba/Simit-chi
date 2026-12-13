import 'dart:math';
import 'dart:ui';

import '../mechanics/throw_mechanics.dart';
import '../../ui/features/game/view_models/game_view_model.dart';

/// Köy Düğünü (6. Ana Bölüm) sahnesindeki tüm sabit ve hareketli konumlar.
/// Tüm hedefler `SharedThrowMechanics.playerPos` (195, 626) noktasından
/// `maxThrowDistance` (485 px) menzili içinde kalır.
class DugunLayout {
  DugunLayout._();

  /// Sol kenarda Gelin & Damat masası (piste bakan).
  static const Rect coupleTableRect = Rect.fromLTWH(80.0, 294.0, 28.0, 108.0);
  static const Offset bridePos = Offset(52.0, 322.0);
  static const Offset groomPos = Offset(52.0, 376.0);

  /// Karşıda (üst-ortada) Davulcu & Zurnacı köy orkestrası.
  static const Offset davulcuPos = Offset(164.0, 192.0);
  static const Offset zurnaciPos = Offset(226.0, 192.0);

  /// Hemen sağımızda (sağ altta) keşkek/pilav kazanı ve başındaki düğün aşçısı.
  static const Offset cookPos = Offset(306.0, 526.0);
  static const Offset cauldronPos = Offset(348.0, 542.0);

  /// Sağ kenarda arka arkaya dizili sandalyelerde oturan davetliler (zorlukla 2 → 4 → 6 kişi).
  static const List<Offset> chairSeats = [
    Offset(306.0, 274.0), // 0: Ön sıra 1 (Sv 1+)
    Offset(354.0, 256.0), // 1: Arka sıra 1 (Sv 1+)
    Offset(306.0, 344.0), // 2: Ön sıra 2 (Sv 2+)
    Offset(354.0, 326.0), // 3: Arka sıra 2 (Sv 2+)
    Offset(306.0, 414.0), // 4: Ön sıra 3 (Sv 3+)
    Offset(354.0, 396.0), // 5: Arka sıra 3 (Sv 3+)
  ];

  /// Gelin-damat masası (sol) ile sandalyelerin (sağ) tam ortasında halay pisti.
  static const Offset halayCenter = Offset(198.0, 354.0);
  static const double halaySwingRangeX = 24.0;
  static const double halayArcHeightY = 14.0;
  static const double halaySpacingX = 28.0;

  /// Belirli bir halay sırası ve fazı için senkronize oyuncu konumu.
  static Offset halayPositionForIndex(int index, int groupSize, double phase) {
    final safeGroup = max(1, groupSize);
    final centered = index - (safeGroup - 1) / 2.0;
    final swingX = sin(phase) * halaySwingRangeX;
    final arcY =
        -cos(phase).abs() * halayArcHeightY +
        sin(phase * 2.0 + index * 0.65).abs() * 4.5;
    final x = (halayCenter.dx + swingX + centered * halaySpacingX).clamp(
      132.0,
      264.0,
    );
    final y = halayCenter.dy + arcY + centered.abs() * 4.0;
    return Offset(x, y);
  }

  /// Engel 1 — Gelinin kız kardeşi yatay geçiş şeridi.
  static const double sisterLaneY = 468.0;

  /// Engel 4 — Pistten alınmayan çocukların halay yanında koştuğu bant.
  static const double runawayKidsMinX = 134.0;
  static const double runawayKidsMaxX = 262.0;
  static const double runawayKidsY = 444.0;

  /// Bonus — Havada süzülen gelin çiçeği (+1 Can).
  static const double bouquetY = 248.0;
  static const double bouquetMinX = 116.0;
  static const double bouquetMaxX = 276.0;
}

/// Köy Düğünü hedef türleri (sahnedeki tüm karakterler simit talep edebilir!).
enum DugunTargetKind {
  bride,
  groom,
  chairGuest,
  davulcu,
  zurnaci,
  cauldronCook,
  halayDancer,
}

enum DugunTargetStatus { waiting, served, left }

/// Köy düğünündeki gerçekçi karakter profilleri.
class DugunCharacterProfile {
  const DugunCharacterProfile({
    required this.name,
    required this.skinColor,
    required this.hairColor,
    required this.outfitColor,
    required this.accentColor,
    this.isFemale = false,
    this.isBride = false,
    this.isGroom = false,
    this.hasMustache = false,
    this.hasHeadscarf = false,
    this.hasHalayHandkerchief = false,
    this.isDavulcu = false,
    this.isZurnaci = false,
    this.isCook = false,
  });

  final String name;
  final Color skinColor;
  final Color hairColor;
  final Color outfitColor;
  final Color accentColor;
  final bool isFemale;
  final bool isBride;
  final bool isGroom;
  final bool hasMustache;
  final bool hasHeadscarf;
  final bool hasHalayHandkerchief;
  final bool isDavulcu;
  final bool isZurnaci;
  final bool isCook;

  static const bride = DugunCharacterProfile(
    name: 'Gelin',
    skinColor: Color(0xFFF6CBB0),
    hairColor: Color(0xFF3F2312),
    outfitColor: Color(0xFFFFFBEB),
    accentColor: Color(0xFFFDA4AF),
    isFemale: true,
    isBride: true,
  );

  static const groom = DugunCharacterProfile(
    name: 'Damat',
    skinColor: Color(0xFFEEC19E),
    hairColor: Color(0xFF1F2937),
    outfitColor: Color(0xFF1E293B),
    accentColor: Color(0xFFDC2626),
    hasMustache: true,
    isGroom: true,
  );

  static const davulcu = DugunCharacterProfile(
    name: 'Davulcu',
    skinColor: Color(0xFFE7B28B),
    hairColor: Color(0xFF292524),
    outfitColor: Color(0xFF991B1B),
    accentColor: Color(0xFFFACC15),
    hasMustache: true,
    isDavulcu: true,
  );

  static const zurnaci = DugunCharacterProfile(
    name: 'Zurnacı',
    skinColor: Color(0xFFEAB791),
    hairColor: Color(0xFF3F3F46),
    outfitColor: Color(0xFF1E3A8A),
    accentColor: Color(0xFFFDE68A),
    hasMustache: true,
    isZurnaci: true,
  );

  static const cauldronCook = DugunCharacterProfile(
    name: 'Aşçı Teyze',
    skinColor: Color(0xFFF3C5A2),
    hairColor: Color(0xFF4B5563),
    outfitColor: Color(0xFF047857),
    accentColor: Color(0xFFF8FAFC),
    isFemale: true,
    hasHeadscarf: true,
    isCook: true,
  );

  static const List<DugunCharacterProfile> chairGuests = [
    DugunCharacterProfile(
      name: 'Kaynana Teyze',
      skinColor: Color(0xFFF3C5A2),
      hairColor: Color(0xFF6B7280),
      outfitColor: Color(0xFF7E22CE),
      accentColor: Color(0xFFFDE68A),
      isFemale: true,
      hasHeadscarf: true,
    ),
    DugunCharacterProfile(
      name: 'Köylü Dede',
      skinColor: Color(0xFFEEC09B),
      hairColor: Color(0xFFE5E7EB),
      outfitColor: Color(0xFF57534E),
      accentColor: Color(0xFFD6D3D1),
      hasMustache: true,
    ),
    DugunCharacterProfile(
      name: 'Şık Abla',
      skinColor: Color(0xFFF5C9A8),
      hairColor: Color(0xFF451A03),
      outfitColor: Color(0xFFDB2777),
      accentColor: Color(0xFFFBCFE8),
      isFemale: true,
    ),
    DugunCharacterProfile(
      name: 'Şehirli Yeğen',
      skinColor: Color(0xFFF1BE99),
      hairColor: Color(0xFF1F2937),
      outfitColor: Color(0xFF0284C7),
      accentColor: Color(0xFFBAE6FD),
    ),
    DugunCharacterProfile(
      name: 'Kınalı Hala',
      skinColor: Color(0xFFF2C29E),
      hairColor: Color(0xFF374151),
      outfitColor: Color(0xFF0D9488),
      accentColor: Color(0xFFFDE68A),
      isFemale: true,
      hasHeadscarf: true,
    ),
    DugunCharacterProfile(
      name: 'Muhtar Dayı',
      skinColor: Color(0xFFEAB68F),
      hairColor: Color(0xFFD1D5DB),
      outfitColor: Color(0xFFB45309),
      accentColor: Color(0xFFFEF3C7),
      hasMustache: true,
    ),
  ];

  static const List<DugunCharacterProfile> halayDancers = [
    DugunCharacterProfile(
      name: 'Halay Başı',
      skinColor: Color(0xFFEBB790),
      hairColor: Color(0xFF1F2937),
      outfitColor: Color(0xFFDC2626),
      accentColor: Color(0xFFFEF08A),
      hasMustache: true,
      hasHalayHandkerchief: true,
    ),
    DugunCharacterProfile(
      name: 'Halaycı Abla',
      skinColor: Color(0xFFF5C9A8),
      hairColor: Color(0xFF451A03),
      outfitColor: Color(0xFF2563EB),
      accentColor: Color(0xFFFDE68A),
      isFemale: true,
    ),
    DugunCharacterProfile(
      name: 'Halaycı Genç',
      skinColor: Color(0xFFF1BE99),
      hairColor: Color(0xFF292524),
      outfitColor: Color(0xFF16A34A),
      accentColor: Color(0xFFDCFCE7),
    ),
    DugunCharacterProfile(
      name: 'Halaycı Teyze',
      skinColor: Color(0xFFF3C5A2),
      hairColor: Color(0xFF4B5563),
      outfitColor: Color(0xFFD97706),
      accentColor: Color(0xFFFEF3C7),
      isFemale: true,
      hasHeadscarf: true,
    ),
  ];
}

/// Sahnedeki simit bekleyen bir düğün hedefi.
class DugunTargetInstance {
  DugunTargetInstance({
    required this.id,
    required this.kind,
    required this.profile,
    required this.position,
    required this.patienceMax,
    required this.patienceLeft,
    this.seatSlot = 0,
    this.halayIndex = 0,
    this.halayGroupSize = 1,
    this.hitRadius = 30.0,
    this.status = DugunTargetStatus.waiting,
    this.stateTimer = 0.0,
    this.speech = '',
    this.speechTimer = 0.0,
  }) : basePosition = position;

  final int id;
  final DugunTargetKind kind;
  final DugunCharacterProfile profile;
  final int seatSlot;
  final int halayIndex;
  final int halayGroupSize;
  final Offset basePosition;
  final double hitRadius;

  Offset position;
  double patienceMax;
  double patienceLeft;
  DugunTargetStatus status;
  double stateTimer;
  String speech;
  double speechTimer;
  double animPhase = 0.0;

  bool get isMoving => kind == DugunTargetKind.halayDancer;

  double get patienceRatio =>
      patienceMax > 0 ? (patienceLeft / patienceMax).clamp(0.0, 1.0) : 0.0;
}

/// ENGEL 1 — GELİNİN KIZ KARDEŞİ (Seviye 3+):
/// Abartılı derecede upuzun saçlı ve aşırı makyajlı gelinin kız kardeşi pistten geçer.
/// 1,5 sn ön uyarılıdır; simit ona çarparsa -1 can! Geçerken sabır yarı hızda akar.
enum BrideSisterPhase { warning, crossing }

class BrideSisterEvent {
  BrideSisterEvent({
    required this.fromLeft,
    this.warningRemaining = 1.5,
    this.speed = 92.0,
    this.hitRadius = 30.0,
    this.laneY = DugunLayout.sisterLaneY,
  }) : position = Offset(
         fromLeft ? -34.0 : SharedThrowMechanics.worldWidth + 34.0,
         laneY,
       );

  final bool fromLeft;
  final double speed;
  final double hitRadius;
  final double laneY;
  double warningRemaining;
  BrideSisterPhase phase = BrideSisterPhase.warning;
  Offset position;
  double walkPhase = 0.0;
  bool wasHit = false;

  bool get isFinished => fromLeft
      ? position.dx > SharedThrowMechanics.worldWidth + 42.0
      : position.dx < -42.0;
}

/// ENGEL 2 — DAMADIN YÜKSEK PROMİLLİ ARKADAŞLARI (Seviye 4+):
/// Yalpalayarak kahramana yaklaşıp omuz atar; 3 sn boyunca nişangâh ve güç kayar/sarsılır.
enum TipsyFriendsPhase { approaching, bumped }

class TipsyFriendsEvent {
  TipsyFriendsEvent({
    required this.fromLeft,
    this.approachRemaining = 1.1,
    this.dazeRemaining = 3.0,
  }) : startPos = Offset(fromLeft ? 64.0 : 256.0, 500.0),
       position = Offset(fromLeft ? 64.0 : 256.0, 500.0);

  final bool fromLeft;
  final Offset startPos;
  double approachRemaining;
  double dazeRemaining;
  TipsyFriendsPhase phase = TipsyFriendsPhase.approaching;
  Offset position;
  double wobblePhase = 0.0;

  double get approachProgress =>
      (1.0 - approachRemaining / 1.1).clamp(0.0, 1.0);

  double get aimWobbleRadians =>
      phase == TipsyFriendsPhase.bumped ? sin(wobblePhase * 7.6) * 0.34 : 0.0;

  double get chargeWobbleDelta =>
      phase == TipsyFriendsPhase.bumped ? sin(wobblePhase * 10.2) * 0.14 : 0.0;
}

/// ENGEL 3 — DAMADIN AMCASI ALNINA PARA YAPIŞTIRDI! (Seviye 6+):
/// Ekranda düğün paraları belirip görüş alanını kapatır; aşağı kaydırarak kaldırılır
/// (atış sayılmaz, 2. parmak destekli, süre ve sabır yarı hızda akar).
enum UncleMoneyPhase { warning, covered }

class UncleMoneyEvent {
  UncleMoneyEvent({this.warningRemaining = 1.0, this.coverRemaining = 3.2});

  double warningRemaining;
  double coverRemaining;
  UncleMoneyPhase phase = UncleMoneyPhase.warning;
  double swipeOffsetY = 0.0;
}

/// ENGEL 4 — PİSTTEN ALINMAYAN ÇOCUKLAR (Seviye 7+):
/// Halay çekenlerin yanında pistte koşan çocuklar; havadaki simit yakınlarından geçerse
/// havada kapıp kaçarlar ("Pistten alınmayan çocuklar simidi kaptı!").
enum RunawayKidsPhase { roaming, snatched }

class RunawayKidsEvent {
  RunawayKidsEvent({
    required this.fromLeft,
    this.durationRemaining = 7.5,
    this.speed = 68.0,
    this.interceptRadius = 30.0,
  }) : position = Offset(
         fromLeft ? DugunLayout.runawayKidsMinX : DugunLayout.runawayKidsMaxX,
         DugunLayout.runawayKidsY,
       ),
       dirX = fromLeft ? 1.0 : -1.0;

  final bool fromLeft;
  final double speed;
  final double interceptRadius;
  double durationRemaining;
  RunawayKidsPhase phase = RunawayKidsPhase.roaming;
  Offset position;
  double dirX;
  double runPhase = 0.0;
  double snatchAnimTimer = 0.0;

  bool get isFinished =>
      (phase == RunawayKidsPhase.roaming && durationRemaining <= 0) ||
      (phase == RunawayKidsPhase.snatched && snatchAnimTimer <= 0);
}

/// BONUS — HAVADA SÜZÜLEN GELİN ÇİÇEĞİ (+1 CAN, Seviye 5+):
/// Gelin çiçeği fırlatır; simit isabet ederse +1 can (maks 5, skor/hedef sayacına eklenmez).
class BrideBouquetEvent {
  BrideBouquetEvent({
    required this.fromLeft,
    this.speed = 46.0,
    this.hitRadius = 30.0,
  }) : position = Offset(
         fromLeft
             ? DugunLayout.bouquetMinX - 16.0
             : DugunLayout.bouquetMaxX + 16.0,
         DugunLayout.bouquetY,
       );

  final bool fromLeft;
  final double speed;
  final double hitRadius;
  Offset position;
  bool caught = false;
  double caughtAnimTimer = 0.0;
  double bobPhase = 0.0;

  bool get isOffScreen => fromLeft
      ? position.dx > DugunLayout.bouquetMaxX + 26.0
      : position.dx < DugunLayout.bouquetMinX - 26.0;
}

/// Yeni bir Köy Düğünü mekaniği ilk kez geldiğinde gösterilen tek seferlik ipucu.
enum DugunMechanicTip {
  halayAndSister,
  tipsyFriends,
  bouquet,
  uncleMoney,
  runawayKids,
}

/// Köy Düğünü havada parabolik uçan simit.
class DugunFlyingSimit {
  DugunFlyingSimit({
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

class DugunTopNotice {
  DugunTopNotice({
    required this.text,
    required this.accentColor,
    required double duration,
  }) : remaining = duration;

  final String text;
  final Color accentColor;
  double remaining;
}

class DugunHudSnapshot {
  const DugunHudSnapshot({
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
    required this.isSisterCrossing,
    required this.isDazed,
    required this.isMoneyCovered,
    required this.isRunawayKidsActive,
    required this.hasBouquet,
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
  final bool isSisterCrossing;
  final bool isDazed;
  final bool isMoneyCovered;
  final bool isRunawayKidsActive;
  final bool hasBouquet;
  final String topNoticeText;
  final DugunMechanicTip? activeTip;

  @override
  bool operator ==(Object other) {
    return other is DugunHudSnapshot &&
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
        other.isSisterCrossing == isSisterCrossing &&
        other.isDazed == isDazed &&
        other.isMoneyCovered == isMoneyCovered &&
        other.isRunawayKidsActive == isRunawayKidsActive &&
        other.hasBouquet == hasBouquet &&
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
    isSisterCrossing,
    isDazed,
    isMoneyCovered,
    isRunawayKidsActive,
    hasBouquet,
    topNoticeText,
    activeTip,
  );
}
