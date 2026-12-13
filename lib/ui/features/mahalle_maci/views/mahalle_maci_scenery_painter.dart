part of 'mahalle_maci_painter.dart';

/// "Mahalle Maçı" sokak arası toprak arsa sahnesi:
/// Apartman arka cepheleri, balkonlarda çamaşırlar, sokak bakkalı, tel örgü,
/// bir ağaç, markasız-yazısız eski araç, taş kaleler (ceketler ve çantalar direk),
/// tebeşir orta saha çizgisi, seyrek otlar, tuğla yığınları, eski sandalye, boş bidon,
/// akşamüstü gün batımı ve ilerleyen seviyelerde yanan sokak lambaları!
extension MahalleMaciSceneryPainter on MahalleMaciPainter {
  void _drawSkyAndApartments(Canvas canvas) {
    final sf = vm.level.sunsetFactor.clamp(0.0, 1.0);
    final skyTop = Color.lerp(
      const Color(0xFF38BDF8),
      const Color(0xFF1E1B4B),
      sf,
    )!;
    final skyMid = Color.lerp(
      const Color(0xFFFDE68A),
      const Color(0xFFEA580C),
      sf,
    )!;
    final skyLow = Color.lerp(
      const Color(0xFFFEF3C7),
      const Color(0xFFF59E0B),
      sf,
    )!;

    // Akşamüstü / gün batımı gökyüzü
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 265),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [skyTop, skyMid, skyLow],
          stops: const [0.0, 0.56, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 390, 265)),
    );

    // Batan sıcak güneş (seviyeler ilerledikçe ufka yaklaşır)
    final sunY = 58.0 + sf * 74.0;
    final sunColor = Color.lerp(
      const Color(0xFFFEF08A),
      const Color(0xFFFB7185),
      sf,
    )!;
    canvas.drawCircle(
      Offset(224, sunY),
      34,
      Paint()..color = sunColor.withValues(alpha: 0.25),
    );
    canvas.drawCircle(
      Offset(224, sunY),
      19,
      Paint()..color = sunColor.withValues(alpha: 0.85),
    );

    // 1. Sol apartman arka cephesi (balkon + çamaşır ipi + Balkondaki Teyze yeri!)
    final aptWall1 = Color.lerp(
      const Color(0xFFE7D3B8),
      const Color(0xFF8B6F56),
      sf * 0.55,
    )!;
    canvas.drawRect(
      const Rect.fromLTWH(0, 44, 152, 206),
      Paint()..color = aptWall1,
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 44, 152, 9),
      Paint()..color = const Color(0xFF7C2D12),
    );

    // 2. Orta apartman arka cephesi (daha geride)
    final aptWall2 = Color.lerp(
      const Color(0xFFD6C4B0),
      const Color(0xFF6B5B4E),
      sf * 0.6,
    )!;
    canvas.drawRect(
      const Rect.fromLTWH(148, 62, 118, 186),
      Paint()..color = aptWall2,
    );
    canvas.drawRect(
      const Rect.fromLTWH(148, 62, 118, 8),
      Paint()..color = const Color(0xFF64748B),
    );

    // 3. Sağ apartman üst katları (altında Sokak Bakkalı var)
    final aptWall3 = Color.lerp(
      const Color(0xFFDFC7A9),
      const Color(0xFF7B634F),
      sf * 0.55,
    )!;
    canvas.drawRect(
      const Rect.fromLTWH(262, 50, 128, 200),
      Paint()..color = aptWall3,
    );
    canvas.drawRect(
      const Rect.fromLTWH(262, 50, 128, 8),
      Paint()..color = const Color(0xFF9A3412),
    );

    // Pencereler (akşam olunca sıcak sarı apartman ışıkları yanar!)
    final litWindow = const Color(0xFFFDE047);
    final dimWindow = Color.lerp(
      const Color(0xFF475569),
      const Color(0xFF1E293B),
      sf,
    )!;
    final windowRects = [
      const Rect.fromLTWH(18, 72, 28, 34),
      const Rect.fromLTWH(64, 72, 28, 34),
      const Rect.fromLTWH(110, 72, 28, 34),
      const Rect.fromLTWH(18, 128, 28, 34),
      const Rect.fromLTWH(164, 86, 26, 30),
      const Rect.fromLTWH(210, 86, 26, 30),
      const Rect.fromLTWH(164, 134, 26, 30),
      const Rect.fromLTWH(210, 134, 26, 30),
      const Rect.fromLTWH(280, 76, 28, 34),
      const Rect.fromLTWH(332, 76, 28, 34),
      const Rect.fromLTWH(280, 124, 28, 34),
      const Rect.fromLTWH(332, 124, 28, 34),
    ];
    for (var i = 0; i < windowRects.length; i++) {
      final r = windowRects[i];
      final isLit = vm.level.streetLampsOn && (i % 3 != 1);
      canvas.drawRect(r, Paint()..color = isLit ? litWindow : dimWindow);
      canvas.drawRect(
        r,
        Paint()
          ..color = const Color(0xFFFAF5F0)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.drawLine(
        Offset(r.center.dx, r.top),
        Offset(r.center.dx, r.bottom),
        Paint()
          ..color = const Color(0xFFFAF5F0)
          ..strokeWidth = 1.4,
      );
    }

    // Apartman balkonları ve renkli çamaşır ipleri!
    _drawBalconyWithLaundry(canvas, const Rect.fromLTWH(76, 178, 72, 42));
    _drawBalconyWithLaundry(
      canvas,
      const Rect.fromLTWH(160, 174, 82, 34),
      onlyLaundry: true,
    );
    _drawBalconyWithLaundry(
      canvas,
      const Rect.fromLTWH(276, 118, 86, 18),
      onlyLaundry: true,
    );
  }

  void _drawBalconyWithLaundry(
    Canvas canvas,
    Rect rect, {
    bool onlyLaundry = false,
  }) {
    if (!onlyLaundry) {
      // Balkon kapısı & gölgesi
      canvas.drawRect(
        Rect.fromLTWH(rect.left + 12, rect.top - 10, 44, 34),
        Paint()..color = const Color(0xFF475569),
      );
      // Balkon korkuluk demirleri
      canvas.drawRect(
        Rect.fromLTWH(rect.left, rect.top + 18, rect.width, 22),
        Paint()..color = const Color(0xFFCBD5E1).withValues(alpha: 0.72),
      );
      final railPaint = Paint()
        ..color = const Color(0xFF334155)
        ..strokeWidth = 1.8;
      canvas.drawRect(
        Rect.fromLTWH(rect.left, rect.top + 18, rect.width, 22),
        railPaint..style = PaintingStyle.stroke,
      );
      for (var x = rect.left + 8; x < rect.right; x += 9) {
        canvas.drawLine(
          Offset(x, rect.top + 18),
          Offset(x, rect.top + 40),
          railPaint,
        );
      }
      // Balkon tabanı
      canvas.drawRect(
        Rect.fromLTWH(rect.left - 3, rect.top + 38, rect.width + 6, 6),
        Paint()..color = const Color(0xFF64748B),
      );
    }

    // Balkondan balkona gerili çamaşır ipi + renkli tişört/havlu
    final ropeY = rect.top + 8;
    final ropePath = Path()
      ..moveTo(rect.left - 6, ropeY)
      ..quadraticBezierTo(rect.center.dx, ropeY + 6, rect.right + 6, ropeY);
    canvas.drawPath(
      ropePath,
      Paint()
        ..color = const Color(0xFF475569)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );
    final colors = [
      const Color(0xFFFCA5A5),
      const Color(0xFFFEF08A),
      const Color(0xFF93C5FD),
      const Color(0xFFFFFFFF),
    ];
    for (var i = 0; i < 4; i++) {
      final cx = rect.left + 8 + i * ((rect.width - 16) / 3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(cx - 5, ropeY + 3, 10, i.isEven ? 12 : 9),
          const Radius.circular(2),
        ),
        Paint()..color = colors[i],
      );
    }
  }

  void _drawBakkalWireFenceAndCar(Canvas canvas) {
    // 1. Sokak Bakkalı (sağ arka köşe, markasız, sıcak tente + kapı + manav kasaları)
    const shopRect = Rect.fromLTWH(266, 178, 118, 76);
    canvas.drawRect(shopRect, Paint()..color = const Color(0xFFF5EFE6));
    // Kırmızı-beyaz çizgili bakkal tentesi (markasız, yazısız)
    for (var i = 0; i < 8; i++) {
      canvas.drawRect(
        Rect.fromLTWH(shopRect.left + i * 14.75, shopRect.top, 14.75, 16),
        Paint()
          ..color = i.isEven
              ? const Color(0xFFDC2626)
              : const Color(0xFFFFFBEB),
      );
    }
    // Vitrin camı & bakkal kapısı
    canvas.drawRect(
      const Rect.fromLTWH(274, 200, 34, 42),
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.42),
    );
    canvas.drawRect(
      const Rect.fromLTWH(274, 200, 34, 42),
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Kapı (Bakkal Amca'nın durduğu yer!)
    canvas.drawRect(
      const Rect.fromLTWH(312, 198, 34, 54),
      Paint()..color = const Color(0xFF451A03),
    );
    // Kapı önü sebze-meyve kasaları
    canvas.drawRect(
      const Rect.fromLTWH(350, 232, 26, 18),
      Paint()..color = const Color(0xFFB45309),
    );
    canvas.drawCircle(
      const Offset(358, 230),
      4.5,
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawCircle(
      const Offset(367, 230),
      4.5,
      Paint()..color = const Color(0xFF16A34A),
    );

    // 2. Arka sokak kaldırımı ve markasız, yazısız eski park edilmiş araç!
    canvas.drawRect(
      const Rect.fromLTWH(0, 244, 390, 26),
      Paint()..color = const Color(0xFF94A3B8),
    );
    _drawUnbrandedOldCar(canvas, const Offset(196, 238));

    // 3. Arsa kenarında büyük mahalle ağacı (sol kenar)
    canvas.drawRect(
      const Rect.fromLTWH(16, 208, 14, 58),
      Paint()..color = const Color(0xFF78350F),
    );
    for (final (ox, oy, r, col) in const [
      (23.0, 194.0, 28.0, Color(0xFF15803D)),
      (6.0, 206.0, 22.0, Color(0xFF166534)),
      (40.0, 204.0, 21.0, Color(0xFF22C55E)),
      (24.0, 178.0, 20.0, Color(0xFF16A34A)),
    ]) {
      canvas.drawCircle(Offset(ox, oy), r, Paint()..color = col);
    }

    // 4. Arsa üst sınırı boyunca tel örgü!
    final fencePaint = Paint()
      ..color = const Color(0xFF475569).withValues(alpha: 0.75)
      ..strokeWidth = 1.0;
    for (var x = 42.0; x <= 350.0; x += 44.0) {
      canvas.drawLine(
        Offset(x, 240),
        Offset(x, 272),
        Paint()
          ..color = const Color(0xFF334155)
          ..strokeWidth = 2.6,
      );
    }
    canvas.drawLine(const Offset(42, 244), const Offset(350, 244), fencePaint);
    canvas.drawLine(const Offset(42, 270), const Offset(350, 270), fencePaint);
    for (var x = 44.0; x < 346.0; x += 12.0) {
      canvas.drawLine(Offset(x, 244), Offset(x + 12, 270), fencePaint);
      canvas.drawLine(Offset(x + 12, 244), Offset(x, 270), fencePaint);
    }
  }

  /// Arka planda duran markasız, yazısız, plakalıksız klasik eski mahalle aracı.
  void _drawUnbrandedOldCar(Canvas canvas, Offset center) {
    // Gölge
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + 13),
        width: 68,
        height: 10,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.30),
    );
    // Gövde (soluk krem-bej klasik sedan)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy + 3),
          width: 66,
          height: 16,
        ),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFD6C7A9),
    );
    // Tavan & camlar
    final roof = Path()
      ..moveTo(center.dx - 22, center.dy - 5)
      ..lineTo(center.dx - 14, center.dy - 15)
      ..lineTo(center.dx + 14, center.dy - 15)
      ..lineTo(center.dx + 22, center.dy - 5)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFC2B293));
    canvas.drawRect(
      Rect.fromLTWH(center.dx - 13, center.dy - 13, 12, 7),
      Paint()..color = const Color(0xFF334155),
    );
    canvas.drawRect(
      Rect.fromLTWH(center.dx + 1, center.dy - 13, 12, 7),
      Paint()..color = const Color(0xFF334155),
    );
    // Tekerlekler
    for (final wx in [center.dx - 18, center.dx + 18]) {
      canvas.drawCircle(
        Offset(wx, center.dy + 11),
        6.5,
        Paint()..color = const Color(0xFF1F2937),
      );
      canvas.drawCircle(
        Offset(wx, center.dy + 11),
        2.8,
        Paint()..color = const Color(0xFFCBD5E1),
      );
    }
  }

  void _drawDirtPitchAndProps(Canvas canvas) {
    final sf = vm.level.sunsetFactor.clamp(0.0, 1.0);
    final dirtTop = Color.lerp(
      const Color(0xFFD2A679),
      const Color(0xFF8C6239),
      sf * 0.65,
    )!;
    final dirtBottom = Color.lerp(
      const Color(0xFFB5835A),
      const Color(0xFF6B4423),
      sf * 0.65,
    )!;

    // Toprak arsa zemini
    canvas.drawRect(
      const Rect.fromLTWH(0, 266, 390, 428),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [dirtTop, dirtBottom],
        ).createShader(const Rect.fromLTWH(0, 266, 390, 428)),
    );

    // Toprak çakıl & toz lekeleri
    final patchPaint = Paint()
      ..color = const Color(0xFF7C5230).withValues(alpha: 0.22);
    for (final (px, py, rx, ry) in const [
      (92.0, 322.0, 42.0, 18.0),
      (274.0, 344.0, 48.0, 20.0),
      (162.0, 444.0, 56.0, 22.0),
      (296.0, 470.0, 38.0, 16.0),
      (112.0, 542.0, 52.0, 18.0),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(px, py), width: rx * 2, height: ry * 2),
        patchPaint,
      );
    }

    // Kenarlarda seyrek arsa otları
    final grassPaint = Paint()
      ..color = Color.lerp(
        const Color(0xFF4D7C0F),
        const Color(0xFF365314),
        sf,
      )!
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    for (final pos in const [
      Offset(20, 294),
      Offset(34, 318),
      Offset(366, 304),
      Offset(358, 434),
      Offset(26, 498),
      Offset(362, 514),
      Offset(128, 280),
      Offset(252, 282),
      Offset(72, 558),
      Offset(316, 562),
    ]) {
      canvas.drawLine(pos, pos.translate(-5, -9), grassPaint);
      canvas.drawLine(pos, pos.translate(0, -11), grassPaint);
      canvas.drawLine(pos, pos.translate(5, -8), grassPaint);
    }

    // Tuğla yığınları (üst-sol top getiren çocuk taşı & sağ alt kenar)
    _drawBrickPile(canvas, const Offset(62, 276));
    _drawBrickPile(canvas, const Offset(358, 496));

    // Eski ahşap sandalye (sol seyirci kenarında)
    canvas.drawRect(
      const Rect.fromLTWH(34, 466, 26, 6),
      Paint()..color = const Color(0xFF92400E),
    );
    canvas.drawRect(
      const Rect.fromLTWH(36, 472, 4, 16),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawRect(
      const Rect.fromLTWH(54, 472, 4, 16),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawRect(
      const Rect.fromLTWH(34, 452, 4, 16),
      Paint()..color = const Color(0xFF78350F),
    );

    // Boş mavi plastik bidon (sağ kenarda, markasız)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(344, 468, 22, 26),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF0284C7),
    );
    canvas.drawRect(
      const Rect.fromLTWH(350, 463, 10, 5),
      Paint()..color = const Color(0xFF0369A1),
    );

    // Alt kaldırım (simitçinin durduğu yer)
    canvas.drawRect(
      const Rect.fromLTWH(0, 588, 390, 106),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF9CA3AF),
          const Color(0xFF475569),
          sf * 0.65,
        )!,
    );
    canvas.drawLine(
      const Offset(0, 588),
      const Offset(390, 588),
      Paint()
        ..color = const Color(0xFF6B7280)
        ..strokeWidth = 3.0,
    );
  }

  void _drawBrickPile(Canvas canvas, Offset center) {
    for (final (dx, dy, col) in const [
      (-10.0, 2.0, Color(0xFFB45309)),
      (2.0, 2.0, Color(0xFFC2410C)),
      (-4.0, -5.0, Color(0xFFDC2626)),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(center.dx + dx, center.dy + dy, 14, 8),
          const Radius.circular(1.5),
        ),
        Paint()..color = col,
      );
    }
  }

  void _drawStoneGoalsAndChalkLines(Canvas canvas) {
    // Tebeşirle çizilmiş basit mahalle sahası sınırları ve orta saha çizgisi
    final chalkPaint = Paint()
      ..color = const Color(0xFFFFFBEB).withValues(alpha: 0.62)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    canvas.drawRect(MahalleMaciLayout.pitchRect, chalkPaint);
    canvas.drawLine(
      Offset(
        MahalleMaciLayout.pitchRect.center.dx,
        MahalleMaciLayout.pitchRect.top,
      ),
      Offset(
        MahalleMaciLayout.pitchRect.center.dx,
        MahalleMaciLayout.pitchRect.bottom,
      ),
      chalkPaint,
    );
    canvas.drawCircle(MahalleMaciLayout.pitchRect.center, 34, chalkPaint);
    canvas.drawCircle(
      MahalleMaciLayout.pitchRect.center,
      3.5,
      Paint()..color = const Color(0xFFFFFBEB).withValues(alpha: 0.72),
    );

    // Sol taş kale (iki yığın taş + üstünde okul çantası & ceket direk gibi!)
    _drawStoneGoalPost(
      canvas,
      const Offset(44, 326),
      isBag: true,
      color: const Color(0xFF2563EB),
    );
    _drawStoneGoalPost(
      canvas,
      const Offset(44, 412),
      isBag: false,
      color: const Color(0xFFDC2626),
    );

    // Sağ taş kale (ceket ve çanta direk gibi!)
    _drawStoneGoalPost(
      canvas,
      const Offset(346, 326),
      isBag: false,
      color: const Color(0xFF15803D),
    );
    _drawStoneGoalPost(
      canvas,
      const Offset(346, 412),
      isBag: true,
      color: const Color(0xFFD97706),
    );
  }

  void _drawStoneGoalPost(
    Canvas canvas,
    Offset pos, {
    required bool isBag,
    required Color color,
  }) {
    // Büyük kale taşları
    canvas.drawOval(
      Rect.fromCenter(center: pos.translate(0, 6), width: 22, height: 12),
      Paint()..color = const Color(0xFF64748B),
    );
    canvas.drawOval(
      Rect.fromCenter(center: pos.translate(3, 1), width: 16, height: 10),
      Paint()..color = const Color(0xFF94A3B8),
    );
    if (isBag) {
      // Okul çantası
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: pos.translate(-1, -7), width: 14, height: 16),
          const Radius.circular(4),
        ),
        Paint()..color = color,
      );
      canvas.drawRect(
        Rect.fromCenter(center: pos.translate(-1, -4), width: 10, height: 5),
        Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: 0.6),
      );
    } else {
      // Katlanmış ceket/hırka
      canvas.drawOval(
        Rect.fromCenter(center: pos.translate(-1, -6), width: 18, height: 11),
        Paint()..color = color,
      );
    }
  }

  void _drawStreetLampsStatic(Canvas canvas) {
    for (final poleX in const [28.0, 362.0]) {
      canvas.drawLine(
        Offset(poleX, 152),
        Offset(poleX, 272),
        Paint()
          ..color = const Color(0xFF334155)
          ..strokeWidth = 3.6,
      );
      final armDir = poleX < 195 ? 1.0 : -1.0;
      canvas.drawLine(
        Offset(poleX, 154),
        Offset(poleX + armDir * 24, 150),
        Paint()
          ..color = const Color(0xFF334155)
          ..strokeWidth = 2.6,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(poleX + armDir * 24, 153),
          width: 14,
          height: 6,
        ),
        Paint()
          ..color = vm.level.streetLampsOn
              ? const Color(0xFFFEF08A)
              : const Color(0xFF94A3B8),
      );
    }
  }

  void _drawStreetLampGlows(Canvas canvas) {
    final pulse = 0.88 + 0.12 * sin(vm.elapsedTime * 3.5);
    for (final lampPos in const [Offset(52, 155), Offset(338, 155)]) {
      final cone = Path()
        ..moveTo(lampPos.dx - 8, lampPos.dy)
        ..lineTo(lampPos.dx + 8, lampPos.dy)
        ..lineTo(lampPos.dx + 68, 360)
        ..lineTo(lampPos.dx - 68, 360)
        ..close();
      canvas.drawPath(
        cone,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFFFEF08A).withValues(alpha: 0.28 * pulse),
              const Color(0xFFF59E0B).withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromLTWH(lampPos.dx - 70, lampPos.dy, 140, 210)),
      );
      canvas.drawCircle(
        lampPos,
        14,
        Paint()
          ..color = const Color(0xFFFEF08A).withValues(alpha: 0.35 * pulse),
      );
    }
  }
}
