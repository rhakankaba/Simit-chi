part of 'piknik_painter.dart';

/// Göl Kenarı Pikniği hedefleri ve yardımcı karakter çizimleri:
/// Mangaldaki enişte, örtüdeki teyze ve sofradaki misafirler, hamakta sallanan dayı,
/// ortada top oynayan çocuklar, semaverci genç çocuk ve gölde süzülen +1 can karpuzu.
extension PiknikTargetsPainter on PiknikPainter {
  /// Alt alta iki ağaç (üst ağaç & alt ağaç) arasında sağa sola salınan hamak bezi ve ipleri.
  void _drawHammockSling(Canvas canvas, PiknikTargetInstance? uncle) {
    final top = PiknikLayout.hammockTopPost.translate(0, 4);
    final bot = PiknikLayout.hammockBottomPost.translate(0, -4);
    final mid = uncle?.position ?? PiknikLayout.hammockCenter;
    final swingX = mid.dx - PiknikLayout.hammockCenter.dx;

    // Gölge (salınımla birlikte sağa sola kayar)
    canvas.drawOval(
      Rect.fromCenter(center: mid.translate(0, 22), width: 32, height: 14),
      Paint()..color = Colors.black.withValues(alpha: 0.16),
    );

    // Üst ve alt ağaç gövdesinden salınan hamağa eğimli ipler
    final ropePaint = Paint()
      ..color = const Color(0xFF78350F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    final topRope = Path()
      ..moveTo(top.dx, top.dy)
      ..quadraticBezierTo(
        top.dx + swingX * 0.45,
        (top.dy + mid.dy) * 0.5,
        mid.dx,
        mid.dy - 20,
      );
    final botRope = Path()
      ..moveTo(bot.dx, bot.dy)
      ..quadraticBezierTo(
        bot.dx + swingX * 0.45,
        (bot.dy + mid.dy) * 0.5,
        mid.dx,
        mid.dy + 20,
      );
    canvas.drawPath(topRope, ropePaint);
    canvas.drawPath(botRope, ropePaint);

    // Dikey uzanan kumaş hamak bezi (dayı içinde uzanarak sağa sola sallanır)
    final sling = Path()
      ..moveTo(mid.dx, mid.dy - 22)
      ..quadraticBezierTo(mid.dx - 16, mid.dy, mid.dx, mid.dy + 22)
      ..quadraticBezierTo(mid.dx + 16, mid.dy, mid.dx, mid.dy - 22)
      ..close();
    canvas.drawPath(sling, Paint()..color = const Color(0xFFFEF3C7));
    canvas.drawPath(
      sling,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  /// Seviye 5+'da göle çok yakın kıyıda semaver yakan genç çocuk.
  /// Karpuz göle kaçtığında şaşırıp ellerini kaldırır; gölde karpuz yokken yanında karpuz bekler.
  void _drawSemaverciBoy(Canvas canvas) {
    final p = PiknikLayout.semaverBoyPos;
    final melon = vm.activeWatermelon;
    final panicked = melon != null && !melon.rescued;
    final sway =
        sin(vm.elapsedTime * (panicked ? 10.0 : 3.0)) * (panicked ? 2.4 : 1.4);

    // Gölde karpuz yokken çocuğun yanında kıyı kenarında bekleyen karpuz
    if (melon == null) {
      final shoreMelon = p.translate(-18, 6);
      canvas.drawOval(
        Rect.fromCenter(center: shoreMelon, width: 18, height: 14),
        Paint()..color = const Color(0xFF15803D),
      );
      canvas.drawOval(
        Rect.fromCenter(center: shoreMelon, width: 10, height: 12),
        Paint()
          ..color = const Color(0xFF86EFAC)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    canvas.drawOval(
      Rect.fromCenter(center: p.translate(0, 15), width: 26, height: 9),
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );
    // Gövde (sade tişört)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: p.translate(0, 3 + sway * 0.25),
          width: 19,
          height: 21,
        ),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF0284C7),
    );
    // Kollar: karpuz kaçtıysa iki kol havada, değilse semavere uzanıyor
    final armPaint = Paint()
      ..color = const Color(0xFFF3C5A2)
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round;
    if (panicked) {
      canvas.drawLine(
        p.translate(-8, -1),
        p.translate(-16, -12 + sway),
        armPaint,
      );
      canvas.drawLine(
        p.translate(8, -1),
        p.translate(16, -12 - sway),
        armPaint,
      );
    } else {
      canvas.drawLine(p.translate(8, 2), p.translate(18, 5 + sway), armPaint);
    }
    // Baş
    canvas.drawCircle(
      p.translate(0, -10),
      7.8,
      Paint()..color = const Color(0xFFF3C5A2),
    );
    canvas.drawArc(
      Rect.fromCenter(center: p.translate(0, -12), width: 16, height: 10),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF292524),
    );

    if (panicked && melon.dropProgress < 1.0) {
      _drawSpeechBubble(
        canvas,
        p.translate(-18, -32),
        'Eyvah, karpuz kaçtı!',
        1.0,
      );
    }
  }

  /// Gölde sağa/sola süzülen +1 CAN karpuzu!
  void _drawLakeWatermelon(
    Canvas canvas,
    LakeWatermelonEvent m, {
    required bool isLocked,
  }) {
    final p = m.position;
    final alpha = m.rescued ? (m.rescueAnimTimer / 0.85).clamp(0.0, 1.0) : 1.0;

    canvas.save();
    canvas.translate(p.dx, p.dy);

    // Su dalga halkası
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 7), width: 42, height: 12),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.52 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    if (isLocked && !m.rescued) {
      canvas.drawCircle(
        Offset.zero,
        m.hitRadius,
        Paint()
          ..color = const Color(0xFF4ADE80).withValues(alpha: 0.26)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        Offset.zero,
        m.hitRadius,
        Paint()
          ..color = const Color(0xFF4ADE80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Koyu yeşil çizgili karpuz
    final melonRect = Rect.fromCenter(
      center: Offset.zero,
      width: 32,
      height: 24,
    );
    canvas.drawOval(
      melonRect,
      Paint()..color = const Color(0xFF15803D).withValues(alpha: alpha),
    );
    // Açık yeşil çizgiler
    final stripePaint = Paint()
      ..color = const Color(0xFF86EFAC).withValues(alpha: 0.8 * alpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;
    canvas.drawArc(
      Rect.fromCenter(center: Offset.zero, width: 18, height: 22),
      -pi * 0.42,
      pi * 0.84,
      false,
      stripePaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset.zero, width: 18, height: 22),
      pi * 0.58,
      pi * 0.84,
      false,
      stripePaint,
    );
    canvas.drawOval(
      melonRect,
      Paint()
        ..color = const Color(0xFF14532D).withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Üstte parlak "+1 ♥" rozeti
    if (!m.rescued) {
      final pulse = 1.0 + sin(vm.elapsedTime * 7.5) * 0.1;
      canvas.save();
      canvas.translate(0, -21);
      canvas.scale(pulse, pulse);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 42, height: 15),
          const Radius.circular(7),
        ),
        Paint()..color = const Color(0xFFDC2626),
      );
      _drawText(
        canvas,
        '+1 ♥',
        Offset.zero,
        fontSize: 9.2,
        color: Colors.white,
        bold: true,
      );
      canvas.restore();
    }

    canvas.restore();
  }

