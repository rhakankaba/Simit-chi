import 'dart:math';
import 'dart:ui';

import '../../ui/features/game/view_models/game_view_model.dart';

/// "Mahalle Maçı" (9. Ana Bölüm) sokak arası toprak arsa sahnesindeki tüm sabit
/// ve hareketli bölgelerin geometrisi.
/// Tüm hedef ve bonus noktaları `SharedThrowMechanics.playerPos` (195, 626)
/// konumundan `maxThrowDistance` (485 px) menzili içinde kalır.
class MahalleMaciLayout {
  MahalleMaciLayout._();

  /// Arsa oyun sahasının toprak zemini sınırları.
  static const Rect pitchRect = Rect.fromLTWH(44.0, 276.0, 302.0, 232.0);

  /// Sol ve sağ taş kaleler (ceketler ve okul çantaları kale direği).
  static const Offset leftGoalCenter = Offset(58.0, 368.0);
  static const Offset rightGoalCenter = Offset(332.0, 368.0);
  static const double goalkeeperMinY = 324.0;
  static const double goalkeeperMaxY = 412.0;

  /// Balkondaki teyze (Seviye 5+) — arka sol apartman balkonunda.
  /// `playerPos` (195, 626) uzaklığı ~420 px (<= 485 px).
  static const Offset balconyAuntiePos = Offset(114.0, 214.0);

  /// Kapıdaki bakkal amca (Seviye 2+) — arka sağ sokak bakkalı kapısında.
  /// `playerPos` (195, 626) uzaklığı ~417 px (<= 485 px).
  static const Offset bakkalAmcaPos = Offset(312.0, 226.0);

  /// Kenarda oturan seyirci çocuklar (eski sandalye, boş bidon, tel örgü kenarı).
  static const List<Offset> spectatorSeats = [
    Offset(48.0, 468.0), // 0: Sol kenar eski sandalye (Seviye 1+)
    Offset(342.0, 468.0), // 1: Sağ kenar boş bidon/tuğla yanı (Seviye 3+)
    Offset(195.0, 250.0), // 2: Üst tel örgü kenarı (Seviye 6+)
  ];

  /// Top getiren küçük çocuk — üst-sol taş yığınının üstünde bekler, ara sıra
  /// kenara koşup topu getirir (Seviye 2+).
  static const Offset ballRetrieverStonePos = Offset(66.0, 266.0);
  static const double ballRetrieverMaxX = 138.0;

  /// Sahada topun peşinde koşan oynayan çocuklar için güvenli oyun alanı.
  static const double fieldMinX = 96.0;
  static const double fieldMaxX = 294.0;
  static const double fieldMinY = 296.0;
  static const double fieldMaxY = 492.0;

  /// Mahalle abisi (Seviye 7+ — hareketli ENGEL, hedef DEĞİL!) geçiş koridoru.
  static const double abiLaneY = 348.0;

  /// Bonus salçalı ekmek (+1 Can, Seviye 5+) balkondan havada süzülme bölgesi.
  static const double salcaliStartY = 252.0;
  static const double salcaliEndY = 326.0;
  static const double salcaliMinX = 64.0;
  static const double salcaliMaxX = 326.0;
}

/// Mahalle Maçı hedef türleri.
/// NOT: Mahalle abisi HEDEF DEĞİLDİR; yalnızca hareketli bir engeldir.
enum MahalleTargetKind {
  playingKid,
  goalkeeper,
  ballRetriever,
  spectatorKid,
  bakkalAmca,
  balconyAuntie,
}

enum MahalleTargetStatus {
  waiting,
  served,
  left,

  /// "Annesi yemeğe çağırdı!" olayıyla ceza vermeden sahadan kaçan hedef.
  calledHome,
}

/// Renkli, gerçekçi 2D mahalle karakter profilleri (markasız, armasız, sade formalar).
class MahalleCharacterProfile {
  const MahalleCharacterProfile({
    required this.name,
    required this.skinColor,
    required this.hairColor,
    required this.jerseyColor,
    required this.shortsColor,
    this.accentColor = const Color(0xFFFDE68A),
    this.hasCap = false,
    this.hasHeadscarf = false,
    this.hasApron = false,
    this.hasMustache = false,
    this.hasGloves = false,
    this.isElderly = false,
    this.isFemale = false,
    this.isChild = true,
  });

