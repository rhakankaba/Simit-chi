part of 'mahalle_maci_painter.dart';

/// Mahalle Maçı 4 engeli (toz bulutu, top çarpması, atletli mahalle abisi,
/// annesi yemeğe çağırdı) ve bonus salçalı ekmek (+1 can) çizimleri.
extension MahalleMaciObstaclesPainter on MahalleMaciPainter {
  /// ENGEL 1 — TOZ BULUTU (Seviye 3+):
  /// Yumuşak, solgun, yarı saydam arsa tozu. Sert beyaz flaş/yanıp sönme YOK!
  void _drawDustCloudObstacle(Canvas canvas, DustCloudEvent dust) {
    final d = dust.density.clamp(0.0, 1.0);
    if (d <= 0.01) return;

    // Solgun sıcak kum-toprak örtüsü
    canvas.drawRect(
      const Rect.fromLTWH(0, 140, 390, 480),
      Paint()..color = const Color(0xFFC8A986).withValues(alpha: 0.36 * d),
    );

    // Yavaşça süzülen yarı saydam toz bulut kümeleri
    final drift = dust.driftPhase;
    for (var i = 0; i < 11; i++) {
      final bx = ((i * 73.0 + drift * (18.0 + (i % 3) * 9.0)) % 440.0) - 25.0;
      final by = 220.0 + (i % 4) * 86.0 + sin(drift * 1.4 + i) * 14.0;
      final r = 46.0 + (i % 3) * 18.0;
      canvas.drawCircle(
        Offset(bx, by),
        r,
        Paint()
          ..color =
              (i.isEven ? const Color(0xFFD6B999) : const Color(0xFFBC9A74))
                  .withValues(alpha: 0.28 * d),
      );
    }
  }

  /// ENGEL 2 — TOP SANA ÇARPTI (Seviye 6+):
  /// Çizgi film tonunda sevimli ve zararsız top + nişan şaşma yıldızları.
  void _drawBallHitObstacle(Canvas canvas, BallHitHeroEvent bh) {
    final hero = SharedThrowMechanics.playerPos;
    if (bh.phase == BallHitPhase.warning) {
      final p = bh.approachProgress;
      final x = bh.startPos.dx + (hero.dx - bh.startPos.dx) * p;
      final y =
          bh.startPos.dy +
          (hero.dy - 14 - bh.startPos.dy) * p -
          sin(p * pi) * 46;
      final r = 10.0 + p * 9.0;

      // Uyarı oku
      canvas.drawCircle(
        Offset(x, y),
        r + 4,
        Paint()
          ..color = const Color(0xFFFDE047).withValues(alpha: 0.42)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p * pi * 4);
      canvas.drawCircle(
        Offset.zero,
        r,
        Paint()..color = const Color(0xFFF8FAFC),
      );
      canvas.drawCircle(
        Offset.zero,
        r,
        Paint()
          ..color = const Color(0xFF1E293B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      canvas.drawCircle(
        Offset.zero,
        r * 0.34,
        Paint()..color = const Color(0xFF1E293B),
      );
      canvas.restore();
      return;
    }

    // Çarpma sonrası sevimli çizgi film yıldızları (nişangâh şaşkınlığı)
    final fade = (bh.dazeRemaining / bh.dazeDuration).clamp(0.0, 1.0);
    for (var i = 0; i < 4; i++) {
      final ang = bh.wobblePhase * 5.2 + i * pi / 2;
      final sx = hero.dx + cos(ang) * 26;
      final sy = hero.dy - 46 + sin(ang) * 9;
      _drawMiniStar(
        canvas,
        Offset(sx, sy),
        5.5,
        const Color(0xFFFACC15).withValues(alpha: 0.9 * fade),
      );
    }
  }

  /// ENGEL 3 — MAHALLE ABİSİ (Seviye 7+):
  /// Maçın ortasından yürüyen üstü beyaz atletli, gür bıyıklı, esprili mahalle abisi.
  /// Hedef DEĞİLDİR; simit çarparsa -1 can!
  void _drawAbiWarningLane(Canvas canvas, MahalleAbisiEvent abi) {
    final pulse = 0.45 + 0.35 * sin(vm.elapsedTime * 10.0);
    canvas.drawRect(
      Rect.fromLTWH(0, abi.laneY - 20, 390, 40),
      Paint()..color = const Color(0xFFF97316).withValues(alpha: 0.16 * pulse),
    );
    final arrowX = abi.fromLeft ? 34.0 : 356.0;
    _drawText(
      canvas,
      abi.fromLeft ? '▶ ABİ GELİYOR ▶' : '◀ ABİ GELİYOR ◀',
      Offset(arrowX + (abi.fromLeft ? 54 : -54), abi.laneY),
      fontSize: 11.5,
      color: const Color(0xFFFEF08A),
      bold: true,
      outlineColor: const Color(0xFF431407),
    );
  }

  void _drawMahalleAbisi(Canvas canvas, MahalleAbisiEvent abi) {
    final pos = abi.position;
    final dir = abi.fromLeft ? 1.0 : -1.0;
    final stride = sin(abi.walkPhase) * 6.5;
    final bob = sin(abi.walkPhase * 2).abs() * 2.6;

    // Zemin gölgesi
    canvas.drawOval(
      Rect.fromCenter(center: pos.translate(0, 24), width: 38, height: 12),
      Paint()..color = Colors.black.withValues(alpha: 0.34),
    );

    // Çarpma uyarısı ince halkası
    canvas.drawCircle(
      pos,
      abi.hitRadius,
      Paint()
        ..color =
            (abi.wasHit ? const Color(0xFFEF4444) : const Color(0xFFF97316))
                .withValues(alpha: 0.20),
    );

    canvas.save();
    canvas.translate(pos.dx, pos.dy - bob);

    // Bacaklar & koyu kot/eşofman
    final pantPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..strokeWidth = 6.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-6, 8), Offset(-6 - stride, 23), pantPaint);
    canvas.drawLine(const Offset(6, 8), Offset(6 + stride, 23), pantPaint);
    // Terlik/spor ayakkabı
    canvas.drawOval(
      Rect.fromCenter(center: Offset(-6 - stride, 24), width: 10, height: 5),
      Paint()..color = const Color(0xFF475569),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(6 + stride, 24), width: 10, height: 5),
      Paint()..color = const Color(0xFF475569),
    );

