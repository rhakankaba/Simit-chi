import 'dart:async';
import 'dart:math';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Tek bir Türkçe yaşlı amca ses repliği ve ekranda gösterilecek yazısı.
class VoiceLine {
  const VoiceLine({required this.assetPath, required this.text});

  /// `audioplayers` AssetSource için `assets/` önekisiz yol.
  final String assetPath;

  /// Konuşma baloncuğunda veya ekranda gösterilecek replik.
  final String text;
}

/// İsabet ve ıska seslendirmelerini soyutlayan oynatıcı arayüzü.
abstract class UncleVoicePlayer {
  bool get enabled;
  set enabled(bool value);

  /// Simit müşteriye ulaştığında karışık bir memnuniyet repliği çalar ve repliği döndürür.
  VoiceLine playRandomHit();

  /// Simit müşteriye ulaşmadığında (ıska) karışık bir sitem repliği çalar ve repliği döndürür.
  VoiceLine playRandomMiss();

  /// Hareket halindeki çaycıya simit isabet ettiğinde "ÇAYLAAAR!" bağırışını çalar.
  VoiceLine playCayciShout();

  /// Duraklatma veya arka plana geçişte aktif repliği anında susturur.
  void stopAll() {}

  Future<void> dispose();
}

/// Simit isabet/ıska anlarında Türkçe yaşlı erkek seslerini karışık (shuffle-bag) çalar.
class VoiceAudioService implements UncleVoicePlayer {
  VoiceAudioService({this._enabled = true, Random? random, AudioPlayer? player})
    : _rng = random ?? Random(),
      _player = player ?? AudioPlayer();

  static const List<VoiceLine> hitLines = [
    VoiceLine(
      assetPath: 'audio/voices/hit_olmuslerinin.mp3',
      text: 'Ölmüşlerinin canına değsin!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/hit_eyvallah.mp3',
      text: 'Eyvallah yeğenim!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/hit_citir.mp3',
      text: 'Simit de çıtır çıtır!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/hit_karsi_masa.mp3',
      text: 'Parasını karşı masadan al!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/hit_kimlerdensin.mp3',
      text: 'Sen kimlerdensin delikanlı?',
    ),
    VoiceLine(
      assetPath: 'audio/voices/hit_taze_simit.mp3',
      text: 'Gelsin taze simit!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/hit_benden_cay.mp3',
      text: 'Yeğenime benden çay!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/hit_eline_saglik.mp3',
      text: 'Eline sağlık aslanım!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/hit_ustu_kalsin.mp3',
      text: 'Üstü kalsın!',
    ),
  ];

  static const List<VoiceLine> missLines = [
    VoiceLine(
      assetPath: 'audio/voices/miss_elinin_ayari.mp3',
      text: 'Hay elinin ayarını!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/miss_dikkat_et.mp3',
      text: 'Dikkat etsene evladım!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/miss_nimet.mp3',
      text: 'Nimet bu nimet!',
    ),
    VoiceLine(assetPath: 'audio/voices/miss_gunahtir.mp3', text: 'Günahtırr!'),
    VoiceLine(
      assetPath: 'audio/voices/miss_tas_mi.mp3',
      text: 'Taş mı atıyorsun ulan?!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/miss_carpilacaksin.mp3',
      text: 'Şimdi çarpılacaksın!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/miss_yavas_oglum.mp3',
      text: 'Yavaş be oğlum!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/miss_zirzop.mp3',
      text: 'Dikkat et zirzop!',
    ),
    VoiceLine(
      assetPath: 'audio/voices/miss_orda_miyim.mp3',
      text: 'Ben orda mıyım?!',
    ),
  ];

  static const VoiceLine cayciLine = VoiceLine(
    assetPath: 'audio/voices/cayci_caylaaar.mp3',
    text: 'ÇAYLAAAR!!',
  );

  final Random _rng;
  final AudioPlayer _player;
  final Map<String, bool> _availability = {};
  bool _enabled;
  bool _disposed = false;

  final List<VoiceLine> _hitBag = [];
  final List<VoiceLine> _missBag = [];
  String? _lastHitAsset;
  String? _lastMissAsset;

  @override
  bool get enabled => _enabled;

  @override
  set enabled(bool value) {
    _enabled = value;
    if (!value) {
      unawaited(_safeStop());
    }
  }

  @override
  VoiceLine playRandomHit() {
    final line = _drawFromBag(_hitBag, hitLines, _lastHitAsset);
    _lastHitAsset = line.assetPath;
    if (_enabled) {
      unawaited(_playAsset(line.assetPath));
    }
    return line;
  }

  @override
  VoiceLine playRandomMiss() {
    final line = _drawFromBag(_missBag, missLines, _lastMissAsset);
    _lastMissAsset = line.assetPath;
    if (_enabled) {
      unawaited(_playAsset(line.assetPath));
    }
    return line;
  }

  @override
  VoiceLine playCayciShout() {
    if (_enabled) {
      unawaited(_playAsset(cayciLine.assetPath));
    }
    return cayciLine;
  }

  VoiceLine _drawFromBag(
    List<VoiceLine> bag,
    List<VoiceLine> source,
    String? lastAsset,
  ) {
    if (bag.isEmpty) {
      bag.addAll(source);
      bag.shuffle(_rng);
      // Yeni torbanın ilk elemanı bir önceki çalınanla aynı olmasın
      if (bag.length > 1 && bag.last.assetPath == lastAsset) {
        final swapIdx = _rng.nextInt(bag.length - 1);
        final tmp = bag.last;
        bag[bag.length - 1] = bag[swapIdx];
        bag[swapIdx] = tmp;
      }
    }
    return bag.removeLast();
  }

  int _stopEpoch = 0;

  @override
  void stopAll() {
    _stopEpoch++;
    unawaited(_safeStop());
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

  Future<void> _playAsset(String assetPath) async {
    if (_disposed || !_enabled) return;
    final epoch = _stopEpoch;
    if (!await _hasAsset(assetPath)) return;
    if (_disposed || !_enabled || epoch != _stopEpoch) return;
    try {
      await _player.stop();
      if (_disposed || !_enabled || epoch != _stopEpoch) return;
      await _player.play(AssetSource(assetPath));
    } catch (_) {
      // Tarayıcı otomatik oynatma kısıtında veya test ortamında sessizce devam et.
    }
  }

  Future<void> _safeStop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    try {
      await _player.dispose();
    } catch (_) {}
  }
}
