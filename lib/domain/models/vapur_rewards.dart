import 'package:flutter/material.dart';

import 'vapur_models.dart';

/// Aşama 4: Martı Albümü özeti ve sık beslenen isimli dost martı bilgisi.
class SeagullAlbumProgress {
  const SeagullAlbumProgress({required this.fedCounts});

  /// Her martı türünden toplam kaç kez beslendiği.
  final Map<SeagullType, int> fedCounts;

  /// En az 1 kez beslenen türler koleksiyona eklenir.
  int countOf(SeagullType type) => fedCounts[type] ?? 0;

  bool isDiscovered(SeagullType type) => countOf(type) > 0;

  int get discoveredCount =>
      SeagullType.values.where((t) => isDiscovered(t)).length;

  int get totalFed =>
      fedCounts.values.fold<int>(0, (sum, count) => sum + count);

  /// En sık beslenen martı türü (eşitlikte ilk keşfedilen).
  SeagullType? get favoriteType {
    SeagullType? best;
    var bestCount = 0;
    for (final t in SeagullType.values) {
      final c = countOf(t);
      if (c > bestCount) {
        bestCount = c;
        best = t;
      }
    }
    return best;
  }

  /// Toplam en az 5 besleme yapılınca sık beslenen martı isimli dost olarak seni takip eder!
  static const int companionUnlockFedThreshold = 5;

  bool get hasNamedCompanion => totalFed >= companionUnlockFedThreshold;

  String? get companionName {
    if (!hasNamedCompanion) return null;
    switch (favoriteType) {
      case SeagullType.acemi:
        return 'Pamuk';
      case SeagullType.obur:
        return 'Tonton';
      case SeagullType.hizli:
        return 'Rüzgâr';
      case SeagullType.hirsiz:
        return 'Çapkın';
      case SeagullType.reis:
        return 'Kaptan Pırpır';
      case null:
        return 'Pamuk';
    }
  }
}

/// Oyun içinde oyuncuyu takip eden isimli dost martının anlık durumu.
class NamedCompanionState {
  NamedCompanionState({
    required this.name,
    required this.type,
    this.position = const Offset(306, 488),
    this.helpedThisLevel = false,
    this.actionTimer = 0.0,
    this.actionLabel = '',
  });

  final String name;
  final SeagullType type;
  Offset position;
  bool helpedThisLevel;
  double actionTimer;
  String actionLabel;
}

/// 3 yıldız alınan her bölümde açılan, çizimi sonradan değiştirilebilir İstanbul kartpostalı.
class VapurPostcardDefinition {
  const VapurPostcardDefinition({
    required this.levelNumber,
    required this.title,
    required this.locationNote,
    required this.assetPath,
    required this.skyTop,
    required this.skyBottom,
    required this.accentColor,
  });

  final int levelNumber;
  final String title;
  final String locationNote;

  /// Kullanıcı bu yola 900×600 PNG koyduğunda kod değiştirmeden kendi çizimi görünür.
  final String assetPath;
  final Color skyTop;
  final Color skyBottom;
  final Color accentColor;
}

class VapurPostcardCatalog {
  VapurPostcardCatalog._();

  static const List<VapurPostcardDefinition> all = [
    VapurPostcardDefinition(
      levelNumber: 1,
      title: 'Kadıköy İskelesi Sabahı',
      locationNote: 'Bölüm 1 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_01_kadikoy.png',
      skyTop: Color(0xFF0284C7),
      skyBottom: Color(0xFFBAE6FD),
      accentColor: Color(0xFFFACC15),
    ),
    VapurPostcardDefinition(
      levelNumber: 2,
      title: 'Vapur Düdüğü ve Moda',
      locationNote: 'Bölüm 2 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_02_duduk.png',
      skyTop: Color(0xFF0369A1),
      skyBottom: Color(0xFF7DD3FC),
      accentColor: Color(0xFFFDE047),
    ),
    VapurPostcardDefinition(
      levelNumber: 3,
      title: 'Haydarpaşa Mendireği',
      locationNote: 'Bölüm 3 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_03_mendirek.png',
      skyTop: Color(0xFF0E7490),
      skyBottom: Color(0xFFA5F3FC),
      accentColor: Color(0xFF38BDF8),
    ),
    VapurPostcardDefinition(
      levelNumber: 4,
      title: 'Haydarpaşa Garı Açıkları',
      locationNote: 'Bölüm 4 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_04_haydarpasa.png',
      skyTop: Color(0xFF1D4ED8),
      skyBottom: Color(0xFF93C5FD),
      accentColor: Color(0xFFFB923C),
    ),
    VapurPostcardDefinition(
      levelNumber: 5,
      title: 'Boğazda Çift Kanat',
      locationNote: 'Bölüm 5 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_05_cift_kanat.png',
      skyTop: Color(0xFF2563EB),
      skyBottom: Color(0xFFFBCFE8),
      accentColor: Color(0xFFFB7185),
    ),
    VapurPostcardDefinition(
      levelNumber: 6,
      title: 'Kız Kulesi Önünde Simit',
      locationNote: 'Bölüm 6 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_06_kiz_kulesi.png',
      skyTop: Color(0xFF0369A1),
      skyBottom: Color(0xFFFDE68A),
      accentColor: Color(0xFFF59E0B),
    ),
    VapurPostcardDefinition(
      levelNumber: 7,
      title: 'Boğaz Akıntısı ve Köprü',
      locationNote: 'Bölüm 7 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_07_bogaz_akintisi.png',
      skyTop: Color(0xFF1E40AF),
      skyBottom: Color(0xFF67E8F9),
      accentColor: Color(0xFF22D3EE),
    ),
    VapurPostcardDefinition(
      levelNumber: 8,
      title: 'Poyrazda Martı Sürüsü',
      locationNote: 'Bölüm 8 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_08_poyraz.png',
      skyTop: Color(0xFF334155),
      skyBottom: Color(0xFF94A3B8),
      accentColor: Color(0xFF38BDF8),
    ),
    VapurPostcardDefinition(
      levelNumber: 9,
      title: 'Dolmabahçe Gün Batımı',
      locationNote: 'Bölüm 9 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_09_dolmabahce.png',
      skyTop: Color(0xFF1E3A8A),
      skyBottom: Color(0xFFEA580C),
      accentColor: Color(0xFFFDE047),
    ),
    VapurPostcardDefinition(
      levelNumber: 10,
      title: 'Beşiktaş İskelesine Yanaşma',
      locationNote: 'Bölüm 10 — 3★ ile açılır',
      assetPath: 'assets/images/postcards/postcard_10_besiktas.png',
      skyTop: Color(0xFF312E81),
      skyBottom: Color(0xFFF97316),
      accentColor: Color(0xFFFACC15),
    ),
  ];

  static VapurPostcardDefinition? byLevel(int levelNumber) {
    for (final p in all) {
      if (p.levelNumber == levelNumber) return p;
    }
    return null;
  }
}
