part of 'altin_gunu_painter.dart';

/// Altın Günü oyuncu, nişan kılavuzu, uçan simit, 4 engel ve bonus çeyrek altın çizimi:
/// 1) Anne Terliği (sevimli çizgi film terlik + baş dönmesi yıldızları)
/// 2) Tül Perde (peştemal/uçurtma mekaniğiyle aşağı kaydırarak aç)
/// 3) Taşan Çaydanlık Buharı (yumuşak, solgun yarı saydam buhar — flaşsız!)
/// 4) Tepsiyle Çay Dağıtan Gelin (-1 can geçiş engeli)
/// 5) Bonus Çeyrek Altın (+1 can — kırmızı kurdeleli!)
extension AltinGunuObstaclesPainter on AltinGunuPainter {
  void _drawAimAndPlayer(
    Canvas canvas,
    AltinGunuTargetInstance? lockedTarget, {
    required double steamDensity,
  }) {
    final player = SharedThrowMechanics.playerPos;

    if (vm.isCharging && vm.phase == GamePhase.playing && !vm.isTulleCovered) {
      final heavySteam = steamDensity > 0.42;
      final steamVis = (1.0 - steamDensity * 0.72).clamp(0.18, 1.0);
      AimGuidePainter.draw(
        canvas,
        playerPos: player,
        landingPoint: vm.predictedLandingPoint,
        aimAngle: vm.effectiveAimAngle,
        chargeValue: vm.effectiveChargeValue,
        aimAssist: vm.aimAssist,
        isLocked:
            !heavySteam && (lockedTarget != null || vm.isLockedOnQuarterGold),
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: vm.isSlipperDazed,
        guideOpacity: steamVis,
      );
    }

    // Mevcut 2D simitçi çocuk
    final wobble = vm.activeSlipper?.aimWobbleRadians ?? 0.0;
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

    // Tepsi simit göstergesi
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

  void _drawFlyingSimit(Canvas canvas, AltinGunuFlyingSimit simit) {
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

  /// ENGEL 1 — ANNE TERLİĞİ (çizgi film tonunda sevimli, çiçekli ev terliği!)
  void _drawMotherSlipperObstacle(Canvas canvas, MotherSlipperEvent sl) {
    final playerHead = SharedThrowMechanics.playerPos.translate(0, -34);
    if (sl.phase == SlipperObstaclePhase.warning) {
      final p = sl.approachProgress;
      final pos = Offset(
        sl.startPos.dx + (playerHead.dx - sl.startPos.dx) * p,
        sl.startPos.dy +
            (playerHead.dy - sl.startPos.dy) * p -
            sin(p * pi) * 44.0,
      );
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p * pi * 3.5);
      // Yumuşak pembe çiçekli ev terliği (çizgi film, zararsız)
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-14, -7, 28, 14),
          const Radius.circular(7),
        ),
        Paint()..color = const Color(0xFFF472B6),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-7, -7, 14, 14),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFFEC4899),
      );
      canvas.drawCircle(
        Offset.zero,
        3.2,
        Paint()..color = const Color(0xFFFEF08A),
      );
      canvas.restore();

      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 532),
        title: 'DİKKAT! ANNE TERLİĞİ!',
        subtitle: 'Ayakkabıyla salona mı girdin?!',
        theme: ObstacleAlertTheme.altinSlipper,
        elapsedTime: vm.elapsedTime,
        width: 288,
        height: 52,
        titleFontSize: 16.5,
        subtitleFontSize: 10.4,
      );
      return;
    }

    // Çarpma sonrası çizgi film dönen yıldızlar
    for (var i = 0; i < 3; i++) {
      final a = sl.wobblePhase * 5.2 + i * (pi * 2 / 3);
      final sx = playerHead.dx + cos(a) * 22.0;
      final sy = playerHead.dy - 14.0 + sin(a) * 7.5;
      canvas.drawCircle(
        Offset(sx, sy),
        4.0,
        Paint()..color = const Color(0xFFFACC15),
      );
    }

    final sec = sl.dazeRemaining.clamp(0.0, 3.0).toStringAsFixed(1);
    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 532),
      title: 'ANNE TERLİĞİNİ YEDİN!',
      subtitle: 'Ayakkabıyla eve girdiğin için anne terliğini yedin! ($sec sn)',
      theme: ObstacleAlertTheme.altinSlipper,
      elapsedTime: sl.wobblePhase,
      width: 314,
      height: 58,
      titleFontSize: 17.0,
      subtitleFontSize: 9.6,
      tiltAmplitude: 0.04,
      pulseAmplitude: 0.04,
    );
  }

  /// ENGEL 2 — TÜL PERDE (peştemal & uçurtma mekaniğinin birebir aynısı — aşağı kaydır!)
  void _drawTulleCurtainObstacle(Canvas canvas, TulleCurtainEvent tulle) {
    if (tulle.phase == TulleObstaclePhase.warning) {
      final p = (1.0 - tulle.warningRemaining).clamp(0.0, 1.0);
      final bottomY = 90.0 + p * 170.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(28, 72, 334, bottomY - 72),
          const Radius.circular(14),
        ),
        Paint()..color = const Color(0xFFFFFBEB).withValues(alpha: 0.52),
      );
      final sec = tulle.warningRemaining.clamp(0.0, 1.5).toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 224),
        title: 'RÜZGÂR ÇIKTI!',
        subtitle: 'Tül perde savruluyor ($sec sn) — Gelince aşağı kaydır!',
        theme: ObstacleAlertTheme.altinTulle,
        elapsedTime: vm.elapsedTime,
        width: 300,
        height: 54,
        titleFontSize: 16.5,
        subtitleFontSize: 10.2,
      );
      return;
    }

    // Ekranı kaplayan zarif dantelli tül perde — aşağı kaydırarak kaldır!
    final dy = tulle.swipeOffsetY;
    canvas.save();
    canvas.translate(0, dy);

    final coverRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(18, 118, 354, 434),
      const Radius.circular(18),
    );
    canvas.drawRRect(
      coverRect.shift(const Offset(0, 6)),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );
    // Zarif opak-krem tül kumaş yüzeyi (görüşü kapatır, yumuşak dantel desenli)
    canvas.drawRRect(
      coverRect,
      Paint()..color = const Color(0xFFFAF5EE).withValues(alpha: 0.94),
    );
    // Dikey yumuşak perde pileleri ve dantel noktaları
    final foldPaint = Paint()
      ..color = const Color(0xFFD6C7B2).withValues(alpha: 0.55)
      ..strokeWidth = 2.0;
    for (var x = 44.0; x < 358; x += 28.0) {
      final sway = sin(tulle.flutterPhase * 3.0 + x * 0.05) * 4.0;
      canvas.drawLine(Offset(x, 124), Offset(x + sway, 546), foldPaint);
    }
    // Alt dantel oya kenarı
    for (var x = 32.0; x <= 358; x += 18.0) {
      canvas.drawCircle(
        Offset(x, 550),
        7.0,
        Paint()..color = const Color(0xFFFFFBEB),
      );
    }
    canvas.drawRRect(
      coverRect,
      Paint()
        ..color = const Color(0xFFD8B4FE)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );

    final sec = tulle.coverRemaining.clamp(0.0, 4.0).toStringAsFixed(1);
    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 330),
      title: 'RÜZGÂR ÇIKTI, TÜL YÜZÜNE GELDİ!',
      subtitle: '↓ AŞAĞI KAYDIRARAK KALDIR! ($sec sn) ↓',
      theme: ObstacleAlertTheme.altinTulle,
      elapsedTime: vm.elapsedTime,
      width: 320,
      height: 62,
      titleFontSize: 14.5,
      subtitleFontSize: 10.8,
      tiltAmplitude: 0.022,
      pulseAmplitude: 0.036,
    );
    canvas.restore();
  }

  /// ENGEL 3 — TAŞAN ÇAYDANLIK BUHARI (yumuşak, solgun yarı saydam buhar — FLAŞ YOK!)
  void _drawTeapotSteamCloud(Canvas canvas, TeapotSteamEvent steam) {
    final d = steam.density;
    if (d <= 0.01) return;
    final t = steam.driftPhase;

    // Yumuşak, sıcak taş-krem yarı saydam buhar örtüsü (sert beyaz flaş YOK!)
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 690),
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.25, -0.20),
          radius: 0.95,
          colors: [
            const Color(0xFFE7E5E4).withValues(alpha: 0.34 * d),
            const Color(0xFFD6D3D1).withValues(alpha: 0.48 * d),
            const Color(0xFFA8A29E).withValues(alpha: 0.58 * d),
          ],
          stops: const [0.18, 0.58, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, 390, 690)),
    );

    for (var i = 0; i < 12; i++) {
      final col = i % 4;
      final row = i ~/ 4;
      final cx = 52.0 + col * 96.0 + sin(t * 1.4 + i) * 18.0;
      final cy = 165.0 + row * 120.0 + cos(t * 1.1 + i * 0.7) * 15.0;
      final r = 60.0 + (i % 3) * 15.0;
      canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFF5F5F4).withValues(alpha: 0.44 * d),
              const Color(0xFFD6D3D1).withValues(alpha: 0.24 * d),
              const Color(0xFFA8A29E).withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r)),
      );
    }

    if (steam.phase == TeapotSteamPhase.warning) {
      final sec = steam.warningRemaining.clamp(0.0, 2.0).toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 134),
        title: 'ÇAYDANLIK TAŞIYOR!',
        subtitle: 'Semaverden buhar yükseliyor ($sec sn)!',
        theme: ObstacleAlertTheme.altinSteam,
        elapsedTime: vm.elapsedTime,
        width: 286,
        height: 50,
        titleFontSize: 15.5,
        subtitleFontSize: 10.2,
      );
    } else {
      final sec = steam.activeRemaining.clamp(0.0, 5.0).toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 134),
        title: 'BUHAR ODAYI KAPLADI!',
        subtitle: 'Yumuşak çay buharı dağılıyor ($sec sn)',
        theme: ObstacleAlertTheme.altinSteam,
        elapsedTime: vm.elapsedTime,
        width: 292,
        height: 52,
        titleFontSize: 15.8,
        subtitleFontSize: 10.2,
        alpha: d,
      );
    }
  }

  /// ENGEL 4 — TEPSİYLE ÇAY DAĞITAN GELİN (uyarı koridoru + geçiş!)
  void _drawTeaBrideWarningLane(Canvas canvas, TeaServingBrideEvent bride) {
    final laneRect = Rect.fromLTWH(0, bride.laneY - 22, 390, 44);
    canvas.drawRect(
      laneRect,
      Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.14),
    );
    final sec = bride.warningRemaining.clamp(0.0, 2.0).toStringAsFixed(1);
    ObstacleAlertBannerPainter.draw(
      canvas,
      center: Offset(195, bride.laneY - 36),
      title: 'ÇAY DAĞITAN GELİN GELİYOR!',
      subtitle: 'Tepsiyle geçecek ($sec sn) — Sakın simit çarpma (-1 ♥)!',
      theme: ObstacleAlertTheme.altinTeaBride,
      elapsedTime: vm.elapsedTime,
      width: 306,
      height: 52,
      titleFontSize: 14.8,
      subtitleFontSize: 10.0,
    );
  }

  void _drawTeaServingBride(Canvas canvas, TeaServingBrideEvent bride) {
    final pos = bride.position;
    final dir = bride.fromLeft ? 1.0 : -1.0;
    final sway = sin(bride.walkPhase) * 2.2;

    canvas.drawOval(
      Rect.fromCenter(center: pos.translate(0, 22), width: 34, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );

    canvas.save();
    canvas.translate(pos.dx, pos.dy - sway.abs());

    // Şık açık pastel elbise & beyaz önlük
    final dress = Path()
      ..moveTo(-11, -4)
      ..lineTo(11, -4)
      ..lineTo(15, 22)
      ..lineTo(-15, 22)
      ..close();
    canvas.drawPath(dress, Paint()..color = const Color(0xFFFB7185));
    canvas.drawRect(
      const Rect.fromLTWH(-7, 2, 14, 17),
      Paint()..color = const Color(0xFFFFFBEB),
    );

    // Baş ve şık topuz
    const headC = Offset(0, -14);
    canvas.drawCircle(
      headC.translate(0, -2),
      9.5,
      Paint()..color = const Color(0xFF3F2312),
    );
    canvas.drawCircle(headC, 7.8, Paint()..color = const Color(0xFFF6CBAE));
    canvas.drawCircle(
      headC.translate(-2.4, -1),
      1.1,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      headC.translate(2.4, -1),
      1.1,
      Paint()..color = const Color(0xFF1F2937),
    );

    // Öne uzatılmış gümüş çay tepsisi & ince belli çay bardakları!
    final trayX = dir * 16.0;
    canvas.drawLine(
      const Offset(0, 2),
      Offset(trayX, 4),
      Paint()
        ..color = const Color(0xFFFB7185)
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(trayX, 4), width: 26, height: 10),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(trayX, 4), width: 26, height: 10),
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    for (final gx in const [-6.0, 0.0, 6.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(trayX + gx - 2.2, -5, 4.4, 8),
          const Radius.circular(1.5),
        ),
        Paint()..color = const Color(0xFFB91C1C),
      );
    }

    canvas.restore();
  }

  /// BONUS — BABANNENİN ÇEYREK ALTINI (+1 CAN, kırmızı kurdeleli parlayan altın!)
  void _drawQuarterGoldBonus(
    Canvas canvas,
    QuarterGoldBonusEvent gold, {
    required bool isLocked,
  }) {
    final pos = gold.position;
    final pulse = 1.0 + sin(gold.shimmerPhase * 2.0) * 0.08;

    // Kilit / parlama halkası
    canvas.drawCircle(
      pos,
      gold.hitRadius * 0.84,
      Paint()
        ..color = isLocked
            ? const Color(0xFF4ADE80)
            : const Color(0xFFFDE047).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isLocked ? 3.0 : 1.8,
    );

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.scale(pulse, pulse);

    // Kırmızı altın günü kurdelesi (üstte minik fiyonk!)
    canvas.drawOval(
      const Rect.fromLTWH(-10, -21, 9, 6),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawOval(
      const Rect.fromLTWH(1, -21, 9, 6),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawCircle(
      const Offset(0, -18),
      2.6,
      Paint()..color = const Color(0xFF991B1B),
    );

    // Parlayan çeyrek altın sikkesi
    canvas.drawCircle(
      Offset.zero,
      15.5,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFEF9C3), Color(0xFFFACC15), Color(0xFFB45309)],
        ).createShader(const Rect.fromLTWH(-16, -16, 32, 32)),
    );
    canvas.drawCircle(
      Offset.zero,
      15.5,
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawCircle(
      Offset.zero,
      11.5,
      Paint()
        ..color = const Color(0xFFFEF08A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    _drawText(
      canvas,
      '+1 ♥',
      Offset.zero,
      fontSize: 9.0,
      color: const Color(0xFF78350F),
      bold: true,
    );

    canvas.restore();
  }
}
