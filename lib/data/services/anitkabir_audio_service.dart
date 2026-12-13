import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Final: Anıtkabir ses oynatıcı soyutlaması (testlerde sahtelenebilir).
abstract class AnitkabirAudioPlayer {
  bool get enabled;
  set enabled(bool value);

  void playGentleThrow();
  void playHayriHitLine();
  void playHayriShareLine();
  void startAmbienceAndMusic();
  void stopAmbienceAndMusic();
  Future<void> dispose();
}

/// Final: Anıtkabir ses servisi.
/// - Hafif rüzgâr + bayrak dalgalanması (ayrı ortam kanalı)
/// - Sade, duygusal, özgün ve telifsiz piyano müziği (ayrı müzik kanalı)
/// - Hayri Amca'nın vakur seslendirmeleri (gerçek kişi taklidi yok)
class AnitkabirAudioService implements AnitkabirAudioPlayer {
  AnitkabirAudioService({
    this._enabled = true,
    AudioPlayer? sfxPlayer,
    AudioPlayer? voicePlayer,
    AudioPlayer? windPlayer,
    AudioPlayer? musicPlayer,
  }) : _sfxPlayer = sfxPlayer ?? AudioPlayer(),
       _voicePlayer = voicePlayer ?? AudioPlayer(),
       _windPlayer = windPlayer ?? AudioPlayer(),
       _musicPlayer = musicPlayer ?? AudioPlayer();

  static const String throwAsset = 'audio/sfx/throw.mp3';
  static const String windFlagAsset = 'audio/anitkabir/anitkabir_wind_flag.mp3';
  static const String musicAsset = 'audio/anitkabir/anitkabir_music.mp3';
  static const String hayriHitAsset = 'audio/anitkabir/anitkabir_hayri_hit.mp3';
  static const String hayriShareAsset =
      'audio/anitkabir/anitkabir_hayri_share.mp3';

  static const List<String> requiredAnitkabirAssetPaths = [
    'assets/$windFlagAsset',
    'assets/$musicAsset',
    'assets/$hayriHitAsset',
    'assets/$hayriShareAsset',
  ];

  final AudioPlayer _sfxPlayer;
  final AudioPlayer _voicePlayer;
  final AudioPlayer _windPlayer;
  final AudioPlayer _musicPlayer;
  final Map<String, bool> _availability = {};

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
      unawaited(_safeStop(_windPlayer));
      unawaited(_safeStop(_musicPlayer));
    } else if (_ambienceRequested) {
      startAmbienceAndMusic();
    }
  }

  @override
  void playGentleThrow() => _playOn(_sfxPlayer, throwAsset, 0.42);

  @override
  void playHayriHitLine() => _playOn(_voicePlayer, hayriHitAsset, 0.90);

  @override
  void playHayriShareLine() => _playOn(_voicePlayer, hayriShareAsset, 0.92);

  @override
  void startAmbienceAndMusic() {
    _ambienceRequested = true;
    if (!_enabled) return;
    unawaited(_startLoop(_windPlayer, windFlagAsset, 0.24));
    unawaited(_startLoop(_musicPlayer, musicAsset, 0.34));
  }

  int _stopEpoch = 0;

  @override
  void stopAmbienceAndMusic() {
    _ambienceRequested = false;
    _stopEpoch++;
    unawaited(_safeStop(_sfxPlayer));
    unawaited(_safeStop(_voicePlayer));
    unawaited(_safeStop(_windPlayer));
    unawaited(_safeStop(_musicPlayer));
  }

  void _playOn(AudioPlayer player, String assetPath, double volume) {
    if (!_enabled) return;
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

  Future<void> _startLoop(
    AudioPlayer player,
    String assetPath,
    double volume,
  ) async {
    if (_disposed || !_enabled || !_ambienceRequested) return;
    if (!await _hasAsset(assetPath)) return;
    if (_disposed || !_enabled || !_ambienceRequested) return;
    try {
      await player.setReleaseMode(ReleaseMode.loop);
      await player.setVolume(volume);
      if (_disposed || !_enabled || !_ambienceRequested) return;
      await player.play(AssetSource(assetPath));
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
    for (final p in [_sfxPlayer, _voicePlayer, _windPlayer, _musicPlayer]) {
      try {
        await p.dispose();
      } catch (_) {}
    }
  }
}
