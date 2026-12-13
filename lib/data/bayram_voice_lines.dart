import '../domain/models/bayram_models.dart';

/// Bayram Sabahı bölümündeki sesli karakter ve engel rolleri.
/// Kurbanlık ve acemi kasap dışındaki tüm roller kadın/erkek ayrı tutulur.
enum BayramVoiceRole {
  mahalleKadin('mahalle_kadin'),
  mahalleErkek('mahalle_erkek'),
  cemaatKadin('cemaat_kadin'),
  cemaatErkek('cemaat_erkek'),
  imam('imam'),
  kasap('kasap'),
  koyun('koyun');

  const BayramVoiceRole(this.slug);
  final String slug;
}

/// İsabet (thanks), ıska/sabır dolumu (miss) veya engel olayı (event) durumu.
enum BayramVoiceMood {
  thanks('thanks'),
  miss('miss'),
  event('event');

  const BayramVoiceMood(this.slug);
  final String slug;
}

/// Seslendirme cinsiyet / tür etiketi.
enum BayramVoiceGender { male, female, animal }

/// Tek bir Bayram Sabahı konuşma repliği (balon yazısı + 2 persona varyantı).
class BayramVoiceLine {
  const BayramVoiceLine({
    required this.role,
    required this.mood,
    required this.gender,
    required this.number,
    required this.text,
    required this.variants,
  });

  final BayramVoiceRole role;
  final BayramVoiceMood mood;
  final BayramVoiceGender gender;
  final int number;
  final String text;
  final List<String> variants;

  String get _paddedNumber => number.toString().padLeft(2, '0');

  /// `audioplayers` `AssetSource` için göreli yollar (`audio/bayram/...`).
  List<String> get assetPaths => [
    for (final v in variants)
      'audio/bayram/bayram_${role.slug}_${mood.slug}_${_paddedNumber}_$v.mp3',
  ];

  /// `rootBundle` ve paket içi tam yollar (`assets/audio/bayram/...`).
  List<String> get fullAssetPaths => [for (final p in assetPaths) 'assets/$p'];
}

/// Bayram Sabahı tek merkezli replik ve seslendirme tablosu.
/// Balon metinleri ile seslendirme dosyaları her zaman birebir eşleşir.
class BayramVoiceLines {
  BayramVoiceLines._();

  static const List<String> _twoVariants = ['a', 'b'];

  static const List<String> _mahalleThanksTexts = [
    'Gel şeker vereyim sana',
    'Harçlığı hakettin',
    'Bayramın mübarek olsun',
    'Nice bayramlara',
    'Sağol evlat',
    'Gel elimi de öp',
    'Koçum iyi bayramlar',
    'Bayramını kutlarım',
    'Bi 200 kaptın',
  ];

  static const List<String> _mahalleMissTexts = [
    'Bayramda simit mi satılır',
    'Sen kesmiyorsun herhalde',
    'Bayramlığım hep susam oldu',
    'İndirme beni aşağı',
    'Elindeki frizbi değil',
    'Namaza da gitmemiş zaten',
    'Günah günah',
  ];

  static const List<String> _cemaatThanksTexts = [
    'Aferin kerata',
    'Mümin kardeşim',
    'Safları sıklaştırdık',
    'Allah razı olsun',
  ];

  static const List<String> _cemaatMissTexts = [
    'Namazda neden yoktun',
    'Bari farzı kılsaydın',
    'Alnın secde görmez ki',
    'Yere atma nimeti',
  ];

