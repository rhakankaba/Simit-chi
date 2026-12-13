part of 'vapur_painter.dart';

/// Martılar, isimli dost martı, olta, rakip çift, güverte karakterleri, nişan ve uçan simitler.
extension _VapurEntitiesPainter on VapurPainter {
  void _drawSeagull(
    Canvas canvas,
    SeagullInstance g, {
    required bool isLocked,
  }) {
    final shadow = g.targetShadowCenter;
    final sc = g.archetype.scale;

    // 1. Martının altındaki net hedef gölgesi (oyuncunun nişan referansı!)
    if (g.status == SeagullStatus.flying) {
      canvas.drawOval(
        Rect.fromCenter(center: shadow, width: 42 * sc, height: 15 * sc),
        Paint()..color = const Color(0xFF082F49).withValues(alpha: 0.36),
      );
      canvas.drawOval(
        Rect.fromCenter(center: shadow, width: 44 * sc, height: 17 * sc),
        Paint()
          ..color = isLocked
              ? const Color(0xFF4ADE80)
              : (g.targetedByRod
                    ? const Color(0xFFEF4444)
                    : (g.targetedByCouple
                          ? const Color(0xFFFB7185)
                          : Colors.white.withValues(alpha: 0.42)))
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 2.6 : 1.4,
      );
      // Altın simit aktifken genişletilmiş isabet alanını gösteren parıltılı altın halka
      if (vm.isGoldenBuffActive) {
        canvas.drawOval(
          Rect.fromCenter(center: shadow, width: 62 * sc, height: 24 * sc),
          Paint()
            ..color = const Color(0xFFFACC15).withValues(alpha: 0.58)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
      }
    }

    // 2. Martı gövdesi & kanat çırpışı
    final flap = sin(g.wingPhase) * 11.0 * sc;
    final facingRight = g.velocity.dx >= 0;

    // Hırsız martı simidi kapmak için bir anda hızlanınca arkasında hız çizgileri görünsün!
    if (g.status == SeagullStatus.flying && g.isDashingToSteal) {
      final trailDir = facingRight ? -1.0 : 1.0;
      final streakPaint = Paint()
        ..color = const Color(0xFFFCA5A5).withValues(alpha: 0.85)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      for (final dy in const [-7.0, 0.0, 7.0]) {
        canvas.drawLine(
          Offset(g.position.dx + trailDir * 16, g.position.dy + dy),
          Offset(g.position.dx + trailDir * 38, g.position.dy + dy),
          streakPaint,
        );
      }
    }

    canvas.save();
    canvas.translate(g.position.dx, g.position.dy);
    if (!facingRight) {
      canvas.scale(-1, 1);
    }
    if (g.isDashingToSteal) {
      canvas.rotate(0.16);
    }
    canvas.scale(sc);

    // Arka kanat
    final backWing = Path()
      ..moveTo(-4, -2)
      ..quadraticBezierTo(-16, -16 - flap * 0.8, -28, -4 - flap)
      ..quadraticBezierTo(-14, 2, -2, 3)
      ..close();
    canvas.drawPath(backWing, Paint()..color = g.archetype.wingTint);

    // Beyaz gövde
    canvas.drawOval(
      const Rect.fromLTWH(-14, -7, 28, 15),
      Paint()..color = const Color(0xFFF8FAFC),
    );

    // Ön kanat (parlak beyaz-gri uçlu)
    final frontWing = Path()
      ..moveTo(-2, -1)
      ..quadraticBezierTo(-12, -14 + flap * 0.7, -26, 2 + flap)
      ..quadraticBezierTo(-10, 6, 4, 3)
      ..close();
    canvas.drawPath(frontWing, Paint()..color = const Color(0xFFE2E8F0));
    canvas.drawPath(
      frontWing,
      Paint()
        ..color = g.archetype.wingTint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Kafa, göz ve gaga
    canvas.drawCircle(
      const Offset(13, -5),
      7.2,
      Paint()..color = const Color(0xFFFFFFFF),
    );

    // Hırsız martıda belirgin koyu göz maskesi!
    if (g.archetype.canStealSimit) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(9, -8.5, 9, 4.5),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF1E293B),
      );
    }
    // Reis martıda minik altın taç!
    if (g.archetype.simitsRequired >= 2) {
      final crown = Path()
        ..moveTo(9, -11)
        ..lineTo(10.5, -16)
        ..lineTo(13, -12.5)
        ..lineTo(15.5, -16)
        ..lineTo(17, -11)
        ..close();
      canvas.drawPath(crown, Paint()..color = const Color(0xFFFACC15));
    }