  final String name;
  final Color skinColor;
  final Color hairColor;
  final Color jerseyColor;
  final Color shortsColor;
  final Color accentColor;
  final bool hasCap;
  final bool hasHeadscarf;
  final bool hasApron;
  final bool hasMustache;
  final bool hasGloves;
  final bool isElderly;
  final bool isFemale;
  final bool isChild;

  static const List<MahalleCharacterProfile> playingKids = [
    MahalleCharacterProfile(
      name: 'Ali',
      skinColor: Color(0xFFF3C6A5),
      hairColor: Color(0xFF292524),
      jerseyColor: Color(0xFFDC2626),
      shortsColor: Color(0xFF1E293B),
      accentColor: Color(0xFFFFFFFF),
    ),
    MahalleCharacterProfile(
      name: 'Emre',
      skinColor: Color(0xFFEEC19E),
      hairColor: Color(0xFF451A03),
      jerseyColor: Color(0xFF2563EB),
      shortsColor: Color(0xFF0F172A),
      accentColor: Color(0xFFFEF08A),
    ),
    MahalleCharacterProfile(
      name: 'Can',
      skinColor: Color(0xFFF5CBAE),
      hairColor: Color(0xFF3F2312),
      jerseyColor: Color(0xFF16A34A),
      shortsColor: Color(0xFF1E293B),
      accentColor: Color(0xFFBBF7D0),
    ),
    MahalleCharacterProfile(
      name: 'Mert',
      skinColor: Color(0xFFF0C09B),
      hairColor: Color(0xFF1C1917),
      jerseyColor: Color(0xFFEAB308),
      shortsColor: Color(0xFF1E3A8A),
      accentColor: Color(0xFF1E3A8A),
    ),
    MahalleCharacterProfile(
      name: 'Kerem',
      skinColor: Color(0xFFF4C8A8),
      hairColor: Color(0xFF5C3A21),
      jerseyColor: Color(0xFFEA580C),
      shortsColor: Color(0xFF1F2937),
      accentColor: Color(0xFFFFEDD5),
    ),
    MahalleCharacterProfile(
      name: 'Arda',
      skinColor: Color(0xFFF2C3A0),
      hairColor: Color(0xFF292524),
      jerseyColor: Color(0xFF0891B2),
      shortsColor: Color(0xFF0F172A),
      accentColor: Color(0xFFCFFAFE),
    ),
    MahalleCharacterProfile(
      name: 'Berk',
      skinColor: Color(0xFFF6CEB2),
      hairColor: Color(0xFF451A03),
      jerseyColor: Color(0xFF9333EA),
      shortsColor: Color(0xFF1E293B),
      accentColor: Color(0xFFF3E8FF),
    ),
  ];

  static const List<MahalleCharacterProfile> goalkeepers = [
    MahalleCharacterProfile(
      name: 'Panter Burak',
      skinColor: Color(0xFFF3C5A2),
      hairColor: Color(0xFF1F2937),
      jerseyColor: Color(0xFF65A30D),
      shortsColor: Color(0xFF1E293B),
      accentColor: Color(0xFFFEF08A),
      hasGloves: true,
      hasCap: true,
    ),
    MahalleCharacterProfile(
      name: 'Kedi Yusuf',
      skinColor: Color(0xFFF1C19D),
      hairColor: Color(0xFF3F2312),
      jerseyColor: Color(0xFF0EA5E9),
      shortsColor: Color(0xFF0F172A),
      accentColor: Color(0xFFFFFFFF),
      hasGloves: true,
    ),
  ];

  static const MahalleCharacterProfile ballRetriever = MahalleCharacterProfile(
    name: 'Minik Kaan',
    skinColor: Color(0xFFF7D1B6),
    hairColor: Color(0xFF5C3A21),
    jerseyColor: Color(0xFFF59E0B),
    shortsColor: Color(0xFF334155),
    accentColor: Color(0xFFFEF3C7),
    hasCap: true,
  );

