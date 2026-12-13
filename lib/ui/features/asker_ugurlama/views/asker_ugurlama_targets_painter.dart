part of 'asker_ugurlama_painter.dart';

/// Asker Uğurlaması hedef karakter çizimleri:
/// - **Kritik detay:** Sırtına kırmızı ay-yıldızlı tül örtü bağlanmış Asker Adayı
///   (Sv 5+'da arkadaşlarının omuzlarında havaya atılır!)
/// - Anne & Baba, Akrabalar, Hareketli / Halay Çeken Arkadaşlar, Bagaja Bavul
///   Taşıyan Muavin, Davulcu ve Zurnacı!
extension AskerUgurlamaTargetsPainter on AskerUgurlamaPainter {
  void _drawTarget(
    Canvas canvas,
    AskerTargetInstance t, {
    required bool isLocked,
  }) {
    final pos = t.position;
    final p = t.profile;
    final isWaiting = t.status == AskerTargetStatus.waiting;
    final isServed = t.status == AskerTargetStatus.served;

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

    // Asker havaya atılıyorsa altında omuzlayan 2 neşeli arkadaş çizilir!
    if (t.kind == AskerTargetKind.soldier && t.isTossedInAir && isWaiting) {
      final baseBelow = Offset(
        pos.dx,
        AskerUgurlamaLayout.soldierBasePos.dy + 14,
      );
      for (final dx in const [-16.0, 16.0]) {
        final helperPos = baseBelow.translate(dx, 0);
        canvas.drawCircle(
          helperPos.translate(0, -10),
          6.0,
          Paint()..color = const Color(0xFFF2C4A2),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: helperPos.translate(0, 2),
              width: 14,
              height: 14,
            ),
            const Radius.circular(4),
          ),
          Paint()
            ..color = dx < 0
                ? const Color(0xFFDC2626)
                : const Color(0xFF2563EB),
        );
        // Havaya kaldıran kollar
        canvas.drawLine(
          helperPos.translate(0, -4),
          pos.translate(dx * 0.45, 14),
          Paint()
            ..color = const Color(0xFFF2C4A2)
            ..strokeWidth = 3.2
            ..strokeCap = StrokeCap.round,
        );
      }
    }

    // Zemin gölgesi
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(
          pos.dx,
          (t.kind == AskerTargetKind.soldier && t.isTossedInAir)
              ? AskerUgurlamaLayout.soldierBasePos.dy + 22
              : pos.dy + 18,
        ),
        width: 28,
        height: 9,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    final bounce = isServed
        ? sin(t.animPhase * 2.0).abs() * 4.5
        : (t.isHalayDancing ? sin(t.animPhase * 1.5).abs() * 3.8 : 0.0);

    canvas.save();
    canvas.translate(pos.dx, pos.dy - bounce);

    // KRİTİK DETAY: Asker adayının sırtına bağlanmış kırmızı ay-yıldızlı tül örtü!
    if (p.hasRedTulleCape) {
      final flutter = sin(vm.elapsedTime * 7.0) * 4.0;
      final cape = Path()
        ..moveTo(-11, -10)
        ..lineTo(11, -10)
        ..quadraticBezierTo(18 + flutter, 3, 15 + flutter * 1.2, 17)
        ..lineTo(-15 + flutter * 0.8, 17)
        ..quadraticBezierTo(-18 + flutter * 0.5, 3, -11, -10)
        ..close();
      canvas.drawPath(
        cape,
        Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.90),
      );
      canvas.drawPath(
        cape,
        Paint()
          ..color = const Color(0xFFFCA5A5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
      // Tül üzerinde zarif beyaz ay-yıldız işlemesi
      _drawCrescentAndStar(
        canvas,
        Offset(flutter * 0.4, 5),
        4.2,
        Colors.white.withValues(alpha: 0.92),
      );
    }

    // Bacaklar
    final stride = (t.isMoving && isWaiting)
        ? sin(t.animPhase * 1.6) * 4.5
        : 0.0;
    final legPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-4.5, 6), Offset(-4.5 - stride, 17), legPaint);
    canvas.drawLine(const Offset(4.5, 6), Offset(4.5 + stride, 17), legPaint);

    // Gövde
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, -10, 20, 17),
        const Radius.circular(5),
      ),
      Paint()..color = p.outfitColor,
    );

    // Askerin boynundaki kırmızı tül düğümü (ön tarafta belirgin!)
    if (p.hasRedTulleCape) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-9, -11, 18, 4.5),
          const Radius.circular(2.5),
        ),
        Paint()..color = const Color(0xFFEF4444),
      );
    }

    // Kollar (halayda omuz/el kaldırma, askerde coşku, muavinde bavul!)
    final armRaise = isServed
        ? -9.0
        : (t.isHalayDancing
              ? -6.0 + sin(t.animPhase * 1.5) * 3.0
              : (p.hasRedTulleCape && t.isTossedInAir
                    ? -10.0
                    : sin(t.animPhase) * 2.0));
    final armPaint = Paint()
      ..color = p.skinColor
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(-10, -6),
      Offset(-16, -1 + armRaise),
      armPaint,
    );
    canvas.drawLine(
      const Offset(10, -6),
      Offset(16, -1 - armRaise * 0.5),
      armPaint,
    );

    // Halay mendili (halay çeken arkadaşlarda!)
    if (t.isHalayDancing && isWaiting) {
      final wave = sin(vm.elapsedTime * 9.0 + t.slotIndex) * 3.5;
      final hanky = Path()
        ..moveTo(16, -1 - armRaise * 0.5)
        ..lineTo(22 + wave, -6 - armRaise * 0.5)
        ..lineTo(20 + wave, 4 - armRaise * 0.5)
        ..close();
      canvas.drawPath(hanky, Paint()..color = const Color(0xFFFEF08A));
    }

    // Muavin'in elinde taşıdığı bavul!
    if (p.hasSuitcase) {
      final bagSide = t.moveDirX >= 0 ? 15.0 : -25.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bagSide, 1, 11, 14),
          const Radius.circular(2.5),
        ),
        Paint()..color = const Color(0xFFB45309),
      );
      canvas.drawRect(
        Rect.fromLTWH(bagSide + 3, -2, 5, 3),
        Paint()..color = const Color(0xFF1E293B),
      );
    }

    // Davulcu'nun büyük davulu ve tokmağı!
    if (p.hasDrum) {
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(2, 3), width: 22, height: 15),
        Paint()..color = const Color(0xFFFEF3C7),
      );
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(2, 3), width: 22, height: 15),
        Paint()
          ..color = const Color(0xFF92400E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
      final hitSwing = sin(vm.elapsedTime * 11.0) * 5.0;
      canvas.drawLine(
        const Offset(14, -4),
        Offset(6, 2 + hitSwing),
        Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round,
      );
    }

    // Zurnacı'nın zurnası!
    if (p.hasZurna) {
      final zPath = Path()
        ..moveTo(4, -14)
        ..lineTo(20, -6)
        ..lineTo(18, -1)
        ..lineTo(3, -12)
        ..close();
      canvas.drawPath(zPath, Paint()..color = const Color(0xFFD97706));
    }

    // Kafa, saç/başörtüsü, yüz
    canvas.drawCircle(const Offset(0, -18), 8.6, Paint()..color = p.skinColor);
    if (p.hasHeadscarf) {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, -18.5), radius: 9.6),
        pi * 0.90,
        pi * 1.20,
        true,
        Paint()..color = p.accentColor,
      );
    } else {
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, -19), radius: 8.8),
        pi * 0.95,
        pi * 1.1,
        true,
        Paint()..color = p.hairColor,
      );
    }

    final eyePaint = Paint()..color = const Color(0xFF1C1917);
    canvas.drawCircle(const Offset(-2.8, -18.2), 1.2, eyePaint);
    canvas.drawCircle(const Offset(2.8, -18.2), 1.2, eyePaint);
    if (p.hasMustache) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4.5, -15.6, 9, 2.2),
          const Radius.circular(1.1),
        ),
        Paint()..color = p.hairColor,
      );
    }
    if (isServed) {
      canvas.drawArc(
        const Rect.fromLTWH(-3.5, -16.2, 7, 4.5),
        0,
        pi,
        false,
        Paint()
          ..color = const Color(0xFF7F1D1D)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      canvas.drawCircle(
        const Offset(13, -9),
        5.5,
        Paint()
          ..color = const Color(0xFFD97706)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8,
      );
    }

    canvas.restore();

    // Düz sabır çubuğu
    if (isWaiting) {
      _drawFlatPatienceBar(
        canvas,
        Offset(pos.dx, pos.dy - 35),
        t.patienceRatio,
        urgent: t.isUrgent,
      );
    }

    // Konuşma balonu (seslendirme ile eş zamanlı!)
    if (t.speechTimer > 0 && t.speech.isNotEmpty) {
      _drawSpeechBubble(
        canvas,
        Offset(pos.dx, pos.dy - 41),
        t.speech,
        bgColor: isServed ? const Color(0xFFECFDF5) : const Color(0xFFFFFBEB),
        borderColor: isServed
            ? const Color(0xFF059669)
            : const Color(0xFF991B1B),
      );
    }
  }
}
