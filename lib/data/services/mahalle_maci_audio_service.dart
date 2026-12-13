import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import '../mahalle_maci_voice_lines.dart';

/// Tek bir ses kanalı soyutlaması (gerçek çalışma zamanında `AudioPlayer`,
/// birim testlerinde kanal bazlı doğrulama için sahte kanal enjekte edilebilir).
abstract class MahalleAudioChannel {
  Stream<void> get onComplete;
  Future<void> setVolume(double volume);
  Future<void> setLooping(bool looping);
  Future<void> playAsset(String assetPath);
  Future<Duration?> getDuration();
  Future<void> stop();
  Future<void> dispose();
}

/// Gerçek `audioplayers` `AudioPlayer` tabanlı ses kanalı.
class AudioPlayerMahalleChannel implements MahalleAudioChannel {
  AudioPlayerMahalleChannel([AudioPlayer? player])
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> setLooping(bool looping) =>
      _player.setReleaseMode(looping ? ReleaseMode.loop : ReleaseMode.release);

  @override
  Future<void> playAsset(String assetPath) =>
      _player.play(AssetSource(assetPath));

  @override
  Future<Duration?> getDuration() => _player.getDuration();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}

/// Mahalle Maçı ses efektleri, karakter seslendirmeleri, yüksek öncelikli
/// Mahalle Abisi konuşma kanalı ve arsa ortam sesi arayüzü.
abstract class MahalleMaciAudioPlayer {
  bool get enabled;
  set enabled(bool value);

  /// Mahalle Abisi şu anda konuşuyorsa `true`.
  /// Bu süre boyunca normal karakter replikleri abiyi KESEMEZ!
  bool get isAbiSpeaking;

  void playThrow();
  void playHit();
  void playMiss();
  void playDustWhoosh();
  void playBallBonk();
  void playAbiHit();
  void playSalcaliEkmekCatch();
  void playMomCall();

  /// Normal karakter repliğini çalar; Mahalle Abisi konuşuyorsa abiyi KESMEZ,
  /// repliği kuyruğa alıp abi bittikten sonra çalar (`null` döner).
  String? playVoiceLine(MahalleMaciVoiceLine line);

  /// Mahalle Abisi repliğini ayrı, en yüksek öncelikli oynatıcıda başlatır.
  /// Atış/isabet/ıska/çarpma olayları bu oynatıcıyı ASLA durdurmaz veya kısmaz!
  String? playAbiVoiceLine(MahalleMaciVoiceLine line);

  void startAmbience();
  void stopAmbience();
  Future<void> dispose();
}

/// Mahalle Maçı ses servisi.
///
/// KRİTİK KURAL — MAHALLE ABİSİ ASLA BÖLÜNMEZ:
/// - Mahalle Abisi'nin sesi kendi ayrı `AudioPlayer` (`_abiVoiceChannel`) örneğinde çalınır.
/// - Abi konuşurken (`isAbiSpeaking == true`):
///   * Normal karakter replikleri (`oyuncu`, `kaleci`, `bakkal`, `teyze`) başlatılmaz;
///     kuyruğa alınır (`_queuedVoiceLine`) ve abi bitince çalınır.
///   * Atış, isabet, ıska ve hatta abiye simit çarpması (`playAbiHit`) SFX kanalında
///     üst üste binebilir ama `_abiVoiceChannel` kanalını ASLA durdurmaz veya kısmaz.
/// - Yalnızca duraklatma / arka plana alma / ekrandan çıkış (`stopAmbience()`),
///   sesin kapatılması (`enabled = false`) veya `dispose()` abi sesini keser.
class MahalleMaciAudioService implements MahalleMaciAudioPlayer {
  MahalleMaciAudioService({
    this._enabled = true,
    MahalleAudioChannel? sfxChannel,
    MahalleAudioChannel? voiceChannel,
    MahalleAudioChannel? abiVoiceChannel,
    MahalleAudioChannel? ambienceChannel,
    Random? random,
    this.assetExistsChecker,
    this.abiFallbackDuration = const Duration(milliseconds: 3400),
  }) : _sfxChannel = sfxChannel ?? AudioPlayerMahalleChannel(),
       _voiceChannel = voiceChannel ?? AudioPlayerMahalleChannel(),
       _abiVoiceChannel = abiVoiceChannel ?? AudioPlayerMahalleChannel(),
       _ambienceChannel = ambienceChannel ?? AudioPlayerMahalleChannel(),
       _rng = random ?? Random() {
    _abiCompleteSub = _abiVoiceChannel.onComplete.listen((_) {
      _handleAbiPlaybackCompleted(_abiPlaybackToken);
    });
  }

