part of 'mahalle_maci_painter.dart';

/// Mahalle Maçı sahadaki futbol topu ve tüm hedef karakter çizimleri:
/// oynayan çocuklar, panter kaleciler, top getiren küçük çocuk, kenarda oturan
/// seyirci çocuklar, kapıdaki Bakkal Amca ve balkondaki Teyze!
extension MahalleMaciTargetsPainter on MahalleMaciPainter {
  void _drawMatchSoccerBall(Canvas canvas, MahalleMatchBall ball) {
    final pos = ball.position;
    canvas.drawOval(
      Rect.fromCenter(center: pos.translate(0, 8), width: 16, height: 6),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(ball.spinAngle);
    canvas.drawCircle(
      Offset.zero,
      8.5,
      Paint()..color = const Color(0xFFF8FAFC),
    );
    canvas.drawCircle(
      Offset.zero,
      8.5,
      Paint()
        ..color = const Color(0xFF1E293B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    // Klasik siyah-beyaz beşgen desen (markasız)
    canvas.drawCircle(
      Offset.zero,
      2.7,
      Paint()..color = const Color(0xFF1E293B),
    );
    for (var i = 0; i < 5; i++) {
      final a = i * 2 * pi / 5;
      canvas.drawCircle(
        Offset(cos(a) * 6.2, sin(a) * 6.2),
        1.7,
        Paint()..color = const Color(0xFF1E293B),
      );
    }
    canvas.restore();
  }

  void _drawTarget(
    Canvas canvas,
    MahalleTargetInstance t, {
    required bool isLocked,
  }) {
    final pos = t.position;
    final p = t.profile;
    final isWaiting = t.status == MahalleTargetStatus.waiting;
    final isServed = t.status == MahalleTargetStatus.served;

    // Nişan kilitlenme halkası
    if (isLocked && isWaiting) {
      final pulse = 1.0 + 0.08 * sin(vm.elapsedTime * 11.0);
      canvas.drawCircle(
        pos,
        t.hitRadius * pulse,
        Paint()..color = const Color(0xFF4ADE80).withValues(alpha: 0.24),
      );
      canvas.drawCircle(
        pos,
        t.hitRadius * pulse,
        Paint()
          ..color = const Color(0xFF22C55E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }

    // Zemin gölgesi
    final isBalcony = t.kind == MahalleTargetKind.balconyAuntie;
    if (!isBalcony) {
      canvas.drawOval(
        Rect.fromCenter(center: pos.translate(0, 17), width: 26, height: 9),
        Paint()..color = Colors.black.withValues(alpha: 0.28),
      );
    }

    final runBob = (t.isMoving && isWaiting)
        ? sin(t.animPhase * 1.5).abs() * 3.5
        : (isServed ? sin(t.animPhase * 2.0).abs() * 4.5 : 0.0);
    final scale = p.isChild
        ? (t.kind == MahalleTargetKind.ballRetriever ? 0.88 : 0.96)
        : 1.06;

    canvas.save();
    canvas.translate(pos.dx, pos.dy - runBob);
    canvas.scale(scale, scale);

    // Bacaklar & koşu adımı (balkon teyzesi hariç)
    if (!isBalcony) {
      final stride = t.isMoving && isWaiting
          ? sin(t.animPhase * 1.6) * 4.2
          : 0.0;
      final legPaint = Paint()
        ..color = p.skinColor
        ..strokeWidth = 4.2
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(-4, 7), Offset(-4 - stride, 16), legPaint);
      canvas.drawLine(Offset(4, 7), Offset(4 + stride, 16), legPaint);
      // Şort / pantolon
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-8, 2, 16, 9),
          const Radius.circular(3),
        ),
        Paint()..color = p.shortsColor,
      );
    }

    // Gövde (sade, armasız, markasız forma / gömlek / hırka)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-9.5, -10, 19, 15),
        const Radius.circular(5),
      ),
      Paint()..color = p.jerseyColor,
    );
    // Forma dikey/yatay sade şerit
    if (p.isChild) {
      canvas.drawRect(
        const Rect.fromLTWH(-9.5, -4, 19, 3.2),
        Paint()..color = p.accentColor.withValues(alpha: 0.9),
      );
    }
    // Bakkal önlüğü
    if (p.hasApron) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-7.5, -6, 15, 16),
          const Radius.circular(2.5),
        ),
        Paint()..color = const Color(0xFFF8FAFC),
      );
    }

    // Kollar (el sallama / kaleci eldiveni / isabet sevinci!)
    final armRaise = isServed
        ? -8.0
        : (isWaiting ? sin(t.animPhase) * 2.5 : 2.0);
    final armPaint = Paint()
      ..color = p.skinColor
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-9, -6), Offset(-14, -1 + armRaise), armPaint);
    canvas.drawLine(
      const Offset(9, -6),
      Offset(14, -1 - armRaise * 0.6),
      armPaint,
    );
    if (p.hasGloves) {
      canvas.drawCircle(
        Offset(-14, -1 + armRaise),
        3.6,
        Paint()..color = const Color(0xFFFEF08A),
      );
      canvas.drawCircle(
        Offset(14, -1 - armRaise * 0.6),
        3.6,
        Paint()..color = const Color(0xFFFEF08A),
      );
    }

    // Kafa & yüz
    canvas.drawCircle(const Offset(0, -17), 8.2, Paint()..color = p.skinColor);

    // Saç / başörtüsü / şapka
    if (p.hasHeadscarf) {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, -17.5), radius: 9.2),
        pi * 0.92,
        pi * 1.16,
        true,
        Paint()..color = p.accentColor,
      );
    } else if (p.hasCap) {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, -18), radius: 8.6),
        pi,
        pi,
        true,
        Paint()..color = p.jerseyColor,
      );
      canvas.drawRect(
        const Rect.fromLTWH(-2, -19.5, 12, 2.8),
        Paint()..color = const Color(0xFF1E293B),
      );
    } else {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, -18), radius: 8.4),
        pi * 0.95,
        pi * 1.1,
        true,
        Paint()..color = p.hairColor,
      );
    }

    // Gözler, bıyık ve ifade
    final eyePaint = Paint()..color = const Color(0xFF1C1917);
    canvas.drawCircle(const Offset(-2.8, -17.2), 1.2, eyePaint);
    canvas.drawCircle(const Offset(2.8, -17.2), 1.2, eyePaint);
    if (p.hasMustache) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4.5, -14.8, 9, 2.2),
          const Radius.circular(1.2),
        ),
        Paint()..color = p.hairColor,
      );
    }
    if (isServed) {
      // Mutlu gülümseme + elinde simit!
      canvas.drawArc(
        const Rect.fromLTWH(-3.5, -15.5, 7, 4.5),
        0,
        pi,
        false,
        Paint()
          ..color = const Color(0xFF7F1D1D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.drawCircle(
        const Offset(13, -8),
        5.5,
        Paint()
          ..color = const Color(0xFFD97706)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8,
      );
    }

    canvas.restore();

    // Sabır çubuğu (sabit, düz — mevcut bölümlerin stili!)
    if (isWaiting) {
      _drawFlatPatienceBar(
        canvas,
        Offset(pos.dx, pos.dy - 34),
        t.patienceRatio,
        urgent: t.isUrgent,
      );
    }

    // Konuşma balonu (seslendirme ile eş zamanlı!)
    if (t.speechTimer > 0 && t.speech.isNotEmpty) {
      _drawSpeechBubble(
        canvas,
        Offset(pos.dx, pos.dy - 40),
        t.speech,
        bgColor: isServed ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
        borderColor: isServed
            ? const Color(0xFF059669)
            : const Color(0xFFB45309),
      );
    }
  }
}