  static const List<MahalleCharacterProfile> spectators = [
    MahalleCharacterProfile(
      name: 'Ege',
      skinColor: Color(0xFFF5C9AA),
      hairColor: Color(0xFF3F2312),
      jerseyColor: Color(0xFF14B8A6),
      shortsColor: Color(0xFF334155),
    ),
    MahalleCharacterProfile(
      name: 'Zeynep',
      skinColor: Color(0xFFF6CEB2),
      hairColor: Color(0xFF292524),
      jerseyColor: Color(0xFFEC4899),
      shortsColor: Color(0xFF334155),
      isFemale: true,
    ),
    MahalleCharacterProfile(
      name: 'Deniz',
      skinColor: Color(0xFFF2C4A2),
      hairColor: Color(0xFF451A03),
      jerseyColor: Color(0xFF6366F1),
      shortsColor: Color(0xFF1E293B),
    ),
  ];

  static const MahalleCharacterProfile bakkalAmca = MahalleCharacterProfile(
    name: 'Bakkal Amca',
    skinColor: Color(0xFFEBB996),
    hairColor: Color(0xFFD1D5DB),
    jerseyColor: Color(0xFF1D4ED8),
    shortsColor: Color(0xFF374151),
    accentColor: Color(0xFFFEF3C7),
    hasApron: true,
    hasMustache: true,
    isElderly: true,
    isChild: false,
  );

  static const MahalleCharacterProfile balconyAuntie = MahalleCharacterProfile(
    name: 'Balkondaki Teyze',
    skinColor: Color(0xFFF3C6A5),
    hairColor: Color(0xFF6B7280),
    jerseyColor: Color(0xFF9F1239),
    shortsColor: Color(0xFF4C0519),
    accentColor: Color(0xFFFCE7F3),
    hasHeadscarf: true,
    isFemale: true,
    isChild: false,
  );
}

/// Sahnedeki simit bekleyen bir Mahalle Maçı hedefi.
class MahalleTargetInstance {
  MahalleTargetInstance({
    required this.id,
    required this.kind,
    required this.profile,
    required this.position,
    required this.patienceMax,
    required this.patienceLeft,
    this.slotIndex = 0,
    this.velocity = Offset.zero,
    this.moveSpeed = 0.0,
    this.movePhase = 0.0,
    this.hitRadius = 30.0,
    this.status = MahalleTargetStatus.waiting,
    this.stateTimer = 0.0,
    this.speech = '',
    this.speechTimer = 0.0,
  }) : basePosition = position;

  final int id;
  final MahalleTargetKind kind;
  final MahalleCharacterProfile profile;
  final int slotIndex;
  final Offset basePosition;
  final double hitRadius;

  Offset position;
  Offset velocity;
  double moveSpeed;
  double movePhase;
  double patienceMax;
  double patienceLeft;
  MahalleTargetStatus status;
  double stateTimer;
  String speech;
  double speechTimer;
  double animPhase = 0.0;

  bool get isMoving =>
      kind == MahalleTargetKind.playingKid ||
      kind == MahalleTargetKind.goalkeeper ||
      kind == MahalleTargetKind.ballRetriever;

  double get patienceRatio =>
      patienceMax > 0 ? (patienceLeft / patienceMax).clamp(0.0, 1.0) : 0.0;

  bool get isUrgent =>
      status == MahalleTargetStatus.waiting && patienceRatio < 0.35;
}

/// Sahada çocukların peşinden koştuğu canlı futbol topu.
class MahalleMatchBall {
  MahalleMatchBall({
    this.position = const Offset(195.0, 392.0),
    this.velocity = const Offset(58.0, 32.0),
  });

  Offset position;
  Offset velocity;
  double spinAngle = 0.0;
}

/// ENGEL 1 — TOZ BULUTU (Seviye 3+):
/// Piknikteki mangal devrilmesi dumanı mantığı: yumuşak, solgun, yarı saydam
/// arsa tozu ekranı kaplar, birkaç saniye sonra kendiliğinden dağılır, ceza yok.
/// Sert beyaz flaş veya yanıp sönme KULLANILMAZ.
enum DustCloudPhase { warning, active }

class DustCloudEvent {
  DustCloudEvent({this.warningDuration = 0.95, this.activeDuration = 4.0})
    : warningRemaining = warningDuration,
      activeRemaining = activeDuration;

