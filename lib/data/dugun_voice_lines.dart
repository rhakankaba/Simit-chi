import '../domain/models/dugun_models.dart';

/// Köy Düğünü bölümündeki sesli karakter ve engel rolleri.
/// Davulcu ve Zurnacı tamamen ayrı iki rol olarak seslendirilir;
/// sandalyedeki davetliler ve halay ekibi kadın/erkek ayrı tutulur.
enum DugunVoiceRole {
  gelin('gelin'),
  damat('damat'),
  davulcu('davulcu'),
  zurnaci('zurnaci'),
  asci('asci'),
  davetliKadin('davetli_kadin'),
  davetliErkek('davetli_erkek'),
  halayKadin('halay_kadin'),
  halayErkek('halay_erkek'),
  kizKardes('kiz_kardes'),
  arkadaslar('arkadaslar'),
  amca('amca'),
  cocuklar('cocuklar');

  const DugunVoiceRole(this.slug);
  final String slug;
}

/// İsabet (thanks), ıska/sabır dolumu (miss) veya engel olayı (event) durumu.
enum DugunVoiceMood {
  thanks('thanks'),
  miss('miss'),
  event('event');

  const DugunVoiceMood(this.slug);
  final String slug;
}

/// Karakter ve seslendirme cinsiyet etiketi.
enum DugunVoiceGender { male, female, child }

/// Tek bir Köy Düğünü konuşma repliği (balon yazısı + 2 veya 3 persona varyantı).
class DugunVoiceLine {
  const DugunVoiceLine({
    required this.role,
    required this.mood,
    required this.gender,
    required this.number,
    required this.text,
    required this.variants,
  });

  final DugunVoiceRole role;
  final DugunVoiceMood mood;
  final DugunVoiceGender gender;
  final int number;
  final String text;
  final List<String> variants;

  String get _paddedNumber => number.toString().padLeft(2, '0');

  /// `audioplayers` `AssetSource` için göreli yollar (`audio/dugun/...`).
  List<String> get assetPaths => [
    for (final v in variants)
      'audio/dugun/dugun_${role.slug}_${mood.slug}_${_paddedNumber}_$v.mp3',
  ];

  /// `rootBundle` ve paket içi tam yollar (`assets/audio/dugun/...`).
  List<String> get fullAssetPaths => [for (final p in assetPaths) 'assets/$p'];
}

/// Köy Düğünü tek merkezli replik ve seslendirme tablosu.
/// Konuşma balonları ile seslendirme dosyaları her zaman birebir eşleşir.
class DugunVoiceLines {
  DugunVoiceLines._();

  static const List<String> _twoVariants = ['a', 'b'];
  static const List<String> _threeVariants = ['a', 'b', 'c'];

