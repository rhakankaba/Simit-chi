/// "Köy Düğünü" (6. Ana Bölüm) 10 seviyelik katalog.
/// Zorluk akışı:
/// - Sv 1: Gelin, Damat ve 2 sandalyeli davetli (kolay giriş)
/// - Sv 2: 4 sandalyeli davetli + Davulcu, Zurnacı ve Kazancı Aşçı da simit ister
/// - Sv 3: 6 sandalyeli davetli (tam kadro) + Halay (2 hareketli kişi) + Gelinin Kız Kardeşi
/// - Sv 4: Damadın Yüksek Promilli Arkadaşları (nişangâh kayması)
/// - Sv 5: Gelin Çiçeği (+1 Can bonusu, 1 kez)
/// - Sv 6: Halay 3 kişi + Damadın Amcası Alnına Para Yapıştırdı (aşağı kaydır)
/// - Sv 7: Pistten Alınmayan Çocuklar (simidi havada kapar!) + Gelin Çiçeği 1-2 kez
/// - Sv 8–10: Halay 3→4 kişi, hızlanan tempo ve tüm düğün engelleri!
class DugunLevelDefinition {
  const DugunLevelDefinition({
    required this.levelNumber,
    required this.name,
    required this.subtitle,
    required this.shiftDurationSeconds,
    required this.chairGuestCount,
    required this.allowOrchestraAndCookRequests,
    required this.halayCount,
    required this.halaySpeed,
    required this.hasBrideSister,
    required this.hasTipsyFriends,
    required this.hasUncleMoney,
    required this.hasRunawayKids,
    required this.hasBouquetBonus,
    required this.maxBouquets,
    required this.maxConcurrentTargets,
    required this.initialTargets,
    required this.spawnIntervalSeconds,
    required this.patienceSeconds,
    required this.threeStarScore,
    required this.twoStarScore,
    this.sisterIntervalSeconds = 15.0,
    this.tipsyIntervalSeconds = 15.0,
    this.moneyIntervalSeconds = 15.0,
    this.runawayKidsIntervalSeconds = 14.5,
  });

  final int levelNumber;
  final String name;
  final String subtitle;
  final double shiftDurationSeconds;
  final int chairGuestCount;
  final bool allowOrchestraAndCookRequests;
  final int halayCount;
  final double halaySpeed;
  final bool hasBrideSister;
  final bool hasTipsyFriends;
  final bool hasUncleMoney;
  final bool hasRunawayKids;
  final bool hasBouquetBonus;
  final int maxBouquets;
  final int maxConcurrentTargets;
  final int initialTargets;
  final double spawnIntervalSeconds;
  final double patienceSeconds;
  final int threeStarScore;
  final int twoStarScore;
  final double sisterIntervalSeconds;
  final double tipsyIntervalSeconds;
  final double moneyIntervalSeconds;
  final double runawayKidsIntervalSeconds;
}

class DugunLevelCatalog {
  DugunLevelCatalog._();

