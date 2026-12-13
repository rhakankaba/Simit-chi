part of 'piknik_painter.dart';

/// Göl Kenarı Pikniği oyuncu, nişan kılavuzu, uçan simit ve 3 engel çizimi:
/// 1) Mangal devrilme sis/dumanı ("Enişte mangalı devirdi!")
/// 2) Top kafaya çarpması ("Top kafana çarptı!")
/// 3) Gökten alçalan uçurtma ("Uçurtma yüzüne geldi!" — aşağı kaydırarak kaldır)
extension PiknikObstaclesPainter on PiknikPainter {
  void _drawAimAndPlayer(
    Canvas canvas,
    PiknikTargetInstance? lockedTarget, {
    required double smokeDensity,
  }) {
    final player = SharedThrowMechanics.playerPos;

    if (vm.isCharging && vm.phase == GamePhase.playing && !vm.isKiteCovered) {
      // Yoğun mangal dumanında nişan çizgisi belirgin biçimde soluklaşır ve kilit halkası gizlenir
      final heavySmoke = smokeDensity > 0.35;
      final smokeVis = (1.0 - smokeDensity * 0.72).clamp(0.18, 1.0);
      AimGuidePainter.draw(
        canvas,
        playerPos: player,
        landingPoint: vm.predictedLandingPoint,
        aimAngle: vm.effectiveAimAngle,
        chargeValue: vm.effectiveChargeValue,
        aimAssist: vm.aimAssist,
        isLocked:
            !heavySmoke && (lockedTarget != null || vm.isLockedOnWatermelon),
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: vm.isDazed,
        guideOpacity: smokeVis,
      );
    }

    // Mevcut 2D simitçi çocuk (tüm diğer bölümlerle birebir aynı!)
    final wobble = vm.activeBallBonk?.aimWobbleRadians ?? 0.0;
    Simitci2DPainter.draw(
      canvas,
      position: player,
      pose: vm.simitciPose,
      aimAngle: vm.effectiveAimAngle,
      chargeValue: vm.isCharging ? vm.effectiveChargeValue : 0.0,
      traySimits: vm.traySimits,
      elapsedTime: vm.elapsedTime,
      outfit: vm.cosmetics.outfit,
      tray: vm.cosmetics.tray,
      tiltRadians: wobble * 0.45,
    );

    // Tepsi doluluk göstergesi (6 küçük simit noktası)
    final startX = player.dx - 25;
    final y = player.dy + 26;
    for (var i = 0; i < SharedThrowMechanics.maxTraySimits; i++) {
      final filled = i < vm.traySimits;
      canvas.drawCircle(
        Offset(startX + i * 10.0, y),
        3.6,
        Paint()
          ..color = filled
              ? const Color(0xFFF59E0B)
              : Colors.white.withValues(alpha: 0.25),
      );
    }
  }

  void _drawFlyingSimit(Canvas canvas, PiknikFlyingSimit simit) {
    final g = simit.groundPosition;
    final v = simit.visualPosition;
    canvas.drawOval(
      Rect.fromCenter(center: g, width: 22, height: 8),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );
    _drawSimitIcon(canvas, v, 11.5 * simit.scale, simit.rotation);
  }

