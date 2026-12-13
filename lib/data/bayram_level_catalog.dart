/// "Bayram Sabahı" (7. Ana Bölüm) 10 seviyelik katalog.
/// Zorluk ve akış:
/// - Sv 1: Kaldırım komşuları (2) + Camiye Yetişmeye Çalışan Adam (ilk hareketli hedef!)
/// - Sv 2: Teyzelerin Balkondan Sarkıttığı Sepetler (2 balkon) + Bonus Baklava Tepsisi (+1 Can)
/// - Sv 3: Torpil Patlatan Çocuklar (ekranı sise boğar!) + 4 kaldırım komşusu
/// - Sv 4: Dağılan Cemaat (aynı cemaatten 2 hedef aynı anda!) + Kaçan Kurbanlık Koyun (nişangâh bozar)
/// - Sv 5: Acemi Kasap Elini Kesti (eli sargılı ortadan geçer, çarparsan -1 Can!)
/// - Sv 6: Cemaatin Arasından Çıkan İmam! (özel hareketli hedef) + tüm 3 sokak engeli
/// - Sv 7–10: Aynı cemaatten 3 hedef aynı anda + İmam + 2 balkon sepeti + hızlanan bayram sokağı!
class BayramLevelDefinition {
  const BayramLevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.sidewalkNeighborCount,
    required this.hasBalconyBaskets,
    required this.hasHurryingMan,
    required this.congregationBatchSize,
    required this.hasImam,
    required this.streetMoveSpeed,
    required this.hasTorpilSmoke,
    required this.hasEscapedSheep,
    required this.hasAmateurButcher,
    required this.hasBaklavaBonus,
    required this.maxBaklavaTrays,
    required this.maxConcurrentTargets,
    required this.initialTargets,
    required this.spawnIntervalSeconds,
    required this.patienceSeconds,
    required this.threeStarScore,
    required this.twoStarScore,
    this.torpilIntervalSeconds = 15.0,
    this.sheepIntervalSeconds = 15.0,
    this.butcherIntervalSeconds = 15.0,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final double shiftDurationSeconds;
  final int sidewalkNeighborCount;
  final bool hasBalconyBaskets;
  final bool hasHurryingMan;

  /// 0 = henüz cemaat dağılmadı; 2 veya 3 = aynı cemaatten aynı anda çıkan hedef sayısı.
  final int congregationBatchSize;
  final bool hasImam;
  final double streetMoveSpeed;
  final bool hasTorpilSmoke;
  final bool hasEscapedSheep;
  final bool hasAmateurButcher;
  final bool hasBaklavaBonus;
  final int maxBaklavaTrays;
  final int maxConcurrentTargets;
  final int initialTargets;
  final double spawnIntervalSeconds;
  final double patienceSeconds;
  final int threeStarScore;
  final int twoStarScore;
  final double torpilIntervalSeconds;
  final double sheepIntervalSeconds;
  final double butcherIntervalSeconds;
}

class BayramLevelCatalog {
  BayramLevelCatalog._();

