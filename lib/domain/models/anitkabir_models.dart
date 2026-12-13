import 'dart:math';
import 'dart:ui';

import '../mechanics/throw_mechanics.dart';

/// Final: Anıtkabir sahnesinin aşamaları.
enum AnitkabirPhase {
  /// Sakin başlangıç ve 3 isabetli simit oynanışı (süre/can/engel/ceza yok!).
  playing,

  /// 3. simit ulaştıktan sonra Hayri Amca simidi ikiye bölüp yarısını çocuğa uzatır.
  sharingSimit,

  /// Kamera yavaşça gökyüzüne ve dalgalanan Türk bayrağına yükselir.
  cameraRise,

  /// Oyun boyunca geçilen 5 mekân sırayla anı fotoğrafı olarak görünür (karakterler el sallar).
  memories,

  /// Son veda ekranı: "Yolun açık olsun simitçi. Oynadığın için teşekkürler!"
  farewell,

  /// Geri tuşu veya arka plana geçişte duraklatma.
  paused,
}

/// Veda anı fotoğrafı sırasındaki 10 ana mekân.
enum FarewellMemoryPlace {
  kiraathane,
  vapur,
  pazar,
  hamam,
  piknik,
  dugun,
  bayram,
  altinGunu,
  mahalleMaci,
  askerUgurlama,
}

class FarewellMemoryCard {
  const FarewellMemoryCard({
    required this.place,
    required this.title,
    required this.caption,
  });

  final FarewellMemoryPlace place;
  final String title;
  final String caption;

  static const List<FarewellMemoryCard> all = [
    FarewellMemoryCard(
      place: FarewellMemoryPlace.kiraathane,
      title: 'Kıraathane',
      caption: 'Çaylar tazelendi, amcalar el sallıyor...',
    ),
    FarewellMemoryCard(
      place: FarewellMemoryPlace.vapur,
      title: 'Kadıköy–Beşiktaş Vapuru',
      caption: 'Boğaz rüzgârında martılar ve yolcular selam veriyor...',
    ),
    FarewellMemoryCard(
      place: FarewellMemoryPlace.pazar,
      title: 'Semt Pazarı',
      caption: 'Teyzeler, pazarcılar ve Tekir seni uğurluyor...',
    ),
    FarewellMemoryCard(
      place: FarewellMemoryPlace.hamam,
      title: 'Türk Hamamı',
      caption: 'Mermer kubbenin altında sıhhatler olsun dilekleri...',
    ),
    FarewellMemoryCard(
      place: FarewellMemoryPlace.piknik,
      title: 'Göl Kenarı Pikniği',
      caption: 'Göl kıyısında mangal, hamak ve sıcacık kahkahalar...',
    ),
    FarewellMemoryCard(
      place: FarewellMemoryPlace.dugun,
      title: 'Köy Düğünü',
      caption: 'Davul zurna, halay ve mutluluk dilekleriyle uğurlanıyorsun...',
    ),
    FarewellMemoryCard(
      place: FarewellMemoryPlace.bayram,
      title: 'Bayram Sabahı',
      caption: 'Mahalle sokağında kolonya, baklava ve iyi bayramlar sesleri...',
    ),
    FarewellMemoryCard(
      place: FarewellMemoryPlace.altinGunu,
      title: 'Altın Günü',
      caption: 'Kısır, börek, göbek atan teyzeler ve sıcacık çay sohbeti...',
    ),
    FarewellMemoryCard(
      place: FarewellMemoryPlace.mahalleMaci,
      title: 'Mahalle Maçı',
      caption: 'Taş kaleler, toprak arsa, akşam lambası ve neşeli çocuklar...',
    ),
    FarewellMemoryCard(
      place: FarewellMemoryPlace.askerUgurlama,
      title: 'Asker Uğurlaması',
      caption:
          'Otogar peronunda kırmızı tül, davul-zurna ve hayırlı teskereler...',
    ),
  ];
}

