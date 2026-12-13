import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Vapurda yolculardan duyulacak replik metni + ses dosyası eşleşmesi.
class VapurPassengerLine {
  const VapurPassengerLine({
    required this.text,
    required this.assetPath,
    this.persona = '',
    this.voiceGroup = '',
  });

  final String text;
  final String assetPath;
  final String persona;
  final String voiceGroup;
}

/// Akıl veren dayının duruma uygun ipucu metni + ses dosyası eşleşmesi.
class VapurAdvisorLine {
  const VapurAdvisorLine({required this.text, required this.assetPath});

  final String text;
  final String assetPath;
}

/// Kadıköy–Beşiktaş vapuru ses efektleri ve replikleri için soyut oynatıcı.
abstract class VapurAudioPlayer {
  bool get enabled;
  set enabled(bool value);

  void playFerryHorn();
  void playSeagull();
  void playFishingReel();
  void playThrow();
  void playTazeSimit([String? assetPath]);
  void playPassengerCheer([String? assetPath]);
  void playAdvisorTip(String assetPath);
  void playNoRomanceLine();
  void playDeckCayci([String? assetPath]);
  void playMusicianRiff();
  void playCatMeow();
  void startWavesAmbience();
  void stopWavesAmbience();
  Future<void> dispose();
}

/// Vapur bölümü için ayrı ses kanallarıyla (efekt, dalga, replik) çalışan servis.
/// Eksik ses dosyaları sessizce atlanır, hata fırlatmaz.
class VapurAudioService implements VapurAudioPlayer {
  VapurAudioService({
    this._enabled = true,
    AudioPlayer? sfxPlayer,
    AudioPlayer? voicePlayer,
    AudioPlayer? wavesPlayer,
  }) : _sfxPlayer = sfxPlayer ?? AudioPlayer(),
       _voicePlayer = voicePlayer ?? AudioPlayer(),
       _wavesPlayer = wavesPlayer ?? AudioPlayer();

  static const String throwAsset = 'audio/sfx/throw.mp3';
  static const String ferryHornAsset = 'audio/vapur/ferry_horn.mp3';
  static const String seagullAsset = 'audio/vapur/seagull.mp3';
  static const String wavesAsset = 'audio/vapur/waves.mp3';
  static const String fishingReelAsset = 'audio/vapur/fishing_reel.mp3';
  static const String tazeSimitAsset = 'audio/vapur/taze_simit.mp3';
  static const String passengerCheerAsset = 'audio/vapur/at_bakalim.mp3';
  static const String noRomanceAsset = 'audio/vapur/romantizme_yer_yok.mp3';
  static const String deckCayciAsset = 'audio/vapur/deck_cayci.mp3';
  static const String musicianRiffAsset = 'audio/vapur/musician_riff.mp3';
  static const String catMeowAsset = 'audio/vapur/cat_meow.mp3';

