part of 'bayram_painter.dart';

/// Bayram Sabahı hedefleri: balkondan sepet sarkıtan teyzeler, kaldırım komşuları,
/// camiye yetişmeye çalışan adam, dağılan cemaat (2–3'lü), cemaat arasından çıkan İmam
/// ve bonus Baklava Tepsisi (+1 Can). Tüm hedeflerde sade yatay sabır çubuğu kullanılır.
extension BayramTargetsPainter on BayramPainter {
  void _drawBalconyAunties(Canvas canvas) {
    for (var i = 0; i < BayramLayout.balconyTeyzePositions.length; i++) {
      final pos = BayramLayout.balconyTeyzePositions[i];
      final prof = BayramCharacterProfile
          .balconyAunties[i % BayramCharacterProfile.balconyAunties.length];
      final bob = sin(vm.elapsedTime * 3.2 + i) * 1.2;

      // Balkon korkuluğunun arkasından gülümseyen teyze (üst gövde + baş)
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: pos.translate(0, -4 + bob),
            width: 20,
            height: 14,
          ),
          const Radius.circular(6),
        ),
        Paint()..color = prof.outfitColor,
      );
      final head = pos.translate(0, -15 + bob);
      canvas.drawCircle(head, 8.6, Paint()..color = prof.skinColor);
      if (prof.hasHeadscarf) {
        canvas.drawArc(
          Rect.fromCircle(center: head, radius: 9.2),
          pi * 0.85,
          pi * 1.3,
          true,
          Paint()..color = prof.accentColor,
        );
      } else {
        canvas.drawArc(
          Rect.fromCircle(center: head, radius: 9.0),
          pi,
          pi,
          true,
          Paint()..color = prof.hairColor,
        );
      }
      canvas.drawCircle(
        head.translate(-2.6, -0.8),
        1.2,
        Paint()..color = Colors.black,
      );
      canvas.drawCircle(
        head.translate(2.6, -0.8),
        1.2,
        Paint()..color = Colors.black,
      );
      if (prof.hasMustache) {
        canvas.drawLine(
          head.translate(-3.4, 2.5),
          head.translate(3.4, 2.5),
          Paint()
            ..color = prof.hairColor
            ..strokeWidth = 1.6
            ..strokeCap = StrokeCap.round,
        );
      }

      // Ön balkon demir korkuluk üst çıtası (teyzeyi balkonun içine yerleştirir!)
      canvas.drawLine(
        pos.translate(-22, 0),
        pos.translate(22, 0),
        Paint()
          ..color = const Color(0xFF1E293B)
          ..strokeWidth = 2.8,
      );
    }
  }

  void _drawAllStreetTargets(
    Canvas canvas,
    BayramTargetInstance? locked, {
    required bool showLockHighlight,
  }) {
    final sorted = [...vm.targets]
      ..sort((a, b) => a.position.dy.compareTo(b.position.dy));

    for (final t in sorted) {
      final isLocked = showLockHighlight && identical(t, locked);
      if (t.kind == BayramTargetKind.balconyBasket) {
        _drawLoweredBalconyBasket(canvas, t, isLocked: isLocked);
      } else {
        _drawStreetPersonTarget(canvas, t, isLocked: isLocked);
      }
    }
  }

  /// Teyzenin balkondan iple sarkıttığı hasır sepet hedefi!
  void _drawLoweredBalconyBasket(
    Canvas canvas,
    BayramTargetInstance t, {
    required bool isLocked,
  }) {
    final auntiePos =
        BayramLayout.balconyTeyzePositions[t.seatSlot %
            BayramLayout.balconyTeyzePositions.length];
    final p = t.position;

    // Balkondan sepete inen halat/ip
    canvas.drawLine(
      auntiePos.translate(t.seatSlot == 0 ? 12 : -12, 4),
      p.translate(0, -14),
      Paint()
        ..color = const Color(0xFF92400E)
        ..strokeWidth = 2.2,
    );

    // Kilit halkası
    if (isLocked && t.status == BayramTargetStatus.waiting) {
      canvas.drawCircle(
        p,
        30,
        Paint()..color = const Color(0xFF4ADE80).withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        p,
        30,
        Paint()
          ..color = const Color(0xFF4ADE80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }

    // Sepet sapı (yay)
    canvas.drawArc(
      Rect.fromCenter(center: p.translate(0, -4), width: 26, height: 22),
      pi,
      pi,
      false,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6,
    );
    // Hasır sepet gövdesi
    final basket = Path()
      ..moveTo(p.dx - 16, p.dy - 4)
      ..lineTo(p.dx + 16, p.dy - 4)
      ..lineTo(p.dx + 12, p.dy + 13)
      ..lineTo(p.dx - 12, p.dy + 13)
      ..close();
    canvas.drawPath(basket, Paint()..color = const Color(0xFFD97706));
    canvas.drawPath(
      basket,
      Paint()
        ..color = const Color(0xFF78350F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    // Örgü çizgileri
    canvas.drawLine(
      p.translate(-14, 2),
      p.translate(14, 2),
      Paint()
        ..color = const Color(0xFF92400E)
        ..strokeWidth = 1.3,
    );
    canvas.drawLine(
      p.translate(-12, 8),
      p.translate(12, 8),
      Paint()
        ..color = const Color(0xFF92400E)
        ..strokeWidth = 1.3,
    );

    // Sepet içindeki simit (isabet aldıysa görünür)
    if (t.status == BayramTargetStatus.served) {
      _drawSimitIcon(canvas, p.translate(0, -6), 6.5, 0.2);
    }

    _drawHorizontalBarAndBubble(canvas, t, p, isLocked: isLocked);
  }

  void _drawStreetPersonTarget(
    Canvas canvas,
    BayramTargetInstance t, {
    required bool isLocked,
  }) {
    final prof = t.profile;
    final p = t.position;
    final bob =
        sin(t.animPhase * (t.isMoving ? 1.8 : 1.0)) * (t.isMoving ? 2.6 : 1.2);
    final bp = p.translate(0, bob);

    // Zemin gölgesi
    canvas.drawOval(
      Rect.fromCenter(center: p.translate(0, 17), width: 30, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );

    // İmam için sıcak altın-yeşil yumuşak vurgu (cemaat arasında hemen seçilsin!)
    if (prof.isImam && t.status == BayramTargetStatus.waiting) {
      canvas.drawCircle(
        p,
        28,
        Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.16),
      );
    }

    if (isLocked && t.status == BayramTargetStatus.waiting) {
      canvas.drawCircle(
        p,
        30,
        Paint()..color = const Color(0xFF4ADE80).withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        p,
        30,
        Paint()
          ..color = const Color(0xFF4ADE80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }

    // Camiye yetişmeye çalışan adam için hızlı yürüyüş çizgileri
    if (t.kind == BayramTargetKind.hurryingMan &&
        t.status == BayramTargetStatus.waiting) {
      final sp = Paint()
        ..color = Colors.white.withValues(alpha: 0.65)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(bp.translate(-16, 6), bp.translate(-22, 12), sp);
      canvas.drawLine(bp.translate(16, 6), bp.translate(22, 12), sp);
    }

    // Gövde / cübbe / bakkal önlüğü
    if (prof.isImam) {
      // İmam cübbesi (uzun koyu lacivert-siyah cübbe + altın yaka şeridi)
      final robe = Path()
        ..moveTo(bp.dx - 11, bp.dy - 6)
        ..lineTo(bp.dx + 11, bp.dy - 6)
        ..lineTo(bp.dx + 15, bp.dy + 17)
        ..lineTo(bp.dx - 15, bp.dy + 17)
        ..close();
      canvas.drawPath(robe, Paint()..color = prof.outfitColor);
      canvas.drawLine(
        bp.translate(0, -6),
        bp.translate(0, 17),
        Paint()
          ..color = const Color(0xFFFACC15)
          ..strokeWidth = 2.2,
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: bp.translate(0, 4), width: 24, height: 22),
          const Radius.circular(8),
        ),
        Paint()..color = prof.outfitColor,
      );
      if (prof.isBakkal) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: bp.translate(0, 7), width: 16, height: 15),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFF8FAFC),
        );
      } else {
        canvas.drawLine(
          bp.translate(-7, 1),
          bp.translate(7, 1),
          Paint()
            ..color = prof.accentColor.withValues(alpha: 0.85)
            ..strokeWidth = 2.4,
        );
      }
    }

    // Kafa
    final head = bp.translate(0, -14);
    canvas.drawCircle(head, 10.2, Paint()..color = prof.skinColor);

    if (prof.isImam) {
      // Beyaz sarık (İmam başlığı)
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: head.translate(0, -8.5),
            width: 22,
            height: 9.5,
          ),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFFFFFFFF),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: head.translate(0, -11.5),
            width: 14,
            height: 5.5,
          ),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFFB91C1C),
      );
    } else if (prof.hasHeadscarf) {
      canvas.drawArc(
        Rect.fromCircle(center: head, radius: 11.0),
        pi * 0.85,
        pi * 1.3,
        true,
        Paint()..color = prof.accentColor,
      );
    } else if (prof.hasSkullcap) {
      // Bayram namazı takkesi
      canvas.drawArc(
        Rect.fromCircle(center: head.translate(0, -1.5), radius: 10.4),
        pi,
        pi,
        true,
        Paint()..color = const Color(0xFFF8FAFC),
      );
    } else {
      canvas.drawArc(
        Rect.fromCircle(center: head, radius: 10.6),
        pi,
        pi,
        true,
        Paint()..color = prof.hairColor,
      );
    }

    // Gözler & bıyık/sakal
    canvas.drawCircle(
      head.translate(-3.2, -1.0),
      1.4,
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      head.translate(3.2, -1.0),
      1.4,
      Paint()..color = Colors.black,
    );
    if (prof.isImam) {
      // Bakımlı beyaz sakal
      canvas.drawArc(
        Rect.fromCenter(center: head.translate(0, 4.5), width: 13, height: 9),
        0,
        pi,
        true,
        Paint()..color = const Color(0xFFE5E7EB),
      );
    } else if (prof.hasMustache) {
      canvas.drawLine(
        head.translate(-4.2, 3.0),
        head.translate(4.2, 3.0),
        Paint()
          ..color = prof.hairColor
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    }

    _drawHorizontalBarAndBubble(canvas, t, bp, isLocked: isLocked);
  }

  /// Tüm diğer bölümlerle aynı düz yatay sabır çubuğu + simit isteme & konuşma balonu.
  void _drawHorizontalBarAndBubble(
    Canvas canvas,
    BayramTargetInstance t,
    Offset p, {
    required bool isLocked,
  }) {
    if (t.status == BayramTargetStatus.waiting) {
      const barW = 36.0;
      final barCenter = p.translate(0, -29);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: barCenter, width: barW, height: 5.5),
          const Radius.circular(3),
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.62),
      );
      final ratio = t.patienceRatio;
      final barColor = ratio > 0.55
          ? const Color(0xFF4ADE80)
          : (ratio > 0.30 ? const Color(0xFFFACC15) : const Color(0xFFEF4444));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            barCenter.dx - barW / 2 + 1,
            barCenter.dy - 1.9,
            (barW - 2) * ratio,
            3.8,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = barColor,
      );

      final bubblePos = p.translate(0, -45);
      final bubbleRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: bubblePos, width: 30, height: 20),
        const Radius.circular(10),
      );
      canvas.drawRRect(bubbleRect, Paint()..color = Colors.white);
      canvas.drawRRect(
        bubbleRect,
        Paint()
          ..color = isLocked ? const Color(0xFF22C55E) : const Color(0xFFF59E0B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      _drawSimitIcon(canvas, bubblePos, 5.8, vm.elapsedTime * 2.5);
    } else if (t.status == BayramTargetStatus.served) {
      _drawText(
        canvas,
        '♥',
        p.translate(0, -34),
        fontSize: 15,
        color: const Color(0xFF22C55E),
        bold: true,
      );
    }

    if (t.speechTimer > 0 && t.speech.isNotEmpty) {
      final sp = p.translate(0, -64);
      final tp = TextPainter(
        text: TextSpan(
          text: t.speech,
          style: TextStyle(
            fontSize: 9.2,
            fontWeight: FontWeight.w800,
            fontFamily: ObstacleAlertBannerPainter.fontFamilyOverride,
            color: Colors.white,
          ),
        ),
        textAlign: TextAlign.center,
        maxLines: 2,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 156);
      final w = max(74.0, tp.width + 14.0);
      final h = max(20.0, tp.height + 8.0);
      final clampedX = sp.dx.clamp(
        w / 2 + 6.0,
        SharedThrowMechanics.worldWidth - w / 2 - 6.0,
      );
      final clampedY = sp.dy.clamp(
        64.0 + h / 2,
        SharedThrowMechanics.worldHeight - 100.0,
      );
      final bubbleCenter = Offset(clampedX, clampedY);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: bubbleCenter, width: w, height: h),
        const Radius.circular(10),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = const Color(0xFF0F252A).withValues(alpha: 0.92),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = const Color(0xFFFACC15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      tp.paint(
        canvas,
        Offset(clampedX - tp.width / 2, clampedY - tp.height / 2),
      );
    }
  }

  /// Bonus — Sokaktan geçen fıstıklı BAKLAVA TEPSİSİ (+1 Can)!
  void _drawBaklavaTray(
    Canvas canvas,
    BaklavaTrayEvent baklava, {
    required bool isLocked,
  }) {
    final p = baklava.position;

    if (baklava.caught) {
      canvas.drawCircle(
        p,
        24 * (1.0 - baklava.caughtAnimTimer / 0.85),
        Paint()
          ..color = const Color(0xFFBEF264).withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
      return;
    }

    canvas.drawCircle(
      p,
      isLocked ? 28 : 22,
      Paint()
        ..color = (isLocked ? const Color(0xFF4ADE80) : const Color(0xFFFACC15))
            .withValues(alpha: 0.28),
    );
    if (isLocked) {
      canvas.drawCircle(
        p,
        28,
        Paint()
          ..color = const Color(0xFF4ADE80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }

    // Parlak yuvarlak altın tepsi
    canvas.drawOval(
      Rect.fromCenter(center: p.translate(0, 3), width: 42, height: 24),
      Paint()..color = Colors.black.withValues(alpha: 0.25),
    );
    canvas.drawOval(
      Rect.fromCenter(center: p, width: 42, height: 24),
      Paint()..color = const Color(0xFFEAB308),
    );
    canvas.drawOval(
      Rect.fromCenter(center: p, width: 36, height: 18),
      Paint()..color = const Color(0xFFD97706),
    );
    // Baklava dilimleri + Antep fıstığı serpintisi
    final slicePaint = Paint()
      ..color = const Color(0xFF92400E)
      ..strokeWidth = 1.2;
    for (final dx in [-10.0, 0.0, 10.0]) {
      canvas.drawLine(
        p.translate(dx - 5, -7),
        p.translate(dx + 5, 7),
        slicePaint,
      );
      canvas.drawLine(
        p.translate(dx + 5, -7),
        p.translate(dx - 5, 7),
        slicePaint,
      );
      canvas.drawCircle(
        p.translate(dx, 0),
        2.4,
        Paint()..color = const Color(0xFF65A30D),
      );
    }

    _drawText(
      canvas,
      '+1 ♥',
      p.translate(0, -21),
      fontSize: 11,
      color: const Color(0xFFFEF08A),
      bold: true,
      outlineColor: const Color(0xFF1A2E05),
    );
  }
}
