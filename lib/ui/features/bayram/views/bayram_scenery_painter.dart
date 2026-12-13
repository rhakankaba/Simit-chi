part of 'bayram_painter.dart';

/// Bayram Sabahı sabit sokak arka planı: altın sabah güneşi, karşıda kubbeli mahalle camisi,
/// sağda ve solda yan yana sıralı belirgin renkli Türk mahalle apartmanları (kiremit çatılar,
/// bacalar, perdeli pencereler, çıkma balkonlar, apartman kapıları ve mahalle bakkalı),
/// Arnavut kaldırımlı sokak ve "İyi Bayramlar" flamaları.
extension BayramSceneryPainter on BayramPainter {
  void _drawStaticBayramStreet(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;
    const h = SharedThrowMechanics.worldHeight;

    // 1. Sıcak, aydınlık Bayram Sabahı gökyüzü
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF38BDF8),
          Color(0xFF7DD3FC),
          Color(0xFFFEF3C7),
          Color(0xFFFDE68A),
        ],
        stops: [0.0, 0.46, 0.82, 1.0],
      ).createShader(const Rect.fromLTWH(0, 0, w, 190));
    canvas.drawRect(const Rect.fromLTWH(0, 0, w, 190), skyPaint);

    // Sabah güneşi
    canvas.drawCircle(
      const Offset(316, 56),
      32,
      Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.34),
    );
    canvas.drawCircle(
      const Offset(316, 56),
      18,
      Paint()..color = const Color(0xFFFEF9C3),
    );

    // Pamuk bulutlar
    final cloudPaint = Paint()..color = Colors.white.withValues(alpha: 0.88);
    for (final c in const [Offset(76, 44), Offset(224, 34)]) {
      canvas.drawCircle(c, 13, cloudPaint);
      canvas.drawCircle(c.translate(-13, 4), 10, cloudPaint);
      canvas.drawCircle(c.translate(14, 4), 11, cloudPaint);
    }

    // 2. Arnavut kaldırımlı mahalle sokağı (orta perspektif yol)
    final streetPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFFD6C7B2),
          Color(0xFFC4B39B),
          Color(0xFFAFA08B),
          Color(0xFF968773),
        ],
      ).createShader(const Rect.fromLTWH(0, 176, w, h - 176));
    canvas.drawRect(const Rect.fromLTWH(0, 176, w, h - 176), streetPaint);

    // Sol ve sağ kaldırımlar (apartmanların önündeki yürüme bandı)
    final sidewalkPaint = Paint()..color = const Color(0xFFE7DFD3);
    final curbPaint = Paint()..color = const Color(0xFFB5A795);
    canvas.drawRect(const Rect.fromLTWH(0, 176, 102, h - 176), sidewalkPaint);
    canvas.drawRect(
      const Rect.fromLTWH(w - 102, 176, 102, h - 176),
      sidewalkPaint,
    );
    canvas.drawRect(const Rect.fromLTWH(98, 176, 5, h - 176), curbPaint);
    canvas.drawRect(const Rect.fromLTWH(w - 103, 176, 5, h - 176), curbPaint);

    // Kaldırım taşı çizgileri
    final curbLine = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;
    for (var y = 196.0; y < h; y += 28.0) {
      canvas.drawLine(Offset(0, y), Offset(98, y), curbLine);
      canvas.drawLine(Offset(w - 98, y), Offset(w, y), curbLine);
    }

    // Orta sokak parke taşları dokusu
    final stonePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;
    for (var y = 196.0; y < h; y += 26.0) {
      canvas.drawLine(Offset(103, y), Offset(w - 103, y), stonePaint);
      final shift = ((y ~/ 26) % 2) * 18.0;
      for (var x = 112.0 + shift; x < w - 106; x += 34.0) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 26.0), stonePaint);
      }
    }

    // Alt oyuncu alanı
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 608, w - 68, 66),
        const Radius.circular(18),
      ),
      Paint()..color = const Color(0xFF0F766E).withValues(alpha: 0.24),
    );
  }

  void _drawMosqueAndCourtyard(Canvas canvas) {
    const cx = 195.0;

    // Cami arka bahçe ağaçları (servi & çınar)
    final treePaint = Paint()..color = const Color(0xFF15803D);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(124, 150), width: 28, height: 48),
      treePaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(266, 150), width: 30, height: 48),
      treePaint,
    );

    // Zarif tek minare
    canvas.drawRect(
      const Rect.fromLTWH(242, 66, 12, 92),
      Paint()..color = const Color(0xFFFAF5EE),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(238, 88, 20, 6),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFD6C7B2),
    );
    final spire = Path()
      ..moveTo(241, 66)
      ..lineTo(248, 42)
      ..lineTo(255, 66)
      ..close();
    canvas.drawPath(spire, Paint()..color = const Color(0xFF64748B));
    canvas.drawLine(
      const Offset(248, 42),
      const Offset(248, 34),
      Paint()
        ..color = const Color(0xFFFACC15)
        ..strokeWidth = 2.0,
    );

    // Ana kubbe ve yan kubbecikler
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(cx, 122), width: 88, height: 66),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF64748B),
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(cx - 40, 134),
        width: 36,
        height: 28,
      ),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF78716C),
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(cx + 40, 134),
        width: 36,
        height: 28,
      ),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF78716C),
    );
    canvas.drawLine(
      const Offset(cx, 89),
      const Offset(cx, 77),
      Paint()
        ..color = const Color(0xFFFACC15)
        ..strokeWidth = 2.2,
    );
    canvas.drawCircle(
      const Offset(cx, 75),
      3.0,
      Paint()..color = const Color(0xFFFACC15),
    );

    // Cami cephesi & avlu kapısı
    canvas.drawRect(
      const Rect.fromLTWH(136, 122, 118, 56),
      Paint()..color = const Color(0xFFFFFBEB),
    );
    canvas.drawRect(
      const Rect.fromLTWH(136, 122, 118, 56),
      Paint()
        ..color = const Color(0xFFD6C7B2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    for (final wx in [152.0, 238.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(wx, 148), width: 15, height: 22),
          const Radius.circular(8),
        ),
        Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.65),
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(177, 140, 36, 38),
        const Radius.circular(16),
      ),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawRect(
      const Rect.fromLTWH(177, 158, 36, 20),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawRect(
      const Rect.fromLTWH(102, 170, 66, 10),
      Paint()..color = const Color(0xFFE7E5E4),
    );
    canvas.drawRect(
      const Rect.fromLTWH(222, 170, 66, 10),
      Paint()..color = const Color(0xFFE7E5E4),
    );
  }

  /// Sağ ve sol kaldırım boyunca yan yana sıralanmış, birbirinden tamamen ayrı,
  /// kiremit çatılı, bacalı, pencereli, balkonlu ve kapılı 3'er adet Türk mahalle apartmanı!
  void _drawSideApartmentsAndBalconies(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;

    // =================== SOL SIRA — 3 AYRI APARTMAN ===================
    // 1) Sol Uzak Apartman (Camiye yakın — pastel nane yeşili)
    _drawApartmentBuilding(
      canvas,
      rect: const Rect.fromLTWH(0, 102, 104, 102),
      isLeftSide: true,
      facadeColor: const Color(0xFFD1FAE5),
      sideWallColor: const Color(0xFFA7F3D0),
      roofColor: const Color(0xFFC2410C),
      shutterColor: const Color(0xFF047857),
      houseNo: '8',
      hasDoor: false,
      windowRows: 2,
    );

    // 2) Sol Orta Apartman (Balkondan sepet sarkan + alt kat Bakkal — sıcak kayısı krem!)
    _drawApartmentBuilding(
      canvas,
      rect: const Rect.fromLTWH(0, 194, 92, 208),
      isLeftSide: true,
      facadeColor: const Color(0xFFFDE6C4),
      sideWallColor: const Color(0xFFF3CFA0),
      roofColor: const Color(0xFFB91C1C),
      shutterColor: const Color(0xFF0369A1),
      houseNo: '10',
      hasDoor: true,
      hasBakkalAwning: true,
      hasProtrudingBalcony: true,
      balconyY: 222.0,
      windowRows: 2,
    );

    // 3) Sol Ön Apartman (Giriş merdivenli & balkonlu — sıcak somon-terakota)
    _drawApartmentBuilding(
      canvas,
      rect: const Rect.fromLTWH(0, 408, 86, 152),
      isLeftSide: true,
      facadeColor: const Color(0xFFFECACA),
      sideWallColor: const Color(0xFFFCA5A5),
      roofColor: const Color(0xFF9A3412),
      shutterColor: const Color(0xFF7C2D12),
      houseNo: '12',
      hasDoor: true,
      hasDecorativeBalcony: true,
      balconyY: 454.0,
      windowRows: 1,
    );

    // =================== SAĞ SIRA — 3 AYRI APARTMAN ===================
    // 1) Sağ Uzak Apartman (Camiye yakın — pastel lavanta-krem)
    _drawApartmentBuilding(
      canvas,
      rect: Rect.fromLTWH(w - 104, 102, 104, 102),
      isLeftSide: false,
      facadeColor: const Color(0xFFE0E7FF),
      sideWallColor: const Color(0xFFC7D2FE),
      roofColor: const Color(0xFF9A3412),
      shutterColor: const Color(0xFF3730A3),
      houseNo: '11',
      hasDoor: false,
      windowRows: 2,
    );

    // 2) Sağ Orta Apartman (Balkondan sepet sarkan + asmalı giriş — güneş sarısı!)
    _drawApartmentBuilding(
      canvas,
      rect: Rect.fromLTWH(w - 92, 194, 92, 208),
      isLeftSide: false,
      facadeColor: const Color(0xFFFEF0C7),
      sideWallColor: const Color(0xFFFDE08D),
      roofColor: const Color(0xFFC2410C),
      shutterColor: const Color(0xFF15803D),
      houseNo: '13',
      hasDoor: true,
      hasGrapevine: true,
      hasProtrudingBalcony: true,
      balconyY: 222.0,
      windowRows: 2,
    );

    // 3) Sağ Ön Apartman (Türk bayraklı balkon & kapı — krem-fıstık apartman)
    _drawApartmentBuilding(
      canvas,
      rect: Rect.fromLTWH(w - 86, 408, 86, 152),
      isLeftSide: false,
      facadeColor: const Color(0xFFFEF3C7),
      sideWallColor: const Color(0xFFFCD34D),
      roofColor: const Color(0xFFB45309),
      shutterColor: const Color(0xFF0F766E),
      houseNo: '15',
      hasDoor: true,
      hasDecorativeBalcony: true,
      hasBalconyFlag: true,
      balconyY: 454.0,
      windowRows: 1,
    );
  }

  /// Tek bir belirgin, çatılı, bacalı, çok pencereli, kat çizgili, kapılı ve balkonlu
  /// Türk mahalle apartmanı çizer!
  void _drawApartmentBuilding(
    Canvas canvas, {
    required Rect rect,
    required bool isLeftSide,
    required Color facadeColor,
    required Color sideWallColor,
    required Color roofColor,
    required Color shutterColor,
    required String houseNo,
    required bool hasDoor,
    required int windowRows,
    bool hasBakkalAwning = false,
    bool hasGrapevine = false,
    bool hasProtrudingBalcony = false,
    bool hasDecorativeBalcony = false,
    bool hasBalconyFlag = false,
    double balconyY = 222.0,
  }) {
    final roofH = 18.0;
    final bodyRect = Rect.fromLTWH(
      rect.left,
      rect.top + roofH,
      rect.width,
      rect.height - roofH,
    );
    final sideStripW = 14.0;
    final frontLeft = isLeftSide ? bodyRect.left : bodyRect.left + sideStripW;
    final frontW = bodyRect.width - sideStripW;
    final sideLeft = isLeftSide ? bodyRect.right - sideStripW : bodyRect.left;

    // 1. Bina taban gölgesi (kaldırıma düşen derinlik gölgesi)
    canvas.drawRect(
      Rect.fromLTWH(
        isLeftSide ? bodyRect.right - 2 : bodyRect.left - 8,
        bodyRect.top + 8,
        10,
        bodyRect.height - 4,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.14),
    );

    // 2. Ana ön cephe ve sokağa bakan 2.5D yan cephe
    canvas.drawRect(
      Rect.fromLTWH(frontLeft, bodyRect.top, frontW, bodyRect.height),
      Paint()..color = facadeColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(sideLeft, bodyRect.top, sideStripW, bodyRect.height),
      Paint()..color = sideWallColor,
    );
    // Köşe dış hat ve apartmanlar arası net ayrım çizgisi
    canvas.drawRect(
      bodyRect,
      Paint()
        ..color = const Color(0xFF57534E).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawLine(
      Offset(
        isLeftSide ? bodyRect.right - sideStripW : bodyRect.left + sideStripW,
        bodyRect.top,
      ),
      Offset(
        isLeftSide ? bodyRect.right - sideStripW : bodyRect.left + sideStripW,
        bodyRect.bottom,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.16)
        ..strokeWidth = 1.2,
    );

    // 3. Kiremit çatı + baca + çatı saçak gölgesi (binayı anında "ev/apartman" yapar!)
    final chimneyX = isLeftSide ? rect.left + 14 : rect.right - 24;
    canvas.drawRect(
      Rect.fromLTWH(chimneyX, rect.top - 7, 10, 12),
      Paint()..color = const Color(0xFF7C2D12),
    );
    canvas.drawRect(
      Rect.fromLTWH(chimneyX - 2, rect.top - 9, 14, 3),
      Paint()..color = const Color(0xFF44403C),
    );

    final roofPath = Path()
      ..moveTo(rect.left - 2, rect.top + roofH + 2)
      ..lineTo(rect.left + (isLeftSide ? 4 : 12), rect.top)
      ..lineTo(rect.right - (isLeftSide ? 12 : 4), rect.top)
      ..lineTo(rect.right + 2, rect.top + roofH + 2)
      ..close();
    canvas.drawPath(roofPath, Paint()..color = roofColor);
    // Kiremit oluk çizgileri
    final tilePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.22)
      ..strokeWidth = 1.2;
    for (var tx = rect.left + 10; tx < rect.right - 6; tx += 12) {
      canvas.drawLine(
        Offset(tx, rect.top + 2),
        Offset(tx + (isLeftSide ? 2 : -2), rect.top + roofH + 1),
        tilePaint,
      );
    }
    // Saçak altı gölge
    canvas.drawRect(
      Rect.fromLTWH(bodyRect.left, bodyRect.top, bodyRect.width, 4),
      Paint()..color = Colors.black.withValues(alpha: 0.15),
    );

    // 4. Kat arası beton silme çizgileri
    final floorPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..strokeWidth = 2.0;
    if (bodyRect.height > 120) {
      canvas.drawLine(
        Offset(bodyRect.left, bodyRect.top + 56),
        Offset(bodyRect.right, bodyRect.top + 56),
        floorPaint,
      );
      canvas.drawLine(
        Offset(bodyRect.left, bodyRect.top + 114),
        Offset(bodyRect.right, bodyRect.top + 114),
        floorPaint,
      );
    }

    // 5. Çerçeveli, bölmeli, perdeli & panjurlu pencereler
    final winW = 24.0;
    final winH = 26.0;
    for (var row = 0; row < windowRows; row++) {
      final wy = bodyRect.top + 14.0 + row * 56.0;
      if (hasProtrudingBalcony && (wy - balconyY).abs() < 26) continue;
      if (hasDecorativeBalcony && (wy - balconyY).abs() < 26) continue;
      final xs = frontW > 66
          ? [frontLeft + 10.0, frontLeft + frontW - winW - 10.0]
          : [frontLeft + (frontW - winW) / 2];
      for (final wx in xs) {
        _drawFramedWindow(
          canvas,
          Rect.fromLTWH(wx, wy, winW, winH),
          shutterColor: shutterColor,
        );
      }
    }

    // 6. Çıkma Balkon (teyzenin sepet sarkıttığı veya dekoratif bayram balkonu)
    if (hasProtrudingBalcony || hasDecorativeBalcony) {
      final bLeft = isLeftSide ? frontLeft + 6.0 : frontLeft + 4.0;
      final bW = frontW - 4.0;
      final bRect = Rect.fromLTWH(bLeft, balconyY, bW, 24.0);
      // Balkon kapısı (arkada)
      canvas.drawRect(
        Rect.fromLTWH(bRect.center.dx - 11, balconyY - 22, 22, 24),
        Paint()..color = const Color(0xFFBAE6FD),
      );
      canvas.drawRect(
        Rect.fromLTWH(bRect.center.dx - 11, balconyY - 22, 22, 24),
        Paint()
          ..color = const Color(0xFF78350F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      // Balkon altı gölge & beton taban
      canvas.drawRect(
        Rect.fromLTWH(bRect.left, bRect.bottom, bRect.width, 5),
        Paint()..color = Colors.black.withValues(alpha: 0.20),
      );
      canvas.drawRect(
        Rect.fromLTWH(bRect.left - 2, bRect.bottom - 5, bRect.width + 4, 6),
        Paint()..color = const Color(0xFFE7E5E4),
      );
      // Demir korkuluk
      canvas.drawRect(
        Rect.fromLTWH(bRect.left, bRect.top, bRect.width, bRect.height - 5),
        Paint()..color = const Color(0xFF1E293B).withValues(alpha: 0.14),
      );
      for (var bx = bRect.left + 4; bx <= bRect.right - 2; bx += 9.0) {
        canvas.drawLine(
          Offset(bx, bRect.top),
          Offset(bx, bRect.bottom - 5),
          Paint()
            ..color = const Color(0xFF334155)
            ..strokeWidth = 1.8,
        );
      }
      canvas.drawLine(
        Offset(bRect.left - 2, bRect.top),
        Offset(bRect.right + 2, bRect.top),
        Paint()
          ..color = const Color(0xFF1E293B)
          ..strokeWidth = 2.8,
      );
      // Sardunya saksısı
      canvas.drawRect(
        Rect.fromLTWH(bRect.left + 6, bRect.top - 5, 18, 6),
        Paint()..color = const Color(0xFFB45309),
      );
      canvas.drawCircle(
        Offset(bRect.left + 11, bRect.top - 7),
        3.8,
        Paint()..color = const Color(0xFFEF4444),
      );
      canvas.drawCircle(
        Offset(bRect.left + 18, bRect.top - 7),
        3.8,
        Paint()..color = const Color(0xFF16A34A),
      );

      // Sağ ön apartman balkonunda küçük kırmızı Türk bayrağı süsü
      if (hasBalconyFlag) {
        final flagRect = Rect.fromLTWH(bRect.right - 24, bRect.top + 3, 20, 13);
        canvas.drawRect(flagRect, Paint()..color = const Color(0xFFDC2626));
        canvas.drawCircle(
          flagRect.center.translate(-2, 0),
          3.4,
          Paint()..color = Colors.white,
        );
        canvas.drawCircle(
          flagRect.center.translate(-0.7, 0),
          2.6,
          Paint()..color = const Color(0xFFDC2626),
        );
      }
    }

    // 7. Zemin kat Bakkal tentesi / asma / apartman giriş kapısı ve kapı numarası!
    if (hasBakkalAwning) {
      final awY = bodyRect.bottom - 56.0;
      for (var i = 0; i < 6; i++) {
        canvas.drawRect(
          Rect.fromLTWH(frontLeft + i * (frontW / 6), awY, frontW / 6, 15),
          Paint()
            ..color = i.isEven
                ? const Color(0xFF0284C7)
                : const Color(0xFFFFFBEB),
        );
      }
      _drawText(
        canvas,
        'BAKKAL',
        Offset(frontLeft + frontW / 2, awY - 7),
        fontSize: 8.5,
        color: const Color(0xFF1E3A8A),
        bold: true,
      );
    }

    if (hasGrapevine) {
      final gvY = bodyRect.bottom - 52.0;
      for (var i = 0; i < 5; i++) {
        canvas.drawCircle(
          Offset(frontLeft + 8.0 + i * 14.0, gvY + (i.isEven ? 0 : 4)),
          8.0,
          Paint()..color = const Color(0xFF16A34A),
        );
      }
    }

    if (hasDoor) {
      final doorW = 24.0;
      final doorH = 38.0;
      final doorX = frontLeft + (frontW - doorW) / 2;
      final doorY = bodyRect.bottom - doorH;
      // Taş basamak
      canvas.drawRect(
        Rect.fromLTWH(doorX - 4, bodyRect.bottom - 3, doorW + 8, 5),
        Paint()..color = const Color(0xFFD6D3D1),
      );
      // Ahşap apartman kapısı + üst cam
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(doorX, doorY, doorW, doorH),
          topLeft: const Radius.circular(6),
          topRight: const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFF78350F),
      );
      canvas.drawRect(
        Rect.fromLTWH(doorX + 4, doorY + 5, doorW - 8, 12),
        Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.78),
      );
      // Kapı kolu
      canvas.drawCircle(
        Offset(doorX + doorW - 5, doorY + 23),
        1.8,
        Paint()..color = const Color(0xFFFACC15),
      );
      // Mavi kapı numarası tabelası
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(doorX + doorW + 3, doorY + 4, 15, 11),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF1D4ED8),
      );
      _drawText(
        canvas,
        houseNo,
        Offset(doorX + doorW + 10.5, doorY + 9.5),
        fontSize: 7.5,
        color: Colors.white,
        bold: true,
      );
    }
  }

  void _drawFramedWindow(Canvas canvas, Rect r, {required Color shutterColor}) {
    // Yan panjurlar
    canvas.drawRect(
      Rect.fromLTWH(r.left - 4, r.top, 4, r.height),
      Paint()..color = shutterColor,
    );
    canvas.drawRect(
      Rect.fromLTWH(r.right, r.top, 4, r.height),
      Paint()..color = shutterColor,
    );
    // Pencere camı
    canvas.drawRect(r, Paint()..color = const Color(0xFFBAE6FD));
    // Üstte beyaz dantel perde köşeleri
    final curtainL = Path()
      ..moveTo(r.left, r.top)
      ..lineTo(r.center.dx, r.top)
      ..quadraticBezierTo(r.left + 5, r.center.dy, r.left, r.bottom - 5)
      ..close();
    final curtainR = Path()
      ..moveTo(r.right, r.top)
      ..lineTo(r.center.dx, r.top)
      ..quadraticBezierTo(r.right - 5, r.center.dy, r.right, r.bottom - 5)
      ..close();
    final curtPaint = Paint()..color = Colors.white.withValues(alpha: 0.72);
    canvas.drawPath(curtainL, curtPaint);
    canvas.drawPath(curtainR, curtPaint);

    // Beyaz pencere çerçevesi + artı bölme
    final framePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawRect(r, framePaint);
    canvas.drawLine(
      Offset(r.center.dx, r.top),
      Offset(r.center.dx, r.bottom),
      framePaint,
    );
    canvas.drawLine(
      Offset(r.left, r.center.dy),
      Offset(r.right, r.center.dy),
      framePaint,
    );
    // Denizlik (pencere pervazı)
    canvas.drawRect(
      Rect.fromLTWH(r.left - 3, r.bottom, r.width + 6, 3.5),
      Paint()..color = const Color(0xFFE7E5E4),
    );
  }

  void _drawOverheadBayramPennants(Canvas canvas) {
    const a = Offset(86.0, 118.0);
    const b = Offset(304.0, 118.0);
    const cx = 195.0;
    const cy = 140.0;
    final rope = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(cx, cy, b.dx, b.dy);
    canvas.drawPath(
      rope,
      Paint()
        ..color = const Color(0xFF475569)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    const colors = [
      Color(0xFFEF4444),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFF0EA5E9),
      Color(0xFFEC4899),
    ];
    for (var i = 1; i < 11; i++) {
      final t = i / 11.0;
      final inv = 1.0 - t;
      final px = inv * inv * a.dx + 2 * inv * t * cx + t * t * b.dx;
      final py = inv * inv * a.dy + 2 * inv * t * cy + t * t * b.dy;
      final tri = Path()
        ..moveTo(px - 6, py)
        ..lineTo(px + 6, py)
        ..lineTo(px, py + 11)
        ..close();
      canvas.drawPath(tri, Paint()..color = colors[i % colors.length]);
    }
  }

  void _drawMorningBirds(Canvas canvas) {
    final t = vm.elapsedTime;
    final wing = sin(t * 7.0) * 3.0;
    for (var i = 0; i < 3; i++) {
      final bx = ((t * (18 + i * 5) + i * 120) % 430) - 20;
      final by = 44.0 + i * 16.0 + sin(t * 2.5 + i) * 4.0;
      final p = Paint()
        ..color = Colors.white.withValues(alpha: 0.9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(bx - 6, by - wing), Offset(bx, by), p);
      canvas.drawLine(Offset(bx, by), Offset(bx + 6, by - wing), p);
    }
  }
}
