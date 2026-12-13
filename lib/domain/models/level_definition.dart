import 'dart:ui';

import 'seat_slot.dart';
import 'uncle_archetype.dart';

/// Bir bölüm içindeki tek bir masanın statik yerleşim tanımı.
class TablePlacement {
  const TablePlacement({
    required this.center,
    required this.sides,
    required this.zoneLabel,
    required this.distanceBonus,
  });

  final Offset center;

  /// Bu masada oturabilecek koltuk kenarları (1, 2, 3 veya 4 koltuk).
  final List<SeatSide> sides;

  final String zoneLabel;
  final int distanceBonus;

  bool get isMultiSeat => sides.length >= 2;

  /// Koltuk sayısına göre masa boyutunu belirler.
  Size get tableSize {
    if (sides.length == 1) {
      return const Size(82, 54);
    }
    if (sides.length == 2) {
      final horizontalOnly =
          sides.contains(SeatSide.west) && sides.contains(SeatSide.east);
      if (horizontalOnly) {
        return const Size(112, 68);
      }
      final verticalOnly =
          sides.contains(SeatSide.north) && sides.contains(SeatSide.south);
      if (verticalOnly) {
        return const Size(84, 96);
      }
    }
    return const Size(116, 94);
  }
}

/// Tek bir kıraathane bölümünün tüm kuralları ve yerleşimi.
class LevelDefinition {
  const LevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.maxConcurrentUncles,
    required this.initialUncles,
    required this.spawnIntervalSeconds,
    required this.teaSpeedMultiplier,
    required this.windStrength,
    required this.allowedUncles,
    required this.tables,
    required this.threeStarScore,
    required this.twoStarScore,
    this.isEndless = false,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final bool isEndless;

  /// Süre bazlı vardiya süresi (saniye).
  final double shiftDurationSeconds;

  /// Aynı anda sahnede en fazla kaç amca çay içiyor olabilir.
  final int maxConcurrentUncles;

  /// Bölüm başlar başlamaz oturan amca sayısı.
  final int initialUncles;

  /// Yeni amca oturma hızı.
  final double spawnIntervalSeconds;

  /// Çay içme hızı çarpanı (>1 daha hızlı).
  final double teaSpeedMultiplier;

  /// Tavan vantilatörü rüzgar şiddeti (0 = rüzgarsız, >0 yatay sapma px).
  final double windStrength;

  /// Bu bölümde gelebilecek amca tipleri.
  final List<UncleArchetype> allowedUncles;

  /// Bölümdeki masaların konumları ve koltuk düzenleri.
  final List<TablePlacement> tables;

  /// 3 ve 2 yıldız eşik puanları (can koşuluna ek olarak).
  final int threeStarScore;
  final int twoStarScore;

  /// Bu bölümde aynı masada oturan maksimum kişi sayısı (1..4).
  int get maxPeoplePerTable {
    var maxCount = 1;
    for (final t in tables) {
      if (t.sides.length > maxCount) {
        maxCount = t.sides.length;
      }
    }
    return maxCount;
  }

  /// Toplam koltuk kapasitesi.
  int get totalSeats => tables.fold<int>(0, (sum, t) => sum + t.sides.length);
}
