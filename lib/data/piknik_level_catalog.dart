/// "Göl Kenarı Pikniği" 5. ana bölümü için seviye tanımı.
class PiknikLevelDefinition {
  const PiknikLevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.extraBlanketGuests,
    required this.hasHammockUncle,
    required this.hammockSpeed,
    required this.playingKidsCount,
    required this.kidsSpeed,
    required this.hasSemaverciAndWatermelon,
    required this.maxWatermelons,
    required this.hasSmoke,
    required this.hasBallBonk,
    required this.hasKite,
    required this.maxConcurrentTargets,
    required this.initialTargets,
    required this.spawnIntervalSeconds,
    required this.patienceSeconds,
    required this.threeStarScore,
    required this.twoStarScore,
    this.smokeIntervalSeconds = 15.0,
    this.ballBonkIntervalSeconds = 15.0,
    this.kiteIntervalSeconds = 14.0,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final double shiftDurationSeconds;

  /// Teyzeye ek olarak sofrada açılan sabit kişi sayısı (`0..4`, toplam sofrada `1..5` kişi).
  final int extraBlanketGuests;

  /// Toplam sofradaki koltuk sayısı (`1` = sadece teyze, en fazla `5`).
  int get totalBlanketSeats => 1 + extraBlanketGuests;

  /// Seviye 4'te açılan hamakta sallanan hareketli dayı.
  final bool hasHammockUncle;
  final double hammockSpeed;

  /// Seviye 6'da 2 çocuk, Seviye 9'da 3 çocuk (ortada topla koşan hareketli hedefler).
  final int playingKidsCount;
  final double kidsSpeed;

  /// Seviye 5'te açılan semaverci genç çocuk ve gölde süzülen +1 can karpuzu.
  final bool hasSemaverciAndWatermelon;

  /// Seviye 5–6'da 1 kez, Seviye 7–10'da 1–2 kez rastgele zamanlı karpuz.
  final int maxWatermelons;

  /// Engeller (seviyeye göre sırayla açılır, ikisi aynı anda başlamaz):
  /// - Sis/duman: Seviye 3+
  /// - Top kafaya çarpması: Seviye 6+ (çocuklarla aynı seviyede!)
  /// - Alçalan uçurtma: Seviye 7+
  final bool hasSmoke;
  final bool hasBallBonk;
  final bool hasKite;

  final int maxConcurrentTargets;
  final int initialTargets;
  final double spawnIntervalSeconds;
  final double patienceSeconds;
  final int threeStarScore;
  final int twoStarScore;

  final double smokeIntervalSeconds;
  final double ballBonkIntervalSeconds;
  final double kiteIntervalSeconds;
}

/// "Simit-chi" — 5. Ana Bölüm: Göl Kenarı Pikniği (10 Bölüm).
class PiknikLevelCatalog {
  PiknikLevelCatalog._();

