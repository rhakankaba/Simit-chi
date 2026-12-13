import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Semt Pazarı konuşma balonu metni + ses dosyası eşleşmesi.
class PazarVoiceLine {
  const PazarVoiceLine({required this.text, required this.assetPath});

  final String text;
  final String assetPath;
}

/// Semt Pazarı ses efektleri, pazar uğultusu ve sesli replikler için soyut oynatıcı.
abstract class PazarAudioPlayer {
  bool get enabled;
  set enabled(bool value);

  void playThrow();
  void playZabitaWhistle();
  void playWindGust();
  void playVendorShout([String? assetPath]);
  void playVendorThanks([String? assetPath]);
  void playTeyzeThanks([String? assetPath]);
  void playMissReaction([String? assetPath]);
  void playStreetKidShoo();
  void playStreetKidSteal();
  void playCatMeow();
  void startMarketAmbience();
  void stopMarketAmbience();
  Future<void> dispose();
}

/// Semt Pazarı için ayrı ses kanallarıyla (efekt, replik, pazar uğultusu) çalışan servis.
class PazarAudioService implements PazarAudioPlayer {
  PazarAudioService({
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
  static const String ambienceAsset = 'audio/pazar/pazar_ambience.mp3';
  static const String zabitaWhistleAsset = 'audio/pazar/zabita_whistle.mp3';
  static const String windAsset = 'audio/pazar/pazar_wind.mp3';
  static const String streetKidShooAsset = 'audio/pazar/street_kid_shoo.mp3';
  static const String streetKidStealAsset = 'audio/pazar/street_kid_steal.mp3';
  static const String catMeowAsset = 'audio/vapur/cat_meow.mp3';

  /// Tezgah sahiplerinin tabela yazılarını TEKRARLAMAYAN genel pazar çağrıları.
  static const List<PazarVoiceLine> vendorShoutLines = [
    PazarVoiceLine(
      text: 'Gel ablam gel, pazarda bereket var!',
      assetPath: 'audio/pazar/vendor_call_1.mp3',
    ),
    PazarVoiceLine(
      text: 'Seç beğen al abla, bakmadan geçme!',
      assetPath: 'audio/pazar/vendor_call_2.mp3',
    ),
    PazarVoiceLine(
      text: 'Buyurun hanımlar, yeni mallar açıldı!',
      assetPath: 'audio/pazar/vendor_call_3.mp3',
    ),
    PazarVoiceLine(
      text: 'Gel vatandaş gel, kalitesi bizden!',
      assetPath: 'audio/pazar/vendor_call_4.mp3',
    ),
  ];

  /// Simit ulaşan teyzelerin 8 farklı ses tonlu teşekkürü (eski 4 + yeni 4).
  static const List<PazarVoiceLine> teyzeThanksLines = [
    PazarVoiceLine(
      text: 'Sağ olasın evladım!',
      assetPath: 'audio/pazar/teyze_thanks_1.mp3',
    ),
    PazarVoiceLine(
      text: 'Eline sağlık yavrum!',
      assetPath: 'audio/pazar/teyze_thanks_2.mp3',
    ),
    PazarVoiceLine(
      text: 'Allah razı olsun!',
      assetPath: 'audio/pazar/teyze_thanks_3.mp3',
    ),
    PazarVoiceLine(
      text: 'Bereketli olsun!',
      assetPath: 'audio/pazar/teyze_thanks_4.mp3',
    ),
    PazarVoiceLine(
      text: 'Torunuma alayım mı seni!',
      assetPath: 'audio/pazar/teyze_thanks_5.mp3',
    ),
    PazarVoiceLine(
      text: 'Berhudar ol yavrum!',
      assetPath: 'audio/pazar/teyze_thanks_6.mp3',
    ),
    PazarVoiceLine(
      text: 'Sağ ol civanım!',
      assetPath: 'audio/pazar/teyze_thanks_7.mp3',
    ),
    PazarVoiceLine(
      text: 'Sıcacık simit!',
      assetPath: 'audio/pazar/teyze_thanks_8.mp3',
    ),
  ];

  /// Simit ulaşan tezgah sahiplerinin 6 farklı ses tonlu teşekkürü (eski 2 + yeni 4).
  static const List<PazarVoiceLine> vendorThanksLines = [
    PazarVoiceLine(
      text: 'Eyvallah koçum, ilaç gibi geldi!',
      assetPath: 'audio/pazar/vendor_thanks_1.mp3',
    ),
    PazarVoiceLine(
      text: 'Sağ olasın simitçi, eline sağlık!',
      assetPath: 'audio/pazar/vendor_thanks_2.mp3',
    ),
    PazarVoiceLine(
      text: 'Berhudar ol yavrum!',
      assetPath: 'audio/pazar/vendor_thanks_3.mp3',
    ),
    PazarVoiceLine(
      text: 'Sağ ol civanım!',
      assetPath: 'audio/pazar/vendor_thanks_4.mp3',
    ),
    PazarVoiceLine(
      text: 'Sıcacık simit!',
      assetPath: 'audio/pazar/vendor_thanks_5.mp3',
    ),
    PazarVoiceLine(
      text: 'Torunuma alayım mı seni!',
      assetPath: 'audio/pazar/vendor_thanks_6.mp3',
    ),
  ];

  /// Simit ulaşmayan / boşa giden anlarda teyze ve pazarcılardan gelen 5 tepki.
  static const List<PazarVoiceLine> missReactionLines = [
    PazarVoiceLine(
      text: 'Boyun devrilsin e mi!',
      assetPath: 'audio/pazar/pazar_miss_1.mp3',
    ),
    PazarVoiceLine(
      text: 'Nimet o, atılmaz öyle!',
      assetPath: 'audio/pazar/pazar_miss_2.mp3',
    ),
    PazarVoiceLine(
      text: 'Yerler hep susam oldu!',
      assetPath: 'audio/pazar/pazar_miss_3.mp3',
    ),
    PazarVoiceLine(
      text: 'Ah be evladım!',
      assetPath: 'audio/pazar/pazar_miss_4.mp3',
    ),
    PazarVoiceLine(
      text: 'Eşek sıpası!',
      assetPath: 'audio/pazar/pazar_miss_5.mp3',
    ),
  ];

  static const List<String> requiredPazarAssetPaths = [
    'assets/$ambienceAsset',
    'assets/$zabitaWhistleAsset',
    'assets/$windAsset',
    'assets/$streetKidShooAsset',
    'assets/$streetKidStealAsset',
    // Eski dosyalar (korundu)
    'assets/audio/pazar/vendor_ikizlere.mp3',
    'assets/audio/pazar/vendor_corap.mp3',
    'assets/audio/pazar/vendor_salvar.mp3',
    'assets/audio/pazar/vendor_abiye.mp3',
    'assets/audio/pazar/vendor_thanks_1.mp3',
    'assets/audio/pazar/vendor_thanks_2.mp3',
    'assets/audio/pazar/teyze_thanks_1.mp3',
    'assets/audio/pazar/teyze_thanks_2.mp3',
    'assets/audio/pazar/teyze_thanks_3.mp3',
    'assets/audio/pazar/teyze_thanks_4.mp3',
    // Yeni eklenen 17 dosya
    'assets/audio/pazar/teyze_thanks_5.mp3',
    'assets/audio/pazar/teyze_thanks_6.mp3',
    'assets/audio/pazar/teyze_thanks_7.mp3',
    'assets/audio/pazar/teyze_thanks_8.mp3',
    'assets/audio/pazar/vendor_thanks_3.mp3',
    'assets/audio/pazar/vendor_thanks_4.mp3',
    'assets/audio/pazar/vendor_thanks_5.mp3',
    'assets/audio/pazar/vendor_thanks_6.mp3',
    'assets/audio/pazar/vendor_call_1.mp3',
    'assets/audio/pazar/vendor_call_2.mp3',
    'assets/audio/pazar/vendor_call_3.mp3',
    'assets/audio/pazar/vendor_call_4.mp3',
    'assets/audio/pazar/pazar_miss_1.mp3',
    'assets/audio/pazar/pazar_miss_2.mp3',
    'assets/audio/pazar/pazar_miss_3.mp3',
    'assets/audio/pazar/pazar_miss_4.mp3',
    'assets/audio/pazar/pazar_miss_5.mp3',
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
  int _lastVendorThanksIdx = -1;
  int _lastVendorIdx = -1;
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
      startMarketAmbience();
    }
  }

  @override
  void playThrow() => _playOn(_sfxPlayer, throwAsset, 0.72);

  @override
  void playZabitaWhistle() => _playOn(_sfxPlayer, zabitaWhistleAsset, 0.88);

  @override
  void playWindGust() => _playOn(_sfxPlayer, windAsset, 0.76);

  @override
  void playVendorShout([String? assetPath]) {
    final chosen = assetPath ?? _pickNonRepeating(vendorShoutLines, channel: 0);
    _playOn(_voicePlayer, chosen, 0.86);
  }

  @override
  void playVendorThanks([String? assetPath]) {
    final chosen =
        assetPath ?? _pickNonRepeating(vendorThanksLines, channel: 1);
    _playOn(_voicePlayer, chosen, 0.90);
  }

  @override
  void playTeyzeThanks([String? assetPath]) {
    final chosen = assetPath ?? _pickNonRepeating(teyzeThanksLines, channel: 2);
    _playOn(_voicePlayer, chosen, 0.90);
  }

  @override
  void playMissReaction([String? assetPath]) {
    final chosen =
        assetPath ?? _pickNonRepeating(missReactionLines, channel: 3);
    _playOn(_voicePlayer, chosen, 0.92);
  }

  @override
  void playStreetKidShoo() => _playOn(_voicePlayer, streetKidShooAsset, 0.88);

  @override
  void playStreetKidSteal() => _playOn(_voicePlayer, streetKidStealAsset, 0.92);

  @override
  void playCatMeow() => _playOn(_sfxPlayer, catMeowAsset, 0.78);

  String _pickNonRepeating(List<PazarVoiceLine> pool, {required int channel}) {
    final last = switch (channel) {
      0 => _lastVendorIdx,
      1 => _lastVendorThanksIdx,
      2 => _lastThanksIdx,
      _ => _lastMissIdx,
    };
    var idx = _rng.nextInt(pool.length);
    if (pool.length > 1 && idx == last) {
      idx = (idx + 1) % pool.length;
    }
    switch (channel) {
      case 0:
        _lastVendorIdx = idx;
      case 1:
        _lastVendorThanksIdx = idx;
      case 2:
        _lastThanksIdx = idx;
      default:
        _lastMissIdx = idx;
    }
    return pool[idx].assetPath;
  }

  @override
  void startMarketAmbience() {
    _ambienceRequested = true;
    if (!_enabled) return;
    unawaited(_startAmbienceLoop());
  }

  int _stopEpoch = 0;

  @override
  void stopMarketAmbience() {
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
    for (final p in [_sfxPlayer, _voicePlayer, _ambiencePlayer]) {
      try {
        await p.dispose();
      } catch (_) {}
    }
  }
}
