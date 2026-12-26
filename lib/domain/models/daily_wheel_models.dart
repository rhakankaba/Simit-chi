import 'package:flutter/material.dart';

/// 30 kolay-orta günlük görevin izlediği ölçüm türleri (tüm 10 mekânda geçerli).
enum DailyWheelQuestKind {
  serveSimits,
  completeLevels,
  winWithMinTwoStars,
  winWithThreeStars,
  winNoLifeLoss,
  collectStars,
  reachCombo,
  reachComboInLevels,
  singleLevelScore,
  totalScore,
  endlessScore,
}

/// 30 görevlik havuzun tek bir tanımı.
class DailyWheelQuestTemplate {
  const DailyWheelQuestTemplate({
    required this.id,
    required this.kind,
    required this.shortWheelLabel,
    required this.title,
    required this.description,
    required this.target,
    this.comboThreshold = 0,
  });

  final int id;
  final DailyWheelQuestKind kind;
  final String shortWheelLabel;
  final String title;
  final String description;
  final int target;
  final int comboThreshold;
}

/// 10 dilimli Hediye Çarkı'ndaki gerçek oynanış güçlendirmeleri.
enum DailyWheelGiftType {
  extraLife1,
  extraLife2,
  extraLife3,
  superLives5,
  obstacleShield,
  calmShift,
  magnetSimit,
  fastTray,
  mysteryCosmetic,
  goldenShift,
}

class DailyWheelGiftDefinition {
  const DailyWheelGiftDefinition({
    required this.type,
    required this.wheelLabel,
    required this.title,
    required this.description,
    required this.color,
    required this.durationLevels,
  });

  final DailyWheelGiftType type;
  final String wheelLabel;
  final String title;
  final String description;
  final Color color;
  final int durationLevels;
}

/// Günlük çarkın o günkü durumu.
enum DailyWheelPhase { notSpun, active, completedAwaitingGift, claimed }

/// Kalıcı saklanan aktif oynanış güçlendirmesi.
class ActiveWheelPerk {
  const ActiveWheelPerk({required this.type, required this.remainingLevels});

  final DailyWheelGiftType type;
  final int remainingLevels;

  bool get isActive => remainingLevels > 0;

  int get bonusStartingLives {
    if (!isActive) return 0;
    return switch (type) {
      DailyWheelGiftType.obstacleShield ||
      DailyWheelGiftType.extraLife1 ||
      DailyWheelGiftType.extraLife2 ||
      DailyWheelGiftType.extraLife3 => 1,
      DailyWheelGiftType.superLives5 || DailyWheelGiftType.goldenShift => 2,
      _ => 0,
    };
  }

  double get hitRadiusMultiplier {
    if (!isActive) return 1.0;
    return switch (type) {
      DailyWheelGiftType.magnetSimit || DailyWheelGiftType.goldenShift => 1.25,
      _ => 1.0,
    };
  }

  double get tempoEaseMultiplier {
    if (!isActive) return 1.0;
    return switch (type) {
      DailyWheelGiftType.calmShift || DailyWheelGiftType.goldenShift => 0.75,
      DailyWheelGiftType.obstacleShield => 0.90,
      _ => 1.0,
    };
  }

  double get trayRefillSpeedMultiplier {
    if (!isActive) return 1.0;
    return type == DailyWheelGiftType.fastTray ? 2.0 : 1.0;
  }

  bool get hasObstacleShield =>
      isActive && type == DailyWheelGiftType.obstacleShield;
}

/// O gün için kaydedilmiş günlük çark durumu.
class DailyWheelState {
  const DailyWheelState({
    required this.dateKey,
    required this.phase,
    required this.chapterSlug,
    required this.chapterName,
    required this.questId,
    required this.progress,
    required this.streakDays,
    this.completedQuestIds = const <int>{},
    this.claimedGift,
    this.activePerk,
    this.hasLegendBadge = false,
    this.vipAdFreeUntilMs = 0,
    this.grandRewardJustUnlocked = false,
  });

