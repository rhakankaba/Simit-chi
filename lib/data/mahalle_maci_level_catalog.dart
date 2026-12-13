/// "Mahalle Maçı" (9. Ana Bölüm) 10 seviyelik katalog.
/// Seviye planı (ilk görünme seviyeleri birebir korunur):
/// - Sv 1: 2 oyuncu + 1 seyirci (ENGELSİZ!)
/// - Sv 2: 3. oyuncu, kapıdaki bakkal amca, top getiren küçük çocuk (ENGELSİZ!)
/// - Sv 3: Toz bulutu engeli ("Ortalık toz oldu!")
/// - Sv 4: İlk kaleci, 4 oyuncu
/// - Sv 5: Balkondaki teyze, salçalı ekmek bonusu (+1 can, 1 kez)
/// - Sv 6: Top sana çarptı engeli ("Top sana çarptı!")
/// - Sv 7: Mahalle abisi engeli ("Mahalle abisi geçiyor!"), 5 oyuncu, salçalı ekmek (1–2 kez)
/// - Sv 8: İkinci kaleci, "Annesi yemeğe çağırdı!" olayı
/// - Sv 9: 6 oyuncu, hızlı top, olay sıklaşır
/// - Sv 10: Tüm unsurlar, 7 oyuncu, akşam gün batımı ve yanan sokak lambaları!
class MahalleMaciLevelDefinition {
  const MahalleMaciLevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.playingKidsCount,
    required this.playerRunSpeed,
    required this.ballSpeed,
    required this.spectatorCount,
    required this.hasBallRetriever,
    required this.hasBakkalAmca,
    required this.hasBalconyAuntie,
    required this.goalkeeperCount,
    required this.goalkeeperSpeed,
    required this.hasDustCloud,
    required this.hasBallHitHero,
    required this.hasMahalleAbisi,
    required this.hasMomDinnerCall,
    required this.hasSalcaliEkmekBonus,
    required this.maxSalcaliEkmekSpawns,
    required this.maxConcurrentTargets,
    required this.initialTargets,
    required this.spawnIntervalSeconds,
    required this.patienceSeconds,
    required this.threeStarScore,
    required this.twoStarScore,
    required this.sunsetFactor,
    this.streetLampsOn = false,
    this.dustIntervalSeconds = 15.0,
    this.ballHitIntervalSeconds = 15.5,
    this.abiIntervalSeconds = 16.0,
    this.momCallIntervalSeconds = 16.0,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final double shiftDurationSeconds;

  /// Sahada topun peşinde koşan oyuncu sayısı (Sv 1: 2 -> Sv 10: 7).
  final int playingKidsCount;
  final double playerRunSpeed;
  final double ballSpeed;

  /// Kenarda oturan seyirci çocuk sayısı (1..3).
  final int spectatorCount;
  final bool hasBallRetriever;
  final bool hasBakkalAmca;
  final bool hasBalconyAuntie;

  /// Kaleci sayısı (0, 1: Sv 4+, 2: Sv 8+).
  final int goalkeeperCount;
  final double goalkeeperSpeed;

  final bool hasDustCloud;
  final bool hasBallHitHero;
  final bool hasMahalleAbisi;
  final bool hasMomDinnerCall;
  final bool hasSalcaliEkmekBonus;
  final int maxSalcaliEkmekSpawns;

  final int maxConcurrentTargets;
  final int initialTargets;
  final double spawnIntervalSeconds;
  final double patienceSeconds;
  final int threeStarScore;
  final int twoStarScore;

  /// Akşamüstü gün batımı derecesi: 0.0 (sıcak ikindi) -> 1.0 (akşam ve sokak lambaları).
  final double sunsetFactor;
  final bool streetLampsOn;

  final double dustIntervalSeconds;
  final double ballHitIntervalSeconds;
  final double abiIntervalSeconds;
  final double momCallIntervalSeconds;
}

class MahalleMaciLevelCatalog {
  MahalleMaciLevelCatalog._();

