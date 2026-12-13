import 'dart:math';
import 'dart:ui';

import '../../ui/features/game/view_models/game_view_model.dart';

/// "Asker Uğurlaması" (10. ve Son Ana Bölüm) Otogar sahnesindeki tüm sabit ve
/// hareketli bölgelerin geometrisi.
/// Tüm hedef ve bonus noktaları `SharedThrowMechanics.playerPos` (195, 626)
/// konumundan `maxThrowDistance` (485 px) menzili içinde kalır.
class AskerUgurlamaLayout {
  AskerUgurlamaLayout._();

  /// Perona yanaşmış sabit şehirlerarası yolcu otobüsü konumu (tüm olay yanında geçer!).
  static const double parkedBusX = 195.0;
  static const double busLaneY = 201.0;

  /// Arka plandan geçen asker konvoyu şeridi (sabit otobüsün arkasında).
  static const double convoyLaneY = 148.0;

  /// Otobüs bagajına bavul taşıyan hareketli Muavin koridoru (Seviye 3+).
  static const double muavinY = 256.0;
  static const double muavinMinX = 112.0;
  static const double muavinMaxX = 278.0;

  /// Kenarda davul çalan Davulcu (Sv 2+) ve Zurnacı (Sv 4+).
  static const Offset davulcuPos = Offset(52.0, 290.0);
  static const Offset zurnaciPos = Offset(338.0, 290.0);

  /// Askerin Annesi ve Babası (Seviye 1+ — kadın ve erkek ayrı ses havuzu).
  static const Offset motherPos = Offset(126.0, 292.0);
  static const Offset fatherPos = Offset(264.0, 292.0);

  /// Asker adayı — sırtına kırmızı ay-yıldızlı tül örtü bağlı!
  /// Sv 1–4 sabit peron ortası; Sv 5+ arkadaşlarının omuzlarında havaya atılır!
  static const Offset soldierBasePos = Offset(195.0, 344.0);
  static const double soldierTossMinX = 128.0;
  static const double soldierTossMaxX = 262.0;

  /// Peron kenarlarındaki akrabalar (Sv 1: 1 -> Sv 10: 5; kadın/erkek dönüşümlü).
  static const List<Offset> relativeSeats = [
    Offset(54.0, 372.0), // 0: Sol orta akraba (kadın)
    Offset(336.0, 372.0), // 1: Sağ orta akraba (erkek)
    Offset(54.0, 464.0), // 2: Sol ön akraba (kadın)
    Offset(336.0, 464.0), // 3: Sağ ön akraba (erkek)
    Offset(195.0, 292.0), // 4: Peron orta-üst akraba (kadın)
  ];

  /// Hareketli arkadaşlar & halay pisti alanı (Sv 1: 2 -> Sv 10: 6).
  static const double friendsMinX = 104.0;
  static const double friendsMaxX = 286.0;
  static const List<double> friendsLaneYs = [
    404.0,
    438.0,
    472.0,
    404.0,
    438.0,
    472.0,
  ];

  /// Kına tepsisi taşıyan yenge (Sv 7+ — hareketli ENGEL, çarparsa -1 Can!).
  static const double yengeLaneY = 366.0;

  /// Bonus "Enişteden harçlığı kap!" (+1 Can, Sv 5+) uçan para hattı
  /// (üst hedef sırasından `y=290..292` ayrık ve menzil içinde!).
  static const double harclikY = 246.0;
  static const double harclikMinX = 62.0;
  static const double harclikMaxX = 328.0;
}

/// Asker Uğurlaması hedef türleri.
/// NOT: Kına tepsisi taşıyan yenge HEDEF DEĞİLDİR; yalnızca hareketli engeldir.
enum AskerTargetKind {
  soldier,
  mother,
  father,
  relativeFemale,
  relativeMale,
  friend,
  muavin,
  davulcu,
  zurnaci,
}

enum AskerTargetStatus { waiting, served, left }

/// Otogar uğurlaması 2D karakter profilleri (markasız, renkli, sıcak Türk karakterleri).
class AskerCharacterProfile {
  const AskerCharacterProfile({
    required this.name,
    required this.skinColor,
    required this.hairColor,
    required this.outfitColor,
    required this.accentColor,
    this.isFemale = false,
    this.hasHeadscarf = false,
    this.hasMustache = false,
    this.hasRedTulleCape = false,
    this.hasDrum = false,
    this.hasZurna = false,
    this.hasSuitcase = false,
    this.isElderly = false,
  });