  static const List<PiknikLevelDefinition> levels = [
    // SEVİYE 1 — Yalnızca Mangaldaki Enişte (sağ) ve Örtüdeki Teyze (sol)
    PiknikLevelDefinition(
      levelNumber: 1,
      name: 'Göl Kenarında İlk Köz',
      subtitle: 'Sağda mangalcı enişte, solda örtüdeki teyze — huzurlu bir başlangıç!',
      shiftDurationSeconds: 42,
      extraBlanketGuests: 0,
      hasHammockUncle: false,
      hammockSpeed: 0.0,
      playingKidsCount: 0,
      kidsSpeed: 0.0,
      hasSemaverciAndWatermelon: false,
      maxWatermelons: 0,
      hasSmoke: false,
      hasBallBonk: false,
      hasKite: false,
      maxConcurrentTargets: 2,
      initialTargets: 2,
      spawnIntervalSeconds: 2.3,
      patienceSeconds: 13.5,
      threeStarScore: 860,
      twoStarScore: 540,
    ),
    // SEVİYE 2 — Sofraya +1 kişi eklenir (sofrada 2 kişi + enişte = 3 sabit)
    PiknikLevelDefinition(
      levelNumber: 2,
      name: 'Sofra Kalabalıklaşıyor',
      subtitle: 'Örtüye ilk misafir oturdu — taze simitleri sırayla yetiştir!',
      shiftDurationSeconds: 45,
      extraBlanketGuests: 1,
      hasHammockUncle: false,
      hammockSpeed: 0.0,
      playingKidsCount: 0,
      kidsSpeed: 0.0,
      hasSemaverciAndWatermelon: false,
      maxWatermelons: 0,
      hasSmoke: false,
      hasBallBonk: false,
      hasKite: false,
      maxConcurrentTargets: 3,
      initialTargets: 2,
      spawnIntervalSeconds: 2.0,
      patienceSeconds: 12.2,
      threeStarScore: 1080,
      twoStarScore: 680,
    ),
    // SEVİYE 3 — Sis / Mangal dumanı engeli açılır!
    PiknikLevelDefinition(
      levelNumber: 3,
      name: 'Mangal Dumanı',
      subtitle:
          'Enişte mangalı devirebilir! Duman dağılana kadar gözünü dört aç.',
      shiftDurationSeconds: 48,
      extraBlanketGuests: 1,
      hasHammockUncle: false,
      hammockSpeed: 0.0,
      playingKidsCount: 0,
      kidsSpeed: 0.0,
      hasSemaverciAndWatermelon: false,
      maxWatermelons: 0,
      hasSmoke: true,
      hasBallBonk: false,
      hasKite: false,
      maxConcurrentTargets: 3,
      initialTargets: 3,
      spawnIntervalSeconds: 1.9,
      patienceSeconds: 11.8,
      threeStarScore: 1260,
      twoStarScore: 820,
      smokeIntervalSeconds: 14.5,
    ),
    // SEVİYE 4 — Sofraya +1 kişi (sofrada 3 kişi) + Hamakta sallanan dayı (HAREKETLİ)
    PiknikLevelDefinition(
      levelNumber: 4,
      name: 'Hamak Keyfi',
      subtitle: 'İki ağaç arasında çizgili pijamalı dayı sallanıyor — hareketli hedefe dikkat!',
      shiftDurationSeconds: 50,
      extraBlanketGuests: 2,
      hasHammockUncle: true,
      hammockSpeed: 1.05,
      playingKidsCount: 0,
      kidsSpeed: 0.0,
      hasSemaverciAndWatermelon: false,
      maxWatermelons: 0,
      hasSmoke: true,
      hasBallBonk: false,
      hasKite: false,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 1.85,
      patienceSeconds: 11.4,
      threeStarScore: 1460,
      twoStarScore: 950,
      smokeIntervalSeconds: 15.0,
    ),
    // SEVİYE 5 — Semaverci çocuk & Gölde Karpuz (+1 CAN) açılır!
    PiknikLevelDefinition(
      levelNumber: 5,
      name: 'Semaver & Gölde Karpuz',
      subtitle: 'Semaverci karpuzu göle bıraktı! Simitle isabet ettirip +1 can kurtar.',
      shiftDurationSeconds: 52,
      extraBlanketGuests: 2,
      hasHammockUncle: true,
      hammockSpeed: 1.25,
      playingKidsCount: 0,
      kidsSpeed: 0.0,
      hasSemaverciAndWatermelon: true,
      maxWatermelons: 1,
      hasSmoke: true,
      hasBallBonk: false,
      hasKite: false,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 1.8,
      patienceSeconds: 11.2,
      threeStarScore: 1640,
      twoStarScore: 1060,
      smokeIntervalSeconds: 14.0,
    ),
    // SEVİYE 6 — Sofraya +1 kişi (sofrada 4 kişi) + 2 top oynayan çocuk + Top kafaya çarpması
    PiknikLevelDefinition(
      levelNumber: 6,
      name: 'Çayırda Top Maçı',
      subtitle: '2 çocuk ortada topla koşuyor! Kafana gelen top 3 sn nişanı sarsabilir.',
      shiftDurationSeconds: 54,
      extraBlanketGuests: 3,
      hasHammockUncle: true,
      hammockSpeed: 1.4,
      playingKidsCount: 2,
      kidsSpeed: 36.0,
      hasSemaverciAndWatermelon: true,
      maxWatermelons: 1,
      hasSmoke: true,
      hasBallBonk: true,
      hasKite: false,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.7,
      patienceSeconds: 10.8,
      threeStarScore: 1840,
      twoStarScore: 1200,
      smokeIntervalSeconds: 15.0,
      ballBonkIntervalSeconds: 14.0,
    ),
    // SEVİYE 7 — Alçalan uçurtma engeli açılır! Karpuz 1–2 kez çıkabilir.
    PiknikLevelDefinition(
      levelNumber: 7,
      name: 'Gökten Uçurtma',
      subtitle: 'Yüzüne gelen uçurtmayı aşağı kaydırıp aç! Karpuz 1-2 kez gölden geçer.',
      shiftDurationSeconds: 56,
      extraBlanketGuests: 3,
      hasHammockUncle: true,
      hammockSpeed: 1.6,
      playingKidsCount: 2,
      kidsSpeed: 41.0,
      hasSemaverciAndWatermelon: true,
      maxWatermelons: 2,
      hasSmoke: true,
      hasBallBonk: true,
      hasKite: true,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.65,
      patienceSeconds: 10.5,
      threeStarScore: 2040,
      twoStarScore: 1320,
      smokeIntervalSeconds: 15.5,
      ballBonkIntervalSeconds: 14.5,
      kiteIntervalSeconds: 13.5,
    ),
    // SEVİYE 8 — Sofraya son misafir (+1 → sofrada 5 kişi, maksimum!)
    PiknikLevelDefinition(
      levelNumber: 8,
      name: 'Tam Kadro Piknik',
      subtitle:
          'Sofrada 5 kişi tam kadro! Duman, top ve uçurtma sırayla sınayacak.',
      shiftDurationSeconds: 58,
      extraBlanketGuests: 4,
      hasHammockUncle: true,
      hammockSpeed: 1.45,
      playingKidsCount: 2,
      kidsSpeed: 38.0,
      hasSemaverciAndWatermelon: true,
      maxWatermelons: 2,
      hasSmoke: true,
      hasBallBonk: true,
      hasKite: true,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.85,
      patienceSeconds: 10.2,
      threeStarScore: 2050,
      twoStarScore: 1300,
      smokeIntervalSeconds: 14.0,
      ballBonkIntervalSeconds: 13.5,
      kiteIntervalSeconds: 13.0,
    ),
    // SEVİYE 9 — Ortada 3 top oynayan çocuk + hızlı hamak!
    PiknikLevelDefinition(
      levelNumber: 9,
      name: 'Üç Çocuklu Şenlik',
      subtitle: '3 çocuk topla koşuyor, hamak hızlandı — simitleri soğutmadan yetiştir!',
      shiftDurationSeconds: 60,
      extraBlanketGuests: 4,
      hasHammockUncle: true,
      hammockSpeed: 1.6,
      playingKidsCount: 3,
      kidsSpeed: 42.0,
      hasSemaverciAndWatermelon: true,
      maxWatermelons: 2,
      hasSmoke: true,
      hasBallBonk: true,
      hasKite: true,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.78,
      patienceSeconds: 10.0,
      threeStarScore: 2200,
      twoStarScore: 1450,
      smokeIntervalSeconds: 13.0,
      ballBonkIntervalSeconds: 12.5,
      kiteIntervalSeconds: 12.0,
    ),
    // SEVİYE 10 — Büyük Göl Pikniği Finali
    PiknikLevelDefinition(
      levelNumber: 10,
      name: 'Göl Kenarı Şöleni',
      subtitle:
          'Tüm aile, hızlı hamak, 3 çocuk ve tüm piknik sürprizleri bir arada!',
      shiftDurationSeconds: 62,
      extraBlanketGuests: 4,
      hasHammockUncle: true,
      hammockSpeed: 1.75,
      playingKidsCount: 3,
      kidsSpeed: 46.0,
      hasSemaverciAndWatermelon: true,
      maxWatermelons: 2,
      hasSmoke: true,
      hasBallBonk: true,
      hasKite: true,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.70,
      patienceSeconds: 9.8,
      threeStarScore: 2400,
      twoStarScore: 1600,
      smokeIntervalSeconds: 12.0,
      ballBonkIntervalSeconds: 11.5,
      kiteIntervalSeconds: 11.0,
    ),
  ];

  static PiknikLevelDefinition byNumber(int levelNumber) {
    final idx = (levelNumber - 1).clamp(0, levels.length - 1);
    return levels[idx];
  }
}
