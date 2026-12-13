import 'dart:ui';

import 'seat_slot.dart';

/// Masaların arasında gezip boş çay bardaklarını toplayan hareketli çaycı.
/// Hareket halindeyken simit isabet ederse 2x puan verir ve "ÇAYLAAAR!" diye bağırır.
class CayciCharacter {
  CayciCharacter({
    this.position = const Offset(66, 140),
    this.targetPosition = const Offset(195, 290),
    this.speed = 56.0,
    this.hitRadius = 34.0,
  });

  Offset position;
  Offset targetPosition;
  final double speed;
  final double hitRadius;

  int carriedEmptyGlasses = 0;
  int totalCollectedGlasses = 0;
  int simitsCaughtTowardsTea = 0;
  bool deliveringTeaToPlayer = false;
  double facingX = 1.0;
  double walkPhase = 0.0;
  double hitCooldown = 0.0;
  String speech = '';
  double speechTimer = 0.0;
  SeatInstance? targetEmptySeat;
  bool returningToCounter = false;

  bool get canCatchSimit => hitCooldown <= 0.0 && !deliveringTeaToPlayer;
  bool get isCelebrating => hitCooldown > 0.0;
}

/// Masaya zıplayan kıraathane kedisi özel olayı.
class TableCatEvent {
  TableCatEvent({
    required this.tableId,
    required this.position,
    this.timeRemaining = 4.8,
  });

  final int tableId;
  final Offset position;
  double timeRemaining;

  bool get isActive => timeRemaining > 0.0;
}

/// Havada parabolik olarak süzülen simit nesnesi.
class FlyingSimit {
  FlyingSimit({
    required this.start,
    required this.target,
    required this.duration,
    required this.peakZ,
    required this.rotationSpeed,
    required this.windDriftX,
    this.isGolden = false,
    this.progress = 0.0,
    this.rotation = 0.0,
  });

  final Offset start;
  final Offset target;
  final double duration;
  final double peakZ;
  final double rotationSpeed;
  final bool isGolden;

  /// Tavan vantilatörü rüzgarının uçuş sonundaki yatay sapması.
  double windDriftX;

  /// Aktif pervane esintisinin simiti anlık olarak savurduğu ek yatay kayma.
  double gustOffsetX = 0.0;

  double progress; // 0..1
  double rotation;

  /// Uçuşun sonunda simitin gerçekten ineceği yer koordinatı.
  Offset get landingPoint =>
      Offset(target.dx + windDriftX + gustOffsetX, target.dy);

  /// Anlık yer izdüşümü koordinatı.
  Offset get groundPosition {
    final t = progress.clamp(0.0, 1.0);
    final drift = windDriftX * t * t + gustOffsetX;
    return Offset(
      start.dx + (target.dx - start.dx) * t + drift,
      start.dy + (target.dy - start.dy) * t,
    );
  }

  /// Anlık yükseklik (parabolik yay).
  double get currentZ {
    final t = progress.clamp(0.0, 1.0);
    return 4.0 * peakZ * t * (1.0 - t);
  }
}

/// Susam ve çıtır kırıntı parçacığı.
class SesameParticle {
  SesameParticle({
    required this.position,
    required this.velocity,
    required this.life,
    required this.maxLife,
    required this.size,
    required this.color,
  });

  Offset position;
  Offset velocity;
  double life;
  final double maxLife;
  final double size;
  final Color color;
}

/// İsabet, seri, son anda kurtarış ve ıska bildirim yazısı.
class FloatingBanner {
  FloatingBanner({
    required this.position,
    required this.text,
    required this.color,
    required this.scale,
    this.life = 1.15,
    this.maxLife = 1.15,
  });

  Offset position;
  final String text;
  final Color color;
  final double scale;
  double life;
  final double maxLife;
}
