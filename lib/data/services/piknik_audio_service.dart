import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../piknik_voice_lines.dart';

/// Göl Kenarı Pikniği ses efektleri, karakter replik seslendirmeleri ve göl ortam sesi arayüzü.
abstract class PiknikAudioPlayer {
  bool get enabled;
  set enabled(bool value);

  void playThrow();
  void playHit();
  void playMiss();
  void playSmokeWhoosh();
  void playBallBonk();
  void playKiteSlap();
  void playWatermelonSplash();

  /// Verilen piknik konuşma repliğinin varyantlarından birini (aynı varyantı
  /// art arda seçmeden) seçip çalar; ses kapalıysa sessiz kalır.
  String? playVoiceLine(PiknikVoiceLine line);

  /// Doğrudan belirli bir ses dosyasını (göreli `audio/...` yolu) konuşma kanalında çalar.
  void playVoiceAsset(String assetPath);

  void startAmbience();
  void stopAmbience();
  Future<void> dispose();
}

/// Göl Kenarı Pikniği ses servisi (efekt, karakter seslendirmesi ve göl ortamı ayrı kanallarda).
/// Hamam ses servisiyle birebir aynı `_playOn`, `_safeStop`, eksik dosya toleransı,
/// üst üste binmeyen konuşma kanalı ve `dispose` yaşam döngüsünü uygular.
class PiknikAudioService implements PiknikAudioPlayer {
  PiknikAudioService({
    this._enabled = true,
    AudioPlayer? sfxPlayer,
    AudioPlayer? voicePlayer,
    AudioPlayer? ambiencePlayer,
    Random? random,
  }) : _sfxPlayer = sfxPlayer ?? AudioPlayer(),
       _voicePlayer = voicePlayer ?? AudioPlayer(),
       _ambiencePlayer = ambiencePlayer ?? AudioPlayer(),
       _rng = random ?? Random();

  static const String throwAsset = 'audio/sfx/throw.mp3';
  static const String hitAsset = 'audio/sfx/plate_hit.mp3';
  static const String smokeAsset = 'audio/pazar/pazar_wind.mp3';
  static const String ballBonkAsset = 'audio/hamam/soap_slip.mp3';
  static const String kiteSlapAsset = 'audio/hamam/pestemal_slap.mp3';
  static const String watermelonSplashAsset = 'audio/hamam/simit_splash.mp3';
  static const String ambienceAsset = 'audio/piknik/piknik_ambience.mp3';

  final AudioPlayer _sfxPlayer;
  final AudioPlayer _voicePlayer;
  final AudioPlayer _ambiencePlayer;
  final Random _rng;
  final Map<String, bool> _availability = {};
  final Map<String, int> _lastVariantByLine = {};

  bool _enabled;
  bool _ambienceRequested = false;
  bool _disposed = false;

  @override
  bool get enabled => _enabled;

  @override
  set enabled(bool value) {
    _enabled = value;
    if (!value) {
      unawaited(_safeStop(_sfxPlayer));
      unawaited(_safeStop(_voicePlayer));
      unawaited(_safeStop(_ambiencePlayer));
    } else if (_ambienceRequested) {
      startAmbience();
    }
  }

  /// Verilen replik için rastgele varyant (`_a`/`_b`/`_c`) seçer; aynı repliğin
  /// aynı varyantını art arda seçmez.
  String pickVariantAssetPath(PiknikVoiceLine line) {
    final paths = line.assetPaths;
    if (paths.length <= 1) return paths.first;
    final key = '${line.role.slug}_${line.mood.slug}_${line.number}';
    final lastIdx = _lastVariantByLine[key];
    var idx = _rng.nextInt(paths.length);
    if (lastIdx != null && idx == lastIdx) {
      idx = (idx + 1) % paths.length;
    }
    _lastVariantByLine[key] = idx;
    return paths[idx];
  }

  @override
  void playThrow() => _playOn(_sfxPlayer, throwAsset, 0.72);

  @override
  void playHit() => _playOn(_sfxPlayer, hitAsset, 0.70);

  @override
  void playMiss() => _playOn(_sfxPlayer, watermelonSplashAsset, 0.50);

  @override
  void playSmokeWhoosh() => _playOn(_sfxPlayer, smokeAsset, 0.78);

  @override
  void playBallBonk() => _playOn(_sfxPlayer, ballBonkAsset, 0.85);

  @override
  void playKiteSlap() => _playOn(_sfxPlayer, kiteSlapAsset, 0.86);

  @override
  void playWatermelonSplash() =>
      _playOn(_sfxPlayer, watermelonSplashAsset, 0.85);

  @override
  String? playVoiceLine(PiknikVoiceLine line) {
    if (_disposed || !_enabled) return null;
    final chosen = pickVariantAssetPath(line);
    _playOn(_voicePlayer, chosen, 0.94);
    return chosen;
  }

  @override
  void playVoiceAsset(String assetPath) =>
      _playOn(_voicePlayer, assetPath, 0.94);

  @override
  void startAmbience() {
    _ambienceRequested = true;
    if (_disposed || !_enabled) return;
    unawaited(_startAmbienceLoop());
  }

  int _stopEpoch = 0;

  @override
  void stopAmbience() {
    _ambienceRequested = false;
    _stopEpoch++;
    unawaited(_safeStop(_sfxPlayer));
    unawaited(_safeStop(_voicePlayer));
    unawaited(_safeStop(_ambiencePlayer));
  }

  void _playOn(AudioPlayer player, String assetPath, double volume) {
    if (_disposed || !_enabled) return;
    unawaited(_playAsset(player, assetPath, volume));
  }

  Future<bool> _hasAsset(String assetPath) async {
    final cached = _availability[assetPath];
    if (cached != null) return cached;
    try {
      await rootBundle.load('assets/$assetPath');
      _availability[assetPath] = true;
      return true;
    } catch (_) {
      _availability[assetPath] = false;
      return false;
    }
  }

  Future<void> _playAsset(
    AudioPlayer player,
    String assetPath,
    double volume,
  ) async {
    if (_disposed || !_enabled) return;
    final epoch = _stopEpoch;
    if (!await _hasAsset(assetPath)) return;
    if (_disposed || !_enabled || epoch != _stopEpoch) return;
    try {
      await player.setVolume(volume);
      await player.stop();
      if (_disposed || !_enabled || epoch != _stopEpoch) return;
      await player.play(AssetSource(assetPath));
    } catch (_) {}
  }

  Future<void> _startAmbienceLoop() async {
    if (_disposed || !_enabled || !_ambienceRequested) return;
    if (!await _hasAsset(ambienceAsset)) return;
    if (_disposed || !_enabled || !_ambienceRequested) return;
    try {
      await _ambiencePlayer.setReleaseMode(ReleaseMode.loop);
      await _ambiencePlayer.setVolume(0.24);
      if (_disposed || !_enabled || !_ambienceRequested) return;
      await _ambiencePlayer.play(AssetSource(ambienceAsset));
    } catch (_) {}
  }

  Future<void> _safeStop(AudioPlayer player) async {
    try {
      await player.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    _ambienceRequested = false;
    for (final p in [_sfxPlayer, _voicePlayer, _ambiencePlayer]) {
      try {
        await p.dispose();
      } catch (_) {}
    }
  }
}
