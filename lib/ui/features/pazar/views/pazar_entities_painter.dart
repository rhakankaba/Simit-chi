part of 'pazar_painter.dart';

/// Pazar teyzeleri, Zabıta, sokak çocuğu, bonus kedi, oyuncu ve uçan simit çizimleri.
extension PazarEntitiesPainter on PazarPainter {
  void _drawTeyze(
    Canvas canvas,
    PazarCustomerInstance c, {
    required bool isLocked,
  }) {
    final bob = sin(c.bobPhase) * 2.0;
    final p = Offset(c.position.dx, c.position.dy + bob);

    // Hedef halkası / gölge
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.position.dx, c.position.dy + 15),
        width: 34,
        height: 12,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );
    if (c.status == PazarCustomerStatus.waiting) {
      canvas.drawCircle(
        c.position,
        c.hitRadius * 0.72,
        Paint()
          ..color = isLocked
              ? const Color(0xFF22C55E)
              : Colors.white.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 2.6 : 1.3,
      );
    }

    canvas.save();
    canvas.translate(p.dx, p.dy);

    // Pazar filesi / çantası
    final bagX = c.facingLeft ? 13.0 : -13.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(bagX, 7), width: 10, height: 12),
        const Radius.circular(3),
      ),
      Paint()..color = c.style.bagColor,
    );

    // Hırka / gövde
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-12, -2, 24, 20),
        const Radius.circular(9),
      ),
      Paint()..color = c.style.cardiganColor,
    );

    // Güler yüzlü baş ve başörtüsü
    canvas.drawCircle(
      const Offset(0, -10),
      10.5,
      Paint()..color = c.style.scarfColor,
    );
    canvas.drawCircle(
      const Offset(0, -9),
      7.4,
      Paint()..color = const Color(0xFFF6CBB0),
    );
    // Sevimli gözler & sıcak gülümseme
    canvas.drawCircle(
      const Offset(-2.6, -10.2),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      const Offset(2.6, -10.2),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawArc(
      const Rect.fromLTWH(-3, -8.5, 6, 4.2),
      0.1,
      pi - 0.2,
      false,
      Paint()
        ..color = const Color(0xFF9F1239)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    // Servis edildiyse elinde taze simit!
    if (c.status == PazarCustomerStatus.served) {
      _drawSimitIcon(canvas, const Offset(0, 4), 6.2, 0.3);
    }

    canvas.restore();

    // Sabır çubuğu (Zabıta geçerken mavi yarı-hız kenarlığıyla belirgin!)
    if (c.status == PazarCustomerStatus.waiting) {
      const barW = 38.0;
      final bx = c.position.dx - barW / 2;
      final by = c.position.dy - 28;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx - 1, by - 1, barW + 2, 6.5),
          const Radius.circular(3.5),
        ),
        Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.8),
      );
      final ratio = c.patienceRatio;
      final barColor = vm.isZabitaActive
          ? const Color(0xFF60A5FA)
          : (ratio < 0.35
                ? const Color(0xFFEF4444)
                : (ratio < 0.62
                      ? const Color(0xFFFBBF24)
                      : const Color(0xFF4ADE80)));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, barW * ratio, 4.5),
          const Radius.circular(2.5),
        ),
        Paint()..color = barColor,
      );
    }

    // Teşekkür konuşma baloncuğu (dinamik boyut + ekran/HUD sınır korumalı)
    if (c.speech.isNotEmpty && c.speechTimer > 0) {
      final alpha = (c.speechTimer * 2.0).clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: c.speech,
          style: TextStyle(
            fontFamily: ObstacleAlertBannerPainter.fontFamilyOverride,
            fontSize: 8.6,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF065F46).withValues(alpha: alpha),
          ),
        ),
        textAlign: TextAlign.center,
        maxLines: 2,
        ellipsis: '…',
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: 152);
      final bw = max(84.0, tp.width + 14.0);
      final bh = max(20.0, tp.height + 8.0);
      final bx = c.position.dx.clamp(
        bw / 2 + 8.0,
        SharedThrowMechanics.worldWidth - bw / 2 - 8.0,
      );
      final by = (c.position.dy - 36).clamp(
        64.0 + bh / 2,
        SharedThrowMechanics.worldHeight - 100.0,
      );
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(bx, by), width: bw, height: bh),
        const Radius.circular(8),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = const Color(0xFFECFDF5).withValues(alpha: alpha),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = const Color(0xFF10B981).withValues(alpha: 0.75 * alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      tp.paint(canvas, Offset(bx - tp.width / 2, by - tp.height / 2));
    }
  }

  void _drawZabitaWarningLane(Canvas canvas, ZabitaEvent z) {
    final pulse = 0.22 + 0.16 * sin(vm.elapsedTime * 16);
    canvas.drawRect(
      const Rect.fromLTWH(PazarLayout.roadLeft + 18, 136, 126, 438),
      Paint()..color = const Color(0xFF2563EB).withValues(alpha: pulse),
    );
    final sec = z.warningRemaining.clamp(0.0, 1.5).toStringAsFixed(1);
    final badgePos = Offset(195, z.fromTop ? 168.0 : 518.0);
    ObstacleAlertBannerPainter.draw(
      canvas,
      center: badgePos,
      title: 'ZABITA GELİYOR!',
      subtitle: 'Yol ortasından geçecek ($sec sn) — Dikkat!',
      theme: ObstacleAlertTheme.zabita,
      elapsedTime: vm.elapsedTime,
      width: 282,
      height: 52,
      titleFontSize: 17.0,
      subtitleFontSize: 10.4,
    );
  }

  void _drawZabita(Canvas canvas, ZabitaEvent z) {
    final p = z.position;
    final stride = sin(z.walkPhase) * 4.0;

    // Tehlike halkası
    canvas.drawCircle(
      p,
      z.hitRadius,
      Paint()..color = const Color(0xFF1D4ED8).withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      p,
      z.hitRadius,
      Paint()
        ..color = const Color(0xFFEF4444)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    canvas.save();
    canvas.translate(p.dx, p.dy);
    // Lacivert zabıta üniforması
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-15, -4 + stride * 0.2, 30, 26),
        const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF1E3A8A),
    );
    // Sarı kol şeritleri ve rozet
    canvas.drawCircle(
      const Offset(6, 5),
      3.0,
      Paint()..color = const Color(0xFFFACC15),
    );
    // Baş ve zabıta kepi
    canvas.drawCircle(
      const Offset(0, -12),
      10.0,
      Paint()..color = const Color(0xFFF2C29B),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -24, 22, 9),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF172554),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-11, -17, 22, 2.2),
      Paint()..color = const Color(0xFFFACC15),
    );
    canvas.restore();

    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 134),
      title: 'ZABITA GEÇİYOR!',
      subtitle: 'Zabıta\'ya simit atma — Geçmesini bekle!',
      theme: ObstacleAlertTheme.zabita,
      elapsedTime: vm.elapsedTime,
      width: 276,
      height: 48,
      titleFontSize: 15.8,
      subtitleFontSize: 10.2,
    );
  }

  void _drawStreetKid(Canvas canvas, StreetKidEvent kid) {
    final p = kid.position;
    final hop = sin(kid.walkPhase).abs() * 4.5;

    if (kid.phase == StreetKidPhase.approaching) {
      final pulse = 1.0 + 0.12 * sin(vm.elapsedTime * 14);
      canvas.drawCircle(
        p,
        28 * pulse,
        Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.25),
      );
      canvas.drawCircle(
        p,
        28 * pulse,
        Paint()
          ..color = const Color(0xFFFACC15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }

    canvas.save();
    canvas.translate(p.dx, p.dy - hop);
    // Çizgili tişörtlü afacan sokak çocuğu
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, -2, 20, 18),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFEA580C),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-10, 4, 20, 4),
      Paint()..color = const Color(0xFFFEF08A),
    );
    canvas.drawCircle(
      const Offset(0, -10),
      8.2,
      Paint()..color = const Color(0xFFF3C6A5),
    );
    // Ters takılmış kasket
    canvas.drawArc(
      const Rect.fromLTWH(-9, -19, 18, 11),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF0284C7),
    );
    canvas.drawCircle(
      const Offset(-2.5, -10.5),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      const Offset(2.5, -10.5),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.restore();

    if (kid.phase == StreetKidPhase.approaching) {
      _drawText(
        canvas,
        'DOKUN KOV!',
        Offset(p.dx, p.dy - 36),
        fontSize: 9.5,
        color: const Color(0xFFFEF08A),
        bold: true,
        outlineColor: const Color(0xFF9A3412),
      );
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 534),
        title: 'SOKAK ÇOCUĞU!',
        subtitle: 'Üstüne dokunup kov — Simitleri kapmasın!',
        theme: ObstacleAlertTheme.streetKid,
        elapsedTime: vm.elapsedTime,
        width: 282,
        height: 50,
        titleFontSize: 16.2,
        subtitleFontSize: 10.2,
      );
    }
  }

  void _drawBonusCat(
    Canvas canvas,
    PazarCatEvent cat, {
    required bool isLocked,
  }) {
    final p = cat.position;
    final t = vm.elapsedTime;
    final hop = cat.phase == PazarCatPhase.waiting
        ? sin(t * 7.5).abs() * 2.4
        : sin(cat.walkPhase).abs() * 3.2;
    final tailWag = sin(t * 9.0) * 6.0;
    final facingRight = cat.phase == PazarCatPhase.waiting
        ? cat.fromLeft
        : (cat.phase == PazarCatPhase.entering ? cat.fromLeft : cat.fromLeft);

    // Zemin gölgesi
    canvas.drawOval(
      Rect.fromCenter(center: Offset(p.dx, p.dy + 13), width: 32, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    // Parlak pembe-altın hedef halkası (simit verip +1 hak kazan!)
    if (cat.canReceiveSimit) {
      final pulse = 1.0 + 0.09 * sin(t * 10);
      canvas.drawCircle(
        p,
        24 * pulse,
        Paint()..color = const Color(0xFFF472B6).withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        p,
        24 * pulse,
        Paint()
          ..color = isLocked ? const Color(0xFF22C55E) : const Color(0xFFF472B6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 3.0 : 2.1,
      );
    }

    canvas.save();
    canvas.translate(p.dx, p.dy - hop);
    if (!facingRight) {
      canvas.scale(-1, 1);
    }

    // Sallanan tekir kuyruk
    final tail = Path()
      ..moveTo(-11, 4)
      ..quadraticBezierTo(-20, -4 + tailWag * 0.6, -17, -12 + tailWag * 0.4);
    canvas.drawPath(
      tail,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.8
        ..strokeCap = StrokeCap.round,
    );

    // Sarman/tekir gövde
    canvas.drawOval(
      const Rect.fromLTWH(-12, -3, 24, 15),
      Paint()..color = const Color(0xFFF59E0B),
    );
    // Tekir sırt şeritleri
    final stripePaint = Paint()
      ..color = const Color(0xFF92400E)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-5, -2), const Offset(-4, 4), stripePaint);
    canvas.drawLine(const Offset(0, -3), const Offset(0, 4), stripePaint);
    canvas.drawLine(const Offset(5, -2), const Offset(4, 4), stripePaint);

    // Minik beyaz patiler
    canvas.drawCircle(
      const Offset(-6, 11),
      3.0,
      Paint()..color = const Color(0xFFFFFBEB),
    );
    canvas.drawCircle(
      const Offset(6, 11),
      3.0,
      Paint()..color = const Color(0xFFFFFBEB),
    );

    // Kedi kafası & sivri kulaklar
    canvas.drawCircle(
      const Offset(10, -5),
      8.2,
      Paint()..color = const Color(0xFFF59E0B),
    );
    final earL = Path()
      ..moveTo(4, -10)
      ..lineTo(5, -18)
      ..lineTo(10, -12)
      ..close();
    final earR = Path()
      ..moveTo(11, -12)
      ..lineTo(16, -18)
      ..lineTo(17, -9)
      ..close();
    canvas.drawPath(earL, Paint()..color = const Color(0xFFD97706));
    canvas.drawPath(earR, Paint()..color = const Color(0xFFD97706));
    // Gözler, pembe burun & bıyıklar
    canvas.drawCircle(
      const Offset(8.5, -6.2),
      1.3,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      const Offset(13.2, -6.2),
      1.3,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      const Offset(11.2, -3.6),
      1.4,
      Paint()..color = const Color(0xFFFB7185),
    );

    if (cat.phase == PazarCatPhase.fed) {
      _drawSimitIcon(canvas, const Offset(17, 2), 5.2, 0.2);
    }

    canvas.restore();

    if (cat.canReceiveSimit) {
      // Kalan bekleme çubuğu
      const barW = 38.0;
      final bx = p.dx - barW / 2;
      final by = p.dy - 28;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx - 1, by - 1, barW + 2, 5.5),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.8),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, by, barW * cat.waitRatio, 3.5),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFF472B6),
      );

      final calloutY = by - 13 - sin(t * 9.0).abs() * 3.0;
      final pill = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(p.dx, calloutY), width: 76, height: 18),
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
        'MİYAV! +1 ♥',
        Offset(p.dx, calloutY),
        fontSize: 8.6,
        color: const Color(0xFFFDF2F8),
        bold: true,
      );
    }
  }

  void _drawAimAndPlayer(Canvas canvas, PazarCustomerInstance? locked) {
    final player = SharedThrowMechanics.playerPos;

    // 1. Nişan yayı, hedef halkası & kompakt güç çubuğu (rüzgar kayması dahil!)
    if (vm.isCharging && vm.phase == GamePhase.playing) {
      final raw = vm.rawAimPoint;
      final land = vm.predictedLandingPoint;
      final hasDrift = (land.dx - raw.dx).abs() > 2.0;
      AimGuidePainter.draw(
        canvas,
        playerPos: player,
        landingPoint: land,
        aimAngle: vm.aimAngle,
        chargeValue: vm.chargeValue,
        aimAssist: vm.aimAssist,
        isLocked: locked != null || vm.isLockedOnCat,
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: hasDrift,
        rawAimPoint: raw,
      );
    }

    // 2. Elinde simit tepsisi tutan 2D Simitçi Çocuk!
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
    );

    // 3. Alt tepsi simit stoğu göstergesi (6 simit noktası — güç çubuğuyla çakışmaz)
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

  void _drawFlyingSimit(Canvas canvas, PazarFlyingSimit simit) {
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
