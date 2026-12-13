/// "Asker Uğurlaması" (10. ve Son Ana Bölüm) 10 seviyelik katalog.
/// İlerleme planı:
/// - Sv 1: Otogar peronu, sırtı kırmızı tüllü asker adayı, anne-baba, 1 akraba, 2 hareketli arkadaş (ENGELSİZ!)
/// - Sv 2: Kenarda Davulcu + 2 akraba + 3 arkadaş (ENGELSİZ!)
/// - Sv 3: Otobüs bagajına bavul taşıyan hareketli Muavin + Meşale dumanı engeli ("Arkadaşlar meşale yaktı!")
/// - Sv 4: Zurnacı + Halay çeken arkadaşlar (3 kişi) + 3 akraba
/// - Sv 5: Asker omuzlara alınıp havaya atılır (hareketli hedef!) + Ay-yıldızlı tül engeli + Enişteden Harçlık (+1 can, 1 kez)
/// - Sv 6: Asker Konvoyu ortalığı salladı engeli + 4 arkadaş + 4 akraba
/// - Sv 7: Kına tepsisi taşıyan yenge engeli (-1 can, bölünmeyen "Su gibi git gel yengem.") + Harçlık (1–2 kez)
/// - Sv 8: 5 arkadaş, 4 akraba, hızlı halay ve sıklaşan otogar temposu
/// - Sv 9: 5 arkadaş, 5 akraba, yoğun gece uğurlaması
/// - Sv 10: Tüm unsurlar, 6 halaycı arkadaş, 5 akraba, gece yıldızları ve Anıtkabir Finali'ne duygusal uğurlama!
class AskerUgurlamaLevelDefinition {
  const AskerUgurlamaLevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.relativeCount,
    required this.friendsCount,
    required this.friendsSpeed,
    required this.friendsHalayMode,
    required this.soldierTossedInAir,
    required this.soldierTossSpeed,
    required this.hasMuavin,
    required this.muavinSpeed,
    required this.hasDavulcu,
    required this.hasZurnaci,
    required this.hasFlareSmoke,
    required this.hasCrescentTulle,
    required this.hasConvoyShake,
    required this.hasHennaYenge,
    required this.hasHarclikBonus,
    required this.maxHarclikSpawns,
    required this.maxConcurrentTargets,
    required this.initialTargets,
    required this.spawnIntervalSeconds,
    required this.patienceSeconds,
    required this.threeStarScore,
    required this.twoStarScore,
    required this.nightFactor,
    this.flareIntervalSeconds = 15.0,
    this.tulleIntervalSeconds = 15.5,
    this.convoyIntervalSeconds = 15.0,
    this.yengeIntervalSeconds = 15.5,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final double shiftDurationSeconds;

  final int relativeCount;
  final int friendsCount;
  final double friendsSpeed;
  final bool friendsHalayMode;
  final bool soldierTossedInAir;
  final double soldierTossSpeed;
  final bool hasMuavin;
  final double muavinSpeed;
  final bool hasDavulcu;
  final bool hasZurnaci;

  final bool hasFlareSmoke;
  final bool hasCrescentTulle;
  final bool hasConvoyShake;
  final bool hasHennaYenge;
  final bool hasHarclikBonus;
  final int maxHarclikSpawns;

  final int maxConcurrentTargets;
  final int initialTargets;
  final double spawnIntervalSeconds;
  final double patienceSeconds;
  final int threeStarScore;
  final int twoStarScore;

  /// Akşamüstü -> yıldızlı otogar gecesi geçiş katsayısı (0.0 -> 1.0).
  final double nightFactor;

  final double flareIntervalSeconds;
  final double tulleIntervalSeconds;
  final double convoyIntervalSeconds;
  final double yengeIntervalSeconds;
}

class AskerUgurlamaLevelCatalog {
  AskerUgurlamaLevelCatalog._();