  final String name;
  final Color skinColor;
  final Color hairColor;
  final Color outfitColor;
  final Color accentColor;
  final bool isFemale;
  final bool hasHeadscarf;
  final bool hasMustache;

  /// Kritik detay: Asker adayının sırtına bağlanmış kırmızı ay-yıldızlı tül örtü!
  final bool hasRedTulleCape;
  final bool hasDrum;
  final bool hasZurna;
  final bool hasSuitcase;
  final bool isElderly;

  static const AskerCharacterProfile soldier = AskerCharacterProfile(
    name: 'Asker Adayı',
    skinColor: Color(0xFFF3C6A5),
    hairColor: Color(0xFF1F2937),
    outfitColor: Color(0xFF1E3A8A),
    accentColor: Color(0xFFDC2626),
    hasRedTulleCape: true,
  );

  static const AskerCharacterProfile mother = AskerCharacterProfile(
    name: 'Askerin Annesi',
    skinColor: Color(0xFFF4C8A8),
    hairColor: Color(0xFF6B7280),
    outfitColor: Color(0xFF9F1239),
    accentColor: Color(0xFFFCE7F3),
    isFemale: true,
    hasHeadscarf: true,
  );

  static const AskerCharacterProfile father = AskerCharacterProfile(
    name: 'Askerin Babası',
    skinColor: Color(0xFFEBB996),
    hairColor: Color(0xFF9CA3AF),
    outfitColor: Color(0xFF334155),
    accentColor: Color(0xFFE2E8F0),
    hasMustache: true,
    isElderly: true,
  );

  static const AskerCharacterProfile muavin = AskerCharacterProfile(
    name: 'Muavin',
    skinColor: Color(0xFFF2C4A2),
    hairColor: Color(0xFF292524),
    outfitColor: Color(0xFF0284C7),
    accentColor: Color(0xFFBAE6FD),
    hasSuitcase: true,
  );

  static const AskerCharacterProfile davulcu = AskerCharacterProfile(
    name: 'Davulcu',
    skinColor: Color(0xFFEBB996),
    hairColor: Color(0xFF1C1917),
    outfitColor: Color(0xFFB45309),
    accentColor: Color(0xFFFEF08A),
    hasMustache: true,
    hasDrum: true,
  );

  static const AskerCharacterProfile zurnaci = AskerCharacterProfile(
    name: 'Zurnacı',
    skinColor: Color(0xFFF0C09B),
    hairColor: Color(0xFF292524),
    outfitColor: Color(0xFF0F766E),
    accentColor: Color(0xFFCCFBF1),
    hasMustache: true,
    hasZurna: true,
  );

  static const List<AskerCharacterProfile> relatives = [
    AskerCharacterProfile(
      name: 'Hala',
      skinColor: Color(0xFFF3C5A2),
      hairColor: Color(0xFF5C3A21),
      outfitColor: Color(0xFF7C3AED),
      accentColor: Color(0xFFEDE9FE),
      isFemale: true,
      hasHeadscarf: true,
    ),
    AskerCharacterProfile(
      name: 'Dayı',
      skinColor: Color(0xFFEBB894),
      hairColor: Color(0xFF6B7280),
      outfitColor: Color(0xFF15803D),
      accentColor: Color(0xFFBBF7D0),
      hasMustache: true,
      isElderly: true,
    ),
    AskerCharacterProfile(
      name: 'Teyze',
      skinColor: Color(0xFFF4C8A8),
      hairColor: Color(0xFF4B5563),
      outfitColor: Color(0xFFD97706),
      accentColor: Color(0xFFFEF3C7),
      isFemale: true,
      hasHeadscarf: true,
    ),
    AskerCharacterProfile(
      name: 'Amca',
      skinColor: Color(0xFFEDC09C),
      hairColor: Color(0xFF9CA3AF),
      outfitColor: Color(0xFF1D4ED8),
      accentColor: Color(0xFFBFDBFE),
      hasMustache: true,
      isElderly: true,
    ),
    AskerCharacterProfile(
      name: 'Kuzen',
      skinColor: Color(0xFFF6CBAE),
      hairColor: Color(0xFF3F2312),
      outfitColor: Color(0xFFDB2777),
      accentColor: Color(0xFFFBCFE8),
      isFemale: true,
    ),
  ];

