import '../domain/models/piknik_models.dart';

/// Piknik bölümündeki sesli karakter rolleri.
/// Dosya adları kuralı gereği slug'lar yalnızca [a-z0-9_] içerir.
enum PiknikVoiceRole {
  eniste('enisete'),
  sofraKadin('sofra_kadin'),
  sofraErkek('sofra_erkek'),
  cocuk('cocuk'),
  hamak('hamak');

  const PiknikVoiceRole(this.slug);
  final String slug;
}

/// İsabet (thanks) veya ıska/sabır dolumu (miss) replik durumu.
enum PiknikVoiceMood {
  thanks('thanks'),
  miss('miss');

  const PiknikVoiceMood(this.slug);
  final String slug;
}

/// Karakter ve seslendirme cinsiyet etiketi.
enum PiknikVoiceGender { male, female, child }

/// Tek bir piknik konuşma repliği (balon yazısı + 2 veya 3 varyantlı ses dosyaları).
class PiknikVoiceLine {
  const PiknikVoiceLine({
    required this.role,
    required this.mood,
    required this.gender,
    required this.number,
    required this.text,
    required this.variants,
  });

  final PiknikVoiceRole role;
  final PiknikVoiceMood mood;
  final PiknikVoiceGender gender;
  final int number;
  final String text;
  final List<String> variants;

  String get _paddedNumber => number.toString().padLeft(2, '0');

  /// `audioplayers` `AssetSource` için göreli yollar (`audio/piknik/...`).
  List<String> get assetPaths => [
    for (final v in variants)
      'audio/piknik/piknik_${role.slug}_${mood.slug}_${_paddedNumber}_$v.mp3',
  ];

  /// `rootBundle` ve paket içi tam yollar (`assets/audio/piknik/...`).
  List<String> get fullAssetPaths => [for (final p in assetPaths) 'assets/$p'];
}

/// Göl Kenarı Pikniği tek merkezli replik ve seslendirme tablosu.
/// Balon metinleri ile seslendirme dosyaları her zaman birebir eşleşir.
class PiknikVoiceLines {
  PiknikVoiceLines._();

  static const List<String> _twoVariants = ['a', 'b'];
  static const List<String> _threeVariants = ['a', 'b', 'c'];

  static const List<PiknikVoiceLine> all = [
    // ================= A) MANGALDAKİ ENİŞTE (erkek, kalın-gür) =================
    PiknikVoiceLine(
      role: PiknikVoiceRole.eniste,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 1,
      text: 'Köfteler hazır!',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.eniste,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 2,
      text: 'Sana da ayırdım koçum.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.eniste,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 3,
      text: 'Al bir kanat, bir yerin şişmesin.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.eniste,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 1,
      text: 'Mangalı devireceksin!',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.eniste,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 2,
      text: 'Közleri dağıttın!',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.eniste,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 3,
      text: 'Dikkat et be gülüm.',
      variants: _twoVariants,
    ),

    // ================= B1) SOFRADAKİ KADINLAR =================
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraKadin,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.female,
      number: 1,
      text: 'Maşallah sana.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraKadin,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.female,
      number: 2,
      text: 'Gel bir çay iç.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraKadin,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.female,
      number: 3,
      text: 'Çaya yetiştirdin.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraKadin,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.female,
      number: 4,
      text: 'Peynirler de benden.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraKadin,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.female,
      number: 1,
      text: 'Ayranı döktün!',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraKadin,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.female,
      number: 2,
      text: 'Salatanın içine düştü!',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraKadin,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.female,
      number: 3,
      text: 'Ezelin annesi daha iyi atar.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraKadin,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.female,
      number: 4,
      text: 'Çaylar döküldü!',
      variants: _twoVariants,
    ),

