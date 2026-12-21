import 'dart:math';

import 'package:flutter/material.dart';

/// Hamam'daki "SABUNA BASTIN!" uyarısını temel alan, her engel için ayrı renkli,
/// kalın çerçeveli, hafif sallanan/nabızlı dikkat çekici pankart teması.
enum ObstacleAlertAccent { bubbles, sparks, stripes, stars, clouds }

class ObstacleAlertTheme {
  const ObstacleAlertTheme({
    required this.topColor,
    required this.bottomColor,
    required this.borderColor,
    required this.titleColor,
    this.subtitleColor = Colors.white,
    required this.outlineColor,
    this.accentColor = Colors.white,
    this.accent = ObstacleAlertAccent.sparks,
  });

  final Color topColor;
  final Color bottomColor;
  final Color borderColor;
  final Color titleColor;
  final Color subtitleColor;
  final Color outlineColor;
  final Color accentColor;
  final ObstacleAlertAccent accent;

  // --- KIRAATHANE ---
  /// Pervane esintisi — canlı gök mavisi
  static const fanGust = ObstacleAlertTheme(
    topColor: Color(0xFF0284C7),
    bottomColor: Color(0xFF0369A1),
    borderColor: Color(0xFF7DD3FC),
    titleColor: Color(0xFFE0F2FE),
    outlineColor: Color(0xFF082F49),
    accentColor: Color(0xFFBAE6FD),
    accent: ObstacleAlertAccent.clouds,
  );