  static const List<MahalleMaciLevelDefinition> levels = [
    // SEVİYE 1 — 2 oyuncu + 1 seyirci (ENGELSİZ!)
    MahalleMaciLevelDefinition(
      levelNumber: 1,
      name: 'Taşları Dizdik, Maç Başlar',
      subtitle: 'Arsada 2 oyuncu ve kenarda 1 seyirci var! Sıcak simitleri sırayla ulaştır.',
      shiftDurationSeconds: 42,
      playingKidsCount: 2,
      playerRunSpeed: 38.0,
      ballSpeed: 64.0,
      spectatorCount: 1,
      hasBallRetriever: false,
      hasBakkalAmca: false,
      hasBalconyAuntie: false,
      goalkeeperCount: 0,
      goalkeeperSpeed: 0.0,
      hasDustCloud: false,
      hasBallHitHero: false,
      hasMahalleAbisi: false,
      hasMomDinnerCall: false,
      hasSalcaliEkmekBonus: false,
      maxSalcaliEkmekSpawns: 0,
      maxConcurrentTargets: 3,
      initialTargets: 2,
      spawnIntervalSeconds: 2.25,
      patienceSeconds: 13.8,
      threeStarScore: 860,
      twoStarScore: 540,
      sunsetFactor: 0.0,
    ),
    // SEVİYE 2 — 3. oyuncu + Bakkal Amca + Top getiren küçük çocuk (ENGELSİZ!)
    MahalleMaciLevelDefinition(
      levelNumber: 2,
      name: 'Bakkal Amca Kapıda',
      subtitle: 'Üçüncü oyuncu sahada, Bakkal Amca kapıdan izliyor, minik top toplayıcı taşta!',
      shiftDurationSeconds: 45,
      playingKidsCount: 3,
      playerRunSpeed: 42.0,
      ballSpeed: 70.0,
      spectatorCount: 1,
      hasBallRetriever: true,
      hasBakkalAmca: true,
      hasBalconyAuntie: false,
      goalkeeperCount: 0,
      goalkeeperSpeed: 0.0,
      hasDustCloud: false,
      hasBallHitHero: false,
      hasMahalleAbisi: false,
      hasMomDinnerCall: false,
      hasSalcaliEkmekBonus: false,
      maxSalcaliEkmekSpawns: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 2.05,
      patienceSeconds: 13.0,
      threeStarScore: 1080,
      twoStarScore: 680,
      sunsetFactor: 0.12,
    ),
    // SEVİYE 3 — Toz Bulutu engeli ("Ortalık toz oldu!")
    MahalleMaciLevelDefinition(
      levelNumber: 3,
      name: 'Ortalık Toz Oldu!',
      subtitle: 'Toprak arsada rüzgârla toz bulutu kalkabilir; birkaç saniyede kendiliğinden dağılır.',
      shiftDurationSeconds: 48,
      playingKidsCount: 3,
      playerRunSpeed: 46.0,
      ballSpeed: 76.0,
      spectatorCount: 2,
      hasBallRetriever: true,
      hasBakkalAmca: true,
      hasBalconyAuntie: false,
      goalkeeperCount: 0,
      goalkeeperSpeed: 0.0,
      hasDustCloud: true,
      hasBallHitHero: false,
      hasMahalleAbisi: false,
      hasMomDinnerCall: false,
      hasSalcaliEkmekBonus: false,
      maxSalcaliEkmekSpawns: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 1.95,
      patienceSeconds: 12.4,
      threeStarScore: 1280,
      twoStarScore: 820,
      sunsetFactor: 0.24,
      dustIntervalSeconds: 14.5,
    ),
    // SEVİYE 4 — İlk Kaleci + 4 Oyuncu
    MahalleMaciLevelDefinition(
      levelNumber: 4,
      name: 'İlk Kaleci Panter Gibi',
      subtitle: 'Sol taş kalede panter kaleci var ve dört oyuncu topun peşinde koşuyor!',
      shiftDurationSeconds: 50,
      playingKidsCount: 4,
      playerRunSpeed: 49.0,
      ballSpeed: 82.0,
      spectatorCount: 2,
      hasBallRetriever: true,
      hasBakkalAmca: true,
      hasBalconyAuntie: false,
      goalkeeperCount: 1,
      goalkeeperSpeed: 42.0,
      hasDustCloud: true,
      hasBallHitHero: false,
      hasMahalleAbisi: false,
      hasMomDinnerCall: false,
      hasSalcaliEkmekBonus: false,
      maxSalcaliEkmekSpawns: 0,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.86,
      patienceSeconds: 12.0,
      threeStarScore: 1480,
      twoStarScore: 950,
      sunsetFactor: 0.36,
      dustIntervalSeconds: 14.2,
    ),
    // SEVİYE 5 — Balkondaki Teyze + Bonus Salçalı Ekmek (+1 Can, 1 kez)
    MahalleMaciLevelDefinition(
      levelNumber: 5,
      name: 'Salçalı Ekmek Havada!',
      subtitle: 'Balkondaki teyze çıktı! Havada süzülen salçalı ekmeği simitle yakalarsan +1 can.',
      shiftDurationSeconds: 52,
      playingKidsCount: 4,
      playerRunSpeed: 52.0,
      ballSpeed: 88.0,
      spectatorCount: 2,
      hasBallRetriever: true,
      hasBakkalAmca: true,
      hasBalconyAuntie: true,
      goalkeeperCount: 1,
      goalkeeperSpeed: 46.0,
      hasDustCloud: true,
      hasBallHitHero: false,
      hasMahalleAbisi: false,
      hasMomDinnerCall: false,
      hasSalcaliEkmekBonus: true,
      maxSalcaliEkmekSpawns: 1,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.78,
      patienceSeconds: 11.7,
      threeStarScore: 1660,
      twoStarScore: 1060,
      sunsetFactor: 0.48,
      dustIntervalSeconds: 14.5,
    ),
    // SEVİYE 6 — Top Sana Çarptı engeli ("Top sana çarptı!")
    MahalleMaciLevelDefinition(
      levelNumber: 6,
      name: 'Serseri Top Geliyor!',
      subtitle: 'Yuvarlanan şut sana çarparsa nişangâhın bir süre şaşar, sakin kalıp bekle!',
      shiftDurationSeconds: 54,
      playingKidsCount: 4,
      playerRunSpeed: 55.0,
      ballSpeed: 94.0,
      spectatorCount: 3,
      hasBallRetriever: true,
      hasBakkalAmca: true,
      hasBalconyAuntie: true,
      goalkeeperCount: 1,
      goalkeeperSpeed: 50.0,
      hasDustCloud: true,
      hasBallHitHero: true,
      hasMahalleAbisi: false,
      hasMomDinnerCall: false,
      hasSalcaliEkmekBonus: true,
      maxSalcaliEkmekSpawns: 1,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.70,
      patienceSeconds: 11.5,
      threeStarScore: 1840,
      twoStarScore: 1180,
      sunsetFactor: 0.60,
      dustIntervalSeconds: 15.0,
      ballHitIntervalSeconds: 14.5,
    ),
    // SEVİYE 7 — Mahalle Abisi engeli (-1 Can!) + 5 Oyuncu + Salçalı Ekmek (1–2 kez)
    MahalleMaciLevelDefinition(
      levelNumber: 7,
      name: 'Mahalle Abisi Geçiyor!',
      subtitle: 'Sahanın ortasından atletli mahalle abisi geçerken simit çarpma (-1 can)! Beş oyuncu sahada.',
      shiftDurationSeconds: 56,
      playingKidsCount: 5,
      playerRunSpeed: 58.0,
      ballSpeed: 100.0,
      spectatorCount: 3,
      hasBallRetriever: true,
      hasBakkalAmca: true,
      hasBalconyAuntie: true,
      goalkeeperCount: 1,
      goalkeeperSpeed: 52.0,
      hasDustCloud: true,
      hasBallHitHero: true,
      hasMahalleAbisi: true,
      hasMomDinnerCall: false,
      hasSalcaliEkmekBonus: true,
      maxSalcaliEkmekSpawns: 2,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.62,
      patienceSeconds: 11.4,
      threeStarScore: 2020,
      twoStarScore: 1300,
      sunsetFactor: 0.72,
      dustIntervalSeconds: 15.0,
      ballHitIntervalSeconds: 14.8,
      abiIntervalSeconds: 14.2,
    ),
    // SEVİYE 8 — İkinci Kaleci + "Annesi yemeğe çağırdı!" olayı
    MahalleMaciLevelDefinition(
      levelNumber: 8,
      name: 'Annesi Yemeğe Çağırdı!',
      subtitle: 'İki kale de dolu! Bazen bir oyuncuyu annesi eve çağırır — ceza yok, sıradakine odaklan.',
      shiftDurationSeconds: 58,
      playingKidsCount: 5,
      playerRunSpeed: 61.0,
      ballSpeed: 106.0,
      spectatorCount: 3,
      hasBallRetriever: true,
      hasBakkalAmca: true,
      hasBalconyAuntie: true,
      goalkeeperCount: 2,
      goalkeeperSpeed: 55.0,
      hasDustCloud: true,
      hasBallHitHero: true,
      hasMahalleAbisi: true,
      hasMomDinnerCall: true,
      hasSalcaliEkmekBonus: true,
      maxSalcaliEkmekSpawns: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.56,
      patienceSeconds: 11.3,
      threeStarScore: 2200,
      twoStarScore: 1420,
      sunsetFactor: 0.82,
      streetLampsOn: true,
      dustIntervalSeconds: 14.5,
      ballHitIntervalSeconds: 14.5,
      abiIntervalSeconds: 14.4,
      momCallIntervalSeconds: 14.0,
    ),
    // SEVİYE 9 — 6 Oyuncu, hızlı top, olaylar sıklaşır
    MahalleMaciLevelDefinition(
      levelNumber: 9,
      name: 'Uzatma Dakikaları',
      subtitle: 'Altı oyuncu, hızlı top ve sıklaşan mahalle olayları! Güneş batıyor, lambalar yandı.',
      shiftDurationSeconds: 60,
      playingKidsCount: 6,
      playerRunSpeed: 65.0,
      ballSpeed: 116.0,
      spectatorCount: 3,
      hasBallRetriever: true,
      hasBakkalAmca: true,
      hasBalconyAuntie: true,
      goalkeeperCount: 2,
      goalkeeperSpeed: 60.0,
      hasDustCloud: true,
      hasBallHitHero: true,
      hasMahalleAbisi: true,
      hasMomDinnerCall: true,
      hasSalcaliEkmekBonus: true,
      maxSalcaliEkmekSpawns: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.48,
      patienceSeconds: 12.2,
      threeStarScore: 2380,
      twoStarScore: 1540,
      sunsetFactor: 0.92,
      streetLampsOn: true,
      dustIntervalSeconds: 13.4,
      ballHitIntervalSeconds: 13.6,
      abiIntervalSeconds: 13.5,
      momCallIntervalSeconds: 11.6,
    ),
    // SEVİYE 10 — Tüm unsurlar, 7 oyuncu, akşam sokak lambaları!
    MahalleMaciLevelDefinition(
      levelNumber: 10,
      name: 'Akşam Lambası Altında Final',
      subtitle: 'Yedi oyuncu, iki kaleci, tüm mahalle ve yanan sokak lambaları! Son golü simitle at!',
      shiftDurationSeconds: 62,
      playingKidsCount: 7,
      playerRunSpeed: 69.0,
      ballSpeed: 124.0,
      spectatorCount: 3,
      hasBallRetriever: true,
      hasBakkalAmca: true,
      hasBalconyAuntie: true,
      goalkeeperCount: 2,
      goalkeeperSpeed: 64.0,
      hasDustCloud: true,
      hasBallHitHero: true,
      hasMahalleAbisi: true,
      hasMomDinnerCall: true,
      hasSalcaliEkmekBonus: true,
      maxSalcaliEkmekSpawns: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.42,
      patienceSeconds: 12.8,
      threeStarScore: 2560,
      twoStarScore: 1660,
      sunsetFactor: 1.0,
      streetLampsOn: true,
      dustIntervalSeconds: 12.6,
      ballHitIntervalSeconds: 12.8,
      abiIntervalSeconds: 12.8,
      momCallIntervalSeconds: 10.5,
    ),
  ];

  static MahalleMaciLevelDefinition byNumber(int levelNumber) {
    final idx = (levelNumber - 1).clamp(0, levels.length - 1);
    return levels[idx];
  }
}
