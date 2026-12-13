import '../domain/models/mahalle_maci_models.dart';

/// Mahalle Maçı konuşma rolleri (dosya adlandırma kurallarıyla birebir eşleşir).
enum MahalleMaciVoiceRole {
  oyuncu('oyuncu'),
  kaleci('kaleci'),
  bakkal('bakkal'),
  teyze('teyze'),
  abi('abi');

  const MahalleMaciVoiceRole(this.slug);
  final String slug;
}

/// İsabet (thanks), ıska/sabır dolumu (miss) veya Mahalle Abisi geçişi (obstacle).
enum MahalleMaciVoiceMood {
  thanks('thanks'),
  miss('miss'),
  obstacle('obstacle');

  const MahalleMaciVoiceMood(this.slug);
  final String slug;
}

/// Cinsiyet / yaş grubu etiketi (cinsiyet eşleşmesi kesin!).
enum MahalleMaciVoiceGender { child, male, female }

/// Tek bir Mahalle Maçı konuşma repliği (balon metni + 3 farklı ses varyantı `_a/_b/_c`).
class MahalleMaciVoiceLine {
  const MahalleMaciVoiceLine({
    required this.role,
    required this.mood,
    required this.gender,
    required this.number,
    required this.text,
    required this.variants,
  });

  final MahalleMaciVoiceRole role;
  final MahalleMaciVoiceMood mood;
  final MahalleMaciVoiceGender gender;
  final int number;
  final String text;
  final List<String> variants;

  String get _paddedNumber => number.toString().padLeft(2, '0');

  /// `audioplayers` `AssetSource` için göreli yollar (`audio/mahalle_maci/mahalle_...`).
  List<String> get assetPaths => [
    for (final v in variants)
      'audio/mahalle_maci/mahalle_${role.slug}_${mood.slug}_${_paddedNumber}_$v.mp3',
  ];

  /// `rootBundle` ve paket içi tam yollar (`assets/audio/mahalle_maci/mahalle_...`).
  List<String> get fullAssetPaths => [for (final p in assetPaths) 'assets/$p'];
}

/// Mahalle Maçı tek merkezli replik ve seslendirme tablosu.
/// Tüm metinler kullanıcı tarafından verilen hâliyle birebir korunmuştur.
class MahalleMaciVoiceLines {
  MahalleMaciVoiceLines._();

  static const List<String> _threeVariants = ['a', 'b', 'c'];

  /// Oynayan çocuklar, seyirci çocuklar ve top getiren çocuk — simit ulaşınca (10 replik).
  static const List<String> oyuncuThanksTexts = [
    'Tam isabet.',
    'Muz orta kestin.',
    'Adrese teslim.',
    'Abi, 10 numarasın!',
    'Seni takıma aldık!',
    'Simit varken maç durur!',
    'İşte bu gol!',
    'Raket gibi elin var.',
    'Koordinat mı girdin?',
    'Eline sağlık.',
  ];

  /// Oynayan çocuklar, seyirci çocuklar ve top getiren çocuk — simit ulaşmayınca (9 replik).
  static const List<String> oyuncuMissTexts = [
    'Iskaladın abi!',
    'Hakem, faul!',
    'Çaylak gibi atıyorsun!',
    'Yine mi top ayağa geldi?',
    'Kör müsün?',
    'Gözler bozuk sanırım.',
    'Ofsayt!',
    'Büyüyünce dövcem seni.',
    'Bomba atsaydın!',
  ];

  /// Kaleci çocuklar — simit ulaşınca (5 replik).
  static const List<String> kaleciThanksTexts = [
    'Gol değil, simit yerim.',
    'Bunu da kurtardım.',
    'Panter gibiyim.',
    'Benden kaçmaz.',
    'Elimden kurtulamaz.',
  ];

  /// Kaleci çocuklar — simit ulaşmayınca (4 replik).
  static const List<String> kaleciMissTexts = [
    'Simitle gol atılmaz.',
    'Çatala astın.',
    'Bu sayılmaz.',
    'Top olsa kurtarırdım.',
  ];

  /// Bakkal Amca (erkek, yaşlı) — simit ulaşınca (3 replik).
  static const List<String> bakkalThanksTexts = [
    'Eline sağlık paşam.',
    'Çay da hazır.',
    'Sağ ol güzelim.',
  ];

  /// Bakkal Amca (erkek, yaşlı) — simit ulaşmayınca (3 replik).
  static const List<String> bakkalMissTexts = [
    'Keserim topunuzu!',
    'Vitrine gelecekti!',
    'Başka yerde oynayın topunuzu!',
  ];

  /// Balkondaki Teyze (kadın) — simit ulaşınca (3 replik).
  static const List<String> teyzeThanksTexts = [
    'Eline sağlık yavrum.',
    'Terli terli su içmeyin.',
    'Simitten sonra eve gelin.',
  ];

  /// Balkondaki Teyze (kadın) — simit ulaşmayınca (3 replik).
  static const List<String> teyzeMissTexts = [
    'Çabuk eve!',
    'Ezan okundu, neredesiniz?',
    'Cam kırılacaktı!',
  ];

