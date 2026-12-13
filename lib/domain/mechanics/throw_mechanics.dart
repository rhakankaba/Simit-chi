import 'dart:math';
import 'dart:ui';

/// Hem Kıraathane hem Kadıköy–Beşiktaş vapurunda simitçi çocuğun atış durumuna
/// göre kullanılan ortak görsel pozları.
enum SimitciPose { idle, charge, throwPose, happy, sad }

/// Kıraathane ve Kadıköy-Beşiktaş vapuru arasında ortak kullanılan
/// basılı tut-bırak mesafe, tepsi simit stoğu, bekleme süresi ve seri hesapları.
class SharedThrowMechanics {
  SharedThrowMechanics._();

  static const double worldWidth = 390.0;
  static const double worldHeight = 690.0;
  static const Offset playerPos = Offset(195.0, 626.0);
  static const double minThrowDistance = 95.0;
  static const double maxThrowDistance = 485.0;
  static const double chargeDurationSeconds = 1.15;
  static const int maxLives = 3;
  static const int maxLivesWithBonus = 5;
  static const int maxTraySimits = 6;
  static const double simitRefillIntervalSeconds = 1.5;
  static const double throwCooldownSeconds = 0.4;
  static const double cancelDragBelowPlayerOffset = 14.0;

  /// Şarj oranına (`0..1`) göre fırlatma mesafesi (px).
  static double throwDistanceForCharge(double charge) =>
      minThrowDistance +
      charge.clamp(0.0, 1.0) * (maxThrowDistance - minThrowDistance);

  /// Şarj oranına göre parabolik uçuş süresi (sn).
  static double flightDurationForCharge(double charge) =>
      0.36 + charge.clamp(0.0, 1.0) * 0.34;

  /// Şarj oranına göre parabolik tepe yüksekliği (px).
  static double peakHeightForCharge(double charge) =>
      56.0 + charge.clamp(0.0, 1.0) * 86.0;

  /// Seri (kombo) çarpanı (`1.0x .. 2.0x`).
  static double comboMultiplier(int combo) =>
      1.0 + min(max(0, combo - 1), 4) * 0.25;

  /// Kalan can ve puana göre 1–3 yıldız hesabı.
  static int calculateStars({
    required int lives,
    required int score,
    required int twoStarScore,
    required int threeStarScore,
  }) {
    if (lives >= maxLives && score >= threeStarScore) return 3;
    if (lives >= 2 && score >= twoStarScore) return 2;
    return 1;
  }

  /// Dokunma noktasından yukarı yarım küreye sıkıştırılmış nişan açısı (radyan).
  static double computeAimAngle(Offset point, {Offset origin = playerPos}) {
    final dx = point.dx - origin.dx;
    final dy = point.dy - origin.dy;
    var angle = atan2(dy, dx);
    if (dy > -16) {
      angle = dx < 0 ? -pi * 0.86 : -pi * 0.14;
    }
    return angle.clamp(-pi * 0.86, -pi * 0.14);
  }

  /// Parmak oyuncunun altına sürüklendiyse atışı iptal eder.
  static bool isCancelPoint(Offset point, {Offset origin = playerPos}) =>
      point.dy > origin.dy + cancelDragBelowPlayerOffset;
}

/// Her iki mekânda ortak kullanılan 6 simitlik tepsi ve 0,4 sn bekleme yöneticisi.
class SimitTrayController {
  SimitTrayController({
    this.maxSimits = SharedThrowMechanics.maxTraySimits,
    this.refillInterval = SharedThrowMechanics.simitRefillIntervalSeconds,
    this.throwCooldown = SharedThrowMechanics.throwCooldownSeconds,
  }) : _count = maxSimits;

  final int maxSimits;
  final double refillInterval;
  final double throwCooldown;

  int _count;
  double _refillTimer = 0.0;
  double _cooldownRemaining = 0.0;

  int get count => _count;
  double get cooldownRemaining => _cooldownRemaining;
  bool get canThrow => _count > 0 && _cooldownRemaining <= 0.0;
  double get refillProgress => _count >= maxSimits
      ? 1.0
      : (_refillTimer / refillInterval).clamp(0.0, 1.0);

  void reset() {
    _count = maxSimits;
    _refillTimer = 0.0;
    _cooldownRemaining = 0.0;
  }

  bool consumeOne() {
    if (!canThrow) return false;
    _count = max(0, _count - 1);
    _cooldownRemaining = throwCooldown;
    return true;
  }

  /// Güverte kedisi gibi dış bir olay tepsiden 1 simit kaptığında bekleme koymadan azaltır.
  bool stealOne() {
    if (_count <= 0) return false;
    _count = max(0, _count - 1);
    return true;
  }

  /// Sokak çocuğu gibi dış bir olay tepsiden birden fazla simit kaptığında bekleme koymadan azaltır.
  /// Gerçekte çalınan simit sayısını döndürür.
  int stealCount(int amount) {
    if (_count <= 0 || amount <= 0) return 0;
    final taken = min(_count, amount);
    _count -= taken;
    return taken;
  }

  void tick(double dt) {
    if (_cooldownRemaining > 0) {
      _cooldownRemaining = max(0.0, _cooldownRemaining - dt);
    }
    if (_count < maxSimits) {
      _refillTimer += dt;
      while (_refillTimer >= refillInterval && _count < maxSimits) {
        _refillTimer -= refillInterval;
        _count++;
      }
      if (_count >= maxSimits) {
        _refillTimer = 0.0;
      }
    }
  }
}
