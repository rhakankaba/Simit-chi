import 'dart:ui';

import 'uncle_archetype.dart';

/// Bir kıraathane masasının 4 kenarındaki oturma yönleri.
enum SeatSide {
  north, // Üst kenar (aşağıya bakar)
  south, // Alt kenar (yukarıya bakar)
  west, // Sol kenar (sağa bakar)
  east, // Sağ kenar (sola bakar)
}

/// Bir koltuktaki amcanın anlık durumu.
enum SeatStatus { empty, drinking, happy, sad }

/// Tek bir masadaki bir koltuğun çalışma zamanı verisi.
class SeatInstance {
  SeatInstance({
    required this.tableId,
    required this.side,
    required this.seatCenter,
    required this.uncleAnchor,
    required this.plateOffset,
    required this.teaOffset,
    required this.hitRadius,
    this.status = SeatStatus.empty,
    this.uncle,
    this.teaMax = 10.0,
    this.teaLeft = 10.0,
    this.stateTimer = 0.0,
    this.respawnTimer = 0.8,
    this.speech = '',
    this.speechTimer = 0.0,
    this.warnedUrgent = false,
    this.hitPop = 0.0,
    this.hasEmptyGlass = false,
    this.newspaperWarningTimer = 0.0,
    this.newspaperBlockTimer = 0.0,
    this.specialBehaviorCooldown = 4.5,
  });

  final int tableId;
  final SeatSide side;

  /// Koltuk bazlı nişan hedef noktası (tabak + çay bölgesinin merkezi).
  final Offset seatCenter;

  /// Amcanın çizildiği dünya koordinatı.
  final Offset uncleAnchor;

  /// Tabağın dünya koordinatı.
  final Offset plateOffset;

  /// İnce belli çay bardağının dünya koordinatı.
  final Offset teaOffset;

  /// Koltuk isabet yarıçapı.
  final double hitRadius;

  SeatStatus status;
  UncleArchetype? uncle;
  double teaMax;
  double teaLeft;
  double stateTimer;
  double respawnTimer;
  String speech;
  double speechTimer;
  bool warnedUrgent;
  double hitPop;

  /// Çayı bitmiş / boşalmış ve çaycının toplamasını bekleyen bardak var mı?
  bool hasEmptyGlass;

  /// Kemal Amca gazete kaldırmadan önceki 1,2 sn ön uyarı sayacı.
  double newspaperWarningTimer;

  /// Kemal Amca'nın gazeteyle tabağı kapatıp simidi engellediği aktif süre.
  double newspaperBlockTimer;

  /// Kemal (gazete) ve Hayri (hızlı yudum) davranış bekleme süresi.
  double specialBehaviorCooldown;

  double get teaRatio => teaMax > 0 ? (teaLeft / teaMax).clamp(0.0, 1.0) : 0.0;

  bool get isUrgent => status == SeatStatus.drinking && teaRatio < 0.35;

  bool get isNewspaperWarning =>
      status == SeatStatus.drinking && newspaperWarningTimer > 0.0;

  bool get isBlockingWithNewspaper =>
      status == SeatStatus.drinking && newspaperBlockTimer > 0.0;
}

/// Bir masanın çalışma zamanı nesnesi (1, 2, 3 veya 4 koltuk barındırabilir).
class TableInstance {
  TableInstance({
    required this.id,
    required this.center,
    required this.width,
    required this.height,
    required this.zoneLabel,
    required this.distanceBonus,
    required this.seats,
  });

  final int id;
  final Offset center;
  final double width;
  final double height;
  final String zoneLabel;
  final int distanceBonus;
  final List<SeatInstance> seats;

  int get maxSeats => seats.length;

  int get activeDrinkingCount =>
      seats.where((s) => s.status == SeatStatus.drinking).length;
}
