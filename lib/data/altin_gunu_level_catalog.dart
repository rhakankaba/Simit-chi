/// "Altın Günü" (8. Ana Bölüm) 10 seviyelik katalog.
/// Açılış sırası:
/// - Sv 1: Ev sahibi + 2 teyze + yemek masası (engelsiz)
/// - Sv 2: 3. teyze (engelsiz)
/// - Sv 3: Anne terliği engeli + genç kadın (telefonla fotoğraf çeken)
/// - Sv 4: Ortada göbek atan 2 teyze (hareketli hedef)
/// - Sv 5: Tül engeli (aşağı kaydırarak aç) + kayınvalide (bastonlu, köşede)
/// - Sv 6: Taşan çaydanlık buharı engeli + bonus çeyrek altın (+1 can, 1 kez)
/// - Sv 7: Tepsiyle çay dağıtan gelin engeli (-1 can) + göbek atan 3 teyze
/// - Sv 8: Göbek atan 4 teyze + 5–6 sabit hedef + çeyrek altın (1–2 kez)
/// - Sv 9: Çocuklar (simit kapıp kaçan, 2 kişi)
/// - Sv 10: Tüm unsurlar, 6 teyze, 3 çocuk, yoğun salon!
class AltinGunuLevelDefinition {
  const AltinGunuLevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.teyzeSeatCount,
    required this.hasYoungWoman,
    required this.hasMotherInLaw,
    required this.dancingTeyzeCount,
    required this.danceSpeed,
    required this.snatcherKidsCount,
    required this.kidsSpeed,
    required this.hasMotherSlipper,
    required this.hasTulleCurtain,
    required this.hasTeapotSteam,
    required this.hasTeaBride,
    required this.hasQuarterGoldBonus,
    required this.maxQuarterGoldSpawns,
    required this.maxConcurrentTargets,
    required this.initialTargets,
    required this.spawnIntervalSeconds,
    required this.patienceSeconds,
    required this.threeStarScore,
    required this.twoStarScore,
    this.slipperIntervalSeconds = 15.0,
    this.tulleIntervalSeconds = 16.0,
    this.steamIntervalSeconds = 16.0,
    this.teaBrideIntervalSeconds = 15.0,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final double shiftDurationSeconds;

  /// Masa ve koltuklarda oturan sabit teyze sayısı (2..6; Ev sahibi her zaman var).
  final int teyzeSeatCount;
  final bool hasYoungWoman;
  final bool hasMotherInLaw;
  final int dancingTeyzeCount;
  final double danceSpeed;
  final int snatcherKidsCount;
  final double kidsSpeed;
  final bool hasMotherSlipper;
  final bool hasTulleCurtain;
  final bool hasTeapotSteam;
  final bool hasTeaBride;
  final bool hasQuarterGoldBonus;
  final int maxQuarterGoldSpawns;
  final int maxConcurrentTargets;
  final int initialTargets;
  final double spawnIntervalSeconds;
  final double patienceSeconds;
  final int threeStarScore;
  final int twoStarScore;
  final double slipperIntervalSeconds;
  final double tulleIntervalSeconds;
  final double steamIntervalSeconds;
  final double teaBrideIntervalSeconds;

  /// Sabit hedef slotlarının toplam sayısı (Ev sahibi + teyzeler + genç kadın + kayınvalide).
  int get totalFixedTargetSlots =>
      1 + teyzeSeatCount + (hasYoungWoman ? 1 : 0) + (hasMotherInLaw ? 1 : 0);
}

class AltinGunuLevelCatalog {
  AltinGunuLevelCatalog._();

