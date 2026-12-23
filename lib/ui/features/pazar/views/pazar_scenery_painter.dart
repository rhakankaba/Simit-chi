part of 'pazar_painter.dart';

/// Semt Pazarı yolu, tezgahlar, pazarcı tezgah ürünleri ve rüzgar çizimleri.
extension PazarSceneryPainter on PazarPainter {
  void _drawStaticBackgroundAndRoad(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;
    const h = SharedThrowMechanics.worldHeight;

    // 1. Sıcak açık hava gökyüzü ve pazar meydanı zemini
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, 138),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF38BDF8), Color(0xFFBAE6FD), Color(0xFFFEF3C7)],
        ).createShader(const Rect.fromLTWH(0, 0, w, 138)),
    );

    // Uzak mahalle evleri silueti (sıcak pastel tonlar)
    final houseColors = [
      const Color(0xFFFDE68A),
      const Color(0xFFFECACA),
      const Color(0xFFBFDBFE),
      const Color(0xFFD9F99D),
      const Color(0xFFFED7AA),
    ];
    for (var i = 0; i < 7; i++) {
      final hx = i * 58.0 - 6;
      final hh = 42.0 + (i % 3) * 14.0;
      canvas.drawRect(
        Rect.fromLTWH(hx, 132 - hh, 54, hh),
        Paint()..color = houseColors[i % houseColors.length],
      );
      final roof = Path()
        ..moveTo(hx - 3, 132 - hh)
        ..lineTo(hx + 27, 132 - hh - 16)
        ..lineTo(hx + 57, 132 - hh)
        ..close();
      canvas.drawPath(roof, Paint()..color = const Color(0xFFC2410C));
    }

    // Pazar meydanı yan kaldırımları
    canvas.drawRect(
      const Rect.fromLTWH(0, 132, w, h - 132),
      Paint()..color = const Color(0xFFE7D8C1),
    );

    // Ortadaki ana yürüyüş yolu (kilitli parke taşlı pazar yolu)
    canvas.drawRect(
      const Rect.fromLTWH(
        PazarLayout.roadLeft,
        132,
        PazarLayout.roadRight - PazarLayout.roadLeft,
        h - 132,
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD6C5AE), Color(0xFFC9B49A), Color(0xFFBFA88B)],
        ).createShader(const Rect.fromLTWH(114, 132, 162, h - 132)),
    );

    // Kaldırım kenar bordürleri
    final curbPaint = Paint()
      ..color = const Color(0xFF9C8468)
      ..strokeWidth = 2.6;
    canvas.drawLine(
      const Offset(PazarLayout.roadLeft, 132),
      const Offset(PazarLayout.roadLeft, h),
      curbPaint,
    );
    canvas.drawLine(
      const Offset(PazarLayout.roadRight, 132),
      const Offset(PazarLayout.roadRight, h),
      curbPaint,
    );

    // Parke taşı çizgileri
    final stonePaint = Paint()
      ..color = const Color(0xFF8C7355).withValues(alpha: 0.22)
      ..strokeWidth = 1.0;
    for (var y = 148.0; y < h; y += 26) {
      canvas.drawLine(
        Offset(PazarLayout.roadLeft + 4, y),
        Offset(PazarLayout.roadRight - 4, y),
        stonePaint,
      );
      final stagger = ((y ~/ 26).isEven) ? 0.0 : 18.0;
      for (
        var x = PazarLayout.roadLeft + 18 + stagger;
        x < PazarLayout.roadRight - 8;
        x += 36
      ) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 26), stonePaint);
      }
    }

    // Üstte rengarenk semt pazarı süs bayrak ipi (sabit)
    canvas.drawLine(
      const Offset(0, 126),
      const Offset(w, 126),
      Paint()
        ..color = const Color(0xFF78350F)
        ..strokeWidth = 1.6,
    );
  }

  void _drawBuntingFlags(Canvas canvas) {
    const flagColors = [
      Color(0xFFEF4444),
      Color(0xFFF59E0B),
      Color(0xFF10B981),
      Color(0xFF3B82F6),
      Color(0xFFEC4899),
    ];
    for (var i = 0; i < 16; i++) {
      final fx = 6.0 + i * 24.5;
      final sway =
          sin(vm.elapsedTime * 3.0 + i) * (vm.isWindActive ? 6.0 : 1.5);
      final flag = Path()
        ..moveTo(fx, 126)
        ..lineTo(fx + 18, 126)
        ..lineTo(fx + 9 + sway, 141)
        ..close();
      canvas.drawPath(flag, Paint()..color = flagColors[i % flagColors.length]);
    }
  }

  void _drawStallVendorBody(
    Canvas canvas,
    PazarStallDefinition stall,
    PazarCustomerInstance? hungryCustomer,
  ) {
    final p = stall.vendorSpot;
    final isShouting =
        vm.activeVendorStallId == stall.id && vm.vendorBubbleTimer > 0;
    final isWaitingSimit =
        hungryCustomer != null &&
        hungryCustomer.status == PazarCustomerStatus.waiting;
    final isServed =
        hungryCustomer != null &&
        hungryCustomer.status == PazarCustomerStatus.served;

    final t = vm.elapsedTime;
    // Simit istediğinde dikkat çekici zıplama + sallanma animasyonu!
    final jumpY = isWaitingSimit
        ? -sin(t * 11.5).abs() * 7.5
        : (isShouting
              ? -sin(t * 8.0).abs() * 3.0
              : sin(t * 2.8 + stall.id) * 1.1);
    final leanAngle = isWaitingSimit ? sin(t * 12.0) * 0.12 : 0.0;
    final armWave = sin(t * 14.5);

    // Zemin gölgesi (zıplarken hafifçe küçülür)
    final shadowScale = isWaitingSimit ? (1.0 - (-jumpY / 26.0)) : 1.0;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(p.dx, p.dy + 20),
        width: 34 * shadowScale,
        height: 11 * shadowScale,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.30),
    );

    // Simit istediğinde tezgah sahibinin etrafında genişleyen dikkat çekici altın radar dalgaları!
    if (isWaitingSimit) {
      for (var k = 0; k < 2; k++) {
        final phase = (t * 1.45 + k * 0.5) % 1.0;
        final radius = 18.0 + phase * 24.0;
        final alpha = (1.0 - phase) * 0.78;
        canvas.drawCircle(
          Offset(p.dx, p.dy + 2),
          radius,
          Paint()
            ..color = const Color(0xFFFACC15).withValues(alpha: alpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
        );
      }
      // Hafif parlak sıcak zemin ışığı
      canvas.drawCircle(
        Offset(p.dx, p.dy + 2),
        22,
        Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.24),
      );
    }

    canvas.save();
    canvas.translate(p.dx, p.dy + jumpY);
    canvas.rotate(leanAngle);

    // Ayaklar / ayakkabılar (tam boy önde görünüm)
    canvas.drawOval(
      const Rect.fromLTWH(-10, 15, 8, 5),
      Paint()..color = const Color(0xFF292524),
    );
    canvas.drawOval(
      const Rect.fromLTWH(2, 15, 8, 5),
      Paint()..color = const Color(0xFF292524),
    );

    // Gövde & renkli pazarcı önlüğü
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -4, 28, 22),
        const Radius.circular(8),
      ),
      Paint()..color = stall.vendorShirtColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9, 0, 18, 17),
        const Radius.circular(4),
      ),
      Paint()..color = stall.vendorApronColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -4, 28, 22),
        const Radius.circular(8),
      ),
      Paint()
        ..color = const Color(0xFF292524).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    // Kollar: simit isterken İKİ KOLUNU BİRDEN havaya kaldırıp coşkuyla sallar!
    final armPaint = Paint()
      ..color = const Color(0xFFF3C6A5)
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round;
    if (isWaitingSimit) {
      canvas.drawLine(
        const Offset(-11, 0),
        Offset(-18, -16 + armWave * 5.0),
        armPaint,
      );
      canvas.drawLine(
        const Offset(11, 0),
        Offset(18, -16 - armWave * 5.0),
        armPaint,
      );
    } else if (isShouting) {
      final armX = stall.isLeftSide ? 12.0 : -12.0;
      canvas.drawLine(
        Offset(armX, 1),
        Offset(armX * 1.4, -14 + armWave * 3.5),
        armPaint,
      );
    }

    // Baş (kadın pazarcı için başörtülü, erkek pazarcı için saçlı/kasketli)
    if (stall.vendorIsFemale) {
      canvas.drawCircle(
        const Offset(0, -13),
        11.0,
        Paint()..color = stall.vendorApronColor,
      );
    } else {
      canvas.drawCircle(
        const Offset(0, -14),
        10.2,
        Paint()..color = const Color(0xFF3F2312),
      );
    }
    canvas.drawCircle(
      const Offset(0, -12),
      8.4,
      Paint()..color = const Color(0xFFF3C6A5),
    );
    // Gözler, ağız / bıyık (simit isterken heyecanla açık ağız!)
    canvas.drawCircle(
      const Offset(-2.8, -13.4),
      1.3,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      const Offset(2.8, -13.4),
      1.3,
      Paint()..color = const Color(0xFF1F2937),
    );
    if (stall.vendorHasMustache) {
      canvas.drawArc(
        const Rect.fromLTWH(-4.8, -11.5, 9.6, 4.2),
        pi,
        pi,
        false,
        Paint()
          ..color = const Color(0xFF3F2312)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.1,
      );
    }
    if (isWaitingSimit || isShouting) {
      canvas.drawOval(
        const Rect.fromLTWH(-2.4, -9.8, 4.8, 3.6),
        Paint()..color = const Color(0xFF9F1239),
      );
    } else if (!stall.vendorHasMustache) {
      canvas.drawArc(
        const Rect.fromLTWH(-3, -10.8, 6, 3.8),
        0.1,
        pi - 0.2,
        false,
        Paint()
          ..color = const Color(0xFF9F1239)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
    }

    if (isServed) {
      _drawSimitIcon(canvas, const Offset(0, 4), 6.8, 0.25);
    }

    canvas.restore();
  }

  void _drawHungryVendorOverlay(
    Canvas canvas,
    PazarStallDefinition stall,
    PazarCustomerInstance c, {
    required bool isLocked,
  }) {
    final p = stall.vendorSpot;
    final t = vm.elapsedTime;
    if (c.status == PazarCustomerStatus.waiting) {
      final pulse = 1.0 + 0.1 * sin(t * 12);
      canvas.drawCircle(
        p,
        26 * pulse,
        Paint()
          ..color = isLocked ? const Color(0xFF22C55E) : const Color(0xFFFACC15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 3.2 : 2.2,
      );

      // Sabır çubuğu
      const barW = 44.0;
      final bx = p.dx - barW / 2;
      final by = p.dy - 36;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx - 1, by - 1, barW + 2, 7.0),
          const Radius.circular(3.5),
        ),
        Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.88),
      );
      final ratio = c.patienceRatio;
      final barColor = vm.isZabitaActive
          ? const Color(0xFF60A5FA)
          : (ratio < 0.35
                ? const Color(0xFFEF4444)
                : (ratio < 0.62
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFF4ADE80)));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, barW * ratio, 5.0),
          const Radius.circular(2.5),
        ),
        Paint()..color = barColor,
      );

      // Zıplayan, mini simit ikonlu çok dikkat çekici "SİMİT!" çağrı balonu!
      final calloutY = by - 15 - sin(t * 11.5).abs() * 4.5;
      final badgeRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(p.dx, calloutY), width: 72, height: 20),
        const Radius.circular(10),
      );
      canvas.drawRRect(badgeRect, Paint()..color = const Color(0xFF9A3412));
      canvas.drawRRect(
        badgeRect,
        Paint()
          ..color = const Color(0xFFFEF08A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      _drawSimitIcon(canvas, Offset(p.dx - 23, calloutY), 5.0, t * 3.0);
      _drawText(
        canvas,
        'SİMİT!',
        Offset(p.dx + 8, calloutY),
        fontSize: 9.2,
        color: const Color(0xFFFEF08A),
        bold: true,
      );
    }

    if (c.speech.isNotEmpty && c.speechTimer > 0) {
      final alpha = (c.speechTimer * 2.0).clamp(0.0, 1.0);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(p.dx, p.dy - 40),
          width: 108,
          height: 22,
        ),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: alpha),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = const Color(0xFFD97706).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      _drawText(
        canvas,
        c.speech,
        Offset(p.dx, p.dy - 40),
        fontSize: 8.5,
        color: const Color(0xFF78350F).withValues(alpha: alpha),
        bold: true,
      );
    }
  }

  void _drawStall(Canvas canvas, PazarStallDefinition stall) {
    final r = stall.rect;

    // Tezgah ahşap gövdesi & gölgesi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        r.shift(const Offset(0, 4)),
        const Radius.circular(8),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(8)),
      Paint()..color = const Color(0xFF92400E),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(r.deflate(4), const Radius.circular(6)),
      Paint()..color = const Color(0xFFFDF6E3),
    );

    // Tezgah üstü renkli ürünler
    _drawStallProducts(canvas, stall);

    // Çizgili pazar tentesi (üst kenar)
    final awningRect = Rect.fromLTWH(r.left - 2, r.top - 10, r.width + 4, 24);
    const stripes = 6;
    final sw = awningRect.width / stripes;
    for (var i = 0; i < stripes; i++) {
      canvas.drawRect(
        Rect.fromLTWH(
          awningRect.left + i * sw,
          awningRect.top,
          sw,
          awningRect.height,
        ),
        Paint()..color = i.isEven ? stall.awningPrimary : stall.awningSecondary,
      );
    }
    canvas.drawRect(
      awningRect,
      Paint()
        ..color = const Color(0xFF451A03)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // El yazısı kağıt tabela (kodla çizilmiş karton + mandal + keçeli kalem yazı!)
    final cardRect = Rect.fromCenter(
      center: Offset(r.center.dx, r.bottom - 28),
      width: r.width - 8,
      height: 40,
    );
    canvas.save();
    canvas.translate(cardRect.center.dx, cardRect.center.dy);
    canvas.rotate(stall.isLeftSide ? -0.04 : 0.04);
    final localCard = Rect.fromCenter(
      center: Offset.zero,
      width: cardRect.width,
      height: cardRect.height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        localCard.shift(const Offset(1, 2)),
        const Radius.circular(4),
      ),
      Paint()..color = Colors.black26,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(localCard, const Radius.circular(4)),
      Paint()..color = const Color(0xFFFFFBEB),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(localCard, const Radius.circular(4)),
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    // Üstte minik kırmızı mandal
    canvas.drawRect(
      const Rect.fromLTWH(-4, -23, 8, 6),
      Paint()..color = const Color(0xFFDC2626),
    );
    _drawText(
      canvas,
      stall.signText,
      Offset.zero,
      fontSize: 8.1,
      color: const Color(0xFF1C1917),
      bold: true,
      maxWidth: cardRect.width - 6,
    );
    canvas.restore();
  }

  void _drawStallProducts(Canvas canvas, PazarStallDefinition stall) {
    final inner = Rect.fromLTWH(
      stall.rect.left + 6,
      stall.rect.top + 16,
      stall.rect.width - 12,
      64,
    );
    final outline = Paint()
      ..color = const Color(0xFF3B2314)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeJoin = StrokeJoin.round;

    // Tüm tezgahlarda üstte metal askı demiri
    final railY = inner.top + 5;
    canvas.drawLine(
      Offset(inner.left + 2, railY),
      Offset(inner.right - 2, railY),
      Paint()
        ..color = const Color(0xFF64748B)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    switch (stall.kind) {
      case PazarStallKind.salvar:
        // Sol 1: Belden büzgülü, bol paçalı, çiçek desenli 2 adet gerçek kadın şalvarı!
        const salvarPalette = [
          (Color(0xFFDB2777), Color(0xFFFEF08A)), // Fuşya + sarı çiçek
          (Color(0xFF0D9488), Color(0xFFFBCFE8)), // Turkuaz + pembe çiçek
        ];
        for (var i = 0; i < 2; i++) {
          final cx = inner.left + 23 + i * 44.0;
          final topY = railY + 3;
          final (baseColor, flowerColor) = salvarPalette[i];

          // Mandal
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(cx - 8, railY),
              width: 3.5,
              height: 6,
            ),
            Paint()..color = const Color(0xFFB45309),
          );
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(cx + 8, railY),
              width: 3.5,
              height: 6,
            ),
            Paint()..color = const Color(0xFFB45309),
          );

          // Bol balon paçalı şalvar silueti (bel + iki kabarık bacak + dar bilek lastiği)
          final p = Path()
            ..moveTo(cx - 11, topY)
            ..lineTo(cx + 11, topY)
            // Sağ bol balon paça
            ..cubicTo(
              cx + 21,
              topY + 14,
              cx + 22,
              topY + 34,
              cx + 11,
              topY + 46,
            )
            ..lineTo(cx + 5, topY + 46)
            // İç ağ kıvrımı (şalvarın karakteristik düşük ağı)
            ..quadraticBezierTo(cx + 2, topY + 33, cx, topY + 29)
            ..quadraticBezierTo(cx - 2, topY + 33, cx - 5, topY + 46)
            ..lineTo(cx - 11, topY + 46)
            // Sol bol balon paça
            ..cubicTo(cx - 22, topY + 34, cx - 21, topY + 14, cx - 11, topY)
            ..close();
          canvas.drawPath(p, Paint()..color = baseColor);
          canvas.drawPath(p, outline);

          // Bel büzgü lastiği & paça lastikleri
          canvas.drawRect(
            Rect.fromLTWH(cx - 11, topY, 22, 4.5),
            Paint()..color = Colors.black.withValues(alpha: 0.16),
          );
          canvas.drawLine(
            Offset(cx - 10, topY + 44),
            Offset(cx - 5, topY + 44),
            Paint()
              ..color = Colors.white70
              ..strokeWidth = 1.4,
          );
          canvas.drawLine(
            Offset(cx + 5, topY + 44),
            Offset(cx + 10, topY + 44),
            Paint()
              ..color = Colors.white70
              ..strokeWidth = 1.4,
          );

          // Kumaş pilisi + minik papatya çiçek desenleri
          for (final fc in [
            Offset(cx - 10, topY + 18),
            Offset(cx + 9, topY + 16),
            Offset(cx - 11, topY + 32),
            Offset(cx + 10, topY + 31),
          ]) {
            canvas.drawCircle(fc, 2.7, Paint()..color = flowerColor);
            canvas.drawCircle(fc, 1.1, Paint()..color = Colors.white);
          }
        }

      case PazarStallKind.abiye:
        // Sol 2: Askıda asılı 3 adet belden oturtmalı, taşlı abiye elbise!
        const gowns = [
          (Color(0xFFBE123C), Color(0xFFFDE047)), // Bordo-yakut
          (Color(0xFF1D4ED8), Color(0xFFBAE6FD)), // Saks mavisi
          (Color(0xFF047857), Color(0xFFFDE68A)), // Zümrüt yeşili
        ];
        for (var i = 0; i < 3; i++) {
          final cx = inner.left + 16 + i * 29.0;
          final topY = railY + 5;
          final (dressColor, sparkle) = gowns[i];

          // Metal askı kancası & omuzları
          final hanger = Path()
            ..moveTo(cx, railY - 1)
            ..lineTo(cx, topY + 2)
            ..moveTo(cx - 8, topY + 5)
            ..lineTo(cx, topY + 1)
            ..lineTo(cx + 8, topY + 5);
          canvas.drawPath(
            hanger,
            Paint()
              ..color = const Color(0xFF475569)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.3,
          );

          // Askılı üst korsaj + ince bel + kloş uzun abiye etek
          final gown = Path()
            ..moveTo(cx - 6, topY + 6)
            ..lineTo(cx - 4, topY + 18)
            ..quadraticBezierTo(cx - 11, topY + 34, cx - 12, topY + 48)
            ..quadraticBezierTo(cx, topY + 52, cx + 12, topY + 48)
            ..quadraticBezierTo(cx + 11, topY + 34, cx + 4, topY + 18)
            ..lineTo(cx + 6, topY + 6)
            // Kalp yaka (sweetheart neckline)
            ..quadraticBezierTo(cx + 2.5, topY + 9, cx, topY + 10.5)
            ..quadraticBezierTo(cx - 2.5, topY + 9, cx - 6, topY + 6)
            ..close();
          canvas.drawPath(gown, Paint()..color = dressColor);
          canvas.drawPath(gown, outline);

          // Parlak bel kemeri
          canvas.drawLine(
            Offset(cx - 4.5, topY + 18.5),
            Offset(cx + 4.5, topY + 18.5),
            Paint()
              ..color = sparkle
              ..strokeWidth = 2.4
              ..strokeCap = StrokeCap.round,
          );
          // Etek pilisi & sim parıltıları
          canvas.drawLine(
            Offset(cx - 2, topY + 22),
            Offset(cx - 6, topY + 46),
            Paint()
              ..color = Colors.white.withValues(alpha: 0.25)
              ..strokeWidth = 1.1,
          );
          canvas.drawLine(
            Offset(cx + 2, topY + 22),
            Offset(cx + 6, topY + 46),
            Paint()
              ..color = Colors.black.withValues(alpha: 0.18)
              ..strokeWidth = 1.1,
          );
          canvas.drawCircle(
            Offset(cx, topY + 13),
            1.3,
            Paint()..color = sparkle,
          );
          canvas.drawCircle(
            Offset(cx - 4, topY + 34),
            1.1,
            Paint()..color = sparkle,
          );
          canvas.drawCircle(
            Offset(cx + 4, topY + 40),
            1.1,
            Paint()..color = sparkle,
          );
        }

      case PazarStallKind.icCamasiri:
        // Sağ 1: "İkizlere takke" — askıda 2 zarif sütyen + altta pamuklu atlet ve külot!
        const braColors = [Color(0xFFF472B6), Color(0xFF60A5FA)];
        for (var i = 0; i < 2; i++) {
          final cx = inner.left + 23 + i * 44.0;
          final topY = railY + 5;
          final c = braColors[i];

          // Askı ipleri
          final strapPaint = Paint()
            ..color = c
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4;
          canvas.drawLine(
            Offset(cx - 9, railY),
            Offset(cx - 8, topY + 7),
            strapPaint,
          );
          canvas.drawLine(
            Offset(cx + 9, railY),
            Offset(cx + 8, topY + 7),
            strapPaint,
          );

          // İki kuplu sütyen silueti
          final leftCup = Path()
            ..moveTo(cx - 15, topY + 13)
            ..quadraticBezierTo(cx - 13, topY + 4, cx - 7, topY + 5)
            ..quadraticBezierTo(cx - 2, topY + 7, cx, topY + 13)
            ..quadraticBezierTo(cx - 8, topY + 17, cx - 15, topY + 13)
            ..close();
          final rightCup = Path()
            ..moveTo(cx, topY + 13)
            ..quadraticBezierTo(cx + 2, topY + 7, cx + 7, topY + 5)
            ..quadraticBezierTo(cx + 13, topY + 4, cx + 15, topY + 13)
            ..quadraticBezierTo(cx + 8, topY + 17, cx, topY + 13)
            ..close();
          canvas.drawPath(leftCup, Paint()..color = c);
          canvas.drawPath(rightCup, Paint()..color = c);
          canvas.drawPath(leftCup, outline);
          canvas.drawPath(rightCup, outline);
          // Ortada minik fiyonk
          canvas.drawCircle(
            Offset(cx, topY + 12.5),
            2.0,
            Paint()..color = Colors.white,
          );
        }

        // Alt sıra solda: Beyaz pamuklu atlet (U yaka belirgin)
        final ax = inner.left + 22;
        final ay = inner.top + 31;
        final atlet = Path()
          ..moveTo(ax - 10, ay)
          ..lineTo(ax - 6, ay)
          ..quadraticBezierTo(ax, ay + 8, ax + 6, ay)
          ..lineTo(ax + 10, ay)
          ..lineTo(ax + 11, ay + 24)
          ..lineTo(ax - 11, ay + 24)
          ..close();
        canvas.drawPath(atlet, Paint()..color = const Color(0xFFFFFFFF));
        canvas.drawPath(atlet, outline);

        // Alt sıra sağda: İki adet pastel pamuklu külot
        const briefColors = [Color(0xFFFDE68A), Color(0xFFFBCFE8)];
        for (var i = 0; i < 2; i++) {
          final bx = inner.left + 53 + i * 24.0;
          final by = inner.top + 35;
          final brief = Path()
            ..moveTo(bx - 10, by)
            ..lineTo(bx + 10, by)
            ..lineTo(bx + 10, by + 6)
            ..quadraticBezierTo(bx + 4, by + 9, bx + 3, by + 16)
            ..lineTo(bx - 3, by + 16)
            ..quadraticBezierTo(bx - 4, by + 9, bx - 10, by + 6)
            ..close();
          canvas.drawPath(brief, Paint()..color = briefColors[i]);
          canvas.drawPath(brief, outline);
        }

      case PazarStallKind.corap:
        // Sağ 2: "Tanesi 40, üç tanesi 100" — askıda 4 adet net L-şekilli topuklu-burunlu çorap!
        const socks = [
          (Color(0xFFDC2626), Color(0xFFFEF08A)), // Kırmızı + sarı burun/topuk
          (Color(0xFF1D4ED8), Color(0xFFFFFFFF)), // Lacivert + beyaz
          (Color(0xFF15803D), Color(0xFFFDE68A)), // Yeşil + krem
          (Color(0xFF7C3AED), Color(0xFFFBCFE8)), // Mor + pembe
        ];
        for (var i = 0; i < 4; i++) {
          final sx = inner.left + 12 + i * 21.5;
          final topY = railY + 5 + (i.isEven ? 0.0 : 5.0);
          final (sockColor, accent) = socks[i];

          // Çorap askı kancası & karton etiketi
          canvas.drawRect(
            Rect.fromLTWH(sx - 5.5, railY - 1, 11, 6),
            Paint()..color = const Color(0xFFFFFFFF),
          );
          canvas.drawRect(
            Rect.fromLTWH(sx - 5.5, railY - 1, 11, 6),
            Paint()
              ..color = const Color(0xFF94A3B8)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 0.8,
          );

          // Net L-şekilli çorap gövdesi (konç + topuk + öne uzanan ayak ve burun!)
          final sock = Path()
            ..moveTo(sx - 5, topY)
            ..lineTo(sx + 5, topY)
            ..lineTo(sx + 5, topY + 23)
            // Öne kıvrılan ayak + burun
            ..quadraticBezierTo(sx + 5, topY + 27, sx + 12, topY + 29)
            ..quadraticBezierTo(sx + 16, topY + 32, sx + 14, topY + 37)
            ..quadraticBezierTo(sx + 11, topY + 41, sx + 4, topY + 39)
            // Taban ve yuvarlak topuk
            ..lineTo(sx - 3, topY + 37)
            ..quadraticBezierTo(sx - 7, topY + 35, sx - 5, topY + 28)
            ..close();
          canvas.drawPath(sock, Paint()..color = sockColor);

          // Konçta beyaz lastik çizgileri
          canvas.drawRect(
            Rect.fromLTWH(sx - 4.5, topY + 3, 9, 2.5),
            Paint()..color = accent,
          );
          canvas.drawRect(
            Rect.fromLTWH(sx - 4.5, topY + 7, 9, 2.0),
            Paint()..color = accent.withValues(alpha: 0.75),
          );
          // Topuk yaması & burun yaması (çorap olduğunu anında belli eder!)
          canvas.drawCircle(
            Offset(sx - 2.5, topY + 32.5),
            3.2,
            Paint()..color = accent,
          );
          canvas.drawCircle(
            Offset(sx + 11.5, topY + 34.5),
            3.6,
            Paint()..color = accent,
          );
          canvas.drawPath(sock, outline);
        }
    }
  }

  void _drawVendorBubble(Canvas canvas) {
    final stallId = vm.activeVendorStallId;
    if (stallId == null ||
        vm.vendorBubbleTimer <= 0 ||
        vm.vendorBubbleText.isEmpty) {
      return;
    }
    final stall =
        PazarLayout.stalls[stallId.clamp(0, PazarLayout.stalls.length - 1)];
    final alpha = (vm.vendorBubbleTimer * 2.0).clamp(0.0, 1.0);
    final tp = TextPainter(
      text: TextSpan(
        text: vm.vendorBubbleText,
        style: TextStyle(
          fontFamily: ObstacleAlertBannerPainter.fontFamilyOverride,
          fontSize: 8.6,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF78350F).withValues(alpha: alpha),
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 152);
    final bw = max(92.0, tp.width + 14.0);
    final bh = max(21.0, tp.height + 8.0);
    final rawX = stall.isLeftSide
        ? stall.rect.right + 56
        : stall.rect.left - 56;
    final bx = rawX.clamp(
      bw / 2 + 8.0,
      SharedThrowMechanics.worldWidth - bw / 2 - 8.0,
    );
    final by = (stall.rect.top + 8).clamp(
      64.0 + bh / 2,
      SharedThrowMechanics.worldHeight - 100.0,
    );
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(bx, by), width: bw, height: bh),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: alpha),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFFD97706).withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    tp.paint(canvas, Offset(bx - tp.width / 2, by - tp.height / 2));
  }

  void _drawWindStreaks(Canvas canvas) {
    final dir = vm.windDirection == 0 ? 1 : vm.windDirection;
    final alpha = vm.isWindActive ? 0.55 : 0.25;
    final paint = Paint()
      ..color = const Color(0xFFE0F2FE).withValues(alpha: alpha)
      ..strokeWidth = vm.isWindActive ? 2.4 : 1.5
      ..strokeCap = StrokeCap.round;
    const w = SharedThrowMechanics.worldWidth;
    for (var i = 0; i < 8; i++) {
      final baseY = 175.0 + i * 52.0;
      final phase =
          (vm.elapsedTime * (vm.isWindActive ? 340.0 : 140.0) + i * 73) %
          (w + 90);
      final x = dir > 0 ? phase - 60 : w + 60 - phase;
      canvas.drawLine(Offset(x, baseY), Offset(x + dir * 48, baseY - 3), paint);
    }
  }
}
