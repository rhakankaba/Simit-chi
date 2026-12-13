import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/mechanics/throw_mechanics.dart';
import '../../domain/models/seat_slot.dart';
import '../../domain/models/uncle_archetype.dart';

/// `assets/images/` altındaki yarı gerçekçi şeffaf PNG sprite'larını açılışta
/// belleğe önbellekleyen yönetici. Henüz eklenmemiş dosyalar sessizce atlanır ve
/// painter vektör yedeğine düşer.
class SpriteCache {
  SpriteCache._();

  static final SpriteCache instance = SpriteCache._();

  final Map<String, ui.Image> _images = {};
  bool _preloaded = false;

  /// Belirtilen anahtara ait önbellekteki görseli döndürür (yoksa `null`).
  ui.Image? get(String key) => _images[key];

  bool get isPreloaded => _preloaded;
  int get loadedCount => _images.length;

  /// Karakter için standart dosya anahtarı: ör. `characters/hayri_front_drinking`
  /// Not: `east` yönü `side` sprite'ının yatay aynalanmış halini kullanır.
  static String uncleKey({
    required String uncleId,
    required SeatSide side,
    required SeatStatus status,
    required bool urgent,
  }) {
    final view = switch (side) {
      SeatSide.north => 'front',
      SeatSide.south => 'back',
      SeatSide.west || SeatSide.east => 'side',
    };
    final mood = switch (status) {
      SeatStatus.happy => 'happy',
      SeatStatus.sad => 'sad',
      SeatStatus.drinking => urgent ? 'impatient' : 'drinking',
      SeatStatus.empty => 'drinking',
    };
    return 'characters/${uncleId}_${view}_$mood';
  }

  /// Simitçi çocuk oyun içi poz dosya anahtarı (`characters/simitci_{idle|charge|throw|happy|sad}`).
  static String simitciPoseKey(SimitciPose pose) {
    return switch (pose) {
      SimitciPose.idle => 'characters/simitci_idle',
      SimitciPose.charge => 'characters/simitci_charge',
      SimitciPose.throwPose => 'characters/simitci_throw',
      SimitciPose.happy => 'characters/simitci_happy',
      SimitciPose.sad => 'characters/simitci_sad',
    };
  }

  /// İstenen simitçi çocuk pozunu döndürür; `happy`/`sad` henüz diskte yoksa
  /// en yakın 2.5D arkadan pozu (`throw` / `idle` / `player`) yedek olarak verir.
  ui.Image? getSimitciPose(SimitciPose pose) {
    final exact = _images[simitciPoseKey(pose)];
    if (exact != null) return exact;
    switch (pose) {
      case SimitciPose.happy:
        return _images['characters/simitci_throw'] ??
            _images['characters/simitci_idle'] ??
            _images['characters/simitci_player'];
      case SimitciPose.sad:
      case SimitciPose.idle:
      case SimitciPose.charge:
      case SimitciPose.throwPose:
        return _images['characters/simitci_idle'] ??
            _images['characters/simitci_player'];
    }
  }

  /// Çaycı yürüme karesi anahtarı (`0..3`).
  static String cayciWalkKey(int frameIndex) =>
      'characters/cayci_walk_${frameIndex % 4}';

  /// Çay doluluk seviyesine göre ince belli bardak anahtarı.
  static String teaGlassKey({required double ratio, required bool empty}) {
    if (empty || ratio <= 0.05) return 'objects/tea_empty';
    if (ratio <= 0.55) return 'objects/tea_half';
    return 'objects/tea_full';
  }

  /// Masa koltuk düzenine göre masa görseli anahtarı.
  static String tableKey(TableInstance table) {
    if (table.maxSeats == 1) return 'objects/table_single';
    if (table.maxSeats == 2) {
      return table.width >= table.height
          ? 'objects/table_double_wide'
          : 'objects/table_double_tall';
    }
    return 'objects/table_quad';
  }

  /// Oyunun desteklediği tüm beklenen sprite anahtarları.
  static List<String> get allExpectedKeys {
    final keys = <String>[
      // Oyuncu (önden + 5 adet 2.5D arkadan oyun pozu), çaycı yürüme kareleri ve kedi
      'characters/simitci_player',
      'characters/simitci_idle',
      'characters/simitci_charge',
      'characters/simitci_throw',
      'characters/simitci_happy',
      'characters/simitci_sad',
      'characters/cayci_walk_0',
      'characters/cayci_walk_1',
      'characters/cayci_walk_2',
      'characters/cayci_walk_3',
      'objects/cat_table',
      // Masalar ve sandalyeler
      'objects/table_single',
      'objects/table_double_wide',
      'objects/table_double_tall',
      'objects/table_quad',
      'objects/chair_top',
      'objects/chair_side',
      // İnce belli çay bardakları, tabak, simitler ve kıraathane eşyaları
      'objects/tea_full',
      'objects/tea_half',
      'objects/tea_empty',
      'objects/plate_empty',
      'objects/simit_normal',
      'objects/simit_golden',
      'objects/tray_wood',
      'objects/tray_copper',
      'objects/tray_gold',
      'objects/tavla_dice',
      'objects/okey_tiles',
      'objects/newspaper_open',
      'objects/copper_semaver',
      'objects/ceiling_fan',
      'objects/winter_stove',
      // Mekân katmanları
      'env/floor_tile',
      'env/wall_lambri',
    ];

    const views = ['front', 'back', 'side'];
    const moods = ['drinking', 'impatient', 'happy', 'sad'];
    for (final uncle in [...UncleCatalog.all, UncleCatalog.muhtar]) {
      for (final view in views) {
        for (final mood in moods) {
          keys.add('characters/${uncle.id}_${view}_$mood');
        }
      }
    }
    return keys;
  }

  /// `assets/images/` altındaki mevcut tüm PNG dosyalarını açılışta GPU'ya yükler.
  /// Flutter `AssetManifest` ile yalnızca pakette gerçekten bulunan dosyaları
  /// ister; Web ve mobilde yüzlerce gereksiz 404 isteğini önler.
  Future<void> preloadAll() async {
    if (_preloaded) return;
    _preloaded = true;
    List<String> keysToLoad = allExpectedKeys;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final bundledAssets = manifest.listAssets().toSet();
      keysToLoad = allExpectedKeys
          .where((key) => bundledAssets.contains('assets/images/$key.png'))
          .toList(growable: false);
    } catch (_) {
      // AssetManifest bulunamayan izole test ortamlarında mevcut tam listeye düş.
    }
    await Future.wait(keysToLoad.map(_tryLoadKey));
  }

  Future<void> _tryLoadKey(String key) async {
    final assetPath = 'assets/images/$key.png';
    try {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      _images[key] = frame.image;
    } catch (_) {
      // Görsel henüz yerleştirilmemişse sessizce vektör yedeği kullanılır.
      if (kDebugMode) {
        // Sadece debug ortamında sessiz geç
      }
    }
  }

  void clearForTest() {
    for (final img in _images.values) {
      img.dispose();
    }
    _images.clear();
    _preloaded = false;
  }
}
