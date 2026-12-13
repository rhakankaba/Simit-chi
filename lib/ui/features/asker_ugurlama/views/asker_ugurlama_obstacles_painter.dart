part of 'asker_ugurlama_painter.dart';

/// Asker Uğurlaması 4 engeli (meşale dumanı, ay-yıldızlı tül perde, asker konvoyu,
/// kına tepsisi taşıyan yenge) ve bonus enişteden harçlık (+1 can) çizimleri.
extension AskerUgurlamaObstaclesPainter on AskerUgurlamaPainter {
  /// ENGEL 1 — MEŞALE DUMANI (Seviye 3+):
  /// "Arkadaşlar meşale yaktı!" — Sıcak kızıl-turuncu yumuşak yarı saydam duman;
  /// sert beyaz flaş/yanıp sönme YOK!
  void _drawFlareSmokeObstacle(Canvas canvas, FlareSmokeEvent flare) {
    final d = flare.density.clamp(0.0, 1.0);
    if (d <= 0.01) return;

    canvas.drawRect(
      const Rect.fromLTWH(0, 130, 390, 490),
      Paint()..color = const Color(0xFF9A3412).withValues(alpha: 0.28 * d),
    );

    final drift = flare.driftPhase;
    for (var i = 0; i < 12; i++) {
      final bx = ((i * 68.0 + drift * (16.0 + (i % 3) * 8.0)) % 440.0) - 25.0;
      final by = 210.0 + (i % 4) * 88.0 + sin(drift * 1.5 + i) * 14.0;
      final r = 46.0 + (i % 3) * 18.0;
      canvas.drawCircle(
        Offset(bx, by),
        r,
        Paint()
          ..color =
              (i.isEven ? const Color(0xFFFCA5A5) : const Color(0xFFFDBA74))
                  .withValues(alpha: 0.26 * d),
      );
    }

    // Alt yanlarda parlayan iki küçük meşale ucu
    for (final fx in const [28.0, 362.0]) {
      canvas.drawCircle(
        Offset(fx, 540),
        14 * d,
        Paint()..color = const Color(0xFFEF4444).withValues(alpha: 0.48 * d),
      );
      canvas.drawCircle(
        Offset(fx, 540),
        6 * d,
        Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.72 * d),
      );
    }
  }

  /// ENGEL 2 — AY-YILDIZLI TÜL YÜZÜNE ÇARPTI (Seviye 5+):
  /// Ekranı kaplayan kırmızı tül + zarif beyaz ay-yıldız işlemesi + aşağı kaydır ipucu!
  void _drawCrescentTulleOverlay(Canvas canvas, CrescentTulleEvent tulle) {
    if (tulle.phase == CrescentTullePhase.warning) {
      final p = (1.0 - (tulle.warningRemaining / tulle.warningDuration)).clamp(
        0.0,
        1.0,
      );
      final topY = -120.0 + p * 180.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(24, topY, 342, 110),
          const Radius.circular(18),
        ),
        Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.55),
      );
      return;
    }

    final offsetY = tulle.swipeOffsetY;
    final flutter = sin(tulle.flutterPhase * 6.0) * 6.0;
    final coverRect = Rect.fromLTWH(-8 + flutter * 0.4, 62 + offsetY, 406, 540);

    canvas.save();
    // Kırmızı yarı saydam tül katmanı
    canvas.drawRRect(
      RRect.fromRectAndRadius(coverRect, const Radius.circular(24)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFDC2626).withValues(alpha: 0.88),
            const Color(0xFF991B1B).withValues(alpha: 0.84),
          ],
        ).createShader(coverRect),
    );

    // İnce tül dokuma çizgileri
    final meshPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 1.0;
    for (var y = coverRect.top + 18; y < coverRect.bottom; y += 22) {
      canvas.drawLine(
        Offset(coverRect.left + 12, y),
        Offset(coverRect.right - 12, y),
        meshPaint,
      );
    }

    // Ortada büyük beyaz AY-YILDIZ işlemesi!
    _drawCrescentAndStar(
      canvas,
      Offset(178 + flutter * 0.5, 300 + offsetY),
      46.0,
      Colors.white.withValues(alpha: 0.92),
    );

    // Alt kısımda belirgin aşağı kaydır ipucu
    final pill = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(195, 466 + offsetY),
        width: 224,
        height: 36,
      ),
      const Radius.circular(18),
    );
    canvas.drawRRect(pill, Paint()..color = const Color(0xDD1C1917));
    canvas.drawRRect(
      pill,
      Paint()
        ..color = const Color(0xFFFDE047)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    _drawText(
      canvas,
      '⬇ AŞAĞI KAYDIRARAK KALDIR ⬇',
      Offset(195, 466 + offsetY),
      fontSize: 11.4,
      color: const Color(0xFFFEF08A),
      bold: true,
    );
    canvas.restore();
  }

  /// ENGEL 3 — ASKER KONVOYU (Seviye 6+):
  /// Otobüsün arkasından kurdeleli & kornalı 3 araçlık neşeli konvoy geçer!
  void _drawPassingConvoy(Canvas canvas, ConvoyShakeEvent cv) {
    final baseX = cv.convoyX;
    const laneY = AskerUgurlamaLayout.convoyLaneY;
    final colors = [
      const Color(0xFFDC2626),
      const Color(0xFFF8FAFC),
      const Color(0xFF2563EB),
    ];

    for (var i = 0; i < 3; i++) {
      final cx = baseX - (cv.fromLeft ? 1 : -1) * i * 74.0;
      if (cx < -60 || cx > 450) continue;
      // Araba gövdesi (markasız, yazısız)
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, laneY + 4), width: 56, height: 15),
          const Radius.circular(4),
        ),
        Paint()..color = colors[i],
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(cx, laneY - 6), width: 32, height: 11),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF1E293B),
      );
      // Kırmızı uğurlama kurdelesi / küçük bayrak
      final flagWave = sin(vm.elapsedTime * 14.0 + i) * 3.0;
      canvas.drawLine(
        Offset(cx, laneY - 12),
        Offset(cx, laneY - 24),
        Paint()
          ..color = const Color(0xFFE2E8F0)
          ..strokeWidth = 1.5,
      );
      canvas.drawRect(
        Rect.fromLTWH(cx, laneY - 24 + flagWave * 0.3, 12, 8),
        Paint()..color = const Color(0xFFDC2626),
      );
      // Tekerlekler
      for (final wx in [cx - 16, cx + 16]) {
        canvas.drawCircle(
          Offset(wx, laneY + 12),
          5.0,
          Paint()..color = const Color(0xFF0F172A),
        );
      }
      // Korna ses dalgaları
      if (cv.phase == ConvoyShakePhase.shaking && i == 0) {
        final ringR = 10.0 + (vm.elapsedTime * 32.0 % 18.0);
        canvas.drawCircle(
          Offset(cx, laneY - 14),
          ringR,
          Paint()
            ..color = const Color(0xFFFACC15).withValues(alpha: 0.65)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
      }
    }
  }

  /// ENGEL 4 — KINA TEPSİSİ TAŞIYAN YENGE (Seviye 7+):
  /// Ekrandan geçerken "Su gibi git gel yengem." der (sesi ASLA kesilmez!).
  /// Simit çarparsa -1 Can!
  void _drawYengeWarningLane(Canvas canvas, HennaTrayYengeEvent yenge) {
    final pulse = 0.45 + 0.35 * sin(vm.elapsedTime * 10.0);
    canvas.drawRect(
      Rect.fromLTWH(0, yenge.laneY - 20, 390, 40),
      Paint()..color = const Color(0xFFEC4899).withValues(alpha: 0.16 * pulse),
    );
    final arrowX = yenge.fromLeft ? 96.0 : 294.0;
    _drawText(
      canvas,
      yenge.fromLeft ? '▶ KINA TEPSİSİ GELİYOR ▶' : '◀ KINA TEPSİSİ GELİYOR ◀',
      Offset(arrowX, yenge.laneY),
      fontSize: 11.2,
      color: const Color(0xFFFEF08A),
      bold: true,
      outlineColor: const Color(0xFF4C0519),
    );
  }

  void _drawHennaTrayYenge(Canvas canvas, HennaTrayYengeEvent yenge) {
    final pos = yenge.position;
    final dir = yenge.fromLeft ? 1.0 : -1.0;
    final stride = sin(yenge.walkPhase) * 5.5;
    final bob = sin(yenge.walkPhase * 2).abs() * 2.2;

    canvas.drawOval(
      Rect.fromCenter(center: pos.translate(0, 23), width: 38, height: 12),
      Paint()..color = Colors.black.withValues(alpha: 0.34),
    );

    canvas.drawCircle(
      pos,
      yenge.hitRadius,
      Paint()
        ..color =
            (yenge.wasHit ? const Color(0xFFEF4444) : const Color(0xFFEC4899))
                .withValues(alpha: 0.22),
    );

    canvas.save();
    canvas.translate(pos.dx, pos.dy - bob);

    // Uzun bordo elbise + adımlar
    canvas.drawLine(
      const Offset(-4, 14),
      Offset(-4 - stride, 22),
      Paint()
        ..color = const Color(0xFF4C0519)
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(4, 14),
      Offset(4 + stride, 22),
      Paint()
        ..color = const Color(0xFF4C0519)
        ..strokeWidth = 4.5
        ..strokeCap = StrokeCap.round,
    );
    final dress = Path()
      ..moveTo(-10, -10)
      ..lineTo(10, -10)
      ..lineTo(15, 16)
      ..lineTo(-15, 16)
      ..close();
    canvas.drawPath(dress, Paint()..color = const Color(0xFF9F1239));
    // Altın işlemeli yelek kenarı
    canvas.drawLine(
      const Offset(0, -10),
      const Offset(0, 15),
      Paint()
        ..color = const Color(0xFFFACC15)
        ..strokeWidth = 1.6,
    );

    // Kafa ve kırmızı-altın oyalı başörtüsü
    canvas.drawCircle(
      const Offset(0, -19),
      8.6,
      Paint()..color = const Color(0xFFF4C8A8),
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(0, -19.5), radius: 9.8),
      pi * 0.88,
      pi * 1.24,
      true,
      Paint()..color = const Color(0xFFFDE68A),
    );
    canvas.drawCircle(
      Offset(dir * 2 - 2.4, -19.2),
      1.2,
      Paint()..color = const Color(0xFF1C1917),
    );
    canvas.drawCircle(
      Offset(dir * 2 + 2.6, -19.2),
      1.2,
      Paint()..color = const Color(0xFF1C1917),
    );

    // Önde taşınan parlak BAKIR KINA TEPSİSİ + yanan 3 mum!
    final trayCenter = Offset(dir * 16, -2);
    canvas.drawOval(
      Rect.fromCenter(center: trayCenter, width: 28, height: 10),
      Paint()..color = const Color(0xFFD97706),
    );
    canvas.drawOval(
      Rect.fromCenter(center: trayCenter, width: 22, height: 7),
      Paint()..color = const Color(0xFF4D7C0F), // Kına dolgusu
    );
    final flicker = sin(vm.elapsedTime * 18.0) * 1.2;
    for (final mx in const [-6.0, 0.0, 6.0]) {
      canvas.drawRect(
        Rect.fromLTWH(trayCenter.dx + mx - 1.2, trayCenter.dy - 9, 2.4, 7),
        Paint()..color = const Color(0xFFFFFBEB),
      );
      canvas.drawCircle(
        Offset(trayCenter.dx + mx, trayCenter.dy - 11 + flicker * 0.3),
        3.0,
        Paint()..color = const Color(0xFFFACC15),
      );
    }

    canvas.restore();

    // Yengenin konuşma balonu ("Su gibi git gel yengem.")
    if (yenge.speechTimer > 0 && yenge.speech.isNotEmpty) {
      _drawSpeechBubble(
        canvas,
        Offset(pos.dx, pos.dy - 42),
        yenge.speech,
        bgColor: const Color(0xFFFFF1F2),
        borderColor: const Color(0xFFBE185D),
        textColor: const Color(0xFF4C0519),
        maxWidth: 160,
      );
    }
  }

  /// BONUS — ENİŞTEDEN HARÇLIK (+1 Can, Seviye 5+):
  /// "Enişteden harçlığı kap!" — Havada süzülen stilize, neşeli banknot!
  void _drawHarclikBonus(
    Canvas canvas,
    UncleHarclikBonusEvent bonus, {
    required bool isLocked,
  }) {
    final pos = bonus.position;
    final fade = bonus.caught
        ? (bonus.caughtAnimTimer / 0.85).clamp(0.0, 1.0)
        : 1.0;
    final pulse = 1.0 + 0.10 * sin(bonus.flutterPhase * 2.2);

    canvas.drawCircle(
      pos,
      (isLocked ? 28.0 : 23.0) * pulse,
      Paint()
        ..color = (isLocked ? const Color(0xFF4ADE80) : const Color(0xFFFACC15))
            .withValues(alpha: 0.28 * fade),
    );
    if (isLocked) {
      canvas.drawCircle(
        pos,
        28.0 * pulse,
        Paint()
          ..color = const Color(0xFF22C55E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6,
      );
    }

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(sin(bonus.flutterPhase) * 0.18);

    // Stilize zümrüt yeşili harçlık banknotu (gerçek para taklidi/seri no yok)
    final bill = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 38, height: 20),
      const Radius.circular(4),
    );
    canvas.drawRRect(
      bill,
      Paint()..color = const Color(0xFF10B981).withValues(alpha: fade),
    );
    canvas.drawRRect(
      bill,
      Paint()
        ..color = const Color(0xFFFEF08A).withValues(alpha: fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawCircle(
      Offset.zero,
      6.5,
      Paint()..color = const Color(0xFF047857).withValues(alpha: fade),
    );
    _drawText(
      canvas,
      '₺',
      Offset.zero,
      fontSize: 10.5,
      color: const Color(0xFFFEF08A).withValues(alpha: fade),
      bold: true,
    );
    canvas.restore();

    if (!bonus.caught) {
      _drawText(
        canvas,
        '+1 ♥',
        Offset(pos.dx, pos.dy + 20),
        fontSize: 10.5,
        color: const Color(0xFFFEF08A),
        bold: true,
        outlineColor: const Color(0xFF064E3B),
      );
    }
  }
}
