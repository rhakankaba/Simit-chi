part of 'vapur_painter.dart';

/// Boğaz manzarası, İstanbul silueti, şehir ışıkları, güverte, bayrak, hava ve deniz detayları.
extension _VapurSceneryPainter on VapurPainter {
  void _drawLayeredBosphorus(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;
    final swayX = vm.boatSwayValue * 9.0;
    final sunset = vm.level.isSunset;
    final progress = vm.level.bosphorusProgress;

    // 1. Katman: Gökyüzü gradyanı (gün batımı, yağmurlu veya açık Boğaz)
    final weather = vm.level.weather;
    final skyColors = weather == VapurWeather.rain
        ? const [Color(0xFF1E293B), Color(0xFF475569), Color(0xFF94A3B8)]
        : (sunset
              ? const [Color(0xFF1E3A8A), Color(0xFFEA580C), Color(0xFFFDE047)]
              : const [
                  Color(0xFF0284C7),
                  Color(0xFF38BDF8),
                  Color(0xFFBAE6FD),
                ]);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, 146),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: skyColors,
        ).createShader(const Rect.fromLTWH(0, 0, w, 146)),
    );

    // Güneş & yumuşak bulutlar (sallantıdan hafif etkilenir)
    canvas.save();
    canvas.translate(swayX * 0.4, 0);
    final sunX = sunset ? 285.0 : 88.0;
    final sunY = sunset ? 96.0 : 54.0;
    canvas.drawCircle(
      Offset(sunX, sunY),
      sunset ? 28 : 20,
      Paint()
        ..color = (sunset ? const Color(0xFFFDBA74) : const Color(0xFFFEF9C3))
            .withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      Offset(sunX, sunY),
      sunset ? 18 : 13,
      Paint()
        ..color = sunset ? const Color(0xFFFDE047) : const Color(0xFFFFFBEB),
    );
    for (var i = 0; i < 3; i++) {
      final cx = ((vm.elapsedTime * (5 + i * 2) + i * 140) % (w + 90)) - 45;
      final cy = 36.0 + i * 22.0;
      final cloudPaint = Paint()
        ..color = Colors.white.withValues(alpha: sunset ? 0.55 : 0.78);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: 58, height: 18),
        cloudPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx - 14, cy + 3), width: 34, height: 14),
        cloudPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx + 16, cy + 3), width: 32, height: 13),
        cloudPaint,
      );
    }
    canvas.restore();

    // 2. Katman: İstanbul Silueti (Kız Kulesi, Galata, Camiler — Beşiktaş'a yaklaştıkça kayar!)
    canvas.save();
    canvas.translate(swayX * 0.75, 0);
    final shift = (progress - 0.5) * 90.0;
    final farSilhouette = Paint()
      ..color = sunset ? const Color(0xFF431407) : const Color(0xFF1E3A5F);

    // Uzak şehir hattı
    final skyline = Path()
      ..moveTo(-40, 144)
      ..lineTo(-40, 118)
      ..lineTo(30 - shift * 0.4, 112)
      ..lineTo(75 - shift * 0.4, 102)
      ..lineTo(130 - shift * 0.4, 115)
      ..lineTo(220 - shift * 0.4, 105)
      ..lineTo(315 - shift * 0.4, 112)
      ..lineTo(430, 116)
      ..lineTo(430, 144)
      ..close();
    canvas.drawPath(skyline, farSilhouette);

    // Galata Kulesi silueti (sağ/orta ufuk)
    final galataX = 292.0 - shift * 0.65;
    canvas.drawRect(Rect.fromLTWH(galataX - 7, 74, 14, 48), farSilhouette);
    final galataRoof = Path()
      ..moveTo(galataX - 9, 74)
      ..lineTo(galataX, 56)
      ..lineTo(galataX + 9, 74)
      ..close();
    canvas.drawPath(galataRoof, farSilhouette);

    // Cami kubbesi & iki minare (sol/orta ufuk)
    final mosqueX = 96.0 - shift * 0.5;
    canvas.drawArc(
      Rect.fromCenter(center: Offset(mosqueX, 114), width: 44, height: 36),
      pi,
      pi,
      true,
      farSilhouette,
    );
    canvas.drawRect(Rect.fromLTWH(mosqueX - 28, 76, 3.5, 42), farSilhouette);
    canvas.drawRect(Rect.fromLTWH(mosqueX + 24, 76, 3.5, 42), farSilhouette);

    // Beşiktaş İskele & Dolmabahçe Saat Kulesi (bölüm ilerledikçe belirginleşir!)
    if (progress >= 0.45) {
      final besiktasX = 350.0 - (progress - 0.45) * 110.0;
      canvas.drawRect(Rect.fromLTWH(besiktasX - 8, 86, 16, 40), farSilhouette);
      canvas.drawCircle(
        Offset(besiktasX, 95),
        3.5,
        Paint()..color = const Color(0xFFFEF08A),
      );
      if (progress >= 0.72) {
        // Dolmabahçe Sarayı cephesi & Beşiktaş İskele çatısı
        canvas.drawRect(
          Rect.fromLTWH(besiktasX - 58, 108, 46, 20),
          Paint()
            ..color = sunset
                ? const Color(0xFF7C2D12)
                : const Color(0xFF334155),
        );
        canvas.drawRect(
          Rect.fromLTWH(besiktasX + 12, 112, 34, 16),
          Paint()..color = const Color(0xFFE2E8F0).withValues(alpha: 0.7),
        );
      }
    }

    // Aşama 3: Gün batımında yanan İstanbul şehir ışıkları!
    if (sunset) {
      for (var i = 0; i < 22; i++) {
        final lx = ((i * 21.0 - shift * 0.4 + 14.0) % (w + 20)) - 10;
        final ly = 120.0 + (i % 4) * 5.0;
        final twinkle = 0.55 + 0.45 * sin(vm.elapsedTime * 2.8 + i * 1.3);
        canvas.drawRect(
          Rect.fromLTWH(lx, ly, 2.6, 3.2),
          Paint()..color = const Color(0xFFFDE047).withValues(alpha: twinkle),
        );
      }
      // Galata Kulesi pencere ışıkları
      for (var gy = 82.0; gy <= 108.0; gy += 8.0) {
        canvas.drawRect(
          Rect.fromLTWH(galataX - 2.0, gy, 4.0, 3.0),
          Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.85),
        );
      }
    }

    // Aşama 3: Kıyıda balık tutanlar (İstanbul sahil hattında minik olta siluetleri)
    final anglerPaint = Paint()..color = const Color(0xFF0F172A);
    final rodPaint = Paint()
      ..color = const Color(0xFF334155)
      ..strokeWidth = 1.1;
    for (var i = 0; i < 4; i++) {
      final ax = 28.0 + i * 102.0 - shift * 0.35;
      if (ax < -10 || ax > w + 10) continue;
      canvas.drawCircle(Offset(ax, 134), 2.3, anglerPaint);
      canvas.drawRect(Rect.fromLTWH(ax - 2, 136.5, 4, 6.5), anglerPaint);
      canvas.drawLine(Offset(ax + 1.5, 138), Offset(ax + 13, 127), rodPaint);
    }

    // Karlı özel bölümde ufuk çatılarında ince kar şeridi
    if (weather == VapurWeather.snow) {
      canvas.drawLine(
        const Offset(-20, 141),
        const Offset(w + 20, 141),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.55)
          ..strokeWidth = 2.5,
      );
    }

    // 3. Katman: Boğaz Denizi
    final seaColors = weather == VapurWeather.rain
        ? const [Color(0xFF1E3A5F), Color(0xFF0F2942), Color(0xFF0B1F33)]
        : (sunset
              ? const [Color(0xFF1E3A8A), Color(0xFF0369A1), Color(0xFF0C4A6E)]
              : const [
                  Color(0xFF0369A1),
                  Color(0xFF0284C7),
                  Color(0xFF075985),
                ]);
    canvas.drawRect(
      const Rect.fromLTWH(-30, 142, w + 60, 446),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: seaColors,
        ).createShader(const Rect.fromLTWH(0, 142, w, 446)),
    );

    // Gün batımında altın güneş & şehir ışığı su yansıması (Bölüm 9, 10 & Karlı akşam)
    if (sunset) {
      for (var i = 0; i < 8; i++) {
        final ry = 152.0 + i * 24.0;
        final rw = (58.0 - i * 4.0) + sin(vm.elapsedTime * 3.0 + i) * 6.0;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(sunX, ry), width: rw, height: 4.5),
          Paint()
            ..color = const Color(0xFFFDE047)
                .withValues(alpha: (0.42 - i * 0.045).clamp(0.05, 0.45)),
        );
      }
      // Kıyıdaki şehir ışıklarının suda titreşen sıcak yansımaları
      for (var i = 0; i < 10; i++) {
        final rx = 24.0 + i * 38.0 + sin(vm.elapsedTime * 2.2 + i) * 3.0;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(rx, 154.0 + (i % 3) * 8.0),
            width: 10,
            height: 2.2,
          ),
          Paint()..color = const Color(0xFFFDBA74).withValues(alpha: 0.36),
        );
      }
    }

    // Kız Kulesi (Boğaz'ın ortasında ikonik adacık — 6. bölümde tam ön planda!)
    final kizX = 195.0 - (progress - 0.55) * 180.0;
    const kizY = 148.0;
    // Adacık kaidesi
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kizX, kizY + 4), width: 58, height: 14),
      Paint()..color = const Color(0xFF64748B),
    );
    // Beyaz kule gövdesi
    canvas.drawRect(
      Rect.fromLTWH(kizX - 18, kizY - 12, 36, 15),
      Paint()..color = const Color(0xFFF8FAFC),
    );
    canvas.drawRect(
      Rect.fromLTWH(kizX - 7, kizY - 34, 14, 24),
      Paint()..color = const Color(0xFFF1F5F9),
    );
    // Kırmızı-kurşun koni çatı
    final kizRoof = Path()
      ..moveTo(kizX - 9, kizY - 34)
      ..lineTo(kizX, kizY - 47)
      ..lineTo(kizX + 9, kizY - 34)
      ..close();
    canvas.drawPath(kizRoof, Paint()..color = const Color(0xFF334155));

    // Kız Kulesi fener ışığı (gün batımında parlar)
    if (sunset) {
      canvas.drawCircle(
        Offset(kizX, kizY - 36),
        6.0 + sin(vm.elapsedTime * 4.0) * 1.5,
        Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.45),
      );
      canvas.drawCircle(
        Offset(kizX, kizY - 36),
        2.6,
        Paint()..color = const Color(0xFFFFFBEB),
      );
    }

    // Parıldayan Boğaz dalga çizgileri
    final wavePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var row = 0; row < 10; row++) {
      final wy = 176.0 + row * 39.0;
      for (var col = 0; col < 4; col++) {
        final wx =
            ((col * 105.0 + row * 37.0 + vm.elapsedTime * 16.0) % (w + 40)) -
            20;
        canvas.drawLine(Offset(wx, wy), Offset(wx + 24, wy), wavePaint);
      }
    }

    // 4. Katman: Vapur Kıç Köpük İzi (V şeklinde beyaz köpük)
    final wakeLeft = Path()
      ..moveTo(w / 2 - 42, 578)
      ..quadraticBezierTo(w / 2 - 92, 410, w / 2 - 128, 175)
      ..lineTo(w / 2 - 96, 175)
      ..quadraticBezierTo(w / 2 - 64, 410, w / 2 - 16, 578)
      ..close();
    final wakeRight = Path()
      ..moveTo(w / 2 + 42, 578)
      ..quadraticBezierTo(w / 2 + 92, 410, w / 2 + 128, 175)
      ..lineTo(w / 2 + 96, 175)
      ..quadraticBezierTo(w / 2 + 64, 410, w / 2 + 16, 578)
      ..close();
    final foamPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.bottomCenter,
        end: Alignment.topCenter,
        colors: [
          Colors.white.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.04),
        ],
      ).createShader(const Rect.fromLTWH(0, 175, w, 405));
    canvas.drawPath(wakeLeft, foamPaint);
    canvas.drawPath(wakeRight, foamPaint);

    // Hareketli köpük halkaları & pervane çırpıntısı kabarcıkları
    for (var i = 0; i < 8; i++) {
      final phase = (vm.elapsedTime * 0.50 + i / 8.0) % 1.0;
      final fy = 570.0 - phase * 355.0;
      final spread = 24.0 + phase * 68.0;
      final alpha = (1.0 - phase) * 0.48;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w / 2, fy),
          width: spread * 1.45,
          height: 9.5,
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      // Köpük kabarcıkları (sağ ve sol V kenarlarında)
      final bAlpha = (1.0 - phase) * 0.55;
      final bRadius = (3.8 - phase * 2.0).clamp(1.2, 4.0);
      canvas.drawCircle(
        Offset(w / 2 - spread * 0.72, fy + 4),
        bRadius,
        Paint()..color = Colors.white.withValues(alpha: bAlpha),
      );
      canvas.drawCircle(
        Offset(w / 2 + spread * 0.72, fy - 3),
        bRadius,
        Paint()..color = Colors.white.withValues(alpha: bAlpha),
      );
    }

    canvas.restore();
  }

  void _drawLifebuoy(Canvas canvas, Offset pos) {
    canvas.drawCircle(
      pos,
      13.5,
      Paint()
        ..color = const Color(0xFFEA580C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5,
    );
    // 4 beyaz şerit bandı
    final bandPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.butt;
    canvas.drawLine(
      Offset(pos.dx - 15, pos.dy),
      Offset(pos.dx - 11, pos.dy),
      bandPaint,
    );
    canvas.drawLine(
      Offset(pos.dx + 11, pos.dy),
      Offset(pos.dx + 15, pos.dy),
      bandPaint,
    );
    canvas.drawLine(
      Offset(pos.dx, pos.dy - 15),
      Offset(pos.dx, pos.dy - 11),
      bandPaint,
    );
    canvas.drawLine(
      Offset(pos.dx, pos.dy + 11),
      Offset(pos.dx, pos.dy + 15),
      bandPaint,
    );
    // İnce dış bağlama ipi
    canvas.drawCircle(
      pos,
      16.2,
      Paint()
        ..color = const Color(0xFFFEF3C7).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  void _drawSternFlag(Canvas canvas) {
    // Sağ kıç bayrak direği (x=378 — karakterleri ve nişanı kapatmaz!)
    const poleBottom = Offset(376, 594);
    const poleTop = Offset(376, 536);
    canvas.drawLine(
      poleBottom,
      poleTop,
      Paint()
        ..color = const Color(0xFFE2E8F0)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(poleTop, 2.6, Paint()..color = const Color(0xFFFACC15));

    // Rüzgârda dalgalanan kırmızı Türk bayrağı
    final wave1 = sin(vm.elapsedTime * 6.5) * 2.5;
    final wave2 = cos(vm.elapsedTime * 6.5) * 3.0;
    final flag = Path()
      ..moveTo(poleTop.dx, poleTop.dy + 2)
      ..quadraticBezierTo(
        poleTop.dx - 13,
        poleTop.dy + 2 + wave1,
        poleTop.dx - 27,
        poleTop.dy + 4 + wave2,
      )
      ..lineTo(poleTop.dx - 27, poleTop.dy + 21 + wave2)
      ..quadraticBezierTo(
        poleTop.dx - 13,
        poleTop.dy + 19 + wave1,
        poleTop.dx,
        poleTop.dy + 19,
      )
      ..close();
    canvas.drawPath(flag, Paint()..color = const Color(0xFFDC2626));
    // Ay-yıldız
    canvas.drawCircle(
      Offset(poleTop.dx - 11, poleTop.dy + 11 + wave1 * 0.5),
      4.0,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(poleTop.dx - 12.6, poleTop.dy + 11 + wave1 * 0.5),
      3.1,
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawCircle(
      Offset(poleTop.dx - 17.5, poleTop.dy + 11 + wave1 * 0.6),
      1.5,
      Paint()..color = Colors.white,
    );
  }

  void _drawFerrySternDeck(Canvas canvas) {
    if (_cachedVapurDeckPicture == null) {
      final recorder = ui.PictureRecorder();
      final recCanvas = Canvas(recorder);
      _recordStaticFerrySternDeck(recCanvas);
      _cachedVapurDeckPicture = recorder.endRecording();
    }
    canvas.drawPicture(_cachedVapurDeckPicture!);
    // Kıçtaki Türk bayrağı rüzgârda her kare canlı dalgalanır.
    _drawSternFlag(canvas);
  }

  void _recordStaticFerrySternDeck(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;
    const h = SharedThrowMechanics.worldHeight;

    // Klasik Şehir Hatları ahşap kıç güvertesi
    final deckPath = Path()
      ..moveTo(0, 588)
      ..quadraticBezierTo(w / 2, 566, w, 588)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(deckPath, Paint()..color = const Color(0xFF78350F));

    // Ahşap tahta çizgileri
    final plankPaint = Paint()
      ..color = const Color(0xFF451A03).withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    for (var x = 18.0; x < w; x += 26) {
      canvas.drawLine(Offset(x, 578), Offset(x, h), plankPaint);
    }

    // Beyaz vapur küpeştesi & sarı Şehir Hatları şeridi
    final railPath = Path()
      ..moveTo(0, 586)
      ..quadraticBezierTo(w / 2, 564, w, 586);
    canvas.drawPath(
      railPath,
      Paint()
        ..color = const Color(0xFFF8FAFC)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10.0,
    );
    canvas.drawPath(
      railPath,
      Paint()
        ..color = const Color(0xFFFACC15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );

    // Sol ve sağ küpeştede turuncu-beyaz can simitleri
    _drawLifebuoy(canvas, const Offset(30, 594));
    _drawLifebuoy(canvas, const Offset(358, 594));

    // Güzergah şeridi (alt kenar)
    canvas.drawRect(
      const Rect.fromLTWH(0, h - 24, w, 24),
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.86),
    );
    _drawText(
      canvas,
      'KADIKÖY  ────⛴────  BEŞİKTAŞ',
      const Offset(w / 2, h - 12),
      fontSize: 9.5,
      color: const Color(0xFFFDE68A),
      bold: true,
    );
  }

  /// Karşıdan geçen klasik Şehir Hatları vapuru + dalga halkaları.
  void _drawPassingFerry(Canvas canvas) {
    final ferry = vm.activePassingFerry;
    if (ferry == null) return;
    const w = SharedThrowMechanics.worldWidth;
    final p = ferry.progress;
    final fx = ferry.fromRight ? (w + 70) - p * (w + 140) : -70 + p * (w + 140);
    final dir = ferry.fromRight ? -1.0 : 1.0;
    const fy = 166.0;

    canvas.save();
    canvas.translate(fx, fy);
    canvas.scale(dir, 1.0);

    // Beyaz alt gövde
    final hull = Path()
      ..moveTo(-48, 4)
      ..lineTo(44, 4)
      ..lineTo(54, -6)
      ..lineTo(-52, -6)
      ..close();
    canvas.drawPath(hull, Paint()..color = const Color(0xFFF8FAFC));
    // Koyu su hattı & sarı şerit
    canvas.drawRect(
      const Rect.fromLTWH(-46, 1, 90, 3),
      Paint()..color = const Color(0xFF0F172A),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-44, -8, 86, 3),
      Paint()..color = const Color(0xFFFACC15),
    );
    // Üst güverte & pencereler
    canvas.drawRect(
      const Rect.fromLTWH(-34, -18, 66, 10),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    for (var wx = -28.0; wx <= 24.0; wx += 10) {
      canvas.drawRect(
        Rect.fromLTWH(wx, -15, 6, 4.5),
        Paint()..color = const Color(0xFF1E3A5F),
      );
    }
    // Sarı-siyah Şehir Hatları bacası
    canvas.drawRect(
      const Rect.fromLTWH(-6, -30, 12, 12),
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-6, -30, 12, 3.5),
      Paint()..color = const Color(0xFF1E293B),
    );
    // Hafif baca dumanı
    canvas.drawCircle(
      const Offset(-14, -35),
      5.5,
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
    canvas.drawCircle(
      const Offset(-23, -39),
      7.0,
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );
    canvas.restore();

    // Yayılan dalga çizgileri (nişanın sallandığını görsel olarak hissettirir)
    if (ferry.wakeStrength > 0.05) {
      final waveAlpha = (ferry.wakeStrength * 0.42).clamp(0.0, 0.45);
      final wakePaint = Paint()
        ..color = Colors.white.withValues(alpha: waveAlpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      for (var i = 0; i < 3; i++) {
        final wy = fy + 16.0 + i * 28.0 + sin(vm.elapsedTime * 5 + i) * 3.0;
        canvas.drawLine(
          Offset(fx - 54 - i * 14, wy),
          Offset(fx + 54 + i * 14, wy),
          wakePaint,
        );
      }
    }
  }

  /// Iskalanıp suda yüzen simitler ve onları kapan ördek / balık (yalnızca görsel).
  void _drawWaterSimits(Canvas canvas) {
    for (final ws in vm.waterSimits) {
      final bob = sin(vm.elapsedTime * 5.0 + ws.position.dx) * 2.2;
      final simitPos = Offset(ws.position.dx, ws.position.dy + bob);

      // Su dalga halkası
      final rippleR = 11.0 + (ws.age * 9.0) % 14.0;
      final rippleAlpha = (1.0 - ((ws.age * 9.0) % 14.0) / 14.0) * 0.45;
      canvas.drawOval(
        Rect.fromCenter(
          center: simitPos,
          width: rippleR * 2.2,
          height: rippleR * 0.9,
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: rippleAlpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );

      // Simit henüz kapılmadıysa suda yüzmeye devam eder
      if (!ws.snatched) {
        _drawSimitIcon(
          canvas,
          simitPos,
          9.0,
          ws.age * 0.7,
          isGolden: ws.isGolden,
        );
      }

      // Ördek veya balık yüzerek gelir ve simidi kapar
      final approach = ws.critterApproachProgress;
      if (approach > 0) {
        final exit = ws.exitProgress;
        final alpha = (1.0 - exit).clamp(0.0, 1.0);
        final startOffsetX = ws.approachFromRight ? 46.0 : -46.0;
        final curX = ws.snatched
            ? ws.position.dx - startOffsetX * 0.55 * exit
            : ws.position.dx + startOffsetX * (1.0 - approach);
        final curY =
            ws.position.dy +
            (ws.critterType == WaterCritterType.fish ? 4.0 : -1.0);
        final facing = ws.approachFromRight ? -1.0 : 1.0;

        canvas.save();
        canvas.translate(curX, curY);
        canvas.scale(facing, 1.0);
        if (ws.critterType == WaterCritterType.duck) {
          // Minik Boğaz ördeği
          canvas.drawOval(
            Rect.fromCenter(center: const Offset(0, 1), width: 18, height: 10),
            Paint()..color = const Color(0xFF92400E).withValues(alpha: alpha),
          );
          canvas.drawCircle(
            const Offset(8, -5),
            5.2,
            Paint()..color = const Color(0xFF15803D).withValues(alpha: alpha),
          );
          canvas.drawOval(
            Rect.fromCenter(
              center: const Offset(13.5, -4.5),
              width: 6,
              height: 3.2,
            ),
            Paint()..color = const Color(0xFFF59E0B).withValues(alpha: alpha),
          );
        } else {
          // Zıplayan gümüşi balık (lüfer/istavrit)
          final jumpY = ws.snatched ? -sin(exit * pi) * 14.0 : 0.0;
          canvas.translate(0, jumpY);
          canvas.drawOval(
            Rect.fromCenter(center: Offset.zero, width: 17, height: 8),
            Paint()..color = const Color(0xFF93C5FD).withValues(alpha: alpha),
          );
          final tail = Path()
            ..moveTo(-8, 0)
            ..lineTo(-14, -5)
            ..lineTo(-14, 5)
            ..close();
          canvas.drawPath(
            tail,
            Paint()..color = const Color(0xFF38BDF8).withValues(alpha: alpha),
          );
        }
        canvas.restore();
      }
    }
  }

  /// Köprü gölgesi veya Boğaz sisi (birkaç saniye görüşü azaltır; nişan net kalır).
  void _drawVisibilityHazard(Canvas canvas) {
    final hazard = vm.activeVisibilityHazard;
    if (hazard == null) return;
    const w = SharedThrowMechanics.worldWidth;
    final intensity = hazard.intensity;
    if (intensity <= 0.01) return;

    if (hazard.type == VisibilityHazardType.fog) {
      canvas.drawRect(
        const Rect.fromLTWH(0, 130, w, 440),
        Paint()
          ..color = const Color(0xFFE2E8F0).withValues(alpha: 0.36 * intensity),
      );
      for (var i = 0; i < 4; i++) {
        final cx = ((vm.elapsedTime * (16 + i * 5) + i * 110) % (w + 140)) - 70;
        final cy = 200.0 + i * 95.0;
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy), width: 190, height: 64),
          Paint()..color = Colors.white.withValues(alpha: 0.24 * intensity),
        );
      }
    } else {
      // Boğaz Köprüsü'nün üstten süzülen koyu şeritli gölgesi
      final bandY = 140.0 + hazard.sweepProgress * 260.0;
      canvas.save();
      canvas.drawRect(
        Rect.fromLTWH(0, bandY - 58, w, 128),
        Paint()
          ..color = const Color(0xFF020617).withValues(alpha: 0.44 * intensity),
      );
      // Köprü halat gölge çizgileri
      final cablePaint = Paint()
        ..color = const Color(0xFF020617).withValues(alpha: 0.28 * intensity)
        ..strokeWidth = 3.0;
      for (var x = 25.0; x < w; x += 44) {
        canvas.drawLine(
          Offset(x, bandY - 90),
          Offset(x + 22, bandY + 95),
          cablePaint,
        );
      }
      canvas.restore();
    }
  }

  /// Aşama 3: Ara sıra Boğaz sularından kavis çizerek zıplayan yunuslar (yalnızca görsel).
  void _drawDolphins(Canvas canvas) {
    for (final d in vm.dolphins) {
      if (d.elapsed < 0 || d.isFinished) continue;
      final p = d.progress;
      final dir = d.movingRight ? 1.0 : -1.0;
      final dx = d.startX + dir * p * 74.0;
      final arcY = sin(p * pi) * 34.0;
      final dy = d.baseY - arcY;
      final tilt = cos(p * pi) * -0.55;

      // Giriş ve çıkış su sıçrama halkası
      if (p < 0.25 || p > 0.75) {
        final sp = p < 0.25 ? p / 0.25 : (p - 0.75) / 0.25;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(dx, d.baseY + 2),
            width: 14 + sp * 22,
            height: 6 + sp * 6,
          ),
          Paint()
            ..color = Colors.white.withValues(alpha: (1.0 - sp) * 0.55)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }

      canvas.save();
      canvas.translate(dx, dy);
      canvas.scale(dir, 1.0);
      canvas.rotate(tilt);

      // Yunus gövdesi (mavi-gri sırt & açık karın)
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: 28, height: 11),
        Paint()..color = const Color(0xFF475569),
      );
      canvas.drawArc(
        Rect.fromCenter(center: const Offset(1, 2), width: 22, height: 7),
        0,
        pi,
        true,
        Paint()..color = const Color(0xFFE2E8F0),
      );
      // Sırt yüzgeci & kuyruk
      final fin = Path()
        ..moveTo(-2, -5)
        ..lineTo(-6, -12)
        ..lineTo(3, -5)
        ..close();
      canvas.drawPath(fin, Paint()..color = const Color(0xFF334155));
      final tail = Path()
        ..moveTo(-13, 0)
        ..lineTo(-20, -6)
        ..lineTo(-18, 5)
        ..close();
      canvas.drawPath(tail, Paint()..color = const Color(0xFF334155));
      // Burun
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(15, 1), width: 7, height: 3.5),
        Paint()..color = const Color(0xFF475569),
      );

      canvas.restore();
    }
  }

  /// Aşama 3: Yağmurlu ve karlı isteğe bağlı özel bölümlerin hafif hava efekti.
  void _drawWeatherEffect(Canvas canvas) {
    final weather = vm.level.weather;
    if (weather == VapurWeather.clear) return;
    const w = SharedThrowMechanics.worldWidth;
    const h = SharedThrowMechanics.worldHeight;

    if (weather == VapurWeather.rain) {
      final dropPaint = Paint()
        ..color = const Color(0xFFDBEAFE).withValues(alpha: 0.45)
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 28; i++) {
        final rx = ((i * 37.0 + vm.elapsedTime * 75.0) % (w + 30)) - 15;
        final ry = ((i * 53.0 + vm.elapsedTime * 360.0) % h);
        canvas.drawLine(Offset(rx, ry), Offset(rx - 5.5, ry + 14.0), dropPaint);
      }
      // Deniz yüzeyinde birkaç minik yağmur damlası halkası
      for (var i = 0; i < 6; i++) {
        final rp = (vm.elapsedTime * 1.4 + i * 0.27) % 1.0;
        final sx = 35.0 + ((i * 67) % 320);
        final sy = 190.0 + ((i * 83) % 320);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(sx, sy),
            width: 6 + rp * 14,
            height: 3 + rp * 5,
          ),
          Paint()
            ..color = Colors.white.withValues(alpha: (1.0 - rp) * 0.35)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
      }
    } else if (weather == VapurWeather.snow) {
      for (var i = 0; i < 32; i++) {
        final drift = sin(vm.elapsedTime * 1.6 + i) * 14.0;
        final sx = ((i * 41.0 + drift) % w);
        final sy = ((i * 47.0 + vm.elapsedTime * (34.0 + (i % 4) * 9.0)) % h);
        final r = 1.6 + (i % 3) * 0.8;
        canvas.drawCircle(
          Offset(sx, sy),
          r,
          Paint()..color = Colors.white.withValues(alpha: 0.78),
        );
      }
    }
  }
}
