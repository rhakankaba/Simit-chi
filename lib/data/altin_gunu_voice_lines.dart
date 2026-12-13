import '../domain/models/altin_gunu_models.dart';

/// Altın Günü bölümündeki konuşma rolleri (yalnızca kadın ve çocuk — erkek ses YOK!).
enum AltinGunuVoiceRole {
  evSahibi('ev_sahibi'),
  teyze('teyze'),
  kayinvalide('kayinvalide'),
  cocuk('cocuk');

  const AltinGunuVoiceRole(this.slug);
  final String slug;
}

/// İsabet (thanks), ıska/sabır dolumu (miss) veya çocukların simit kapması (grab).
enum AltinGunuVoiceMood {
  thanks('thanks'),
  miss('miss'),
  grab('grab');

  const AltinGunuVoiceMood(this.slug);
  final String slug;
}

/// Cinsiyet / yaş grubu etiketi (Altın Günü'nde yalnızca kadın ve çocuk).
enum AltinGunuVoiceGender { female, child }

/// Tek bir Altın Günü konuşma repliği (balon metni + 3 farklı ses varyantı `_a/_b/_c`).
class AltinGunuVoiceLine {
  const AltinGunuVoiceLine({
    required this.role,
    required this.mood,
    required this.gender,
    required this.number,
    required this.text,
    required this.variants,
  });

  final AltinGunuVoiceRole role;
  final AltinGunuVoiceMood mood;
  final AltinGunuVoiceGender gender;
  final int number;
  final String text;
  final List<String> variants;

  String get _paddedNumber => number.toString().padLeft(2, '0');

  /// `audioplayers` `AssetSource` için göreli yollar (`audio/altin_gunu/altin_...`).
  List<String> get assetPaths => [
    for (final v in variants)
      'audio/altin_gunu/altin_${role.slug}_${mood.slug}_${_paddedNumber}_$v.mp3',
  ];

  /// `rootBundle` ve paket içi tam yollar (`assets/audio/altin_gunu/altin_...`).
  List<String> get fullAssetPaths => [for (final p in assetPaths) 'assets/$p'];
}

/// Altın Günü tek merkezli replik ve seslendirme tablosu.
/// Balon metinleri ile seslendirme dosyaları birebir eşleşir.
class AltinGunuVoiceLines {
  AltinGunuVoiceLines._();

  static const List<String> _threeVariants = ['a', 'b', 'c'];

  /// Ev sahibi, teyzeler ve kayınvalide — simit ulaşınca (metinler birebir korunmuştur).
  static const List<String> womanThanksTexts = [
    'Aferin kuzum.',
    'Gel kısır ye evladım.',
    'Böreğin de tadına bak.',
    'Sen kimin oğlusun bakayım?',
    'Maşallah, pek de tatlısın.',
    'Filinti gibi çocuk.',
    'Nazar değmesin ayol.',
    'Çay verin evladıma.',
    'Nazar değmesin sana.',
  ];

  /// Ev sahibi, teyzeler ve kayınvalide — simit ulaşmayınca (metinler birebir korunmuştur).
  static const List<String> womanMissTexts = [
    'Halılarım susam oldu.',
    'Yavaş ol çocuğum.',
    'Mikrop seni!',
    'Geliyo beşkardeş!',
    'Alırım ayağımın altına.',
    'Çaylar dökülecekti.',
    'Evladım, dikkat etsene.',
    'Ellerin temiz mi senin?',
    'Börekler düştü.',
  ];

  /// Çocuklar simidi kapıp kaçınca (metinler birebir korunmuştur).
  static const List<String> childGrabTexts = [
    'Alıp kaçtım bile!',
    'Bu benim hakkım!',
  ];

  static final List<AltinGunuVoiceLine> all =
      List<AltinGunuVoiceLine>.unmodifiable([
        for (final role in const [
          AltinGunuVoiceRole.evSahibi,
          AltinGunuVoiceRole.teyze,
          AltinGunuVoiceRole.kayinvalide,
        ]) ...[
          for (var i = 0; i < womanThanksTexts.length; i++)
            AltinGunuVoiceLine(
              role: role,
              mood: AltinGunuVoiceMood.thanks,
              gender: AltinGunuVoiceGender.female,
              number: i + 1,
              text: womanThanksTexts[i],
              variants: _threeVariants,
            ),
          for (var i = 0; i < womanMissTexts.length; i++)
            AltinGunuVoiceLine(
              role: role,
              mood: AltinGunuVoiceMood.miss,
              gender: AltinGunuVoiceGender.female,
              number: i + 1,
              text: womanMissTexts[i],
              variants: _threeVariants,
            ),
        ],
        for (var i = 0; i < childGrabTexts.length; i++)
          AltinGunuVoiceLine(
            role: AltinGunuVoiceRole.cocuk,
            mood: AltinGunuVoiceMood.grab,
            gender: AltinGunuVoiceGender.child,
            number: i + 1,
            text: childGrabTexts[i],
            variants: _threeVariants,
          ),
      ]);

  static List<AltinGunuVoiceLine> forRoleAndMood(
    AltinGunuVoiceRole role,
    AltinGunuVoiceMood mood,
  ) {
    return all
        .where((line) => line.role == role && line.mood == mood)
        .toList(growable: false);
  }

  /// Sahnedeki hedef türüne uygun ses rolünü döndürür (yalnızca kadın rolleri).
  static AltinGunuVoiceRole roleForTarget(AltinGunuTargetKind kind) {
    switch (kind) {
      case AltinGunuTargetKind.host:
        return AltinGunuVoiceRole.evSahibi;
      case AltinGunuTargetKind.motherInLaw:
        return AltinGunuVoiceRole.kayinvalide;
      case AltinGunuTargetKind.teyze:
      case AltinGunuTargetKind.youngWoman:
      case AltinGunuTargetKind.dancingTeyze:
        return AltinGunuVoiceRole.teyze;
    }
  }

  /// Tüm varyant MP3 dosyalarının göreli `AssetSource` yolları (168 dosya).
  static List<String> get allAssetPaths => [
    for (final line in all) ...line.assetPaths,
  ];

  /// Tüm varyant MP3 dosyalarının `assets/...` tam yolları (168 dosya).
  static List<String> get allFullAssetPaths => [
    for (final line in all) ...line.fullAssetPaths,
  ];
}
