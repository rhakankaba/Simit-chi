part of 'kiraathane_painter.dart';

/// Oyuncu simitçi, nişan kılavuzu, tepsi stoğu, uçan simit ve konuşma balonu çizimleri.
extension KiraathaneEffectsPainter on KiraathanePainter {
  void _drawAimGuideAndPlayer(Canvas canvas, SeatInstance? lockedSeat) {
    final player = GameViewModel.playerPos;

    // 1. Nişan yayı, hedef halkası & kompakt güç çubuğu (tüm bölümlerle aynı stil!)
    if (vm.isCharging && vm.phase == GamePhase.playing) {
      final isLocked = lockedSeat != null || vm.isLockedOnCayci;
      final rawAim = vm.isFanGustActive
          ? Offset(
              player.dx + cos(vm.aimAngle) * vm.currentThrowDistance,
              player.dy + sin(vm.aimAngle) * vm.currentThrowDistance,
            )
          : null;
      AimGuidePainter.draw(
        canvas,
        playerPos: player,
        landingPoint: vm.predictedLandingPoint,
        aimAngle: vm.aimAngle,
        chargeValue: vm.chargeValue,
        aimAssist: vm.aimAssist,
        isLocked: isLocked,
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: vm.isFanGustActive,
        rawAimPoint: rawAim,
        powerBarOffsetY: 30.0,
      );
    }

    // 2. Simitçi Çocuk (oyundaki karakterlerle uyumlu, elinde simit tepsisi tutan 2D karakter!)
    Simitci2DPainter.draw(
      canvas,
      position: player,
      pose: vm.simitciPose,
      aimAngle: vm.aimAngle,
      chargeValue: vm.chargeValue,
      traySimits: vm.traySimits,
      elapsedTime: vm.elapsedTime,
      outfit: vm.cosmetics.outfit,
      tray: vm.cosmetics.tray,
      isGoldenNext: vm.nextSimitIsGolden,
    );

    // 2b. Kalan Simit & Dolum Göstergesi (Sol Alt)
    _drawTrayStockIndicator(canvas);
  }