  /// Mahalle Abisi (engel; yalnızca sahadan geçerken, 1 replik).
  static const MahalleMaciVoiceLine abiObstacleLine = MahalleMaciVoiceLine(
    role: MahalleMaciVoiceRole.abi,
    mood: MahalleMaciVoiceMood.obstacle,
    gender: MahalleMaciVoiceGender.male,
    number: 1,
    text: 'At bakayım abinin kıllı göğsüne!',
    variants: _threeVariants,
  );

  static final List<MahalleMaciVoiceLine> all =
      List<MahalleMaciVoiceLine>.unmodifiable([
        for (var i = 0; i < oyuncuThanksTexts.length; i++)
          MahalleMaciVoiceLine(
            role: MahalleMaciVoiceRole.oyuncu,
            mood: MahalleMaciVoiceMood.thanks,
            gender: MahalleMaciVoiceGender.child,
            number: i + 1,
            text: oyuncuThanksTexts[i],
            variants: _threeVariants,
          ),
        for (var i = 0; i < oyuncuMissTexts.length; i++)
          MahalleMaciVoiceLine(
            role: MahalleMaciVoiceRole.oyuncu,
            mood: MahalleMaciVoiceMood.miss,
            gender: MahalleMaciVoiceGender.child,
            number: i + 1,
            text: oyuncuMissTexts[i],
            variants: _threeVariants,
          ),
        for (var i = 0; i < kaleciThanksTexts.length; i++)
          MahalleMaciVoiceLine(
            role: MahalleMaciVoiceRole.kaleci,
            mood: MahalleMaciVoiceMood.thanks,
            gender: MahalleMaciVoiceGender.child,
            number: i + 1,
            text: kaleciThanksTexts[i],
            variants: _threeVariants,
          ),
        for (var i = 0; i < kaleciMissTexts.length; i++)
          MahalleMaciVoiceLine(
            role: MahalleMaciVoiceRole.kaleci,
            mood: MahalleMaciVoiceMood.miss,
            gender: MahalleMaciVoiceGender.child,
            number: i + 1,
            text: kaleciMissTexts[i],
            variants: _threeVariants,
          ),
        for (var i = 0; i < bakkalThanksTexts.length; i++)
          MahalleMaciVoiceLine(
            role: MahalleMaciVoiceRole.bakkal,
            mood: MahalleMaciVoiceMood.thanks,
            gender: MahalleMaciVoiceGender.male,
            number: i + 1,
            text: bakkalThanksTexts[i],
            variants: _threeVariants,
          ),
        for (var i = 0; i < bakkalMissTexts.length; i++)
          MahalleMaciVoiceLine(
            role: MahalleMaciVoiceRole.bakkal,
            mood: MahalleMaciVoiceMood.miss,
            gender: MahalleMaciVoiceGender.male,
            number: i + 1,
            text: bakkalMissTexts[i],
            variants: _threeVariants,
          ),
        for (var i = 0; i < teyzeThanksTexts.length; i++)
          MahalleMaciVoiceLine(
            role: MahalleMaciVoiceRole.teyze,
            mood: MahalleMaciVoiceMood.thanks,
            gender: MahalleMaciVoiceGender.female,
            number: i + 1,
            text: teyzeThanksTexts[i],
            variants: _threeVariants,
          ),
        for (var i = 0; i < teyzeMissTexts.length; i++)
          MahalleMaciVoiceLine(
            role: MahalleMaciVoiceRole.teyze,
            mood: MahalleMaciVoiceMood.miss,
            gender: MahalleMaciVoiceGender.female,
            number: i + 1,
            text: teyzeMissTexts[i],
            variants: _threeVariants,
          ),
        abiObstacleLine,
      ]);

  static List<MahalleMaciVoiceLine> forRoleAndMood(
    MahalleMaciVoiceRole role,
    MahalleMaciVoiceMood mood,
  ) {
    return all
        .where((line) => line.role == role && line.mood == mood)
        .toList(growable: false);
  }

  /// Seyirci çocuklar ve top getiren çocuk da OYUNCU replik havuzunu kullanır.
  static MahalleMaciVoiceRole roleForTarget(MahalleTargetKind kind) {
    switch (kind) {
      case MahalleTargetKind.playingKid:
      case MahalleTargetKind.spectatorKid:
      case MahalleTargetKind.ballRetriever:
        return MahalleMaciVoiceRole.oyuncu;
      case MahalleTargetKind.goalkeeper:
        return MahalleMaciVoiceRole.kaleci;
      case MahalleTargetKind.bakkalAmca:
        return MahalleMaciVoiceRole.bakkal;
      case MahalleTargetKind.balconyAuntie:
        return MahalleMaciVoiceRole.teyze;
    }
  }

  /// Tüm varyant MP3 dosyalarının göreli `AssetSource` yolları (41 × 3 = 123 dosya).
  static List<String> get allAssetPaths => [
    for (final line in all) ...line.assetPaths,
  ];

  /// Tüm varyant MP3 dosyalarının `assets/...` tam yolları (123 dosya).
  static List<String> get allFullAssetPaths => [
    for (final line in all) ...line.fullAssetPaths,
  ];
}
