import 'package:flutter/material.dart';

/// Bıyık tipleri — klasik Türk kıraathane kültürü detayları.
enum MustacheStyle { pala, thick, trimmed }

/// Kıraathaneye gelen emekli amca arketipleri.
/// Her amcanın çay içme süresi, görünümü ve replikleri farklıdır.
class UncleArchetype {
  const UncleArchetype({
    required this.id,
    required this.name,
    required this.title,
    required this.teaDurationSeconds,
    required this.basePoints,
    required this.vestColor,
    required this.shirtColor,
    required this.skinColor,
    required this.mustacheStyle,
    required this.mustacheColor,
    required this.hasKasket,
    this.kasketColor = const Color(0xFF4B5563),
    required this.hasGlasses,
    required this.hasTespih,
    required this.hasNewspaper,
    this.isMuhtar = false,
    required this.urgentLines,
    required this.happyLines,
    required this.sadLines,
  });

  final String id;
  final String name;
  final String title;
  final double teaDurationSeconds;
  final int basePoints;
  final Color vestColor;
  final Color shirtColor;
  final Color skinColor;
  final MustacheStyle mustacheStyle;
  final Color mustacheColor;
  final bool hasKasket;
  final Color kasketColor;
  final bool hasGlasses;
  final bool hasTespih;
  final bool hasNewspaper;
  final bool isMuhtar;
  final List<String> urgentLines;
  final List<String> happyLines;
  final List<String> sadLines;
}

/// Oyundaki 4 emekli amca tipi.
class UncleCatalog {
  UncleCatalog._();

  static const UncleArchetype hayri = UncleArchetype(
    id: 'hayri',
    name: 'Hayri Amca',
    title: 'Hüptürükçü (Çok Hızlı)',
    teaDurationSeconds: 8.5,
    basePoints: 150,
    vestColor: Color(0xFF8F2424),
    shirtColor: Color(0xFFF5EFE6),
    skinColor: Color(0xFFE8B996),
    mustacheStyle: MustacheStyle.thick,
    mustacheColor: Color(0xFFF3F4F6),
    hasKasket: true,
    kasketColor: Color(0xFF4B5563),
    hasGlasses: false,
    hasTespih: false,
    hasNewspaper: false,
    urgentLines: ['Yeğenim çay bitiyor!', 'Hoop simitçi!', 'Hızlı ol evlat!'],
    happyLines: ['Eyvallah yeğenim!', 'Tam zamanında!', 'Oh mis gibi!'],
    sadLines: ['Çay bitti gitti...', 'Kuru kuru içtik...'],
  );

  static const UncleArchetype sukru = UncleArchetype(
    id: 'sukru',
    name: 'Şükrü Amca',
    title: 'Demli Çaycı (Hızlı)',
    teaDurationSeconds: 10.5,
    basePoints: 130,
    vestColor: Color(0xFF1F5E3B),
    shirtColor: Color(0xFFE9ECEF),
    skinColor: Color(0xFFE5B28B),
    mustacheStyle: MustacheStyle.pala,
    mustacheColor: Color(0xFFE5E7EB),
    hasKasket: false,
    hasGlasses: false,
    hasTespih: false,
    hasNewspaper: false,
    urgentLines: ['Simit nerede kaldı?', 'Çay soğuyacak!', 'Buraya evladım!'],
    happyLines: ['Çıtır çıtır maşallah!', 'Eline sağlık!', 'Süper oldu!'],
    sadLines: ['Soğudu gitti çay...', 'Geç kaldın yeğen...'],
  );

  static const UncleArchetype kemal = UncleArchetype(
    id: 'kemal',
    name: 'Kemal Amca',
    title: 'Gazeteci (Orta Tempo)',
    teaDurationSeconds: 13.0,
    basePoints: 100,
    vestColor: Color(0xFF1E3A5F),
    shirtColor: Color(0xFFF8F9FA),
    skinColor: Color(0xFFECC19C),
    mustacheStyle: MustacheStyle.trimmed,
    mustacheColor: Color(0xFFD1D5DB),
    hasKasket: false,
    hasGlasses: true,
    hasTespih: false,
    hasNewspaper: true,
    urgentLines: ['Oğlum bir simit!', 'Çay azaldı bak!', 'Bana da at evlat!'],
    happyLines: ['Sağ olasın delikanlı!', 'Ağzımız tatlandı!', 'Çok iyi!'],
    sadLines: ['Nasip değilmiş...', 'Bir dahakine artık...'],
  );

  static const UncleArchetype riza = UncleArchetype(
    id: 'riza',
    name: 'Rıza Amca',
    title: 'Tespihli (Keyifli Yavaş)',
    teaDurationSeconds: 16.0,
    basePoints: 100,
    vestColor: Color(0xFF6B4226),
    shirtColor: Color(0xFFF4ECD8),
    skinColor: Color(0xFFE2AD84),
    mustacheStyle: MustacheStyle.pala,
    mustacheColor: Color(0xFFF9FAFB),
    hasKasket: false,
    hasGlasses: false,
    hasTespih: true,
    hasNewspaper: false,
    urgentLines: ['Evlat son yudum!', 'Yetişir mi simit?', 'Hadi aslanım!'],
    happyLines: ['Bereket versin!', 'Allah razı olsun!', 'Oh be dünya varmış!'],
    sadLines: ['Çay bitti be evlat...', 'Yarım kaldı keyfimiz...'],
  );

  /// Özel Olay: Muhtar Ziyareti — yüksek puan verir ve diğer masalara çay tazeler!
  static const UncleArchetype muhtar = UncleArchetype(
    id: 'muhtar',
    name: 'Muhtar Amca',
    title: 'Mahalle Muhtarı (VIP İkram)',
    teaDurationSeconds: 11.5,
    basePoints: 300,
    vestColor: Color(0xFF1F2937),
    shirtColor: Color(0xFFFFFFFF),
    skinColor: Color(0xFFE9BA96),
    mustacheStyle: MustacheStyle.pala,
    mustacheColor: Color(0xFFF3F4F6),
    hasKasket: false,
    hasGlasses: true,
    hasTespih: false,
    hasNewspaper: false,
    isMuhtar: true,
    urgentLines: ['Evlat muhtar bekliyor!', 'Mühür soğumadan simit!'],
    happyLines: ['Muhtar\'dan herkese çay!', 'Aferin mahallenin gururu!'],
    sadLines: ['Muhtarı boş gönderdin...'],
  );

  static const List<UncleArchetype> all = [hayri, sukru, kemal, riza];
}