  void _drawSimitIcon(Canvas canvas, Offset c, double radius, double angle) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.48,
    );
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final sesPaint = Paint()..color = const Color(0xFFFEF3C7);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      canvas.drawCircle(
        Offset(cos(a) * radius, sin(a) * radius),
        1.3,
        sesPaint,
      );
    }
    canvas.restore();
  }

  /// ENGEL 1 — Sis/duman: Enişte mangalı devirince ekranın kenarlarını daraltan
  /// yoğun gri sis/duman örtüsü hem görüş açısını azaltır hem de nişan almayı zorlaştırır.
  void _drawMangalSmokeCloud(Canvas canvas, MangalSmokeEvent smoke) {
    final d = smoke.density;
    if (d <= 0.01) return;
    final t = smoke.driftPhase;

    // 1) Kenarlardan daraltan dumanlı görüş açısı vinyeti (radial vignette — görüş açısı daralır!)
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 690),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, 0.28),
          radius: 0.85,
          colors: [
            const Color(0xFF94A3B8).withValues(alpha: 0.24 * d),
            const Color(0xFF475569).withValues(alpha: 0.64 * d),
            const Color(0xFF1E293B).withValues(alpha: 0.86 * d),
          ],
          stops: const [0.22, 0.62, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 390, 690)),
    );

    // 2) Mangaldan yayılan yoğun yuvarlanan gri duman bulutları
    for (var i = 0; i < 14; i++) {
      final col = i % 4;
      final row = i ~/ 4;
      final cx = 48.0 + col * 98.0 + sin(t * 1.6 + i) * 20.0;
      final cy = 155.0 + row * 108.0 + cos(t * 1.2 + i * 0.7) * 16.0;
      final r = 64.0 + (i % 3) * 16.0;
      canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFE2E8F0).withValues(alpha: 0.72 * d),
              const Color(0xFF94A3B8).withValues(alpha: 0.42 * d),
              const Color(0xFF64748B).withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
      );
    }

    if (smoke.phase == MangalSmokePhase.warning) {
      final sec = smoke.warningRemaining.clamp(0.0, 2.0).toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 134),
        title: 'MANGAL DUMANI GELİYOR!',
        subtitle: 'Enişte mangalı devirmek üzere ($sec sn)!',
        theme: ObstacleAlertTheme.mangalSmoke,
        elapsedTime: vm.elapsedTime,
        width: 294,
        height: 52,
        titleFontSize: 15.8,
        subtitleFontSize: 10.2,
      );
    } else if (smoke.phase == MangalSmokePhase.active) {
      final sec = smoke.activeRemaining.clamp(0.0, 6.0).toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 134),
        title: 'ENİŞTE MANGALI DEVİRDİ!',
        subtitle: 'Görüş daraldı ($sec sn) — Nişan dumanla kayıyor',
        theme: ObstacleAlertTheme.mangalSmoke,
        elapsedTime: vm.elapsedTime,
        width: 296,
        height: 54,
        titleFontSize: 16.0,
        subtitleFontSize: 10.2,
        alpha: d,
      );
    }
  }

  /// ENGEL 2 — Top kafaya çarpması: uyarıda top oyuncuya doğru uçar; çarpınca
  /// başın üstünde dönen yıldızlar ve canlı yeşil "TOP KAFANA ÇARPTI!" pankartı görünür.
  void _drawBallBonkObstacle(Canvas canvas, BallBonkEvent bonk) {
    final playerHead = SharedThrowMechanics.playerPos.translate(0, -34);
    if (bonk.phase == BallBonkPhase.warning) {
      final p = bonk.approachProgress;
      final pos = Offset(
        bonk.startPos.dx + (playerHead.dx - bonk.startPos.dx) * p,
        bonk.startPos.dy +
            (playerHead.dy - bonk.startPos.dy) * p -
            sin(p * pi) * 48.0,
      );
      final radius = 9.0 + p * 7.0;
      canvas.drawCircle(pos, radius, Paint()..color = Colors.white);
      canvas.drawCircle(
        pos,
        radius,
        Paint()
          ..color = const Color(0xFF1F2937)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.drawCircle(
        pos,
        radius * 0.36,
        Paint()..color = const Color(0xFF1F2937),
      );

      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 534),
        title: 'DİKKAT! TOP GELİYOR!',
        subtitle: 'Çocukların topu kafana doğru uçuyor!',
        theme: ObstacleAlertTheme.ballBonk,
        elapsedTime: vm.elapsedTime,
        width: 286,
        height: 52,
        titleFontSize: 16.8,
        subtitleFontSize: 10.4,
      );
      return;
    }

    // Baş dönmesi yıldızları (3 sn)
    for (var i = 0; i < 3; i++) {
      final a = bonk.wobblePhase * 5.2 + i * (pi * 2 / 3);
      final sx = playerHead.dx + cos(a) * 22.0;
      final sy = playerHead.dy - 14.0 + sin(a) * 7.5;
      canvas.drawCircle(
        Offset(sx, sy),
        4.0,
        Paint()..color = const Color(0xFFFACC15),
      );
      canvas.drawCircle(
        Offset(sx, sy),
        4.0,
        Paint()
          ..color = const Color(0xFF92400E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    // Sabuna Bastın ile aynı etkileyici pankart — canlı yeşil tema + yıldız süslemeli!
    final sec = bonk.dazeRemaining.clamp(0.0, 3.0).toStringAsFixed(1);
    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 534),
      title: 'TOP KAFANA ÇARPTI!',
      subtitle: 'BAŞIN DÖNÜYOR! ($sec sn) — Nişan sallanıyor',
      theme: ObstacleAlertTheme.ballBonk,
      elapsedTime: bonk.wobblePhase,
      width: 294,
      height: 58,
      titleFontSize: 18.6,
      subtitleFontSize: 11.0,
      tiltAmplitude: 0.045,
      pulseAmplitude: 0.045,
    );
  }

  /// ENGEL 3 — Alçalan uçurtma (hamamdaki peştemal etkileşiminin birebir aynısı!).
  void _drawKiteObstacle(Canvas canvas, FlyingKiteEvent kite) {
    if (kite.phase == KiteObstaclePhase.warning) {
      final p = (1.0 - kite.warningRemaining).clamp(0.0, 1.0);
      final cy = 62.0 + p * 170.0;
      final cx = 195.0 + sin(p * pi * 3) * 24.0;
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(sin(p * pi * 4) * 0.25);
      _drawKiteShape(canvas, 34.0 + p * 26.0);
      canvas.restore();

      final sec = kite.warningRemaining.clamp(0.0, 1.5).toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 224),
        title: 'UÇURTMA ALÇALIYOR!',
        subtitle: 'Gökten iniyor ($sec sn) — Gelince aşağı kaydır!',
        theme: ObstacleAlertTheme.flyingKite,
        elapsedTime: vm.elapsedTime,
        width: 292,
        height: 54,
        titleFontSize: 17.0,
        subtitleFontSize: 10.4,
      );
      return;
    }

    // Ekranı kaplayan büyük renkli uçurtma — aşağı kaydırarak kaldırılır!
    final dy = kite.swipeOffsetY;
    canvas.save();
    canvas.translate(0, dy);

    final coverRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(24, 130, 342, 410),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      coverRect.shift(const Offset(0, 6)),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );

    // Uçurtma kumaş yüzeyi (4 renkli altıgen/elmas desenli geleneksel çıtalı uçurtma)
    canvas.save();
    canvas.clipRRect(coverRect);
    canvas.drawRect(
      const Rect.fromLTWH(24, 130, 171, 205),
      Paint()..color = const Color(0xFFEF4444),
    );
    canvas.drawRect(
      const Rect.fromLTWH(195, 130, 171, 205),
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawRect(
      const Rect.fromLTWH(24, 335, 171, 205),
      Paint()..color = const Color(0xFF3B82F6),
    );
    canvas.drawRect(
      const Rect.fromLTWH(195, 335, 171, 205),
      Paint()..color = const Color(0xFF10B981),
    );
    // Çapraz ahşap çıtalar
    final woodPaint = Paint()
      ..color = const Color(0xFF78350F)
      ..strokeWidth = 6.0;
    canvas.drawLine(const Offset(195, 130), const Offset(195, 540), woodPaint);
    canvas.drawLine(const Offset(24, 335), const Offset(366, 335), woodPaint);
    canvas.restore();

    canvas.drawRRect(
      coverRect,
      Paint()
        ..color = const Color(0xFFFEF3C7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    // Kuyruk kurdeleleri
    final tailPaint = Paint()
      ..color = const Color(0xFFFEF3C7)
      ..strokeWidth = 2.6;
    canvas.drawLine(const Offset(195, 540), const Offset(185, 578), tailPaint);
    canvas.drawCircle(
      const Offset(189, 558),
      6,
      Paint()..color = const Color(0xFFFDE047),
    );
    canvas.drawCircle(
      const Offset(185, 576),
      6,
      Paint()..color = const Color(0xFFF472B6),
    );

    // Canlı fuşya-mor pankart stiliyle uçurtma kaldırma uyarısı!
    final sec = kite.coverRemaining.clamp(0.0, 3.0).toStringAsFixed(1);
    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 335),
      title: 'UÇURTMA YÜZÜNE GELDİ!',
      subtitle: '↓ AŞAĞI KAYDIRARAK KALDIR! ($sec sn) ↓',
      theme: ObstacleAlertTheme.flyingKite,
      elapsedTime: vm.elapsedTime,
      width: 304,
      height: 62,
      titleFontSize: 17.5,
      subtitleFontSize: 11.0,
      tiltAmplitude: 0.025,
      pulseAmplitude: 0.04,
    );

    canvas.restore();
  }

  void _drawKiteShape(Canvas canvas, double size) {
    final path = Path()
      ..moveTo(0, -size)
      ..lineTo(size * 0.72, 0)
      ..lineTo(0, size)
      ..lineTo(-size * 0.72, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFEF4444));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFEF3C7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawLine(
      Offset(0, -size),
      Offset(0, size),
      Paint()
        ..color = const Color(0xFF78350F)
        ..strokeWidth = 2.0,
    );
    canvas.drawLine(
      Offset(-size * 0.72, 0),
      Offset(size * 0.72, 0),
      Paint()
        ..color = const Color(0xFF78350F)
        ..strokeWidth = 2.0,
    );
  }
}
