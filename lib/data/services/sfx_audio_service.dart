import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Efekt ve kıraathane ambiyansı için repliklerden bağımsız ses arayüzü.
abstract class GameSfxPlayer {
  bool get enabled;
  set enabled(bool value);

  void playThrow();
  void playPlateHit();
  void playGlassClink();
  void startAmbience();
  void stopAmbience();
  Future<void> dispose();
}

/// Fırlatma, tabağa düşme, bardak şıngırtısı ve kıraathane uğultusunu
/// repliklerden ayrı AudioPlayer örnekleriyle çalan ses servisi.
class SfxAudioService implements GameSfxPlayer {
  SfxAudioService({
    this._enabled = true,
    AudioPlayer? sfxPlayer,
    AudioPlayer? ambiencePlayer,
  }) : _sfxPlayer = sfxPlayer ?? AudioPlayer(),
       _ambiencePlayer = ambiencePlayer ?? AudioPlayer();

  /// Kullanıcının `assets/` altına ekleyebileceği beklenen efekt & ambiyans yolları.
  static const String throwAsset = 'audio/sfx/throw.mp3';
  static const String plateHitAsset = 'audio/sfx/plate_hit.mp3';
  static const String glassClinkAsset = 'audio/sfx/glass_clink.mp3';
  static const String ambienceAsset = 'audio/ambience/kiraathane_loop.mp3';

  static const List<String> requiredAssetPaths = [
    'assets/$throwAsset',
    'assets/$plateHitAsset',
    'assets/$glassClinkAsset',
    'assets/$ambienceAsset',
  ];

  final AudioPlayer _sfxPlayer;
  final AudioPlayer _ambiencePlayer;
  final Map<String, bool> _assetAvailability = {};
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
      unawaited(_safeStop(_ambiencePlayer));
    } else if (_ambienceRequested) {
      startAmbience();
    }
  }

  @override
  void playThrow() {
    if (!_enabled) return;
    unawaited(_playOneShot(throwAsset, volume: 0.7));
  }

  @override
  void playPlateHit() {
    if (!_enabled) return;
    unawaited(_playOneShot(plateHitAsset, volume: 0.8));
  }

  @override
  void playGlassClink() {
    if (!_enabled) return;
    unawaited(_playOneShot(glassClinkAsset, volume: 0.65));
  }

  @override
  void startAmbience() {
    _ambienceRequested = true;
    if (!_enabled) return;
    unawaited(_startAmbienceLoop());
  }

  int _stopEpoch = 0;

  @override
  void stopAmbience() {
    _ambienceRequested = false;
    _stopEpoch++;
    unawaited(_safeStop(_sfxPlayer));
    unawaited(_safeStop(_ambiencePlayer));
  }

  Future<bool> _hasAsset(String assetPath) async {
    final cached = _assetAvailability[assetPath];
    if (cached != null) return cached;
    try {
      await rootBundle.load('assets/$assetPath');
      _assetAvailability[assetPath] = true;
      return true;
    } catch (_) {
      _assetAvailability[assetPath] = false;
      return false;
    }
  }

  Future<void> _playOneShot(String assetPath, {required double volume}) async {
    if (_disposed || !_enabled) return;
    final epoch = _stopEpoch;
    if (!await _hasAsset(assetPath)) return;
    if (_disposed || !_enabled || epoch != _stopEpoch) return;
    try {
      await _sfxPlayer.setVolume(volume);
      await _sfxPlayer.stop();
      if (_disposed || !_enabled || epoch != _stopEpoch) return;
      await _sfxPlayer.play(AssetSource(assetPath));
    } catch (_) {}
  }

  Future<void> _startAmbienceLoop() async {
    if (_disposed || !_enabled || !_ambienceRequested) return;
    if (!await _hasAsset(ambienceAsset)) return;
    if (_disposed || !_enabled || !_ambienceRequested) return;
    try {
      await _ambiencePlayer.setReleaseMode(ReleaseMode.loop);
      await _ambiencePlayer.setVolume(0.22);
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
    try {
      await _sfxPlayer.dispose();
    } catch (_) {}
    try {
      await _ambiencePlayer.dispose();
    } catch (_) {}
  }
}
