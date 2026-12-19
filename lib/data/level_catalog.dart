import 'dart:ui';

import '../domain/models/level_definition.dart';
import '../domain/models/seat_slot.dart';
import '../domain/models/uncle_archetype.dart';

/// 10 bölümlük progresif Türk Kıraathanesi kampanyası.
/// Her bölümde masa düzeni değişir; 1 -> 2 -> 3 -> 4 kişilik masalara geçilir.
class LevelCatalog {
  LevelCatalog._();

  static const List<LevelDefinition> levels = [
    // BÖLÜM 1: 1 Kişi/Masa — Üçgen Klasik Düzen
    LevelDefinition(
      levelNumber: 1,
      name: 'Sabah Açılışı',
      subtitle: 'Mahalle kahvesinde ilk sıcak tepsi — 1 kişilik 3 masa',
      shiftDurationSeconds: 40,
      maxConcurrentUncles: 2,
      initialUncles: 2,
      spawnIntervalSeconds: 2.2,
      teaSpeedMultiplier: 0.90,
      windStrength: 0,
      allowedUncles: [UncleCatalog.kemal, UncleCatalog.riza],
      threeStarScore: 700,
      twoStarScore: 450,
      tables: [
        TablePlacement(
          center: Offset(98, 468),
          sides: [SeatSide.north],
          zoneLabel: 'Yakın',
          distanceBonus: 0,
        ),
        TablePlacement(
          center: Offset(292, 468),
          sides: [SeatSide.north],
          zoneLabel: 'Yakın',
          distanceBonus: 0,
        ),
        TablePlacement(
          center: Offset(195, 304),
          sides: [SeatSide.north],
          zoneLabel: 'Orta',
          distanceBonus: 30,
        ),
      ],
    ),

    // BÖLÜM 2: 1 Kişi/Masa — 5 Masalı V Dizilimi
    LevelDefinition(
      levelNumber: 2,
      name: 'Kuşluk Vakti',
      subtitle: 'Yakın, orta ve uzak 5 farklı masa — mesafe zamanlaması',
      shiftDurationSeconds: 45,
      maxConcurrentUncles: 3,
      initialUncles: 2,
      spawnIntervalSeconds: 1.9,
      teaSpeedMultiplier: 0.96,
      windStrength: 0,
      allowedUncles: [
        UncleCatalog.sukru,
        UncleCatalog.kemal,
        UncleCatalog.riza,
      ],
      threeStarScore: 1050,
      twoStarScore: 680,
      tables: [
        TablePlacement(
          center: Offset(84, 488),
          sides: [SeatSide.north],
          zoneLabel: 'Yakın',
          distanceBonus: 0,
        ),
        TablePlacement(
          center: Offset(306, 488),
          sides: [SeatSide.north],
          zoneLabel: 'Yakın',
          distanceBonus: 0,
        ),
        TablePlacement(
          center: Offset(108, 344),
          sides: [SeatSide.north],
          zoneLabel: 'Orta',
          distanceBonus: 30,
        ),
        TablePlacement(
          center: Offset(282, 344),
          sides: [SeatSide.north],
          zoneLabel: 'Orta',
          distanceBonus: 30,
        ),
        TablePlacement(
          center: Offset(195, 212),
          sides: [SeatSide.north],
          zoneLabel: 'Uzak',
          distanceBonus: 60,
        ),
      ],
    ),

    // BÖLÜM 3: 1 Kişi/Masa — Çapraz Merdiven & Hayri Amca
    LevelDefinition(
      levelNumber: 3,
      name: 'Köşe Kapmaca',
      subtitle: 'Çapraz salon düzeni — Hüptürükçü Hayri Amca geldi!',
      shiftDurationSeconds: 45,
      maxConcurrentUncles: 3,
      initialUncles: 3,
      spawnIntervalSeconds: 1.7,
      teaSpeedMultiplier: 1.0,
      windStrength: 0,
      allowedUncles: UncleCatalog.all,
      threeStarScore: 1250,
      twoStarScore: 820,
      tables: [
        TablePlacement(
          center: Offset(288, 500),
          sides: [SeatSide.north],
          zoneLabel: 'Yakın',
          distanceBonus: 0,
        ),
        TablePlacement(
          center: Offset(96, 408),
          sides: [SeatSide.north],
          zoneLabel: 'Yakın-Orta',
          distanceBonus: 20,
        ),
        TablePlacement(
          center: Offset(286, 304),
          sides: [SeatSide.north],
          zoneLabel: 'Orta-Uzak',
          distanceBonus: 40,
        ),
        TablePlacement(
          center: Offset(108, 206),
          sides: [SeatSide.north],
          zoneLabel: 'Uzak',
          distanceBonus: 60,
        ),
      ],
    ),

    // BÖLÜM 4: 2 Kişi/Masa Başlıyor! — Tavla Ortakları
    LevelDefinition(
      levelNumber: 4,
      name: 'Tavla Ortakları',
      subtitle: 'Aynı masada 2 amca! Her amcanın kendi tarafına nişan al',
      shiftDurationSeconds: 50,
      maxConcurrentUncles: 3,
      initialUncles: 2,
      spawnIntervalSeconds: 1.8,
      teaSpeedMultiplier: 0.96,
      windStrength: 0,
      allowedUncles: [
        UncleCatalog.sukru,
        UncleCatalog.kemal,
        UncleCatalog.riza,
      ],
      threeStarScore: 1300,
      twoStarScore: 850,
      tables: [
        TablePlacement(
          center: Offset(195, 444),
          sides: [SeatSide.west, SeatSide.east],
          zoneLabel: 'Yakın 2\'li',
          distanceBonus: 15,
        ),
        TablePlacement(
          center: Offset(195, 248),
          sides: [SeatSide.west, SeatSide.east],
          zoneLabel: 'Uzak 2\'li',
          distanceBonus: 55,
        ),
      ],
    ),

    // BÖLÜM 5: 2 Kişi/Masa — Karışık Dikey & Yatay 3 Masa
    LevelDefinition(
      levelNumber: 5,
      name: 'Çınaraltı İkilileri',
      subtitle: 'Kuzey-güney ve doğu-batı oturan 2\'şer amcalı 3 masa',
      shiftDurationSeconds: 50,
      maxConcurrentUncles: 4,
      initialUncles: 3,
      spawnIntervalSeconds: 1.6,
      teaSpeedMultiplier: 1.0,
      windStrength: 0,
      allowedUncles: UncleCatalog.all,
      threeStarScore: 1650,
      twoStarScore: 1050,
      tables: [
        TablePlacement(
          center: Offset(108, 456),
          sides: [SeatSide.north, SeatSide.south],
          zoneLabel: 'Yakın 2\'li',
          distanceBonus: 15,
        ),
        TablePlacement(
          center: Offset(282, 356),
          sides: [SeatSide.north, SeatSide.south],
          zoneLabel: 'Orta 2\'li',
          distanceBonus: 35,
        ),
        TablePlacement(
          center: Offset(195, 206),
          sides: [SeatSide.west, SeatSide.east],
          zoneLabel: 'Uzak 2\'li',
          distanceBonus: 60,
        ),
      ],
    ),

    // BÖLÜM 6: 3 Kişi/Masa Başlıyor! — Pişti Masası
    LevelDefinition(
      levelNumber: 6,
      name: 'Pişti Masası',
      subtitle: 'Aynı masada 3 amca birden! Her koltuğa ayrı simit yetişecek',
      shiftDurationSeconds: 55,
      maxConcurrentUncles: 4,
      initialUncles: 3,
      spawnIntervalSeconds: 1.55,
      teaSpeedMultiplier: 1.0,
      windStrength: 0,
      allowedUncles: UncleCatalog.all,
      threeStarScore: 1850,
      twoStarScore: 1200,
      tables: [
        TablePlacement(
          center: Offset(195, 434),
          sides: [SeatSide.north, SeatSide.west, SeatSide.east],
          zoneLabel: 'Yakın 3\'lü',
          distanceBonus: 20,
        ),
        TablePlacement(
          center: Offset(195, 226),
          sides: [SeatSide.west, SeatSide.east],
          zoneLabel: 'Uzak 2\'li',
          distanceBonus: 60,
        ),
      ],
    ),

    // BÖLÜM 7: 3 Kişi/Masa — İki Büyük 3'lü Masa + Köşe Tekli
    LevelDefinition(
      levelNumber: 7,
      name: 'Üçlü Muhabbet',
      subtitle: 'Çapraz yerleşimli iki 3\'lü masa ve köşe masası',
      shiftDurationSeconds: 55,
      maxConcurrentUncles: 4,
      initialUncles: 3,
      spawnIntervalSeconds: 1.45,
      teaSpeedMultiplier: 1.04,
      windStrength: 0,
      allowedUncles: UncleCatalog.all,
      threeStarScore: 2050,
      twoStarScore: 1350,
      tables: [
        TablePlacement(
          center: Offset(244, 448),
          sides: [SeatSide.north, SeatSide.south, SeatSide.west],
          zoneLabel: 'Yakın 3\'lü',
          distanceBonus: 20,
        ),
        TablePlacement(
          center: Offset(148, 246),
          sides: [SeatSide.north, SeatSide.west, SeatSide.east],
          zoneLabel: 'Uzak 3\'lü',
          distanceBonus: 55,
        ),
        TablePlacement(
          center: Offset(320, 212),
          sides: [SeatSide.north],
          zoneLabel: 'Köşe',
          distanceBonus: 65,
        ),
      ],
    ),

    // BÖLÜM 8: 4 Kişi/Masa Açılıyor! — Okey Dörtlüsü
    LevelDefinition(
      levelNumber: 8,
      name: 'Okey Dörtlüsü',
      subtitle: 'Merkezde 4 kişilik okey masası! 4 kenara da tek tek simit at',
      shiftDurationSeconds: 55,
      maxConcurrentUncles: 5,
      initialUncles: 4,
      spawnIntervalSeconds: 1.75,
      teaSpeedMultiplier: 0.90,
      windStrength: 0,
      allowedUncles: UncleCatalog.all,
      threeStarScore: 2000,
      twoStarScore: 1350,
      tables: [
        TablePlacement(
          center: Offset(195, 366),
          sides: [SeatSide.north, SeatSide.south, SeatSide.west, SeatSide.east],
          zoneLabel: 'Okey 4\'lü',
          distanceBonus: 35,
        ),
        TablePlacement(
          center: Offset(82, 202),
          sides: [SeatSide.north],
          zoneLabel: 'Uzak Sol',
          distanceBonus: 60,
        ),
        TablePlacement(
          center: Offset(308, 202),
          sides: [SeatSide.north],
          zoneLabel: 'Uzak Sağ',
          distanceBonus: 60,
        ),
      ],
    ),

    // BÖLÜM 9: İki Adet 4 Kişilik Masa — Usta Simitçi
    LevelDefinition(
      levelNumber: 9,
      name: 'Çifte Okey Salonu',
      subtitle: 'Yakın ve uzak 2 dev 4\'lü masa — toplam 8 koltuk!',
      shiftDurationSeconds: 60,
      maxConcurrentUncles: 5,
      initialUncles: 4,
      spawnIntervalSeconds: 1.65,
      teaSpeedMultiplier: 0.94,
      windStrength: 0,
      allowedUncles: UncleCatalog.all,
      threeStarScore: 2350,
      twoStarScore: 1600,
      tables: [
        TablePlacement(
          center: Offset(195, 444),
          sides: [SeatSide.north, SeatSide.south, SeatSide.west, SeatSide.east],
          zoneLabel: 'Yakın 4\'lü',
          distanceBonus: 25,
        ),
        TablePlacement(
          center: Offset(195, 228),
          sides: [SeatSide.north, SeatSide.south, SeatSide.west, SeatSide.east],
          zoneLabel: 'Uzak 4\'lü',
          distanceBonus: 65,
        ),
      ],
    ),

    // BÖLÜM 10: Final — Çapraz 4'lü Masalar + Tavan Vantilatörü Rüzgarı
    LevelDefinition(
      levelNumber: 10,
      name: 'Emekliler Lokali',
      subtitle: 'Final! Çapraz 4\'lü masalar ve çalışan tavan vantilatörü',
      shiftDurationSeconds: 65,
      maxConcurrentUncles: 6,
      initialUncles: 4,
      spawnIntervalSeconds: 1.55,
      teaSpeedMultiplier: 0.98,
      windStrength: 18.0,
      allowedUncles: UncleCatalog.all,
      threeStarScore: 2800,
      twoStarScore: 1900,
      tables: [
        TablePlacement(
          center: Offset(154, 446),
          sides: [SeatSide.north, SeatSide.south, SeatSide.west, SeatSide.east],
          zoneLabel: 'Sol 4\'lü',
          distanceBonus: 30,
        ),
        TablePlacement(
          center: Offset(236, 228),
          sides: [SeatSide.north, SeatSide.south, SeatSide.west, SeatSide.east],
          zoneLabel: 'Sağ 4\'lü',
          distanceBonus: 70,
        ),
      ],
    ),
  ];

