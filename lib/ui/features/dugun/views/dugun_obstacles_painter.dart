part of 'dugun_painter.dart';

/// Köy Düğünü oyuncu, nişan kılavuzu, uçan simit ve 4 özel düğün engeli:
/// 1) Gelinin Kız Kardeşi (abartılı uzun saçlı ve aşırı makyajlı — çarparsan -1 can!)
/// 2) Damadın Yüksek Promilli Arkadaşları (çarpınca 3 sn nişangâh kayar)
/// 3) Damadın Amcası Alnına Para Yapıştırdı (görüş kapanır — aşağı kaydırarak kaldır)
/// 4) Pistten Alınmayan Çocuklar (halayın yanında koşup simidi havada kaparlar!)
extension DugunObstaclesPainter on DugunPainter {
  void _drawAimAndPlayer(Canvas canvas, DugunTargetInstance? lockedTarget) {
    final player = SharedThrowMechanics.playerPos;

    if (vm.isCharging && vm.phase == GamePhase.playing && !vm.isMoneyCovered) {
      AimGuidePainter.draw(
        canvas,
        playerPos: player,
        landingPoint: vm.predictedLandingPoint,
        aimAngle: vm.effectiveAimAngle,
        chargeValue: vm.effectiveChargeValue,
        aimAssist: vm.aimAssist,
        isLocked: lockedTarget != null || vm.isLockedOnBouquet,
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: vm.isDazed,
      );
    }

    final wobble = vm.activeTipsyFriends?.aimWobbleRadians ?? 0.0;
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

  void _drawFlyingSimit(Canvas canvas, DugunFlyingSimit simit) {
    final g = simit.groundPosition;
    final v = simit.visualPosition;
    canvas.drawOval(
      Rect.fromCenter(center: g, width: 22, height: 8),
      Paint()..color = Colors.black.withValues(alpha: 0.26),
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

  /// ENGEL 1 — GELİNİN KIZ KARDEŞİ:
  /// Abartılı derecede upuzun, kabarık ve yere kadar uzanan saç + aşırı abartılı makyaj!
  void _drawBrideSister(Canvas canvas, BrideSisterEvent sister) {
    final laneY = sister.laneY;
    final pulse = 0.55 + 0.45 * sin(vm.elapsedTime * 11.0);

    // Geçiş şeridi ön uyarısı (fuşya kesikli çizgi)
    _drawDashedLine(
      canvas,
      Offset(12, laneY),
      Offset(SharedThrowMechanics.worldWidth - 12, laneY),
      Paint()
        ..color = const Color(0xFFEC4899).withValues(alpha: 0.55 + 0.35 * pulse)
        ..strokeWidth = 3.0,
    );

    if (sister.phase == BrideSisterPhase.warning) {
      final edgeX = sister.fromLeft
          ? 34.0
          : SharedThrowMechanics.worldWidth - 34.0;
      canvas.drawCircle(
        Offset(edgeX, laneY),
        18,
        Paint()..color = const Color(0xFFEC4899).withValues(alpha: 0.85),
      );
      _drawText(
        canvas,
        sister.fromLeft ? '➜' : '⬅',
        Offset(edgeX, laneY),
        fontSize: 18,
        color: const Color(0xFFFEF08A),
        bold: true,
      );
      return;
    }

    final p = sister.position;
    final dir = sister.fromLeft ? 1.0 : -1.0;
    final sway = sin(sister.walkPhase) * 3.0;
    final hairWave = sin(sister.walkPhase * 1.4) * 5.0;

    // Tehlike yarıçapı halkası
    canvas.drawCircle(
      p,
      sister.hitRadius,
      Paint()..color = const Color(0xFFEC4899).withValues(alpha: 0.18),
    );
    canvas.drawCircle(
      p,
      sister.hitRadius,
      Paint()
        ..color = const Color(0xFFF472B6).withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Gölge
    canvas.drawOval(
      Rect.fromCenter(center: p.translate(0, 22), width: 42, height: 12),
      Paint()..color = Colors.black.withValues(alpha: 0.32),
    );

    // 1) ABARTILI DERECE UPUZUN, YERE KADAR SÜRÜNEN DALGALI SAÇ!
    // Arkadan omuzları ve elbiseyi geçip neredeyse yere değen dev saç akışı
    final backHair = Path()
      ..moveTo(p.dx - 16, p.dy - 26)
      ..quadraticBezierTo(
        p.dx - dir * 28,
        p.dy - 8 + hairWave * 0.5,
        p.dx - dir * 34 + hairWave,
        p.dy + 22,
      )
      ..quadraticBezierTo(
        p.dx - dir * 18,
        p.dy + 28,
        p.dx + dir * 14,
        p.dy + 22,
      )
      ..quadraticBezierTo(p.dx + dir * 22, p.dy + 2, p.dx + 15, p.dy - 24)
      ..close();
    canvas.drawPath(backHair, Paint()..color = const Color(0xFF1C1018));
    // Parlak maşalı saç bukle dalgaları
    for (var i = 0; i < 4; i++) {
      final cy = p.dy - 10.0 + i * 9.0;
      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(p.dx - dir * (16 + i * 3.5) + hairWave * 0.5, cy),
          width: 14,
          height: 10,
        ),
        0,
        pi,
        false,
        Paint()
          ..color = const Color(0xFF581C87).withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // 2) Simli fuşya abiye elbise + abartılı kabarık omuzlar
    final gown = Path()
      ..moveTo(p.dx - 12, p.dy - 6 + sway * 0.3)
      ..lineTo(p.dx + 12, p.dy - 6 + sway * 0.3)
      ..lineTo(p.dx + 18, p.dy + 20)
      ..lineTo(p.dx - 18, p.dy + 20)
      ..close();
    canvas.drawPath(gown, Paint()..color = const Color(0xFFDB2777));
    canvas.drawPath(
      gown,
      Paint()
        ..color = const Color(0xFFFDF2F8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    // Kabarık simli omuzlar
    canvas.drawCircle(
      p.translate(-13, -3),
      6.5,
      Paint()..color = const Color(0xFFEC4899),
    );
    canvas.drawCircle(
      p.translate(13, -3),
      6.5,
      Paint()..color = const Color(0xFFEC4899),
    );
    // Elbise üstü parıltılar
    for (final sp in [
      const Offset(-5, 3),
      const Offset(4, 7),
      const Offset(-2, 13),
      const Offset(7, 15),
    ]) {
      canvas.drawCircle(p + sp, 1.5, Paint()..color = const Color(0xFFFEF08A));
    }

    // 3) Kafa & ABARTILI KABARIK KULE TOPUZ + SAÇ SPREYİ PARILTISI!
    final head = p.translate(0, -17 + sway * 0.3);
    // Dev krepe / kule topuz (başın üstünde yükselen görkemli saç!)
    canvas.drawOval(
      Rect.fromCenter(center: head.translate(0, -14), width: 32, height: 24),
      Paint()..color = const Color(0xFF1C1018),
    );
    canvas.drawOval(
      Rect.fromCenter(center: head.translate(0, -23), width: 22, height: 15),
      Paint()..color = const Color(0xFF2D1626),
    );
    // Dev taşlı taç & parlayan tokalar
    final tiara = Path()
      ..moveTo(head.dx - 10, head.dy - 14)
      ..lineTo(head.dx - 5, head.dy - 22)
      ..lineTo(head.dx, head.dy - 17)
      ..lineTo(head.dx + 5, head.dy - 22)
      ..lineTo(head.dx + 10, head.dy - 14)
      ..close();
    canvas.drawPath(tiara, Paint()..color = const Color(0xFFFACC15));
    canvas.drawCircle(
      head.translate(0, -18),
      2.3,
      Paint()..color = const Color(0xFFEC4899),
    );

    // Yüz (kalın fondötenli porselen ton)
    canvas.drawCircle(head, 12.0, Paint()..color = const Color(0xFFFDE4D0));

    // 4) AŞIRI ABARTILI MAKYAJ:
    // Dev canlı pembe allık daireleri
    canvas.drawCircle(
      head.translate(-7.2, 2.2),
      4.4,
      Paint()..color = const Color(0xFFFF2A85).withValues(alpha: 0.72),
    );
    canvas.drawCircle(
      head.translate(7.2, 2.2),
      4.4,
      Paint()..color = const Color(0xFFFF2A85).withValues(alpha: 0.72),
    );
    // Parlak elektrik mavisi & mor kalın göz farı (kanatlı)
    canvas.drawOval(
      Rect.fromCenter(
        center: head.translate(-4.6, -2.5),
        width: 8.5,
        height: 5.5,
      ),
      Paint()..color = const Color(0xFF06B6D4),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: head.translate(4.6, -2.5),
        width: 8.5,
        height: 5.5,
      ),
      Paint()..color = const Color(0xFF06B6D4),
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: head.translate(-4.6, -3.5),
        width: 9.0,
        height: 5.0,
      ),
      pi,
      pi,
      false,
      Paint()
        ..color = const Color(0xFF9333EA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawArc(
      Rect.fromCenter(
        center: head.translate(4.6, -3.5),
        width: 9.0,
        height: 5.0,
      ),
      pi,
      pi,
      false,
      Paint()
        ..color = const Color(0xFF9333EA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    // Göz bebekleri + kocaman takma kirpikler!
    final lashPaint = Paint()
      ..color = Colors.black
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (final side in [-1.0, 1.0]) {
      final ex = head.dx + side * 4.4;
      final ey = head.dy - 1.8;
      canvas.drawCircle(Offset(ex, ey), 1.7, Paint()..color = Colors.black);
      canvas.drawLine(
        Offset(ex - 2, ey - 2),
        Offset(ex - 4, ey - 6),
        lashPaint,
      );
      canvas.drawLine(Offset(ex, ey - 2), Offset(ex, ey - 6.5), lashPaint);
      canvas.drawLine(
        Offset(ex + 2, ey - 2),
        Offset(ex + 4, ey - 6),
        lashPaint,
      );
    }
    // Abartılı kalın parlak kırmızı rujlu dudaklar!
    canvas.drawOval(
      Rect.fromCenter(center: head.translate(0, 6.2), width: 10.5, height: 5.2),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawCircle(
      head.translate(2.0, 5.2),
      1.3,
      Paint()..color = Colors.white.withValues(alpha: 0.8),
    );
  }

  /// ENGEL 2 — DAMADIN YÜKSEK PROMİLLİ ARKADAŞLARI:
  /// Yalpalayarak gelip omuz atan iki arkadaş + baş dönmesi yıldızları.
  void _drawTipsyFriends(Canvas canvas, TipsyFriendsEvent ev) {
    final t = vm.elapsedTime;
    final p = ev.position;
    final sway = sin(t * 9.5) * 0.24;

    void drawTipsyGuy(Offset pos, Color suit, double tilt) {
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(tilt);

      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 18), width: 26, height: 9),
        Paint()..color = Colors.black.withValues(alpha: 0.26),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-11, -6, 22, 22),
          const Radius.circular(6),
        ),
        Paint()..color = suit,
      );
      // Gevşemiş yamuk kravat
      canvas.drawLine(
        const Offset(0, -5),
        const Offset(5, 8),
        Paint()
          ..color = const Color(0xFFEF4444)
          ..strokeWidth = 2.6,
      );
      // Kafa + kızarmış yanaklar + baş dönmesi gözleri
      canvas.drawCircle(
        const Offset(0, -14),
        9.5,
        Paint()..color = const Color(0xFFF3C5A2),
      );
      canvas.drawCircle(
        const Offset(-4.5, -12),
        2.8,
        Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.55),
      );
      canvas.drawCircle(
        const Offset(4.5, -12),
        2.8,
        Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.55),
      );
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, -14), radius: 9.8),
        pi,
        pi,
        true,
        Paint()..color = const Color(0xFF1F2937),
      );
      canvas.restore();
    }