  void _drawTrayStockIndicator(Canvas canvas) {
    const bx = 12.0;
    const by = GameViewModel.worldHeight - 72.0;
    const bw = 104.0;
    const bh = 36.0;
    final box = RRect.fromRectAndRadius(
      const Rect.fromLTWH(bx, by, bw, bh),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      box,
      Paint()..color = const Color(0xFF1C120B).withValues(alpha: 0.86),
    );
    canvas.drawRRect(
      box,
      Paint()
        ..color = vm.traySimits == 0
            ? const Color(0xFFEF4444)
            : const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    _drawSimitIcon(canvas, const Offset(bx + 17, by + 15), 8.0, 0.2);
    _drawText(
      canvas,
      'TEPSİ: ${vm.traySimits}/${GameViewModel.maxTraySimits}',
      const Offset(bx + 62, by + 13),
      fontSize: 9.8,
      color: vm.traySimits == 0
          ? const Color(0xFFFCA5A5)
          : const Color(0xFFFDE68A),
      bold: true,
    );

    // Yenilenme çubuğu
    const barX = bx + 10;
    const barY = by + 26;
    const barW = bw - 20;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(barX, barY, barW, 4.5),
        const Radius.circular(2.5),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(barX, barY, barW * vm.simitRefillProgress, 4.5),
        const Radius.circular(2.5),
      ),
      Paint()
        ..color = vm.traySimits >= GameViewModel.maxTraySimits
            ? const Color(0xFF4ADE80)
            : const Color(0xFFFBBF24),
    );
  }

  void _drawFlyingSimits(Canvas canvas) {
    for (final s in vm.simits) {
      final gp = s.groundPosition;
      final z = s.currentZ;

      // Yer gölgesi
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(gp.dx, gp.dy + 6),
          width: (26 - z * 0.06).clamp(10.0, 26.0),
          height: (12 - z * 0.03).clamp(5.0, 12.0),
        ),
        Paint()
          ..color = Colors.black.withValues(
            alpha: (0.32 - z * 0.0014).clamp(0.08, 0.35),
          ),
      );

      // Havada dönen susamlı simit (Altın Simit ise parlar!)
      final scale = 1.0 + z * 0.006;
      _drawSimitIcon(
        canvas,
        Offset(gp.dx, gp.dy - z * 0.58),
        12.5 * scale,
        s.rotation,
        golden: s.isGolden,
      );
    }
  }

  void _drawSimitIcon(
    Canvas canvas,
    Offset center,
    double radius,
    double rot, {
    bool golden = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rot);

    if (golden) {
      canvas.drawCircle(
        Offset.zero,
        radius * 1.15,
        Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.35),
      );
    }

    final key = golden ? 'objects/simit_golden' : 'objects/simit_normal';
    if (_drawSprite(
      canvas,
      key,
      Rect.fromCircle(center: Offset.zero, radius: radius * 1.15),
    )) {
      canvas.restore();
      return;
    }

    canvas.drawCircle(
      Offset.zero,
      radius * 0.72,
      Paint()
        ..color = golden ? const Color(0xFFEAB308) : const Color(0xFFC87526)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.54,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius * 0.74),
      -0.8,
      3.1,
      false,
      Paint()
        ..color = golden ? const Color(0xFFFEF9C3) : const Color(0xFFE8A247)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.22,
    );

    final seedPaint = Paint()..color = const Color(0xFFFEF3C7);
    const seeds = 10;
    for (var i = 0; i < seeds; i++) {
      final a = (i / seeds) * pi * 2;
      final pos = Offset(cos(a) * radius * 0.72, sin(a) * radius * 0.72);
      canvas.drawCircle(pos, max(1.0, radius * 0.11), seedPaint);
    }

    canvas.restore();
  }

  void _drawParticles(Canvas canvas) {
    for (final p in vm.particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      canvas.drawCircle(
        p.position,
        p.size,
        Paint()..color = p.color.withValues(alpha: alpha),
      );
    }
  }

  void _drawSpeechBubbles(Canvas canvas, List<TableInstance> tables) {
    for (final table in tables) {
      for (final seat in table.seats) {
        if (seat.speech.isEmpty || seat.speechTimer <= 0) continue;
        final alpha = (seat.speechTimer * 2.5).clamp(0.0, 1.0);

        final tp = TextPainter(
          text: TextSpan(
            text: seat.speech,
            style: TextStyle(
              fontSize: 10.0,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1F2937).withValues(alpha: alpha),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final bw = max(72.0, tp.width + 14);
        final bh = 21.0;
        final bx = (seat.uncleAnchor.dx - bw / 2).clamp(
          8.0,
          GameViewModel.worldWidth - bw - 8.0,
        );
        final by = (seat.uncleAnchor.dy - 44).clamp(
          112.0,
          GameViewModel.worldHeight - 90.0,
        );

        final bg = seat.status == SeatStatus.happy
            ? const Color(0xFFDCFCE7)
            : (seat.status == SeatStatus.sad
                  ? const Color(0xFFFEE2E2)
                  : const Color(0xFFFEF3C7));
        final border = seat.status == SeatStatus.happy
            ? const Color(0xFF16A34A)
            : (seat.status == SeatStatus.sad
                  ? const Color(0xFFDC2626)
                  : const Color(0xFFD97706));

        final rrect = RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, bw, bh),
          const Radius.circular(8),
        );
        canvas.drawRRect(rrect, Paint()..color = bg.withValues(alpha: alpha));
        canvas.drawRRect(
          rrect,
          Paint()
            ..color = border.withValues(alpha: alpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        tp.paint(
          canvas,
          Offset(bx + (bw - tp.width) / 2, by + (bh - tp.height) / 2),
        );
      }
    }
  }

  void _drawFloatingBanners(Canvas canvas) {
    for (final b in vm.banners) {
      final alpha = (b.life / b.maxLife * 1.6).clamp(0.0, 1.0);
      _drawText(
        canvas,
        b.text,
        b.position,
        fontSize: 12.5 * b.scale,
        color: b.color.withValues(alpha: alpha),
        bold: true,
        outlineColor: Colors.black.withValues(alpha: alpha * 0.78),
      );
    }
  }
}
