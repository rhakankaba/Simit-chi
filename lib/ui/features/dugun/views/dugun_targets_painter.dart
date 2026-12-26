part of 'dugun_painter.dart';

/// Köy Düğünü sahne karakterleri: Gelin & Damat, Davulcu & Zurnacı, Kazancı Aşçı,
/// sandalyedeki davetliler, halay çeken hareketli ekip ve havada süzülen Gelin Çiçeği.
extension DugunTargetsPainter on DugunPainter {
  DugunTargetInstance? _findTargetFor(DugunTargetKind kind, int slot) {
    for (final t in vm.targets) {
      if (t.kind == kind && t.seatSlot == slot) return t;
    }
    return null;
  }

  void _drawAllSceneCharacters(Canvas canvas, DugunTargetInstance? locked) {
    final drawables = <({double y, void Function() draw})>[];

    // 1. Gelin & Damat (masada her zaman görünür!)
    final brideTarget = _findTargetFor(DugunTargetKind.bride, 0);
    drawables.add((
      y: DugunLayout.bridePos.dy,
      draw: () => _drawCharacterActor(
        canvas,
        position: DugunLayout.bridePos,
        profile: DugunCharacterProfile.bride,
        target: brideTarget,
        isLocked: brideTarget != null && identical(brideTarget, locked),
      ),
    ));

    final groomTarget = _findTargetFor(DugunTargetKind.groom, 0);
    drawables.add((
      y: DugunLayout.groomPos.dy,
      draw: () => _drawCharacterActor(
        canvas,
        position: DugunLayout.groomPos,
        profile: DugunCharacterProfile.groom,
        target: groomTarget,
        isLocked: groomTarget != null && identical(groomTarget, locked),
      ),
    ));

    // 2. Sol üst Davulcu & Zurnacı (her zaman sahnede çalar; Sv 2+'da simit de ister!)
    final davulTarget = _findTargetFor(DugunTargetKind.davulcu, 0);
    drawables.add((
      y: DugunLayout.davulcuPos.dy,
      draw: () => _drawCharacterActor(
        canvas,
        position: DugunLayout.davulcuPos,
        profile: DugunCharacterProfile.davulcu,
        target: davulTarget,
        isLocked: davulTarget != null && identical(davulTarget, locked),
      ),
    ));

    final zurnaTarget = _findTargetFor(DugunTargetKind.zurnaci, 0);
    drawables.add((
      y: DugunLayout.zurnaciPos.dy,
      draw: () => _drawCharacterActor(
        canvas,
        position: DugunLayout.zurnaciPos,
        profile: DugunCharacterProfile.zurnaci,
        target: zurnaTarget,
        isLocked: zurnaTarget != null && identical(zurnaTarget, locked),
      ),
    ));

    // 3. Sağ üst Kazancı Aşçı Teyze
    final cookTarget = _findTargetFor(DugunTargetKind.cauldronCook, 0);
    drawables.add((
      y: DugunLayout.cookPos.dy,
      draw: () => _drawCharacterActor(
        canvas,
        position: DugunLayout.cookPos,
        profile: DugunCharacterProfile.cauldronCook,
        target: cookTarget,
        isLocked: cookTarget != null && identical(cookTarget, locked),
      ),
    ));

    // 4. Sandalyelerde oturan davetliler (seviyeye göre 2 → 4 → 6 kişi)
    final chairCount = min(
      vm.level.chairGuestCount,
      DugunLayout.chairSeats.length,
    );
    for (var i = 0; i < chairCount; i++) {
      final pos = DugunLayout.chairSeats[i];
      final prof = DugunCharacterProfile
          .chairGuests[i % DugunCharacterProfile.chairGuests.length];
      final target = _findTargetFor(DugunTargetKind.chairGuest, i);
      drawables.add((
        y: pos.dy,
        draw: () => _drawCharacterActor(
          canvas,
          position: pos,
          profile: prof,
          target: target,
          isLocked: target != null && identical(target, locked),
        ),
      ));
    }

    // 5. Ortada halay çeken hareketli ekip (Seviye 3+: 2 → 3 → 4 kişi, el ele!)
    final halayCount = vm.level.halayCount;
    if (halayCount > 0) {
      final halayPositions = List<Offset>.generate(
        halayCount,
        (h) => DugunLayout.halayPositionForIndex(h, halayCount, vm.halayPhase),
      );
      // El ele kol bağlantıları
      drawables.add((
        y: DugunLayout.halayCenter.dy - 14,
        draw: () => _drawHalayLinkedArms(canvas, halayPositions),
      ));
      for (var h = 0; h < halayCount; h++) {
        final pos = halayPositions[h];
        final prof = DugunCharacterProfile
            .halayDancers[h % DugunCharacterProfile.halayDancers.length];
        final target = _findTargetFor(DugunTargetKind.halayDancer, h);
        drawables.add((
          y: pos.dy,
          draw: () => _drawCharacterActor(
            canvas,
            position: pos,
            profile: prof,
            target: target,
            isLocked: target != null && identical(target, locked),
          ),
        ));
      }
    }

    drawables.sort((a, b) => a.y.compareTo(b.y));
    for (final d in drawables) {
      d.draw();
    }
  }

