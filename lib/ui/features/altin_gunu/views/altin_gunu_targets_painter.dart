part of 'altin_gunu_painter.dart';

/// Altın Günü hedefleri ve çocukları:
/// - Ev sahibi, masa/koltuk teyzeleri, bastonlu kayınvalide, telefonlu genç kadın
/// - Ortada şık ve neşeli biçimde göbek atan teyzeler (hareketli hedef)
/// - Seviye 9–10'da göbek atan teyzelerle oynayan simit kapan çocuklar
extension AltinGunuTargetsPainter on AltinGunuPainter {
  void _drawTarget(
    Canvas canvas,
    AltinGunuTargetInstance t, {
    required bool isLocked,
  }) {
    final pos = t.position;
    final prof = t.profile;
    final isDancing = t.kind == AltinGunuTargetKind.dancingTeyze;
    final isMotherInLaw = t.kind == AltinGunuTargetKind.motherInLaw;
    final bob = isDancing
        ? sin(t.dancePhase * 2.2).abs() * 3.0
        : sin(t.animPhase) * 1.4;

    // 1. Zemin gölgesi ve nişan kilit halkası
    canvas.drawOval(
      Rect.fromCenter(center: pos.translate(0, 18), width: 32, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    if (t.status == AltinGunuTargetStatus.waiting) {
      canvas.drawCircle(
        pos,
        t.hitRadius * 0.80,
        Paint()
          ..color = isLocked
              ? const Color(0xFF4ADE80)
              : (isMotherInLaw
                    ? const Color(0xFFFACC15).withValues(alpha: 0.70)
                    : Colors.white.withValues(alpha: 0.32))
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 2.8 : (isMotherInLaw ? 2.0 : 1.3),
      );
    }

    canvas.save();
    canvas.translate(pos.dx, pos.dy - bob);

    // Göbek atan teyzeler yerinde hafifçe döner ve kollarını zarifçe sallar
    if (isDancing) {
      canvas.rotate(sin(t.dancePhase * 1.4) * 0.12);
    }

    // 2. Elbise / etek gövdesi
    final bodyPath = Path()
      ..moveTo(-11, -3)
      ..lineTo(11, -3)
      ..lineTo(isDancing ? 16 : 13, 19)
      ..lineTo(isDancing ? -16 : -13, 19)
      ..close();
    canvas.drawPath(bodyPath, Paint()..color = prof.outfitColor);
    // Şık yaka / eşarp / altın bilezik vurgusu
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(0, -2), width: 14, height: 8),
      0,
      pi,
      false,
      Paint()
        ..color = prof.accentColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );

    // 3. Kollar (karaktere özgü poz!)
    final armPaint = Paint()
      ..color = prof.outfitColor
      ..strokeWidth = 4.2
      ..strokeCap = StrokeCap.round;

    if (isDancing) {
      // Şık ve neşeli dans pozu (iki el ritmik yukarı kalkık)
      final rArmY = -12.0 + sin(t.dancePhase * 2.6) * 5.0;
      final lArmY = -10.0 - sin(t.dancePhase * 2.6) * 5.0;
      canvas.drawLine(const Offset(-10, 1), Offset(-18, lArmY), armPaint);
      canvas.drawLine(const Offset(10, 1), Offset(18, rArmY), armPaint);
      canvas.drawCircle(
        Offset(-18, lArmY),
        2.6,
        Paint()..color = prof.skinColor,
      );
      canvas.drawCircle(
        Offset(18, rArmY),
        2.6,
        Paint()..color = prof.skinColor,
      );
    } else if (prof.hasPhone) {
      // Telefonla fotoğraf çeken genç kadın!
      canvas.drawLine(const Offset(-10, 2), const Offset(-14, 11), armPaint);
      canvas.drawLine(const Offset(10, 2), const Offset(16, -5), armPaint);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(14, -12, 7, 11),
          const Radius.circular(1.8),
        ),
        Paint()..color = const Color(0xFF1E293B),
      );
      canvas.drawRect(
        const Rect.fromLTWH(15.2, -10.5, 4.6, 7.5),
        Paint()..color = const Color(0xFF7DD3FC),
      );
    } else if (prof.hasCane) {
      // Bastonlu Kayınvalide!
      canvas.drawLine(const Offset(-10, 2), const Offset(-14, 10), armPaint);
      canvas.drawLine(const Offset(10, 2), const Offset(15, 10), armPaint);
      // Ahşap baston
      canvas.drawLine(
        const Offset(16, 4),
        const Offset(18, 22),
        Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawArc(
        const Rect.fromLTWH(12, 1, 7, 6),
        pi,
        pi,
        false,
        Paint()
          ..color = const Color(0xFF78350F)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    } else {
      // Masa / koltukta oturan ev sahibi & teyzeler
      final wave = t.status == AltinGunuTargetStatus.served
          ? -10.0
          : (sin(t.animPhase * 1.4) * 3.0);
      canvas.drawLine(
        const Offset(-10, 2),
        Offset(-14, 10 + wave * 0.4),
        armPaint,
      );
      canvas.drawLine(const Offset(10, 2), Offset(15, 7 + wave), armPaint);
    }

    // 4. Baş, saç / başörtüsü ve yüz ifadesi
    const headC = Offset(0, -13);
    if (prof.hasHeadscarf) {
      canvas.drawCircle(
        headC.translate(0, 1),
        10.5,
        Paint()..color = prof.accentColor,
      );
    } else {
      canvas.drawCircle(
        headC.translate(0, -1.5),
        10.0,
        Paint()..color = prof.hairColor,
      );
    }
    canvas.drawCircle(headC, 8.2, Paint()..color = prof.skinColor);

    // Saç kahkülü / kır topuz (kayınvalide)
    if (!prof.hasHeadscarf) {
      canvas.drawArc(
        Rect.fromCenter(
          center: headC.translate(0, -2.5),
          width: 16.5,
          height: 10,
        ),
        pi,
        pi,
        true,
        Paint()..color = prof.hairColor,
      );
    }

    // Gözler & gülümseme
    canvas.drawCircle(
      headC.translate(-2.6, -1.0),
      1.15,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      headC.translate(2.6, -1.0),
      1.15,
      Paint()..color = const Color(0xFF1F2937),
    );
    // Kayınvalide gözlüğü
    if (prof.isElderly) {
      final glassPaint = Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0;
      canvas.drawCircle(headC.translate(-2.6, -1.0), 2.5, glassPaint);
      canvas.drawCircle(headC.translate(2.6, -1.0), 2.5, glassPaint);
      canvas.drawLine(
        headC.translate(-0.1, -1.0),
        headC.translate(0.1, -1.0),
        glassPaint,
      );
    }
    // Gülümseme / şaşkınlık
    canvas.drawArc(
      Rect.fromCenter(center: headC.translate(0, 2.2), width: 6.4, height: 3.6),
      t.status == AltinGunuTargetStatus.left ? pi : 0,
      pi,
      false,
      Paint()
        ..color = const Color(0xFF9F1239)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    // Ev sahibi altın yaka rozeti
    if (t.kind == AltinGunuTargetKind.host) {
      canvas.drawCircle(
        const Offset(5, 3),
        2.5,
        Paint()..color = const Color(0xFFFACC15),
      );
    }

    canvas.restore();

    // 5. Düz yatay sabır çubuğu (hedefin başının üstünde)
    if (t.status == AltinGunuTargetStatus.waiting) {
      _drawPatienceBar(
        canvas,
        pos.translate(0, -32),
        t.patienceRatio,
        isUrgent: t.isUrgent,
      );
    }

    // 6. Konuşma balonu (seslendirme ile aynı anda görünür)
    if (t.speech.isNotEmpty && t.speechTimer > 0) {
      _drawSpeechBubble(canvas, pos.translate(0, -48), t.speech, t.speechTimer);
    }
  }

  /// Seviye 9–10'da göbek atan teyzelerle oynayan simit kapıp kaçan çocuk!
  void _drawSnatcherKid(Canvas canvas, AltinGunuKidAgent kid) {
    final pos = kid.position;
    final prof = kid.profile;

    canvas.drawOval(
      Rect.fromCenter(center: pos.translate(0, 14), width: 22, height: 7),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );

    canvas.save();
    canvas.translate(pos.dx, pos.dy);

    // Hareketli bacaklar
    final stride = sin(kid.runPhase) * 4.5;
    final legPaint = Paint()
      ..color = const Color(0xFF1E3A8A)
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-3, 7), Offset(-3 - stride, 15), legPaint);
    canvas.drawLine(const Offset(3, 7), Offset(3 + stride, 15), legPaint);

    // Tişört
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7.5, -5, 15, 13),
        const Radius.circular(4),
      ),
      Paint()..color = prof.outfitColor,
    );

    // Kaçarken kapılan simidi başının üstünde taşır!
    final armPaint = Paint()
      ..color = prof.outfitColor
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    if (kid.isEscaping) {
      canvas.drawLine(const Offset(-6, -2), const Offset(-8, -14), armPaint);
      canvas.drawLine(const Offset(6, -2), const Offset(8, -14), armPaint);
      _drawSimitIcon(canvas, const Offset(0, -21), 6.5, kid.runPhase);
    } else {
      canvas.drawLine(const Offset(-6, -1), const Offset(-10, 5), armPaint);
      canvas.drawLine(const Offset(6, -1), const Offset(10, 5), armPaint);
    }

    // Baş
    const headC = Offset(0, -11);
    canvas.drawCircle(headC, 6.4, Paint()..color = prof.skinColor);
    canvas.drawArc(
      Rect.fromCenter(center: headC.translate(0, -2), width: 13.5, height: 8),
      pi,
      pi,
      true,
      Paint()..color = prof.hairColor,
    );
    canvas.drawCircle(
      headC.translate(-2.0, -0.5),
      1.0,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      headC.translate(2.0, -0.5),
      1.0,
      Paint()..color = const Color(0xFF1F2937),
    );

    canvas.restore();

    if (kid.speech.isNotEmpty && kid.speechTimer > 0) {
      _drawSpeechBubble(
        canvas,
        pos.translate(0, -34),
        kid.speech,
        kid.speechTimer,
      );
    }
  }
}