  final double warningDuration;
  final double activeDuration;

  DustCloudPhase phase = DustCloudPhase.warning;
  double warningRemaining;
  double activeRemaining;
  double driftPhase = 0.0;

  double get density {
    if (phase == DustCloudPhase.warning) {
      return (1.0 - (warningRemaining / warningDuration)).clamp(0.0, 1.0) *
          0.22;
    }
    final elapsed = activeDuration - activeRemaining;
    if (elapsed < 0.65) return (elapsed / 0.65).clamp(0.0, 1.0);
    if (activeRemaining < 1.0) return (activeRemaining / 1.0).clamp(0.0, 1.0);
    return 1.0;
  }

  double get aimDriftRadians {
    if (phase != DustCloudPhase.active) return 0.0;
    return sin(driftPhase * 2.0) * 0.12 * density;
  }

  double get chargeDriftDelta {
    if (phase != DustCloudPhase.active) return 0.0;
    return cos(driftPhase * 1.6) * 0.045 * density;
  }
}

/// ENGEL 2 — TOP SANA ÇARPTI (Seviye 6+):
/// Piknikteki top çarpması mantığı: çizgi film tonunda sevimli ve zararsız top
/// kahramana çarpar, nişan ve güç doldurma bir süre şaşar, sonra kendiliğinden düzelir.
enum BallHitPhase { warning, dazed }

class BallHitHeroEvent {
  BallHitHeroEvent({
    required this.fromLeft,
    this.warningDuration = 0.95,
    this.dazeDuration = 2.7,
  }) : warningRemaining = warningDuration,
       dazeRemaining = dazeDuration,
       startPos = Offset(fromLeft ? 54.0 : 336.0, 396.0);

  final bool fromLeft;
  final double warningDuration;
  final double dazeDuration;
  final Offset startPos;

  BallHitPhase phase = BallHitPhase.warning;
  double warningRemaining;
  double dazeRemaining;
  double wobblePhase = 0.0;

  double get approachProgress =>
      (1.0 - (warningRemaining / warningDuration)).clamp(0.0, 1.0);

  double get aimWobbleRadians {
    if (phase != BallHitPhase.dazed) return 0.0;
    final fade = (dazeRemaining / dazeDuration).clamp(0.0, 1.0);
    return sin(wobblePhase * 8.0) * 0.26 * (0.45 + 0.55 * fade);
  }

  double get chargeWobbleDelta {
    if (phase != BallHitPhase.dazed) return 0.0;
    return cos(wobblePhase * 6.2) * 0.075;
  }
}

/// ENGEL 3 — MAHALLE ABİSİ (Seviye 7+):
/// Maçın ortasından sahanın bir ucundan diğerine yürüyerek geçen, üstü atletli,
/// gür ve esprili mahalle abisi. Hareketli ENGELDİR (hedef DEĞİL!).
/// Simit çarparsa -1 can; çarpmadan geçerse ceza yok.
/// Ekranda kalma süresi (~5.3s) repliğinin süresinden uzun olacak şekilde ayarlanmıştır.
enum MahalleAbisiPhase { warning, crossing }

class MahalleAbisiEvent {
  MahalleAbisiEvent({
    required this.fromLeft,
    this.warningDuration = 1.05,
    this.speed = 84.0,
  }) : warningRemaining = warningDuration,
       position = Offset(fromLeft ? -26.0 : 416.0, MahalleMaciLayout.abiLaneY);

  final bool fromLeft;
  final double warningDuration;
  final double speed;
  final double laneY = MahalleMaciLayout.abiLaneY;
  final double hitRadius = 26.0;

  MahalleAbisiPhase phase = MahalleAbisiPhase.warning;
  double warningRemaining;
  Offset position;
  double walkPhase = 0.0;
  bool wasHit = false;
  String speech = '';
  double speechTimer = 0.0;

  /// Geçiş mesafesi 448 px; 84 px/sn hızla ~5.33 saniye ekranda kalır.
  double get estimatedCrossingSeconds => 448.0 / max(1.0, speed);

  bool get isFinished =>
      phase == MahalleAbisiPhase.crossing &&
      (fromLeft ? position.dx > 422.0 : position.dx < -32.0);
}