  /// Masaya zıplayan kedi — canlı altın kehribar
  static const tableCat = ObstacleAlertTheme(
    topColor: Color(0xFFD97706),
    bottomColor: Color(0xFF92400E),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF451A03),
    accentColor: Color(0xFFFEF3C7),
    accent: ObstacleAlertAccent.sparks,
  );

  // --- KADIKÖY-BEŞİKTAŞ VAPURU ---
  /// Olta uyarısı — parlak al kırmızı
  static const fishingRod = ObstacleAlertTheme(
    topColor: Color(0xFFDC2626),
    bottomColor: Color(0xFF991B1B),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF450A0A),
    accentColor: Color(0xFFFCA5A5),
    accent: ObstacleAlertAccent.sparks,
  );

  /// Rakip Çift — canlı pembe / gül kırmızısı
  static const rivalCouple = ObstacleAlertTheme(
    topColor: Color(0xFFE11D48),
    bottomColor: Color(0xFF9F1239),
    borderColor: Color(0xFFFBCFE8),
    titleColor: Color(0xFFFFF1F2),
    outlineColor: Color(0xFF4C0519),
    accentColor: Color(0xFFFDA4AF),
    accent: ObstacleAlertAccent.stars,
  );

  /// Güverte kedisi — parlak mandalina turuncusu
  static const deckCat = ObstacleAlertTheme(
    topColor: Color(0xFFEA580C),
    bottomColor: Color(0xFF9A3412),
    borderColor: Color(0xFFFED7AA),
    titleColor: Color(0xFFFFEDD5),
    outlineColor: Color(0xFF431407),
    accentColor: Color(0xFFFDBA74),
    accent: ObstacleAlertAccent.sparks,
  );

  /// Boğaz sisi & Köprü gölgesi — derin çivit / mor-mavi
  static const bosphorusFog = ObstacleAlertTheme(
    topColor: Color(0xFF4F46E5),
    bottomColor: Color(0xFF312E81),
    borderColor: Color(0xFFC7D2FE),
    titleColor: Color(0xFFE0E7FF),
    outlineColor: Color(0xFF1E1B4B),
    accentColor: Color(0xFFA5B4FC),
    accent: ObstacleAlertAccent.clouds,
  );

  /// Karşıdan geçen vapur dalgası — parlak deniz turkuazı
  static const passingFerry = ObstacleAlertTheme(
    topColor: Color(0xFF0D9488),
    bottomColor: Color(0xFF115E59),
    borderColor: Color(0xFF99F6E4),
    titleColor: Color(0xFFCCFBF1),
    outlineColor: Color(0xFF042F2E),
    accentColor: Color(0xFF5EEAD4),
    accent: ObstacleAlertAccent.bubbles,
  );

  // --- SEMT PAZARI ---
  /// Zabıta — lacivert & sarı siren çerçeve
  static const zabita = ObstacleAlertTheme(
    topColor: Color(0xFF1D4ED8),
    bottomColor: Color(0xFF1E3A8A),
    borderColor: Color(0xFFFACC15),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF172554),
    accentColor: Color(0xFF93C5FD),
    accent: ObstacleAlertAccent.stripes,
  );

  /// Sokak çocuğu — ateş turuncusu
  static const streetKid = ObstacleAlertTheme(
    topColor: Color(0xFFF97316),
    bottomColor: Color(0xFFC2410C),
    borderColor: Color(0xFFFEF08A),
    titleColor: Color(0xFFFFFBEB),
    outlineColor: Color(0xFF431407),
    accentColor: Color(0xFFFDE047),
    accent: ObstacleAlertAccent.sparks,
  );

  /// Pazar rüzgârı — canlı camgöbeği
  static const pazarWind = ObstacleAlertTheme(
    topColor: Color(0xFF0891B2),
    bottomColor: Color(0xFF155E75),
    borderColor: Color(0xFF67E8F9),
    titleColor: Color(0xFFCFFAFE),
    outlineColor: Color(0xFF083344),
    accentColor: Color(0xFFA5F3FC),
    accent: ObstacleAlertAccent.clouds,
  );

  /// Bonus Pazar Kedisi (+1 can) — sıcak pembe-kehribar + yıldız çerçevesi
  static const pazarCat = ObstacleAlertTheme(
    topColor: Color(0xFFDB2777),
    bottomColor: Color(0xFF9D174D),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFFFBEB),
    outlineColor: Color(0xFF500724),
    accentColor: Color(0xFFFBCFE8),
    accent: ObstacleAlertAccent.stars,
  );

  // --- TÜRK HAMAMI ---
  /// Yerde sabun uyarısı — koyu fuşya pembe
  static const soapWarning = ObstacleAlertTheme(
    topColor: Color(0xFFDB2777),
    bottomColor: Color(0xFF831843),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF4C0519),
    accentColor: Color(0xFFFBCFE8),
    accent: ObstacleAlertAccent.bubbles,
  );

  /// Sabuna bastın! — orijinal turuncu-kırmızı + sarı çerçeve + köpükler
  static const soapSlip = ObstacleAlertTheme(
    topColor: Color(0xFFEA580C),
    bottomColor: Color(0xFFDC2626),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF450A0A),
    accentColor: Color(0xFFE0F2FE),
    accent: ObstacleAlertAccent.bubbles,
  );

  /// Tellak ("DESTUR!") — görkemli mor / erik
  static const tellak = ObstacleAlertTheme(
    topColor: Color(0xFF7E22CE),
    bottomColor: Color(0xFF581C87),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF3B0764),
    accentColor: Color(0xFFE9D5FF),
    accent: ObstacleAlertAccent.stripes,
  );

  /// Uçan peştemal — koyu yakut kırmızısı
  static const pestemal = ObstacleAlertTheme(
    topColor: Color(0xFFB91C1C),
    bottomColor: Color(0xFF7F1D1D),
    borderColor: Color(0xFFFDE68A),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF450A0A),
    accentColor: Color(0xFFFEF3C7),
    accent: ObstacleAlertAccent.stripes,
  );

  // --- GÖL KENARI PİKNİĞİ ---
  /// Mangal dumanı — dumanlı kömür grisi + kor turuncu çerçeve
  static const mangalSmoke = ObstacleAlertTheme(
    topColor: Color(0xFF475569),
    bottomColor: Color(0xFF1E293B),
    borderColor: Color(0xFFFB923C),
    titleColor: Color(0xFFFED7AA),
    outlineColor: Color(0xFF0F172A),
    accentColor: Color(0xFFE2E8F0),
    accent: ObstacleAlertAccent.clouds,
  );

  /// Top kafaya çarpması — çimen yeşili + parlak sarı çerçeve + yıldızlar
  static const ballBonk = ObstacleAlertTheme(
    topColor: Color(0xFF16A34A),
    bottomColor: Color(0xFF14532D),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF052E16),
    accentColor: Color(0xFFFACC15),
    accent: ObstacleAlertAccent.stars,
  );

  /// Alçalan uçurtma — canlı mor-fuşya
  static const flyingKite = ObstacleAlertTheme(
    topColor: Color(0xFFC026D3),
    bottomColor: Color(0xFF701A75),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF4A044E),
    accentColor: Color(0xFFF5D0FE),
    accent: ObstacleAlertAccent.stars,
  );

  /// Göle kaçan karpuz — taze karpuz yeşili + mercan kırmızı çerçeve
  static const lakeWatermelon = ObstacleAlertTheme(
    topColor: Color(0xFF15803D),
    bottomColor: Color(0xFF14532D),
    borderColor: Color(0xFFFB7185),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF052E16),
    accentColor: Color(0xFF86EFAC),
    accent: ObstacleAlertAccent.bubbles,
  );

  // --- KÖY DÜĞÜNÜ ---
  /// Gelinin kız kardeşi (abartılı uzun saçlı & makyajlı) — parlak fuşya-pembe
  static const brideSister = ObstacleAlertTheme(
    topColor: Color(0xFFEC4899),
    bottomColor: Color(0xFF9D174D),
    borderColor: Color(0xFFFEF08A),
    titleColor: Color(0xFFFFF1F2),
    outlineColor: Color(0xFF500724),
    accentColor: Color(0xFFFBCFE8),
    accent: ObstacleAlertAccent.stars,
  );

  /// Damadın yüksek promilli arkadaşları — koyu üzüm moru + kehribar çerçeve
  static const tipsyFriends = ObstacleAlertTheme(
    topColor: Color(0xFF6D28D9),
    bottomColor: Color(0xFF4C1D95),
    borderColor: Color(0xFFFBBF24),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF2E1065),
    accentColor: Color(0xFFDDD6FE),
    accent: ObstacleAlertAccent.bubbles,
  );

  /// Damadın amcası alnına para yapıştırdı — zümrüt banknot yeşili + altın çerçeve
  static const uncleMoney = ObstacleAlertTheme(
    topColor: Color(0xFF047857),
    bottomColor: Color(0xFF064E3B),
    borderColor: Color(0xFFFACC15),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF022C22),
    accentColor: Color(0xFF6EE7B7),
    accent: ObstacleAlertAccent.stripes,
  );

  /// Pistten alınmayan çocuklar simidi kaptı — parlak turuncu-kırmızı + sarı çerçeve
  static const runawayKids = ObstacleAlertTheme(
    topColor: Color(0xFFF97316),
    bottomColor: Color(0xFFB91C1C),
    borderColor: Color(0xFFFEF08A),
    titleColor: Color(0xFFFFFBEB),
    outlineColor: Color(0xFF450A0A),
    accentColor: Color(0xFFFDE047),
    accent: ObstacleAlertAccent.sparks,
  );

  /// Bonus gelin çiçeği (+1 can) — romantik mercan gülü + inci beyaz çerçeve
  static const brideBouquet = ObstacleAlertTheme(
    topColor: Color(0xFFF43F5E),
    bottomColor: Color(0xFFBE123C),
    borderColor: Color(0xFFFFFBEB),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF4C0519),
    accentColor: Color(0xFFFECDD3),
    accent: ObstacleAlertAccent.stars,
  );

  // --- BAYRAM SABAHI ---
  /// Çocuklar torpil patlattı (sis) — dumanlı gece mavisi + alev turuncu çerçeve
  static const bayramTorpil = ObstacleAlertTheme(
    topColor: Color(0xFF3730A3),
    bottomColor: Color(0xFF1E1B4B),
    borderColor: Color(0xFFFB923C),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF0F172A),
    accentColor: Color(0xFFFDBA74),
    accent: ObstacleAlertAccent.clouds,
  );

  /// Kaçan kurbanlık koyun sana çarptı — kına kırmızısı + parlak fıstık-sarı çerçeve
  static const bayramSheep = ObstacleAlertTheme(
    topColor: Color(0xFFDC2626),
    bottomColor: Color(0xFF7F1D1D),
    borderColor: Color(0xFFBEF264),
    titleColor: Color(0xFFFEF9C3),
    outlineColor: Color(0xFF450A0A),
    accentColor: Color(0xFFFDE047),
    accent: ObstacleAlertAccent.stars,
  );

  /// Acemi kasap elini kesti — sargı turkuazı + kırmızı-amber uyarı çerçevesi
  static const bayramButcher = ObstacleAlertTheme(
    topColor: Color(0xFF0F766E),
    bottomColor: Color(0xFF115E59),
    borderColor: Color(0xFFF87171),
    titleColor: Color(0xFFFFF1F2),
    outlineColor: Color(0xFF042F2E),
    accentColor: Color(0xFFFECACA),
    accent: ObstacleAlertAccent.stripes,
  );

  /// Bonus baklava tepsisi (+1 can) — Antep fıstığı yeşili + altın şerbet çerçevesi
  static const bayramBaklava = ObstacleAlertTheme(
    topColor: Color(0xFF65A30D),
    bottomColor: Color(0xFF3F6212),
    borderColor: Color(0xFFFACC15),
    titleColor: Color(0xFFFEF9C3),
    outlineColor: Color(0xFF1A2E05),
    accentColor: Color(0xFFBEF264),
    accent: ObstacleAlertAccent.stars,
  );

  // --- ALTIN GÜNÜ ---
  /// Anne terliği — neşeli gül pembesi + altın yıldız çerçevesi (sevimli, çizgi film)
  static const altinSlipper = ObstacleAlertTheme(
    topColor: Color(0xFFDB2777),
    bottomColor: Color(0xFF9D174D),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFFF1F2),
    outlineColor: Color(0xFF500724),
    accentColor: Color(0xFFFBCFE8),
    accent: ObstacleAlertAccent.stars,
  );

  /// Rüzgârla gelen tül perde — zarif lavanta/krem dantel çerçevesi
  static const altinTulle = ObstacleAlertTheme(
    topColor: Color(0xFF7C3AED),
    bottomColor: Color(0xFF5B21B6),
    borderColor: Color(0xFFFEF3C7),
    titleColor: Color(0xFFFFFBEB),
    outlineColor: Color(0xFF2E1065),
    accentColor: Color(0xFFEDE9FE),
    accent: ObstacleAlertAccent.clouds,
  );

  /// Taşan çaydanlık buharı — sıcak taş grisi + bakır çerçeve (yumuşak, flaşsız)
  static const altinSteam = ObstacleAlertTheme(
    topColor: Color(0xFF475569),
    bottomColor: Color(0xFF334155),
    borderColor: Color(0xFFFDBA74),
    titleColor: Color(0xFFFFF7ED),
    outlineColor: Color(0xFF0F172A),
    accentColor: Color(0xFFE2E8F0),
    accent: ObstacleAlertAccent.clouds,
  );

  /// Tepsiyle çay dağıtan gelin — demli çay kırmızısı + altın çerçeve
  static const altinTeaBride = ObstacleAlertTheme(
    topColor: Color(0xFFB91C1C),
    bottomColor: Color(0xFF7F1D1D),
    borderColor: Color(0xFFFACC15),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF450A0A),
    accentColor: Color(0xFFFECACA),
    accent: ObstacleAlertAccent.stripes,
  );

  /// Bonus çeyrek altın (+1 can) — parlak altın kehribar + krem çerçeve
  static const altinQuarterGold = ObstacleAlertTheme(
    topColor: Color(0xFFD97706),
    bottomColor: Color(0xFF92400E),
    borderColor: Color(0xFFFEF08A),
    titleColor: Color(0xFFFFFBEB),
    outlineColor: Color(0xFF451A03),
    accentColor: Color(0xFFFDE047),
    accent: ObstacleAlertAccent.stars,
  );

  // --- MAHALLE MAÇI ---
  /// Toz bulutu — sıcak arsa toprağı + solgun kum çerçeve (yumuşak, flaşsız)
  static const mahalleDust = ObstacleAlertTheme(
    topColor: Color(0xFF78593E),
    bottomColor: Color(0xFF4E3622),
    borderColor: Color(0xFFFDE68A),
    titleColor: Color(0xFFFFFBEB),
    outlineColor: Color(0xFF291A0D),
    accentColor: Color(0xFFF3D5B5),
    accent: ObstacleAlertAccent.clouds,
  );

  /// Top sana çarptı — mahalle arsası yeşili + güneş sarısı çerçeve + yıldızlar
  static const mahalleBallBonk = ObstacleAlertTheme(
    topColor: Color(0xFF15803D),
    bottomColor: Color(0xFF14532D),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF052E16),
    accentColor: Color(0xFFFACC15),
    accent: ObstacleAlertAccent.stars,
  );

  /// Mahalle abisi geçiyor — sıcak kiremit kırmızısı + altın çizgi çerçeve
  static const mahalleAbi = ObstacleAlertTheme(
    topColor: Color(0xFFC2410C),
    bottomColor: Color(0xFF7C2D12),
    borderColor: Color(0xFFFACC15),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF431407),
    accentColor: Color(0xFFFED7AA),
    accent: ObstacleAlertAccent.stripes,
  );

  /// Annesi yemeğe çağırdı — sıcak akşamüstü moru + kehribar çerçeve
  static const mahalleMomCall = ObstacleAlertTheme(
    topColor: Color(0xFF6D28D9),
    bottomColor: Color(0xFF4C1D95),
    borderColor: Color(0xFFFDE68A),
    titleColor: Color(0xFFFFFBEB),
    outlineColor: Color(0xFF2E1065),
    accentColor: Color(0xFFDDD6FE),
    accent: ObstacleAlertAccent.sparks,
  );

  /// Bonus salçalı ekmek (+1 can) — iştah açıcı domates salçası kırmızısı + ekmek sarısı çerçeve
  static const mahalleSalcaliEkmek = ObstacleAlertTheme(
    topColor: Color(0xFFDC2626),
    bottomColor: Color(0xFF991B1B),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFFFBEB),
    outlineColor: Color(0xFF450A0A),
    accentColor: Color(0xFFFCA5A5),
    accent: ObstacleAlertAccent.stars,
  );

  // --- ASKER UĞURLAMASI ---
  /// Arkadaşlar meşale yaktı (sis) — sıcak meşale kızılı + kehribar duman çerçeve
  static const askerFlare = ObstacleAlertTheme(
    topColor: Color(0xFF991B1B),
    bottomColor: Color(0xFF450A0A),
    borderColor: Color(0xFFFB923C),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF1C1917),
    accentColor: Color(0xFFFCA5A5),
    accent: ObstacleAlertAccent.clouds,
  );

  /// Ay-yıldızlı tül yüzüne çarptı (aşağı kaydır) — bayrak alı + ay-yıldız beyazı çerçeve
  static const askerTulle = ObstacleAlertTheme(
    topColor: Color(0xFFDC2626),
    bottomColor: Color(0xFF991B1B),
    borderColor: Color(0xFFFFFFFF),
    titleColor: Color(0xFFFFFBEB),
    outlineColor: Color(0xFF450A0A),
    accentColor: Color(0xFFFECACA),
    accent: ObstacleAlertAccent.stars,
  );

  /// Asker konvoyu ortalığı salladı — gece laciverti + korna sarısı çerçeve
  static const askerConvoy = ObstacleAlertTheme(
    topColor: Color(0xFF1D4ED8),
    bottomColor: Color(0xFF1E3A8A),
    borderColor: Color(0xFFFACC15),
    titleColor: Color(0xFFFEF08A),
    outlineColor: Color(0xFF0F172A),
    accentColor: Color(0xFF93C5FD),
    accent: ObstacleAlertAccent.sparks,
  );

  /// Kına tepsisi taşıyan yenge (-1 can) — kına bordosu + mum altını çerçeve
  static const askerYenge = ObstacleAlertTheme(
    topColor: Color(0xFF9F1239),
    bottomColor: Color(0xFF4C0519),
    borderColor: Color(0xFFFDE047),
    titleColor: Color(0xFFFEF9C3),
    outlineColor: Color(0xFF2B0712),
    accentColor: Color(0xFFFBCFE8),
    accent: ObstacleAlertAccent.stripes,
  );

  /// Bonus enişteden harçlık (+1 can) — zümrüt banknot yeşili + altın çerçeve
  static const askerHarclik = ObstacleAlertTheme(
    topColor: Color(0xFF059669),
    bottomColor: Color(0xFF065F46),
    borderColor: Color(0xFFFACC15),
    titleColor: Color(0xFFFEF9C3),
    outlineColor: Color(0xFF022C22),
    accentColor: Color(0xFF6EE7B7),
    accent: ObstacleAlertAccent.stars,
  );
}

