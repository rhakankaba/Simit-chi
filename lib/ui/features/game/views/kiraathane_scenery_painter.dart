part of 'kiraathane_painter.dart';

void _recordStaticBackground(Canvas canvas, KiraathaneDecor decor) {
  const w = GameViewModel.worldWidth;
  const h = GameViewModel.worldHeight;

  // 1. Retro karo/parke zemin (varsa `env/floor_tile.png` ile döşe!)
  const tile = 78.0;
  final floorImg = SpriteCache.instance.get('env/floor_tile');
  if (floorImg != null) {
    final src = Rect.fromLTWH(
      0,
      0,
      floorImg.width.toDouble(),
      floorImg.height.toDouble(),
    );
    for (var y = 100.0; y < h; y += tile) {
      for (var x = 0.0; x < w; x += tile) {
        canvas.drawImageRect(
          floorImg,
          src,
          Rect.fromLTWH(x, y, tile, tile),
          _spritePaint,
        );
      }
    }
  } else {
    const vecTile = 39.0;
    final lightTile = Paint()..color = const Color(0xFF73533F);
    final darkTile = Paint()..color = const Color(0xFF634534);
    for (var row = 2; row < (h / vecTile).ceil(); row++) {
      for (var col = 0; col < (w / vecTile).ceil(); col++) {
        canvas.drawRect(
          Rect.fromLTWH(col * vecTile, row * vecTile, vecTile, vecTile),
          (row + col).isEven ? lightTile : darkTile,
        );
      }
    }
  }

  // Sıcak orta salon ışığı + kenar vinyeti
  final glowPaint = Paint()
    ..shader = RadialGradient(
      colors: [
        const Color(0xFFFFD691).withValues(alpha: 0.14),
        const Color(0xFF140A05).withValues(alpha: 0.36),
      ],
    ).createShader(const Rect.fromLTWH(0, 100, w, h - 100));
  canvas.drawRect(const Rect.fromLTWH(0, 100, w, h - 100), glowPaint);

  // 2. Üst duvar + ahşap lambri (varsa `env/wall_lambri.png`)
  if (!_drawSprite(
    canvas,
    'env/wall_lambri',
    const Rect.fromLTWH(0, 0, w, 108),
  )) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, 74),
      Paint()..color = decor.wallColor,
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 74, w, 34),
      Paint()..color = const Color(0xFF5C3822),
    );
    final lambriLine = Paint()
      ..color = const Color(0xFF3D2314)
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < w; x += 22) {
      canvas.drawLine(Offset(x, 74), Offset(x, 108), lambriLine);
    }
    canvas.drawRect(
      const Rect.fromLTWH(0, 72, w, 4),
      Paint()..color = const Color(0xFF3D2314),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 105, w, 4),
      Paint()..color = const Color(0xFF3D2314),
    );
  }

  // 3. Klasik Çerçeveli Kıraathane Levhası
  canvas.drawRect(
    const Rect.fromLTWH(112, 46, 166, 32),
    Paint()
      ..color = decor.hasChampionBanner
          ? const Color(0xFFB45309)
          : const Color(0xFF3E2415),
  );
  canvas.drawRect(
    const Rect.fromLTWH(116, 50, 158, 24),
    Paint()..color = const Color(0xFFF8F1DF),
  );
  canvas.drawRect(
    const Rect.fromLTWH(118, 52, 154, 20),
    Paint()
      ..color = decor.hasChampionBanner
          ? const Color(0xFFD97706)
          : const Color(0xFFB91C1C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0,
  );
  _paintCachedText(
    canvas,
    decor.signText,
    const Offset(195, 62),
    fontSize: 9.2,
    color: const Color(0xFF7C2D12),
    bold: true,
  );

  // Dekor: Kış Sobası
  if (decor.hasStove) {
    if (!_drawSprite(
      canvas,
      'objects/winter_stove',
      const Rect.fromLTWH(288, 44, 42, 66),
    )) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(296, 78, 26, 30),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFF292524),
      );
      canvas.drawRect(
        const Rect.fromLTWH(306, 46, 6, 32),
        Paint()..color = const Color(0xFF44403C),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(302, 88, 14, 10),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFF97316),
      );
    }
  }

  // Dekor: Şampiyonlar Lokali flamaları
  if (decor.hasChampionBanner) {
    final flagPaint = Paint()..color = const Color(0xFFD97706);
    for (final fx in const [102.0, 288.0]) {
      final path = Path()
        ..moveTo(fx - 7, 46)
        ..lineTo(fx + 7, 46)
        ..lineTo(fx + 7, 68)
        ..lineTo(fx, 74)
        ..lineTo(fx - 7, 68)
        ..close();
      canvas.drawPath(path, flagPaint);
    }
  }

  // 4. Çay Ocağı & Bakır Semaver (varsa `objects/copper_semaver.png`)
  canvas.drawRect(
    const Rect.fromLTWH(10, 82, 86, 28),
    Paint()..color = const Color(0xFF4A2B18),
  );
  canvas.drawRect(
    const Rect.fromLTWH(8, 79, 90, 5),
    Paint()..color = const Color(0xFF8A5A3C),
  );
  if (!_drawSprite(
    canvas,
    'objects/copper_semaver',
    const Rect.fromLTWH(18, 30, 46, 56),
  )) {
    final semPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF92400E), Color(0xFFF59E0B), Color(0xFF78350F)],
      ).createShader(const Rect.fromLTWH(28, 48, 24, 31));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(28, 48, 24, 31),
        const Radius.circular(5),
      ),
      semPaint,
    );
    canvas.drawCircle(
      const Offset(40, 44),
      8,
      Paint()..color = const Color(0xFFB45309),
    );
  }

  // 5. Duvar Saati (sabit kadran)
  const clockCenter = Offset(348, 60);
  canvas.drawCircle(clockCenter, 16, Paint()..color = const Color(0xFF3E2415));
  canvas.drawCircle(clockCenter, 13, Paint()..color = const Color(0xFFFDF8EE));

  // 6. Alt Giriş Kapısı
  canvas.drawRect(
    const Rect.fromLTWH(0, h - 28, w, 28),
    Paint()..color = const Color(0xFF3D2213),
  );
  canvas.drawRect(
    const Rect.fromLTWH(116, h - 26, 158, 26),
    Paint()..color = const Color(0xFF5C341D),
  );
  canvas.drawRect(
    const Rect.fromLTWH(120, h - 23, 150, 19),
    Paint()
      ..color = const Color(0xFFD97706)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1,
  );
  _paintCachedText(
    canvas,
    '— KIRAATHANE GİRİŞİ —',
    const Offset(w / 2, h - 13.5),
    fontSize: 9.5,
    color: const Color(0xFFFDE68A),
    bold: true,
  );
}