  /// İstanbul vapuru güvertesinden simitçiye seslenen 16 farklı ses karakterli yolcu repliği.
  static const List<VapurPassengerLine> passengerLines = [
    VapurPassengerLine(
      text: 'At bakalım delikanlı!',
      assetPath: 'audio/vapur/at_bakalim.mp3',
      persona: 'teyze',
      voiceGroup: 'female',
    ),
    VapurPassengerLine(
      text: 'Helal be simitçi, havada kaptı!',
      assetPath: 'audio/vapur/passenger_havada_kapti.mp3',
      persona: 'genc_erkek',
      voiceGroup: 'male',
    ),
    VapurPassengerLine(
      text: 'Şu iri martıya da at evladım!',
      assetPath: 'audio/vapur/passenger_iri_marti.mp3',
      persona: 'yasli_hanim',
      voiceGroup: 'female',
    ),
    VapurPassengerLine(
      text: 'Aman denize gitmesin, yazık simide!',
      assetPath: 'audio/vapur/passenger_yazik_simide.mp3',
      persona: 'davudi_abi',
      voiceGroup: 'male',
    ),
    VapurPassengerLine(
      text: 'Vay be, ne bilek varmış sende!',
      assetPath: 'audio/vapur/passenger_ne_bilek.mp3',
      persona: 'genc_kiz',
      voiceGroup: 'female',
    ),
    VapurPassengerLine(
      text: 'Martılar pek aç, yetiştir aslanım!',
      assetPath: 'audio/vapur/passenger_pek_ac.mp3',
      persona: 'esnaf_abla',
      voiceGroup: 'female',
    ),
    VapurPassengerLine(
      text: 'Boğaz havası başka, simitçi iki taze simit ver!',
      assetPath: 'audio/vapur/passenger_bogaz_havasi.mp3',
      persona: 'emekli_bey',
      voiceGroup: 'male',
    ),
    VapurPassengerLine(
      text: 'Kız Kulesi önünde şov yapıyorsun be simitçi!',
      assetPath: 'audio/vapur/passenger_kiz_kulesi.mp3',
      persona: 'heyecanli_yolcu',
      voiceGroup: 'male',
    ),
    VapurPassengerLine(
      text: 'Evladım çıtırından iki simit versene, biri martılara!',
      assetPath: 'audio/vapur/passenger_citirindan_iki.mp3',
      persona: 'istanbul_teyze',
      voiceGroup: 'female',
    ),
    VapurPassengerLine(
      text: 'Simitçi kardeşim, iki sıcak simit alabilir miyim?',
      assetPath: 'audio/vapur/passenger_iki_sicak.mp3',
      persona: 'ofis_bey',
      voiceGroup: 'male',
    ),
    VapurPassengerLine(
      text: 'Susamı bol olsun koçum, martılar kuyruğa girdi!',
      assetPath: 'audio/vapur/passenger_susami_bol.mp3',
      persona: 'babacan_kaptan',
      voiceGroup: 'male',
    ),
    VapurPassengerLine(
      text: 'Ay çok taze kokuyor, şu beyaz martıya da at!',
      assetPath: 'audio/vapur/passenger_taze_kokuyor.mp3',
      persona: 'universiteli_kiz',
      voiceGroup: 'female',
    ),
    VapurPassengerLine(
      text: 'Simitçi, tepsiden çıtır bir tane kapabilir miyim?',
      assetPath: 'audio/vapur/passenger_tepsiden_citir.mp3',
      persona: 'aceleci_genc',
      voiceGroup: 'male',
    ),
    VapurPassengerLine(
      text: 'Beşiktaş\'a yanaşmadan şu martıları doyur aslanım!',
      assetPath: 'audio/vapur/passenger_besiktasa_yanasmadan.mp3',
      persona: 'besiktasli_abi',
      voiceGroup: 'male',
    ),
    VapurPassengerLine(
      text: 'Çayımız soğudu evladım, yanında bir simit uzat!',
      assetPath: 'audio/vapur/passenger_cayimiz_sogudu.mp3',
      persona: 'nostaljik_hanim',
      voiceGroup: 'female',
    ),
    VapurPassengerLine(
      text: 'Aferin küçük usta, vapurun en hızlı simitçisisin!',
      assetPath: 'audio/vapur/passenger_kucuk_usta.mp3',
      persona: 'neseli_abla',
      voiceGroup: 'female',
    ),
  ];

  /// Simitçi çocuğun bölüm başı alternatif sloganları.
  static const List<VapurAdvisorLine> simitciStartLines = [
    VapurAdvisorLine(
      text: 'Taze simiiit! Çıtır çıtır!',
      assetPath: 'audio/vapur/taze_simit.mp3',
    ),
    VapurAdvisorLine(
      text: 'Sıcak sıcak çıtır simiiit!',
      assetPath: 'audio/vapur/simitci_sicak_simit.mp3',
    ),
    VapurAdvisorLine(
      text: 'Vapur simidi geldi, susamlısı bol!',
      assetPath: 'audio/vapur/simitci_susamli_bol.mp3',
    ),
    VapurAdvisorLine(
      text: 'Martılara taze simit, Kadıköy simidi!',
      assetPath: 'audio/vapur/simitci_kadikoy_simidi.mp3',
    ),
  ];

  /// Güverte çaycısının alternatif vapur çağrıları.
  static const List<VapurAdvisorLine> deckCayciLines = [
    VapurAdvisorLine(
      text: 'TOST, AYRAN, ÇAY! Çaycı geçiyor',
      assetPath: 'audio/vapur/deck_cayci.mp3',
    ),
    VapurAdvisorLine(
      text: 'TAVŞAN KANI ÇAY! Açıl delikanlı!',
      assetPath: 'audio/vapur/deck_cayci_tavsan_kani.mp3',
    ),
    VapurAdvisorLine(
      text: 'SICAK ÇAY, KAŞARLI TOST! Yol ver simitçi!',
      assetPath: 'audio/vapur/deck_cayci_yol_ver.mp3',
    ),
  ];

