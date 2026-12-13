import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';

import '../asker_ugurlama_voice_lines.dart';
import 'mahalle_maci_audio_service.dart';

/// Asker Uğurlaması ses efektleri, kadın-erkek ayrımı gözetilmiş karakter
/// seslendirmeleri, yüksek öncelikli bölünmeyen Yenge konuşma kanalı ve otogar
/// ortam sesi arayüzü.
abstract class AskerUgurlamaAudioPlayer {
  bool get enabled;
  set enabled(bool value);

  /// Kına tepsisi taşıyan yenge şu anda konuşuyorsa `true`.
  /// Bu süre boyunca diğer replikler ve atış/çarpma olayları yengeyi ASLA bölmez!
  bool get isYengeSpeaking;

  void playThrow();
  void playHit();
  void playMiss();
  void playFlareWhoosh();
  void playTulleWhoosh();
  void playConvoyHorn();
  void playYengeHit();
  void playHarclikCatch();

  /// Normal karakter repliğini rastgele varyantla çalar; yenge konuşuyorsa
  /// yengeyi KESMEZ, repliği kuyruğa alıp yenge bitince çalar (`null` döner).
  String? playVoiceLine(AskerVoiceLine line);

  /// Kına tepsisi taşıyan yengenin "Su gibi git gel yengem." repliğini ayrı,
  /// en yüksek öncelikli kanalda başlatır (asla kesilmez!).
  String? playYengeVoiceLine(AskerVoiceLine line);

  void startAmbience();
  void stopAmbience();
  Future<void> dispose();
}

/// Asker Uğurlaması ses servisi (4 ayrı kanal: SFX, normal ses, öncelikli Yenge, ambiyans).
class AskerUgurlamaAudioService implements AskerUgurlamaAudioPlayer {
  AskerUgurlamaAudioService({
    this._enabled = true,
    MahalleAudioChannel? sfxChannel,
    MahalleAudioChannel? voiceChannel,
    MahalleAudioChannel? yengeVoiceChannel,
    MahalleAudioChannel? ambienceChannel,
    Random? random,
    this.assetExistsChecker,
    this.yengeFallbackDuration = const Duration(milliseconds: 3000),
  }) : _sfxChannel = sfxChannel ?? AudioPlayerMahalleChannel(),
       _voiceChannel = voiceChannel ?? AudioPlayerMahalleChannel(),
       _yengeVoiceChannel = yengeVoiceChannel ?? AudioPlayerMahalleChannel(),
       _ambienceChannel = ambienceChannel ?? AudioPlayerMahalleChannel(),
       _rng = random ?? Random() {
    _yengeCompleteSub = _yengeVoiceChannel.onComplete.listen((_) {
      _handleYengePlaybackCompleted(_yengePlaybackToken);
    });
  }

  static const String throwAsset = 'audio/sfx/throw.mp3';
  static const String hitAsset = 'audio/sfx/plate_hit.mp3';
  static const String missAsset = 'audio/hamam/simit_splash.mp3';
  static const String flareAsset =
      'audio/asker_ugurlama/asker_flare_whoosh.mp3';
  static const String tulleAsset = 'audio/hamam/pestemal_slap.mp3';
  static const String convoyHornAsset =
      'audio/asker_ugurlama/asker_convoy_horn.mp3';
  static const String yengeHitAsset = 'audio/hamam/nalin_clack.mp3';
  static const String harclikAsset = 'audio/sfx/glass_clink.mp3';
  static const String ambienceAsset = 'audio/asker_ugurlama/asker_ambience.mp3';

  final MahalleAudioChannel _sfxChannel;
  final MahalleAudioChannel _voiceChannel;
  final MahalleAudioChannel _yengeVoiceChannel;
  final MahalleAudioChannel _ambienceChannel;
  final Random _rng;
  final Future<bool> Function(String assetPath)? assetExistsChecker;
  final Duration yengeFallbackDuration;

  final Map<String, bool> _availability = {};
  final Map<String, int> _lastVariantByLine = {};

  StreamSubscription<void>? _yengeCompleteSub;
  Timer? _yengeFallbackTimer;
  int _yengePlaybackToken = 0;

  bool _enabled;
  bool _ambienceRequested = false;
  bool _disposed = false;
  bool _isYengeSpeaking = false;
  AskerVoiceLine? _queuedVoiceLine;

  @override
  bool get enabled => _enabled;

  @override
  bool get isYengeSpeaking => _isYengeSpeaking;

  AskerVoiceLine? get queuedVoiceLine => _queuedVoiceLine;

  @override
  set enabled(bool value) {
    _enabled = value;
    if (!value) {
      _stopYengeChannelInternal();
      unawaited(_safeStop(_sfxChannel));
      unawaited(_safeStop(_voiceChannel));
      unawaited(_safeStop(_ambienceChannel));
    } else if (_ambienceRequested) {
      startAmbience();
    }
  }