  static const List<DugunVoiceLine> all = [
    // ================= 1) GELİN (kadın, genç, neşeli-zarif) =================
    DugunVoiceLine(
      role: DugunVoiceRole.gelin,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 1,
      text: 'Ay, gelinlik üstü çıtır simit!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.gelin,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 2,
      text: 'Çok teşekkürler, eline sağlık!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.gelin,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 3,
      text: 'Tam acıkmıştım, imdadıma yetiştin!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.gelin,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 4,
      text: 'Damattan önce ben kaptım!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.gelin,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 1,
      text: 'Aman duvağıma gelmesin!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.gelin,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 2,
      text: 'Gelinliğim kirlenecek, dikkat!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.gelin,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 3,
      text: 'Buradayım, masaya doğru at!',
      variants: _twoVariants,
    ),

    // ================= 2) DAMAT (erkek, genç, heyecanlı-neşeli) =================
    DugunVoiceLine(
      role: DugunVoiceRole.damat,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Eyvallah koçum, darısı başına!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.damat,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'İşte düğünün en kral ikramı!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.damat,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 3,
      text: 'Oynarken enerji lazımdı, sağ olasın!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.damat,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 4,
      text: 'Gelinden önce kaptım valla!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.damat,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Damatlığa susam döküldü be!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.damat,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Heyecandan mı ıskaladın birader?',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.damat,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 3,
      text: 'Masayı tutturamadın ki!',
      variants: _twoVariants,
    ),

    // ================= 3A) DAVULCU (erkek, gür-kalın davulcu sesi) =================
    DugunVoiceLine(
      role: DugunVoiceRole.davulcu,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Çal davulcu çal, simit geldi!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davulcu,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Tokmak elimdeyken kaptım, helal!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davulcu,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 3,
      text: 'Güm güm ritim tuttu, eline sağlık!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davulcu,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Davulu deleceksin evladım!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davulcu,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Tokmağı düşürttün be delikanlı!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davulcu,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 3,
      text: 'Ritmi bozdun, biraz sola at!',
      variants: _twoVariants,
    ),

    // ================= 3B) ZURNACI (erkek, daha ince-canlı-nefesli zurnacı sesi) =================
    DugunVoiceLine(
      role: DugunVoiceRole.zurnaci,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Nefesim açıldı be yeğenim!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.zurnaci,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Zurnanın üstüne çıtır simit, oh!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.zurnaci,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 3,
      text: 'Şimdi halay daha da hızlanır!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.zurnaci,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Zurnanın sesi kesildi, dikkat et!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.zurnaci,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Nefesimi kestin birader!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.zurnaci,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 3,
      text: 'Zurnaya çarpacaktın, az daha dikkat!',
      variants: _twoVariants,
    ),

    // ================= 4) KAZANCI AŞÇI TEYZE (kadın, anaç, sıcak olgun ses) =================
    DugunVoiceLine(
      role: DugunVoiceRole.asci,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 1,
      text: 'Keşkeğin yanına mis gibi oldu!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.asci,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 2,
      text: 'Eline sağlık kuzum, bereketli olsun!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.asci,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 3,
      text: 'Kazan başında iyi gitti bu!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.asci,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 4,
      text: 'Allah işini rast getirsin evladım!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.asci,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 1,
      text: 'Ay, kazanın içine düşüyordu!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.asci,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 2,
      text: 'Keşkeğe susam kattın oğlum!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.asci,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 3,
      text: 'Ocağın başına dikkat et yavrum!',
      variants: _twoVariants,
    ),

    // ================= 5A) SANDALYEDEKİ KADIN DAVETLİLER =================
    DugunVoiceLine(
      role: DugunVoiceRole.davetliKadin,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 1,
      text: 'Maşallah sana, ne güzel attın!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliKadin,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 2,
      text: 'Kız bak, tazecik simit geldi!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliKadin,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 3,
      text: 'Düğün yemeğinden iyi oldu valla!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliKadin,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 1,
      text: 'Ayy, başörtüme geliyordu!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliKadin,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 2,
      text: 'Yan sandalyeye gitti, gözün nerede?',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliKadin,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 3,
      text: 'Kız neredeyse gazozumu dökecekti!',
      variants: _twoVariants,
    ),

    // ================= 5B) SANDALYEDEKİ ERKEK DAVETLİLER =================
    DugunVoiceLine(
      role: DugunVoiceRole.davetliErkek,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Aferin delikanlı, tam ortaya!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliErkek,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Sandalyeden kalkmadan kaptık, helal!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliErkek,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 3,
      text: 'Muhtarın hakkını unutmadın, sağ ol!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliErkek,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Nişan şaştı hemşerim!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliErkek,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Ön sıraya bak, buradayız!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.davetliErkek,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 3,
      text: 'Masa altına gitti, yazık simide!',
      variants: _twoVariants,
    ),

    // ================= 6A) HALAY ÇEKEN KADINLAR =================
    DugunVoiceLine(
      role: DugunVoiceRole.halayKadin,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 1,
      text: 'Oynarken bile tutturdun, bravo!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.halayKadin,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.female,
      number: 2,
      text: 'Hem halay hem simit, oh ne ala!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.halayKadin,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 1,
      text: 'Adımı kaçırdım senin yüzünden!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.halayKadin,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.female,
      number: 2,
      text: 'Dönüyoruz ya, biraz öne at!',
      variants: _twoVariants,
    ),

    // ================= 6B) HALAY ÇEKEN ERKEKLER =================
    DugunVoiceLine(
      role: DugunVoiceRole.halayErkek,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Hey maaşallah, halay bozulmadan yakaladım!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.halayErkek,
      mood: DugunVoiceMood.thanks,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Mendili bırakmadan kaptım be!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.halayErkek,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Halayın hızına yetişemedin koçum!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.halayErkek,
      mood: DugunVoiceMood.miss,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Ayağıma geldi, düşecektim!',
      variants: _twoVariants,
    ),

    // ================= 7) ENGEL REPLİKLERİ (event) =================
    // Gelinin Kız Kardeşi (kadın, tiz-dramatik)
    DugunVoiceLine(
      role: DugunVoiceRole.kizKardes,
      mood: DugunVoiceMood.event,
      gender: DugunVoiceGender.female,
      number: 1,
      text: 'Ayyy! Kuaförde dört saat uğraştım bu saça!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.kizKardes,
      mood: DugunVoiceMood.event,
      gender: DugunVoiceGender.female,
      number: 2,
      text: 'Makyajım bozuldu, mahvettin beni!',
      variants: _twoVariants,
    ),

    // Damadın Yüksek Promilli Arkadaşları (erkek, yayvan-neşeli)
    DugunVoiceLine(
      role: DugunVoiceRole.arkadaslar,
      mood: DugunVoiceMood.event,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Hık! Pardon birader, pist kayıyor ya!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.arkadaslar,
      mood: DugunVoiceMood.event,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Oo simitçi kardeşim, gel bi sarılayım!',
      variants: _twoVariants,
    ),

    // Damadın Amcası (erkek, kalın-babacan)
    DugunVoiceLine(
      role: DugunVoiceRole.amca,
      mood: DugunVoiceMood.event,
      gender: DugunVoiceGender.male,
      number: 1,
      text: 'Al bakalım yeğenim, alnına yapıştırdım!',
      variants: _twoVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.amca,
      mood: DugunVoiceMood.event,
      gender: DugunVoiceGender.male,
      number: 2,
      text: 'Düğün bereketi bu, şabaş olsun!',
      variants: _twoVariants,
    ),

    // Pistten Alınmayan Çocuklar (çocuk, 3 ince-yaramaz varyant)
    DugunVoiceLine(
      role: DugunVoiceRole.cocuklar,
      mood: DugunVoiceMood.event,
      gender: DugunVoiceGender.child,
      number: 1,
      text: 'Yaşasın, simidi kaptım, kaç!',
      variants: _threeVariants,
    ),
    DugunVoiceLine(
      role: DugunVoiceRole.cocuklar,
      mood: DugunVoiceMood.event,
      gender: DugunVoiceGender.child,
      number: 2,
      text: 'Hehe, benim oldu, yakalayamazsın!',
      variants: _threeVariants,
    ),
  ];