  void _drawTarget(
    Canvas canvas,
    PiknikTargetInstance t, {
    required bool isLocked,
  }) {
    final p = t.position;
    final bob = sin(t.animPhase) * (t.isMoving ? 2.2 : 1.1);
    final prof = t.profile;

    canvas.save();
    canvas.translate(p.dx, p.dy);

    // Kilitli hedef halkası (nişan yardımı)
    if (isLocked && t.status == PiknikTargetStatus.waiting) {
      canvas.drawCircle(
        Offset.zero,
        t.hitRadius,
        Paint()..color = const Color(0xFF4ADE80).withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        Offset.zero,
        t.hitRadius,
        Paint()
          ..color = const Color(0xFF4ADE80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Zemin gölgesi (hamak hariç)
    if (t.kind != PiknikTargetKind.hammockUncle) {
      canvas.drawOval(
        Rect.fromCenter(
          center: const Offset(0, 18),
          width: prof.isChild ? 26 : 34,
          height: 10,
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.25),
      );
    }

    final scale = prof.isChild ? 0.84 : 1.0;
    canvas.save();
    canvas.scale(scale, scale);

    if (t.kind == PiknikTargetKind.hammockUncle) {
      final tilt =
          ((t.position.dx - PiknikLayout.hammockCenter.dx) /
              PiknikLayout.hammockSwingRangeX) *
          0.18;
      _drawHammockUncleBody(canvas, prof, bob, tilt);
    } else {
      _drawStandingOrSeatedPerson(canvas, t, prof, bob);
    }

    // Top oynayan çocuğun ayağında zıplayan futbol topu
    if (t.kind == PiknikTargetKind.playingChild) {
      final ballX = t.moveDirX * 16.0;
      final ballY = 14.0 - sin(t.animPhase * 2.8).abs() * 5.0;
      canvas.drawCircle(
        Offset(ballX, ballY),
        5.6,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        Offset(ballX, ballY),
        5.6,
        Paint()
          ..color = const Color(0xFF1F2937)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
      canvas.drawCircle(
        Offset(ballX, ballY),
        2.0,
        Paint()..color = const Color(0xFF1F2937),
      );
    }

    canvas.restore();

    // Sabır çubuğu (yalnızca beklerken)
    if (t.status == PiknikTargetStatus.waiting) {
      final barW = 36.0;
      final barY = -28.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(0, barY), width: barW, height: 5.5),
          const Radius.circular(3),
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.55),
      );
      final ratio = t.patienceRatio;
      final barColor = ratio > 0.55
          ? const Color(0xFF4ADE80)
          : (ratio > 0.30 ? const Color(0xFFFACC15) : const Color(0xFFEF4444));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(-barW / 2 + 1, barY - 2, (barW - 2) * ratio, 3.8),
          const Radius.circular(2),
        ),
        Paint()..color = barColor,
      );
    }

    canvas.restore();

