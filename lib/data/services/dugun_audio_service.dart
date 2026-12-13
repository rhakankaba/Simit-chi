import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../dugun_voice_lines.dart';

/// Köy Düğünü ses efektleri, karakter replik seslendirmeleri ve davul-zurna ortam döngüsü arayüzü.
abstract class DugunAudioPlayer {
  bool get enabled;
  set enabled(bool value);

  void playThrow();
  void playHit();
  void playMiss();
  void playSisterHit();
  void playTipsyBump();
  void playMoneySlap();
  void playKidSnatch();
  void playBouquetCatch();

  /// Verilen Köy Düğünü konuşma repliğinin varyantlarından birini (aynı varyantı
  /// art arda seçmeden) seçip çalar; ses kapalıysa sessiz kalır.
  String? playVoiceLine(DugunVoiceLine line);

  /// Doğrudan belirli bir ses dosyasını (göreli `audio/...` yolu) konuşma kanalında çalar.
  void playVoiceAsset(String assetPath);

  void startAmbience();
  void stopAmbience();
  Future<void> dispose();
}

/// Köy Düğünü ses servisi (efekt, karakter seslendirmesi ve ortam sesi ayrı kanallarda).
/// Piknik ve Hamam ses servisleriyle birebir aynı `_playOn`, `_safeStop`, eksik dosya
/// toleransı, üst üste binmeyen konuşma kanalı ve `dispose` yaşam döngüsünü uygular.
class DugunAudioService implements DugunAudioPlayer {
  DugunAudioService({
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
  static const String missAsset = 'audio/hamam/simit_splash.mp3';
  static const String sisterHitAsset = 'audio/hamam/nalin_clack.mp3';
  static const String tipsyBumpAsset = 'audio/hamam/soap_slip.mp3';
  static const String moneySlapAsset = 'audio/hamam/pestemal_slap.mp3';
  static const String kidSnatchAsset = 'audio/sfx/glass_clink.mp3';
  static const String bouquetAsset = 'audio/sfx/plate_hit.mp3';
  static const String ambienceAsset = 'audio/dugun/dugun_ambience.mp3';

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
  String pickVariantAssetPath(DugunVoiceLine line) {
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
  void playMiss() => _playOn(_sfxPlayer, missAsset, 0.50);

  @override
  void playSisterHit() => _playOn(_sfxPlayer, sisterHitAsset, 0.84);

  @override
  void playTipsyBump() => _playOn(_sfxPlayer, tipsyBumpAsset, 0.80);

  @override
  void playMoneySlap() => _playOn(_sfxPlayer, moneySlapAsset, 0.82);

  @override
  void playKidSnatch() => _playOn(_sfxPlayer, kidSnatchAsset, 0.78);

  @override
  void playBouquetCatch() => _playOn(_sfxPlayer, bouquetAsset, 0.88);

  int _stopEpoch = 0;
  DateTime? _obstacleProtectedUntil;

  @override
  String? playVoiceLine(DugunVoiceLine line) {
    if (_disposed || !_enabled) return null;
    final now = DateTime.now();
    if (line.mood == DugunVoiceMood.event) {
      _obstacleProtectedUntil = now.add(const Duration(milliseconds: 1950));
    } else if (_obstacleProtectedUntil != null &&
        now.isBefore(_obstacleProtectedUntil!)) {
      return null;
    }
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

  @override
  void stopAmbience() {
    _ambienceRequested = false;
    _obstacleProtectedUntil = null;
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
      await _ambiencePlayer.setVolume(0.20);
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
