/// Türk Hamamı 4. ana bölümü için seviye tanımı.
class HamamLevelDefinition {
  const HamamLevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.activeKurnaIds,
    required this.maxConcurrentBathers,
    required this.initialBathers,
    required this.spawnIntervalSeconds,
    required this.patienceSeconds,
    required this.pairKurnaChance,
    required this.maxSwimmers,
    required this.hasSoap,
    required this.hasPestemal,
    required this.hasTellak,
    required this.threeStarScore,
    required this.twoStarScore,
    required this.isPilotReady,
    this.maxSoapSlips = 2,
    this.soapIntervalSeconds = 15.0,
    this.pestemalIntervalSeconds = 12.5,
    this.tellakIntervalSeconds = 12.0,
    this.swimmerIntervalSeconds = 9.5,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final double shiftDurationSeconds;
  final List<int> activeKurnaIds;
  final int maxConcurrentBathers;
  final int initialBathers;
  final double spawnIntervalSeconds;
  final double patienceSeconds;

  /// Bir kurnada 2 kişi oturma olasılığı (`0.0` = tekli, `> 0` = 2 kişilik kurnalar).
  final double pairKurnaChance;
  final int maxSwimmers;
  final bool hasSoap;
  final bool hasPestemal;
  final bool hasTellak; // Tellak geçerken Hamam Ağası da dolaşır!
  final int threeStarScore;
  final int twoStarScore;

  /// İlk aşamada 1, 5 ve 8. bölümler oynanabilir; onay sonrası kalan 7 bölüm açılır.
  final bool isPilotReady;

  /// Her bölümde sabuna basıp kayma sayısı (varsayılan: bölüm başına 2 kez).
  final int maxSoapSlips;
  final double soapIntervalSeconds;
  final double pestemalIntervalSeconds;
  final double tellakIntervalSeconds;
  final double swimmerIntervalSeconds;
}

/// "Simit-chi" — 4. Ana Bölüm: Türk Hamamı (10 Bölüm).
/// Önce 1, 5 ve 8. bölümler tamamlanıp onaya sunulur.
class HamamLevelCatalog {
  HamamLevelCatalog._();

