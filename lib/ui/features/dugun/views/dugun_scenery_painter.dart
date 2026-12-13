part of 'dugun_painter.dart';

/// Köy Düğünü sabit avlu arka planı: akşam alacakaranlığı, köy evleri silüeti,
/// taş döşeli oyun pisti, gelin-damat masası & çiçekli kemer, davul-zurna köşesi,
/// keşkek kazanı, renkli bayraklar ve ampul dizileri.
extension DugunSceneryPainter on DugunPainter {
  void _drawStaticCourtyardBackdrop(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;
    const h = SharedThrowMechanics.worldHeight;

    // 1. Sıcak Anadolu akşamı gökyüzü
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF1E1B4B),
          Color(0xFF312E81),
          Color(0xFF581C87),
          Color(0xFF9A3412),
        ],
        stops: [0.0, 0.35, 0.72, 1.0],
      ).createShader(const Rect.fromLTWH(0, 0, w, 156));
    canvas.drawRect(const Rect.fromLTWH(0, 0, w, 156), skyPaint);

    // Yıldızlar ve hilal ay
    final starPaint = Paint()
      ..color = const Color(0xFFFEF08A).withValues(alpha: 0.78);
    const stars = [
      Offset(34, 24),
      Offset(82, 42),
      Offset(128, 18),
      Offset(172, 36),
      Offset(224, 22),
      Offset(286, 38),
      Offset(352, 26),
      Offset(60, 68),
      Offset(320, 62),
    ];
    for (final st in stars) {
      canvas.drawCircle(st, 1.6, starPaint);
    }
    canvas.drawCircle(
      const Offset(338, 42),
      13,
      Paint()..color = const Color(0xFFFEF3C7),
    );
    canvas.drawCircle(
      const Offset(343, 39),
      11.5,
      Paint()..color = const Color(0xFF282468),
    );

    // Uzak köy evleri ve kavak ağaçları silüeti
    final housePaint = Paint()..color = const Color(0xFF291F3E);
    final roofPaint = Paint()..color = const Color(0xFF5C2434);
    final winPaint = Paint()
      ..color = const Color(0xFFFDE047).withValues(alpha: 0.8);

    void drawHouse(double x, double y, double bw, double bh) {
      canvas.drawRect(Rect.fromLTWH(x, y, bw, bh), housePaint);
      final roof = Path()
        ..moveTo(x - 4, y)
        ..lineTo(x + bw / 2, y - 16)
        ..lineTo(x + bw + 4, y)
        ..close();
      canvas.drawPath(roof, roofPaint);
      canvas.drawRect(Rect.fromLTWH(x + 8, y + 10, 7, 9), winPaint);
      canvas.drawRect(Rect.fromLTWH(x + bw - 15, y + 10, 7, 9), winPaint);
    }

    drawHouse(10, 102, 52, 42);
    drawHouse(74, 108, 44, 36);
    drawHouse(274, 104, 48, 40);
    drawHouse(332, 98, 52, 46);

    // Kavak ağaçları
    final treePaint = Paint()..color = const Color(0xFF1F2E28);
    for (final tx in [66.0, 126.0, 262.0, 326.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(tx, 108), width: 14, height: 54),
        treePaint,
      );
    }

    // Avlu alçak taş duvarı
    canvas.drawRect(
      const Rect.fromLTWH(0, 138, w, 20),
      Paint()..color = const Color(0xFF78716C),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 138, w, 4),
      Paint()..color = const Color(0xFFA8A29E),
    );

    // 2. Sıcak taş döşeli düğün avlusu zemini
    final floorPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF8C6B4E),
          Color(0xFF7B5B3F),
          Color(0xFF664830),
          Color(0xFF523824),
        ],
      ).createShader(const Rect.fromLTWH(0, 158, w, h - 158));
    canvas.drawRect(const Rect.fromLTWH(0, 158, w, h - 158), floorPaint);

    // Taş avlu derzleri (hafif dokulu)
    final groutPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.12)
      ..strokeWidth = 1.0;
    for (var y = 178.0; y < h; y += 34.0) {
      canvas.drawLine(Offset(0, y), Offset(w, y), groutPaint);
      final stagger = ((y ~/ 34) % 2) * 24.0;
      for (var x = stagger; x < w; x += 48.0) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 34.0), groutPaint);
      }
    }

    // 3. Gelin-damat masası (sol) ile sandalyelerin (sağ) tam ortasında HALAY / OYUN PİSTİ
    final danceFloorRect = Rect.fromCenter(
      center: const Offset(198.0, 354.0),
      width: 168.0,
      height: 196.0,
    );
    canvas.drawOval(
      danceFloorRect,
      Paint()..color = const Color(0xFF9C7A58).withValues(alpha: 0.58),
    );
    canvas.drawOval(
      danceFloorRect,
      Paint()
        ..color = const Color(0xFFFDE68A).withValues(alpha: 0.48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
    canvas.drawOval(
      danceFloorRect.deflate(9),
      Paint()
        ..color = const Color(0xFFDC2626).withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 4. Üstte çapraz kâğıt üçgen bayrak dizileri (statik kordonlar)
    _drawPennantRope(canvas, const Offset(-6, 78), const Offset(396, 118), 15);
    _drawPennantRope(canvas, const Offset(-6, 122), const Offset(396, 82), 15);

    // Alt oyuncu alanı sıcak halı şeridi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 608, w - 56, 66),
        const Radius.circular(18),
      ),
      Paint()..color = const Color(0xFF7F1D1D).withValues(alpha: 0.32),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(34, 613, w - 68, 56),
        const Radius.circular(14),
      ),
      Paint()
        ..color = const Color(0xFFFDE68A).withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  void _drawPennantRope(Canvas canvas, Offset a, Offset b, int count) {
    final ropePath = Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(
        (a.dx + b.dx) / 2,
        (a.dy + b.dy) / 2 + 24,
        b.dx,
        b.dy,
      );
    canvas.drawPath(
      ropePath,
      Paint()
        ..color = const Color(0xFF3F2E21)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    const colors = [
      Color(0xFFEF4444),
      Color(0xFFFACC15),
      Color(0xFFEC4899),
      Color(0xFF38BDF8),
      Color(0xFF4ADE80),
      Color(0xFFF97316),
    ];

    final cx = (a.dx + b.dx) / 2;
    final cy = (a.dy + b.dy) / 2 + 24;
    for (var i = 1; i < count; i++) {
      final t = i / count;
      final inv = 1.0 - t;
      final px = inv * inv * a.dx + 2 * inv * t * cx + t * t * b.dx;
      final py = inv * inv * a.dy + 2 * inv * t * cy + t * t * b.dy;
      final flag = Path()
        ..moveTo(px - 7, py)
        ..lineTo(px + 7, py)
        ..lineTo(px, py + 13)
        ..close();
      canvas.drawPath(flag, Paint()..color = colors[i % colors.length]);
    }
  }

  void _drawCoupleTableAndArch(Canvas canvas) {
    // Sol kenarda Gelin & Damat arkası beyaz çiçekli tül kemer (dikey kavisli)
    final archRect = Rect.fromCenter(
      center: const Offset(56, 349),
      width: 72,
      height: 122,
    );
    canvas.drawArc(
      archRect,
      pi * 0.55,
      pi * 0.90,
      false,
      Paint()
        ..color = const Color(0xFFFFFBEB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.5,
    );
    canvas.drawArc(
      archRect,
      pi * 0.55,
      pi * 0.90,
      false,
      Paint()
        ..color = const Color(0xFFFDA4AF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    // Kemer üzerindeki güller
    for (var i = 0; i <= 5; i++) {
      final ang = pi * 0.58 + (pi * 0.84 * i / 5);
      final fx = 56 + cos(ang) * 36;
      final fy = 349 + sin(ang) * 61;
      canvas.drawCircle(
        Offset(fx, fy),
        4.6,
        Paint()
          ..color = i.isEven
              ? const Color(0xFFFB7185)
              : const Color(0xFFFDE047),
      );
      canvas.drawCircle(
        Offset(fx + 2.5, fy + 2.5),
        2.8,
        Paint()..color = const Color(0xFF22C55E),
      );
    }

    // Gelin & Damat masası (solda dikey, piste bakan beyaz örtülü & kırmızı kurdeleli)
    final tableRect = DugunLayout.coupleTableRect;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        tableRect.shift(const Offset(3, 4)),
        const Radius.circular(8),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.26),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(tableRect, const Radius.circular(8)),
      Paint()..color = const Color(0xFFFFFBEB),
    );
    // Piste bakan kenarda kırmızı saten masa eteği dalgaları
    final drapePath = Path()
      ..moveTo(tableRect.right - 5, tableRect.top + 4)
      ..quadraticBezierTo(
        tableRect.right + 3,
        tableRect.top + 30,
        tableRect.right - 6,
        tableRect.center.dy,
      )
      ..quadraticBezierTo(
        tableRect.right + 3,
        tableRect.bottom - 30,
        tableRect.right - 5,
        tableRect.bottom - 4,
      );
    canvas.drawPath(
      drapePath,
      Paint()
        ..color = const Color(0xFFE11D48)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
    // Orta çiçek buketi
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(tableRect.center.dx, tableRect.center.dy),
        width: 14,
        height: 30,
      ),
      Paint()..color = const Color(0xFF16A34A),
    );
    for (final dy in [-8.0, 0.0, 8.0]) {
      canvas.drawCircle(
        Offset(tableRect.center.dx, tableRect.center.dy + dy),
        4.0,
        Paint()
          ..color = dy == 0 ? const Color(0xFFF43F5E) : const Color(0xFFFDE68A),
      );
    }
  }

  void _drawOrchestraCornerProps(Canvas canvas) {
    // Karşıda (üst-ortada) davul-zurna sahne kilimi
    final rugRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(130, 170, 130, 50),
      const Radius.circular(10),
    );
    canvas.drawRRect(rugRect, Paint()..color = const Color(0xFF991B1B));
    canvas.drawRRect(
      rugRect.deflate(4),
      Paint()
        ..color = const Color(0xFFFACC15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    // Sahnenin iki yanında köy hoparlörleri
    for (final sx in [110.0, 264.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(sx, 174, 16, 28),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF1F2937),
      );
      canvas.drawCircle(
        Offset(sx + 8, 184),
        4.4,
        Paint()..color = const Color(0xFF4B5563),
      );
      canvas.drawCircle(
        Offset(sx + 8, 195),
        3.0,
        Paint()..color = const Color(0xFF4B5563),
      );
    }
  }

  void _drawCauldronProps(Canvas canvas) {
    // Hemen sağımızda (sağ altta) keşkek/pilav kazanı ocağı
    final c = DugunLayout.cauldronPos;
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, 18), width: 54, height: 18),
      Paint()..color = const Color(0xFF44403C),
    );
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, 16), width: 34, height: 10),
      Paint()..color = const Color(0xFFEA580C),
    );
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, 16), width: 20, height: 6),
      Paint()..color = const Color(0xFFFACC15),
    );
    // Büyük bakır/çelik düğün kazanı
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, 6), width: 46, height: 28),
      Paint()..color = const Color(0xFF64748B),
    );
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, -4), width: 42, height: 13),
      Paint()..color = const Color(0xFF94A3B8),
    );
    // İçindeki sıcak keşkek/pilav
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, -4), width: 34, height: 9),
      Paint()..color = const Color(0xFFFEF3C7),
    );
    canvas.drawCircle(
      c.translate(-23, 2),
      4.5,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawCircle(
      c.translate(23, 2),
      4.5,
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  void _drawWeddingChairs(Canvas canvas, int activeChairCount) {
    // Sağ tarafta arka arkaya dizili sandalyeler (hepsi piste, yani sola bakar)
    for (var i = 0; i < DugunLayout.chairSeats.length; i++) {
      final pos = DugunLayout.chairSeats[i];
      final occupied = i < activeChairCount;

      canvas.drawOval(
        Rect.fromCenter(center: pos.translate(0, 18), width: 32, height: 11),
        Paint()..color = Colors.black.withValues(alpha: 0.24),
      );
      // Sandalye arkalığı sağda (piste dönük oturuş)
      final backRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: pos.translate(11, 2), width: 9, height: 26),
        const Radius.circular(4),
      );
      canvas.drawRRect(
        backRect,
        Paint()
          ..color = occupied
              ? const Color(0xFFF8FAFC)
              : const Color(0xFFE2E8F0).withValues(alpha: 0.55),
      );
      // Kırmızı saten kurdele
      canvas.drawRect(
        Rect.fromCenter(center: pos.translate(11, 2), width: 9, height: 5),
        Paint()
          ..color = const Color(0xFFE11D48)
              .withValues(alpha: occupied ? 0.9 : 0.4),
      );
      // Oturak
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: pos.translate(-1, 11), width: 24, height: 10),
          const Radius.circular(3),
        ),
        Paint()
          ..color = occupied
              ? const Color(0xFFF1F5F9)
              : const Color(0xFFCBD5E1).withValues(alpha: 0.5),
      );
    }
  }

  void _drawTwinklingGarlands(Canvas canvas) {
    final t = vm.elapsedTime;
    const bulbRows = [
      [Offset(14, 90), Offset(376, 126)],
      [Offset(14, 130), Offset(376, 92)],
    ];
    for (var r = 0; r < bulbRows.length; r++) {
      final a = bulbRows[r][0];
      final b = bulbRows[r][1];
      final cx = (a.dx + b.dx) / 2;
      final cy = (a.dy + b.dy) / 2 + 24;
      for (var i = 0; i <= 8; i++) {
        final frac = i / 8.0;
        final inv = 1.0 - frac;
        final px = inv * inv * a.dx + 2 * inv * frac * cx + frac * frac * b.dx;
        final py = inv * inv * a.dy + 2 * inv * frac * cy + frac * frac * b.dy;
        final glow = 0.55 + 0.45 * sin(t * 4.2 + i * 0.9 + r * 1.8);
        canvas.drawCircle(
          Offset(px, py + 3),
          9.0,
          Paint()
            ..color = const Color(0xFFFACC15).withValues(alpha: 0.22 * glow),
        );
        canvas.drawCircle(
          Offset(px, py + 3),
          3.4,
          Paint()
            ..color = const Color(0xFFFEF08A)
                .withValues(alpha: 0.75 + 0.25 * glow),
        );
      }
    }
  }

  void _drawCauldronSteam(Canvas canvas) {
    final c = DugunLayout.cauldronPos;
    final t = vm.elapsedTime;
    for (var i = 0; i < 3; i++) {
      final phase = (t * 0.65 + i * 0.33) % 1.0;
      final x = c.dx + sin(phase * pi * 2 + i) * 7.0 + (i - 1) * 6.0;
      final y = c.dy - 10.0 - phase * 26.0;
      final alpha = (1.0 - phase) * 0.40;
      canvas.drawCircle(
        Offset(x, y),
        5.0 + phase * 6.0,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  void _drawMusicNotes(Canvas canvas) {
    final t = vm.elapsedTime;
    final base = DugunLayout.zurnaciPos.translate(-12, -24);
    for (var i = 0; i < 2; i++) {
      final phase = (t * 0.8 + i * 0.5) % 1.0;
      final pos = Offset(
        base.dx + sin(phase * pi * 2) * 8.0 + i * 10.0,
        base.dy - phase * 22.0,
      );
      final alpha = (1.0 - phase) * 0.85;
      _drawText(
        canvas,
        i.isEven ? '♪' : '♫',
        pos,
        fontSize: 13,
        color: const Color(0xFFFDE047).withValues(alpha: alpha),
        bold: true,
      );
    }
  }
}