/// ENGEL 4 — ANNESİ YEMEĞE ÇAĞIRDI (Seviye 8+, son bölümlerde sıklaşır):
/// Sahadaki rastgele 1 hedef balkondan gelen çağrıyla aniden evine koşar (ceza YOK!).
enum MomDinnerCallPhase { warning, fleeing }

class MomDinnerCallEvent {
  MomDinnerCallEvent({
    required this.targetId,
    required this.targetProfile,
    required this.startPosition,
    this.warningDuration = 0.85,
    this.fleeDuration = 1.35,
  }) : warningRemaining = warningDuration,
       fleeRemaining = fleeDuration,
       runnerPosition = startPosition;

  final int targetId;
  final MahalleCharacterProfile targetProfile;
  final Offset startPosition;
  final double warningDuration;
  final double fleeDuration;

  MomDinnerCallPhase phase = MomDinnerCallPhase.warning;
  double warningRemaining;
  double fleeRemaining;
  Offset runnerPosition;
  double runPhase = 0.0;

  double get fleeProgress =>
      (1.0 - (fleeRemaining / fleeDuration)).clamp(0.0, 1.0);
}

/// BONUS — SALÇALI EKMEK (+1 Can, Seviye 5+):
/// Balkondan havada süzülen yarım ekmek üstü kırmızı salça!
/// Simit isabet ederse +1 can (maks 5) ve "Salçalı ekmek kurtuldu!".
/// Hedef/yıldız sayacına SAYILMAZ; kaçarsa ceza yok, yere iner ve kaybolur.
class SalcaliEkmekBonusEvent {
  SalcaliEkmekBonusEvent({
    required this.fromLeft,
    this.speed = 64.0,
    this.descentSpeed = 12.0,
  }) : position = Offset(
         fromLeft
             ? MahalleMaciLayout.salcaliMinX - 20.0
             : MahalleMaciLayout.salcaliMaxX + 20.0,
         MahalleMaciLayout.salcaliStartY,
       );

  final bool fromLeft;
  final double speed;
  final double descentSpeed;
  final double hitRadius = 31.0;

  Offset position;
  double floatPhase = 0.0;
  bool caught = false;
  double caughtAnimTimer = 0.0;
  bool landedOnGround = false;

  bool get isOffScreen =>
      landedOnGround ||
      (fromLeft
          ? position.dx > MahalleMaciLayout.salcaliMaxX + 36.0
          : position.dx < MahalleMaciLayout.salcaliMinX - 36.0);
}

class MahalleFlyingSimit {
  MahalleFlyingSimit({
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

class MahalleTopNotice {
  MahalleTopNotice({
    required this.text,
    required this.accentColor,
    required this.duration,
  }) : remaining = duration;

  final String text;
  final Color accentColor;
  final double duration;
  double remaining;
}

/// Mahalle Maçı yeni açılan hedef/engel/bonus için tek seferlik ipuçları.
enum MahalleMechanicTip {
  bakkalAndRetriever,
  dustCloud,
  firstGoalkeeper,
  balconyAuntieAndSalcali,
  ballHitHero,
  mahalleAbisi,
  secondGoalkeeperAndMomCall,
}

class MahalleMaciHudSnapshot {
  const MahalleMaciHudSnapshot({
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
    required this.isDustActive,
    required this.isBallDazed,
    required this.isAbiCrossing,
    required this.isMomCalling,
    required this.hasSalcaliEkmek,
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
  final bool isDustActive;
  final bool isBallDazed;
  final bool isAbiCrossing;
  final bool isMomCalling;
  final bool hasSalcaliEkmek;
  final String topNoticeText;
  final MahalleMechanicTip? activeTip;

  @override
  bool operator ==(Object other) {
    return other is MahalleMaciHudSnapshot &&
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
        other.isDustActive == isDustActive &&
        other.isBallDazed == isBallDazed &&
        other.isAbiCrossing == isAbiCrossing &&
        other.isMomCalling == isMomCalling &&
        other.hasSalcaliEkmek == hasSalcaliEkmek &&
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
    isDustActive,
    isBallDazed,
    isAbiCrossing,
    isMomCalling,
    hasSalcaliEkmek,
    topNoticeText,
    activeTip,
  );
}