    canvas.drawCircle(
      const Offset(15.5, -6.2),
      1.5,
      Paint()..color = const Color(0xFF0F172A),
    );

    // Gaga
    final beak = Path()
      ..moveTo(19, -6)
      ..lineTo(27, -3.5)
      ..lineTo(19, -2)
      ..close();
    canvas.drawPath(beak, Paint()..color = g.archetype.beakColor);

    canvas.restore();

    // 3. Sabır Çubuğu & Özel İşaretler (ekrana düz okunaklı!)
    if (g.status == SeagullStatus.flying) {
      final barW = 42.0 * sc;
      final bx = g.position.dx - barW / 2;
      final by = g.position.dy - 26 * sc;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx - 1, by - 1, barW + 2, 6.5),
          const Radius.circular(3.5),
        ),
        Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.78),
      );
      final ratio = g.patienceRatio;
      final barColor = ratio < 0.35
          ? const Color(0xFFEF4444)
          : (ratio < 0.62 ? const Color(0xFFFBBF24) : const Color(0xFF4ADE80));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, barW * ratio, 4.5),
          const Radius.circular(2.5),
        ),
        Paint()..color = barColor,
      );

      // Reis 2-simit göstergesi
      if (g.archetype.simitsRequired >= 2) {
        _drawText(
          canvas,
          'REİS ${g.simitsReceived}/${g.archetype.simitsRequired}',
          Offset(g.position.dx, by - 8),
          fontSize: 8.5,
          color: const Color(0xFFFEF08A),
          bold: true,
          outlineColor: Colors.black87,
        );
      } else if (g.archetype.canStealSimit) {
        _drawText(
          canvas,
          g.isDashingToSteal ? 'HIRSIZ!' : 'HIRSIZ',
          Offset(g.position.dx, by - 8),
          fontSize: g.isDashingToSteal ? 9.2 : 8.2,
          color: g.isDashingToSteal
              ? const Color(0xFFF87171)
              : const Color(0xFFFCA5A5),
          bold: true,
          outlineColor: Colors.black87,
        );
      }

      // Rakip Çift hedefi: Kalp işareti!
      if (g.targetedByCouple) {
        final pulse = 1.0 + sin(vm.elapsedTime * 11) * 0.14;
        canvas.save();
        canvas.translate(g.position.dx, by - 17);
        canvas.scale(pulse);
        _drawHeart(canvas, Offset.zero, 9.5, const Color(0xFFF43F5E));
        canvas.restore();
      }

      // Olta hedefi: 1,5 sn uyarı işareti!
      if (g.targetedByRod && vm.activeRod != null) {
        final sec = vm.activeRod!.warningRemaining
            .clamp(0.0, 1.5)
            .toStringAsFixed(1);
        final pulse = 0.6 + 0.4 * sin(vm.elapsedTime * 16);
        final warnRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(g.position.dx, by - 18),
            width: 68,
            height: 17,
          ),
          const Radius.circular(8),
        );
        canvas.drawRRect(
          warnRect,
          Paint()..color = const Color(0xFF7F1D1D).withValues(alpha: 0.92),
        );
        canvas.drawRRect(
          warnRect,
          Paint()
            ..color = const Color(0xFFFBBF24).withValues(alpha: pulse)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        _drawText(
          canvas,
          'OLTA! ${sec}s',
          Offset(g.position.dx, by - 18),
          fontSize: 8.6,
          color: const Color(0xFFFEF08A),
          bold: true,
        );
      }
    }
  }

  void _drawHeart(Canvas canvas, Offset c, double r, Color color) {
    final path = Path()
      ..moveTo(c.dx, c.dy + r * 0.7)
      ..cubicTo(
        c.dx - r * 1.3,
        c.dy - r * 0.1,
        c.dx - r * 0.8,
        c.dy - r * 1.1,
        c.dx,
        c.dy - r * 0.35,
      )
      ..cubicTo(
        c.dx + r * 0.8,
        c.dy - r * 1.1,
        c.dx + r * 1.3,
        c.dy - r * 0.1,
        c.dx,
        c.dy + r * 0.7,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  void _drawRivalCouple(Canvas canvas) {
    final c = vm.rivalCouple;
    final pos = c.position;
    final windup = c.phase == RivalCouplePhase.preparing
        ? c.windupProgress
        : 0.0;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    // Gölge
    canvas.drawOval(
      const Rect.fromLTWH(-32, 4, 64, 16),
      Paint()..color = Colors.black.withValues(alpha: 0.32),
    );

    // Partner 1 (sol — sıcak pembe/mercan hırka)
    canvas.drawOval(
      const Rect.fromLTWH(-26, -7, 26, 22),
      Paint()..color = const Color(0xFFE11D48),
    );
    canvas.drawCircle(
      const Offset(-13, -15),
      9.2,
      Paint()..color = const Color(0xFFF3C6A5),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-22.5, -25, 19, 14),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF451A03),
    );

    // Partner 2 (sağ — açık mavi ceket; hazırlanırken kolunu geriye çeker!)
    final leanY = -windup * 5.0;
    canvas.drawOval(
      Rect.fromLTWH(0, -8 + leanY, 28, 24),
      Paint()..color = const Color(0xFF2563EB),
    );
    canvas.drawCircle(
      Offset(14, -17 + leanY),
      9.6,
      Paint()..color = const Color(0xFFECC19C),
    );
    canvas.drawArc(
      Rect.fromLTWH(4.5, -27 + leanY, 19, 12),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF1F2937),
    );

    // Hazırlanma hareketi: elinde simit + dolan dairesel uyarı halkası!
    if (c.phase == RivalCouplePhase.preparing) {
      final handPos = Offset(-4, -22 - windup * 10);
      _drawSimitIcon(canvas, handPos, 7.2, windup * 2);
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, -14), radius: 28),
        -pi / 2,
        pi * 2 * windup,
        false,
        Paint()
          ..color = const Color(0xFFF43F5E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
    }

    // Konuşma baloncuğu
    if (c.speech.isNotEmpty && c.speechTimer > 0) {
      final alpha = (c.speechTimer * 2.2).clamp(0.0, 1.0);
      final rect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-74, -58, 126, 22),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = const Color(0xFFFFE4E6).withValues(alpha: alpha),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = const Color(0xFFE11D48).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      _drawText(
        canvas,
        c.speech,
        const Offset(-11, -47),
        fontSize: 9.0,
        color: const Color(0xFF881337).withValues(alpha: alpha),
        bold: true,
      );
    }

    canvas.restore();
  }

  void _drawFishingRod(Canvas canvas) {
    final rod = vm.activeRod;
    if (rod == null) return;
    final target = vm.seagulls
        .where((g) => g.id == rod.targetSeagullId)
        .firstOrNull;
    if (target == null) return;

    const w = SharedThrowMechanics.worldWidth;
    final startX = rod.fromRight ? w + 10.0 : -10.0;
    final tipX = rod.fromRight ? w - 62.0 : 62.0;
    final startY = target.position.dy + 54;
    final tipY = target.position.dy - 46;

    // Çizgi film tarzı kavisli olta kamışı
    final rodPath = Path()
      ..moveTo(startX, startY)
      ..quadraticBezierTo((startX + tipX) / 2, tipY - 12, tipX, tipY);
    canvas.drawPath(
      rodPath,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round,
    );

    // İnce misina ipi martıya doğru (uyarıda kesikli, çekişte düz)
    final lineEnd = rod.phase == FishingRodPhase.warning
        ? Offset(target.position.dx, target.position.dy - 22)
        : target.position;
    canvas.drawLine(
      Offset(tipX, tipY),
      lineEnd,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.78)
        ..strokeWidth = 1.4,
    );

    // Kırmızı-beyaz çizgi film şamandırası (kansız, eğlenceli görünüm!)
    final bobber = Offset.lerp(Offset(tipX, tipY), lineEnd, 0.72)!;
    canvas.drawCircle(bobber, 5.5, Paint()..color = const Color(0xFFEF4444));
    canvas.drawArc(
      Rect.fromCircle(center: bobber, radius: 5.5),
      0,
      pi,
      true,
      Paint()..color = Colors.white,
    );
  }

  void _drawPassengerBubble(Canvas canvas) {
    if (vm.passengerSpeech.isEmpty || vm.passengerSpeechTimer <= 0) return;
    final alpha = (vm.passengerSpeechTimer * 2.2).clamp(0.0, 1.0);
    final tp = VapurPainter._cachedTextPainter(
      text: vm.passengerSpeech,
      fontSize: 9.4,
      color: const Color(0xFF78350F).withValues(alpha: alpha),
      bold: true,
    );
    final bubbleW = (tp.width + 18.0).clamp(116.0, 248.0);
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(12, 539, bubbleW, 24),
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
    tp.paint(
      canvas,
      Offset(12 + (bubbleW - tp.width) / 2, 539 + (24 - tp.height) / 2),
    );
  }

  void _drawAimAndPlayer(Canvas canvas, SeagullInstance? locked) {
    final player = SharedThrowMechanics.playerPos;

    // 1. Nişan yayı, hedef halkası & kompakt güç çubuğu (tüm bölümlerle aynı stil!)
    if (vm.isCharging && vm.phase == GamePhase.playing) {
      AimGuidePainter.draw(
        canvas,
        playerPos: player,
        landingPoint: vm.predictedLandingPoint,
        aimAngle: vm.effectiveAimAngle,
        chargeValue: vm.effectiveChargeValue,
        aimAssist: vm.aimAssist,
        isLocked: locked != null,
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: vm.isWakeShaking,
        rawAimPoint: vm.currentWindX.abs() > 2.0 ? vm.rawAimPoint : null,
      );
    }

    // 2. Simitçi Oyuncu (alt ortada — elinde simit tepsisi tutan 2D karakter!)
    Simitci2DPainter.draw(
      canvas,
      position: player,
      pose: vm.simitciPose,
      aimAngle: vm.effectiveAimAngle,
      chargeValue: vm.effectiveChargeValue,
      traySimits: vm.traySimits,
      elapsedTime: vm.elapsedTime,
      outfit: vm.cosmetics.outfit,
      tray: vm.cosmetics.tray,
      isGoldenNext: vm.nextSimitGolden,
    );

    canvas.save();
    canvas.translate(player.dx, player.dy);

    // Oyuncu konuşma baloncuğu ("Taze simiiit!", "Burda romantizme yer yok!")
    if (vm.playerSpeech.isNotEmpty && vm.playerSpeechTimer > 0) {
      final alpha = (vm.playerSpeechTimer * 2.2).clamp(0.0, 1.0);
      final rect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-86, -92, 172, 23),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = const Color(0xFF0F172A).withValues(alpha: alpha * 0.92),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = const Color(0xFFFACC15).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _drawText(
        canvas,
        vm.playerSpeech,
        const Offset(0, -80.5),
        fontSize: 9.6,
        color: const Color(0xFFFEF08A).withValues(alpha: alpha),
        bold: true,
      );
    }

    canvas.restore();

    // 3. Kalan Simit & Dolum Göstergesi (Sol Alt)
    _drawTrayStockIndicator(canvas);
  }

  void _drawTrayStockIndicator(Canvas canvas) {
    const bx = 12.0;
    const by = SharedThrowMechanics.worldHeight - 66.0;
    const bw = 102.0;
    const bh = 34.0;
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(bx, by, bw, bh),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      box,
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.86),
    );
    canvas.drawRRect(
      box,
      Paint()
        ..color = vm.traySimits == 0
            ? const Color(0xFFEF4444)
            : const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    _drawSimitIcon(
      canvas,
      const Offset(bx + 16, by + 14),
      7.5,
      0.2,
      isGolden: vm.nextSimitGolden,
    );
    _drawText(
      canvas,
      vm.nextSimitGolden
          ? 'ALTIN: ${vm.traySimits}/${SharedThrowMechanics.maxTraySimits}'
          : 'TEPSİ: ${vm.traySimits}/${SharedThrowMechanics.maxTraySimits}',
      const Offset(bx + 61, by + 12.5),
      fontSize: 9.5,
      color: vm.nextSimitGolden
          ? const Color(0xFFFDE047)
          : (vm.traySimits == 0
                ? const Color(0xFFFCA5A5)
                : const Color(0xFFFDE68A)),
      bold: true,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(bx + 10, by + 24, bw - 20, 4.5),
        const Radius.circular(2),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          bx + 10,
          by + 24,
          (bw - 20) * vm.simitRefillProgress,
          4.5,
        ),
        const Radius.circular(2),
      ),
      Paint()
        ..color = vm.traySimits >= SharedThrowMechanics.maxTraySimits
            ? const Color(0xFF4ADE80)
            : const Color(0xFFFBBF24),
    );
  }

  void _drawFlyingSimits(Canvas canvas) {
    for (final s in vm.simits) {
      final gp = s.groundPosition;
      final z = s.currentZ;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(gp.dx, gp.dy + 6),
          width: (24 - z * 0.05).clamp(10.0, 24.0),
          height: (11 - z * 0.025).clamp(5.0, 11.0),
        ),
        Paint()..color = const Color(0xFF082F49).withValues(alpha: 0.30),
      );
      final scale = 1.0 + z * 0.006;
      _drawSimitIcon(
        canvas,
        Offset(gp.dx, gp.dy - z * 0.58),
        12.0 * scale,
        s.rotation,
        fromCouple: s.fromRivalCouple,
        isGolden: s.isGolden,
      );
    }
  }

  void _drawSimitIcon(
    Canvas canvas,
    Offset center,
    double radius,
    double rot, {
    bool fromCouple = false,
    bool isGolden = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rot);
    if (isGolden) {
      canvas.drawCircle(
        Offset.zero,
        radius * 1.45,
        Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.38),
      );
    }
    if (fromCouple) {
      canvas.drawCircle(
        Offset.zero,
        radius * 1.25,
        Paint()..color = const Color(0xFFF43F5E).withValues(alpha: 0.32),
      );
    }
    canvas.drawCircle(
      Offset.zero,
      radius * 0.72,
      Paint()
        ..color = isGolden ? const Color(0xFFEAB308) : const Color(0xFFC87526)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.54,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius * 0.74),
      -0.8,
      3.1,
      false,
      Paint()
        ..color = isGolden ? const Color(0xFFFEF08A) : const Color(0xFFE8A247)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.22,
    );
    final seedPaint = Paint()..color = const Color(0xFFFEF3C7);
    for (var i = 0; i < 10; i++) {
      final a = (i / 10) * pi * 2;
      canvas.drawCircle(
        Offset(cos(a) * radius * 0.72, sin(a) * radius * 0.72),
        max(1.0, radius * 0.11),
        seedPaint,
      );
    }
    canvas.restore();
  }

  /// Aşama 2: "Tost, ayran, çay!" diye atış yolundan geçen vapur çaycısı.
  void _drawDeckCayci(Canvas canvas) {
    final cayci = vm.activeDeckCayci;
    if (cayci == null) return;
    final pos = cayci.positionForWidth(SharedThrowMechanics.worldWidth);
    final bob = sin(vm.elapsedTime * 10.0) * 2.5;
    final facing = cayci.fromRight ? -1.0 : 1.0;

    canvas.save();
    canvas.translate(pos.dx, pos.dy + bob);

    // Gölge
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 18), width: 32, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
    // Beyaz önlüklü çaycı gövdesi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -4, 24, 22),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFFF8FAFC),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-10, 4, 20, 12),
      Paint()..color = const Color(0xFF991B1B),
    );
    // Kafa & kasket
    canvas.drawCircle(
      const Offset(0, -12),
      8.5,
      Paint()..color = const Color(0xFFECC19C),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-9, -22, 18, 13),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF1E3A5F),
    );
    // Elinde askılı çay/tost tepsisi
    canvas.drawOval(
      Rect.fromCenter(center: Offset(15 * facing, 2), width: 22, height: 8),
      Paint()..color = const Color(0xFFD1D5DB),
    );
    canvas.drawRect(
      Rect.fromLTWH(15 * facing - 6, -6, 5, 7),
      Paint()..color = const Color(0xFFB45309),
    );
    canvas.drawRect(
      Rect.fromLTWH(15 * facing + 1, -5, 6, 6),
      Paint()..color = const Color(0xFFFDE68A),
    );

    // Mini "Tost, ayran, çay!" balonu
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-46, -42, 92, 18),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.88),
    );
    _drawText(
      canvas,
      'Tost, ayran, çay!',
      const Offset(0, -33),
      fontSize: 8.6,
      color: const Color(0xFFFEF08A),
      bold: true,
    );

    canvas.restore();
  }

  /// Aşama 2: Simit isteyen meraklı çocuk (verirsen bonus, vermezsen ceza yok).
  void _drawCuriousChild(Canvas canvas) {
    final child = vm.activeCuriousChild;
    if (child == null) return;
    final pos = child.position;
    final bounce = child.fed ? sin(vm.elapsedTime * 16.0).abs() * -6.0 : 0.0;

    canvas.save();
    canvas.translate(pos.dx, pos.dy + bounce);

    // Minik gövde (mavi-sarı tişört)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, -2, 20, 19),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF38BDF8),
    );
    canvas.drawCircle(
      const Offset(0, -10),
      8,
      Paint()..color = const Color(0xFFF3C69F),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-8.5, -19.5, 17, 13),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF92400E),
    );

    if (!child.fed) {
      // Kaldırılmış el & simit isteme balonu
      canvas.drawLine(
        const Offset(8, 2),
        const Offset(16, -9),
        Paint()
          ..color = const Color(0xFFF3C69F)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
      final bubble = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-40, -40, 80, 19),
        const Radius.circular(8),
      );
      canvas.drawRRect(bubble, Paint()..color = const Color(0xFFFEF9C3));
      canvas.drawRRect(
        bubble,
        Paint()
          ..color = const Color(0xFFD97706)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      _drawText(
        canvas,
        'Bana da simit!',
        const Offset(0, -30.5),
        fontSize: 8.6,
        color: const Color(0xFF78350F),
        bold: true,
      );
      // İnce bekleme çubuğu (ceza yok, sadece ne kadar daha bekleyeceğini gösterir)
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-16, 19, 32, 3.5),
          const Radius.circular(2),
        ),
        Paint()..color = Colors.black38,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-16, 19, 32 * child.patienceRatio, 3.5),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF38BDF8),
      );
    } else {
      _drawText(
        canvas,
        'Yaşasın! ★',
        const Offset(0, -28),
        fontSize: 9.2,
        color: const Color(0xFF86EFAC),
        bold: true,
        outlineColor: Colors.black87,
      );
    }

    canvas.restore();
  }

  /// Aşama 2: Çaldığı sürede seri puanını artıran sokak müzisyeni.
  void _drawDeckMusician(Canvas canvas) {
    final mus = vm.activeDeckMusician;
    if (mus == null) return;
    final pos = mus.position;
    final sway = sin(vm.elapsedTime * 5.0) * 2.0;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    // Gövde (yeşil ceket) & gitar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -3, 22, 22),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF047857),
    );
    canvas.drawCircle(
      const Offset(0, -11),
      8.2,
      Paint()..color = const Color(0xFFECC19C),
    );
    // Bere
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-1, -18), width: 17, height: 7),
      Paint()..color = const Color(0xFF1E293B),
    );
    // Akustik gitar gövdesi ve sapı
    canvas.drawOval(
      Rect.fromCenter(center: Offset(5, 8 + sway * 0.4), width: 14, height: 10),
      Paint()..color = const Color(0xFFD97706),
    );
    canvas.drawLine(
      Offset(9, 6 + sway * 0.4),
      Offset(20, -2 + sway * 0.4),
      Paint()
        ..color = const Color(0xFF78350F)
        ..strokeWidth = 2.6,
    );

    // Uçuşan müzik notaları + seri çarpan rozeti
    for (var i = 0; i < 2; i++) {
      final phase = (vm.elapsedTime * 0.9 + i * 0.5) % 1.0;
      final nx = 12.0 + sin(phase * pi * 2 + i) * 7.0;
      final ny = -16.0 - phase * 26.0;
      _drawText(
        canvas,
        i == 0 ? '♪' : '♫',
        Offset(nx, ny),
        fontSize: 12.0,
        color: const Color(0xFF6EE7B7)
            .withValues(alpha: (1.0 - phase).clamp(0.0, 1.0)),
        bold: true,
      );
    }
    _drawText(
      canvas,
      'SERİ +%35',
      const Offset(6, 25),
      fontSize: 8.2,
      color: const Color(0xFFA7F3D0),
      bold: true,
      outlineColor: Colors.black87,
    );

    canvas.restore();
  }

  /// Aşama 2: Simit tepsisine yaklaşan tekir güverte kedisi (dokunarak kovalanır!).
  void _drawDeckCat(Canvas canvas) {
    final cat = vm.activeDeckCat;
    if (cat == null) return;
    final pos = cat.position;
    final stepBob = sin(cat.walkPhase) * 2.0;
    final facing = cat.phase == DeckCatPhase.approaching ? -1.0 : 1.0;

    canvas.save();
    canvas.translate(pos.dx, pos.dy + stepBob);

    if (cat.phase == DeckCatPhase.approaching) {
      // Dokunma hedefi vurgusu (atış sayılmaz!)
      canvas.drawCircle(
        Offset.zero,
        24 + sin(vm.elapsedTime * 8) * 2.5,
        Paint()
          ..color = const Color(0xFFFDBA74).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      _drawText(
        canvas,
        'DOKUN!',
        const Offset(0, -24),
        fontSize: 8.8,
        color: const Color(0xFFFED7AA),
        bold: true,
        outlineColor: Colors.black87,
      );
    }

    canvas.scale(facing, 1.0);
    // Kuyruk
    final tail = Path()
      ..moveTo(-11, 0)
      ..quadraticBezierTo(-18, -10, -13, -15);
    canvas.drawPath(
      tail,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
    // Tekir gövde & kafa & kulaklar
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 22, height: 13),
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawCircle(
      const Offset(10, -5),
      7.0,
      Paint()..color = const Color(0xFFFBBF24),
    );
    final ear1 = Path()
      ..moveTo(6, -10)
      ..lineTo(8, -17)
      ..lineTo(11, -11)
      ..close();
    final ear2 = Path()
      ..moveTo(11, -11)
      ..lineTo(14, -17)
      ..lineTo(16, -9)
      ..close();
    canvas.drawPath(ear1, Paint()..color = const Color(0xFFD97706));
    canvas.drawPath(ear2, Paint()..color = const Color(0xFFD97706));
    canvas.drawCircle(
      const Offset(12, -6),
      1.3,
      Paint()..color = const Color(0xFF0F172A),
    );

    canvas.restore();
  }

  /// Aşama 2: Duruma uygun ipucu veren beyaz saçlı, bıyıklı akıl veren amca.
  void _drawAdvisorUncle(Canvas canvas) {
    if (!vm.level.hasAdvisorUncle) return;
    final uncle = vm.advisorUncle;
    // Rakip çift varsa amca biraz daha sağ kenara yaslanır, hiç çakışmaz!
    final pos = Offset(
      vm.level.hasRivalCouple ? 364.0 : uncle.position.dx,
      uncle.position.dy,
    );

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    // Bordo yelek & beyaz saç/bıyık
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -2, 22, 21),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF7F1D1D),
    );
    canvas.drawCircle(
      const Offset(0, -10),
      8.5,
      Paint()..color = const Color(0xFFECC19C),
    );
    // Yanlarda beyaz saç (tepesi kel)
    canvas.drawCircle(
      const Offset(-7, -11),
      3.0,
      Paint()..color = const Color(0xFFE5E7EB),
    );
    canvas.drawCircle(
      const Offset(7, -11),
      3.0,
      Paint()..color = const Color(0xFFE5E7EB),
    );
    // Gür beyaz bıyık
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -6.5), width: 10, height: 3.2),
      Paint()..color = const Color(0xFFF3F4F6),
    );

    canvas.restore();

    // Duruma uygun ipucu baloncuğu (sağ alt küpeşte hizası — martıları ve nişanı kapatmaz!)
    if (uncle.hasActiveTip) {
      final alpha = (uncle.tipTimer * 2.2).clamp(0.0, 1.0);
      final tp = VapurPainter._cachedTextPainter(
        text: uncle.tip,
        fontSize: 9.2,
        color: const Color(0xFF1E293B).withValues(alpha: alpha),
        bold: true,
      );
      final bw = (tp.width + 18.0).clamp(112.0, 232.0);
      final left = (SharedThrowMechanics.worldWidth - 10.0 - bw).clamp(
        12.0,
        260.0,
      );
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 539, bw, 24),
        const Radius.circular(9),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = const Color(0xFFE0F2FE).withValues(alpha: alpha),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = const Color(0xFF0284C7).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      tp.paint(
        canvas,
        Offset(left + (bw - tp.width) / 2, 539 + (24 - tp.height) / 2),
      );
    }
  }

  /// Aşama 4: Sık beslenen isimli dost martı (oyuncuyu mavi-altın fularıyla takip eder).
  void _drawNamedCompanion(Canvas canvas) {
    final comp = vm.companion;
    if (comp == null) return;
    final pos = comp.position;
    final flap = sin(vm.elapsedTime * 9.5) * 9.0;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    // Altın dost halesi
    canvas.drawCircle(
      Offset.zero,
      19,
      Paint()
        ..color =
            (comp.helpedThisLevel
                    ? const Color(0xFF38BDF8)
                    : const Color(0xFFFACC15))
                .withValues(alpha: 0.28),
    );

    // Kanatlar
    final wingPaint = Paint()
      ..color = const Color(0xFFF8FAFC)
      ..strokeWidth = 3.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset.zero, Offset(-16, -4 - flap), wingPaint);
    canvas.drawLine(Offset.zero, Offset(16, -4 - flap), wingPaint);
    // Gövde & altın fular
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 18, height: 11),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(
      const Rect.fromLTWH(-5, -1, 10, 3.5),
      Paint()..color = const Color(0xFF0284C7),
    );
    canvas.drawCircle(const Offset(9, -3), 4.8, Paint()..color = Colors.white);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(14.5, -2.5), width: 6, height: 3),
      Paint()..color = const Color(0xFFF59E0B),
    );

    // İsim etiketi (altında net ama kompakt)
    _drawText(
      canvas,
      '★ ${comp.name}',
      const Offset(0, 17),
      fontSize: 8.6,
      color: const Color(0xFFFEF08A),
      bold: true,
      outlineColor: Colors.black87,
    );
    if (comp.actionTimer > 0 && comp.actionLabel.isNotEmpty) {
      _drawText(
        canvas,
        comp.actionLabel,
        const Offset(0, -21),
        fontSize: 9.0,
        color: const Color(0xFF86EFAC),
        bold: true,
        outlineColor: Colors.black87,
      );
    }

    canvas.restore();
  }
}