  static final List<BayramVoiceLine> all = List<BayramVoiceLine>.unmodifiable([
    // ================= 1A) BALKON & MAHALLE KADINLARI =================
    for (var i = 0; i < _mahalleThanksTexts.length; i++)
      BayramVoiceLine(
        role: BayramVoiceRole.mahalleKadin,
        mood: BayramVoiceMood.thanks,
        gender: BayramVoiceGender.female,
        number: i + 1,
        text: _mahalleThanksTexts[i],
        variants: _twoVariants,
      ),
    for (var i = 0; i < _mahalleMissTexts.length; i++)
      BayramVoiceLine(
        role: BayramVoiceRole.mahalleKadin,
        mood: BayramVoiceMood.miss,
        gender: BayramVoiceGender.female,
        number: i + 1,
        text: _mahalleMissTexts[i],
        variants: _twoVariants,
      ),

    // ================= 1B) BALKON & MAHALLE ERKEKLERİ =================
    for (var i = 0; i < _mahalleThanksTexts.length; i++)
      BayramVoiceLine(
        role: BayramVoiceRole.mahalleErkek,
        mood: BayramVoiceMood.thanks,
        gender: BayramVoiceGender.male,
        number: i + 1,
        text: _mahalleThanksTexts[i],
        variants: _twoVariants,
      ),
    for (var i = 0; i < _mahalleMissTexts.length; i++)
      BayramVoiceLine(
        role: BayramVoiceRole.mahalleErkek,
        mood: BayramVoiceMood.miss,
        gender: BayramVoiceGender.male,
        number: i + 1,
        text: _mahalleMissTexts[i],
        variants: _twoVariants,
      ),

    // ================= 2A) DAĞILAN CEMAAT KADINLARI =================
    for (var i = 0; i < _cemaatThanksTexts.length; i++)
      BayramVoiceLine(
        role: BayramVoiceRole.cemaatKadin,
        mood: BayramVoiceMood.thanks,
        gender: BayramVoiceGender.female,
        number: i + 1,
        text: _cemaatThanksTexts[i],
        variants: _twoVariants,
      ),
    for (var i = 0; i < _cemaatMissTexts.length; i++)
      BayramVoiceLine(
        role: BayramVoiceRole.cemaatKadin,
        mood: BayramVoiceMood.miss,
        gender: BayramVoiceGender.female,
        number: i + 1,
        text: _cemaatMissTexts[i],
        variants: _twoVariants,
      ),

    // ================= 2B) DAĞILAN CEMAAT ERKEKLERİ =================
    for (var i = 0; i < _cemaatThanksTexts.length; i++)
      BayramVoiceLine(
        role: BayramVoiceRole.cemaatErkek,
        mood: BayramVoiceMood.thanks,
        gender: BayramVoiceGender.male,
        number: i + 1,
        text: _cemaatThanksTexts[i],
        variants: _twoVariants,
      ),
    for (var i = 0; i < _cemaatMissTexts.length; i++)
      BayramVoiceLine(
        role: BayramVoiceRole.cemaatErkek,
        mood: BayramVoiceMood.miss,
        gender: BayramVoiceGender.male,
        number: i + 1,
        text: _cemaatMissTexts[i],
        variants: _twoVariants,
      ),

    // ================= 3) İMAM (erkek, ağırbaşlı-tok) =================
    const BayramVoiceLine(
      role: BayramVoiceRole.imam,
      mood: BayramVoiceMood.thanks,
      gender: BayramVoiceGender.male,
      number: 1,
      text: 'Sana dua edicem',
      variants: _twoVariants,
    ),
    const BayramVoiceLine(
      role: BayramVoiceRole.imam,
      mood: BayramVoiceMood.thanks,
      gender: BayramVoiceGender.male,
      number: 2,
      text: 'Namazlara da beklerim',
      variants: _twoVariants,
    ),
    const BayramVoiceLine(
      role: BayramVoiceRole.imam,
      mood: BayramVoiceMood.thanks,
      gender: BayramVoiceGender.male,
      number: 3,
      text: 'Teşekkürler din kardeşim',
      variants: _twoVariants,
    ),
    const BayramVoiceLine(
      role: BayramVoiceRole.imam,
      mood: BayramVoiceMood.miss,
      gender: BayramVoiceGender.male,
      number: 1,
      text: 'Seni münafık',
      variants: _twoVariants,
    ),
    const BayramVoiceLine(
      role: BayramVoiceRole.imam,
      mood: BayramVoiceMood.miss,
      gender: BayramVoiceGender.male,
      number: 2,
      text: 'Sen deccal misin',
      variants: _twoVariants,
    ),
    const BayramVoiceLine(
      role: BayramVoiceRole.imam,
      mood: BayramVoiceMood.miss,
      gender: BayramVoiceGender.male,
      number: 3,
      text: 'Kafir adam',
      variants: _twoVariants,
    ),

    // ================= 4) ACEMİ KASAP (geçerken) =================
    const BayramVoiceLine(
      role: BayramVoiceRole.kasap,
      mood: BayramVoiceMood.event,
      gender: BayramVoiceGender.male,
      number: 1,
      text: 'Siz bir de hayvanı görün',
      variants: _twoVariants,
    ),

    // ================= 5) KAÇAN KURBANLIK KOYUN (tekrar eden mee!) =================
    const BayramVoiceLine(
      role: BayramVoiceRole.koyun,
      mood: BayramVoiceMood.event,
      gender: BayramVoiceGender.animal,
      number: 1,
      text: 'Meee! Meee!',
      variants: _twoVariants,
    ),
  ]);

  /// Belirli rol ve durumdaki tüm replikleri döndürür.
  static List<BayramVoiceLine> forRoleAndMood(
    BayramVoiceRole role,
    BayramVoiceMood mood,
  ) {
    return all
        .where((line) => line.role == role && line.mood == mood)
        .toList(growable: false);
  }

  /// Sahnedeki hedef türü ve karakter cinsiyetine uygun ses rolünü döndürür.
  static BayramVoiceRole roleForTarget(
    BayramTargetKind kind,
    BayramCharacterProfile profile,
  ) {
    switch (kind) {
      case BayramTargetKind.imam:
        return BayramVoiceRole.imam;
      case BayramTargetKind.congregant:
      case BayramTargetKind.hurryingMan:
        return profile.isFemale
            ? BayramVoiceRole.cemaatKadin
            : BayramVoiceRole.cemaatErkek;
      case BayramTargetKind.balconyBasket:
      case BayramTargetKind.sidewalkNeighbor:
        return profile.isFemale
            ? BayramVoiceRole.mahalleKadin
            : BayramVoiceRole.mahalleErkek;
    }
  }

  /// Tüm varyant MP3 dosyalarının göreli `AssetSource` yolları (112 dosya).
  static List<String> get allAssetPaths => [
    for (final line in all) ...line.assetPaths,
  ];

  /// Tüm varyant MP3 dosyalarının `assets/...` tam yolları (112 dosya).
  static List<String> get allFullAssetPaths => [
    for (final line in all) ...line.fullAssetPaths,
  ];
}
