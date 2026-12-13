import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';

/// Simit-chi küresel arkaplan müziği servisi.
///
/// - Kendi ayrı [AudioPlayer] kanalında döngüsel (loop) çalar; karakter
///   repliklerini (Mahalle Abisi, Yenge, Hayri Amca) veya efekt seslerini
///   asla kesmez.
/// - Mevcut Ses Aç/Kapat tercihine (`ProgressRepository.setSoundEnabled`),
///   uygulama arka plan yaşam döngüsüne ve Final: Anıtkabir susturmasına uyar.
class BackgroundMusicService {
  BackgroundMusicService._();

  static final BackgroundMusicService instance = BackgroundMusicService._();

  static const String themeAsset = 'audio/music/simit_chi_theme.mp3';
  static const double defaultVolume = 0.17;

  AudioPlayer? _player;
  bool _enabled = true;
  bool _suppressed = false;
  bool _backgrounded = false;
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
  bool get isSuppressed => _suppressed;
  bool get isBackgrounded => _backgrounded;
  bool get shouldPlay => _enabled && !_suppressed && !_backgrounded;
  bool get isPlaying => _isPlaying;

  Future<void> setEnabled(bool enabled) async {
    _enabled = enabled;
    if (!shouldPlay) {
      await _pauseInternal();
    } else {
      await ensurePlaying();
    }
  }

  /// Final: Anıtkabir gibi özel vakur sahnelerde müziği geçici olarak susturur.
  Future<void> setSuppressed(bool suppressed) async {
    _suppressed = suppressed;
    if (!shouldPlay) {
      await _pauseInternal();
    } else {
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

  /// Müziğin çalması gerekiyorsa (ve henüz başlamadıysa) başlatır.
  /// Web tarayıcılarında ilk kullanıcı dokunuşunda güvenle tekrar çağrılabilir.
  Future<void> ensurePlaying() async {
    if (!shouldPlay || _isPlaying || _starting) return;
    if (_isTestBinding) {
      _isPlaying = true;
      return;
    }
    _starting = true;
    try {
      final player = _player ??= AudioPlayer(playerId: 'simit_chi_bgm');
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(defaultVolume);
      await player.play(AssetSource(themeAsset));
      _isPlaying = true;
    } catch (_) {
      // Tarayıcı otomatik oynatma engeli veya ses aygıtı yokluğunda sessizce devam et.
      _isPlaying = false;
    } finally {
      _starting = false;
    }
  }

  Future<void> _pauseInternal() async {
    if (!_isPlaying) return;
    _isPlaying = false;
    if (_isTestBinding) return;
    try {
      await _player?.pause();
    } catch (_) {}
  }

  /// Yalnızca testlerde temiz başlangıç durumu için.
  void resetStateForTest({bool skipPlatformPlayback = true}) {
    _enabled = true;
    _suppressed = false;
    _backgrounded = false;
    _isPlaying = false;
    _starting = false;
    _skipPlatformPlayback = skipPlatformPlayback;
  }
}