  static const List<AskerCharacterProfile> friends = [
    AskerCharacterProfile(
      name: 'Kanka 1',
      skinColor: Color(0xFFF3C6A5),
      hairColor: Color(0xFF1C1917),
      outfitColor: Color(0xFFDC2626),
      accentColor: Color(0xFFFEF08A),
    ),
    AskerCharacterProfile(
      name: 'Kanka 2',
      skinColor: Color(0xFFEEC19E),
      hairColor: Color(0xFF451A03),
      outfitColor: Color(0xFF2563EB),
      accentColor: Color(0xFFFFFFFF),
    ),
    AskerCharacterProfile(
      name: 'Kanka 3',
      skinColor: Color(0xFFF5CBAE),
      hairColor: Color(0xFF292524),
      outfitColor: Color(0xFF16A34A),
      accentColor: Color(0xFFBBF7D0),
    ),
    AskerCharacterProfile(
      name: 'Kanka 4',
      skinColor: Color(0xFFF0C09B),
      hairColor: Color(0xFF3F2312),
      outfitColor: Color(0xFFEA580C),
      accentColor: Color(0xFFFFEDD5),
    ),
    AskerCharacterProfile(
      name: 'Kanka 5',
      skinColor: Color(0xFFF4C8A8),
      hairColor: Color(0xFF1F2937),
      outfitColor: Color(0xFF0891B2),
      accentColor: Color(0xFFCFFAFE),
    ),
    AskerCharacterProfile(
      name: 'Kanka 6',
      skinColor: Color(0xFFF2C3A0),
      hairColor: Color(0xFF451A03),
      outfitColor: Color(0xFF9333EA),
      accentColor: Color(0xFFF3E8FF),
    ),
  ];
}

/// Sahnedeki simit bekleyen bir Asker Uğurlaması hedefi.
class AskerTargetInstance {
  AskerTargetInstance({
    required this.id,
    required this.kind,
    required this.profile,
    required this.position,
    required this.patienceMax,
    required this.patienceLeft,
    this.slotIndex = 0,
    this.moveDirX = 1.0,
    this.moveSpeed = 0.0,
    this.movePhase = 0.0,
    this.isTossedInAir = false,
    this.isHalayDancing = false,
    this.hitRadius = 31.0,
    this.status = AskerTargetStatus.waiting,
    this.stateTimer = 0.0,
    this.speech = '',
    this.speechTimer = 0.0,
  }) : basePosition = position;

  final int id;
  final AskerTargetKind kind;
  final AskerCharacterProfile profile;
  final int slotIndex;
  final Offset basePosition;
  final double hitRadius;

  Offset position;
  double moveDirX;
  double moveSpeed;
  double movePhase;

  /// Sv 5+'da arkadaşlar askeri omuzlarına alıp havaya atar!
  bool isTossedInAir;

  /// Sv 4+'da arkadaşlar el ele halay çeker!
  bool isHalayDancing;

  double patienceMax;
  double patienceLeft;
  AskerTargetStatus status;
  double stateTimer;
  String speech;
  double speechTimer;
  double animPhase = 0.0;

  bool get isMoving =>
      kind == AskerTargetKind.friend ||
      kind == AskerTargetKind.muavin ||
      (kind == AskerTargetKind.soldier && isTossedInAir);

  double get patienceRatio =>
      patienceMax > 0 ? (patienceLeft / patienceMax).clamp(0.0, 1.0) : 0.0;

  bool get isUrgent =>
      status == AskerTargetStatus.waiting && patienceRatio < 0.35;
}

/// Peron 2'ye yanaşmış SABİT şehirlerarası yolcu otobüsü (markasız, yazısız).
/// Otobüs hareket etmez; bagaj kapağı ve kapısı açık halde bekler, tüm uğurlama yanında geçer!
class OtogarPassingBus {
  OtogarPassingBus({
    this.x = AskerUgurlamaLayout.parkedBusX,
    this.dirX = 1.0,
    this.speed = 0.0,
  });

  double x;
  double dirX;
  double speed;
  double hazardPhase = 0.0;

