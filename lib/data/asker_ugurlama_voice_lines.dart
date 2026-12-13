import '../domain/models/asker_ugurlama_models.dart';

/// Asker Uğurlaması konuşma rolleri (kadın-erkek kesin ayrımı ile).
enum AskerVoiceRole {
  asker('asker'),
  anne('anne'),
  baba('baba'),
  akrabaKadin('akraba_kadin'),
  akrabaErkek('akraba_erkek'),
  arkadas('arkadas'),
  davulcu('davulcu'),
  zurnaci('zurnaci'),
  yenge('yenge');

  const AskerVoiceRole(this.slug);
  final String slug;
}

enum AskerVoiceMood {
  thanks('thanks'),
  miss('miss'),
  obstacle('obstacle');

  const AskerVoiceMood(this.slug);
  final String slug;
}

enum AskerVoiceGender { male, female }

/// Tek bir Asker Uğurlaması repliği (balon metni + 3 farklı ses varyantı `_a/_b/_c`).
class AskerVoiceLine {
  const AskerVoiceLine({
    required this.role,
    required this.mood,
    required this.gender,
    required this.number,
    required this.text,
    required this.variants,
  });

  final AskerVoiceRole role;
  final AskerVoiceMood mood;
  final AskerVoiceGender gender;
  final int number;
  final String text;
  final List<String> variants;

  String get _paddedNumber => number.toString().padLeft(2, '0');

  /// `audioplayers` `AssetSource` için göreli yollar (`audio/asker_ugurlama/asker_...`).
  List<String> get assetPaths => [
    for (final v in variants)
      'audio/asker_ugurlama/asker_${role.slug}_${mood.slug}_${_paddedNumber}_$v.mp3',
  ];

  List<String> get fullAssetPaths => [for (final p in assetPaths) 'assets/$p'];
}

/// Asker Uğurlaması (10. Ana Bölüm) tek merkezli replik ve seslendirme tablosu.
/// Toplam: 83 replik × 3 varyant (`_a`, `_b`, `_c`) = **249 MP3 dosyası**.
class AskerUgurlamaVoiceLines {
  AskerUgurlamaVoiceLines._();

  static const List<String> _threeVariants = ['a', 'b', 'c'];

  // ASKER (erkek) — isabet (6) & ıska (4)
  static const List<String> askerThanksTexts = [
    'Vatan sana emanet.',
    'Nişancı mısın mübarek?',
    'Bu simit iyi geldi.',
    'Şafak 180!',
    'Komutanım atış gör!',
    'Sağol devrem.',
  ];

  static const List<String> askerMissTexts = [
    'Sen bedelli misin?',
    'Atışlar berbat.',
    'Çürük raporu al.',
    'Bu ne rezillik!',
  ];

  // ANNE (kadın) & BABA (erkek) — ortak metin havuzu, kadın/erkek ayrı sesler! (7 thanks, 5 miss)
  static const List<String> anneBabaThanksTexts = [
    'Yemin törenine geliriz.',
    'Vatan borcu ödendi.',
    'Sağol evladım.',
    'Asker simidi!',
    'Ankara\'ya devam et!',
    'Özleyeceğiz.',
    'Simit iyi geldi.',
  ];

  static const List<String> anneBabaMissTexts = [
    'Kurşun mu sıkıyorsun?',
    'Düşman mısın sen?',
    'Ayarsız bebe!',
    'Bu ne kötü atış!',
    'Sana silah vermesinler.',
  ];

  // AKRABALAR (kadın & erkek ayrı sesler!) — isabet (6) & ıska (5)
  static const List<String> akrabaThanksTexts = [
    'Güle güle git gel.',
    'Sağol paşam.',
    'Keskin nişancı!',
    'Attığını vurursun.',
    'Tam isabet!',
    'Teşekkürler tosunum.',
  ];

  static const List<String> akrabaMissTexts = [
    'Bunu da alın askere!',
    'Sana pembe tezkere!',
    'Evlat yavaş!',
    'Nereye atıyorsun be?',
    'Dikkat et hergele!',
  ];

