import 'dart:collection';
import 'dart:ui' as ui;

/// Sahne gecisleri (`pushReplacement`) sirasinda eski ve yeni seviyenin ayni
/// karede cizilirken birbirinin `ui.Picture` nesnesini erken `dispose()`
/// etmesini onleyen kucuk LRU onbellek (varsayilan kapasite: 3 sahne).
class SceneryPictureCache {
  SceneryPictureCache({this.maxEntries = 3});

  final int maxEntries;
  final LinkedHashMap<String, ui.Picture> _cache =
      LinkedHashMap<String, ui.Picture>();

  ui.Picture getOrBuild(String key, void Function(ui.Canvas canvas) record) {
    final existing = _cache.remove(key);
    if (existing != null) {
      _cache[key] = existing;
      return existing;
    }

    while (_cache.length >= maxEntries) {
      final oldestKey = _cache.keys.first;
      final oldestPic = _cache.remove(oldestKey);
      oldestPic?.dispose();
    }

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    record(canvas);
    final pic = recorder.endRecording();
    _cache[key] = pic;
    return pic;
  }
}
