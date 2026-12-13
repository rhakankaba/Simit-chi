part of 'altin_gunu_painter.dart';

/// Büyük Türk salonu arka planı: parke zemin, işlemeli salon halısı, tüllü pencere
/// ve süzülen öğleden sonra güneşi, kristal vitrin, nötr manzara tablosu, saksı,
/// semaver + ikram tepsileri, koltuk takımı, dantel örtülü sehpalar ve
/// yemeklerle dolu BÜYÜK YEMEK MASASI.
extension AltinGunuSceneryPainter on AltinGunuPainter {
  void _drawLivingRoomBackdrop(Canvas canvas) {
    // 1. Sıcak krem duvar kâğıdı (üst salon duvarı)
    const wallRect = Rect.fromLTWH(0, 0, 390, 198);
    canvas.drawRect(
      wallRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFEF3C7), Color(0xFFFDE6C4), Color(0xFFF5D8B0)],
        ).createShader(wallRect),
    );
    // İnce dikey duvar kâğıdı çizgileri
    final stripePaint = Paint()
      ..color = const Color(0xFFD97706).withValues(alpha: 0.08)
      ..strokeWidth = 2.0;
    for (var x = 14.0; x < 390; x += 24.0) {
      canvas.drawLine(Offset(x, 0), Offset(x, 198), stripePaint);
    }
    // Ahşap süpürgelik
    canvas.drawRect(
      const Rect.fromLTWH(0, 188, 390, 12),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawLine(
      const Offset(0, 188),
      const Offset(390, 188),
      Paint()
        ..color = const Color(0xFFB45309)
        ..strokeWidth = 1.5,
    );

    // 2. Cilalı sıcak meşe parke salon zemini
    const floorRect = Rect.fromLTWH(0, 198, 390, 492);
    canvas.drawRect(
      floorRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD4A373), Color(0xFFC28E5C), Color(0xFFAD7747)],
        ).createShader(floorRect),
    );
    final plankPaint = Paint()
      ..color = const Color(0xFF7C4A22).withValues(alpha: 0.22)
      ..strokeWidth = 1.0;
    for (var y = 216.0; y < 690; y += 22.0) {
      canvas.drawLine(Offset(0, y), Offset(390, y), plankPaint);
      for (var x = ((y ~/ 22).isEven ? 30.0 : 65.0); x < 390; x += 78.0) {
        canvas.drawLine(Offset(x, y - 22), Offset(x, y), plankPaint);
      }
    }

    // 3. Salonun ortasında büyük işlemeli klasik Türk halısı (göbek dansı pisti!)
    final carpetOuter = RRect.fromRectAndRadius(
      const Rect.fromLTWH(78, 344, 234, 212),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      carpetOuter.shift(const Offset(0, 3)),
      Paint()..color = Colors.black.withValues(alpha: 0.16),
    );
    canvas.drawRRect(carpetOuter, Paint()..color = const Color(0xFF9F1239));
    // Halı krem-altın bordür
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(88, 354, 214, 192),
        const Radius.circular(6),
      ),
      Paint()
        ..color = const Color(0xFFFEF3C7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(96, 362, 198, 176),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFBE123C),
    );
    // Halı ortası madalyon motifi (nötr geometrik çiçek)
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(195, 450), width: 108, height: 68),
      Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.30),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(195, 450), width: 66, height: 40),
      Paint()
        ..color = const Color(0xFFFEF3C7).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Halı saçakları (üst & alt kenar)
    final fringePaint = Paint()
      ..color = const Color(0xFFFEF3C7)
      ..strokeWidth = 1.6;
    for (var x = 84.0; x <= 306.0; x += 6.5) {
      canvas.drawLine(Offset(x, 339), Offset(x, 344), fringePaint);
      canvas.drawLine(Offset(x, 556), Offset(x, 561), fringePaint);
    }
  }

  /// Vitrinde kristal takımlar, nötr manzara tablosu (dini yazı/sembol yok!) ve saksı.
  void _drawVitrinAndWallDecor(Canvas canvas) {
    // 1. Sol duvarda ceviz vitrin ve içindeki parlak kristal takımlar
    final vitrinRect = const Rect.fromLTWH(12, 82, 74, 110);
    canvas.drawRRect(
      RRect.fromRectAndRadius(vitrinRect, const Radius.circular(6)),
      Paint()..color = const Color(0xFF5C2D12),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(18, 90, 62, 76),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFDBEAFE).withValues(alpha: 0.72),
    );
    // Raflar & kristal sürahi/kadeh/kâse takımları
    for (final shelfY in const [114.0, 138.0, 162.0]) {
      canvas.drawLine(
        Offset(18, shelfY),
        Offset(80, shelfY),
        Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 2.4,
      );
      for (var gx = 25.0; gx <= 72.0; gx += 15.0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(gx - 4, shelfY - 14, 8, 13),
            const Radius.circular(2.5),
          ),
          Paint()..color = const Color(0xFFE0F2FE),
        );
        canvas.drawLine(
          Offset(gx - 2, shelfY - 12),
          Offset(gx - 2, shelfY - 4),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.9)
            ..strokeWidth = 1.4,
        );
      }
    }
    // Vitrin cam parlaması
    canvas.drawLine(
      const Offset(24, 96),
      const Offset(44, 158),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.28)
        ..strokeWidth = 4.0,
    );

    // 2. Orta duvarda nötr doğa/manzara tablosu (gün batımı tepeler, çamlar ve göl)
    final frameRect = const Rect.fromLTWH(102, 84, 78, 54);
    canvas.drawRRect(
      RRect.fromRectAndRadius(frameRect, const Radius.circular(4)),
      Paint()..color = const Color(0xFFB45309),
    );
    final artRect = const Rect.fromLTWH(107, 89, 68, 44);
    canvas.save();
    canvas.clipRect(artRect);
    canvas.drawRect(
      artRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF93C5FD), Color(0xFFFDE68A), Color(0xFF60A5FA)],
        ).createShader(artRect),
    );
    canvas.drawCircle(
      const Offset(158, 102),
      7.0,
      Paint()..color = const Color(0xFFFEF08A),
    );
    final hill = Path()
      ..moveTo(107, 124)
      ..lineTo(126, 106)
      ..lineTo(146, 118)
      ..lineTo(164, 104)
      ..lineTo(175, 124)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF15803D));
    canvas.drawRect(
      const Rect.fromLTWH(107, 122, 68, 11),
      Paint()..color = const Color(0xFF2563EB).withValues(alpha: 0.65),
    );
    canvas.restore();

    // 3. Köşede yeşil salon saksı bitkisi (toprak saksı + geniş yapraklar)
    canvas.drawPath(
      Path()
        ..moveTo(88, 198)
        ..lineTo(106, 198)
        ..lineTo(109, 174)
        ..lineTo(85, 174)
        ..close(),
      Paint()..color = const Color(0xFFC2410C),
    );
    for (final (dx, dy, r) in const [
      (97.0, 162.0, 11.0),
      (89.0, 166.0, 9.0),
      (105.0, 166.0, 9.0),
      (97.0, 152.0, 8.5),
    ]) {
      canvas.drawCircle(
        Offset(dx, dy),
        r,
        Paint()..color = const Color(0xFF16A34A),
      );
      canvas.drawCircle(
        Offset(dx - 2, dy - 2),
        r * 0.45,
        Paint()..color = const Color(0xFF4ADE80).withValues(alpha: 0.55),
      );
    }
  }

  /// Tüllü pencere ve perdeden süzülen sıcak öğleden sonra güneşi.
  void _drawWindowAndSunbeams(Canvas canvas) {
    final winRect = const Rect.fromLTWH(196, 72, 116, 104);
    // Pencere dışı öğleden sonra gökyüzü & güneş
    canvas.drawRect(
      winRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFFEF08A), Color(0xFFBAE6FD), Color(0xFFFEF3C7)],
        ).createShader(winRect),
    );
    // Pencere doğraması
    final framePaint = Paint()
      ..color = const Color(0xFFFEFCE8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;
    canvas.drawRect(winRect, framePaint);
    canvas.drawLine(
      const Offset(254, 72),
      const Offset(254, 176),
      framePaint..strokeWidth = 2.6,
    );
    canvas.drawLine(
      const Offset(196, 124),
      const Offset(312, 124),
      framePaint..strokeWidth = 2.2,
    );

    // Tüllü perde (ince yarı saydam pileli tül + iki yanda kadife fon perde)
    canvas.drawRect(
      const Rect.fromLTWH(198, 74, 112, 100),
      Paint()..color = Colors.white.withValues(alpha: 0.42),
    );
    final pleatPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.50)
      ..strokeWidth = 1.6;
    for (var x = 208.0; x < 306; x += 12.0) {
      canvas.drawLine(Offset(x, 74), Offset(x, 174), pleatPaint);
    }
    // Yan kadife fon perdeler (gül kurusu)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(188, 68, 22, 114),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF9F1239),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(298, 68, 22, 114),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF9F1239),
    );
    // Korniş çubuğu
    canvas.drawLine(
      const Offset(184, 68),
      const Offset(324, 68),
      Paint()
        ..color = const Color(0xFFCA8A04)
        ..strokeWidth = 4.0
        ..strokeCap = StrokeCap.round,
    );

    // Perdeden salona süzülen sıcak öğleden sonra güneş huzmeleri
    final beam = Path()
      ..moveTo(206, 174)
      ..lineTo(304, 174)
      ..lineTo(255, 360)
      ..lineTo(118, 360)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFFEF08A).withValues(alpha: 0.24),
            const Color(0xFFFEF9C3).withValues(alpha: 0.04),
          ],
        ).createShader(const Rect.fromLTWH(118, 174, 186, 186)),
    );
  }

  /// Sağ tarafta parlayan pirinç semaver ve ikram tepsileri.
  void _drawSamovarAndSideboard(Canvas canvas) {
    // Ahşap konsol
    final board = RRect.fromRectAndRadius(
      const Rect.fromLTWH(324, 136, 60, 62),
      const Radius.circular(5),
    );
    canvas.drawRRect(board, Paint()..color = const Color(0xFF78350F));
    canvas.drawRect(
      const Rect.fromLTWH(322, 133, 64, 6),
      Paint()..color = const Color(0xFFB45309),
    );

    // Pirinç Semaver (alt gövde + üst demlik)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(336, 102, 24, 31),
        const Radius.circular(7),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFDE047), Color(0xFFD97706), Color(0xFF92400E)],
        ).createShader(const Rect.fromLTWH(336, 102, 24, 31)),
    );
    // Semaver üstü porselen demlik
    canvas.drawOval(
      const Rect.fromLTWH(340, 88, 16, 15),
      Paint()..color = const Color(0xFFFFFBEB),
    );
    canvas.drawCircle(
      const Offset(348, 87),
      2.6,
      Paint()..color = const Color(0xFFB45309),
    );
    // Yanında ikram tepsisi + çay bardakları
    canvas.drawOval(
      const Rect.fromLTWH(362, 124, 20, 8),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.drawRect(
      const Rect.fromLTWH(367, 117, 5, 8),
      Paint()..color = const Color(0xFFB91C1C),
    );
    canvas.drawRect(
      const Rect.fromLTWH(374, 117, 5, 8),
      Paint()..color = const Color(0xFFB91C1C),
    );
  }

  /// Koltuk takımı (sol & sağ koltuklar, kayınvalide koltuğu) ve dantel örtülü sehpalar.
  void _drawSofasAndLaceCoffeeTables(Canvas canvas) {
    void drawArmchair(Offset center, {required bool facingRight}) {
      final w = 44.0;
      final h = 56.0;
      final rect = Rect.fromCenter(center: center, width: w, height: h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.shift(const Offset(0, 4)),
          const Radius.circular(11),
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.16),
      );
      // Koltuk gövdesi (sıcak krem-gül döşeme)
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(11)),
        Paint()..color = const Color(0xFFE7D3C0),
      );
      // Koltuk sırtlığı
      final backRect = facingRight
          ? Rect.fromLTWH(rect.left, rect.top, 14, h)
          : Rect.fromLTWH(rect.right - 14, rect.top, 14, h);
      canvas.drawRRect(
        RRect.fromRectAndRadius(backRect, const Radius.circular(7)),
        Paint()..color = const Color(0xFFA8553F),
      );
      // Kolçaklar
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rect.left + 2, rect.top, w - 4, 8),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF92400E),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(rect.left + 2, rect.bottom - 8, w - 4, 8),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF92400E),
      );
    }

    // Sol ve sağ koltuk takımı (oturan teyzeler için)
    drawArmchair(const Offset(36, 384), facingRight: true);
    drawArmchair(const Offset(354, 384), facingRight: false);
    drawArmchair(const Offset(40, 476), facingRight: true);
    drawArmchair(const Offset(350, 476), facingRight: false);

    // Dantel örtülü orta/yan sehpalar (sağ-sol alt köşelerde zarif dantel örtü!)
    for (final c in const [Offset(84.0, 536.0), Offset(306.0, 536.0)]) {
      canvas.drawCircle(
        c.translate(0, 3),
        19.0,
        Paint()..color = Colors.black.withValues(alpha: 0.18),
      );
      canvas.drawCircle(c, 18.0, Paint()..color = const Color(0xFF78350F));
      // Beyaz dantel örtü (oyalı kenar)
      canvas.drawCircle(c, 14.0, Paint()..color = const Color(0xFFFFFBEB));
      for (var i = 0; i < 12; i++) {
        final a = i * pi / 6;
        canvas.drawCircle(
          c + Offset(cos(a) * 14.0, sin(a) * 14.0),
          2.4,
          Paint()..color = const Color(0xFFFFFBEB),
        );
      }
      // Sehpa üstünde küçük çay bardağı
      canvas.drawCircle(c, 4.2, Paint()..color = const Color(0xFFE2E8F0));
      canvas.drawCircle(c, 2.5, Paint()..color = const Color(0xFF991B1B));
    }
  }

  /// Salonun sabit parçası: BÜYÜK YEMEK MASASI — kısır, börek, sarma, mantı,
  /// salata, kek, kurabiye, tatlı tepsileri, çay bardakları ve ayranla tıklım tıklım!
  void _drawDiningTableWithFeast(Canvas canvas) {
    final r = AltinGunuLayout.diningTableRect;
    final rr = RRect.fromRectAndRadius(r, const Radius.circular(14));

    // Masa gölgesi & ahşap çerçeve
    canvas.drawRRect(
      rr.shift(const Offset(0, 6)),
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r.inflate(3.5), const Radius.circular(16)),
      Paint()..color = const Color(0xFF78350F),
    );

    // Beyaz işlemeli masa örtüsü & dantel koşucu (runner)
    canvas.drawRRect(rr, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawRRect(
      rr,
      Paint()
        ..color = const Color(0xFFFDE68A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawRect(
      Rect.fromLTWH(r.left + 8, r.center.dy - 9, r.width - 16, 18),
      Paint()..color = const Color(0xFFFCE7F3).withValues(alpha: 0.65),
    );

    // 1) KISIR (sol üst büyük kâse — kırmızı-turuncu bulgur + marul + limon + maydanoz)
    final kisirC = Offset(r.left + 26, r.top + 23);
    canvas.drawCircle(kisirC, 14.5, Paint()..color = const Color(0xFF4ADE80));
    canvas.drawCircle(kisirC, 12.2, Paint()..color = const Color(0xFFEA580C));
    canvas.drawCircle(
      kisirC.translate(-3, -2),
      2.0,
      Paint()..color = const Color(0xFF15803D),
    );
    canvas.drawCircle(
      kisirC.translate(3, 2),
      1.8,
      Paint()..color = const Color(0xFF15803D),
    );
    canvas.drawArc(
      Rect.fromCircle(center: kisirC.translate(5, -4), radius: 4.5),
      0,
      pi,
      true,
      Paint()..color = const Color(0xFFFDE047),
    );

    // 2) BÖREK TEPSİSİ (orta-sol altın çıtır su böreği kareleri)
    final borekRect = Rect.fromLTWH(r.left + 48, r.top + 10, 34, 24);
    canvas.drawRRect(
      RRect.fromRectAndRadius(borekRect, const Radius.circular(4)),
      Paint()..color = const Color(0xFFCBD5E1),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(borekRect.deflate(2.5), const Radius.circular(3)),
      Paint()..color = const Color(0xFFF59E0B),
    );
    final slicePaint = Paint()
      ..color = const Color(0xFF92400E)
      ..strokeWidth = 1.0;
    canvas.drawLine(
      Offset(borekRect.left + 17, borekRect.top + 2.5),
      Offset(borekRect.left + 17, borekRect.bottom - 2.5),
      slicePaint,
    );
    canvas.drawLine(
      Offset(borekRect.left + 2.5, borekRect.center.dy),
      Offset(borekRect.right - 2.5, borekRect.center.dy),
      slicePaint,
    );

    // 3) SARMA TABAĞI (orta-sağ zeytinyağlı yaprak sarmaları + limon)
    final sarmaRect = Rect.fromLTWH(r.left + 88, r.top + 11, 32, 22);
    canvas.drawOval(sarmaRect, Paint()..color = const Color(0xFFF8FAFC));
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            sarmaRect.left + 5 + i * 5.6,
            sarmaRect.top + 5,
            4.4,
            12,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF166534),
      );
    }
    canvas.drawCircle(
      Offset(sarmaRect.right - 6, sarmaRect.center.dy),
      3.4,
      Paint()..color = const Color(0xFFFDE047),
    );

    // 4) MANTI TABAĞI (sağ üst — beyaz yoğurt + kırmızı toz biber sosu!)
    final mantiC = Offset(r.right - 22, r.top + 22);
    canvas.drawCircle(mantiC, 13.0, Paint()..color = const Color(0xFFE2E8F0));
    canvas.drawCircle(mantiC, 10.5, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawCircle(
      mantiC.translate(-2, -1),
      4.2,
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawCircle(
      mantiC.translate(3, 2),
      3.0,
      Paint()..color = const Color(0xFFEA580C),
    );
    canvas.drawCircle(
      mantiC.translate(0, -3),
      1.6,
      Paint()..color = const Color(0xFF16A34A),
    );

    // 5) SALATA KÂSESİ (sol alt — yeşil marul, domates, mısır)
    final saladC = Offset(r.left + 25, r.bottom - 22);
    canvas.drawCircle(saladC, 13.5, Paint()..color = const Color(0xFF22C55E));
    canvas.drawCircle(
      saladC.translate(-4, -2),
      3.2,
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.drawCircle(
      saladC.translate(4, 3),
      3.0,
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.drawCircle(
      saladC.translate(2, -4),
      2.2,
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.drawCircle(
      saladC.translate(-3, 4),
      2.2,
      Paint()..color = const Color(0xFFFACC15),
    );

    // 6) KEK (alt orta-sol — pudra şekerli mozaik/mermer kek!)
    final kekC = Offset(r.left + 58, r.bottom - 21);
    canvas.drawCircle(kekC, 12.0, Paint()..color = const Color(0xFF92400E));
    canvas.drawCircle(kekC, 8.5, Paint()..color = const Color(0xFFFDE68A));
    canvas.drawCircle(kekC, 3.6, Paint()..color = const Color(0xFFFFFBEB));

    // 7) KURABİYE TABAĞI (alt orta — kakaolu ve un kurabiyeleri)
    final cookieC = Offset(r.left + 90, r.bottom - 21);
    canvas.drawCircle(cookieC, 12.0, Paint()..color = const Color(0xFFF1F5F9));
    for (final (dx, dy, col) in const [
      (-4.0, -3.0, Color(0xFFD97706)),
      (4.0, -2.5, Color(0xFF78350F)),
      (-2.0, 4.0, Color(0xFF78350F)),
      (4.5, 3.5, Color(0xFFD97706)),
    ]) {
      canvas.drawCircle(cookieC.translate(dx, dy), 3.2, Paint()..color = col);
    }

    // 8) TATLI TEPSİSİ (alt sağ — şerbetli fıstıklı baklava/tatlı!)
    final tatliRect = Rect.fromLTWH(r.right - 46, r.bottom - 33, 34, 22);
    canvas.drawRRect(
      RRect.fromRectAndRadius(tatliRect, const Radius.circular(4)),
      Paint()..color = const Color(0xFFCBD5E1),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(tatliRect.deflate(2.4), const Radius.circular(3)),
      Paint()..color = const Color(0xFFD97706),
    );
    for (var tx = tatliRect.left + 7; tx < tatliRect.right - 5; tx += 8.0) {
      canvas.drawCircle(
        Offset(tx, tatliRect.center.dy),
        2.0,
        Paint()..color = const Color(0xFF65A30D),
      );
    }

    // 9) ÇAY BARDAKLARI & AYRAN (masa kenarlarında)
    for (final tc in [
      Offset(r.left + 44, r.center.dy),
      Offset(r.right - 48, r.center.dy),
    ]) {
      canvas.drawCircle(tc, 5.2, Paint()..color = const Color(0xFFF8FAFC));
      canvas.drawCircle(tc, 3.3, Paint()..color = const Color(0xFF991B1B));
    }
    // Köpüklü Ayran bardakları
    for (final ac in [
      Offset(r.center.dx - 4, r.center.dy),
      Offset(r.center.dx + 10, r.center.dy),
    ]) {
      canvas.drawCircle(ac, 4.8, Paint()..color = const Color(0xFF93C5FD));
      canvas.drawCircle(ac, 3.6, Paint()..color = Colors.white);
    }
  }

  void _drawAmbientSamovarWisp(Canvas canvas) {
    final t = vm.elapsedTime;
    for (var i = 0; i < 3; i++) {
      final p = ((t * 0.45 + i * 0.33) % 1.0);
      final cx = 348.0 + sin(t * 2.0 + i) * 5.0;
      final cy = 82.0 - p * 26.0;
      canvas.drawCircle(
        Offset(cx, cy),
        4.0 + p * 5.0,
        Paint()..color = Colors.white.withValues(alpha: (1.0 - p) * 0.24),
      );
    }
  }
}
