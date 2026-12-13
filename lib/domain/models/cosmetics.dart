import 'package:flutter/material.dart';

/// Yıldızlarla açılan simitçi kıyafeti (yelek) seçeneği.
class SimitciOutfit {
  const SimitciOutfit({
    required this.id,
    required this.name,
    required this.requiredStars,
    required this.vestColor,
    required this.accentColor,
  });

  final String id;
  final String name;
  final int requiredStars;
  final Color vestColor;
  final Color accentColor;
}

/// Yıldızlarla açılan simit tepsisi seçeneği.
class SimitTrayStyle {
  const SimitTrayStyle({
    required this.id,
    required this.name,
    required this.requiredStars,
    required this.fillColor,
    required this.rimColor,
  });

  final String id;
  final String name;
  final int requiredStars;
  final Color fillColor;
  final Color rimColor;
}

/// Yıldızlarla açılan kıraathane dekoru seçeneği.
class KiraathaneDecor {
  const KiraathaneDecor({
    required this.id,
    required this.name,
    required this.requiredStars,
    required this.wallColor,
    required this.signText,
    required this.hasStove,
    required this.hasChampionBanner,
  });

  final String id;
  final String name;
  final int requiredStars;
  final Color wallColor;
  final String signText;
  final bool hasStove;
  final bool hasChampionBanner;
}

/// Oyuncunun aktif seçili kozmetik dizilimi.
class CosmeticLoadout {
  const CosmeticLoadout({
    required this.outfit,
    required this.tray,
    required this.decor,
  });

  final SimitciOutfit outfit;
  final SimitTrayStyle tray;
  final KiraathaneDecor decor;

  static const CosmeticLoadout defaultLoadout = CosmeticLoadout(
    outfit: CosmeticsCatalog.classicBurgundy,
    tray: CosmeticsCatalog.woodTray,
    decor: CosmeticsCatalog.classicDecor,
  );
}

/// Toplanan toplam yıldızlara göre açılan tüm kozmetik katalogları.
class CosmeticsCatalog {
  CosmeticsCatalog._();

  static const SimitciOutfit classicBurgundy = SimitciOutfit(
    id: 'outfit_burgundy',
    name: 'Klasik Bordo Yelek',
    requiredStars: 0,
    vestColor: Color(0xFF991B1B),
    accentColor: Color(0xFFFDE68A),
  );

  static const SimitciOutfit navyVest = SimitciOutfit(
    id: 'outfit_navy',
    name: 'Lacivert Kasketli',
    requiredStars: 6,
    vestColor: Color(0xFF1E3A8A),
    accentColor: Color(0xFF93C5FD),
  );

  static const SimitciOutfit masterGold = SimitciOutfit(
    id: 'outfit_gold',
    name: 'Altın Nakışlı Usta',
    requiredStars: 15,
    vestColor: Color(0xFFB45309),
    accentColor: Color(0xFFFEF08A),
  );

  static const List<SimitciOutfit> outfits = [
    classicBurgundy,
    navyVest,
    masterGold,
  ];

  static const SimitTrayStyle woodTray = SimitTrayStyle(
    id: 'tray_wood',
    name: 'Klasik Ahşap Tepsi',
    requiredStars: 0,
    fillColor: Color(0xFF92400E),
    rimColor: Color(0xFFF59E0B),
  );

  static const SimitTrayStyle copperTray = SimitTrayStyle(
    id: 'tray_copper',
    name: 'Dövme Bakır Tepsi',
    requiredStars: 9,
    fillColor: Color(0xFFB45309),
    rimColor: Color(0xFFFDBA74),
  );

  static const SimitTrayStyle goldenTray = SimitTrayStyle(
    id: 'tray_gold',
    name: 'Altın Usta Tepsisi',
    requiredStars: 21,
    fillColor: Color(0xFFD97706),
    rimColor: Color(0xFFFEF08A),
  );

  static const List<SimitTrayStyle> trays = [woodTray, copperTray, goldenTray];

  static const KiraathaneDecor classicDecor = KiraathaneDecor(
    id: 'decor_classic',
    name: 'Klasik Mahalle Kahvesi',
    requiredStars: 0,
    wallColor: Color(0xFFE7D7BE),
    signText: 'VERESİYE TEKLİF ETMEYİNİZ',
    hasStove: false,
    hasChampionBanner: false,
  );

  static const KiraathaneDecor winterStove = KiraathaneDecor(
    id: 'decor_stove',
    name: 'Kış Sobası & Kestane',
    requiredStars: 12,
    wallColor: Color(0xFFE5CFAF),
    signText: 'SOBA YANIYOR · ÇAY TAZE',
    hasStove: true,
    hasChampionBanner: false,
  );

  static const KiraathaneDecor championHall = KiraathaneDecor(
    id: 'decor_champion',
    name: 'Şampiyonlar Lokali',
    requiredStars: 24,
    wallColor: Color(0xFFF1E3C6),
    signText: 'MAHALLE SİMİT ŞAMPİYONU',
    hasStove: true,
    hasChampionBanner: true,
  );

  static const List<KiraathaneDecor> decors = [
    classicDecor,
    winterStove,
    championHall,
  ];

  static SimitciOutfit outfitById(String id) =>
      outfits.firstWhere((o) => o.id == id, orElse: () => classicBurgundy);

  static SimitTrayStyle trayById(String id) =>
      trays.firstWhere((t) => t.id == id, orElse: () => woodTray);

  static KiraathaneDecor decorById(String id) =>
      decors.firstWhere((d) => d.id == id, orElse: () => classicDecor);
}