  static const List<HamamLevelDefinition> levels = [
    // BÖLÜM 1 (PİLOT HAZIR) — 2 kurna, birer kişi (ENGELSİZ ısınma!)
    HamamLevelDefinition(
      levelNumber: 1,
      name: 'İlk Kurna',
      subtitle:
          '2 mermer kurna — hamama rahat ve engelsiz bir başlangıç!',
      shiftDurationSeconds: 42,
      activeKurnaIds: [0, 1],
      maxConcurrentBathers: 2,
      initialBathers: 2,
      spawnIntervalSeconds: 2.3,
      patienceSeconds: 13.0,
      pairKurnaChance: 0.0,
      maxSwimmers: 0,
      hasSoap: false,
      hasPestemal: false,
      hasTellak: false,
      threeStarScore: 900,
      twoStarScore: 580,
      isPilotReady: true,
      soapIntervalSeconds: 13.5,
    ),
    // BÖLÜM 2 — 3 kurna (ENGELSİZ!)
    HamamLevelDefinition(
      levelNumber: 2,
      name: 'Üç Kurna Sıcaklığı',
      subtitle: '3 kurna aktif — mermer buharında tempo artıyor',
      shiftDurationSeconds: 45,
      activeKurnaIds: [0, 1, 2],
      maxConcurrentBathers: 3,
      initialBathers: 2,
      spawnIntervalSeconds: 2.0,
      patienceSeconds: 11.8,
      pairKurnaChance: 0.0,
      maxSwimmers: 0,
      hasSoap: false,
      hasPestemal: false,
      hasTellak: false,
      threeStarScore: 1120,
      twoStarScore: 720,
      isPilotReady: true,
      soapIntervalSeconds: 14.5,
    ),
    // BÖLÜM 3 — 4 kurna, sabun
    HamamLevelDefinition(
      levelNumber: 3,
      name: 'Sabunlu Mermer',
      subtitle: '4 kurna ve kaygan sabun! Basarsan 3 sn nişan sallanır.',
      shiftDurationSeconds: 48,
      activeKurnaIds: [0, 1, 2, 3],
      maxConcurrentBathers: 4,
      initialBathers: 3,
      spawnIntervalSeconds: 1.9,
      patienceSeconds: 11.2,
      pairKurnaChance: 0.0,
      maxSwimmers: 0,
      hasSoap: true,
      hasPestemal: false,
      hasTellak: false,
      threeStarScore: 1320,
      twoStarScore: 860,
      isPilotReady: true,
      soapIntervalSeconds: 15.5,
    ),
    // BÖLÜM 4 — Daha uzak kurnalar, sabun & peştemal
    HamamLevelDefinition(
      levelNumber: 4,
      name: 'Uzak Kurnalar & Peştemal',
      subtitle: 'Uzak üst kurna açılır! Kaygan sabun ve uçan peştemale dikkat.',
      shiftDurationSeconds: 50,
      activeKurnaIds: [0, 1, 2, 3, 4],
      maxConcurrentBathers: 4,
      initialBathers: 3,
      spawnIntervalSeconds: 1.85,
      patienceSeconds: 11.0,
      pairKurnaChance: 0.0,
      maxSwimmers: 0,
      hasSoap: true,
      hasPestemal: true,
      hasTellak: false,
      threeStarScore: 1500,
      twoStarScore: 980,
      isPilotReady: true,
      soapIntervalSeconds: 16.0,
      pestemalIntervalSeconds: 11.5,
    ),
    // BÖLÜM 5 (PİLOT HAZIR) — Tellak, Hamam Ağası ve kaygan sabun
    HamamLevelDefinition(
      levelNumber: 5,
      name: 'Destuuur! Tellak & Ağa',
      subtitle: 'Tellak geçerken bekle (-1 ♥), sabuna dikkat et; kalpli Hamam Ağasına simit verip +1 ♥ kap!',
      shiftDurationSeconds: 52,
      activeKurnaIds: [0, 1, 2, 3, 4],
      maxConcurrentBathers: 4,
      initialBathers: 3,
      spawnIntervalSeconds: 1.85,
      patienceSeconds: 11.2,
      pairKurnaChance: 0.0,
      maxSwimmers: 0,
      hasSoap: true,
      hasPestemal: false,
      hasTellak: true,
      threeStarScore: 1680,
      twoStarScore: 1080,
      isPilotReady: true,
      soapIntervalSeconds: 16.5,
      tellakIntervalSeconds: 10.5,
    ),
    // BÖLÜM 6 — 1 kurnada 2 kişi, sabun
    HamamLevelDefinition(
      levelNumber: 6,
      name: 'Çiftli Kurna',
      subtitle:
          'Bir kurnada 2 kişi oturur — her birine ayrı nişan ve kaygan sabun!',
      shiftDurationSeconds: 54,
      activeKurnaIds: [0, 1, 2, 3, 4],
      maxConcurrentBathers: 5,
      initialBathers: 3,
      spawnIntervalSeconds: 1.75,
      patienceSeconds: 10.8,
      pairKurnaChance: 0.45,
      maxSwimmers: 0,
      hasSoap: true,
      hasPestemal: false,
      hasTellak: false,
      threeStarScore: 1850,
      twoStarScore: 1200,
      isPilotReady: true,
      soapIntervalSeconds: 17.0,
    ),
    // BÖLÜM 7 — 2 kişilik kurnalar artar, sabun ve peştemal
    HamamLevelDefinition(
      levelNumber: 7,
      name: 'Kaygan Buhar',
      subtitle: '2 kişilik kurnalar artar; sabun ve uçan peştemal dönüşümlü!',
      shiftDurationSeconds: 55,
      activeKurnaIds: [0, 1, 2, 3, 4],
      maxConcurrentBathers: 6,
      initialBathers: 4,
      spawnIntervalSeconds: 1.65,
      patienceSeconds: 10.4,
      pairKurnaChance: 0.65,
      maxSwimmers: 0,
      hasSoap: true,
      hasPestemal: true,
      hasTellak: false,
      threeStarScore: 2050,
      twoStarScore: 1340,
      isPilotReady: true,
      soapIntervalSeconds: 17.5,
      pestemalIntervalSeconds: 11.5,
    ),
    // BÖLÜM 8 (PİLOT HAZIR) — Havuzda ilk yüzücü, sabun, peştemal ve tellak
    HamamLevelDefinition(
      levelNumber: 8,
      name: 'Havuz Keyfi',
      subtitle: 'Havuzda hareketli yüzücü (+puan), kaygan sabun, peştemal, tellak ve Hamam Ağası!',
      shiftDurationSeconds: 56,
      activeKurnaIds: [0, 1, 2, 3, 4],
      maxConcurrentBathers: 5,
      initialBathers: 3,
      spawnIntervalSeconds: 1.95,
      patienceSeconds: 12.2,
      pairKurnaChance: 0.45,
      maxSwimmers: 1,
      hasSoap: true,
      hasPestemal: true,
      hasTellak: true,
      threeStarScore: 2000,
      twoStarScore: 1300,
      isPilotReady: true,
      soapIntervalSeconds: 18.0,
      pestemalIntervalSeconds: 12.0,
      tellakIntervalSeconds: 11.5,
      swimmerIntervalSeconds: 8.0,
    ),
    // BÖLÜM 9 — 2 yüzücü, kalabalık kurnalar, sabun + üç engel dönüşümlü
    HamamLevelDefinition(
      levelNumber: 9,
      name: 'Kalabalık Kubbe',
      subtitle:
          'Havuzda 2 yüzücü, kalabalık kurnalar, sabun ve üç engel dönüşümlü!',
      shiftDurationSeconds: 58,
      activeKurnaIds: [0, 1, 2, 3, 4],
      maxConcurrentBathers: 5,
      initialBathers: 4,
      spawnIntervalSeconds: 1.80,
      patienceSeconds: 11.6,
      pairKurnaChance: 0.65,
      maxSwimmers: 2,
      hasSoap: true,
      hasPestemal: true,
      hasTellak: true,
      threeStarScore: 2250,
      twoStarScore: 1500,
      isPilotReady: true,
      soapIntervalSeconds: 18.5,
      pestemalIntervalSeconds: 12.0,
      tellakIntervalSeconds: 11.5,
      swimmerIntervalSeconds: 7.5,
    ),
    // BÖLÜM 10 — Büyük Final
    HamamLevelDefinition(
      levelNumber: 10,
      name: 'Büyük Hamam Finali',
      subtitle: 'En kalabalık hamam, 2 yüzücü, sabun ve tüm engeller — gerçek ustalık sınavı!',
      shiftDurationSeconds: 62,
      activeKurnaIds: [0, 1, 2, 3, 4],
      maxConcurrentBathers: 5,
      initialBathers: 4,
      spawnIntervalSeconds: 1.70,
      patienceSeconds: 11.0,
      pairKurnaChance: 0.75,
      maxSwimmers: 2,
      hasSoap: true,
      hasPestemal: true,
      hasTellak: true,
      threeStarScore: 2600,
      twoStarScore: 1700,
      isPilotReady: true,
      soapIntervalSeconds: 19.5,
      pestemalIntervalSeconds: 11.5,
      tellakIntervalSeconds: 10.8,
      swimmerIntervalSeconds: 6.8,
    ),
  ];

  static HamamLevelDefinition byNumber(int levelNumber) {
    final idx = (levelNumber - 1).clamp(0, levels.length - 1);
    return levels[idx];
  }

  static List<HamamLevelDefinition> get pilotLevels =>
      levels.where((l) => l.isPilotReady).toList();
}
