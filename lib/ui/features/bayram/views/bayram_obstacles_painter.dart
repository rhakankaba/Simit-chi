part of 'bayram_painter.dart';

/// Bayram Sabahı oyuncu, nişan kılavuzu, uçan simit ve 3 sokak engeli:
/// 1) Torpil Patlatan Çocuklar (Piknik mangal dumanı gibi ekranı sise boğar!)
/// 2) Kaçan Kurbanlık Koyun ("Kaçan kurbanlık koyun sana çarptı!" -> 3 sn nişangâh bozulur)
/// 3) Acemi Kasap Elini Kesti (eli sargılı ortadan geçer -> çarparsan -1 can!)
extension BayramObstaclesPainter on BayramPainter {
  void _drawAimAndPlayer(
    Canvas canvas,
    BayramTargetInstance? lockedTarget, {
    required double smokeDensity,
  }) {
    final player = SharedThrowMechanics.playerPos;

    if (vm.isCharging && vm.phase == GamePhase.playing) {
      final heavySmoke = smokeDensity > 0.35;
      final smokeVis = (1.0 - smokeDensity * 0.72).clamp(0.18, 1.0);
      AimGuidePainter.draw(
        canvas,
        playerPos: player,
        landingPoint: vm.predictedLandingPoint,
        aimAngle: vm.effectiveAimAngle,
        chargeValue: vm.effectiveChargeValue,
        aimAssist: vm.aimAssist,
        isLocked: !heavySmoke && (lockedTarget != null || vm.isLockedOnBaklava),
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: vm.isDazed,
        guideOpacity: smokeVis,
      );
    }

    final wobble = vm.activeEscapedSheep?.aimWobbleRadians ?? 0.0;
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

  void _drawFlyingSimit(Canvas canvas, BayramFlyingSimit simit) {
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
        ..color = const Color(0xFFFDE68A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.16,
    );
    final sesPaint = Paint()..color = const Color(0xFFFFFBEB);
    for (var i = 0; i < 6; i++) {
      final a = i * pi / 3;
      canvas.drawCircle(
        Offset(cos(a) * radius, sin(a) * radius),
        radius * 0.11,
        sesPaint,
      );
    }
    canvas.restore();
  }

  /// ENGEL 1 — TORPİL PATLATAN ÇOCUKLAR (Piknik mangal dumanı gibi ekranı sise boğar!)
  void _drawTorpilSmoke(Canvas canvas, TorpilSmokeEvent ev) {
    final t = vm.elapsedTime;
    final kidSideX = ev.fromLeft ? 84.0 : 306.0;
    final kidPos = Offset(kidSideX, 412.0);

    // Kaldırımdan torpil atan şeker poşetli çocuk
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: kidPos.translate(0, 4), width: 16, height: 15),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF0EA5E9),
    );
    canvas.drawCircle(
      kidPos.translate(0, -9),
      7.5,
      Paint()..color = const Color(0xFFF6CBB0),
    );
    // Elinde renkli bayram şeker poşeti
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: kidPos.translate(ev.fromLeft ? -11 : 11, 8),
          width: 10,
          height: 11,
        ),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFFF43F5E),
    );

    if (ev.phase == TorpilSmokePhase.warning) {
      // Sokak ortasında kıvılcım saçan kırmızı torpil!
      final bp = BayramLayout.torpilBlastPos;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: bp, width: 22, height: 9),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFFDC2626),
      );
      // Yanan fitil ve kıvılcımlar
      final sparkR = 5.0 + sin(t * 24.0).abs() * 5.0;
      canvas.drawCircle(
        bp.translate(14, -4),
        sparkR,
        Paint()..color = const Color(0xFFFACC15).withValues(alpha: 0.85),
      );
      canvas.drawCircle(
        bp.translate(14, -4),
        sparkR * 0.5,
        Paint()..color = const Color(0xFFFB923C),
      );
      _drawText(
        canvas,
        'Fısss!',
        bp.translate(0, -20),
        fontSize: 12,
        color: const Color(0xFFFEF08A),
        bold: true,
        outlineColor: const Color(0xFF450A0A),
      );
      return;
    }

    // Aktif barut dumanı & görüş daraltma vinyeti (Piknik mangal sisi ile aynı his!)
    final d = ev.density;
    if (d <= 0.01) return;

    // İlk 0,45 sn komik "PAT!" patlama efekti
    if (ev.activeRemaining > 3.35) {
      final popT = ((ev.activeRemaining - 3.35) / 0.45).clamp(0.0, 1.0);
      canvas.drawCircle(
        BayramLayout.torpilBlastPos,
        52 * (1.0 - popT * 0.5),
        Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.65 * popT),
      );
      _drawText(
        canvas,
        'PAT!!',
        BayramLayout.torpilBlastPos.translate(0, -10),
        fontSize: 24,
        color: const Color(0xFFFEF08A).withValues(alpha: popT),
        bold: true,
        outlineColor: const Color(0xFFDC2626).withValues(alpha: popT),
      );
    }

    // Görüş açısını daraltan koyu duman vinyeti
    final vignetteRect = const Rect.fromLTWH(
      0,
      72,
      SharedThrowMechanics.worldWidth,
      SharedThrowMechanics.worldHeight - 72,
    );
    canvas.drawRect(
      vignetteRect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.0, 0.72),
          radius: 0.76,
          colors: [
            const Color(0xFF1E1B4B).withValues(alpha: 0.08 * d),
            const Color(0xFF334155).withValues(alpha: 0.64 * d),
            const Color(0xFF0F172A).withValues(alpha: 0.88 * d),
          ],
          stops: const [0.0, 0.52, 1.0],
        ).createShader(vignetteRect),
    );

    // Sokağı kaplayan hareketli gri-mor barut duman bulutları
    const puffs = [
      (Offset(76, 240), 76.0, 1.0),
      (Offset(195, 224), 86.0, -0.8),
      (Offset(312, 246), 78.0, 0.9),
      (Offset(104, 336), 88.0, -1.1),
      (Offset(204, 326), 96.0, 0.7),
      (Offset(298, 342), 84.0, -0.9),
      (Offset(138, 424), 80.0, 1.0),
      (Offset(264, 426), 82.0, -0.8),
    ];
    for (final (center, radius, dir) in puffs) {
      final dx = sin(ev.driftPhase * 1.9 + dir * 2.0) * 14.0;
      final dy = cos(ev.driftPhase * 1.4 + dir) * 7.0;
      canvas.drawCircle(
        center.translate(dx, dy),
        radius,
        Paint()..color = const Color(0xFFCBD5E1).withValues(alpha: 0.50 * d),
      );
      canvas.drawCircle(
        center.translate(dx * 0.6, dy - 8),
        radius * 0.68,
        Paint()..color = const Color(0xFF94A3B8).withValues(alpha: 0.44 * d),
      );
    }
  }

  /// ENGEL 2 — KAÇAN KURBANLIK KOYUN (kahramana çarpıp 3 sn nişangâhı bozar!)
  void _drawEscapedSheep(Canvas canvas, EscapedSheepEvent ev) {
    final t = vm.elapsedTime;
    final p = ev.position;
    final facing = ev.fromLeft ? 1.0 : -1.0;

    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(sin(t * 14.0) * 0.14);

    // Gölge
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 16), width: 36, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.26),
    );
    // Bacaklar (koşuyor)
    final legPaint = Paint()
      ..color = const Color(0xFF1F2937)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    final stride = sin(t * 18.0) * 5.0;
    canvas.drawLine(const Offset(-9, 6), Offset(-11 - stride, 16), legPaint);
    canvas.drawLine(const Offset(-3, 6), Offset(-2 + stride, 16), legPaint);
    canvas.drawLine(const Offset(5, 6), Offset(4 - stride, 16), legPaint);
    canvas.drawLine(const Offset(11, 6), Offset(13 + stride, 16), legPaint);

    // Pofuduk beyaz koyun yünü
    final wool = Paint()..color = const Color(0xFFFFFBEB);
    canvas.drawCircle(const Offset(-10, -2), 11, wool);
    canvas.drawCircle(const Offset(0, -5), 13, wool);
    canvas.drawCircle(const Offset(10, -2), 11, wool);
    canvas.drawCircle(const Offset(0, 3), 11, wool);

    // Sırtında geleneksel kırmızı bayram kınası + boynunda kırmızı kurdele
    canvas.drawCircle(
      const Offset(0, -6),
      5.5,
      Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.72),
    );
    canvas.drawLine(
      Offset(facing * 9, -8),
      Offset(facing * 9, 4),
      Paint()
        ..color = const Color(0xFFEF4444)
        ..strokeWidth = 3.0,
    );

    // Siyah koyun kafası & kulaklar
    final head = Offset(facing * 16, -5);
    canvas.drawOval(
      Rect.fromCenter(center: head, width: 14, height: 11),
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: head.translate(-facing * 3, -5),
        width: 7,
        height: 4,
      ),
      Paint()..color = const Color(0xFF374151),
    );
    canvas.drawCircle(
      head.translate(facing * 3, -1),
      1.6,
      Paint()..color = Colors.white,
    );

    canvas.restore();

    _drawText(
      canvas,
      'Meee!',
      p.translate(0, -24),
      fontSize: 10.5,
      color: const Color(0xFFFEF08A),
      bold: true,
      outlineColor: const Color(0xFF7F1D1D),
    );

    // Çarpma sonrası kahramanın başı etrafında dönen yıldızlar
    if (ev.phase == EscapedSheepPhase.bumped) {
      final headPos = SharedThrowMechanics.playerPos.translate(0, -44);
      for (var i = 0; i < 4; i++) {
        final ang = t * 6.2 + i * pi / 2;
        final sp = headPos.translate(cos(ang) * 24, sin(ang) * 8);
        _drawText(
          canvas,
          '★',
          sp,
          fontSize: 13,
          color: const Color(0xFFBEF264),
          bold: true,
        );
      }
    }
  }

  /// ENGEL 3 — ACEMİ KASAP ELİNİ KESTİ (eli kocaman sargılı adam ortadan geçer -> -1 Can!)
  void _drawAmateurButcher(Canvas canvas, AmateurButcherEvent butcher) {
    final laneY = butcher.laneY;
    final pulse = 0.55 + 0.45 * sin(vm.elapsedTime * 11.0);

    _drawDashedLine(
      canvas,
      Offset(12, laneY),
      Offset(SharedThrowMechanics.worldWidth - 12, laneY),
      Paint()
        ..color = const Color(0xFFF87171).withValues(alpha: 0.55 + 0.35 * pulse)
        ..strokeWidth = 3.0,
    );

    if (butcher.phase == AmateurButcherPhase.warning) {
      final edgeX = butcher.fromLeft
          ? 34.0
          : SharedThrowMechanics.worldWidth - 34.0;
      canvas.drawCircle(
        Offset(edgeX, laneY),
        18,
        Paint()..color = const Color(0xFF0F766E).withValues(alpha: 0.90),
      );
      _drawText(
        canvas,
        butcher.fromLeft ? '➜' : '⬅',
        Offset(edgeX, laneY),
        fontSize: 18,
        color: const Color(0xFFFDE047),
        bold: true,
      );
      return;
    }

    final p = butcher.position;
    final dir = butcher.fromLeft ? 1.0 : -1.0;
    final bob = sin(butcher.walkPhase).abs() * 3.0;

    // Tehlike halkası
    canvas.drawCircle(
      p,
      butcher.hitRadius,
      Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.16),
    );
    canvas.drawCircle(
      p,
      butcher.hitRadius,
      Paint()
        ..color = const Color(0xFFF87171).withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    canvas.drawOval(
      Rect.fromCenter(center: p.translate(0, 20), width: 34, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    final bp = p.translate(0, -bob);

    // Gömlek + kasap önlüğü
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: bp.translate(0, 4), width: 24, height: 22),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF0F766E),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: bp.translate(0, 7), width: 18, height: 17),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFF8FAFC),
    );

    // Havaya kaldırılmış KOCAMAN SARGILI EL!
    final handCenter = bp.translate(dir * 16, -12);
    canvas.drawLine(
      bp.translate(dir * 9, -2),
      handCenter,
      Paint()
        ..color = const Color(0xFF0F766E)
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
    // Kalın beyaz sargı bezi + kırmızı haç/yara bandı vurgusu
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: handCenter, width: 15, height: 17),
        const Radius.circular(7),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: handCenter, width: 15, height: 17),
        const Radius.circular(7),
      ),
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawLine(
      handCenter.translate(-3.5, 0),
      handCenter.translate(3.5, 0),
      Paint()
        ..color = const Color(0xFFEF4444)
        ..strokeWidth = 2.2,
    );
    canvas.drawLine(
      handCenter.translate(0, -3.5),
      handCenter.translate(0, 3.5),
      Paint()
        ..color = const Color(0xFFEF4444)
        ..strokeWidth = 2.2,
    );

    // Telaşlı kafa
    final head = bp.translate(0, -15);
    canvas.drawCircle(head, 10.2, Paint()..color = const Color(0xFFF3C5A2));
    canvas.drawArc(
      Rect.fromCircle(center: head, radius: 10.6),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF292524),
    );
    // Şaşkın-telaşlı gözler & açık ağız
    canvas.drawCircle(
      head.translate(-3.4, -1),
      1.6,
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      head.translate(3.4, -1),
      1.6,
      Paint()..color = Colors.black,
    );
    canvas.drawCircle(
      head.translate(0, 4.5),
      2.5,
      Paint()..color = const Color(0xFF7F1D1D),
    );
  }

  /// Tüm aktif Bayram Sabahı engellerinin renkli, dikkat çekici uyarı şeritleri!
  void _drawActiveBayramBanners(Canvas canvas) {
    final t = vm.elapsedTime;

    // 1) Acemi Kasap Elini Kesti
    final butcher = vm.activeAmateurButcher;
    if (butcher != null) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 118),
        title: 'ACEMİ KASAP ELİNİ KESTİ!',
        subtitle: butcher.phase == AmateurButcherPhase.warning
            ? 'Eli sargılı adam geliyor — simit çarpma! (-1 ♥)'
            : 'Ortadan geçiyor — çarparsan -1 ♥!',
        theme: ObstacleAlertTheme.bayramButcher,
        elapsedTime: t,
        width: 326,
        titleFontSize: 15.6,
      );
      return;
    }

    // 2) Kaçan Kurbanlık Koyun Sana Çarptı
    final sheep = vm.activeEscapedSheep;
    if (sheep != null) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 118),
        title: sheep.phase == EscapedSheepPhase.approaching
            ? 'KAÇAN KURBANLIK KOYUN!'
            : 'KAÇAN KURBANLIK KOYUN SANA ÇARPTI!',
        subtitle: sheep.phase == EscapedSheepPhase.approaching
            ? 'Tutun kaçtı! Sana doğru koşuyor!'
            : 'Nişangâhın bozuldu! (${sheep.dazeRemaining.toStringAsFixed(1)} sn)',
        theme: ObstacleAlertTheme.bayramSheep,
        elapsedTime: t,
        width: 344,
        titleFontSize: sheep.phase == EscapedSheepPhase.approaching
            ? 15.8
            : 13.0,
      );
      return;
    }

    // 3) Torpil Patlatan Çocuklar (sis!)
    final torpil = vm.activeTorpilSmoke;
    if (torpil != null) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 118),
        title: torpil.phase == TorpilSmokePhase.warning
            ? 'ÇOCUKLAR TORPİL ATTI!'
            : 'TORPİL PATLADI! SOKAK SİS OLDU!',
        subtitle: torpil.phase == TorpilSmokePhase.warning
            ? 'Fısss! Birazdan duman çıkacak...'
            : 'Duman yüzünden görüşün azaldı, nişan kayıyor!',
        theme: ObstacleAlertTheme.bayramTorpil,
        elapsedTime: t,
        width: 332,
        titleFontSize: 14.8,
      );
      return;
    }

    // 4) Bonus Baklava Tepsisi (+1 Can)
    final baklava = vm.activeBaklava;
    if (baklava != null && !baklava.caught) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 118),
        title: 'BAKLAVA TEPSİSİ GEÇİYOR!',
        subtitle: 'Simitle vur ve +1 Can kazan!',
        theme: ObstacleAlertTheme.bayramBaklava,
        elapsedTime: t,
        width: 304,
        titleFontSize: 15.8,
      );
    }
  }
}
