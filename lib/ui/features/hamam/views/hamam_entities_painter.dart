part of 'hamam_painter.dart';

/// Hamam müşterileri, yüzücüler, Tellak, Hamam Ağası, sabun, peştemal, oyuncu ve simit çizimleri.
extension HamamEntitiesPainter on HamamPainter {
  void _drawKurnaBather(
    Canvas canvas,
    HamamBatherInstance b, {
    required bool isLocked,
  }) {
    final p = b.position;
    final prof = b.profile;
    final bob = sin(b.animPhase) * 1.4;
    final wScale = prof.bodyWidthScale;

    // Mermer oturak gölgesi & hedef halkası
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(p.dx, p.dy + 16),
        width: 34 * wScale,
        height: 12,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    if (b.status == HamamBatherStatus.waiting) {
      canvas.drawCircle(
        p,
        b.hitRadius * 0.78,
        Paint()
          ..color = isLocked
              ? const Color(0xFF22C55E)
              : Colors.white.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 2.8 : 1.3,
      );
    }

    canvas.save();
    canvas.translate(p.dx, p.dy + bob);

    // Üst gövde (yetişkin omuzlar — müstehcenlikten uzak, saygılı çizgi)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: const Offset(0, 1),
          width: 22 * wScale,
          height: 14,
        ),
        const Radius.circular(7),
      ),
      Paint()..color = prof.skinColor,
    );

    // Belden dize kadar tamamen örten geleneksel kareli PEŞTEMAL!
    final pestemalRect = Rect.fromLTWH(-12 * wScale, 4, 24 * wScale, 16);
    canvas.drawRRect(
      RRect.fromRectAndRadius(pestemalRect, const Radius.circular(4)),
      Paint()..color = prof.pestemalPrimary,
    );
    // Peştemal kareli çizgileri
    final stripeP = Paint()
      ..color = prof.pestemalStripe.withValues(alpha: 0.78)
      ..strokeWidth = 1.6;
    canvas.drawLine(
      Offset(pestemalRect.left + 2, pestemalRect.top + 5),
      Offset(pestemalRect.right - 2, pestemalRect.top + 5),
      stripeP,
    );
    canvas.drawLine(
      Offset(pestemalRect.left + 2, pestemalRect.top + 11),
      Offset(pestemalRect.right - 2, pestemalRect.top + 11),
      stripeP,
    );
    canvas.drawLine(
      Offset(0, pestemalRect.top + 1),
      Offset(0, pestemalRect.bottom - 1),
      stripeP,
    );

    // Yetişkin başı, saç, bıyık / sakal
    _drawAdultHead(canvas, prof, const Offset(0, -10));

    // Simit aldıysa elinde simit!
    if (b.status == HamamBatherStatus.served) {
      _drawSimitIcon(canvas, const Offset(0, 4), 6.2, 0.25);
    }

    canvas.restore();

    // Sabır çubuğu (Peştemal kapalıyken mavi yarı-hız rengi)
    if (b.status == HamamBatherStatus.waiting) {
      const barW = 36.0;
      final bx = p.dx - barW / 2;
      final by = p.dy - 28;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx - 1, by - 1, barW + 2, 6.2),
          const Radius.circular(3.5),
        ),
        Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.8),
      );
      final ratio = b.patienceRatio;
      final barColor = vm.isPestemalCovered
          ? const Color(0xFF60A5FA)
          : (ratio < 0.35
                ? const Color(0xFFEF4444)
                : (ratio < 0.62
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFF4ADE80)));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, barW * ratio, 4.2),
          const Radius.circular(2.5),
        ),
        Paint()..color = barColor,
      );
    }

    if (b.speech.isNotEmpty && b.speechTimer > 0) {
      _drawSpeechBubble(
        canvas,
        Offset(p.dx, p.dy - 36),
        b.speech,
        b.speechTimer,
      );
    }
  }

  void _drawSwimmer(
    Canvas canvas,
    HamamBatherInstance b, {
    required bool isLocked,
  }) {
    final p = b.position;
    final stroke = sin(b.animPhase) * 6.0;

    // Su halkası & hedef işareti (yalnızca baş, omuz ve yüzme kolları görünür!)
    canvas.drawOval(
      Rect.fromCenter(center: Offset(p.dx, p.dy + 4), width: 38, height: 16),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    if (b.status == HamamBatherStatus.waiting) {
      canvas.drawCircle(
        p,
        24,
        Paint()
          ..color = isLocked ? const Color(0xFF22C55E) : const Color(0xFFFEF08A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 2.8 : 1.6,
      );
    }

    canvas.save();
    canvas.translate(p.dx, p.dy);
    // Yüzme kolları (su yüzeyinde ileri-geri)
    final armPaint = Paint()
      ..color = b.profile.skinColor
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(-10, 0), Offset(-16, -5 + stroke), armPaint);
    canvas.drawLine(Offset(10, 0), Offset(16, -5 - stroke), armPaint);

    // Su yüzeyinden görünen omuzlar
    canvas.drawArc(
      const Rect.fromLTWH(-12, -4, 24, 14),
      pi,
      pi,
      true,
      Paint()..color = b.profile.skinColor,
    );
    // Su yüzeyi örtüsü (yalnızca baş & omuzlar üstte!)
    canvas.drawArc(
      const Rect.fromLTWH(-15, 0, 30, 10),
      0,
      pi,
      true,
      Paint()..color = const Color(0xFF06B6D4).withValues(alpha: 0.78),
    );
    // Baş
    _drawAdultHead(canvas, b.profile, const Offset(0, -8));

    if (b.status == HamamBatherStatus.served) {
      _drawSimitIcon(canvas, const Offset(11, -12), 5.6, 0.2);
    }
    canvas.restore();

    if (b.status == HamamBatherStatus.waiting) {
      _drawText(
        canvas,
        'YÜZÜCÜ +${HamamViewModel.swimmerBasePoints}',
        Offset(p.dx, p.dy - 24),
        fontSize: 7.8,
        color: const Color(0xFFFEF08A),
        bold: true,
        outlineColor: const Color(0xFF0E7490),
      );
    }
    if (b.speech.isNotEmpty && b.speechTimer > 0) {
      _drawSpeechBubble(
        canvas,
        Offset(p.dx, p.dy - 34),
        b.speech,
        b.speechTimer,
      );
    }
  }

  void _drawAdultHead(Canvas canvas, HamamAdultProfile prof, Offset c) {
    canvas.drawCircle(c, 8.2, Paint()..color = prof.skinColor);
    // Saç (genç / orta yaş / kır saçlı / seyrek)
    if (prof.isBalding) {
      canvas.drawArc(
        Rect.fromCenter(center: c.translate(-6.5, -1), width: 4, height: 7),
        pi / 2,
        pi,
        true,
        Paint()..color = prof.hairColor,
      );
      canvas.drawArc(
        Rect.fromCenter(center: c.translate(6.5, -1), width: 4, height: 7),
        -pi / 2,
        pi,
        true,
        Paint()..color = prof.hairColor,
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(center: c.translate(0, -2), width: 16.5, height: 12),
        pi,
        pi,
        true,
        Paint()..color = prof.hairColor,
      );
    }
    // Gözler
    canvas.drawCircle(
      c.translate(-2.6, -1.2),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      c.translate(2.6, -1.2),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    // Bıyık / sakal (yetişkin erkek çeşitliliği)
    switch (prof.facialHair) {
      case HamamFacialHair.none:
        canvas.drawArc(
          Rect.fromCenter(center: c.translate(0, 2.5), width: 5.5, height: 3.5),
          0.1,
          pi - 0.2,
          false,
          Paint()
            ..color = const Color(0xFF9F1239)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
      case HamamFacialHair.trimmedMustache:
        canvas.drawLine(
          c.translate(-3.8, 2.4),
          c.translate(3.8, 2.4),
          Paint()
            ..color = prof.hairColor
            ..strokeWidth = 1.8
            ..strokeCap = StrokeCap.round,
        );
      case HamamFacialHair.walrusMustache:
        canvas.drawArc(
          Rect.fromCenter(center: c.translate(0, 3.2), width: 10, height: 4.6),
          pi,
          pi,
          false,
          Paint()
            ..color = prof.hairColor
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
      case HamamFacialHair.fullBeard:
        canvas.drawArc(
          Rect.fromCenter(center: c.translate(0, 1.5), width: 14.5, height: 12),
          0.15,
          pi - 0.3,
          true,
          Paint()..color = prof.hairColor,
        );
    }
  }

  void _drawTellakWarningLane(Canvas canvas, TellakEvent t) {
    final pulse = 0.2 + 0.14 * sin(vm.elapsedTime * 16);
    canvas.drawRect(
      Rect.fromLTWH(0, t.laneY - 28, SharedThrowMechanics.worldWidth, 56),
      Paint()..color = const Color(0xFF9333EA).withValues(alpha: pulse),
    );
    final sec = t.warningRemaining.clamp(0.0, 1.5).toStringAsFixed(1);
    ObstacleAlertBannerPainter.draw(
      canvas,
      center: Offset(195, t.laneY),
      title: 'DESTUUUUUUR!',
      subtitle: 'Tellak geliyor ($sec sn) — Yolu aç!',
      theme: ObstacleAlertTheme.tellak,
      elapsedTime: vm.elapsedTime,
      width: 284,
      height: 52,
      titleFontSize: 17.5,
      subtitleFontSize: 10.6,
    );
  }

  void _drawTellak(Canvas canvas, TellakEvent t) {
    final p = t.position;
    final step = sin(t.walkPhase) * 4.0;

    // Tehlike halkası
    canvas.drawCircle(
      p,
      t.hitRadius,
      Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.2),
    );
    canvas.drawCircle(
      p,
      t.hitRadius,
      Paint()
        ..color = const Color(0xFFEF4444)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    canvas.save();
    canvas.translate(p.dx, p.dy);
    // Ahşap nalınlar
    canvas.drawRect(
      Rect.fromLTWH(-10 + step * 0.4, 18, 8, 5),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawRect(
      Rect.fromLTWH(2 - step * 0.4, 18, 8, 5),
      Paint()..color = const Color(0xFF78350F),
    );
    // Güçlü omuzlar + belden dize kırmızı-beyaz tellak peştemali
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -4, 28, 12),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFEAB68F),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-13, 4, 26, 16),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawLine(
      const Offset(-12, 10),
      const Offset(12, 10),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 2.0,
    );
    // Elinde kese kesesi!
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(13, -4, 9, 11),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFFDE68A),
    );
    // Pala bıyıklı tellak başı
    canvas.drawCircle(
      const Offset(0, -13),
      8.6,
      Paint()..color = const Color(0xFFEAB68F),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-6, -12, 12, 5),
      pi,
      pi,
      false,
      Paint()
        ..color = const Color(0xFF1F2937)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.restore();

    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 134),
      title: 'TELLAK GEÇİYOR!',
      subtitle: 'Tellak\'a simit atma — Geçmesini bekle!',
      theme: ObstacleAlertTheme.tellak,
      elapsedTime: vm.elapsedTime,
      width: 278,
      height: 48,
      titleFontSize: 16.0,
      subtitleFontSize: 10.2,
    );
  }

  void _drawHamamAgasi(
    Canvas canvas,
    HamamAgasiEvent aga, {
    required bool isLocked,
  }) {
    final p = aga.position;
    final t = vm.elapsedTime;
    final bob = sin(aga.animPhase) * 2.5;

    if (!aga.fed) {
      final pulse = 1.0 + 0.1 * sin(t * 11);
      canvas.drawCircle(
        p,
        26 * pulse,
        Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.24),
      );
      canvas.drawCircle(
        p,
        26 * pulse,
        Paint()
          ..color = isLocked ? const Color(0xFF22C55E) : const Color(0xFFF472B6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 3.2 : 2.2,
      );
    }

    canvas.save();
    canvas.translate(p.dx, p.dy + bob);
    // Hamam Ağası: sırma işlemeli bordo yelek + beyaz gömlek + bel kuşağı
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-15, -4, 30, 24),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF881337),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-4, -3, 8, 22),
      Paint()..color = const Color(0xFFFFFBEB),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-15, 11, 30, 5),
      Paint()..color = const Color(0xFFF59E0B),
    );
    // Güler yüzlü ak sakallı baş & işlemeli sarık/havlu
    canvas.drawCircle(
      const Offset(0, -13),
      9.0,
      Paint()..color = const Color(0xFFF5C9A8),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, -24, 20, 9),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFEF3C7),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-7, -12, 14, 10),
      0.1,
      pi - 0.2,
      true,
      Paint()..color = const Color(0xFFF3F4F6),
    );
    canvas.restore();

    if (!aga.fed) {
      final pill = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(p.dx, p.dy - 38), width: 88, height: 18),
        const Radius.circular(9),
      );
      canvas.drawRRect(pill, Paint()..color = const Color(0xFF831843));
      canvas.drawRRect(
        pill,
        Paint()
          ..color = const Color(0xFFF9A8D4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      _drawText(
        canvas,
        '♥ HAMAM AĞASI',
        Offset(p.dx, p.dy - 38),
        fontSize: 8.4,
        color: const Color(0xFFFDF2F8),
        bold: true,
      );
    } else if (aga.speechTimer > 0) {
      _drawSpeechBubble(
        canvas,
        Offset(p.dx, p.dy - 38),
        'Bereket versin evlat!',
        aga.speechTimer,
      );
    }
  }

  void _drawSoap(Canvas canvas, SoapSlipEvent soap) {
    final player = SharedThrowMechanics.playerPos;
    final soapPos = Offset(player.dx + 22, player.dy + 6);
    if (soap.phase == SoapSlipPhase.warning) {
      final pulse = 1.0 + 0.16 * sin(vm.elapsedTime * 16);
      canvas.drawCircle(
        soapPos,
        22 * pulse,
        Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.42),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: soapPos, width: 24, height: 14),
          const Radius.circular(7),
        ),
        Paint()..color = const Color(0xFFFBCFE8),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: soapPos, width: 24, height: 14),
          const Radius.circular(7),
        ),
        Paint()
          ..color = const Color(0xFFDB2777)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      // Dikkat çekici sabun uyarı pankartı (koyu fuşya pembe + köpükler)
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: Offset(195, player.dy - 86),
        title: 'DİKKAT! YERDE SABUN!',
        subtitle: 'Ayağına dikkat et — Kayabilirsin!',
        theme: ObstacleAlertTheme.soapWarning,
        elapsedTime: vm.elapsedTime,
        width: 282,
        height: 50,
        titleFontSize: 16.2,
        subtitleFontSize: 10.4,
      );
    } else {
      // Kayarken simitçinin etrafında dönen köpükler!
      for (var i = 0; i < 6; i++) {
        final a = vm.elapsedTime * 7.5 + i * pi / 3;
        canvas.drawCircle(
          Offset(player.dx + cos(a) * 32, player.dy - 10 + sin(a) * 16),
          5.0,
          Paint()..color = Colors.white.withValues(alpha: 0.85),
        );
      }

      // Ekranda büyük, sallanan ve son derece dikkat çekici SABUNA BASTIN pankartı!
      final sec = soap.slipRemaining.clamp(0.0, 3.0).toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 534),
        title: 'SABUNA BASTIN!',
        subtitle: 'KAYIYORSUN! ($sec sn) — Nişan sallanıyor',
        theme: ObstacleAlertTheme.soapSlip,
        elapsedTime: soap.wobblePhase,
        width: 292,
        height: 58,
        titleFontSize: 20.0,
        subtitleFontSize: 11.4,
        tiltAmplitude: 0.045,
        pulseAmplitude: 0.045,
      );
    }
  }

  void _drawPoolFloatingSimit(Canvas canvas, PoolFloatingSimit ps) {
    final alpha = (ps.life / ps.maxLife).clamp(0.0, 1.0);
    final bob = sin(vm.elapsedTime * 5.0 + ps.position.dx) * 2.0;
    canvas.drawCircle(
      ps.position,
      14 + (1 - alpha) * 10,
      Paint()
        ..color = Colors.white.withValues(alpha: alpha * 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    _drawSimitIcon(
      canvas,
      Offset(ps.position.dx, ps.position.dy + bob),
      8.0,
      vm.elapsedTime * 0.8,
    );
  }

  void _drawAimAndPlayer(Canvas canvas, HamamBatherInstance? lockedBather) {
    final player = SharedThrowMechanics.playerPos;

    if (vm.isCharging &&
        vm.phase == GamePhase.playing &&
        !vm.isPestemalCovered) {
      AimGuidePainter.draw(
        canvas,
        playerPos: player,
        landingPoint: vm.predictedLandingPoint,
        aimAngle: vm.effectiveAimAngle,
        chargeValue: vm.effectiveChargeValue,
        aimAssist: vm.aimAssist,
        isLocked: lockedBather != null || vm.isLockedOnAgasi,
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: vm.isSlipping,
      );
    }

    // Elinde simit tepsisi tutan 2D Simitçi Çocuk (sabun kaymasında sallanır!)
    final slipTilt = vm.isSlipping ? sin(vm.elapsedTime * 16) * 0.16 : 0.0;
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
      tiltRadians: slipTilt,
    );

    // Alt 6 simitlik tepsi stoğu göstergesi (güç çubuğuyla çakışmaz)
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

  void _drawPestemalObstacle(Canvas canvas, FlyingPestemalEvent p) {
    if (p.phase == PestemalPhase.warning) {
      final sec = p.warningRemaining.clamp(0.0, 1.5).toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 224),
        title: 'PEŞTEMAL UÇUYOR!',
        subtitle: 'Hazır ol ($sec sn) — Gelince aşağı kaydır!',
        theme: ObstacleAlertTheme.pestemal,
        elapsedTime: vm.elapsedTime,
        width: 288,
        height: 54,
        titleFontSize: 17.2,
        subtitleFontSize: 10.6,
      );
      return;
    }

    // Ekranda YALNIZCA uçan yedek kareli hamam peştemali görünür (kimse açıkta kalmaz!)
    final dy = p.swipeOffsetY;
    final clothRect = Rect.fromLTWH(16, 118 + dy, 358, 468);
    canvas.save();
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        clothRect.shift(const Offset(0, 6)),
        const Radius.circular(18),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.38),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(clothRect, const Radius.circular(18)),
      Paint()..color = const Color(0xFFB91C1C),
    );
    // Klasik kareli peştemal dokuma deseni
    final checkPaint = Paint()
      ..color = const Color(0xFFFEF3C7).withValues(alpha: 0.42)
      ..strokeWidth = 10.0;
    for (var x = clothRect.left + 26; x < clothRect.right - 16; x += 44) {
      canvas.drawLine(
        Offset(x, clothRect.top + 8),
        Offset(x, clothRect.bottom - 8),
        checkPaint,
      );
    }
    for (var y = clothRect.top + 28; y < clothRect.bottom - 16; y += 44) {
      canvas.drawLine(
        Offset(clothRect.left + 8, y),
        Offset(clothRect.right - 8, y),
        checkPaint,
      );
    }
    // Üst ve alt pamuk püskülleri
    final tasselPaint = Paint()
      ..color = const Color(0xFFFEF3C7)
      ..strokeWidth = 2.2;
    for (var x = clothRect.left + 12; x <= clothRect.right - 12; x += 10) {
      canvas.drawLine(
        Offset(x, clothRect.bottom),
        Offset(x, clothRect.bottom + 14),
        tasselPaint,
      );
    }

    // Okunaklı esprili yazı + aşağı kaydır göstergesi
    final msgBox = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(195, 316 + dy), width: 312, height: 112),
      const Radius.circular(16),
    );
    canvas.drawRRect(msgBox, Paint()..color = const Color(0xE61C120B));
    canvas.drawRRect(
      msgBox,
      Paint()
        ..color = const Color(0xFFFEF08A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    _drawText(
      canvas,
      'Birisi peştemali düşürdü,\nsuratında patladı!',
      Offset(195, 294 + dy),
      fontSize: 13.5,
      color: const Color(0xFFFEF3C7),
      bold: true,
      maxWidth: 290,
    );
    final bounce = sin(vm.elapsedTime * 10) * 4.0;
    _drawText(
      canvas,
      '↓ AŞAĞI KAYDIR! (${p.coverRemaining.toStringAsFixed(1)}s) ↓',
      Offset(195, 344 + dy + bounce),
      fontSize: 11.5,
      color: const Color(0xFF4ADE80),
      bold: true,
    );
    canvas.restore();
  }

  void _drawFlyingSimit(Canvas canvas, HamamFlyingSimit simit) {
    final g = simit.groundPosition;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(g.dx, g.dy + 6), width: 18, height: 7),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );
    _drawSimitIcon(
      canvas,
      simit.visualPosition,
      10.5 * simit.scale,
      simit.rotation,
    );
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
        ..strokeWidth = radius * 0.56,
    );
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    for (var i = 0; i < 6; i++) {
      final a = i * pi / 3;
      canvas.drawCircle(
        Offset(cos(a) * radius, sin(a) * radius),
        1.1,
        Paint()..color = const Color(0xFFFEF3C7),
      );
    }
    canvas.restore();
  }
}