/// Anıtkabir sahnesinin güvenli nişan ve yerleşim koordinatları.
/// Askerler, bayrak ve yapı hedef olamaz; nişan YALNIZCA Hayri Amca'nın çevresinde kalır!
class AnitkabirLayout {
  AnitkabirLayout._();

  static const int requiredHits = 1;

  /// Anıtkabir Şeref Holü & nöbetçi askerler üst bölgede (y <= 255) — asla hedeflenemez.
  static const double monumentSafeBottomY = 260.0;

  /// Hayri Amca ön meydanda tek başına simitçi çocuğu bekliyor.
  static const Offset hayriPos = Offset(195.0, 396.0);
  static const double hayriHitRadius = 38.0;

  /// Nişan yalnızca Hayri Amca'nın çevresinde kısıtlanır:
  /// - Açı: [-pi*0.62, -pi*0.38] (yanlara taşmaz, bayrağa/askerlere yönelmez)
  /// - Mesafe: [175, 290] px -> y = 336..451 (yapı, askerler ve bayrak bölgesine ASLA ulaşmaz!)
  static const double minAimAngle = -pi * 0.62;
  static const double maxAimAngle = -pi * 0.38;
  static const double minAimDistance = 175.0;
  static const double maxAimDistance = 290.0;

  static Offset clampLandingPoint(double angleRadians, double charge) {
    final clampedAngle = angleRadians.clamp(minAimAngle, maxAimAngle);
    final dist =
        minAimDistance +
        charge.clamp(0.0, 1.0) * (maxAimDistance - minAimDistance);
    return Offset(
      (SharedThrowMechanics.playerPos.dx + cos(clampedAngle) * dist).clamp(
        112.0,
        278.0,
      ),
      (SharedThrowMechanics.playerPos.dy + sin(clampedAngle) * dist).clamp(
        monumentSafeBottomY + 68.0,
        468.0,
      ),
    );
  }
}

/// Hafif ve nazik bir yayla uçan simit.
/// Iska olursa yere düşmeden (progress ~0.82 sonrası) yumuşakça kaybolur ve tepsiye döner.
class GentleAnitkabirSimit {
  GentleAnitkabirSimit({
    required this.start,
    required this.target,
    required this.duration,
    required this.peakZ,
    required this.willHitHayri,
  });

  final Offset start;
  final Offset target;
  final double duration;
  final double peakZ;
  final bool willHitHayri;
  double progress = 0.0;
  double rotation = 0.0;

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

  /// Iska olacaksa yere değmeden önce yumuşakça şeffaflaşır!
  double get opacity {
    if (willHitHayri) return 1.0;
    if (progress < 0.58) return 1.0;
    return (1.0 - (progress - 0.58) / 0.28).clamp(0.0, 1.0);
  }

  double get scale => 0.90 + (altitude / max(1.0, peakZ)) * 0.28;
}

class AnitkabirHudSnapshot {
  const AnitkabirHudSnapshot({
    required this.phase,
    required this.hitsCount,
    required this.soundEnabled,
    required this.aimAssist,
    required this.memoryIndex,
    required this.totalStars,
    required this.totalSimitsServed,
  });

  final AnitkabirPhase phase;
  final int hitsCount;
  final bool soundEnabled;
  final bool aimAssist;
  final int memoryIndex;
  final int totalStars;
  final int totalSimitsServed;

  bool get isFarewellSequence =>
      phase == AnitkabirPhase.sharingSimit ||
      phase == AnitkabirPhase.cameraRise ||
      phase == AnitkabirPhase.memories;

  @override
  bool operator ==(Object other) {
    return other is AnitkabirHudSnapshot &&
        other.phase == phase &&
        other.hitsCount == hitsCount &&
        other.soundEnabled == soundEnabled &&
        other.aimAssist == aimAssist &&
        other.memoryIndex == memoryIndex &&
        other.totalStars == totalStars &&
        other.totalSimitsServed == totalSimitsServed;
  }

  @override
  int get hashCode => Object.hash(
    phase,
    hitsCount,
    soundEnabled,
    aimAssist,
    memoryIndex,
    totalStars,
    totalSimitsServed,
  );
}