  final String dateKey;
  final DailyWheelPhase phase;
  final String chapterSlug;
  final String chapterName;
  final int questId;
  final int progress;
  final int streakDays;

  /// Bu 30 günlük döngüde tamamlanıp çarktan çıkarılan görev kimlikleri (`0..29`).
  final Set<int> completedQuestIds;
  final DailyWheelGiftType? claimedGift;
  final ActiveWheelPerk? activePerk;

  /// 30/30 serisini en az bir kez tamamlayanların kalıcı altın rozeti.
  final bool hasLegendBadge;

  /// 30/30 Büyük Ödülü: 3 gün geçiş reklamsız VIP bitiş zamanı (epoch ms).
  final int vipAdFreeUntilMs;

  /// 30/30 Büyük Ödülü az önce açıldıysa kutlama kutusunu tetikler.
  final bool grandRewardJustUnlocked;

  DailyWheelQuestTemplate get quest => DailyWheelCatalog.questById(questId);
  bool get isCompleted => progress >= quest.target;
  double get ratio =>
      quest.target > 0 ? (progress / quest.target).clamp(0.0, 1.0) : 1.0;

  bool isVipAdFreeAt([DateTime? now]) =>
      vipAdFreeUntilMs > (now ?? DateTime.now()).millisecondsSinceEpoch;

  bool get isVipAdFree => isVipAdFreeAt();

  int vipRemainingHoursAt([DateTime? now]) {
    final diffMs =
        vipAdFreeUntilMs - (now ?? DateTime.now()).millisecondsSinceEpoch;
    if (diffMs <= 0) return 0;
    return (diffMs / const Duration(hours: 1).inMilliseconds).ceil();
  }

  /// Çarkta hâlâ dönmeye devam eden tamamlanmamış görevler.
  List<DailyWheelQuestTemplate> get remainingQuests {
    final rem = DailyWheelCatalog.quests
        .where((q) => !completedQuestIds.contains(q.id))
        .toList();
    return rem.isEmpty ? DailyWheelCatalog.quests : rem;
  }
}

/// 30 kolay-orta görev ve 10 gerçek oynanış hediyesi kataloğu.
class DailyWheelCatalog {
  DailyWheelCatalog._();