  /// Akıl veren dayının 14 duruma özel sesli ipucu repliği.
  static const VapurAdvisorLine advisorCat = VapurAdvisorLine(
    text: 'Tekir tepsiye geliyor, dokun kovala!',
    assetPath: 'audio/vapur/advisor_cat.mp3',
  );
  static const VapurAdvisorLine advisorRod = VapurAdvisorLine(
    text: 'Oltaya dikkat, hemen simit at!',
    assetPath: 'audio/vapur/advisor_rod.mp3',
  );
  static const VapurAdvisorLine advisorCouple = VapurAdvisorLine(
    text: 'Kalpli martıya çiftten önce yetiş!',
    assetPath: 'audio/vapur/advisor_couple.mp3',
  );
  static const VapurAdvisorLine advisorCayci = VapurAdvisorLine(
    text: 'Çaycı geçiyor, açık yandan at!',
    assetPath: 'audio/vapur/advisor_cayci.mp3',
  );
  static const VapurAdvisorLine advisorThief = VapurAdvisorLine(
    text: 'Hırsız martı pusuda, simidi kapmasına izin verme!',
    assetPath: 'audio/vapur/advisor_thief.mp3',
  );
  static const VapurAdvisorLine advisorWindRight = VapurAdvisorLine(
    text: 'Poyraz sağa atıyor, biraz sola nişan al!',
    assetPath: 'audio/vapur/advisor_wind_right.mp3',
  );
  static const VapurAdvisorLine advisorWindLeft = VapurAdvisorLine(
    text: 'Poyraz sola atıyor, biraz sağa nişan al!',
    assetPath: 'audio/vapur/advisor_wind_left.mp3',
  );
  static const VapurAdvisorLine advisorLeft = VapurAdvisorLine(
    text: 'Biraz daha sola yeğenim!',
    assetPath: 'audio/vapur/advisor_left.mp3',
  );
  static const VapurAdvisorLine advisorRight = VapurAdvisorLine(
    text: 'Sağdaki martıya yetiş yeğenim!',
    assetPath: 'audio/vapur/advisor_right.mp3',
  );
  static const VapurAdvisorLine advisorFar = VapurAdvisorLine(
    text: 'Biraz daha basılı tut, uzağa at!',
    assetPath: 'audio/vapur/advisor_far.mp3',
  );
  static const VapurAdvisorLine advisorFarAlt = VapurAdvisorLine(
    text: 'Uzak martıya biraz daha basılı tut koçum!',
    assetPath: 'audio/vapur/advisor_far_alt.mp3',
  );
  static const VapurAdvisorLine advisorGood = VapurAdvisorLine(
    text: 'Tam kıvamında atıyorsun evlat!',
    assetPath: 'audio/vapur/advisor_good.mp3',
  );
  static const VapurAdvisorLine advisorGoodAlt1 = VapurAdvisorLine(
    text: 'Aferin yeğenim, Boğaz martıları bayram ediyor!',
    assetPath: 'audio/vapur/advisor_good_alt1.mp3',
  );
  static const VapurAdvisorLine advisorGoodAlt2 = VapurAdvisorLine(
    text: 'Eline sağlık delikanlı, tepsi boşalmadan devam!',
    assetPath: 'audio/vapur/advisor_good_alt2.mp3',
  );

  static const List<VapurAdvisorLine> advisorGoodVariants = [
    advisorGood,
    advisorGoodAlt1,
    advisorGoodAlt2,
  ];