  // ASKERİN ARKADAŞLARI (genç erkek; Muavin de bu havuzu kullanır) — isabet (6) & ıska (5)
  static const List<String> arkadasThanksTexts = [
    'Sağol kral!',
    'Eyvallah dayıcım.',
    'Gel sen de eğlenceye!',
    'İyi geldi king!',
    'Eline sağlık birader.',
    'Sağolasın hocam.',
  ];

  static const List<String> arkadasMissTexts = [
    'Seni atar tutmayız bak!',
    'Kafamıza attın velet!',
    'Yerden mi yiyeceğiz?',
    'Düzgün at şunu!',
    'Dua et eğlencedeyiz!',
  ];

  // DAVULCU (erkek) — isabet (4) & ıska (3)
  static const List<String> davulcuThanksTexts = [
    'Vur davula!',
    'Davul enerji ister.',
    'Tokmağıma güven.',
    'Eyvallah hacıdayı.',
  ];

  static const List<String> davulcuMissTexts = [
    'Davulu patlatacaksın!',
    'Kafana geliyor tokmak!',
    'Simidi ziyan ettin.',
  ];

  // ZURNACI (erkek) — isabet (4) & ıska (4)
  static const List<String> zurnaciThanksTexts = [
    'Nefesim kuvvetlidir.',
    'Üfürmeye başlayalım!',
    'Sağol kuzen.',
    'Eline sağlık teyzeoğlu.',
  ];

  static const List<String> zurnaciMissTexts = [
    'Nefesim tükenecek!',
    'Zurnama dikkat et!',
    'Kafana geliyor zurna!',
    'Yavaş ol!',
  ];

  // KINA TEPSİSİ TAŞIYAN YENGE (kadın engel — bölünmeden çalınır!)
  static const AskerVoiceLine yengeObstacleLine = AskerVoiceLine(
    role: AskerVoiceRole.yenge,
    mood: AskerVoiceMood.obstacle,
    gender: AskerVoiceGender.female,
    number: 1,
    text: 'Su gibi git gel yengem.',
    variants: _threeVariants,
  );