  /// Otobüs peronda sabit beklediği için bagajı daima açık ve yüklemeye hazırdır.
  bool get isParkedForLuggage => true;
}

/// ENGEL 1 — MEŞALE DUMANI (Seviye 3+):
/// "Arkadaşlar meşale yaktı!" — Piknik mangal devrilmesi mantığı: sıcak kızıl-turuncu
/// yumuşak yarı saydam duman ekranı kaplar, birkaç saniye sonra kendiliğinden dağılır.
/// Sert beyaz flaş KULLANILMAZ.
enum FlareSmokePhase { warning, active }

class FlareSmokeEvent {
  FlareSmokeEvent({this.warningDuration = 0.95, this.activeDuration = 4.0})
    : warningRemaining = warningDuration,
      activeRemaining = activeDuration;

  final double warningDuration;
  final double activeDuration;

  FlareSmokePhase phase = FlareSmokePhase.warning;
  double warningRemaining;
  double activeRemaining;
  double driftPhase = 0.0;

  double get density {
    if (phase == FlareSmokePhase.warning) {
      return (1.0 - (warningRemaining / warningDuration)).clamp(0.0, 1.0) *
          0.22;
    }
    final elapsed = activeDuration - activeRemaining;
    if (elapsed < 0.6) return (elapsed / 0.6).clamp(0.0, 1.0);
    if (activeRemaining < 1.0) return (activeRemaining / 1.0).clamp(0.0, 1.0);
    return 1.0;
  }

  double get aimDriftRadians {
    if (phase != FlareSmokePhase.active) return 0.0;
    return sin(driftPhase * 2.1) * 0.13 * density;
  }

  double get chargeDriftDelta {
    if (phase != FlareSmokePhase.active) return 0.0;
    return cos(driftPhase * 1.7) * 0.045 * density;
  }
}

/// ENGEL 2 — AY-YILDIZLI TÜL YÜZÜNE ÇARPTI (Seviye 5+):
/// Hamam Peştemal / Piknik Uçurtma / Altın Günü Tül mantığı:
/// askerin boynuna/sırtına bağladığı üzerinde ay-yıldız işleme olan kırmızı tül
/// ekranı kaplar, AŞAĞI KAYDIRARAK hemen kaldırılır (atış sayılmaz, zaman 0.5× akar).
enum CrescentTullePhase { warning, covered }

class CrescentTulleEvent {
  CrescentTulleEvent({this.warningDuration = 1.0, this.coverDuration = 3.4})
    : warningRemaining = warningDuration,
      coverRemaining = coverDuration;

  final double warningDuration;
  final double coverDuration;

  CrescentTullePhase phase = CrescentTullePhase.warning;
  double warningRemaining;
  double coverRemaining;
  double swipeOffsetY = 0.0;
  double flutterPhase = 0.0;
}

/// ENGEL 3 — ASKER KONVOYU ORTALIĞI SALLADI (Seviye 6+):
/// Otobüsün arkasından neşeyle korna çalarak geçen asker konvoyu ortalığı sallar;
/// nişangâh ve güç doldurma birkaç saniye şaşar, sonra kendiliğinden düzelir.
enum ConvoyShakePhase { warning, shaking }

class ConvoyShakeEvent {
  ConvoyShakeEvent({
    required this.fromLeft,
    this.warningDuration = 0.95,
    this.shakeDuration = 2.8,
  }) : warningRemaining = warningDuration,
       shakeRemaining = shakeDuration,
       convoyX = fromLeft ? -90.0 : 480.0;

  final bool fromLeft;
  final double warningDuration;
  final double shakeDuration;

  ConvoyShakePhase phase = ConvoyShakePhase.warning;
  double warningRemaining;
  double shakeRemaining;
  double convoyX;
  double wobblePhase = 0.0;

  double get aimWobbleRadians {
    if (phase != ConvoyShakePhase.shaking) return 0.0;
    final fade = (shakeRemaining / shakeDuration).clamp(0.0, 1.0);
    return sin(wobblePhase * 8.2) * 0.25 * (0.45 + 0.55 * fade);
  }

  double get chargeWobbleDelta {
    if (phase != ConvoyShakePhase.shaking) return 0.0;
    return cos(wobblePhase * 6.4) * 0.07;
  }
}

