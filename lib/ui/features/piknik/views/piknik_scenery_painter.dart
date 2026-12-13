part of 'piknik_painter.dart';

/// Göl Kenarı Pikniği sabit ve ortam çizimleri:
/// gökyüzü, göl kıyısı, ağaçlar, yaprak gölgeleri, markasız açık bagajlı kombi araç,
/// sol piknik örtüsü (börek, salata, çay, ayran), sağ mangal ve semaver.
extension PiknikSceneryPainter on PiknikPainter {
  void _drawStaticBackdropAndTrees(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;
    const h = SharedThrowMechanics.worldHeight;

    // 1. Sıcak gün ışıklı yaz gökyüzü (daha yakın göl için kompakt gökyüzü şeridi)
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, 116),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF38BDF8), Color(0xFF7DD3FC), Color(0xFFFEF9C3)],
          stops: [0.0, 0.58, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, w, 116)),
    );

    // Yumuşak güneş parıltısı (sağ üst)
    canvas.drawCircle(
      const Offset(332, 38),
      40,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(0xFFFEF08A).withValues(alpha: 0.72),
                const Color(0xFFFEF08A).withValues(alpha: 0.0),
              ],
            ).createShader(
              Rect.fromCircle(center: const Offset(332, 38), radius: 40),
            ),
    );

    // Uzak karşı göl kıyısı tepeleri & çam siluetleri
    final hillPath = Path()
      ..moveTo(0, 116)
      ..quadraticBezierTo(74, 78, 152, 100)
      ..quadraticBezierTo(234, 76, 316, 98)
      ..quadraticBezierTo(362, 88, w, 104)
      ..lineTo(w, 118)
      ..lineTo(0, 118)
      ..close();
    canvas.drawPath(hillPath, Paint()..color = const Color(0xFF2D6A4F));

    // Karşı kıyıda yumuşak ağaç tepeleri
    for (var x = 14.0; x < w; x += 26) {
      final th = 11.0 + ((x.toInt() % 3) * 4.0);
      canvas.drawCircle(
        Offset(x, 106 - th * 0.35),
        th * 0.65,
        Paint()..color = const Color(0xFF1B4332).withValues(alpha: 0.75),
      );
    }

    // 2. Yakın ve geniş göl yüzeyi (y = 112..252)
    canvas.drawRect(
      const Rect.fromLTWH(
        0,
        PiknikLayout.lakeTopY,
        w,
        PiknikLayout.lakeBottomY - PiknikLayout.lakeTopY + 6,
      ),
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF0369A1),
                Color(0xFF0284C7),
                Color(0xFF0EA5E9),
                Color(0xFF38BDF8),
                Color(0xFF7DD3FC),
              ],
            ).createShader(
              const Rect.fromLTWH(
                0,
                PiknikLayout.lakeTopY,
                w,
                PiknikLayout.lakeBottomY - PiknikLayout.lakeTopY + 6,
              ),
            ),
    );

    // Kıyıya vuran hafif beyaz su köpüğü çizgisi
    final foamPath = Path()
      ..moveTo(0, PiknikLayout.lakeBottomY - 4)
      ..quadraticBezierTo(
        95,
        PiknikLayout.lakeBottomY + 5,
        195,
        PiknikLayout.lakeBottomY - 1,
      )
      ..quadraticBezierTo(
        295,
        PiknikLayout.lakeBottomY - 7,
        w,
        PiknikLayout.lakeBottomY + 2,
      );
    canvas.drawPath(
      foamPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    // Doğal kum-çakıl kıyı şeridi
    final shorePath = Path()
      ..moveTo(0, PiknikLayout.lakeBottomY - 1)
      ..quadraticBezierTo(
        95,
        PiknikLayout.lakeBottomY + 8,
        195,
        PiknikLayout.lakeBottomY + 2,
      )
      ..quadraticBezierTo(
        295,
        PiknikLayout.lakeBottomY - 4,
        w,
        PiknikLayout.lakeBottomY + 5,
      )
      ..lineTo(w, PiknikLayout.lakeBottomY + 18)
      ..lineTo(0, PiknikLayout.lakeBottomY + 18)
      ..close();
    canvas.drawPath(shorePath, Paint()..color = const Color(0xFFD6C39E));

    // Kıyıda minik çakıl taşları ve sazlık tutamları
    final pebblePaint = Paint()..color = const Color(0xFFA8997A);
    for (final pb in const [
      Offset(42, 257),
      Offset(122, 259),
      Offset(258, 254),
      Offset(296, 253),
      Offset(344, 255),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: pb, width: 7, height: 4),
        pebblePaint,
      );
    }

    // 3. Yemyeşil güneşli piknik çayırı (y = 260..690)
    canvas.drawRect(
      const Rect.fromLTWH(
        0,
        PiknikLayout.lakeBottomY + 8,
        w,
        h - PiknikLayout.lakeBottomY,
      ),
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF65A30D),
                Color(0xFF4D7C0F),
                Color(0xFF3F6212),
                Color(0xFF365314),
              ],
            ).createShader(
              const Rect.fromLTWH(
                0,
                PiknikLayout.lakeBottomY + 8,
                w,
                h - PiknikLayout.lakeBottomY,
              ),
            ),
    );

    // Güneş ışığı benekleri ve yumuşak yaprak gölgeleri (çimen dokusu)
    final sunDapple = Paint()
      ..color = const Color(0xFFBEF264).withValues(alpha: 0.16);
    for (final c in const [
      Offset(125, 325),
      Offset(255, 345),
      Offset(175, 445),
      Offset(265, 505),
      Offset(145, 555),
      Offset(255, 570),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: c, width: 78, height: 34),
        sunDapple,
      );
    }

    final leafShadow = Paint()
      ..color = const Color(0xFF14532D).withValues(alpha: 0.22);
    for (final s in const [
      Offset(30, 345),
      Offset(362, 345),
      Offset(28, 535),
      Offset(354, 548),
      Offset(202, 320),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: s, width: 86, height: 42),
        leafShadow,
      );
    }

    // Minik çimen tutamları
    final grassPaint = Paint()
      ..color = const Color(0xFF1A2E05).withValues(alpha: 0.28)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (final g in const [
      Offset(148, 340),
      Offset(262, 378),
      Offset(174, 488),
      Offset(232, 530),
      Offset(98, 562),
      Offset(298, 548),
    ]) {
      canvas.drawLine(g, g.translate(-4, -7), grassPaint);
      canvas.drawLine(g, g.translate(1, -8), grassPaint);
      canvas.drawLine(g, g.translate(5, -6), grassPaint);
    }

    // 4. Sahneyi çerçeveleyen büyük gölge ağaçları (sol ve sağ kenarlar)
    _drawLushTree(canvas, const Offset(14, 286), scale: 0.88);
    _drawLushTree(canvas, const Offset(378, 354), scale: 0.86);
    _drawLushTree(canvas, const Offset(10, 372), scale: 0.66);
  }

  void _drawLushTree(Canvas canvas, Offset trunkBase, {double scale = 1.0}) {
    canvas.save();
    canvas.translate(trunkBase.dx, trunkBase.dy);
    canvas.scale(scale, scale);

    // Gölge
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 6), width: 52, height: 16),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    // Gövde
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9, -62, 18, 66),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF5C3A21),
    );
    canvas.drawLine(
      const Offset(-3, -58),
      const Offset(-3, -4),
      Paint()
        ..color = const Color(0xFF78350F)
        ..strokeWidth = 2.0,
    );
    // Katmanlı yaprak tacı
    canvas.drawCircle(
      const Offset(-16, -68),
      26,
      Paint()..color = const Color(0xFF166534),
    );
    canvas.drawCircle(
      const Offset(18, -66),
      24,
      Paint()..color = const Color(0xFF15803D),
    );
    canvas.drawCircle(
      const Offset(0, -86),
      28,
      Paint()..color = const Color(0xFF22C55E),
    );
    canvas.drawCircle(
      const Offset(-6, -92),
      14,
      Paint()..color = const Color(0xFF86EFAC).withValues(alpha: 0.45),
    );
    canvas.restore();
  }

  /// Arka planda ağaçların yanında duran beyaz, sade, markasız/logosuz/plakasız
  /// yan profil hafif ticari kombi araç (tavan raylı, sürgülü kapı hatlı, arka bagaj kapağı yukarı AÇIK).
  /// İçinde piknik sepeti, hasır sandalye ve kareli sofra bezi görünür.
  void _drawUnbrandedOpenTrunkKombi(Canvas canvas) {
    final c = PiknikLayout.carCenter;
    canvas.save();
    canvas.translate(c.dx, c.dy);

    final outline = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round;

    // Zemin gölgesi
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(2, 23), width: 108, height: 14),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    // Tavan anteni (ön cam üstünden geriye eğik)
    canvas.drawLine(
      const Offset(-16, -24),
      const Offset(-8, -35),
      Paint()
        ..color = const Color(0xFF334155)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round,
    );

    // Koyu gri tavan portbagaj rayı (roof rail)
    final roofRail = Path()
      ..moveTo(-6, -24)
      ..lineTo(-1, -28)
      ..lineTo(36, -28)
      ..lineTo(40, -24)
      ..close();
    canvas.drawPath(roofRail, Paint()..color = const Color(0xFF334155));
    canvas.drawPath(roofRail, outline);

    // AÇIK arka bagaj kapağı (sağ üstten yukarı açılmış, piston destekli!)
    final hatchPath = Path()
      ..moveTo(41, -24)
      ..lineTo(63, -34)
      ..lineTo(66, -30)
      ..lineTo(44, -19)
      ..close();
    canvas.drawPath(hatchPath, Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawPath(hatchPath, outline);
    // Bagaj kapağı alt iç kenarı (koyu gri)
    canvas.drawLine(
      const Offset(44, -20),
      const Offset(63, -30),
      Paint()
        ..color = const Color(0xFF475569)
        ..strokeWidth = 2.0,
    );
    // Hidrolik bagaj pistonu
    canvas.drawLine(
      const Offset(45, -13),
      const Offset(54, -26),
      Paint()
        ..color = const Color(0xFF1F2937)
        ..strokeWidth = 1.5,
    );

    // Açık bagaj arkasında görünen piknik eşyaları (sepet, hasır sandalye, sofra bezi)
    final basketRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(45, -6, 13, 10),
      const Radius.circular(2.5),
    );
    canvas.drawRRect(basketRect, Paint()..color = const Color(0xFFD97706));
    canvas.drawRRect(basketRect, outline);
    canvas.drawArc(
      const Rect.fromLTWH(47, -11, 9, 7),
      pi,
      pi,
      false,
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    // Katlanır hasır sandalye
    canvas.drawLine(
      const Offset(55, -15),
      const Offset(60, 4),
      Paint()
        ..color = const Color(0xFFB45309)
        ..strokeWidth = 2.1,
    );
    canvas.drawLine(
      const Offset(52, -11),
      const Offset(59, -11),
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 2.3,
    );
    // Bagaj kenarından sarkan kareli sofra bezi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(46, 2, 14, 7),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawLine(
      const Offset(46, 5.5),
      const Offset(60, 5.5),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..strokeWidth = 1.3,
    );

    // Ana beyaz kombi gövde (eklenen görseldeki yan profil — marka/logo/plaka YOK!)
    final bodyPath = Path()
      ..moveTo(-48, 16)
      ..lineTo(-50, 8)
      ..quadraticBezierTo(-50, -3, -36, -6)
      ..lineTo(-27, -8)
      ..lineTo(-14, -24)
      ..lineTo(40, -24)
      ..quadraticBezierTo(46, -24, 47, -15)
      ..lineTo(47, 13)
      ..quadraticBezierTo(47, 18, 42, 18)
      ..lineTo(-43, 18)
      ..quadraticBezierTo(-48, 18, -48, 16)
      ..close();
    canvas.drawPath(bodyPath, Paint()..color = const Color(0xFFF8FAFC));
    // Alt gölge bandı (beyaz gövdeye hafif derinlik)
    canvas.drawRect(
      const Rect.fromLTWH(-46, 12, 90, 5),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.drawPath(bodyPath, outline);

    // Ön far (sol burunda açılı beyaz + turuncu sinyal) & alt siyah tampon köşesi
    final headlight = Path()
      ..moveTo(-47, 0)
      ..quadraticBezierTo(-41, -4, -36, -3)
      ..lineTo(-39, 4)
      ..lineTo(-47, 4)
      ..close();
    canvas.drawPath(headlight, Paint()..color = const Color(0xFFCBD5E1));
    canvas.drawCircle(
      const Offset(-40.5, 0.5),
      2.1,
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawPath(headlight, outline);
    // Alt siyah sis farı girintisi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-49, 10, 9, 6),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF1F2937),
    );

    // 3 adet koyu renkli yan cam (ön kapı, orta sürgülü kapı, arka kelebek cam)
    final glassPaint = Paint()..color = const Color(0xFF64748B);
    final glassHighlight = Paint()
      ..color = const Color(0xFF94A3B8).withValues(alpha: 0.55);

    // Ön yan cam
    final frontWin = Path()
      ..moveTo(-22, -6)
      ..lineTo(-12, -20)
      ..lineTo(3, -20)
      ..lineTo(3, -6)
      ..close();
    canvas.drawPath(frontWin, glassPaint);
    canvas.drawPath(frontWin, outline);

    // Orta yan cam
    final midWin = RRect.fromRectAndRadius(
      const Rect.fromLTWH(8, -20, 17, 14),
      const Radius.circular(2),
    );
    canvas.drawRRect(midWin, glassPaint);
    canvas.drawRect(const Rect.fromLTWH(10, -18, 6, 10), glassHighlight);
    canvas.drawRRect(midWin, outline);

    // Arka yan cam
    final rearWin = RRect.fromRectAndRadius(
      const Rect.fromLTWH(29, -20, 12, 13),
      const Radius.circular(2),
    );
    canvas.drawRRect(rearWin, glassPaint);
    canvas.drawRRect(rearWin, outline);

    // Sol beyaz yan ayna
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-23, -10, 4.5, 6),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFF8FAFC),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-23, -10, 4.5, 6),
        const Radius.circular(2),
      ),
      outline,
    );

    // Sürgülü kapı ray çizgisi & yuvarlak yakıt kapağı
    canvas.drawLine(
      const Offset(26, -3),
      const Offset(45, -3),
      Paint()
        ..color = const Color(0xFF1E293B)
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(
      const Offset(34, 3),
      3.0,
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    // İki adet siyah dikey kapı kolu (orta direk iki yanında)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(1.5, -1, 2.8, 6),
        const Radius.circular(1.2),
      ),
      Paint()..color = const Color(0xFF1E293B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(6.5, -1, 2.8, 6),
        const Radius.circular(1.2),
      ),
      Paint()..color = const Color(0xFF1E293B),
    );

    // Kalın siyah yan kapı koruma çıtası
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-18, 9, 43, 3.6),
        const Radius.circular(1.8),
      ),
      Paint()..color = const Color(0xFF1F2937),
    );

    // Arka dikey kırmızı stop lambası
    final tailLamp = RRect.fromRectAndRadius(
      const Rect.fromLTWH(44, -10, 4.2, 16),
      const Radius.circular(2.2),
    );
    canvas.drawRRect(tailLamp, Paint()..color = const Color(0xFFDC2626));
    canvas.drawRRect(tailLamp, outline);

    // İki tekerlek (koyu lastik + gümüş çok kollu jant kapağı, amblem yok!)
    for (final wx in const [-30.0, 31.0]) {
      canvas.drawCircle(
        Offset(wx, 18),
        10.2,
        Paint()..color = const Color(0xFF111827),
      );
      canvas.drawCircle(
        Offset(wx, 18),
        6.2,
        Paint()..color = const Color(0xFFCBD5E1),
      );
      canvas.drawCircle(
        Offset(wx, 18),
        2.4,
        Paint()..color = const Color(0xFF475569),
      );
      canvas.drawCircle(
        Offset(wx, 18),
        6.2,
        Paint()
          ..color = const Color(0xFF334155)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    canvas.restore();
  }

  /// Hamak için ALT ALTA dikey konumlanmış iki ağaç (üst ağaç & alt ağaç).
  void _drawHammockPosts(Canvas canvas) {
    // 1. Üst ağaç (göl kıyısına yakın üst orta çimen)
    final top = PiknikLayout.hammockTopPost;
    canvas.drawOval(
      Rect.fromCenter(center: top.translate(0, 14), width: 28, height: 9),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(top.dx - 5.5, top.dy - 18, 11, 34),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF6B3E26),
    );
    canvas.drawCircle(
      top.translate(0, -24),
      17,
      Paint()..color = const Color(0xFF15803D),
    );
    canvas.drawCircle(
      top.translate(-9, -19),
      12,
      Paint()..color = const Color(0xFF166534),
    );
    canvas.drawCircle(
      top.translate(9, -20),
      12,
      Paint()..color = const Color(0xFF22C55E),
    );

    // 2. Alt ağaç (üst ağacın hemen altında — hamak ikisi arasında sağa sola salınır!)
    final bot = PiknikLayout.hammockBottomPost;
    canvas.drawOval(
      Rect.fromCenter(center: bot.translate(0, 14), width: 28, height: 9),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bot.dx - 5.5, bot.dy - 14, 11, 30),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF6B3E26),
    );
    // Alt ağacın yaprakları hafifçe yan/alta taşarak hamaktaki dayıyı kapatmaz
    canvas.drawCircle(
      bot.translate(-10, 14),
      13,
      Paint()..color = const Color(0xFF166534),
    );
    canvas.drawCircle(
      bot.translate(10, 14),
      13,
      Paint()..color = const Color(0xFF15803D),
    );
    canvas.drawCircle(
      bot.translate(0, 18),
      14,
      Paint()..color = const Color(0xFF22C55E),
    );
  }

  /// Sol tarafta yere serili piknik örtüsü (ötü) ve üzerindeki tepsi + yemekler:
  /// börek, salata, ince belli çay bardakları ve ayran.
  void _drawPicnicBlanketAndFood(Canvas canvas) {
    final r = PiknikLayout.blanketRect;

    // Gölge
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        r.shift(const Offset(3, 4)),
        const Radius.circular(10),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.2),
    );

    // Kırmızı-krem kareli piknik örtüsü
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(8));
    canvas.save();
    canvas.clipRRect(rr);
    canvas.drawRect(r, Paint()..color = const Color(0xFFFEF3C7));
    final stripePaint = Paint()
      ..color = const Color(0xFFDC2626).withValues(alpha: 0.32);
    for (var x = r.left; x < r.right; x += 18) {
      canvas.drawRect(Rect.fromLTWH(x, r.top, 9, r.height), stripePaint);
    }
    for (var y = r.top; y < r.bottom; y += 18) {
      canvas.drawRect(Rect.fromLTWH(r.left, y, r.width, 9), stripePaint);
    }
    canvas.restore();
    canvas.drawRRect(
      rr,
      Paint()
        ..color = const Color(0xFF991B1B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Ortada metal/ahşap sofra tepsisi
    final trayCenter = PiknikLayout.blanketCenter;
    canvas.drawOval(
      Rect.fromCenter(center: trayCenter, width: 66, height: 48),
      Paint()..color = const Color(0xFFD6D3D1),
    );
    canvas.drawOval(
      Rect.fromCenter(center: trayCenter, width: 66, height: 48),
      Paint()
        ..color = const Color(0xFF78716C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 1. Börek dilimleri (altın-kahve tepsi içi)
    final borekRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: trayCenter.translate(-12, -5),
        width: 22,
        height: 15,
      ),
      const Radius.circular(3),
    );
    canvas.drawRRect(borekRect, Paint()..color = const Color(0xFFD97706));
    canvas.drawLine(
      trayCenter.translate(-12, -12),
      trayCenter.translate(-12, 2),
      Paint()
        ..color = const Color(0xFF92400E)
        ..strokeWidth = 1.0,
    );
    canvas.drawLine(
      trayCenter.translate(-22, -5),
      trayCenter.translate(-2, -5),
      Paint()
        ..color = const Color(0xFF92400E)
        ..strokeWidth = 1.0,
    );

    // 2. Çoban salata kasesi (yeşil marul + kırmızı domates küpleri)
    final saladPos = trayCenter.translate(13, -4);
    canvas.drawCircle(saladPos, 10.5, Paint()..color = const Color(0xFFF8FAFC));
    canvas.drawCircle(saladPos, 8.5, Paint()..color = const Color(0xFF22C55E));
    canvas.drawCircle(
      saladPos.translate(-2.5, -2),
      2.1,
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.drawCircle(
      saladPos.translate(3, 1.5),
      2.0,
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.drawCircle(
      saladPos.translate(-1, 3),
      1.8,
      Paint()..color = const Color(0xFFFEF08A),
    );

    // 3. İnce belli çay bardakları (kırmızı çay)
    for (final gp in [
      trayCenter.translate(-14, 12),
      trayCenter.translate(-3, 14),
    ]) {
      canvas.drawCircle(gp, 4.2, Paint()..color = const Color(0xFFF8FAFC));
      canvas.drawCircle(gp, 2.8, Paint()..color = const Color(0xFF991B1B));
    }

    // 4. Köpüklü ayran bardakları (beyaz)
    for (final ap in [
      trayCenter.translate(10, 12),
      trayCenter.translate(20, 10),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: ap, width: 6.5, height: 9),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFF8FAFC),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: ap, width: 6.5, height: 9),
          const Radius.circular(2),
        ),
        Paint()
          ..color = const Color(0xFF94A3B8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }
  }

  /// Sağ tarafta kömür közlü klasik mangal.
  void _drawMangalBase(Canvas canvas) {
    final m = PiknikLayout.mangalPos;
    canvas.drawOval(
      Rect.fromCenter(center: m.translate(0, 16), width: 42, height: 12),
      Paint()..color = Colors.black.withValues(alpha: 0.26),
    );
    // Ayaklar
    final legPaint = Paint()
      ..color = const Color(0xFF1F2937)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(m.translate(-14, 0), m.translate(-16, 15), legPaint);
    canvas.drawLine(m.translate(14, 0), m.translate(16, 15), legPaint);

    // Mangal teknesi
    final box = RRect.fromRectAndRadius(
      Rect.fromCenter(center: m.translate(0, -4), width: 38, height: 18),
      const Radius.circular(4),
    );
    canvas.drawRRect(box, Paint()..color = const Color(0xFF374151));
    canvas.drawRRect(
      box,
      Paint()
        ..color = const Color(0xFF111827)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Parlak kırmızı-turuncu köz & ızgara telleri
    canvas.drawOval(
      Rect.fromCenter(center: m.translate(0, -10), width: 32, height: 9),
      Paint()..color = const Color(0xFFEA580C),
    );
    canvas.drawOval(
      Rect.fromCenter(center: m.translate(0, -10), width: 22, height: 5),
      Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.78),
    );
    final grillPaint = Paint()
      ..color = const Color(0xFF1F2937)
      ..strokeWidth = 1.0;
    for (var gx = -12.0; gx <= 12.0; gx += 6) {
      canvas.drawLine(m.translate(gx, -14), m.translate(gx, -6), grillPaint);
    }
  }

  /// Seviye 5+'da eniştenin yanında tüten bakır piknik semaveri.
  void _drawSemaverProp(Canvas canvas) {
    final s = PiknikLayout.semaverPos;
    canvas.drawOval(
      Rect.fromCenter(center: s.translate(0, 13), width: 22, height: 8),
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );
    // Bakır gövde
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: s, width: 17, height: 22),
      const Radius.circular(5),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFFB45309));
    canvas.drawRRect(
      body,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // Üst demlik + baca
    canvas.drawCircle(
      s.translate(0, -14),
      6.2,
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawRect(
      Rect.fromCenter(center: s.translate(6, -15), width: 4, height: 10),
      Paint()..color = const Color(0xFF92400E),
    );
  }

  /// Göl yüzeyindeki canlı hafif dalga parıltıları (yakın göl boyunca).
  void _drawLakeRipples(Canvas canvas) {
    final t = vm.elapsedTime;
    final ripplePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.36)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 14; i++) {
      final rx = ((i * 34.0 + t * (10.0 + (i % 3) * 4.5)) % 390.0);
      final ry = PiknikLayout.lakeTopY + 14.0 + (i % 6) * 20.0;
      final len = 16.0 + sin(t * 2.2 + i) * 5.0;
      canvas.drawLine(Offset(rx, ry), Offset(rx + len, ry), ripplePaint);
    }
  }

  /// Mangaldan sürekli tüten hafif şeffaf duman (normal durum).
  void _drawAmbientMangalWisp(Canvas canvas) {
    final t = vm.elapsedTime;
    final base = PiknikLayout.mangalPos.translate(0, -16);
    for (var i = 0; i < 4; i++) {
      final p = (t * 0.45 + i * 0.25) % 1.0;
      final cx = base.dx + sin(t * 2.0 + i * 1.4) * 7.0;
      final cy = base.dy - p * 44.0;
      final alpha = (1.0 - p) * 0.24;
      canvas.drawCircle(
        Offset(cx, cy),
        6.0 + p * 11.0,
        Paint()..color = const Color(0xFFE2E8F0).withValues(alpha: alpha),
      );
    }
  }
}