  static const List<DailyWheelQuestTemplate> quests = [
    // 🥨 Simit Yetiştirme (8)
    DailyWheelQuestTemplate(
      id: 0,
      kind: DailyWheelQuestKind.serveSimits,
      shortWheelLabel: '15 Simit',
      title: 'Sabah Siftahı: 15 Simit',
      description: 'Toplam 15 sıcak simidi müşterilere yetiştir.',
      target: 15,
    ),
    DailyWheelQuestTemplate(
      id: 1,
      kind: DailyWheelQuestKind.serveSimits,
      shortWheelLabel: '18 Simit',
      title: 'Fırından Taze: 18 Simit',
      description: 'Toplam 18 müşteriyi sıcak simitle mutlu et.',
      target: 18,
    ),
    DailyWheelQuestTemplate(
      id: 2,
      kind: DailyWheelQuestKind.serveSimits,
      shortWheelLabel: '20 Simit',
      title: 'Çıtır Bereket: 20 Simit',
      description: 'Bugün toplam 20 sıcak simit servis et.',
      target: 20,
    ),
    DailyWheelQuestTemplate(
      id: 3,
      kind: DailyWheelQuestKind.serveSimits,
      shortWheelLabel: '22 Simit',
      title: 'Mahalle Turu: 22 Simit',
      description: 'Toplam 22 çıtır simit dağıt.',
      target: 22,
    ),
    DailyWheelQuestTemplate(
      id: 4,
      kind: DailyWheelQuestKind.serveSimits,
      shortWheelLabel: '25 Simit',
      title: 'Susam Şöleni: 25 Simit',
      description: 'Bugün toplam 25 sıcak simit yetiştir.',
      target: 25,
    ),
    DailyWheelQuestTemplate(
      id: 5,
      kind: DailyWheelQuestKind.serveSimits,
      shortWheelLabel: '28 Simit',
      title: 'Öğle Telaşı: 28 Simit',
      description: 'Toplam 28 simidi hedefe ulaştır.',
      target: 28,
    ),
    DailyWheelQuestTemplate(
      id: 6,
      kind: DailyWheelQuestKind.serveSimits,
      shortWheelLabel: '30 Simit',
      title: 'Usta Tepsisi: 30 Simit',
      description: 'Bugün toplam 30 simit dağıt.',
      target: 30,
    ),
    DailyWheelQuestTemplate(
      id: 7,
      kind: DailyWheelQuestKind.serveSimits,
      shortWheelLabel: '35 Simit',
      title: 'Gün Sonu Bereketi: 35 Simit',
      description: 'Toplam 35 sıcak simit yetiştir.',
      target: 35,
    ),
    // ⭐ Bölüm & Yıldız (8)
    DailyWheelQuestTemplate(
      id: 8,
      kind: DailyWheelQuestKind.completeLevels,
      shortWheelLabel: '1 Bölüm',
      title: 'Günün İlk Vardiyası',
      description: 'İstediğin herhangi bir kısımdan 1 bölüm tamamla.',
      target: 1,
    ),
    DailyWheelQuestTemplate(
      id: 9,
      kind: DailyWheelQuestKind.completeLevels,
      shortWheelLabel: '2 Bölüm',
      title: 'Çifte Mesai: 2 Bölüm',
      description: 'Bugün toplam 2 bölüm tamamla.',
      target: 2,
    ),
    DailyWheelQuestTemplate(
      id: 10,
      kind: DailyWheelQuestKind.completeLevels,
      shortWheelLabel: '3 Bölüm',
      title: 'Hızlı Tempo: 3 Bölüm',
      description: 'Bugün toplam 3 bölüm bitir.',
      target: 3,
    ),
    DailyWheelQuestTemplate(
      id: 11,
      kind: DailyWheelQuestKind.winWithMinTwoStars,
      shortWheelLabel: '2★ Bölüm',
      title: 'Temiz İş: 2 Yıldızlı Zafer',
      description: 'En az 2 yıldızla 1 bölüm geç.',
      target: 1,
    ),
    DailyWheelQuestTemplate(
      id: 12,
      kind: DailyWheelQuestKind.winWithMinTwoStars,
      shortWheelLabel: '2x 2★',
      title: 'İstikrarlı Usta',
      description: 'En az 2 yıldızla 2 bölüm geç.',
      target: 2,
    ),
    DailyWheelQuestTemplate(
      id: 13,
      kind: DailyWheelQuestKind.winWithThreeStars,
      shortWheelLabel: '3 Yıldız',
      title: 'Tam Ustalık: 3 Yıldız',
      description: 'Herhangi bir kısımda 3 yıldızla 1 bölüm bitir.',
      target: 1,
    ),
    DailyWheelQuestTemplate(
      id: 14,
      kind: DailyWheelQuestKind.winNoLifeLoss,
      shortWheelLabel: 'Can Kaybetme',
      title: 'Çiziksiz Vardiya',
      description: 'Hiç can kaybetmeden 1 bölüm tamamla.',
      target: 1,
    ),
    DailyWheelQuestTemplate(
      id: 15,
      kind: DailyWheelQuestKind.collectStars,
      shortWheelLabel: '4 Yıldız',
      title: 'Yıldız Avcısı: 4 Yıldız',
      description: 'Bugün toplam 4 yıldız kazan.',
      target: 4,
    ),
    // 🔥 Seri / Kombo (6)
    DailyWheelQuestTemplate(
      id: 16,
      kind: DailyWheelQuestKind.reachCombo,
      shortWheelLabel: '3x Seri',
      title: 'Isınma Serisi: 3x',
      description: 'Tek seferde 3x çıtır seri yap.',
      target: 3,
    ),
    DailyWheelQuestTemplate(
      id: 17,
      kind: DailyWheelQuestKind.reachCombo,
      shortWheelLabel: '4x Seri',
      title: 'Çıtır Ritim: 4x',
      description: 'Tek seferde 4x seri yakala.',
      target: 4,
    ),
    DailyWheelQuestTemplate(
      id: 18,
      kind: DailyWheelQuestKind.reachCombo,
      shortWheelLabel: '5x Seri',
      title: 'Keskin Göz: 5x Seri',
      description: 'Tek seferde 5x kombo serisi yap.',
      target: 5,
    ),
    DailyWheelQuestTemplate(
      id: 19,
      kind: DailyWheelQuestKind.reachCombo,
      shortWheelLabel: '6x Seri',
      title: 'Usta Nişancı: 6x Seri',
      description: 'Üst üste 6 isabetli atış (6x seri) yakala.',
      target: 6,
    ),
    DailyWheelQuestTemplate(
      id: 20,
      kind: DailyWheelQuestKind.reachComboInLevels,
      shortWheelLabel: '2x 3x Seri',
      title: 'Çifte Ritim',
      description: '2 farklı bölümde en az 3x seri yap.',
      target: 2,
      comboThreshold: 3,
    ),
    DailyWheelQuestTemplate(
      id: 21,
      kind: DailyWheelQuestKind.reachComboInLevels,
      shortWheelLabel: '2x 4x Seri',
      title: 'Seri Ustası',
      description: '2 farklı bölümde en az 4x seri yakala.',
      target: 2,
      comboThreshold: 4,
    ),
    // 🏆 Skor & Sonsuz Mod (8)
    DailyWheelQuestTemplate(
      id: 22,
      kind: DailyWheelQuestKind.singleLevelScore,
      shortWheelLabel: '700 Puan',
      title: 'İlk Hedef: 700 Puan',
      description: 'Tek bölümde 700 puanı geç.',
      target: 700,
    ),
    DailyWheelQuestTemplate(
      id: 23,
      kind: DailyWheelQuestKind.singleLevelScore,
      shortWheelLabel: '900 Puan',
      title: 'Güzel Skor: 900 Puan',
      description: 'Tek bölümde 900 puana ulaş.',
      target: 900,
    ),
    DailyWheelQuestTemplate(
      id: 24,
      kind: DailyWheelQuestKind.singleLevelScore,
      shortWheelLabel: '1.100 Puan',
      title: 'Binlik Baraj: 1.100 Puan',
      description: 'Tek bölümde 1.100 puanı aş.',
      target: 1100,
    ),
    DailyWheelQuestTemplate(
      id: 25,
      kind: DailyWheelQuestKind.singleLevelScore,
      shortWheelLabel: '1.300 Puan',
      title: 'Büyük Vardiya: 1.300 Puan',
      description: 'Tek bölümde 1.300 puana ulaş.',
      target: 1300,
    ),
    DailyWheelQuestTemplate(
      id: 26,
      kind: DailyWheelQuestKind.totalScore,
      shortWheelLabel: '1.500 Toplam',
      title: 'Günün Hasılatı: 1.500',
      description: 'Bugün toplam 1.500 puan topla.',
      target: 1500,
    ),
    DailyWheelQuestTemplate(
      id: 27,
      kind: DailyWheelQuestKind.totalScore,
      shortWheelLabel: '2.200 Toplam',
      title: 'Bereketli Gün: 2.200',
      description: 'Bugün toplam 2.200 puan topla.',
      target: 2200,
    ),
    DailyWheelQuestTemplate(
      id: 28,
      kind: DailyWheelQuestKind.totalScore,
      shortWheelLabel: '3.000 Toplam',
      title: 'Şampiyon Tepsi: 3.000',
      description: 'Bugün toplam 3.000 puan topla.',
      target: 3000,
    ),
    DailyWheelQuestTemplate(
      id: 29,
      kind: DailyWheelQuestKind.endlessScore,
      shortWheelLabel: 'Sonsuz 500',
      title: 'Sonsuz Keyif: 500 Puan',
      description: 'Sonsuz Mod\'da tek oyunda 500 puanı geç.',
      target: 500,
    ),
  ];