  /// Belirli rol ve durumdaki tüm replikleri döndürür.
  static List<DugunVoiceLine> forRoleAndMood(
    DugunVoiceRole role,
    DugunVoiceMood mood,
  ) {
    return all
        .where((line) => line.role == role && line.mood == mood)
        .toList(growable: false);
  }

  /// Sahnedeki hedef türü ve karakter cinsiyetine uygun ses rolünü döndürür.
  /// Davulcu ve Zurnacı ayrı rollere; davetliler ve halaycılar cinsiyete göre ayrılır!
  static DugunVoiceRole roleForTarget(
    DugunTargetKind kind,
    DugunCharacterProfile profile,
  ) {
    switch (kind) {
      case DugunTargetKind.bride:
        return DugunVoiceRole.gelin;
      case DugunTargetKind.groom:
        return DugunVoiceRole.damat;
      case DugunTargetKind.davulcu:
        return DugunVoiceRole.davulcu;
      case DugunTargetKind.zurnaci:
        return DugunVoiceRole.zurnaci;
      case DugunTargetKind.cauldronCook:
        return DugunVoiceRole.asci;
      case DugunTargetKind.chairGuest:
        return profile.isFemale
            ? DugunVoiceRole.davetliKadin
            : DugunVoiceRole.davetliErkek;
      case DugunTargetKind.halayDancer:
        return profile.isFemale
            ? DugunVoiceRole.halayKadin
            : DugunVoiceRole.halayErkek;
    }
  }

  /// Tüm varyant MP3 dosyalarının göreli `AssetSource` yolları (124 dosya).
  static List<String> get allAssetPaths => [
    for (final line in all) ...line.assetPaths,
  ];

  /// Tüm varyant MP3 dosyalarının `assets/...` tam yolları (124 dosya).
  static List<String> get allFullAssetPaths => [
    for (final line in all) ...line.fullAssetPaths,
  ];
}
