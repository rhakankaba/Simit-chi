import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

/// Simit-chi ana menü ve bölüm seçim ekranları için arkaplan müziği servisi.
///
/// Kurallar:
/// - Yalnızca menülerde (Ana Menü & Bölüm Seçimi) döngüsel çalar.
/// - Oyuncu herhangi bir oynanabilir bölüme girdiği anda (`enterGameplay`)
///   müzik anında durur ve oyunun kendi sesi başlar.
/// - Bölüm değiştirmelerinde (`pushReplacement`) referans sayacı sayesinde
///   arada müzik sızmaz.
/// - Menüdeki sessize alma butonuyla (`setEnabled(false)`) anında kesilir.
class MenuMusicService {
  MenuMusicService._();

  static final MenuMusicService instance = MenuMusicService._();

  static const String assetPath = 'audio/music/menu_theme.mp3';
  static const double defaultVolume = 0.42;

  AudioPlayer? _player;
  bool _enabled = true;
  bool _backgrounded = false;
  int _activeGameScreens = 0;
  bool _isPlaying = false;
  bool _starting = false;
  bool _skipPlatformPlayback = false;

  bool get _isTestBinding {
    if (_skipPlatformPlayback) return true;
    try {
      return WidgetsBinding.instance.runtimeType.toString().contains('Test');
    } catch (_) {
      return false;
    }
  }

  bool get isEnabled => _enabled;
  bool get isInGameplay => _activeGameScreens > 0;
  bool get isBackgrounded => _backgrounded;
  bool get shouldPlay => _enabled && !isInGameplay && !_backgrounded;
  bool get isPlaying => _isPlaying;

  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    if (!shouldPlay) {
      await _stopInternal();
    } else {
      await ensurePlaying();
    }
  }

  /// Herhangi bir oynanabilir bölüm ekranı açıldığında çağrılır:
  /// menü müziğini anında keser.
  Future<void> enterGameplay() async {
    _activeGameScreens++;
    await _stopInternal();
  }

  /// Oynanabilir bölüm ekranı kapandığında çağrılır:
  /// başka açık oyun ekranı kalmadıysa menü müziğini yeniden başlatır.
  Future<void> exitGameplay() async {
    if (_activeGameScreens > 0) {
      _activeGameScreens--;
    }
    if (shouldPlay) {
      await ensurePlaying();
    }
  }

  Future<void> onAppBackgrounded() async {
    _backgrounded = true;
    await _pauseInternal();
  }

  Future<void> onAppResumed() async {
    _backgrounded = false;
    if (shouldPlay) {
      await ensurePlaying();
    }
  }

  /// Menü müziğinin çalması gerekiyorsa (ve henüz başlamadıysa) başlatır.
  /// Web tarayıcılarında ilk dokunuşta güvenle tekrar tetiklenebilir.
  Future<void> ensurePlaying() async {
    if (!shouldPlay || _isPlaying || _starting) return;
    if (_isTestBinding) {
      _isPlaying = true;
      return;
    }
    _starting = true;
    try {
      final player = _player ??= AudioPlayer(playerId: 'simit_chi_menu_music');
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(defaultVolume);
      await player.play(AssetSource(assetPath));
      // Oynatma asenkron beklerken kullanıcı bölüme girmiş veya sessize almış olabilir.
      if (!shouldPlay) {
        await player.stop();
        _isPlaying = false;
      } else {
        _isPlaying = true;
      }
    } catch (_) {
      _isPlaying = false;
    } finally {
      _starting = false;
    }
  }

  Future<void> _stopInternal() async {
    _isPlaying = false;
    if (_isTestBinding) return;
    try {
      await _player?.stop();
    } catch (_) {}
  }

  Future<void> _pauseInternal() async {
    if (!_isPlaying) return;
    _isPlaying = false;
    if (_isTestBinding) return;
    try {
      await _player?.pause();
    } catch (_) {}
  }

  /// Yalnızca birim testlerinde temiz başlangıç durumu için.
  void resetStateForTest({bool skipPlatformPlayback = true}) {
    _enabled = true;
    _backgrounded = false;
    _activeGameScreens = 0;
    _isPlaying = false;
    _starting = false;
    _skipPlatformPlayback = skipPlatformPlayback;
  }
}