/// Tüm bölümlerdeki engel uyarılarını Hamam'daki "SABUNA BASTIN!" stiliyle çizen ortak yardımcı.
class ObstacleAlertBannerPainter {
  ObstacleAlertBannerPainter._();

  static void draw(
    Canvas canvas, {
    required Offset center,
    required String title,
    required String subtitle,
    required ObstacleAlertTheme theme,
    required double elapsedTime,
    double width = 286.0,
    double height = 54.0,
    double titleFontSize = 17.0,
    double subtitleFontSize = 10.6,
    double tiltAmplitude = 0.036,
    double pulseAmplitude = 0.035,
    double alpha = 1.0,
  }) {
    final safeAlpha = alpha.clamp(0.0, 1.0);
    if (safeAlpha <= 0.01) return;

    final tilt = sin(elapsedTime * 8.2) * tiltAmplitude;
    final pulse = 1.0 + pulseAmplitude * sin(elapsedTime * 12.5);
    final halfW = width / 2;
    final halfH = height / 2;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(tilt);
    canvas.scale(pulse, pulse);

    final pillRect = Rect.fromLTWH(-halfW, -halfH, width, height);
    final pill = RRect.fromRectAndRadius(pillRect, const Radius.circular(16));

    // Yumuşak derin gölge
    canvas.drawRRect(
      pill.shift(const Offset(0, 4)),
      Paint()..color = Colors.black.withValues(alpha: 0.42 * safeAlpha),
    );

    // Canlı dikey degrade dolgu
    canvas.drawRRect(
      pill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.topColor.withValues(alpha: 0.96 * safeAlpha),
            theme.bottomColor.withValues(alpha: 0.96 * safeAlpha),
          ],
        ).createShader(pillRect),
    );

    // Üst iç parlama şeridi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-halfW + 8, -halfH + 3, width - 16, height * 0.28),
        const Radius.circular(10),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.14 * safeAlpha),
    );

    // Parlak kalın dış çerçeve
    canvas.drawRRect(
      pill,
      Paint()
        ..color = theme.borderColor.withValues(alpha: safeAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8,
    );

    // Köşe tematik süslemeleri
    _drawCornerAccents(canvas, halfW, halfH, theme, safeAlpha);

    // Kalın dış hatlı başlık & alt başlık
    _drawOutlinedText(
      canvas,
      title,
      Offset(0, -height * 0.15),
      fontSize: titleFontSize,
      color: theme.titleColor.withValues(alpha: safeAlpha),
      outlineColor: theme.outlineColor.withValues(alpha: safeAlpha),
      maxWidth: width - 26,
    );
    _drawOutlinedText(
      canvas,
      subtitle,
      Offset(0, height * 0.24),
      fontSize: subtitleFontSize,
      color: theme.subtitleColor.withValues(alpha: safeAlpha),
      outlineColor: theme.outlineColor.withValues(alpha: safeAlpha),
      maxWidth: width - 24,
      strokeWidth: 2.3,
    );

    canvas.restore();
  }

  static void _drawCornerAccents(
    Canvas canvas,
    double halfW,
    double halfH,
    ObstacleAlertTheme theme,
    double alpha,
  ) {
    final c = theme.accentColor.withValues(alpha: 0.9 * alpha);
    final tl = Offset(-halfW + 10, -halfH + 7);
    final br = Offset(halfW - 10, halfH - 7);

    switch (theme.accent) {
      case ObstacleAlertAccent.bubbles:
        for (final (pos, r) in [
          (tl, 5.8),
          (tl.translate(10, -5), 3.6),
          (br, 5.6),
          (br.translate(-10, 5), 3.4),
        ]) {
          canvas.drawCircle(pos, r, Paint()..color = c);
          canvas.drawCircle(
            pos.translate(-1.2, -1.2),
            r * 0.34,
            Paint()..color = Colors.white.withValues(alpha: alpha),
          );
        }
      case ObstacleAlertAccent.clouds:
        for (final base in [tl.translate(4, 2), br.translate(-4, -2)]) {
          canvas.drawCircle(base, 5.2, Paint()..color = c);
          canvas.drawCircle(base.translate(6, 1), 4.0, Paint()..color = c);
          canvas.drawCircle(base.translate(-5, 1.5), 3.6, Paint()..color = c);
        }
      case ObstacleAlertAccent.stars:
        for (final pos in [tl.translate(2, 2), br.translate(-2, -2)]) {
          final star = Path();
          for (var i = 0; i < 8; i++) {
            final ang = i * pi / 4;
            final rad = i.isEven ? 6.2 : 2.6;
            final pt = pos + Offset(cos(ang) * rad, sin(ang) * rad);
            if (i == 0) {
              star.moveTo(pt.dx, pt.dy);
            } else {
              star.lineTo(pt.dx, pt.dy);
            }
          }
          star.close();
          canvas.drawPath(star, Paint()..color = c);
        }
      case ObstacleAlertAccent.stripes:
        final stripePaint = Paint()
          ..color = c
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(tl.translate(-2, 7), tl.translate(6, -1), stripePaint);
        canvas.drawLine(tl.translate(4, 9), tl.translate(11, 2), stripePaint);
        canvas.drawLine(br.translate(-6, 1), br.translate(2, -7), stripePaint);
        canvas.drawLine(
          br.translate(-11, -2),
          br.translate(-4, -9),
          stripePaint,
        );
      case ObstacleAlertAccent.sparks:
        for (final (pos, r) in [
          (tl.translate(1, 1), 4.6),
          (tl.translate(10, -4), 2.8),
          (br.translate(-1, -1), 4.6),
          (br.translate(-10, 4), 2.8),
        ]) {
          final diamond = Path()
            ..moveTo(pos.dx, pos.dy - r)
            ..lineTo(pos.dx + r * 0.78, pos.dy)
            ..lineTo(pos.dx, pos.dy + r)
            ..lineTo(pos.dx - r * 0.78, pos.dy)
            ..close();
          canvas.drawPath(diamond, Paint()..color = c);
        }
    }
  }

  static String? fontFamilyOverride;

  static void _drawOutlinedText(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    required Color color,
    required Color outlineColor,
    required double maxWidth,
    double strokeWidth = 3.0,
  }) {
    final strokeTp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: fontFamilyOverride,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = strokeWidth
            ..color = outlineColor,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    strokeTp.paint(
      canvas,
      Offset(center.dx - strokeTp.width / 2, center.dy - strokeTp.height / 2),
    );

    final fillTp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: fontFamilyOverride,
          fontSize: fontSize,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 1,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    fillTp.paint(
      canvas,
      Offset(center.dx - fillTp.width / 2, center.dy - fillTp.height / 2),
    );
  }
}
