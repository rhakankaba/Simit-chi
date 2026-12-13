part of 'asker_ugurlama_painter.dart';

/// "Asker Uğurlaması" Otogar sahnesi:
/// Üstte uzun "EN BÜYÜK ASKER BİZİM ASKER" pankartı, otogar çatısı & sıcak ışıklar,
/// bekleme bankları, valizler, akşamüstü-gece gökyüzü ve perona yanaşmış SABİT
/// markasız şehirlerarası yolcu otobüsü (tüm uğurlama otobüsün yanında geçer)!
extension AskerUgurlamaSceneryPainter on AskerUgurlamaPainter {
  void _drawOtogarSkyAndCanopy(Canvas canvas) {
    final nf = vm.level.nightFactor.clamp(0.0, 1.0);
    final skyTop = Color.lerp(
      const Color(0xFF1D4ED8),
      const Color(0xFF0B1120),
      nf,
    )!;
    final skyMid = Color.lerp(
      const Color(0xFFFB923C),
      const Color(0xFF1E293B),
      nf,
    )!;
    final skyLow = Color.lerp(
      const Color(0xFFFDE68A),
      const Color(0xFF334155),
      nf,
    )!;

    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 390, 175),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [skyTop, skyMid, skyLow],
        ).createShader(const Rect.fromLTWH(0, 0, 390, 175)),
    );

    // Yıldızlar (ilerleyen gece seviyelerinde parlar)
    if (nf > 0.35) {
      final starAlpha = ((nf - 0.35) / 0.65).clamp(0.0, 1.0);
      final starPaint = Paint()
        ..color = const Color(0xFFFEF9C3).withValues(alpha: 0.85 * starAlpha);
      for (final pt in const [
        Offset(34, 24),
        Offset(88, 38),
        Offset(146, 20),
        Offset(212, 34),
        Offset(274, 22),
        Offset(338, 36),
        Offset(362, 18),
        Offset(118, 52),
        Offset(248, 48),
      ]) {
        canvas.drawCircle(pt, 1.5, starPaint);
      }
    }

    // Otogar terminal binası silueti ve yüksek çatı saçağı
    canvas.drawRect(
      const Rect.fromLTWH(0, 74, 390, 56),
      Paint()..color = const Color(0xFF334155),
    );
    // Terminal üst cam şeridi (sıcak aydınlatmalı)
    for (var x = 14.0; x < 376.0; x += 46.0) {
      canvas.drawRect(
        Rect.fromLTWH(x, 86, 36, 26),
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.72),
      );
      canvas.drawRect(
        Rect.fromLTWH(x, 86, 36, 26),
        Paint()
          ..color = const Color(0xFF1E293B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }

    // Otogar peron tavan bandı + kırmızı-beyaz uğurlama süslemeleri
    canvas.drawRect(
      const Rect.fromLTWH(0, 118, 390, 18),
      Paint()..color = const Color(0xFF1E293B),
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, 134, 390, 4),
      Paint()..color = const Color(0xFFDC2626),
    );

    // Sıcak otogar tavan lambaları
    for (final lx in const [65.0, 195.0, 325.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(lx, 141), width: 28, height: 8),
        Paint()..color = const Color(0xFFFEF08A),
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(lx, 147), width: 64, height: 22),
        Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.16),
      );
    }

    // Üstte uzun bez pankart: "EN BÜYÜK ASKER BİZİM ASKER"
    const bannerRect = Rect.fromLTWH(16, 113, 358, 25);
    // Köşe bağlama ipleri
    final ropePaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1.6;
    canvas.drawLine(const Offset(8, 118), const Offset(18, 116), ropePaint);
    canvas.drawLine(const Offset(8, 134), const Offset(18, 136), ropePaint);
    canvas.drawLine(const Offset(382, 118), const Offset(372, 116), ropePaint);
    canvas.drawLine(const Offset(382, 134), const Offset(372, 136), ropePaint);

    // Pankart hafif gölgesi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bannerRect.shift(const Offset(0, 2)),
        const Radius.circular(3.5),
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.34),
    );
    // Pankart bez gövdesi (kırmızı kenarlıklı parlak beyaz bez pankart)
    final bannerRRect = RRect.fromRectAndRadius(
      bannerRect,
      const Radius.circular(3.5),
    );
    canvas.drawRRect(bannerRRect, Paint()..color = const Color(0xFFFFFBEB));
    // Üst ve alt kırmızı şerit detayı
    canvas.drawRect(
      const Rect.fromLTWH(18, 114.5, 354, 2.4),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawRect(
      const Rect.fromLTWH(18, 134.1, 354, 2.4),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawRRect(
      bannerRRect,
      Paint()
        ..color = const Color(0xFFB91C1C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    // Sol ve sağ köşede küçük kırmızı yıldız/süsleme noktaları
    for (final sx in const [28.0, 362.0]) {
      canvas.drawCircle(
        Offset(sx, 125.5),
        3.2,
        Paint()..color = const Color(0xFFDC2626),
      );
    }
    _drawText(
      canvas,
      'EN BÜYÜK ASKER BİZİM ASKER',
      const Offset(195, 125.5),
      fontSize: 13.0,
      color: const Color(0xFFB91C1C),
      bold: true,
    );
  }

  void _drawBusRoadAndPlatforms(Canvas canvas) {
    final nf = vm.level.nightFactor.clamp(0.0, 1.0);

    // Asfalt otobüs geçiş yolu (peronlar arası!)
    canvas.drawRect(
      const Rect.fromLTWH(0, 138, 390, 96),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF475569),
          const Color(0xFF1E293B),
          nf * 0.65,
        )!,
    );
    // Yol şerit çizgileri
    final lanePaint = Paint()
      ..color = const Color(0xFFFDE047).withValues(alpha: 0.55)
      ..strokeWidth = 2.0;
    for (var x = 10.0; x < 380.0; x += 32.0) {
      canvas.drawLine(Offset(x, 174), Offset(x + 18, 174), lanePaint);
    }

    // Peron kaldırım bordürü (sarı-siyah güvenlik çizgisi!)
    for (var i = 0; i < 20; i++) {
      canvas.drawRect(
        Rect.fromLTWH(i * 19.5, 234, 19.5, 8),
        Paint()
          ..color = i.isEven
              ? const Color(0xFFEAB308)
              : const Color(0xFF1E293B),
      );
    }

    // Geniş otogar beton/karo peron zemini
    final platTop = Color.lerp(
      const Color(0xFFCBD5E1),
      const Color(0xFF64748B),
      nf * 0.55,
    )!;
    final platBottom = Color.lerp(
      const Color(0xFF94A3B8),
      const Color(0xFF475569),
      nf * 0.55,
    )!;
    canvas.drawRect(
      const Rect.fromLTWH(0, 242, 390, 452),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [platTop, platBottom],
        ).createShader(const Rect.fromLTWH(0, 242, 390, 452)),
    );

    // Karo çizgileri
    final tilePaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;
    for (var y = 276.0; y < 588.0; y += 38.0) {
      canvas.drawLine(Offset(0, y), Offset(390, y), tilePaint);
    }
    for (var x = 39.0; x < 390.0; x += 39.0) {
      canvas.drawLine(Offset(x, 242), Offset(x, 588), tilePaint);
    }

    // Peron ortasında sıcak uğurlama halay alanı dairesi (hafif kırmızı-altın)
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(195, 434), width: 224, height: 126),
      Paint()..color = const Color(0xFFDC2626).withValues(alpha: 0.08),
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(195, 434), width: 224, height: 126),
      Paint()
        ..color = const Color(0xFFF59E0B).withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // Alt simitçi kaldırım bandı
    canvas.drawRect(
      const Rect.fromLTWH(0, 588, 390, 106),
      Paint()..color = const Color(0xFF334155),
    );
    canvas.drawLine(
      const Offset(0, 588),
      const Offset(390, 588),
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..strokeWidth = 2.6,
    );
  }

  void _drawPlatformBenchesAndProps(Canvas canvas) {
    // Sol ve sağ otogar bekleme bankları (akrabaların kenarında!)
    for (final bx in const [18.0, 344.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx, 356, 28, 128),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFF78350F),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bx + 4, 360, 20, 120),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF92400E),
      );
    }

    // Peron kenarında bavullar (asker valizi ve çantalar)
    for (final (sx, sy, col) in const [
      (84.0, 272.0, Color(0xFF1D4ED8)),
      (98.0, 276.0, Color(0xFFDC2626)),
      (292.0, 272.0, Color(0xFF15803D)),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(sx, sy, 14, 18),
          const Radius.circular(3),
        ),
        Paint()..color = col,
      );
      canvas.drawRect(
        Rect.fromLTWH(sx + 4, sy - 3, 6, 3),
        Paint()..color = const Color(0xFF1E293B),
      );
    }

    // Yere serpilmiş renkli uğurlama konfetileri
    final confettiColors = [
      const Color(0xFFEF4444),
      const Color(0xFFFACC15),
      const Color(0xFFFFFFFF),
      const Color(0xFF38BDF8),
    ];
    for (var i = 0; i < 24; i++) {
      final cx = 36.0 + ((i * 53) % 320);
      final cy = 266.0 + ((i * 41) % 290);
      canvas.drawCircle(
        Offset(cx, cy),
        2.1,
        Paint()
          ..color = confettiColors[i % confettiColors.length].withValues(
            alpha: 0.65,
          ),
      );
    }
  }

  /// Perona yanaşmış SABİT markasız şehirlerarası yolcu otobüsü!
  /// Otobüs hareket etmez; bagaj kapağı & yolcu kapısı açık, dörtlüleri yanık halde
  /// peronda bekler ve tüm asker uğurlaması hemen otobüsün yanında gerçekleşir.
  void _drawParkedIntercityBus(Canvas canvas, OtogarPassingBus bus) {
    final cx = bus.x;
    const cy = AskerUgurlamaLayout.busLaneY;
    const busWidth = 268.0;
    const busHeight = 62.0;

    // Park halindeki otobüsün zemin gölgesi
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, cy + 33),
        width: busWidth + 14,
        height: 15,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.40),
    );

    final bodyRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: busWidth,
      height: busHeight,
    );

    // Tavan klima ünitesi
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx - 12, bodyRect.top - 3),
          width: 76,
          height: 7,
        ),
        const Radius.circular(3.5),
      ),
      Paint()..color = const Color(0xFFE2E8F0),
    );

    // Ana otobüs gövdesi (beyaz-lacivert-kırmızı şeritli, tamamen markasız & yazısız)
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(10)),
      Paint()..color = const Color(0xFFF8FAFC),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, const Radius.circular(10)),
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Kırmızı-lacivert yan şeritler
    canvas.drawRect(
      Rect.fromLTWH(bodyRect.left + 4, cy + 4, bodyRect.width - 8, 6.5),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawRect(
      Rect.fromLTWH(bodyRect.left + 4, cy + 10.5, bodyRect.width - 8, 4.5),
      Paint()..color = const Color(0xFF1E3A8A),
    );

    // 7 adet sıcak aydınlatmalı yolcu penceresi
    for (var i = 0; i < 7; i++) {
      final wx = bodyRect.left + 12 + i * 31.0;
      final winRect = Rect.fromLTWH(wx, cy - 22, 26, 20);
      canvas.drawRRect(
        RRect.fromRectAndRadius(winRect, const Radius.circular(3.5)),
        Paint()..color = const Color(0xFF0F172A),
      );
      // İç kabin sıcak ışık yansıması + perde detayı
      canvas.drawRect(
        Rect.fromLTWH(wx + 2, cy - 20, 22, 10),
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.24),
      );
      canvas.drawRect(
        Rect.fromLTWH(wx + 2, cy - 20, 4, 16),
        Paint()..color = const Color(0xFF991B1B).withValues(alpha: 0.55),
      );
    }

    // Sağ ön panoramik sürücü camı & ayna
    final frontWin = RRect.fromRectAndRadius(
      Rect.fromLTWH(bodyRect.right - 34, cy - 22, 27, 22),
      const Radius.circular(4),
    );
    canvas.drawRRect(frontWin, Paint()..color = const Color(0xFF1E293B));
    canvas.drawRect(
      Rect.fromLTWH(bodyRect.right - 31, cy - 19, 18, 6),
      Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.34),
    );
    // Yan ayna
    canvas.drawLine(
      Offset(bodyRect.right - 2, cy - 12),
      Offset(bodyRect.right + 7, cy - 12),
      Paint()
        ..color = const Color(0xFF334155)
        ..strokeWidth = 2.0,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bodyRect.right + 5, cy - 16, 4.5, 11),
        const Radius.circular(1.5),
      ),
      Paint()..color = const Color(0xFF1E293B),
    );

    // Açık yolcu biniş kapısı (perona bakan sıcak basamak ışığı!)
    final doorRect = Rect.fromLTWH(bodyRect.right - 46, cy - 6, 16, 34);
    canvas.drawRect(doorRect, Paint()..color = const Color(0xFF0F172A));
    canvas.drawRect(
      Rect.fromLTWH(
        doorRect.left + 2,
        doorRect.top + 3,
        doorRect.width - 4,
        doorRect.height - 6,
      ),
      Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.36),
    );
    // Perona düşen kapı ışığı halısı
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(doorRect.center.dx, cy + 36),
        width: 32,
        height: 10,
      ),
      Paint()..color = const Color(0xFFFEF08A).withValues(alpha: 0.28),
    );

    // Geniş AÇIK BAGAJ BÖLÜMÜ (Muavin hemen buradan bavul yüklüyor!)
    final bayRect = Rect.fromCenter(
      center: Offset(cx - 12, cy + 21),
      width: 88,
      height: 15,
    );
    canvas.drawRect(bayRect, Paint()..color = const Color(0xFF0F172A));
    // Yukarı kalkmış bagaj kapağı
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(bayRect.left - 2, bayRect.top - 6, bayRect.width + 4, 6),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFCBD5E1),
    );
    // Bagaj içine dizilmiş renkli asker bavulları
    for (final (lx, lw, col) in const [
      (6.0, 16.0, Color(0xFF2563EB)),
      (25.0, 18.0, Color(0xFFDC2626)),
      (46.0, 16.0, Color(0xFF16A34A)),
      (65.0, 16.0, Color(0xFFD97706)),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(bayRect.left + lx, bayRect.top + 3, lw, 10),
          const Radius.circular(2),
        ),
        Paint()..color = col,
      );
    }

    // Sabit bekleyen otobüsün hafif park farı + yanıp sönen dörtlü ikaz lambaları!
    final hazardOn = sin(bus.hazardPhase) > 0.0;
    if (hazardOn) {
      for (final hx in [bodyRect.left + 4, bodyRect.right - 4]) {
        canvas.drawCircle(
          Offset(hx, cy + 16),
          7.5,
          Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.36),
        );
        canvas.drawCircle(
          Offset(hx, cy + 16),
          3.4,
          Paint()..color = const Color(0xFFFDE047),
        );
      }
    }
    // Arka park lambası (sabit kırmızı)
    canvas.drawCircle(
      Offset(bodyRect.left + 4, cy + 9),
      2.6,
      Paint()..color = const Color(0xFFEF4444),
    );
    // Ön park farı (sabit sıcak beyaz)
    canvas.drawCircle(
      Offset(bodyRect.right - 4, cy + 10),
      3.0,
      Paint()..color = const Color(0xFFFEF9C3),
    );

    // Sabit tekerlekler (peron kenarına yanaşmış)
    for (final wx in [cx - 86, cx + 68]) {
      canvas.drawCircle(
        Offset(wx, cy + 29),
        10.5,
        Paint()..color = const Color(0xFF111827),
      );
      canvas.drawCircle(
        Offset(wx, cy + 29),
        4.6,
        Paint()..color = const Color(0xFFCBD5E1),
      );
    }
  }
}