  static const List<DugunLevelDefinition> levels = [
    // SEVİYE 1 — Gelin & Damat + 2 sandalyeli davetli
    DugunLevelDefinition(
      levelNumber: 1,
      name: 'Düğün Avlusu Açıldı',
      subtitle: 'Gelin, damat ve ilk davetliler sıcak simit bekliyor!',
      shiftDurationSeconds: 42,
      chairGuestCount: 2,
      allowOrchestraAndCookRequests: false,
      halayCount: 0,
      halaySpeed: 0.0,
      hasBrideSister: false,
      hasTipsyFriends: false,
      hasUncleMoney: false,
      hasRunawayKids: false,
      hasBouquetBonus: false,
      maxBouquets: 0,
      maxConcurrentTargets: 3,
      initialTargets: 2,
      spawnIntervalSeconds: 2.3,
      patienceSeconds: 13.5,
      threeStarScore: 860,
      twoStarScore: 540,
    ),
    // SEVİYE 2 — 4 sandalyeli davetli + Davulcu, Zurnacı & Aşçı da simit ister
    DugunLevelDefinition(
      levelNumber: 2,
      name: 'Davul Zurna Başladı',
      subtitle:
          'Sandalyeler doluyor; davulcu, zurnacı ve aşçı da simit istiyor!',
      shiftDurationSeconds: 45,
      chairGuestCount: 4,
      allowOrchestraAndCookRequests: true,
      halayCount: 0,
      halaySpeed: 0.0,
      hasBrideSister: false,
      hasTipsyFriends: false,
      hasUncleMoney: false,
      hasRunawayKids: false,
      hasBouquetBonus: false,
      maxBouquets: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 2.1,
      patienceSeconds: 12.6,
      threeStarScore: 1120,
      twoStarScore: 720,
    ),
    // SEVİYE 3 — 6 sandalyeli davetli (tam kadro) + Halay (2 kişi) + Gelinin Kız Kardeşi
    DugunLevelDefinition(
      levelNumber: 3,
      name: 'Halay & Gelinin Kardeşi',
      subtitle: '6 sandalye doldu, halay başladı! Gelinin kız kardeşine sakın simit çarpma!',
      shiftDurationSeconds: 48,
      chairGuestCount: 6,
      allowOrchestraAndCookRequests: true,
      halayCount: 2,
      halaySpeed: 1.05,
      hasBrideSister: true,
      hasTipsyFriends: false,
      hasUncleMoney: false,
      hasRunawayKids: false,
      hasBouquetBonus: false,
      maxBouquets: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 2.0,
      patienceSeconds: 12.0,
      threeStarScore: 1340,
      twoStarScore: 860,
      sisterIntervalSeconds: 15.0,
    ),
    // SEVİYE 4 — Damadın Yüksek Promilli Arkadaşları açılır!
    DugunLevelDefinition(
      levelNumber: 4,
      name: 'Damadın Arkadaşları',
      subtitle: 'Yüksek promilli arkadaşlar çarparsa 3 sn nişangâhın kayar!',
      shiftDurationSeconds: 50,
      chairGuestCount: 6,
      allowOrchestraAndCookRequests: true,
      halayCount: 2,
      halaySpeed: 1.2,
      hasBrideSister: true,
      hasTipsyFriends: true,
      hasUncleMoney: false,
      hasRunawayKids: false,
      hasBouquetBonus: false,
      maxBouquets: 0,
      maxConcurrentTargets: 4,
      initialTargets: 3,
      spawnIntervalSeconds: 1.9,
      patienceSeconds: 11.6,
      threeStarScore: 1520,
      twoStarScore: 980,
      sisterIntervalSeconds: 15.5,
      tipsyIntervalSeconds: 14.5,
    ),
    // SEVİYE 5 — Gelin Çiçeği (+1 Can bonusu) açılır!
    DugunLevelDefinition(
      levelNumber: 5,
      name: 'Gelin Çiçeği Havada',
      subtitle:
          'Gelin çiçeğini fırlattığında simitle isabet ettirip +1 can kazan!',
      shiftDurationSeconds: 52,
      chairGuestCount: 6,
      allowOrchestraAndCookRequests: true,
      halayCount: 2,
      halaySpeed: 1.35,
      hasBrideSister: true,
      hasTipsyFriends: true,
      hasUncleMoney: false,
      hasRunawayKids: false,
      hasBouquetBonus: true,
      maxBouquets: 1,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.8,
      patienceSeconds: 11.2,
      threeStarScore: 1680,
      twoStarScore: 1080,
      sisterIntervalSeconds: 15.0,
      tipsyIntervalSeconds: 14.0,
    ),
    // SEVİYE 6 — Halay 3 kişi + Damadın Amcası Alnına Para Yapıştırdı!
    DugunLevelDefinition(
      levelNumber: 6,
      name: 'Alnına Para Yapıştırdı!',
      subtitle:
          'Halay büyüdü! Damadın amcası para yapıştırınca aşağı kaydırıp aç.',
      shiftDurationSeconds: 54,
      chairGuestCount: 6,
      allowOrchestraAndCookRequests: true,
      halayCount: 3,
      halaySpeed: 1.48,
      hasBrideSister: true,
      hasTipsyFriends: true,
      hasUncleMoney: true,
      hasRunawayKids: false,
      hasBouquetBonus: true,
      maxBouquets: 1,
      maxConcurrentTargets: 5,
      initialTargets: 3,
      spawnIntervalSeconds: 1.72,
      patienceSeconds: 10.8,
      threeStarScore: 1860,
      twoStarScore: 1200,
      sisterIntervalSeconds: 15.5,
      tipsyIntervalSeconds: 15.0,
      moneyIntervalSeconds: 14.0,
    ),
    // SEVİYE 7 — Pistten Alınmayan Çocuklar açılır! (Simidi havada kaparlar)
    DugunLevelDefinition(
      levelNumber: 7,
      name: 'Pistteki Afacanlar',
      subtitle: 'Pistten alınmayan çocuklar halayın yanında koşup simidi havada kapar!',
      shiftDurationSeconds: 56,
      chairGuestCount: 6,
      allowOrchestraAndCookRequests: true,
      halayCount: 3,
      halaySpeed: 1.62,
      hasBrideSister: true,
      hasTipsyFriends: true,
      hasUncleMoney: true,
      hasRunawayKids: true,
      hasBouquetBonus: true,
      maxBouquets: 2,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.65,
      patienceSeconds: 10.5,
      threeStarScore: 2040,
      twoStarScore: 1320,
      sisterIntervalSeconds: 15.5,
      tipsyIntervalSeconds: 15.0,
      moneyIntervalSeconds: 14.5,
      runawayKidsIntervalSeconds: 14.0,
    ),
    // SEVİYE 8 — Tüm engeller ritim hızlanır
    DugunLevelDefinition(
      levelNumber: 8,
      name: 'Takı & Çiftetelli',
      subtitle: 'Tempo yükseldi! 4 düğün engeli sırayla pistte seni sınayacak.',
      shiftDurationSeconds: 58,
      chairGuestCount: 6,
      allowOrchestraAndCookRequests: true,
      halayCount: 3,
      halaySpeed: 1.45,
      hasBrideSister: true,
      hasTipsyFriends: true,
      hasUncleMoney: true,
      hasRunawayKids: true,
      hasBouquetBonus: true,
      maxBouquets: 2,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.56,
      patienceSeconds: 12.0,
      threeStarScore: 2000,
      twoStarScore: 1300,
      sisterIntervalSeconds: 14.5,
      tipsyIntervalSeconds: 14.0,
      moneyIntervalSeconds: 13.5,
      runawayKidsIntervalSeconds: 13.0,
    ),
    // SEVİYE 9 — Halay 4 kişi (dev halay zinciri!)
    DugunLevelDefinition(
      levelNumber: 9,
      name: 'Dört Kişilik Dev Halay',
      subtitle:
          'Halay 4 kişiye çıktı! Hem pisti hem gelin-damat masasını kaçırma.',
      shiftDurationSeconds: 60,
      chairGuestCount: 6,
      allowOrchestraAndCookRequests: true,
      halayCount: 4,
      halaySpeed: 1.58,
      hasBrideSister: true,
      hasTipsyFriends: true,
      hasUncleMoney: true,
      hasRunawayKids: true,
      hasBouquetBonus: true,
      maxBouquets: 2,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.5,
      patienceSeconds: 11.6,
      threeStarScore: 2200,
      twoStarScore: 1400,
      sisterIntervalSeconds: 13.5,
      tipsyIntervalSeconds: 13.0,
      moneyIntervalSeconds: 12.8,
      runawayKidsIntervalSeconds: 12.5,
    ),
    // SEVİYE 10 — Büyük Köy Düğünü Finali
    DugunLevelDefinition(
      levelNumber: 10,
      name: 'Kına & Büyük Şölen',
      subtitle: 'Tüm köy ayakta! Hızlı halay ve tüm sürprizler arasında simit yetiştir!',
      shiftDurationSeconds: 62,
      chairGuestCount: 6,
      allowOrchestraAndCookRequests: true,
      halayCount: 4,
      halaySpeed: 1.70,
      hasBrideSister: true,
      hasTipsyFriends: true,
      hasUncleMoney: true,
      hasRunawayKids: true,
      hasBouquetBonus: true,
      maxBouquets: 2,
      maxConcurrentTargets: 5,
      initialTargets: 4,
      spawnIntervalSeconds: 1.44,
      patienceSeconds: 11.2,
      threeStarScore: 2350,
      twoStarScore: 1550,
      sisterIntervalSeconds: 12.8,
      tipsyIntervalSeconds: 12.4,
      moneyIntervalSeconds: 12.2,
      runawayKidsIntervalSeconds: 11.8,
    ),
  ];

  static DugunLevelDefinition byNumber(int levelNumber) {
    final idx = (levelNumber - 1).clamp(0, levels.length - 1);
    return levels[idx];
  }
}