  static const List<AskerUgurlamaLevelDefinition> levels = [
    // SEVİYE 1 — Otogar peronu, sırtı kırmızı tüllü asker, anne-baba, 1 akraba, 2 hareketli arkadaş (ENGELSİZ!)
    AskerUgurlamaLevelDefinition(
      levelNumber: 1,
      name: 'Peron 1: Hayırlı Teskereler',
      subtitle: 'Asker adayı kırmızı tülüyle peronda! Anne, baba, akraba ve iki hareketli arkadaşa simit yetiştir.',
      shiftDurationSeconds: 42,
      relativeCount: 1,
      friendsCount: 2,
      friendsSpeed: 36.0,
      friendsHalayMode: false,
      soldierTossedInAir: false,
      soldierTossSpeed: 0.0,
      hasMuavin: false,
      muavinSpeed: 0.0,
      hasDavulcu: false,
      hasZurnaci: false,
      hasFlareSmoke: false,
      hasCrescentTulle: false,
      hasConvoyShake: false,
      hasHennaYenge: false,
      hasHarclikBonus: false,
      maxHarclikSpawns: 0,
      maxConcurrentTargets: 3,
      initialTargets: 3,
      spawnIntervalSeconds: 2.25,
      patienceSeconds: 13.8,
      threeStarScore: 860,
      twoStarScore: 540,
      nightFactor: 0.0,
    ),
    // SEVİYE 2 — Davulcu + 2 akraba + 3 arkadaş (ENGELSİZ!)
    AskerUgurlamaLevelDefinition(
      levelNumber: 2,
      name: 'Vur Davula, Meydan Şenlensin',
      subtitle:
          'Kenarda davulcu ritmi tuttu! Akraba ve arkadaş kalabalığı artıyor.',
      shiftDurationSeconds: 45,
      relativeCount: 2,
      friendsCount: 3,
      friendsSpeed: 40.0,
      friendsHalayMode: false,
      soldierTossedInAir: false,
      soldierTossSpeed: 0.0,
      hasMuavin: false,
      muavinSpeed: 0.0,
      hasDavulcu: true,
      hasZurnaci: false,
      hasFlareSmoke: false,
      hasCrescentTulle: false,
      hasConvoyShake: false,
      hasHennaYenge: false,
      hasHarclikBonus: false,
      maxHarclikSpawns: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 2.08,
      patienceSeconds: 13.2,
      threeStarScore: 1080,
      twoStarScore: 680,
      nightFactor: 0.14,
    ),
    // SEVİYE 3 — Bagaja bavul taşıyan Muavin + Meşale dumanı engeli!
    AskerUgurlamaLevelDefinition(
      levelNumber: 3,
      name: 'Arkadaşlar Meşale Yaktı!',
      subtitle: 'Muavin otobüs bagajına bavul taşıyor! Meşale dumanı çıkarsa birkaç saniyede dağılır.',
      shiftDurationSeconds: 48,
      relativeCount: 2,
      friendsCount: 3,
      friendsSpeed: 44.0,
      friendsHalayMode: false,
      soldierTossedInAir: false,
      soldierTossSpeed: 0.0,
      hasMuavin: true,
      muavinSpeed: 46.0,
      hasDavulcu: true,
      hasZurnaci: false,
      hasFlareSmoke: true,
      hasCrescentTulle: false,
      hasConvoyShake: false,
      hasHennaYenge: false,
      hasHarclikBonus: false,
      maxHarclikSpawns: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 1.96,
      patienceSeconds: 12.6,
      threeStarScore: 1280,
      twoStarScore: 820,
      nightFactor: 0.28,
      flareIntervalSeconds: 14.5,
    ),
    // SEVİYE 4 — Zurnacı + Halay çeken arkadaşlar + 3 akraba!
    AskerUgurlamaLevelDefinition(
      levelNumber: 4,
      name: 'Davul Zurna & Halay',
      subtitle: 'Zurnacı da katıldı, arkadaşlar halaya durdu! Hareketli halay ekibine tam isabet at.',
      shiftDurationSeconds: 50,
      relativeCount: 3,
      friendsCount: 3,
      friendsSpeed: 48.0,
      friendsHalayMode: true,
      soldierTossedInAir: false,
      soldierTossSpeed: 0.0,
      hasMuavin: true,
      muavinSpeed: 50.0,
      hasDavulcu: true,
      hasZurnaci: true,
      hasFlareSmoke: true,
      hasCrescentTulle: false,
      hasConvoyShake: false,
      hasHennaYenge: false,
      hasHarclikBonus: false,
      maxHarclikSpawns: 0,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.88,
      patienceSeconds: 12.2,
      threeStarScore: 1460,
      twoStarScore: 940,
      nightFactor: 0.40,
      flareIntervalSeconds: 14.4,
    ),
    // SEVİYE 5 — Omuzda havaya atılan asker + Ay-yıldızlı tül + Enişteden Harçlık (+1 Can, 1 kez)!
    AskerUgurlamaLevelDefinition(
      levelNumber: 5,
      name: 'Omuzlarda Havaya & Harçlık',
      subtitle: 'Asker omuzlarda havaya atılıyor! Ay-yıldızlı tül yüzüne gelirse aşağı kaydır; uçan harçlığı kap (+1 ♥)!',
      shiftDurationSeconds: 52,
      relativeCount: 3,
      friendsCount: 4,
      friendsSpeed: 50.0,
      friendsHalayMode: true,
      soldierTossedInAir: true,
      soldierTossSpeed: 42.0,
      hasMuavin: true,
      muavinSpeed: 52.0,
      hasDavulcu: true,
      hasZurnaci: true,
      hasFlareSmoke: true,
      hasCrescentTulle: true,
      hasConvoyShake: false,
      hasHennaYenge: false,
      hasHarclikBonus: true,
      maxHarclikSpawns: 1,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.80,
      patienceSeconds: 12.0,
      threeStarScore: 1640,
      twoStarScore: 1060,
      nightFactor: 0.52,
      flareIntervalSeconds: 14.8,
      tulleIntervalSeconds: 15.2,
    ),
    // SEVİYE 6 — Asker Konvoyu ortalığı salladı engeli!
    AskerUgurlamaLevelDefinition(
      levelNumber: 6,
      name: 'Asker Konvoyu Ortalığı Salladı!',
      subtitle: 'Otobüs arkasından kornalarla konvoy geçiyor; sarsıntı geçene kadar nişanını dengele!',
      shiftDurationSeconds: 54,
      relativeCount: 4,
      friendsCount: 4,
      friendsSpeed: 54.0,
      friendsHalayMode: true,
      soldierTossedInAir: true,
      soldierTossSpeed: 46.0,
      hasMuavin: true,
      muavinSpeed: 56.0,
      hasDavulcu: true,
      hasZurnaci: true,
      hasFlareSmoke: true,
      hasCrescentTulle: true,
      hasConvoyShake: true,
      hasHennaYenge: false,
      hasHarclikBonus: true,
      maxHarclikSpawns: 1,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.72,
      patienceSeconds: 11.9,
      threeStarScore: 1820,
      twoStarScore: 1180,
      nightFactor: 0.64,
      flareIntervalSeconds: 15.0,
      tulleIntervalSeconds: 15.2,
      convoyIntervalSeconds: 14.5,
    ),
    // SEVİYE 7 — Kına tepsisi taşıyan yenge (-1 Can!) + Harçlık (1–2 kez)!
    AskerUgurlamaLevelDefinition(
      levelNumber: 7,
      name: 'Su Gibi Git Gel Yengem',
      subtitle: 'Kına tepsisi taşıyan yenge geçerken simit çarpma (-1 can)! Otobüs hareket saatine az kaldı.',
      shiftDurationSeconds: 56,
      relativeCount: 4,
      friendsCount: 4,
      friendsSpeed: 56.0,
      friendsHalayMode: true,
      soldierTossedInAir: true,
      soldierTossSpeed: 50.0,
      hasMuavin: true,
      muavinSpeed: 58.0,
      hasDavulcu: true,
      hasZurnaci: true,
      hasFlareSmoke: true,
      hasCrescentTulle: true,
      hasConvoyShake: true,
      hasHennaYenge: true,
      hasHarclikBonus: true,
      maxHarclikSpawns: 2,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.66,
      patienceSeconds: 12.0,
      threeStarScore: 2000,
      twoStarScore: 1290,
      nightFactor: 0.74,
      flareIntervalSeconds: 14.8,
      tulleIntervalSeconds: 15.0,
      convoyIntervalSeconds: 14.6,
      yengeIntervalSeconds: 14.2,
    ),
    // SEVİYE 8 — 5 halaycı arkadaş, hızlı muavin ve yoğun uğurlama!
    AskerUgurlamaLevelDefinition(
      levelNumber: 8,
      name: 'Son Anons Yapıldı',
      subtitle: 'Beş arkadaş halayda, asker omuzlarda, muavin son bavulları otobüse yerleştiriyor!',
      shiftDurationSeconds: 58,
      relativeCount: 4,
      friendsCount: 5,
      friendsSpeed: 60.0,
      friendsHalayMode: true,
      soldierTossedInAir: true,
      soldierTossSpeed: 54.0,
      hasMuavin: true,
      muavinSpeed: 62.0,
      hasDavulcu: true,
      hasZurnaci: true,
      hasFlareSmoke: true,
      hasCrescentTulle: true,
      hasConvoyShake: true,
      hasHennaYenge: true,
      hasHarclikBonus: true,
      maxHarclikSpawns: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.58,
      patienceSeconds: 12.2,
      threeStarScore: 2180,
      twoStarScore: 1400,
      nightFactor: 0.84,
      flareIntervalSeconds: 14.2,
      tulleIntervalSeconds: 14.6,
      convoyIntervalSeconds: 14.2,
      yengeIntervalSeconds: 13.8,
    ),
    // SEVİYE 9 — 5 akraba + 5 arkadaş + yıldızlı otogar gecesi!
    AskerUgurlamaLevelDefinition(
      levelNumber: 9,
      name: 'Peronda Coşku Dorukta',
      subtitle: 'Bütün akrabalar ve arkadaşlar peronda! Meşale, tül, konvoy ve kına tepsisine dikkat!',
      shiftDurationSeconds: 60,
      relativeCount: 5,
      friendsCount: 5,
      friendsSpeed: 63.0,
      friendsHalayMode: true,
      soldierTossedInAir: true,
      soldierTossSpeed: 58.0,
      hasMuavin: true,
      muavinSpeed: 66.0,
      hasDavulcu: true,
      hasZurnaci: true,
      hasFlareSmoke: true,
      hasCrescentTulle: true,
      hasConvoyShake: true,
      hasHennaYenge: true,
      hasHarclikBonus: true,
      maxHarclikSpawns: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.52,
      patienceSeconds: 12.5,
      threeStarScore: 2360,
      twoStarScore: 1520,
      nightFactor: 0.92,
      flareIntervalSeconds: 13.5,
      tulleIntervalSeconds: 14.0,
      convoyIntervalSeconds: 13.6,
      yengeIntervalSeconds: 13.2,
    ),
    // SEVİYE 10 — Büyük Uğurlama Finali (Anıtkabir'e giden son durak!)
    AskerUgurlamaLevelDefinition(
      levelNumber: 10,
      name: 'En Büyük Asker Bizim Asker!',
      subtitle: 'Tüm otogar ayakta! Altı arkadaş, beş akraba, otobüs farları ve Anıtkabir yoluna son uğurlama!',
      shiftDurationSeconds: 62,
      relativeCount: 5,
      friendsCount: 6,
      friendsSpeed: 66.0,
      friendsHalayMode: true,
      soldierTossedInAir: true,
      soldierTossSpeed: 62.0,
      hasMuavin: true,
      muavinSpeed: 70.0,
      hasDavulcu: true,
      hasZurnaci: true,
      hasFlareSmoke: true,
      hasCrescentTulle: true,
      hasConvoyShake: true,
      hasHennaYenge: true,
      hasHarclikBonus: true,
      maxHarclikSpawns: 2,
      maxConcurrentTargets: 6,
      initialTargets: 4,
      spawnIntervalSeconds: 1.46,
      patienceSeconds: 12.8,
      threeStarScore: 2540,
      twoStarScore: 1640,
      nightFactor: 1.0,
      flareIntervalSeconds: 12.8,
      tulleIntervalSeconds: 13.4,
      convoyIntervalSeconds: 13.0,
      yengeIntervalSeconds: 12.8,
    ),
  ];

  static AskerUgurlamaLevelDefinition byNumber(int levelNumber) {
    final idx = (levelNumber - 1).clamp(0, levels.length - 1);
    return levels[idx];
  }
}