  static const List<String> requiredVapurAssetPaths = [
    'assets/$ferryHornAsset',
    'assets/$seagullAsset',
    'assets/$wavesAsset',
    'assets/$fishingReelAsset',
    'assets/$tazeSimitAsset',
    'assets/audio/vapur/simitci_sicak_simit.mp3',
    'assets/audio/vapur/simitci_susamli_bol.mp3',
    'assets/audio/vapur/simitci_kadikoy_simidi.mp3',
    'assets/$passengerCheerAsset',
    'assets/audio/vapur/passenger_havada_kapti.mp3',
    'assets/audio/vapur/passenger_iri_marti.mp3',
    'assets/audio/vapur/passenger_yazik_simide.mp3',
    'assets/audio/vapur/passenger_ne_bilek.mp3',
    'assets/audio/vapur/passenger_pek_ac.mp3',
    'assets/audio/vapur/passenger_bogaz_havasi.mp3',
    'assets/audio/vapur/passenger_kiz_kulesi.mp3',
    'assets/audio/vapur/passenger_citirindan_iki.mp3',
    'assets/audio/vapur/passenger_iki_sicak.mp3',
    'assets/audio/vapur/passenger_susami_bol.mp3',
    'assets/audio/vapur/passenger_taze_kokuyor.mp3',
    'assets/audio/vapur/passenger_tepsiden_citir.mp3',
    'assets/audio/vapur/passenger_besiktasa_yanasmadan.mp3',
    'assets/audio/vapur/passenger_cayimiz_sogudu.mp3',
    'assets/audio/vapur/passenger_kucuk_usta.mp3',
    'assets/$noRomanceAsset',
    'assets/$deckCayciAsset',
    'assets/audio/vapur/deck_cayci_tavsan_kani.mp3',
    'assets/audio/vapur/deck_cayci_yol_ver.mp3',
    'assets/$musicianRiffAsset',
    'assets/$catMeowAsset',
    'assets/audio/vapur/advisor_cat.mp3',
    'assets/audio/vapur/advisor_rod.mp3',
    'assets/audio/vapur/advisor_couple.mp3',
    'assets/audio/vapur/advisor_cayci.mp3',
    'assets/audio/vapur/advisor_thief.mp3',
    'assets/audio/vapur/advisor_wind_right.mp3',
    'assets/audio/vapur/advisor_wind_left.mp3',
    'assets/audio/vapur/advisor_left.mp3',
    'assets/audio/vapur/advisor_right.mp3',
    'assets/audio/vapur/advisor_far.mp3',
    'assets/audio/vapur/advisor_far_alt.mp3',
    'assets/audio/vapur/advisor_good.mp3',
    'assets/audio/vapur/advisor_good_alt1.mp3',
    'assets/audio/vapur/advisor_good_alt2.mp3',
  ];

  final AudioPlayer _sfxPlayer;
  final AudioPlayer _voicePlayer;
  final AudioPlayer _wavesPlayer;
  final Map<String, bool> _availability = {};
  bool _enabled;
  bool _wavesRequested = false;
  bool _disposed = false;

  @override
  bool get enabled => _enabled;

  @override
  set enabled(bool value) {
    _enabled = value;
    if (!value) {
      unawaited(_safeStop(_sfxPlayer));
      unawaited(_safeStop(_voicePlayer));
      unawaited(_safeStop(_wavesPlayer));
    } else if (_wavesRequested) {
      startWavesAmbience();
    }
  }

  @override
  void playFerryHorn() => _playOn(_sfxPlayer, ferryHornAsset, 0.75);

  @override
  void playSeagull() => _playOn(_sfxPlayer, seagullAsset, 0.7);

  @override
  void playFishingReel() => _playOn(_sfxPlayer, fishingReelAsset, 0.75);

  @override
  void playThrow() => _playOn(_sfxPlayer, throwAsset, 0.7);

  @override
  void playTazeSimit([String? assetPath]) =>
      _playOn(_voicePlayer, assetPath ?? tazeSimitAsset, 0.9);

  @override
  void playPassengerCheer([String? assetPath]) =>
      _playOn(_voicePlayer, assetPath ?? passengerCheerAsset, 0.88);

  @override
  void playAdvisorTip(String assetPath) =>
      _playOn(_voicePlayer, assetPath, 0.94);

  @override
  void playNoRomanceLine() => _playOn(_voicePlayer, noRomanceAsset, 0.95);

  @override
  void playDeckCayci([String? assetPath]) =>
      _playOn(_voicePlayer, assetPath ?? deckCayciAsset, 0.92);

  @override
  void playMusicianRiff() => _playOn(_sfxPlayer, musicianRiffAsset, 0.62);

  @override
  void playCatMeow() => _playOn(_sfxPlayer, catMeowAsset, 0.72);

  @override
  void startWavesAmbience() {
    _wavesRequested = true;
    if (!_enabled) return;
    unawaited(_startWavesLoop());
  }

  int _stopEpoch = 0;

  @override
  void stopWavesAmbience() {
    _wavesRequested = false;
    _stopEpoch++;
    unawaited(_safeStop(_sfxPlayer));
    unawaited(_safeStop(_voicePlayer));
    unawaited(_safeStop(_wavesPlayer));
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

  Future<void> _startWavesLoop() async {
    if (_disposed || !_enabled || !_wavesRequested) return;
    if (!await _hasAsset(wavesAsset)) return;
    if (_disposed || !_enabled || !_wavesRequested) return;
    try {
      await _wavesPlayer.setReleaseMode(ReleaseMode.loop);
      await _wavesPlayer.setVolume(0.24);
      if (_disposed || !_enabled || !_wavesRequested) return;
      await _wavesPlayer.play(AssetSource(wavesAsset));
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
    _wavesRequested = false;
    for (final p in [_sfxPlayer, _voicePlayer, _wavesPlayer]) {
      try {
        await p.dispose();
      } catch (_) {}
    }
  }
}