  void _drawHalayLinkedArms(Canvas canvas, List<Offset> positions) {
    if (positions.length < 2) return;
    final armPaint = Paint()
      ..color = const Color(0xFFF3C5A2)
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < positions.length - 1; i++) {
      final a = positions[i].translate(10, -2);
      final b = positions[i + 1].translate(-10, -2);
      final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2 - 4);
      canvas.drawLine(a, mid, armPaint);
      canvas.drawLine(mid, b, armPaint);
    }
  }

  void _drawCharacterActor(
    Canvas canvas, {
    required Offset position,
    required DugunCharacterProfile profile,
    required DugunTargetInstance? target,
    required bool isLocked,
  }) {
    final isWaiting =
        target != null && target.status == DugunTargetStatus.waiting;
    final isServed =
        target != null && target.status == DugunTargetStatus.served;
    final t = vm.elapsedTime;
    final bob =
        sin(
          t * (profile.hasHalayHandkerchief ? 7.2 : 4.2) + position.dx * 0.05,
        ) *
        (isWaiting ? 2.4 : 1.0);
    final p = position.translate(0, bob);

    // Zemin gölgesi
    canvas.drawOval(
      Rect.fromCenter(center: position.translate(0, 17), width: 32, height: 11),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    // Hedef kilit vurgusu (sadece nişan kilitliyken)
    if (isWaiting && isLocked) {
      canvas.drawCircle(
        position,
        30,
        Paint()..color = const Color(0xFF4ADE80).withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        position,
        30,
        Paint()
          ..color = const Color(0xFF4ADE80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }

    // Gövde / kıyafet
    if (profile.isBride) {
      // Kabarık beyaz gelinlik
      final dress = Path()
        ..moveTo(p.dx - 11, p.dy - 6)
        ..lineTo(p.dx + 11, p.dy - 6)
        ..lineTo(p.dx + 18, p.dy + 16)
        ..lineTo(p.dx - 18, p.dy + 16)
        ..close();
      canvas.drawPath(dress, Paint()..color = const Color(0xFFFFFBEB));
      canvas.drawPath(
        dress,
        Paint()
          ..color = const Color(0xFFFDA4AF)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      // Kırmızı gelin kuşağı
      canvas.drawRect(
        Rect.fromCenter(center: p.translate(0, 3), width: 22, height: 4),
        Paint()..color = const Color(0xFFE11D48),
      );
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: p.translate(0, 4), width: 24, height: 22),
          const Radius.circular(8),
        ),
        Paint()..color = profile.outfitColor,
      );
      // Damat kravat / yaka
      if (profile.isGroom) {
        final shirt = Path()
          ..moveTo(p.dx - 5, p.dy - 6)
          ..lineTo(p.dx + 5, p.dy - 6)
          ..lineTo(p.dx, p.dy + 7)
          ..close();
        canvas.drawPath(shirt, Paint()..color = Colors.white);
        canvas.drawLine(
          p.translate(0, -5),
          p.translate(0, 8),
          Paint()
            ..color = profile.accentColor
            ..strokeWidth = 2.6,
        );
      } else if (profile.isCook) {
        // Aşçı beyaz önlüğü + sağındaki kazana uzanan kepçe
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: p.translate(0, 7), width: 16, height: 15),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFF8FAFC),
        );
        final stir = sin(t * 5.0) * 4.0;
        canvas.drawLine(
          p.translate(10, 4),
          p.translate(34 + stir, 12),
          Paint()
            ..color = const Color(0xFF92400E)
            ..strokeWidth = 2.6
            ..strokeCap = StrokeCap.round,
        );
      } else {
        // Yaka / kuşak vurgusu
        canvas.drawLine(
          p.translate(-8, 1),
          p.translate(8, 1),
          Paint()
            ..color = profile.accentColor.withValues(alpha: 0.85)
            ..strokeWidth = 2.5,
        );
      }
    }

    // Davulcu davulu + tokmak
    if (profile.isDavulcu) {
      final beat = sin(t * 11.0).abs() * 3.0;
      canvas.drawOval(
        Rect.fromCenter(center: p.translate(6, 7), width: 20, height: 18),
        Paint()..color = const Color(0xFFFDE68A),
      );
      canvas.drawOval(
        Rect.fromCenter(center: p.translate(6, 7), width: 20, height: 18),
        Paint()
          ..color = const Color(0xFF92400E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      canvas.drawLine(
        p.translate(14, 0 - beat),
        p.translate(10, 8),
        Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 2.4,
      );
    }

    // Zurnacı zurnası
    if (profile.isZurnaci) {
      final zPath = Path()
        ..moveTo(p.dx + 4, p.dy - 9)
        ..lineTo(p.dx + 22, p.dy - 3)
        ..lineTo(p.dx + 20, p.dy + 3)
        ..lineTo(p.dx + 3, p.dy - 6)
        ..close();
      canvas.drawPath(zPath, Paint()..color = const Color(0xFFB45309));
    }

    // Halay başı kırmızı mendili
    if (profile.hasHalayHandkerchief) {
      final wave = sin(t * 10.0) * 6.0;
      final hand = p.translate(-15, -12 + wave * 0.4);
      canvas.drawLine(
        p.translate(-10, -2),
        hand,
        Paint()
          ..color = profile.skinColor
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );
      final hanky = Path()
        ..moveTo(hand.dx, hand.dy)
        ..lineTo(hand.dx - 11, hand.dy + 8 + wave * 0.5)
        ..lineTo(hand.dx + 3, hand.dy + 12)
        ..close();
      canvas.drawPath(hanky, Paint()..color = const Color(0xFFEF4444));
    }

    // Kafa
    final headCenter = p.translate(0, -14);
    if (profile.isBride) {
      // Arkada yarı saydam beyaz duvak
      final veil = Path()
        ..moveTo(headCenter.dx - 11, headCenter.dy - 4)
        ..quadraticBezierTo(
          headCenter.dx - 20,
          headCenter.dy + 16,
          headCenter.dx - 14,
          headCenter.dy + 26,
        )
        ..lineTo(headCenter.dx + 14, headCenter.dy + 26)
        ..quadraticBezierTo(
          headCenter.dx + 20,
          headCenter.dy + 16,
          headCenter.dx + 11,
          headCenter.dy - 4,
        )
        ..close();
      canvas.drawPath(
        veil,
        Paint()..color = Colors.white.withValues(alpha: 0.52),
      );
    }

    canvas.drawCircle(headCenter, 10.5, Paint()..color = profile.skinColor);

    // Saç / başörtüsü / gelin tacı
    if (profile.hasHeadscarf) {
      canvas.drawArc(
        Rect.fromCircle(center: headCenter, radius: 11.2),
        pi * 0.85,
        pi * 1.3,
        true,
        Paint()..color = profile.accentColor,
      );
      canvas.drawArc(
        Rect.fromCircle(center: headCenter, radius: 11.2),
        pi * 0.85,
        pi * 1.3,
        false,
        Paint()
          ..color = profile.outfitColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    } else {
      canvas.drawArc(
        Rect.fromCircle(center: headCenter, radius: 10.8),
        pi,
        pi,
        true,
        Paint()..color = profile.hairColor,
      );
      if (profile.isBride) {
        // Çiçekli gelin tacı
        for (final dx in [-6.0, 0.0, 6.0]) {
          canvas.drawCircle(
            headCenter.translate(dx, -9.5),
            2.6,
            Paint()
              ..color = dx == 0
                  ? const Color(0xFFFB7185)
                  : const Color(0xFFFFFBEB),
          );
        }
      }
    }

    // Gözler, bıyık ve gülümseme
    final eyePaint = Paint()..color = const Color(0xFF1F2937);
    canvas.drawCircle(headCenter.translate(-3.4, -1.0), 1.4, eyePaint);
    canvas.drawCircle(headCenter.translate(3.4, -1.0), 1.4, eyePaint);
    if (profile.hasMustache) {
      canvas.drawLine(
        headCenter.translate(-4.5, 3.0),
        headCenter.translate(4.5, 3.0),
        Paint()
          ..color = profile.hairColor
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(
          center: headCenter.translate(0, 3.0),
          width: 7,
          height: 4,
        ),
        0.1,
        pi - 0.2,
        false,
        Paint()
          ..color = const Color(0xFF9F1239)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    // Düz yatay sabır çubuğu ve simit isteme balonu (diğer bölümlerle aynı sade bar!)
    if (isWaiting) {
      const barW = 36.0;
      final barCenter = p.translate(0, -29);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: barCenter, width: barW, height: 5.5),
          const Radius.circular(3),
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.62),
      );
      final ratio = target.patienceRatio;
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
      _drawSimitIcon(canvas, bubblePos, 5.8, t * 2.5);
    } else if (isServed) {
      _drawText(
        canvas,
        '♥',
        p.translate(0, -34),
        fontSize: 15,
        color: const Color(0xFFFB7185),
        bold: true,
      );
    }

    // Konuşma balonu (isabet / ıska sonrası — X ve Y HUD sınır korumalı)
    if (target != null && target.speechTimer > 0 && target.speech.isNotEmpty) {
      final sp = p.translate(0, -64);
      final tp = TextPainter(
        text: TextSpan(
          text: target.speech,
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
      )..layout(maxWidth: 152);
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
        Paint()..color = const Color(0xFF1F1629).withValues(alpha: 0.90),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = const Color(0xFFFDE68A)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      tp.paint(
        canvas,
        Offset(clampedX - tp.width / 2, clampedY - tp.height / 2),
      );
    }
  }

  void _drawBrideBouquet(
    Canvas canvas,
    BrideBouquetEvent bouquet, {
    required bool isLocked,
  }) {
    final p = bouquet.position;
    final t = vm.elapsedTime;

    if (bouquet.caught) {
      canvas.drawCircle(
        p,
        24 * (1.0 - bouquet.caughtAnimTimer / 0.85),
        Paint()
          ..color = const Color(0xFFFB7185).withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0,
      );
      return;
    }

    // Parlak hale
    canvas.drawCircle(
      p,
      isLocked ? 28 : 22,
      Paint()
        ..color = (isLocked ? const Color(0xFF4ADE80) : const Color(0xFFFB7185))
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

    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(sin(t * 5.0) * 0.22);

    // Kurdeleli sap
    final stem = Path()
      ..moveTo(-5, 4)
      ..lineTo(5, 4)
      ..lineTo(3, 18)
      ..lineTo(-3, 18)
      ..close();
    canvas.drawPath(stem, Paint()..color = const Color(0xFF15803D));
    canvas.drawRect(
      const Rect.fromLTWH(-5, 8, 10, 4),
      Paint()..color = const Color(0xFFFDF2F8),
    );

    // Güller buketi
    const roseOffsets = [
      Offset(-9, -3),
      Offset(9, -3),
      Offset(-5, -10),
      Offset(5, -10),
      Offset(0, -4),
    ];
    for (var i = 0; i < roseOffsets.length; i++) {
      canvas.drawCircle(
        roseOffsets[i],
        6.5,
        Paint()
          ..color = i.isEven
              ? const Color(0xFFF43F5E)
              : const Color(0xFFFFF1F2),
      );
    }
    canvas.restore();

    _drawText(
      canvas,
      '+1 ♥',
      p.translate(0, -24),
      fontSize: 11,
      color: const Color(0xFFFEF08A),
      bold: true,
      outlineColor: const Color(0xFF881337),
    );
  }
}