    // Konuşma balonu
    if (t.speechTimer > 0 && t.speech.isNotEmpty) {
      _drawSpeechBubble(
        canvas,
        Offset(p.dx, p.dy - 44),
        t.speech,
        t.speechTimer,
      );
    }
  }

  /// Çizgili pijamalı hamakta uzanan dayı (alt alta iki ağaç arasında sağa sola salınır).
  void _drawHammockUncleBody(
    Canvas canvas,
    PiknikCharacterProfile prof,
    double bob,
    double swingTilt,
  ) {
    canvas.save();
    canvas.rotate(swingTilt);

    // Çizgili pijama gövde (dikey hamak boyunca uzanmış!)
    final body = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, 4 + bob * 0.3), width: 16, height: 28),
      const Radius.circular(7),
    );
    canvas.drawRRect(body, Paint()..color = prof.shirtColor);
    for (var sy = -6.0; sy <= 14.0; sy += 5.5) {
      canvas.drawLine(
        Offset(-7, sy + bob * 0.3),
        Offset(7, sy + bob * 0.3),
        Paint()
          ..color = prof.accentColor
          ..strokeWidth = 2.0,
      );
    }
    canvas.drawRRect(
      body,
      Paint()
        ..color = const Color(0xFF1E3A8A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Baş (üst yastıkta)
    final head = Offset(0, -13 + bob * 0.3);
    canvas.drawCircle(head, 8.2, Paint()..color = prof.skinColor);
    canvas.drawArc(
      Rect.fromCenter(center: head.translate(0, -2), width: 16.5, height: 10),
      pi,
      pi,
      true,
      Paint()..color = prof.hairColor,
    );
    // Bıyık
    canvas.drawLine(
      head.translate(-4, 2.5),
      head.translate(4, 2.5),
      Paint()
        ..color = const Color(0xFF4B5563)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  void _drawStandingOrSeatedPerson(
    Canvas canvas,
    PiknikTargetInstance t,
    PiknikCharacterProfile prof,
    double bob,
  ) {
    final outline = Paint()
      ..color = const Color(0xFF1C1917)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    // Gövde / kıyafet
    final torso = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(0, 4 + bob * 0.4), width: 24, height: 24),
      const Radius.circular(8),
    );
    canvas.drawRRect(torso, Paint()..color = prof.shirtColor);
    canvas.drawRRect(torso, outline);

    // Atletli mangalcı enişte omuz detayı + mangal maşası
    if (prof.isTankTop) {
      canvas.drawCircle(
        Offset(-11, -3 + bob * 0.4),
        4.5,
        Paint()..color = prof.skinColor,
      );
      canvas.drawCircle(
        Offset(11, -3 + bob * 0.4),
        4.5,
        Paint()..color = prof.skinColor,
      );
      // Mangal maşası (sağ elde)
      canvas.drawLine(
        Offset(11, 2 + bob * 0.4),
        Offset(22, 8 + bob * 0.4),
        Paint()
          ..color = const Color(0xFF64748B)
          ..strokeWidth = 2.0,
      );
    }

    // Çocuklu anne (kucağında minik bebek)
    if (prof.hasBabyOnLap) {
      canvas.drawCircle(
        Offset(5, 8 + bob * 0.4),
        5.2,
        Paint()..color = const Color(0xFFFDE68A),
      );
      canvas.drawCircle(
        Offset(5, 2 + bob * 0.4),
        4.0,
        Paint()..color = prof.skinColor,
      );
    }

    // Kafa
    final headCenter = Offset(0, -12 + bob * 0.4);
    canvas.drawCircle(headCenter, 9.2, Paint()..color = prof.skinColor);
    canvas.drawCircle(headCenter, 9.2, outline);

    // Başörtüsü veya saç
    if (prof.hasHeadscarf) {
      final scarf = Path()
        ..addArc(
          Rect.fromCenter(
            center: headCenter.translate(0, -1),
            width: 20,
            height: 20,
          ),
          pi * 0.85,
          pi * 1.3,
        )
        ..close();
      canvas.drawPath(scarf, Paint()..color = prof.accentColor);
      canvas.drawPath(scarf, outline);
    } else {
      canvas.drawArc(
        Rect.fromCenter(
          center: headCenter.translate(0, -3),
          width: 18,
          height: 11,
        ),
        pi,
        pi,
        true,
        Paint()..color = prof.hairColor,
      );
    }

    // Gözler
    canvas.drawCircle(
      headCenter.translate(-3.0, -1.0),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      headCenter.translate(3.0, -1.0),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );

    // Bıyık
    if (prof.hasMustache) {
      canvas.drawLine(
        headCenter.translate(-4.5, 3.2),
        headCenter.translate(4.5, 3.2),
        Paint()
          ..color = prof.hairColor
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Gülümseme (servis edilince)
    if (t.status == PiknikTargetStatus.served) {
      canvas.drawArc(
        Rect.fromCenter(
          center: headCenter.translate(0, 3.5),
          width: 7,
          height: 5,
        ),
        0.1,
        pi - 0.2,
        false,
        Paint()
          ..color = const Color(0xFF991B1B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }
}
