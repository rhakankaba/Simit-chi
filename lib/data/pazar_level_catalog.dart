/// Semt Pazarı 3. ana bölümü için tek bir seviyenin tanımı.
class PazarLevelDefinition {
  const PazarLevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.maxConcurrentCustomers,
    required this.initialCustomers,
    required this.spawnIntervalSeconds,
    required this.patienceSeconds,
    required this.hasRoadWalkers,
    required this.hasSideBySide,
    required this.hasZabita,
    required this.hasStreetKid,
    required this.hasStrongWind,
    required this.threeStarScore,
    required this.twoStarScore,
    required this.isPilotReady,
    this.hasMarketCart = false,
    this.hasHungryVendors = false,
    this.hasBonusCat = false,
    this.catSpawnChance = 0.0,
    this.zabitaIntervalSeconds = 11.5,
    this.streetKidIntervalSeconds = 11.0,
    this.windIntervalSeconds = 12.0,
    this.roadWalkerSpeed = 42.0,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final double shiftDurationSeconds;
  final int maxConcurrentCustomers;
  final int initialCustomers;
  final double spawnIntervalSeconds;
  final double patienceSeconds;
  final bool hasRoadWalkers;
  final bool hasSideBySide;
  final bool hasZabita;
  final bool hasStreetKid;
  final bool hasStrongWind;
  final int threeStarScore;
  final int twoStarScore;

  /// Tüm 10 bölüm tamamlandı ve oynanabilir.
  final bool isPilotReady;

  /// Seviye 3+ itibarıyla "Pazar arabası ayağına çarptı!" (3 sn nişan sarsar).
  final bool hasMarketCart;

  /// İlerleyen bölümlerde (6–10) tezgah başındaki pazarcılar da simit ister!
  final bool hasHungryVendors;

  /// Özellikle son ve zor bölümlerde (6–10) uğrayan +1 hak kedisi.
  final bool hasBonusCat;
  final double catSpawnChance;
  final double zabitaIntervalSeconds;
  final double streetKidIntervalSeconds;
  final double windIntervalSeconds;
  final double roadWalkerSpeed;
}

/// "Simit-chi" — 3. Ana Bölüm: Semt Pazarı (Tüm 10 Bölüm Hazır).
class PazarLevelCatalog {
  PazarLevelCatalog._();