    // İki kol kola yalpalayan arkadaş
    drawTipsyGuy(p.translate(-12, 0), const Color(0xFF4C1D95), sway);
    drawTipsyGuy(p.translate(12, 3), const Color(0xFF1E3A8A), -sway * 0.9);

    // Hık / baş dönmesi baloncukları
    _drawText(
      canvas,
      'Hık!',
      p.translate(0, -34 + sin(t * 7) * 3),
      fontSize: 10.5,
      color: const Color(0xFFFEF08A),
      bold: true,
      outlineColor: const Color(0xFF3B0764),
    );

    // Çarpma sonrası kahramanın başı etrafında dönen yıldızlar
    if (ev.phase == TipsyFriendsPhase.bumped) {
      final head = SharedThrowMechanics.playerPos.translate(0, -44);
      for (var i = 0; i < 4; i++) {
        final ang = t * 6.0 + i * pi / 2;
        final sp = head.translate(cos(ang) * 24, sin(ang) * 8);
        _drawText(
          canvas,
          '★',
          sp,
          fontSize: 13,
          color: const Color(0xFFFDE047),
          bold: true,
        );
      }
    }
  }

  /// ENGEL 3 — DAMADIN AMCASI ALNINA PARA YAPIŞTIRDI:
  /// Stilize yeşil-altın düğün paraları ekranı kaplar; aşağı kaydırarak kaldırılır!
  void _drawUncleMoney(Canvas canvas, UncleMoneyEvent ev) {
    if (ev.phase == UncleMoneyPhase.warning) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 290),
        title: 'DAMADIN AMCASI GELİYOR!',
        subtitle: 'Alnına para yapıştıracak, hazır ol!',
        theme: ObstacleAlertTheme.uncleMoney,
        elapsedTime: vm.elapsedTime,
        width: 306,
      );
      return;
    }

    final dy = ev.swipeOffsetY;
    canvas.save();
    canvas.translate(0, dy);

    // Hafif koyu perde
    canvas.drawRect(
      const Rect.fromLTWH(0, 72, SharedThrowMechanics.worldWidth, 490),
      Paint()..color = const Color(0xFF022C22).withValues(alpha: 0.42),
    );

    // Ekrana çapraz yapıştırılmış stilize düğün paraları (gerçek para taklidi değildir!)
    const bills = [
      (pos: Offset(108, 220), rot: -0.22, label: 'DÜĞÜN'),
      (pos: Offset(282, 232), rot: 0.18, label: 'DESTE'),
      (pos: Offset(195, 286), rot: -0.06, label: 'DÜĞÜN PARASI'),
      (pos: Offset(112, 360), rot: 0.15, label: 'ŞABAŞ'),
      (pos: Offset(276, 368), rot: -0.17, label: 'DÜĞÜN'),
      (pos: Offset(195, 428), rot: 0.05, label: 'DESTE'),
    ];

    for (final b in bills) {
      canvas.save();
      canvas.translate(b.pos.dx, b.pos.dy);
      canvas.rotate(b.rot);
      final rect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-78, -36, 156, 72),
        const Radius.circular(10),
      );
      canvas.drawRRect(
        rect.shift(const Offset(0, 4)),
        Paint()..color = Colors.black.withValues(alpha: 0.34),
      );
      canvas.drawRRect(rect, Paint()..color = const Color(0xFF059669));
      canvas.drawRRect(
        rect.deflate(6),
        Paint()
          ..color = const Color(0xFFFACC15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      canvas.drawCircle(
        Offset.zero,
        18,
        Paint()..color = const Color(0xFF047857),
      );
      _drawText(
        canvas,
        '₺',
        const Offset(0, -4),
        fontSize: 22,
        color: const Color(0xFFFEF08A),
        bold: true,
      );
      _drawText(
        canvas,
        b.label,
        const Offset(0, 21),
        fontSize: 9.0,
        color: const Color(0xFFD1FAE5),
        bold: true,
      );
      canvas.restore();
    }

    // Renkli uyarı pankartı + aşağı kaydır ipucu
    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 326),
      title: 'ALNINA PARA YAPIŞTIRDI!',
      subtitle: 'Damadın amcası görüşünü kapattı! ↓ Aşağı kaydır',
      theme: ObstacleAlertTheme.uncleMoney,
      elapsedTime: vm.elapsedTime,
      width: 334,
      height: 60,
      titleFontSize: 16.0,
      subtitleFontSize: 10.2,
    );

    canvas.restore();
  }

  /// ENGEL 4 — PİSTTEN ALINMAYAN ÇOCUKLAR:
  /// Halayın yanında koşan 2 afacan; atılan simidi havada kapıp kaçarlar!
  void _drawRunawayKids(Canvas canvas, RunawayKidsEvent kids) {
    final t = vm.elapsedTime;
    final k1 = kids.position;
    final k2 = Offset(
      kids.position.dx - kids.dirX * 26.0,
      kids.position.dy + 6.0,
    );

    void drawKid(Offset p, Color shirt, bool holdingSimit) {
      final jump = sin(kids.runPhase * 1.4).abs() * 3.0;
      final kp = p.translate(0, -jump);

      canvas.drawOval(
        Rect.fromCenter(center: p.translate(0, 12), width: 20, height: 7),
        Paint()..color = Colors.black.withValues(alpha: 0.25),
      );
      // Gövde
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: kp.translate(0, 3), width: 16, height: 15),
          const Radius.circular(5),
        ),
        Paint()..color = shirt,
      );
      // Havaya kalkmış simit kapma kolları
      final armPaint = Paint()
        ..color = const Color(0xFFF6CBB0)
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(kp.translate(-7, -1), kp.translate(-12, -13), armPaint);
      canvas.drawLine(kp.translate(7, -1), kp.translate(12, -13), armPaint);
      // Kafa
      canvas.drawCircle(
        kp.translate(0, -10),
        7.8,
        Paint()..color = const Color(0xFFF6CBB0),
      );
      canvas.drawArc(
        Rect.fromCircle(center: kp.translate(0, -10), radius: 8.0),
        pi,
        pi,
        true,
        Paint()..color = const Color(0xFF292524),
      );
      canvas.drawCircle(
        kp.translate(-2.5, -10),
        1.2,
        Paint()..color = Colors.black,
      );
      canvas.drawCircle(
        kp.translate(2.5, -10),
        1.2,
        Paint()..color = Colors.black,
      );

      if (holdingSimit) {
        _drawSimitIcon(canvas, kp.translate(0, -23), 7.5, t * 6.0);
      }
    }

    if (kids.phase == RunawayKidsPhase.roaming) {
      canvas.drawCircle(
        k1,
        kids.interceptRadius,
        Paint()..color = const Color(0xFFF97316).withValues(alpha: 0.14),
      );
      canvas.drawCircle(
        k1,
        kids.interceptRadius,
        Paint()
          ..color = const Color(0xFFFB923C).withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    drawKid(k2, const Color(0xFF0EA5E9), false);
    drawKid(
      k1,
      const Color(0xFFF97316),
      kids.phase == RunawayKidsPhase.snatched,
    );
  }

  /// Tüm aktif engellerin renkli, dikkat çekici üst/orta uyarı şeritleri
  /// (Hamam "SABUNA BASTIN!" tasarım diliyle, her engel kendi benzersiz renginde!)
  void _drawActiveObstacleBanners(Canvas canvas) {
    final t = vm.elapsedTime;

    // 1) Gelinin Kız Kardeşi
    final sister = vm.activeBrideSister;
    if (sister != null) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 118),
        title: sister.phase == BrideSisterPhase.warning
            ? 'GELİNİN KIZ KARDEŞİ GELİYOR!'
            : 'GELİNİN KIZ KARDEŞİ PİSTTE!',
        subtitle: sister.phase == BrideSisterPhase.warning
            ? 'Abartılı saçına & makyajına simit çarpma! (-1 ♥)'
            : 'Yoldan geçmesini bekle — çarparsan -1 ♥',
        theme: ObstacleAlertTheme.brideSister,
        elapsedTime: t,
        width: 326,
        titleFontSize: 15.2,
      );
      return;
    }

    // 2) Damadın Yüksek Promilli Arkadaşları
    final tipsy = vm.activeTipsyFriends;
    if (tipsy != null) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 118),
        title: tipsy.phase == TipsyFriendsPhase.approaching
            ? 'DAMADIN ARKADAŞLARI GELİYOR!'
            : 'YÜKSEK PROMİLLİ OMUZ!',
        subtitle: tipsy.phase == TipsyFriendsPhase.approaching
            ? 'Yalpalayarak yaklaşıyorlar, dikkat!'
            : 'Nişangâhın kayıyor! (${tipsy.dazeRemaining.toStringAsFixed(1)} sn)',
        theme: ObstacleAlertTheme.tipsyFriends,
        elapsedTime: t,
        width: 326,
        titleFontSize: 15.2,
      );
      return;
    }

    // 3) Pistten Alınmayan Çocuklar
    final kids = vm.activeRunawayKids;
    if (kids != null) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 118),
        title: kids.phase == RunawayKidsPhase.snatched
            ? 'PİSTTEN ALINMAYAN ÇOCUKLAR SİMİDİ KAPTI!'
            : 'PİSTTE KOŞAN ÇOCUKLAR VAR!',
        subtitle: kids.phase == RunawayKidsPhase.snatched
            ? 'Halayın yanından kapıp kaçtılar!'
            : 'Üstlerinden atarsan simidi havada kaparlar!',
        theme: ObstacleAlertTheme.runawayKids,
        elapsedTime: t,
        width: 344,
        titleFontSize: kids.phase == RunawayKidsPhase.snatched ? 12.6 : 15.2,
      );
      return;
    }

    // 4) Bonus Gelin Çiçeği (+1 Can)
    final bouquet = vm.activeBouquet;
    if (bouquet != null && !bouquet.caught) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 118),
        title: 'GELİN ÇİÇEĞİ HAVADA!',
        subtitle: 'Simitle isabet ettir ve +1 Can kazan!',
        theme: ObstacleAlertTheme.brideBouquet,
        elapsedTime: t,
        width: 304,
        titleFontSize: 15.8,
      );
    }
  }
}