  /// Sonsuz Mod bölümü — süre sınırı yok, zorluk zamanla artar!
  static const LevelDefinition endlessLevel = LevelDefinition(
    levelNumber: 0,
    name: 'Sonsuz Kıraathane',
    subtitle: 'Tempo gittikçe artar — çaylar bitmeden ne kadar dayanabilirsin?',
    shiftDurationSeconds: 999999,
    maxConcurrentUncles: 3,
    initialUncles: 3,
    spawnIntervalSeconds: 1.8,
    teaSpeedMultiplier: 0.94,
    windStrength: 0,
    allowedUncles: UncleCatalog.all,
    threeStarScore: 2500,
    twoStarScore: 1200,
    isEndless: true,
    tables: [
      TablePlacement(
        center: Offset(195, 444),
        sides: [SeatSide.north, SeatSide.south, SeatSide.west, SeatSide.east],
        zoneLabel: 'Merkez 4\'lü',
        distanceBonus: 25,
      ),
      TablePlacement(
        center: Offset(104, 224),
        sides: [SeatSide.north, SeatSide.west],
        zoneLabel: 'Uzak Sol',
        distanceBonus: 55,
      ),
      TablePlacement(
        center: Offset(286, 224),
        sides: [SeatSide.north, SeatSide.east],
        zoneLabel: 'Uzak Sağ',
        distanceBonus: 55,
      ),
    ],
  );

  static LevelDefinition byNumber(int levelNumber) {
    return levels.firstWhere(
      (l) => l.levelNumber == levelNumber,
      orElse: () => levels.first,
    );
  }
}