  static const List<BayramLevelDefinition> levels = [
    // SEVİYE 1 — Camiye Yetişmeye Çalışan Adam + Bakkal & Komşu
    BayramLevelDefinition(
      levelNumber: 1,
      name: 'Bayram Sabahı Uyandı',
      subtitle: 'Camiye yetişmeye çalışan komşuya ve kaldırımdakilere sıcak simit yetiştir!',
      shiftDurationSeconds: 42,
      sidewalkNeighborCount: 2,
      hasBalconyBaskets: false,
      hasHurryingMan: true,
      congregationBatchSize: 0,
      hasImam: false,
      streetMoveSpeed: 34.0,
      hasTorpilSmoke: false,
      hasEscapedSheep: false,
      hasAmateurButcher: false,
      hasBaklavaBonus: false,
      maxBaklavaTrays: 0,
      maxConcurrentTargets: 3,
      initialTargets: 2,
      spawnIntervalSeconds: 2.3,
      patienceSeconds: 13.5,
      threeStarScore: 860,
      twoStarScore: 540,
    ),
    // SEVİYE 2 — Balkondan Sarkan Sepetler + Bonus Baklava Tepsisi (+1 Can)
    BayramLevelDefinition(
      levelNumber: 2,
      name: 'Balkondan İnen Sepetler',
      subtitle: 'Teyzeler balkondan sepet sarkıttı! Geçen baklava tepsisini vurursan +1 can!',
      shiftDurationSeconds: 45,
      sidewalkNeighborCount: 2,
      hasBalconyBaskets: true,
      hasHurryingMan: true,
      congregationBatchSize: 0,
      hasImam: false,
      streetMoveSpeed: 38.0,
      hasTorpilSmoke: false,
      hasEscapedSheep: false,
      hasAmateurButcher: false,
      hasBaklavaBonus: true,
      maxBaklavaTrays: 1,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 2.1,
      patienceSeconds: 12.8,
      threeStarScore: 1100,
      twoStarScore: 700,
    ),
    // SEVİYE 3 — Torpil Patlatan Çocuklar (sis!) açılır!
    BayramLevelDefinition(
      levelNumber: 3,
      name: 'Torpil Dumanı Sokağı Sardı',
      subtitle:
          'Şeker toplayan çocuklar ortaya torpil atınca sokak sise boğulur!',
      shiftDurationSeconds: 48,
      sidewalkNeighborCount: 4,
      hasBalconyBaskets: true,
      hasHurryingMan: true,
      congregationBatchSize: 0,
      hasImam: false,
      streetMoveSpeed: 42.0,
      hasTorpilSmoke: true,
      hasEscapedSheep: false,
      hasAmateurButcher: false,
      hasBaklavaBonus: true,
      maxBaklavaTrays: 1,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 2.0,
      patienceSeconds: 12.2,
      threeStarScore: 1320,
      twoStarScore: 850,
      torpilIntervalSeconds: 15.0,
    ),
    // SEVİYE 4 — Dağılan Cemaat (2 hedef aynı anda!) + Kaçan Kurbanlık Koyun!
    BayramLevelDefinition(
      levelNumber: 4,
      name: 'Cemaat Dağıldı & Kaçan Koyun',
      subtitle: 'Namaz bitti, cemaat ikişer dağılıyor! Kaçan kurbanlık koyun çarparsa nişan bozulur!',
      shiftDurationSeconds: 50,
      sidewalkNeighborCount: 4,
      hasBalconyBaskets: true,
      hasHurryingMan: false,
      congregationBatchSize: 2,
      hasImam: false,
      streetMoveSpeed: 42.0,
      hasTorpilSmoke: true,
      hasEscapedSheep: true,
      hasAmateurButcher: false,
      hasBaklavaBonus: true,
      maxBaklavaTrays: 1,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.9,
      patienceSeconds: 11.8,
      threeStarScore: 1520,
      twoStarScore: 980,
      torpilIntervalSeconds: 15.5,
      sheepIntervalSeconds: 14.5,
    ),
    // SEVİYE 5 — Acemi Kasap Elini Kesti (eli sargılı geçiş, çarparsan -1 Can!)
    BayramLevelDefinition(
      levelNumber: 5,
      name: 'Acemi Kasap Yolda!',
      subtitle: 'Eli sargılı acemi kasap ortadan geçerken sakın simit çarpma (-1 can)!',
      shiftDurationSeconds: 52,
      sidewalkNeighborCount: 4,
      hasBalconyBaskets: true,
      hasHurryingMan: false,
      congregationBatchSize: 2,
      hasImam: false,
      streetMoveSpeed: 46.0,
      hasTorpilSmoke: true,
      hasEscapedSheep: true,
      hasAmateurButcher: true,
      hasBaklavaBonus: true,
      maxBaklavaTrays: 1,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.82,
      patienceSeconds: 11.4,
      threeStarScore: 1700,
      twoStarScore: 1100,
      torpilIntervalSeconds: 15.5,
      sheepIntervalSeconds: 15.0,
      butcherIntervalSeconds: 14.5,
    ),
    // SEVİYE 6 — Cemaatin Arasından Çıkan İmam!
    BayramLevelDefinition(
      levelNumber: 6,
      name: 'İmam Efendi Çıkıyor',
      subtitle: 'Dağılan cemaatin arasından çıkan İmam Efendi\'ye sıcacık simit ulaştır!',
      shiftDurationSeconds: 54,
      sidewalkNeighborCount: 4,
      hasBalconyBaskets: true,
      hasHurryingMan: false,
      congregationBatchSize: 2,
      hasImam: true,
      streetMoveSpeed: 48.0,
      hasTorpilSmoke: true,
      hasEscapedSheep: true,
      hasAmateurButcher: true,
      hasBaklavaBonus: true,
      maxBaklavaTrays: 2,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.75,
      patienceSeconds: 11.0,
      threeStarScore: 1900,
      twoStarScore: 1220,
      torpilIntervalSeconds: 15.0,
      sheepIntervalSeconds: 14.5,
      butcherIntervalSeconds: 14.5,
    ),
    // SEVİYE 7 — Aynı Cemaatten 3 Hedef Aynı Anda!
    BayramLevelDefinition(
      levelNumber: 7,
      name: 'Üçlü Cemaat Kalabalığı',
      subtitle: 'Artık aynı cemaatten 3 kişi birden simit istiyor! Baklava tepsisini kaçırma.',
      shiftDurationSeconds: 56,
      sidewalkNeighborCount: 4,
      hasBalconyBaskets: true,
      hasHurryingMan: false,
      congregationBatchSize: 3,
      hasImam: true,
      streetMoveSpeed: 50.0,
      hasTorpilSmoke: true,
      hasEscapedSheep: true,
      hasAmateurButcher: true,
      hasBaklavaBonus: true,
      maxBaklavaTrays: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.66,
      patienceSeconds: 10.6,
      threeStarScore: 2100,
      twoStarScore: 1360,
      torpilIntervalSeconds: 14.5,
      sheepIntervalSeconds: 14.0,
      butcherIntervalSeconds: 14.0,
    ),
    // SEVİYE 8 — Hareketli Bayram Sokağı
    BayramLevelDefinition(
      levelNumber: 8,
      name: 'Şeker, Kolonya ve Simit',
      subtitle: 'Balkon sepetleri, 3\'lü cemaat ve İmam arasında 3 sokak engeline dikkat!',
      shiftDurationSeconds: 58,
      sidewalkNeighborCount: 4,
      hasBalconyBaskets: true,
      hasHurryingMan: false,
      congregationBatchSize: 3,
      hasImam: true,
      streetMoveSpeed: 54.0,
      hasTorpilSmoke: true,
      hasEscapedSheep: true,
      hasAmateurButcher: true,
      hasBaklavaBonus: true,
      maxBaklavaTrays: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.58,
      patienceSeconds: 10.3,
      threeStarScore: 2300,
      twoStarScore: 1480,
      torpilIntervalSeconds: 13.8,
      sheepIntervalSeconds: 13.5,
      butcherIntervalSeconds: 13.5,
    ),
    // SEVİYE 9 — Hızlı Bayramlaşma Trafiği
    BayramLevelDefinition(
      levelNumber: 9,
      name: 'Mahalle Bayramlaşıyor',
      subtitle:
          'Torpil sisi, kaçan koyun ve sargılı kasap arasında kusursuz nişan!',
      shiftDurationSeconds: 60,
      sidewalkNeighborCount: 4,
      hasBalconyBaskets: true,
      hasHurryingMan: false,
      congregationBatchSize: 3,
      hasImam: true,
      streetMoveSpeed: 58.0,
      hasTorpilSmoke: true,
      hasEscapedSheep: true,
      hasAmateurButcher: true,
      hasBaklavaBonus: true,
      maxBaklavaTrays: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.52,
      patienceSeconds: 10.8,
      threeStarScore: 2480,
      twoStarScore: 1620,
      torpilIntervalSeconds: 13.2,
      sheepIntervalSeconds: 13.0,
      butcherIntervalSeconds: 13.0,
    ),
    // SEVİYE 10 — Büyük Bayram Sabahı Finali
    BayramLevelDefinition(
      levelNumber: 10,
      name: 'Bereketli Bayram Sabahı',
      subtitle: 'Bütün mahalle sokakta! Cemaat, İmam, balkonlar ve tüm sürprizler seni bekliyor!',
      shiftDurationSeconds: 62,
      sidewalkNeighborCount: 4,
      hasBalconyBaskets: true,
      hasHurryingMan: false,
      congregationBatchSize: 3,
      hasImam: true,
      streetMoveSpeed: 62.0,
      hasTorpilSmoke: true,
      hasEscapedSheep: true,
      hasAmateurButcher: true,
      hasBaklavaBonus: true,
      maxBaklavaTrays: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.46,
      patienceSeconds: 10.6,
      threeStarScore: 2680,
      twoStarScore: 1760,
      torpilIntervalSeconds: 12.6,
      sheepIntervalSeconds: 12.4,
      butcherIntervalSeconds: 12.4,
    ),
  ];

  static BayramLevelDefinition byNumber(int levelNumber) {
    final idx = (levelNumber - 1).clamp(0, levels.length - 1);
    return levels[idx];
  }
}