/// ENGEL 4 — KINA TEPSİSİ TAŞIYAN YENGE (Seviye 7+):
/// Hareketli ENGELDİR (hedef DEĞİL!). Ekrandan kına tepsisiyle geçerken
/// "Su gibi git gel yengem." der (seslendirmesi ASLA kesilmez!).
/// Simit çarparsa -1 Can; çarpmadan geçerse ceza yok.
enum HennaYengePhase { warning, crossing }

class HennaTrayYengeEvent {
  HennaTrayYengeEvent({
    required this.fromLeft,
    this.warningDuration = 1.05,
    this.speed = 86.0,
  }) : warningRemaining = warningDuration,
       position = Offset(
         fromLeft ? -26.0 : 416.0,
         AskerUgurlamaLayout.yengeLaneY,
       );

  final bool fromLeft;
  final double warningDuration;
  final double speed;
  final double laneY = AskerUgurlamaLayout.yengeLaneY;
  final double hitRadius = 26.0;

  HennaYengePhase phase = HennaYengePhase.warning;
  double warningRemaining;
  Offset position;
  double walkPhase = 0.0;
  bool wasHit = false;
  String speech = '';
  double speechTimer = 0.0;

  /// Geçiş mesafesi 448 px; 86 px/sn hızla ~5.21 sn ekranda kalır (> replik süresi).
  double get estimatedCrossingSeconds => 448.0 / max(1.0, speed);

  bool get isFinished =>
      phase == HennaYengePhase.crossing &&
      (fromLeft ? position.dx > 422.0 : position.dx < -32.0);
}

/// BONUS — ENİŞTEDEN HARÇLIK (+1 Can, Seviye 5+):
/// "Enişteden harçlığı kap!" — Havada süzülen stilize uçan para!
/// Simit isabet ederse +1 Can (maks 5); skor/hedef sayacına SAYILMAZ, kaçarsa ceza yok!
class UncleHarclikBonusEvent {
  UncleHarclikBonusEvent({required this.fromLeft, this.speed = 66.0})
    : position = Offset(
        fromLeft
            ? AskerUgurlamaLayout.harclikMinX - 24.0
            : AskerUgurlamaLayout.harclikMaxX + 24.0,
        AskerUgurlamaLayout.harclikY,
      );

  final bool fromLeft;
  final double speed;
  final double hitRadius = 31.0;

  Offset position;
  double flutterPhase = 0.0;
  bool caught = false;
  double caughtAnimTimer = 0.0;

  bool get isOffScreen => fromLeft
      ? position.dx > AskerUgurlamaLayout.harclikMaxX + 38.0
      : position.dx < AskerUgurlamaLayout.harclikMinX - 38.0;
}

class AskerFlyingSimit {
  AskerFlyingSimit({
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

class AskerTopNotice {
  AskerTopNotice({
    required this.text,
    required this.accentColor,
    required this.duration,
  }) : remaining = duration;

  final String text;
  final Color accentColor;
  final double duration;
  double remaining;
}

enum AskerMechanicTip {
  davulcuAndFriends,
  flareAndMuavin,
  halayAndZurnaci,
  tulleTossAndHarclik,
  convoyShake,
  hennaYenge,
}

class AskerUgurlamaHudSnapshot {
  const AskerUgurlamaHudSnapshot({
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
    required this.isFlareActive,
    required this.isTulleCovered,
    required this.isConvoyShaking,
    required this.isYengeCrossing,
    required this.hasHarclikBonus,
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
  final bool isFlareActive;
  final bool isTulleCovered;
  final bool isConvoyShaking;
  final bool isYengeCrossing;
  final bool hasHarclikBonus;
  final String topNoticeText;
  final AskerMechanicTip? activeTip;

  @override
  bool operator ==(Object other) {
    return other is AskerUgurlamaHudSnapshot &&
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
        other.isFlareActive == isFlareActive &&
        other.isTulleCovered == isTulleCovered &&
        other.isConvoyShaking == isConvoyShaking &&
        other.isYengeCrossing == isYengeCrossing &&
        other.hasHarclikBonus == hasHarclikBonus &&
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
    isFlareActive,
    isTulleCovered,
    isConvoyShaking,
    isYengeCrossing,
    hasHarclikBonus,
    topNoticeText,
    activeTip,
  );
}