  static const String throwAsset = 'audio/sfx/throw.mp3';
  static const String hitAsset = 'audio/sfx/plate_hit.mp3';
  static const String missAsset = 'audio/hamam/simit_splash.mp3';
  static const String dustAsset = 'audio/mahalle_maci/mahalle_dust_gust.mp3';
  static const String ballBonkAsset =
      'audio/mahalle_maci/mahalle_ball_kick.mp3';
  static const String abiHitAsset = 'audio/hamam/nalin_clack.mp3';
  static const String salcaliAsset = 'audio/sfx/glass_clink.mp3';
  static const String momCallAsset = 'audio/pazar/pazar_wind.mp3';
  static const String ambienceAsset = 'audio/mahalle_maci/mahalle_ambience.mp3';

  final MahalleAudioChannel _sfxChannel;
  final MahalleAudioChannel _voiceChannel;
  final MahalleAudioChannel _abiVoiceChannel;
  final MahalleAudioChannel _ambienceChannel;
  final Random _rng;
  final Future<bool> Function(String assetPath)? assetExistsChecker;
  final Duration abiFallbackDuration;

  final Map<String, bool> _availability = {};
  final Map<String, int> _lastVariantByLine = {};

  StreamSubscription<void>? _abiCompleteSub;
  Timer? _abiFallbackTimer;
  int _abiPlaybackToken = 0;

  bool _enabled;
  bool _ambienceRequested = false;
  bool _disposed = false;
  bool _isAbiSpeaking = false;
  MahalleMaciVoiceLine? _queuedVoiceLine;

  @override
  bool get enabled => _enabled;

  @override
  bool get isAbiSpeaking => _isAbiSpeaking;

  /// Testler için kuyrukta bekleyen normal replik (abi konuşurken ertelenen).
  MahalleMaciVoiceLine? get queuedVoiceLine => _queuedVoiceLine;

  @override
  set enabled(bool value) {
    _enabled = value;
    if (!value) {
      _stopAbiChannelInternal();
      unawaited(_safeStop(_sfxChannel));
      unawaited(_safeStop(_voiceChannel));
      unawaited(_safeStop(_ambienceChannel));
    } else if (_ambienceRequested) {
      startAmbience();
    }
  }