/// Kıraathane arka planı, masalar ve pervane esintisi çizimleri.
extension KiraathaneSceneryPainter on KiraathanePainter {
  void _drawBackground(Canvas canvas) {
    const w = GameViewModel.worldWidth;

    // 1. Önbelleğe alınmış sabit kıraathane zemin, duvar, tabela ve dekorunu tek seferde çiz!
    canvas.drawPicture(_getOrBuildStaticBackground(vm.cosmetics.decor));

    // 2. Hareketli semaver buharı
    for (var s = 0; s < 2; s++) {
      final phase = (vm.elapsedTime * 1.8 + s * 1.3) % 2.0;
      final sy = 36 - phase * 10;
      final sx = 37 + s * 6 + sin(vm.elapsedTime * 3 + s) * 2.5;
      final alpha = ((1 - phase / 2) * 0.55).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(sx, sy),
        2.4,
        Paint()
          ..color = Colors.white.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    // 3. Hareketli duvar saati akrep/yelkovanı
    const clockCenter = Offset(348, 60);
    final handPaint = Paint()
      ..color = const Color(0xFF1F2937)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      clockCenter,
      clockCenter +
          Offset(
            cos(vm.elapsedTime * 0.2 - 1) * 7,
            sin(vm.elapsedTime * 0.2 - 1) * 7,
          ),
      handPaint,
    );
    canvas.drawLine(
      clockCenter,
      clockCenter +
          Offset(
            cos(vm.elapsedTime * 1.2) * 10,
            sin(vm.elapsedTime * 1.2) * 10,
          ),
      handPaint,
    );

    // 4. Dönen tavan vantilatörü (varsa `objects/ceiling_fan.png`)
    canvas.save();
    canvas.translate(w / 2, 345);
    canvas.rotate(vm.fanAngle);
    final fanSprite = SpriteCache.instance.get('objects/ceiling_fan');
    if (fanSprite != null) {
      final fanOpacity = vm.isFanGustActive ? 0.55 : 0.28;
      canvas.drawImageRect(
        fanSprite,
        Rect.fromLTWH(
          0,
          0,
          fanSprite.width.toDouble(),
          fanSprite.height.toDouble(),
        ),
        const Rect.fromLTWH(-96, -96, 192, 192),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(255, 255, 255, fanOpacity),
      );
    } else {
      final bladeAlpha = vm.isFanGustActive
          ? 0.24
          : (vm.level.windStrength > 0 ? 0.13 : 0.06);
      final bladePaint = Paint()
        ..color = const Color(0xFF140A04).withValues(alpha: bladeAlpha);
      for (var b = 0; b < 4; b++) {
        canvas.rotate(pi / 2);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(10, -7, 88, 14),
            const Radius.circular(7),
          ),
          bladePaint,
        );
      }
    }
    if (vm.isFanGustActive) {
      canvas.drawCircle(
        Offset.zero,
        96,
        Paint()
          ..color = const Color(0xFF93C5FD).withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
    }
    canvas.restore();
  }

  void _drawTableWithSeats(
    Canvas canvas,
    TableInstance table,
    SeatInstance? lockedSeat,
  ) {
    // 1. Önce Kuzey, Batı ve Doğu kenarlarındaki sandalyeleri/amcaları çiz
    for (final seat in table.seats) {
      if (seat.side != SeatSide.south) {
        _drawSeatCharacter(canvas, seat);
      }
    }

    // 2. Masanın kendisini çiz (varsa şeffaf PNG masa sprite'ı, yoksa yeşil çuha vektör)
    final rect = Rect.fromCenter(
      center: table.center,
      width: table.width,
      height: table.height,
    );
    if (!_drawSprite(canvas, SpriteCache.tableKey(table), rect.inflate(6))) {
      // Masa gölgesi
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.shift(const Offset(0, 5)),
          const Radius.circular(10),
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.34),
      );
      // Ahşap kenar
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()..color = const Color(0xFF5C381F),
      );
      // Yeşil kıraathane çuhası
      final clothRect = rect.deflate(5);
      canvas.drawRRect(
        RRect.fromRectAndRadius(clothRect, const Radius.circular(5)),
        Paint()..color = const Color(0xFF1F6F46),
      );
      // İç dikiş çizgisi
      canvas.drawRect(
        clothRect.deflate(4),
        Paint()
          ..color = const Color(0xFF2D8A59)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    // Çok kişilik masaların ortasına minik tavla/okey taşı detayı
    if (table.maxSeats >= 3) {
      _drawCenterOkeyTile(canvas, table.center);
    } else if (table.maxSeats == 2) {
      _drawCenterTavlaDecor(canvas, table.center);
    }

    // 3. Her koltuğun masa üzerindeki tabak & ince belli çay bardağını çiz
    for (final seat in table.seats) {
      _drawSeatTableItems(canvas, seat, isLocked: identical(seat, lockedSeat));
    }

    // 3b. Masaya zıplayan tekir kedi (bu masadaysa!)
    if (vm.activeCat != null && vm.activeCat!.tableId == table.id) {
      _drawTableCat(canvas, vm.activeCat!.position);
    }

    // 4. Güney (alt) kenardaki amcayı masanın önüne çiz (2.5D derinlik!)
    for (final seat in table.seats) {
      if (seat.side == SeatSide.south) {
        _drawSeatCharacter(canvas, seat);
      }
    }

    // Masa bölgesi alt etiketi (güney koltuk yoksa masanın hemen altında)
    final hasSouth = table.seats.any((s) => s.side == SeatSide.south);
    final labelY = hasSouth
        ? table.center.dy + table.height / 2 + 44
        : table.center.dy + table.height / 2 + 12;
    _drawText(
      canvas,
      table.zoneLabel,
      Offset(table.center.dx, labelY),
      fontSize: 8.8,
      color: const Color(0xFFFDE68A).withValues(alpha: 0.6),
      bold: true,
    );
  }

  void _drawCenterOkeyTile(Canvas canvas, Offset center) {
    if (_drawSprite(
      canvas,
      'objects/okey_tiles',
      Rect.fromCenter(center: center, width: 24, height: 18),
    )) {
      return;
    }
    // Masanın ortasında küçük okey taşı yığını
    final tileRect = Rect.fromCenter(center: center, width: 14, height: 9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(tileRect, const Radius.circular(2)),
      Paint()..color = const Color(0xFFFAF3E0),
    );
    canvas.drawCircle(center, 2.0, Paint()..color = const Color(0xFFDC2626));
  }

  void _drawCenterTavlaDecor(Canvas canvas, Offset center) {
    if (_drawSprite(
      canvas,
      'objects/tavla_dice',
      Rect.fromCenter(center: center, width: 26, height: 20),
    )) {
      return;
    }
    // Minik iki tavla zarı
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + const Offset(-4, 0),
          width: 6,
          height: 6,
        ),
        const Radius.circular(1.2),
      ),
      Paint()..color = const Color(0xFFFAF3E0),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + const Offset(4, 2),
          width: 6,
          height: 6,
        ),
        const Radius.circular(1.2),
      ),
      Paint()..color = const Color(0xFFFAF3E0),
    );
  }

  void _drawFanGustOverlay(Canvas canvas) {
    if (!vm.isFanGustActive) return;
    const w = GameViewModel.worldWidth;
    final dir = vm.gustDirection.toDouble();

    // Hafif serin esinti katmanı
    canvas.drawRect(
      const Rect.fromLTWH(0, 108, w, GameViewModel.worldHeight - 136),
      Paint()..color = const Color(0xFF60A5FA).withValues(alpha: 0.08),
    );

    // Salon boyunca akan 12 rüzgar çizgisi
    final streakPaint = Paint()
      ..color = const Color(0xFFDBEAFE).withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 12; i++) {
      final y = 148.0 + i * 38.0 + sin(vm.elapsedTime * 5 + i) * 5.0;
      final speed = 250.0 + (i % 3) * 55.0;
      final rawX = (vm.elapsedTime * speed * dir + i * 83.0) % (w + 120.0);
      final startX = dir > 0 ? rawX - 60.0 : (w + 60.0) - rawX.abs();
      final len = 42.0 + (i % 4) * 14.0;
      final path = Path()
        ..moveTo(startX, y)
        ..quadraticBezierTo(
          startX + dir * (len * 0.5),
          y - 6.0 * (i.isEven ? 1 : -1),
          startX + dir * len,
          y,
        );
      canvas.drawPath(path, streakPaint);
    }
  }

  void _drawWindBadgeIfNeeded(Canvas canvas) {
    // Masaya zıplayan tekir kedi uyarısı (alt oyun alanında dikkat çekici kehribar pankart!)
    if (vm.activeCat != null) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 536),
        title: 'MASAYA KEDİ ZIPLADI!',
        subtitle: 'Kediye dokunup kov — Çaylara dikkat!',
        theme: ObstacleAlertTheme.tableCat,
        elapsedTime: vm.elapsedTime,
        width: 282,
        height: 50,
        titleFontSize: 15.8,
        subtitleFontSize: 10.2,
      );
    }

    if (vm.isFanGustWarning) {
      final dir = vm.gustDirection > 0 ? '→' : '←';
      final sec = vm.gustWarningRemaining.toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 134),
        title: 'ESİNTİ GELİYOR! $dir',
        subtitle: 'Pervane rüzgârı ($sec sn) — Nişanı ayarla',
        theme: ObstacleAlertTheme.fanGust,
        elapsedTime: vm.elapsedTime,
        width: 286,
        height: 50,
        titleFontSize: 16.0,
        subtitleFontSize: 10.2,
      );
      return;
    }

    if (vm.isFanGustActive) {
      final dir = vm.gustDirection > 0 ? '→→' : '←←';
      final sec = vm.gustTimeRemaining.toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 134),
        title: 'PERVANE ESİNTİSİ! $dir',
        subtitle: 'Kalan $sec sn — Simit rüzgârla savruluyor',
        theme: ObstacleAlertTheme.fanGust,
        elapsedTime: vm.elapsedTime,
        width: 288,
        height: 52,
        titleFontSize: 16.2,
        subtitleFontSize: 10.3,
      );
      return;
    }

    if (vm.level.windStrength <= 0) return;
    final wind = vm.currentWindX;
    final dir = wind >= 0 ? '→' : '←';
    final strength = wind.abs().round();
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(130, 114, 130, 22),
      const Radius.circular(11),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFF1E293B).withValues(alpha: 0.82),
    );
    _drawText(
      canvas,
      'Vantilatör $dir $strength',
      const Offset(195, 125),
      fontSize: 10,
      color: const Color(0xFF93C5FD),
      bold: true,
    );
  }
}