  static const List<PazarLevelDefinition> levels = [
    // BÖLÜM 1 — Yalnızca tezgah önü teyzeler, rahat tempo
    PazarLevelDefinition(
      levelNumber: 1,
      name: 'Sabah Tezgahları',
      subtitle: 'Yalnızca tezgah önü teyzeler — pazara ısınma turu!',
      shiftDurationSeconds: 42,
      maxConcurrentCustomers: 3,
      initialCustomers: 2,
      spawnIntervalSeconds: 2.3,
      patienceSeconds: 13.0,
      hasRoadWalkers: false,
      hasSideBySide: false,
      hasZabita: false,
      hasStreetKid: false,
      hasStrongWind: false,
      threeStarScore: 950,
      twoStarScore: 600,
      isPilotReady: true,
    ),
    // BÖLÜM 2 — Yalnızca tezgah önü, biraz daha hızlı
    PazarLevelDefinition(
      levelNumber: 2,
      name: 'Kuşluk Kalabalığı',
      subtitle: 'Tezgah önü teyzeler hızlanıyor',
      shiftDurationSeconds: 45,
      maxConcurrentCustomers: 3,
      initialCustomers: 2,
      spawnIntervalSeconds: 2.0,
      patienceSeconds: 11.5,
      hasRoadWalkers: false,
      hasSideBySide: false,
      hasZabita: false,
      hasStreetKid: false,
      hasStrongWind: false,
      threeStarScore: 1150,
      twoStarScore: 740,
      isPilotReady: true,
    ),
    // BÖLÜM 3 — Yalnızca tezgah önü, yoğun tempo + Pazar Arabası engeli!
    PazarLevelDefinition(
      levelNumber: 3,
      name: 'Öğle Hareketi',
      subtitle: 'Dört tezgah doldu — ayağına çarpabilecek pazar arabasına dikkat!',
      shiftDurationSeconds: 48,
      maxConcurrentCustomers: 4,
      initialCustomers: 3,
      spawnIntervalSeconds: 1.75,
      patienceSeconds: 10.2,
      hasRoadWalkers: false,
      hasSideBySide: false,
      hasZabita: false,
      hasStreetKid: false,
      hasStrongWind: false,
      threeStarScore: 1350,
      twoStarScore: 880,
      isPilotReady: true,
      hasMarketCart: true,
    ),
    // BÖLÜM 4 — Yoldan geçen teyzeler
    PazarLevelDefinition(
      levelNumber: 4,
      name: 'Orta Yol Trafiği',
      subtitle: 'Yolun ortasından geçen teyzeleri kaçırma!',
      shiftDurationSeconds: 50,
      maxConcurrentCustomers: 4,
      initialCustomers: 3,
      spawnIntervalSeconds: 1.7,
      patienceSeconds: 10.5,
      hasRoadWalkers: true,
      hasSideBySide: false,
      hasZabita: false,
      hasStreetKid: false,
      hasStrongWind: false,
      threeStarScore: 1550,
      twoStarScore: 1000,
      isPilotReady: true,
    ),
    // BÖLÜM 5 — Zabıta
    PazarLevelDefinition(
      levelNumber: 5,
      name: 'Zabıta Denetimi',
      subtitle:
          '1,5 sn düdük uyarısı! Zabıta geçerken bekle, simit değerse -1 can!',
      shiftDurationSeconds: 52,
      maxConcurrentCustomers: 4,
      initialCustomers: 3,
      spawnIntervalSeconds: 1.85,
      patienceSeconds: 11.0,
      hasRoadWalkers: true,
      hasSideBySide: false,
      hasZabita: true,
      hasStreetKid: false,
      hasStrongWind: false,
      threeStarScore: 1650,
      twoStarScore: 1050,
      isPilotReady: true,
      hasBonusCat: true,
      catSpawnChance: 0.40,
      zabitaIntervalSeconds: 10.5,
    ),
    // BÖLÜM 6 — Yan yana teyzeler + Acıkan pazarcılar!
    PazarLevelDefinition(
      levelNumber: 6,
      name: 'Komşu Teyzeler & Pazarcılar',
      subtitle:
          'Yan yana iki teyze ve tezgah başında simit isteyen pazarcılar!',
      shiftDurationSeconds: 52,
      maxConcurrentCustomers: 5,
      initialCustomers: 3,
      spawnIntervalSeconds: 1.7,
      patienceSeconds: 10.6,
      hasRoadWalkers: true,
      hasSideBySide: true,
      hasZabita: true,
      hasStreetKid: false,
      hasStrongWind: false,
      threeStarScore: 1850,
      twoStarScore: 1200,
      isPilotReady: true,
      hasHungryVendors: true,
      hasBonusCat: true,
      catSpawnChance: 0.40,
      zabitaIntervalSeconds: 11.5,
    ),
    // BÖLÜM 7 — Sokak çocuğu + Pazarcılar
    PazarLevelDefinition(
      levelNumber: 7,
      name: 'Afacan Uğraması',
      subtitle: 'Sokak çocuğuna dokunup kov! Tezgah başındaki pazarcılara da simit at.',
      shiftDurationSeconds: 54,
      maxConcurrentCustomers: 5,
      initialCustomers: 3,
      spawnIntervalSeconds: 1.7,
      patienceSeconds: 10.4,
      hasRoadWalkers: true,
      hasSideBySide: true,
      hasZabita: true,
      hasStreetKid: true,
      hasStrongWind: false,
      threeStarScore: 2050,
      twoStarScore: 1320,
      isPilotReady: true,
      hasHungryVendors: true,
      hasBonusCat: true,
      catSpawnChance: 0.55,
      zabitaIntervalSeconds: 12.0,
      streetKidIntervalSeconds: 10.0,
    ),
    // BÖLÜM 8 — Şiddetli rüzgar + Pazarcılar + Bonus Kedi
    PazarLevelDefinition(
      levelNumber: 8,
      name: 'Poyrazlı Pazar',
      subtitle: '1,5 sn uyarı, 4 sn şiddetli rüzgar — kedi gelirse simit verip +1 hak kap!',
      shiftDurationSeconds: 56,
      maxConcurrentCustomers: 5,
      initialCustomers: 3,
      spawnIntervalSeconds: 1.90,
      patienceSeconds: 12.0,
      hasRoadWalkers: true,
      hasSideBySide: true,
      hasZabita: false,
      hasStreetKid: true,
      hasStrongWind: true,
      threeStarScore: 2000,
      twoStarScore: 1300,
      isPilotReady: true,
      hasHungryVendors: true,
      hasBonusCat: true,
      catSpawnChance: 0.78,
      streetKidIntervalSeconds: 14.0,
      windIntervalSeconds: 11.0,
    ),
    // BÖLÜM 9 — Tüm engeller + Pazarcılar + Bonus Kedi
    PazarLevelDefinition(
      levelNumber: 9,
      name: 'Akşamüstü İndirimi',
      subtitle: 'Zabıta, afacan, rüzgar ve pazarcılar bir arada! Kediye simit +1 hak verir.',
      shiftDurationSeconds: 58,
      maxConcurrentCustomers: 6,
      initialCustomers: 4,
      spawnIntervalSeconds: 1.75,
      patienceSeconds: 11.5,
      hasRoadWalkers: true,
      hasSideBySide: true,
      hasZabita: true,
      hasStreetKid: true,
      hasStrongWind: true,
      threeStarScore: 2200,
      twoStarScore: 1450,
      isPilotReady: true,
      hasHungryVendors: true,
      hasBonusCat: true,
      catSpawnChance: 0.90,
      zabitaIntervalSeconds: 13.5,
      streetKidIntervalSeconds: 10.5,
      windIntervalSeconds: 11.5,
      roadWalkerSpeed: 48.0,
    ),
    // BÖLÜM 10 — Büyük Pazar Finali (+1 Hak Kedisi garanti uğrar!)
    PazarLevelDefinition(
      levelNumber: 10,
      name: 'Büyük Pazar Finali',
      subtitle: 'Tüm engeller, en hızlı semt pazarı — uğrayan kediye simit verip +1 hak kazan!',
      shiftDurationSeconds: 62,
      maxConcurrentCustomers: 6,
      initialCustomers: 4,
      spawnIntervalSeconds: 1.65,
      patienceSeconds: 11.0,
      hasRoadWalkers: true,
      hasSideBySide: true,
      hasZabita: true,
      hasStreetKid: true,
      hasStrongWind: true,
      threeStarScore: 2500,
      twoStarScore: 1650,
      isPilotReady: true,
      hasHungryVendors: true,
      hasBonusCat: true,
      catSpawnChance: 1.0,
      zabitaIntervalSeconds: 12.8,
      streetKidIntervalSeconds: 9.8,
      windIntervalSeconds: 10.8,
      roadWalkerSpeed: 54.0,
    ),
  ];

  static PazarLevelDefinition byNumber(int levelNumber) {
    final idx = (levelNumber - 1).clamp(0, levels.length - 1);
    return levels[idx];
  }

  static List<PazarLevelDefinition> get pilotLevels =>
      levels.where((l) => l.isPilotReady).toList();
}