  static DailyWheelQuestTemplate questById(int id) {
    final safe = id.clamp(0, quests.length - 1);
    return quests[safe];
  }

  /// 10 dilimli Hediye Çarkı'nın gerçek oynanış ödülleri.
  static const List<DailyWheelGiftDefinition> gifts = [
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.obstacleShield,
      wheelLabel: 'Engel\nKalkanı',
      title: 'Engel Kalkanı (1 Bölüm)',
      description: '1 ekstra Kalkan Canı + %10 daha rahat tempo!',
      color: Color(0xFF10B981),
      durationLevels: 1,
    ),
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.extraLife1,
      wheelLabel: '+1 Can\n(1 Bölüm)',
      title: '+1 Başlangıç Canı (1 Bölüm)',
      description: 'Sonraki bölümde 3 yerine 4 Canla başla!',
      color: Color(0xFFF59E0B),
      durationLevels: 1,
    ),
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.calmShift,
      wheelLabel: 'Sakin\nVardiya',
      title: 'Sakin Vardiya (1 Bölüm)',
      description: 'Müşterilerin sabrı %25 daha yavaş azalır!',
      color: Color(0xFF0EA5E9),
      durationLevels: 1,
    ),
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.magnetSimit,
      wheelLabel: 'Mıknatıs\nSimit',
      title: 'Mıknatıslı Simit (2 Bölüm)',
      description: 'Simit isabet alanı %25 genişler!',
      color: Color(0xFFA855F7),
      durationLevels: 2,
    ),
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.extraLife2,
      wheelLabel: '+1 Can\n(2 Bölüm)',
      title: '+1 Başlangıç Canı (2 Bölüm)',
      description: 'Sonraki 2 bölümde 4 Canla başla!',
      color: Color(0xFFEA580C),
      durationLevels: 2,
    ),
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.goldenShift,
      wheelLabel: 'Altın\nVardiya!',
      title: 'Altın Vardiya (Büyük İkramiye!)',
      description: '5 Can + Sakin Vardiya + Mıknatıslı Simit bir arada!',
      color: Color(0xFFCA8A04),
      durationLevels: 1,
    ),
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.fastTray,
      wheelLabel: 'Hızlı\nTepsi',
      title: 'Hızlı Tepsi (2 Bölüm)',
      description: 'Tepsideki simitler 2 kat hızlı yenilenir!',
      color: Color(0xFF06B6D4),
      durationLevels: 2,
    ),
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.superLives5,
      wheelLabel: '5 Can!\n(Süper)',
      title: 'Süper Can (1 Bölüm)',
      description: 'Sonraki bölümde tam 5 Canla başla!',
      color: Color(0xFFE11D48),
      durationLevels: 1,
    ),
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.mysteryCosmetic,
      wheelLabel: 'Sürpriz\nKostüm',
      title: 'Sürpriz Kostüm / Tepsi',
      description: 'Kilitli bir kozmetik açılır (hepsi açıksa 5 Can!).',
      color: Color(0xFF6366F1),
      durationLevels: 1,
    ),
    DailyWheelGiftDefinition(
      type: DailyWheelGiftType.extraLife3,
      wheelLabel: '+1 Can\n(3 Bölüm)',
      title: '+1 Başlangıç Canı (3 Bölüm)',
      description: 'Sonraki 3 bölümde 4 Canla başla!',
      color: Color(0xFFD97706),
      durationLevels: 3,
    ),
  ];

  static DailyWheelGiftDefinition giftByType(DailyWheelGiftType type) {
    return gifts.firstWhere((g) => g.type == type, orElse: () => gifts.first);
  }
}