  static final List<AskerVoiceLine> all = List<AskerVoiceLine>.unmodifiable([
    for (var i = 0; i < askerThanksTexts.length; i++)
      AskerVoiceLine(
        role: AskerVoiceRole.asker,
        mood: AskerVoiceMood.thanks,
        gender: AskerVoiceGender.male,
        number: i + 1,
        text: askerThanksTexts[i],
        variants: _threeVariants,
      ),
    for (var i = 0; i < askerMissTexts.length; i++)
      AskerVoiceLine(
        role: AskerVoiceRole.asker,
        mood: AskerVoiceMood.miss,
        gender: AskerVoiceGender.male,
        number: i + 1,
        text: askerMissTexts[i],
        variants: _threeVariants,
      ),
    for (final (role, gender) in const [
      (AskerVoiceRole.anne, AskerVoiceGender.female),
      (AskerVoiceRole.baba, AskerVoiceGender.male),
    ]) ...[
      for (var i = 0; i < anneBabaThanksTexts.length; i++)
        AskerVoiceLine(
          role: role,
          mood: AskerVoiceMood.thanks,
          gender: gender,
          number: i + 1,
          text: anneBabaThanksTexts[i],
          variants: _threeVariants,
        ),
      for (var i = 0; i < anneBabaMissTexts.length; i++)
        AskerVoiceLine(
          role: role,
          mood: AskerVoiceMood.miss,
          gender: gender,
          number: i + 1,
          text: anneBabaMissTexts[i],
          variants: _threeVariants,
        ),
    ],
    for (final (role, gender) in const [
      (AskerVoiceRole.akrabaKadin, AskerVoiceGender.female),
      (AskerVoiceRole.akrabaErkek, AskerVoiceGender.male),
    ]) ...[
      for (var i = 0; i < akrabaThanksTexts.length; i++)
        AskerVoiceLine(
          role: role,
          mood: AskerVoiceMood.thanks,
          gender: gender,
          number: i + 1,
          text: akrabaThanksTexts[i],
          variants: _threeVariants,
        ),
      for (var i = 0; i < akrabaMissTexts.length; i++)
        AskerVoiceLine(
          role: role,
          mood: AskerVoiceMood.miss,
          gender: gender,
          number: i + 1,
          text: akrabaMissTexts[i],
          variants: _threeVariants,
        ),
    ],
    for (var i = 0; i < arkadasThanksTexts.length; i++)
      AskerVoiceLine(
        role: AskerVoiceRole.arkadas,
        mood: AskerVoiceMood.thanks,
        gender: AskerVoiceGender.male,
        number: i + 1,
        text: arkadasThanksTexts[i],
        variants: _threeVariants,
      ),
    for (var i = 0; i < arkadasMissTexts.length; i++)
      AskerVoiceLine(
        role: AskerVoiceRole.arkadas,
        mood: AskerVoiceMood.miss,
        gender: AskerVoiceGender.male,
        number: i + 1,
        text: arkadasMissTexts[i],
        variants: _threeVariants,
      ),
    for (var i = 0; i < davulcuThanksTexts.length; i++)
      AskerVoiceLine(
        role: AskerVoiceRole.davulcu,
        mood: AskerVoiceMood.thanks,
        gender: AskerVoiceGender.male,
        number: i + 1,
        text: davulcuThanksTexts[i],
        variants: _threeVariants,
      ),
    for (var i = 0; i < davulcuMissTexts.length; i++)
      AskerVoiceLine(
        role: AskerVoiceRole.davulcu,
        mood: AskerVoiceMood.miss,
        gender: AskerVoiceGender.male,
        number: i + 1,
        text: davulcuMissTexts[i],
        variants: _threeVariants,
      ),
    for (var i = 0; i < zurnaciThanksTexts.length; i++)
      AskerVoiceLine(
        role: AskerVoiceRole.zurnaci,
        mood: AskerVoiceMood.thanks,
        gender: AskerVoiceGender.male,
        number: i + 1,
        text: zurnaciThanksTexts[i],
        variants: _threeVariants,
      ),
    for (var i = 0; i < zurnaciMissTexts.length; i++)
      AskerVoiceLine(
        role: AskerVoiceRole.zurnaci,
        mood: AskerVoiceMood.miss,
        gender: AskerVoiceGender.male,
        number: i + 1,
        text: zurnaciMissTexts[i],
        variants: _threeVariants,
      ),
    yengeObstacleLine,
  ]);

  static List<AskerVoiceLine> forRoleAndMood(
    AskerVoiceRole role,
    AskerVoiceMood mood,
  ) {
    return all
        .where((line) => line.role == role && line.mood == mood)
        .toList(growable: false);
  }

  static AskerVoiceRole roleForTarget(AskerTargetKind kind) {
    switch (kind) {
      case AskerTargetKind.soldier:
        return AskerVoiceRole.asker;
      case AskerTargetKind.mother:
        return AskerVoiceRole.anne;
      case AskerTargetKind.father:
        return AskerVoiceRole.baba;
      case AskerTargetKind.relativeFemale:
        return AskerVoiceRole.akrabaKadin;
      case AskerTargetKind.relativeMale:
        return AskerVoiceRole.akrabaErkek;
      case AskerTargetKind.friend:
      case AskerTargetKind.muavin:
        return AskerVoiceRole.arkadas;
      case AskerTargetKind.davulcu:
        return AskerVoiceRole.davulcu;
      case AskerTargetKind.zurnaci:
        return AskerVoiceRole.zurnaci;
    }
  }

  /// Tüm varyant MP3 yolları (83 × 3 = 249 dosya).
  static List<String> get allAssetPaths => [
    for (final line in all) ...line.assetPaths,
  ];

  static List<String> get allFullAssetPaths => [
    for (final line in all) ...line.fullAssetPaths,
  ];
}