    // Geniş omuzlu gövde — beyaz fitilli mahalle atleti!
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -14, 28, 24),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFF8FAFC),
    );
    // Atlet yaka açıklığı & fitil çizgileri (esprili göğüs detayı)
    canvas.drawArc(
      const Rect.fromLTWH(-7, -17, 14, 10),
      0,
      pi,
      true,
      Paint()..color = const Color(0xFFE9B993),
    );
    final ribPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1.0;
    for (final rx in const [-9.0, -4.0, 4.0, 9.0]) {
      canvas.drawLine(Offset(rx, -11), Offset(rx, 8), ribPaint);
    }
    // Esprili ince kıllı göğüs çizgisi (karikatürize, masum ve zararsız)
    final chestHair = Paint()
      ..color = const Color(0xFF3F2312).withValues(alpha: 0.72)
      ..strokeWidth = 1.1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(-3, -11), const Offset(-1, -8), chestHair);
    canvas.drawLine(const Offset(0, -11.5), const Offset(0, -7.5), chestHair);
    canvas.drawLine(const Offset(3, -11), const Offset(1.5, -8), chestHair);

    // Güçlü kollar (açıkta, sallanarak yürür)
    final armPaint = Paint()
      ..color = const Color(0xFFE9B993)
      ..strokeWidth = 5.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(-14, -10),
      Offset(-19 - stride * 0.4, 3),
      armPaint,
    );
    canvas.drawLine(
      const Offset(14, -10),
      Offset(19 + stride * 0.4, 3),
      armPaint,
    );

    // Kafa, gür saç ve kalın esprili bıyık
    canvas.drawCircle(
      const Offset(0, -23),
      10.2,
      Paint()..color = const Color(0xFFE9B993),
    );
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(0, -24.5), radius: 10.6),
      pi * 0.92,
      pi * 1.16,
      true,
      Paint()..color = const Color(0xFF1C1917),
    );
    // Gözler ve kalın bıyık
    canvas.drawCircle(
      Offset(dir * 2.4 - 2.6, -23.5),
      1.4,
      Paint()..color = const Color(0xFF1C1917),
    );
    canvas.drawCircle(
      Offset(dir * 2.4 + 3.0, -23.5),
      1.4,
      Paint()..color = const Color(0xFF1C1917),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-6, -20.2, 12, 3.0),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xFF1C1917),
    );
    // Geniş şakacı gülüş
    canvas.drawArc(
      const Rect.fromLTWH(-4, -18.5, 8, 4),
      0,
      pi,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    canvas.restore();

    // Mahalle Abisi konuşma balonu ("At bakayım abinin kıllı göğsüne!")
    if (abi.speechTimer > 0 && abi.speech.isNotEmpty) {
      _drawSpeechBubble(
        canvas,
        Offset(pos.dx, pos.dy - 44),
        abi.speech,
        bgColor: const Color(0xFFFFF7ED),
        borderColor: const Color(0xFFC2410C),
        textColor: const Color(0xFF431407),
        maxWidth: 164,
      );
    }
  }

  /// ENGEL 4 — ANNESİ YEMEĞE ÇAĞIRDI (Seviye 8+):
  /// Balkondan çağrı halkası + eve doğru koşan çocuk animasyonu (ceza YOK).
  void _drawMomDinnerCallVisual(Canvas canvas, MomDinnerCallEvent mc) {
    // Balkondan çıkan ses dalgaları
    final waveR = 14.0 + (vm.elapsedTime * 28.0 % 22.0);
    canvas.drawCircle(
      const Offset(112, 206),
      waveR,
      Paint()
        ..color = const Color(0xFFDDD6FE).withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    if (mc.phase == MomDinnerCallPhase.fleeing) {
      final pos = mc.runnerPosition;
      final fade = (1.0 - mc.fleeProgress * 0.45).clamp(0.35, 1.0);
      final hop = sin(mc.runPhase).abs() * 5.0;
      canvas.save();
      canvas.translate(pos.dx, pos.dy - hop);
      canvas.drawCircle(
        const Offset(0, -14),
        7.2,
        Paint()..color = mc.targetProfile.skinColor.withValues(alpha: fade),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-8, -7, 16, 13),
          const Radius.circular(4),
        ),
        Paint()..color = mc.targetProfile.jerseyColor.withValues(alpha: fade),
      );
      canvas.restore();

      _drawSpeechBubble(
        canvas,
        Offset(pos.dx, pos.dy - 26),
        'Geliyorum anne!',
        bgColor: const Color(0xFFF5F3FF),
        borderColor: const Color(0xFF7C3AED),
        textColor: const Color(0xFF3B0764),
      );
    }
  }

  /// BONUS — SALÇALI EKMEK (+1 Can, Seviye 5+):
  /// İştah açıcı yarım ekmek, üstünde parlak kırmızı domates salçası ve hafif sıcak buğu!
  void _drawSalcaliEkmekBonus(
    Canvas canvas,
    SalcaliEkmekBonusEvent bonus, {
    required bool isLocked,
  }) {
    final pos = bonus.position;
    final fade = bonus.caught
        ? (bonus.caughtAnimTimer / 0.85).clamp(0.0, 1.0)
        : 1.0;

    // Parıltılı bonus halesi
    final pulse = 1.0 + 0.1 * sin(bonus.floatPhase * 2.2);
    canvas.drawCircle(
      pos,
      (isLocked ? 28.0 : 23.0) * pulse,
      Paint()
        ..color = (isLocked ? const Color(0xFF4ADE80) : const Color(0xFFFDE047))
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

    // Hafif sıcak buğu kıvrımları
    final steamPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.45 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final dx in const [-7.0, 0.0, 7.0]) {
      final sway = sin(bonus.floatPhase * 1.8 + dx) * 2.5;
      final steam = Path()
        ..moveTo(pos.dx + dx, pos.dy - 11)
        ..quadraticBezierTo(
          pos.dx + dx + sway,
          pos.dy - 19,
          pos.dx + dx - sway * 0.6,
          pos.dy - 26,
        );
      canvas.drawPath(steam, steamPaint);
    }

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(sin(bonus.floatPhase) * 0.12);

    // Alt yarım ekmek kabuğu (altın kahverengi)
    final breadOuter = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(0, 2), width: 34, height: 17),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      breadOuter,
      Paint()..color = const Color(0xFFB45309).withValues(alpha: fade),
    );
    // Yumuşak ekmek içi (krem)
    final breadInner = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 28, height: 12),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      breadInner,
      Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: fade),
    );
    // Bol, iştah açıcı kırmızı domates salçası tabakası
    final paste = RRect.fromRectAndRadius(
      Rect.fromCenter(center: const Offset(0, -1), width: 24, height: 8.5),
      const Radius.circular(4.5),
    );
    canvas.drawRRect(
      paste,
      Paint()..color = const Color(0xFFDC2626).withValues(alpha: fade),
    );
    // Salça parlaklığı & hafif kekik/zeytinyağı parıltısı
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-4, -2.5), width: 8, height: 2.5),
      Paint()..color = const Color(0xFFFCA5A5).withValues(alpha: 0.72 * fade),
    );
    for (final pt in const [Offset(-5, 0), Offset(3, -1), Offset(7, 1)]) {
      canvas.drawCircle(
        pt,
        0.9,
        Paint()..color = const Color(0xFF4D7C0F).withValues(alpha: 0.85 * fade),
      );
    }

    canvas.restore();

    if (!bonus.caught) {
      _drawText(
        canvas,
        '+1 ♥',
        Offset(pos.dx, pos.dy + 20),
        fontSize: 10.5,
        color: const Color(0xFFFEF08A),
        bold: true,
        outlineColor: const Color(0xFF7F1D1D),
      );
    }
  }

  void _drawMiniStar(Canvas canvas, Offset c, double r, Color color) {
    final path = Path();
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      final rad = i.isEven ? r : r * 0.42;
      final pt = c + Offset(cos(a) * rad, sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }
}