  /// Rastgele varyant seçer; aynı repliğin aynı varyantını art arda seçmez.
  String pickVariantAssetPath(AskerVoiceLine line) {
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
  void playThrow() => _playOn(_sfxChannel, throwAsset, 0.70);

  @override
  void playHit() => _playOn(_sfxChannel, hitAsset, 0.72);

  @override
  void playMiss() => _playOn(_sfxChannel, missAsset, 0.50);

  @override
  void playFlareWhoosh() => _playOn(_sfxChannel, flareAsset, 0.76);

  @override
  void playTulleWhoosh() => _playOn(_sfxChannel, tulleAsset, 0.82);

  @override
  void playConvoyHorn() => _playOn(_sfxChannel, convoyHornAsset, 0.84);

  @override
  void playYengeHit() {
    // Çarpma SFX'i ayrı kanalda çalınır; yengenin sesini ASLA kesmez/kısmaz!
    _playOn(_sfxChannel, yengeHitAsset, 0.80);
  }

  @override
  void playHarclikCatch() => _playOn(_sfxChannel, harclikAsset, 0.90);

  @override
  String? playVoiceLine(AskerVoiceLine line) {
    if (_disposed || !_enabled) return null;
    if (line.role == AskerVoiceRole.yenge) {
      return playYengeVoiceLine(line);
    }
    if (_isYengeSpeaking) {
      _queuedVoiceLine = line;
      return null;
    }
    final chosen = pickVariantAssetPath(line);
    _playOn(_voiceChannel, chosen, 0.94);
    return chosen;
  }

  @override
  String? playYengeVoiceLine(AskerVoiceLine line) {
    if (_disposed || !_enabled) return null;
    final chosen = pickVariantAssetPath(line);
    unawaited(_safeStop(_voiceChannel));
    _queuedVoiceLine = null;
    _yengeFallbackTimer?.cancel();

    final token = ++_yengePlaybackToken;
    _isYengeSpeaking = true;

    _yengeFallbackTimer = Timer(yengeFallbackDuration, () {
      _handleYengePlaybackCompleted(token);
    });

    unawaited(_playYengeAsset(chosen, token));
    return chosen;
  }

  void notifyYengePlaybackCompleted() {
    _handleYengePlaybackCompleted(_yengePlaybackToken);
  }

  void _handleYengePlaybackCompleted(int token) {
    if (_disposed || token != _yengePlaybackToken || !_isYengeSpeaking) return;
    _yengeFallbackTimer?.cancel();
    _yengeFallbackTimer = null;
    _isYengeSpeaking = false;

    final pending = _queuedVoiceLine;
    _queuedVoiceLine = null;
    if (pending != null && _enabled && !_disposed) {
      playVoiceLine(pending);
    }
  }

  void _stopYengeChannelInternal() {
    _yengePlaybackToken++;
    _yengeFallbackTimer?.cancel();
    _yengeFallbackTimer = null;
    _isYengeSpeaking = false;
    _queuedVoiceLine = null;
    unawaited(_safeStop(_yengeVoiceChannel));
  }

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
    _stopYengeChannelInternal();
    unawaited(_safeStop(_sfxChannel));
    unawaited(_safeStop(_voiceChannel));
    unawaited(_safeStop(_ambienceChannel));
  }

  void _playOn(MahalleAudioChannel channel, String assetPath, double volume) {
    if (_disposed || !_enabled) return;
    unawaited(_playAsset(channel, assetPath, volume));
  }

  Future<bool> _hasAsset(String assetPath) async {
    final customChecker = assetExistsChecker;
    if (customChecker != null) {
      return customChecker(assetPath);
    }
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
    MahalleAudioChannel channel,
    String assetPath,
    double volume,
  ) async {
    if (_disposed || !_enabled) return;
    final epoch = _stopEpoch;
    if (!await _hasAsset(assetPath)) return;
    if (_disposed || !_enabled || epoch != _stopEpoch) return;
    try {
      await channel.setVolume(volume);
      await channel.stop();
      if (_disposed || !_enabled || epoch != _stopEpoch) return;
      await channel.playAsset(assetPath);
    } catch (_) {}
  }

  Future<void> _playYengeAsset(String assetPath, int token) async {
    if (_disposed || !_enabled || token != _yengePlaybackToken) return;
    if (!await _hasAsset(assetPath)) {
      _handleYengePlaybackCompleted(token);
      return;
    }
    if (_disposed || !_enabled || token != _yengePlaybackToken) return;
    try {
      await _yengeVoiceChannel.setVolume(1.0);
      await _yengeVoiceChannel.stop();
      if (_disposed || !_enabled || token != _yengePlaybackToken) return;
      await _yengeVoiceChannel.playAsset(assetPath);
      final dur = await _yengeVoiceChannel.getDuration();
      if (dur != null &&
          dur > Duration.zero &&
          !_disposed &&
          token == _yengePlaybackToken &&
          _isYengeSpeaking) {
        _yengeFallbackTimer?.cancel();
        _yengeFallbackTimer = Timer(
          dur + const Duration(milliseconds: 350),
          () => _handleYengePlaybackCompleted(token),
        );
      }
    } catch (_) {
      _handleYengePlaybackCompleted(token);
    }
  }

  Future<void> _startAmbienceLoop() async {
    if (_disposed || !_enabled || !_ambienceRequested) return;
    if (!await _hasAsset(ambienceAsset)) return;
    if (_disposed || !_enabled || !_ambienceRequested) return;
    try {
      await _ambienceChannel.setLooping(true);
      await _ambienceChannel.setVolume(0.20);
      if (_disposed || !_enabled || !_ambienceRequested) return;
      await _ambienceChannel.playAsset(ambienceAsset);
    } catch (_) {}
  }

  Future<void> _safeStop(MahalleAudioChannel channel) async {
    try {
      await channel.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    _ambienceRequested = false;
    _isYengeSpeaking = false;
    _queuedVoiceLine = null;
    _yengeFallbackTimer?.cancel();
    _yengeFallbackTimer = null;
    await _yengeCompleteSub?.cancel();
    for (final c in [
      _sfxChannel,
      _voiceChannel,
      _yengeVoiceChannel,
      _ambienceChannel,
    ]) {
      try {
        await c.dispose();
      } catch (_) {}
    }
  }
}
