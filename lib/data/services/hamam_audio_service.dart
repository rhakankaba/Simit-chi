import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Türk Hamamı ses efektleri, akan su ortamı ve yankılı sesli replikler için soyut oynatıcı.
abstract class HamamAudioPlayer {
  bool get enabled;
  set enabled(bool value);

  void playThrow();
  void playTasSplash();
  void playNalinClack();
  void playSoapSlip();
  void playPestemalSlap();
  void playSimitSplash();
  void playTellakDestuur();
  void playAgasiBereket();
  void playBatherThanks([String? assetPath]);
  void playBatherMiss([String? assetPath]);
  void startWaterAmbience();
  void stopWaterAmbience();
  Future<void> dispose();
}

/// Türk Hamamı ses servisi (efekt, yankılı seslendirme ve akan su ortamı ayrı kanallarda).
class HamamAudioService implements HamamAudioPlayer {
  HamamAudioService({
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
  static const String ambienceAsset = 'audio/hamam/hamam_water_ambience.mp3';
  static const String tasSplashAsset = 'audio/hamam/tas_splash.mp3';
  static const String nalinClackAsset = 'audio/hamam/nalin_clack.mp3';
  static const String soapSlipAsset = 'audio/hamam/soap_slip.mp3';
  static const String pestemalSlapAsset = 'audio/hamam/pestemal_slap.mp3';
  static const String simitSplashAsset = 'audio/hamam/simit_splash.mp3';
  static const String tellakDestuurAsset = 'audio/hamam/tellak_destuur.mp3';
  static const String agaBereketAsset = 'audio/hamam/aga_bereket.mp3';

  static const List<String> batherThanksAssets = [
    'audio/hamam/hamam_thanks_1.mp3',
    'audio/hamam/hamam_thanks_2.mp3',
    'audio/hamam/hamam_thanks_3.mp3',
    'audio/hamam/hamam_thanks_4.mp3',
    'audio/hamam/hamam_thanks_5.mp3',
    'audio/hamam/hamam_thanks_6.mp3',
    'audio/hamam/hamam_thanks_7.mp3',
    'audio/hamam/hamam_thanks_8.mp3',
    'audio/hamam/hamam_thanks_9.mp3',
    'audio/hamam/hamam_thanks_10.mp3',
    'audio/hamam/hamam_thanks_11.mp3',
  ];

  static const List<String> batherMissAssets = [
    'audio/hamam/hamam_miss_1.mp3',
    'audio/hamam/hamam_miss_2.mp3',
    'audio/hamam/hamam_miss_3.mp3',
    'audio/hamam/hamam_miss_4.mp3',
    'audio/hamam/hamam_miss_5.mp3',
    'audio/hamam/hamam_miss_6.mp3',
  ];

  static const List<String> requiredHamamAssetPaths = [
    'assets/$ambienceAsset',
    'assets/$tasSplashAsset',
    'assets/$nalinClackAsset',
    'assets/$soapSlipAsset',
    'assets/$pestemalSlapAsset',
    'assets/$simitSplashAsset',
    'assets/$tellakDestuurAsset',
    'assets/$agaBereketAsset',
    'assets/audio/hamam/hamam_thanks_1.mp3',
    'assets/audio/hamam/hamam_thanks_2.mp3',
    'assets/audio/hamam/hamam_thanks_3.mp3',
    'assets/audio/hamam/hamam_thanks_4.mp3',
    'assets/audio/hamam/hamam_thanks_5.mp3',
    'assets/audio/hamam/hamam_thanks_6.mp3',
    'assets/audio/hamam/hamam_thanks_7.mp3',
    'assets/audio/hamam/hamam_thanks_8.mp3',
    'assets/audio/hamam/hamam_thanks_9.mp3',
    'assets/audio/hamam/hamam_thanks_10.mp3',
    'assets/audio/hamam/hamam_thanks_11.mp3',
    'assets/audio/hamam/hamam_miss_1.mp3',
    'assets/audio/hamam/hamam_miss_2.mp3',
    'assets/audio/hamam/hamam_miss_3.mp3',
    'assets/audio/hamam/hamam_miss_4.mp3',
    'assets/audio/hamam/hamam_miss_5.mp3',
    'assets/audio/hamam/hamam_miss_6.mp3',
  ];

  final AudioPlayer _sfxPlayer;
  final AudioPlayer _voicePlayer;
  final AudioPlayer _ambiencePlayer;
  final Random _rng;
  final Map<String, bool> _availability = {};
  bool _enabled;
  bool _ambienceRequested = false;
  bool _disposed = false;
  int _lastThanksIdx = -1;
  int _lastMissIdx = -1;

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
      startWaterAmbience();
    }
  }

  @override
  void playThrow() => _playOn(_sfxPlayer, throwAsset, 0.72);

  @override
  void playTasSplash() => _playOn(_sfxPlayer, tasSplashAsset, 0.55);

  @override
  void playNalinClack() => _playOn(_sfxPlayer, nalinClackAsset, 0.65);

  @override
  void playSoapSlip() => _playOn(_sfxPlayer, soapSlipAsset, 0.85);

  @override
  void playPestemalSlap() => _playOn(_sfxPlayer, pestemalSlapAsset, 0.88);

  @override
  void playSimitSplash() => _playOn(_sfxPlayer, simitSplashAsset, 0.78);

  @override
  void playTellakDestuur() => _playOn(_voicePlayer, tellakDestuurAsset, 1.0);

  @override
  void playAgasiBereket() => _playOn(_voicePlayer, agaBereketAsset, 0.94);

  @override
  void playBatherThanks([String? assetPath]) {
    var chosen = assetPath;
    if (chosen == null) {
      var idx = _rng.nextInt(batherThanksAssets.length);
      if (batherThanksAssets.length > 1 && idx == _lastThanksIdx) {
        idx = (idx + 1) % batherThanksAssets.length;
      }
      _lastThanksIdx = idx;
      chosen = batherThanksAssets[idx];
    }
    _playOn(_voicePlayer, chosen, 0.90);
  }

  @override
  void playBatherMiss([String? assetPath]) {
    var chosen = assetPath;
    if (chosen == null) {
      var idx = _rng.nextInt(batherMissAssets.length);
      if (batherMissAssets.length > 1 && idx == _lastMissIdx) {
        idx = (idx + 1) % batherMissAssets.length;
      }
      _lastMissIdx = idx;
      chosen = batherMissAssets[idx];
    }
    _playOn(_voicePlayer, chosen, 0.90);
  }

  @override
  void startWaterAmbience() {
    _ambienceRequested = true;
    if (!_enabled) return;
    unawaited(_startAmbienceLoop());
  }

  int _stopEpoch = 0;

  @override
  void stopWaterAmbience() {
    _ambienceRequested = false;
    _stopEpoch++;
    unawaited(_safeStop(_sfxPlayer));
    unawaited(_safeStop(_voicePlayer));
    unawaited(_safeStop(_ambiencePlayer));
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