  /// Verilen replik için rastgele varyant (`_a`/`_b`/`_c`) seçer;
  /// aynı repliğin aynı varyantını art arda seçmez.
  String pickVariantAssetPath(MahalleMaciVoiceLine line) {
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
  void playDustWhoosh() => _playOn(_sfxChannel, dustAsset, 0.76);

  @override
  void playBallBonk() => _playOn(_sfxChannel, ballBonkAsset, 0.86);

  @override
  void playAbiHit() {
    // Çarpışma efekti ayrı SFX kanalında çalınır; _abiVoiceChannel'ı ASLA kesmez/kısmaz!
    _playOn(_sfxChannel, abiHitAsset, 0.80);
  }

  @override
  void playSalcaliEkmekCatch() => _playOn(_sfxChannel, salcaliAsset, 0.90);

  @override
  void playMomCall() => _playOn(_sfxChannel, momCallAsset, 0.56);

  @override
  String? playVoiceLine(MahalleMaciVoiceLine line) {
    if (_disposed || !_enabled) return null;
    if (line.role == MahalleMaciVoiceRole.abi) {
      return playAbiVoiceLine(line);
    }
    if (_isAbiSpeaking) {
      // Mahalle Abisi konuşurken normal replikler abiyi KESMEZ; kuyruğa alınır.
      _queuedVoiceLine = line;
      return null;
    }
    final chosen = pickVariantAssetPath(line);
    _playOn(_voiceChannel, chosen, 0.94);
    return chosen;
  }

  @override
  String? playAbiVoiceLine(MahalleMaciVoiceLine line) {
    if (_disposed || !_enabled) return null;
    final chosen = pickVariantAssetPath(line);
    // Aynı anda iki karakter konuşmasın diye normal karakter sesi geri çekilir.
    unawaited(_safeStop(_voiceChannel));
    _queuedVoiceLine = null;
    _abiFallbackTimer?.cancel();

    final token = ++_abiPlaybackToken;
    _isAbiSpeaking = true;

    _abiFallbackTimer = Timer(abiFallbackDuration, () {
      _handleAbiPlaybackCompleted(token);
    });

    unawaited(_playAbiAsset(chosen, token));
    return chosen;
  }

  /// Abi repliğinin tamamlandığını el ile bildirme (özellikle birim testleri için).
  void notifyAbiPlaybackCompleted() {
    _handleAbiPlaybackCompleted(_abiPlaybackToken);
  }

  void _handleAbiPlaybackCompleted(int token) {
    if (_disposed || token != _abiPlaybackToken || !_isAbiSpeaking) return;
    _abiFallbackTimer?.cancel();
    _abiFallbackTimer = null;
    _isAbiSpeaking = false;

    final pending = _queuedVoiceLine;
    _queuedVoiceLine = null;
    if (pending != null && _enabled && !_disposed) {
      playVoiceLine(pending);
    }
  }

  void _stopAbiChannelInternal() {
    _abiPlaybackToken++;
    _abiFallbackTimer?.cancel();
    _abiFallbackTimer = null;
    _isAbiSpeaking = false;
    _queuedVoiceLine = null;
    unawaited(_safeStop(_abiVoiceChannel));
  }

  @override
  void startAmbience() {
    _ambienceRequested = true;
    if (_disposed || !_enabled) return;
    unawaited(_startAmbienceLoop());
  }

  /// Duraklatma, arka plana geçiş veya ekrandan çıkışta TÜM ses kanalları
  /// (Mahalle Abisi dâhil) güvenli biçimde durdurulur.
  int _stopEpoch = 0;

  @override
  void stopAmbience() {
    _ambienceRequested = false;
    _stopEpoch++;
    _stopAbiChannelInternal();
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

  Future<void> _playAbiAsset(String assetPath, int token) async {
    if (_disposed || !_enabled || token != _abiPlaybackToken) return;
    if (!await _hasAsset(assetPath)) {
      _handleAbiPlaybackCompleted(token);
      return;
    }
    if (_disposed || !_enabled || token != _abiPlaybackToken) return;
    try {
      await _abiVoiceChannel.setVolume(1.0);
      await _abiVoiceChannel.stop();
      if (_disposed || !_enabled || token != _abiPlaybackToken) return;
      await _abiVoiceChannel.playAsset(assetPath);
      final dur = await _abiVoiceChannel.getDuration();
      if (dur != null &&
          dur > Duration.zero &&
          !_disposed &&
          token == _abiPlaybackToken &&
          _isAbiSpeaking) {
        _abiFallbackTimer?.cancel();
        _abiFallbackTimer = Timer(
          dur + const Duration(milliseconds: 350),
          () => _handleAbiPlaybackCompleted(token),
        );
      }
    } catch (_) {
      _handleAbiPlaybackCompleted(token);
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
    _isAbiSpeaking = false;
    _queuedVoiceLine = null;
    _abiFallbackTimer?.cancel();
    _abiFallbackTimer = null;
    await _abiCompleteSub?.cancel();
    for (final c in [
      _sfxChannel,
      _voiceChannel,
      _abiVoiceChannel,
      _ambienceChannel,
    ]) {
      try {
        await c.dispose();
      } catch (_) {}
    }
  }
}