  static const List<AltinGunuLevelDefinition> levels = [
    // SEVİYE 1 — Ev sahibi + 2 teyze + yemek masası (ENGELSİZ!)
    AltinGunuLevelDefinition(
      levelNumber: 1,
      name: 'Hoş Geldiniz Ayol',
      subtitle: 'Ev sahibi ve iki teyze sofra başında! Simitleri yemeklere düşürmeden ulaştır.',
      shiftDurationSeconds: 42,
      teyzeSeatCount: 2,
      hasYoungWoman: false,
      hasMotherInLaw: false,
      dancingTeyzeCount: 0,
      danceSpeed: 0.0,
      snatcherKidsCount: 0,
      kidsSpeed: 0.0,
      hasMotherSlipper: false,
      hasTulleCurtain: false,
      hasTeapotSteam: false,
      hasTeaBride: false,
      hasQuarterGoldBonus: false,
      maxQuarterGoldSpawns: 0,
      maxConcurrentTargets: 3,
      initialTargets: 2,
      spawnIntervalSeconds: 2.35,
      patienceSeconds: 13.6,
      threeStarScore: 860,
      twoStarScore: 540,
    ),
    // SEVİYE 2 — 3. teyze gelir (ENGELSİZ!)
    AltinGunuLevelDefinition(
      levelNumber: 2,
      name: 'Kısırlar, Börekler Hazır',
      subtitle: 'Üçüncü teyze de koltuğuna yerleşti! Sıcak simitleri sırayla yetiştir.',
      shiftDurationSeconds: 45,
      teyzeSeatCount: 3,
      hasYoungWoman: false,
      hasMotherInLaw: false,
      dancingTeyzeCount: 0,
      danceSpeed: 0.0,
      snatcherKidsCount: 0,
      kidsSpeed: 0.0,
      hasMotherSlipper: false,
      hasTulleCurtain: false,
      hasTeapotSteam: false,
      hasTeaBride: false,
      hasQuarterGoldBonus: false,
      maxQuarterGoldSpawns: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 2.15,
      patienceSeconds: 12.9,
      threeStarScore: 1080,
      twoStarScore: 680,
    ),
    // SEVİYE 3 — Anne terliği engeli + telefonla fotoğraf çeken genç kadın!
    AltinGunuLevelDefinition(
      levelNumber: 3,
      name: 'Ayakkabıyla Girmeseydin!',
      subtitle: 'Genç komşu fotoğraf çekiyor! Anne terliği çarparsa nişangâhın bir süre şaşar.',
      shiftDurationSeconds: 48,
      teyzeSeatCount: 3,
      hasYoungWoman: true,
      hasMotherInLaw: false,
      dancingTeyzeCount: 0,
      danceSpeed: 0.0,
      snatcherKidsCount: 0,
      kidsSpeed: 0.0,
      hasMotherSlipper: true,
      hasTulleCurtain: false,
      hasTeapotSteam: false,
      hasTeaBride: false,
      hasQuarterGoldBonus: false,
      maxQuarterGoldSpawns: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 2.0,
      patienceSeconds: 12.3,
      threeStarScore: 1280,
      twoStarScore: 820,
      slipperIntervalSeconds: 14.8,
    ),
    // SEVİYE 4 — Ortada göbek atan 2 teyze (hareketli hedef!)
    AltinGunuLevelDefinition(
      levelNumber: 4,
      name: 'Oynayın Kızlar!',
      subtitle: 'Salonun ortasında iki teyze göbek atıyor! Hareketli hedeflere tam zamanında at.',
      shiftDurationSeconds: 50,
      teyzeSeatCount: 3,
      hasYoungWoman: true,
      hasMotherInLaw: false,
      dancingTeyzeCount: 2,
      danceSpeed: 40.0,
      snatcherKidsCount: 0,
      kidsSpeed: 0.0,
      hasMotherSlipper: true,
      hasTulleCurtain: false,
      hasTeapotSteam: false,
      hasTeaBride: false,
      hasQuarterGoldBonus: false,
      maxQuarterGoldSpawns: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 1.92,
      patienceSeconds: 11.9,
      threeStarScore: 1480,
      twoStarScore: 950,
      slipperIntervalSeconds: 14.5,
    ),
    // SEVİYE 5 — Tül engeli (aşağı kaydır!) + Kayınvalide (köşede, bastonlu!)
    AltinGunuLevelDefinition(
      levelNumber: 5,
      name: 'Kayınvalide Köşesi & Tül',
      subtitle: 'Kayınvalide başköşede! Rüzgârla yüzüne gelen tülü aşağı kaydırarak kaldır.',
      shiftDurationSeconds: 52,
      teyzeSeatCount: 3,
      hasYoungWoman: true,
      hasMotherInLaw: true,
      dancingTeyzeCount: 2,
      danceSpeed: 45.0,
      snatcherKidsCount: 0,
      kidsSpeed: 0.0,
      hasMotherSlipper: true,
      hasTulleCurtain: true,
      hasTeapotSteam: false,
      hasTeaBride: false,
      hasQuarterGoldBonus: false,
      maxQuarterGoldSpawns: 0,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.84,
      patienceSeconds: 11.5,
      threeStarScore: 1680,
      twoStarScore: 1080,
      slipperIntervalSeconds: 15.0,
      tulleIntervalSeconds: 15.5,
    ),
    // SEVİYE 6 — Taşan çaydanlık buharı + Bonus Çeyrek Altın (+1 Can, 1 kez!)
    AltinGunuLevelDefinition(
      levelNumber: 6,
      name: 'Çaydanlık Buharı & Çeyrek Altın',
      subtitle: 'Buhar odayı sarabilir! Havada süzülen çeyrek altını vurursan +1 can kazanırsın.',
      shiftDurationSeconds: 54,
      teyzeSeatCount: 4,
      hasYoungWoman: true,
      hasMotherInLaw: true,
      dancingTeyzeCount: 2,
      danceSpeed: 48.0,
      snatcherKidsCount: 0,
      kidsSpeed: 0.0,
      hasMotherSlipper: true,
      hasTulleCurtain: true,
      hasTeapotSteam: true,
      hasTeaBride: false,
      hasQuarterGoldBonus: true,
      maxQuarterGoldSpawns: 1,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.76,
      patienceSeconds: 11.3,
      threeStarScore: 1880,
      twoStarScore: 1200,
      slipperIntervalSeconds: 15.0,
      tulleIntervalSeconds: 15.5,
      steamIntervalSeconds: 15.0,
    ),
    // SEVİYE 7 — Tepsiyle çay dağıtan gelin engeli (-1 Can!) + Göbek atan 3 teyze!
    AltinGunuLevelDefinition(
      levelNumber: 7,
      name: 'Çaylar Geliyor, Dikkat!',
      subtitle: 'Tepsiyle çay dağıtan geline simit çarparsa -1 can! Ortada üç teyze oynuyor.',
      shiftDurationSeconds: 56,
      teyzeSeatCount: 4,
      hasYoungWoman: true,
      hasMotherInLaw: true,
      dancingTeyzeCount: 3,
      danceSpeed: 52.0,
      snatcherKidsCount: 0,
      kidsSpeed: 0.0,
      hasMotherSlipper: true,
      hasTulleCurtain: true,
      hasTeapotSteam: true,
      hasTeaBride: true,
      hasQuarterGoldBonus: true,
      maxQuarterGoldSpawns: 1,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.68,
      patienceSeconds: 11.1,
      threeStarScore: 2060,
      twoStarScore: 1320,
      slipperIntervalSeconds: 14.6,
      tulleIntervalSeconds: 15.0,
      steamIntervalSeconds: 14.8,
      teaBrideIntervalSeconds: 14.2,
    ),
    // SEVİYE 8 — Göbek atan 4 teyze + 5–6 sabit hedef + Çeyrek Altın (1–2 kez)!
    AltinGunuLevelDefinition(
      levelNumber: 8,
      name: 'Salon Şenlendi',
      subtitle: 'Dört teyze göbek atıyor, masalar dolu! Çay tepsisine dikkat, çeyrek altını yakala.',
      shiftDurationSeconds: 58,
      teyzeSeatCount: 5,
      hasYoungWoman: true,
      hasMotherInLaw: true,
      dancingTeyzeCount: 4,
      danceSpeed: 56.0,
      snatcherKidsCount: 0,
      kidsSpeed: 0.0,
      hasMotherSlipper: true,
      hasTulleCurtain: true,
      hasTeapotSteam: true,
      hasTeaBride: true,
      hasQuarterGoldBonus: true,
      maxQuarterGoldSpawns: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.60,
      patienceSeconds: 11.0,
      threeStarScore: 2260,
      twoStarScore: 1450,
      slipperIntervalSeconds: 13.8,
      tulleIntervalSeconds: 14.4,
      steamIntervalSeconds: 14.2,
      teaBrideIntervalSeconds: 13.6,
    ),
    // SEVİYE 9 — Çocuklar (simit kapıp kaçan, 2 kişi)!
    AltinGunuLevelDefinition(
      levelNumber: 9,
      name: 'Ayy Çocuklar Simidi Kaptı!',
      subtitle: 'İki yaramaz çocuk dans eden teyzelerin arasında koşuyor; simidi havada kapabilirler!',
      shiftDurationSeconds: 60,
      teyzeSeatCount: 5,
      hasYoungWoman: true,
      hasMotherInLaw: true,
      dancingTeyzeCount: 4,
      danceSpeed: 58.0,
      snatcherKidsCount: 2,
      kidsSpeed: 54.0,
      hasMotherSlipper: true,
      hasTulleCurtain: true,
      hasTeapotSteam: true,
      hasTeaBride: true,
      hasQuarterGoldBonus: true,
      maxQuarterGoldSpawns: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.54,
      patienceSeconds: 12.0,
      threeStarScore: 2440,
      twoStarScore: 1580,
      slipperIntervalSeconds: 13.4,
      tulleIntervalSeconds: 13.8,
      steamIntervalSeconds: 13.6,
      teaBrideIntervalSeconds: 13.2,
    ),
    // SEVİYE 10 — Tüm unsurlar, 6 teyze, 3 çocuk, yoğun altın günü salonu!
    AltinGunuLevelDefinition(
      levelNumber: 10,
      name: 'Büyük Altın Günü Finali',
      subtitle: 'Tüm salon tıklım tıklım! Altı teyze, dört dansçı, üç çocuk ve tüm sürprizler bir arada!',
      shiftDurationSeconds: 62,
      teyzeSeatCount: 6,
      hasYoungWoman: true,
      hasMotherInLaw: true,
      dancingTeyzeCount: 4,
      danceSpeed: 62.0,
      snatcherKidsCount: 3,
      kidsSpeed: 58.0,
      hasMotherSlipper: true,
      hasTulleCurtain: true,
      hasTeapotSteam: true,
      hasTeaBride: true,
      hasQuarterGoldBonus: true,
      maxQuarterGoldSpawns: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.48,
      patienceSeconds: 12.2,
      threeStarScore: 2620,
      twoStarScore: 1700,
      slipperIntervalSeconds: 12.8,
      tulleIntervalSeconds: 13.4,
      steamIntervalSeconds: 13.0,
      teaBrideIntervalSeconds: 12.8,
    ),
  ];

  static AltinGunuLevelDefinition byNumber(int levelNumber) {
    final idx = (levelNumber - 1).clamp(0, levels.length - 1);
    return levels[idx];
  }
}