    // ================= B2) SOFRADAKİ ERKEKLER =================
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraErkek,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 1,
      text: 'Çaya yetiştirdin.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraErkek,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 2,
      text: 'Eline sağlık delikanlı.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraErkek,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 3,
      text: 'Bravo yiğido.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraErkek,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 4,
      text: 'İyisin hemşerim.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraErkek,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 5,
      text: 'Mangal öncesi iyi oldu.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraErkek,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 1,
      text: 'Ayranı döktün!',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraErkek,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 2,
      text: 'Dikkat et hergele!',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.sofraErkek,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 3,
      text: 'Kafama geldi!',
      variants: _twoVariants,
    ),

    // ================= C) TOP OYNAYAN ÇOCUKLAR (3 varyant: a, b, c) =================
    PiknikVoiceLine(
      role: PiknikVoiceRole.cocuk,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.child,
      number: 1,
      text: 'Abi, 10 numarasın!',
      variants: _threeVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.cocuk,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.child,
      number: 2,
      text: 'Simidin olayım, at beni!',
      variants: _threeVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.cocuk,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.child,
      number: 3,
      text: 'İşte bu gol!',
      variants: _threeVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.cocuk,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.child,
      number: 4,
      text: 'Teknik baya iyi.',
      variants: _threeVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.cocuk,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.child,
      number: 1,
      text: 'Iskaladın!',
      variants: _threeVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.cocuk,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.child,
      number: 2,
      text: 'Ben daha iyi atarım.',
      variants: _threeVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.cocuk,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.child,
      number: 3,
      text: 'Kol bozuk.',
      variants: _threeVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.cocuk,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.child,
      number: 4,
      text: 'Şerefinle limon sat.',
      variants: _threeVariants,
    ),

    // ================= D) HAMAKTAKİ DAYI (erkek, yaşlı, rahat/uykulu) =================
    PiknikVoiceLine(
      role: PiknikVoiceRole.hamak,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 1,
      text: 'Beni bile tutturdun.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.hamak,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 2,
      text: 'Sallanırken nasıl yakaladın?',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.hamak,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 3,
      text: 'Tebrik ederim yeğenim.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.hamak,
      mood: PiknikVoiceMood.thanks,
      gender: PiknikVoiceGender.male,
      number: 4,
      text: 'Bu çocuk birisi mi?',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.hamak,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 1,
      text: 'Frizbi mi atıyorsun?',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.hamak,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 2,
      text: 'Fizik bilgin hiç yok.',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.hamak,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 3,
      text: 'İşteki ilk günün mü?',
      variants: _twoVariants,
    ),
    PiknikVoiceLine(
      role: PiknikVoiceRole.hamak,
      mood: PiknikVoiceMood.miss,
      gender: PiknikVoiceGender.male,
      number: 4,
      text: 'Çarpılırsın bak.',
      variants: _twoVariants,
    ),
  ];

  /// Belirli rol ve durumdaki tüm replikleri döndürür.
  static List<PiknikVoiceLine> forRoleAndMood(
    PiknikVoiceRole role,
    PiknikVoiceMood mood,
  ) {
    return all
        .where((line) => line.role == role && line.mood == mood)
        .toList(growable: false);
  }

  /// Sahnedeki hedef türü ve karakter cinsiyetine uygun ses rolünü döndürür.
  static PiknikVoiceRole roleForTarget(
    PiknikTargetKind kind,
    PiknikCharacterProfile profile,
  ) {
    switch (kind) {
      case PiknikTargetKind.eniste:
        return PiknikVoiceRole.eniste;
      case PiknikTargetKind.teyze:
        return PiknikVoiceRole.sofraKadin;
      case PiknikTargetKind.blanketGuest:
        return profile.isFemale
            ? PiknikVoiceRole.sofraKadin
            : PiknikVoiceRole.sofraErkek;
      case PiknikTargetKind.hammockUncle:
        return PiknikVoiceRole.hamak;
      case PiknikTargetKind.playingChild:
        return PiknikVoiceRole.cocuk;
    }
  }

  /// Tüm varyant MP3 dosyalarının göreli `AssetSource` yolları (84 dosya).
  static List<String> get allAssetPaths => [
    for (final line in all) ...line.assetPaths,
  ];

  /// Tüm varyant MP3 dosyalarının `assets/...` tam yolları (84 dosya).
  static List<String> get allFullAssetPaths => [
    for (final line in all) ...line.fullAssetPaths,
  ];
}
