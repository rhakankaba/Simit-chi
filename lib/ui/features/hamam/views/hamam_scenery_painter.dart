part of 'hamam_painter.dart';

/// Türk Hamamı kubbe, mermer revak, havuz, kurna kabinleri ve buhar çizimleri.
extension HamamSceneryPainter on HamamPainter {
  /// 1. Parlak kubbe, filgözü ışıkları, revak arkası mermer galeri duvarı ve ıslak mermer zemin.
  void _drawDomeGalleryAndFloor(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;
    const h = SharedThrowMechanics.worldHeight;
    final cols = HamamLayout.columns;

    // A. Üst gümüş-fildişi kubbe yüzeyi
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, 300),
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.0, -0.78),
          radius: 1.18,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFFF1F5F9),
            Color(0xFFCBD5E1),
            Color(0xFF94A3B8),
          ],
          stops: [0.0, 0.34, 0.72, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, w, 300)),
    );

    // Kubbede eş merkezli ışıklı filgözü delikleri (referans fotoğraftaki gibi!)
    for (final row in const [
      (26.0, 5, 126.0, 8.2),
      (54.0, 8, 178.0, 7.2),
      (84.0, 10, 226.0, 6.0),
    ]) {
      final (ry, count, spread, rad) = row;
      for (var i = 0; i < count; i++) {
        final t = count == 1 ? 0.5 : i / (count - 1);
        final fx = 195.0 + (t - 0.5) * spread * 1.56;
        final fy = ry + pow((t - 0.5) * 2, 2) * 12.0;
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(fx, fy),
            width: rad * 1.45,
            height: rad,
          ),
          Paint()..color = const Color(0xFFFFFFFF).withValues(alpha: 0.94),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(fx, fy),
            width: rad * 1.45,
            height: rad,
          ),
          Paint()
            ..color = const Color(0xFF94A3B8).withValues(alpha: 0.45)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0,
        );
      }
    }

    // B. Islak, parlak gümüş-gri damarlı perspektif mermer zemin (tüm zemin alanı)
    canvas.drawRect(
      const Rect.fromLTWH(0, 278, w, h - 278),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFDCE3EC),
            Color(0xFFEDF2F7),
            Color(0xFFD5DEE8),
            Color(0xFFB8C4D4),
          ],
        ).createShader(const Rect.fromLTWH(0, 278, w, h - 278)),
    );

    // C. Revak kemerlerinin arkasındaki iç galeri duvarı (5 açıklığın her birinin fonu!)
    // Kubbe kasnağı eğrisi: yumuşak ve orantılı yay (kenarlara doğru hafifçe yukarı açılır)
    double drumY(double x) {
      final nx = (x - 195.0) / 195.0;
      return 104.0 - 28.0 * nx * nx;
    }

    // Ön sütunların dışındaki yan galeri gölge duvarları (C0 solu & C5 sağı)
    for (final left in const [true, false]) {
      final col = left ? cols.first : cols.last;
      final edgeX = left ? 0.0 : w;
      final sideWall = Path()
        ..moveTo(edgeX, drumY(edgeX))
        ..lineTo(col.x, drumY(col.x))
        ..lineTo(col.x, col.baseY)
        ..lineTo(edgeX, col.baseY + 34)
        ..close();
      canvas.drawPath(
        sideWall,
        Paint()..color = const Color(0xFF94A3B8).withValues(alpha: 0.72),
      );
    }

    // Sütun kaideleri boyunca uzanan kesintisiz arka duvar + alt yatay gri mermer lambri
    for (var i = 0; i < cols.length - 1; i++) {
      final a = cols[i];
      final b = cols[i + 1];
      // Kemerin arka galeri duvarı (sütunların hafif gerisinde, koyu gölgeli derinlik)
      final bayWall = Path()
        ..moveTo(a.x, drumY(a.x))
        ..lineTo(b.x, drumY(b.x))
        ..lineTo(b.x, b.baseY)
        ..lineTo(a.x, a.baseY)
        ..close();
      canvas.drawPath(
        bayWall,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Color(0xFFDCE4EE),
              Color(0xFFCBD5E1),
              Color(0xFFB3C0D0),
            ],
          ).createShader(Rect.fromPoints(Offset(a.x, drumY(a.x)), b.base)),
      );

      // Fotoğraftaki gibi alt 1/3 yükseklikte yatay gri damarlı mermer duvar kaplaması (lambri)
      final dadoTopA = a.baseY - (a.baseY - a.capitalY) * 0.34;
      final dadoTopB = b.baseY - (b.baseY - b.capitalY) * 0.34;
      final dadoPath = Path()
        ..moveTo(a.x, dadoTopA)
        ..lineTo(b.x, dadoTopB)
        ..lineTo(b.x, b.baseY)
        ..lineTo(a.x, a.baseY)
        ..close();
      canvas.drawPath(
        dadoPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Color(0xFFCBD5E1),
              Color(0xFF94A3B8),
              Color(0xFFB0BCCB),
            ],
          ).createShader(Rect.fromPoints(Offset(a.x, dadoTopA), b.base)),
      );
      // Lambri üst korniş çıtası
      canvas.drawLine(
        Offset(a.x, dadoTopA),
        Offset(b.x, dadoTopB),
        Paint()
          ..color = const Color(0xFF64748B).withValues(alpha: 0.72)
          ..strokeWidth = 2.0,
      );
      // Yatay koyu mermer damar şeridi
      final midDadoA = (dadoTopA + a.baseY) * 0.5;
      final midDadoB = (dadoTopB + b.baseY) * 0.5;
      canvas.drawLine(
        Offset(a.x, midDadoA),
        Offset(b.x, midDadoB),
        Paint()
          ..color = const Color(0xFF64748B).withValues(alpha: 0.32)
          ..strokeWidth = 3.0,
      );
    }

    // D. Arka orta kemer duvarında (C2 ve C3 tam ortasında!) ikonik MAVİ-BEYAZ YILDIZ MADALYONU
    _drawStarMedallion(canvas, const Offset(195, 214), 21.5);

    // E. Perspektif dairesel/ışınsal mermer zemin plakaları (havuzun etrafından dışa doğru)
    final floorLine = Paint()
      ..color = const Color(0xFF64748B).withValues(alpha: 0.22)
      ..strokeWidth = 1.1;
    const c = HamamLayout.poolCenter;
    for (final (rx, ry) in const [
      (90.0, 64.0),
      (124.0, 88.0),
      (162.0, 118.0),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: c, width: rx * 2, height: ry * 2),
        floorLine..style = PaintingStyle.stroke,
      );
    }
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6;
      canvas.drawLine(
        Offset(c.dx + cos(a) * 76, c.dy + sin(a) * 54),
        Offset(c.dx + cos(a) * 185, c.dy + sin(a) * 136),
        floorLine,
      );
    }

    // Islak mermerde kubbe ışığı yansımaları
    final sheen = Paint()..color = Colors.white.withValues(alpha: 0.28);
    canvas.drawOval(const Rect.fromLTWH(125, 498, 140, 20), sheen);
    canvas.drawOval(const Rect.fromLTWH(138, 562, 114, 18), sheen);
  }

  /// 3. Kurna kabinlerini çerçeveleyen 6 perspektif mermer sütun, yarım daire kemerler ve gergi demirleri!
  /// Gerçek iç mekan kubbe perspektifi: sütun başlıkları kenarlara doğru YUKARI, kaideleri AŞAĞI açılır.
  void _drawColonnadeAndArches(Canvas canvas) {
    final cols = HamamLayout.columns;
    const w = SharedThrowMechanics.worldWidth;

    final spandrelPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0)],
      ).createShader(const Rect.fromLTWH(0, 56, w, 140));

    final archOuter = Paint()
      ..color = const Color(0xFF475569).withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6;
    final archInner = Paint()
      ..color = const Color(0xFFFFFFFF).withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final tieRodPaint = Paint()
      ..color = const Color(0xFF475569).withValues(alpha: 0.62)
      ..strokeWidth = 1.3;

    double drumY(double x) {
      final nx = (x - 195.0) / 195.0;
      return 104.0 - 28.0 * nx * nx;
    }

    // 5 ana kemer açıklığı (her biri C[i] ile C[i+1] sütunlarını bağlar — dengeli simetrik yaylar)
    for (var i = 0; i < cols.length - 1; i++) {
      final a = cols[i];
      final b = cols[i + 1];
      final midX = (a.x + b.x) * 0.5;
      final spanX = (b.x - a.x).abs();
      final rise = (spanX * 0.42).clamp(24.0, 40.0);
      final apexY = (a.capitalY + b.capitalY) * 0.5 - rise;

      // Kemer üstü mermer alınlık (spandrel — kesintisiz kubbe kasnağı eğrisine oturur)
      final spandrel = Path()
        ..moveTo(a.x, drumY(a.x))
        ..quadraticBezierTo(midX, drumY(midX) - 2, b.x, drumY(b.x))
        ..lineTo(b.x, b.capitalY)
        ..quadraticBezierTo(midX, apexY, a.x, a.capitalY)
        ..close();
      canvas.drawPath(spandrel, spandrelPaint);

      // Kemer altı derinlik gölgesi (3B kabartma hissi)
      canvas.drawPath(
        Path()
          ..moveTo(a.x, a.capitalY + 3.5)
          ..quadraticBezierTo(midX, apexY + 4.5, b.x, b.capitalY + 3.5),
        Paint()
          ..color = const Color(0xFF334155).withValues(alpha: 0.28)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.2,
      );

      // Kemer profili (dış gölge + iç parlak mermer silme)
      final archPath = Path()
        ..moveTo(a.x, a.capitalY)
        ..quadraticBezierTo(midX, apexY, b.x, b.capitalY);
      canvas.drawPath(archPath, archOuter);
      canvas.drawPath(
        Path()
          ..moveTo(a.x, a.capitalY - 3.0)
          ..quadraticBezierTo(midX, apexY - 3.0, b.x, b.capitalY - 3.0),
        archInner,
      );

      // Fotoğraftaki ince demir gergi çubuğu (tie-rod)
      canvas.drawLine(
        Offset(a.x, a.capitalY - 1),
        Offset(b.x, b.capitalY - 1),
        tieRodPaint,
      );
    }

    // Kesintisiz mermer kubbe kasnağı kornişi (kemerlerin hemen üstünde)
    final cornice = Path()..moveTo(0, drumY(0));
    for (var x = 15.0; x <= w; x += 15.0) {
      cornice.lineTo(x, drumY(x));
    }
    canvas.drawPath(
      cornice,
      Paint()
        ..color = const Color(0xFF64748B).withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawPath(
      cornice.shift(const Offset(0, -2.0)),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Ön iki sütundan (C0 ve C5) ekran dışına devam eden yan kemer başlangıçları
    final leftStart = cols.first;
    final rightEnd = cols.last;
    canvas.drawPath(
      Path()
        ..moveTo(-14, 86)
        ..quadraticBezierTo(0, 94, leftStart.x, leftStart.capitalY),
      archOuter,
    );
    canvas.drawPath(
      Path()
        ..moveTo(rightEnd.x, rightEnd.capitalY)
        ..quadraticBezierTo(w, 94, w + 14, 86),
      archOuter,
    );

    // 6 mermer sütun (arkadan öne: C2, C3 -> C1, C4 -> C0, C5)
    for (final idx in const [2, 3, 1, 4, 0, 5]) {
      final col = cols[idx];
      final halfW = col.width * 0.5;
      final isFront = idx == 0 || idx == 5;

      // Sütun gölgesi (zeminde havuza doğru hafif uzanır)
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(col.x, col.baseY + 3),
          width: col.width * 1.9,
          height: isFront ? 12 : 8,
        ),
        Paint()..color = Colors.black.withValues(alpha: 0.24),
      );

      // Silindirik damarlı mermer sütun gövdesi
      final shaftRect = Rect.fromLTRB(
        col.x - halfW,
        col.capitalY + 6,
        col.x + halfW,
        col.baseY - 6,
      );
      canvas.drawRect(
        shaftRect,
        Paint()
          ..shader = LinearGradient(
            colors: isFront
                ? const [
                    Color(0xFF334155),
                    Color(0xFF94A3B8),
                    Color(0xFFE2E8F0),
                    Color(0xFF64748B),
                    Color(0xFF334155),
                  ]
                : const [
                    Color(0xFF64748B),
                    Color(0xFFE2E8F0),
                    Color(0xFFF8FAFC),
                    Color(0xFF94A3B8),
                    Color(0xFF475569),
                  ],
          ).createShader(shaftRect),
      );

      // Fotoğraftaki sütun başlığı altındaki koyu bronz/mermer bilezik
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(col.x, col.capitalY + 8),
          width: col.width + 3,
          height: isFront ? 5.0 : 3.2,
        ),
        Paint()..color = const Color(0xFF334155),
      );

      // Oymalı Osmanlı/Korint mermer sütun başlığı
      final capRect = Rect.fromCenter(
        center: Offset(col.x, col.capitalY),
        width: col.width + (isFront ? 12 : 7),
        height: isFront ? 13 : 9,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(capRect, const Radius.circular(2.5)),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1), Color(0xFF94A3B8)],
          ).createShader(capRect),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(capRect, const Radius.circular(2.5)),
        Paint()
          ..color = const Color(0xFF475569)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );

      // Basamaklı mermer sütun kaidesi (zemine sağlam basar)
      final baseUpper = Rect.fromCenter(
        center: Offset(col.x, col.baseY - 4),
        width: col.width + (isFront ? 8 : 5),
        height: isFront ? 7 : 5,
      );
      final baseLower = Rect.fromCenter(
        center: Offset(col.x, col.baseY + 1),
        width: col.width + (isFront ? 14 : 9),
        height: isFront ? 7 : 5,
      );
      canvas.drawRect(baseUpper, Paint()..color = const Color(0xFFCBD5E1));
      canvas.drawRect(baseLower, Paint()..color = const Color(0xFF94A3B8));
      canvas.drawRect(
        baseLower,
        Paint()
          ..color = const Color(0xFF475569)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }
  }

  /// Arka kemer duvarındaki mavi-beyaz 8 kollu Osmanlı yıldız madalyonu!
  void _drawStarMedallion(Canvas canvas, Offset center, double r) {
    canvas.drawCircle(
      center,
      r,
      Paint()..color = const Color(0xFFF1F5F9).withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = const Color(0xFF3B82F6).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    final petalPaint = Paint()
      ..color = const Color(0xFF1D4ED8).withValues(alpha: 0.58);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      final tip = Offset(
        center.dx + cos(a) * (r - 2),
        center.dy + sin(a) * (r - 2),
      );
      final p1 = Offset(
        center.dx + cos(a - 0.24) * (r * 0.45),
        center.dy + sin(a - 0.24) * (r * 0.45),
      );
      final p2 = Offset(
        center.dx + cos(a + 0.24) * (r * 0.45),
        center.dy + sin(a + 0.24) * (r * 0.45),
      );
      final petal = Path()
        ..moveTo(center.dx, center.dy)
        ..lineTo(p1.dx, p1.dy)
        ..lineTo(tip.dx, tip.dy)
        ..lineTo(p2.dx, p2.dy)
        ..close();
      canvas.drawPath(petal, petalPaint);
    }
    canvas.drawCircle(
      center,
      r * 0.24,
      Paint()..color = const Color(0xFFF8FAFC),
    );
    canvas.drawCircle(
      center,
      r * 0.12,
      Paint()..color = const Color(0xFF1E40AF).withValues(alpha: 0.7),
    );
  }

  /// Ortada referans fotoğraftaki gibi basamaklı, siyah şeritli SEKİZGEN MERMER HAVUZ!
  void _drawCentralPool(Canvas canvas) {
    const c = HamamLayout.poolCenter;
    const rx = HamamLayout.poolRadiusX;
    const ry = HamamLayout.poolRadiusY;
    final t = vm.elapsedTime;

    Path octagon(double radX, double radY, {double dy = 0}) {
      final path = Path();
      for (var i = 0; i < 8; i++) {
        final a = -pi / 8 + i * pi / 4;
        final px = c.dx + cos(a) * radX;
        final py = c.dy + dy + sin(a) * radY;
        if (i == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      return path..close();
    }

    // 1. Sekizgen mermer havuzun 3B basamaklı ön duvarı & gölgesi
    canvas.drawPath(
      octagon(rx + 16, ry + 13, dy: 14),
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );
    canvas.drawPath(
      octagon(rx + 15, ry + 12, dy: 9),
      Paint()..color = const Color(0xFF64748B),
    );
    canvas.drawPath(
      octagon(rx + 15, ry + 12, dy: 9),
      Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // 2. Üst mermer sekizgen kenarlık (gümüş-beyaz mermer)
    final outerOct = octagon(rx + 14, ry + 11);
    canvas.drawPath(
      outerOct,
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFF8FAFC), Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
            ).createShader(
              Rect.fromCenter(
                center: c,
                width: (rx + 14) * 2,
                height: (ry + 11) * 2,
              ),
            ),
    );
    canvas.drawPath(
      outerOct,
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // 3. Fotoğraftaki ikonik KOYU MERMER SEKİZGEN ŞERİT kakması!
    canvas.drawPath(
      octagon(rx + 6, ry + 5),
      Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );

    // 4. İçeride berrak turkuaz sekizgen havuz suyu
    final waterOct = octagon(rx - 1, ry - 1);
    canvas.drawPath(
      waterOct,
      Paint()
        ..shader =
            const RadialGradient(
              colors: [Color(0xFF67E8F9), Color(0xFF06B6D4), Color(0xFF0E7490)],
            ).createShader(
              Rect.fromCenter(center: c, width: rx * 2, height: ry * 2),
            ),
    );

    // Hareketli perspektif su dalgaları
    for (var i = 0; i < 3; i++) {
      final phase = (t * 0.52 + i * 0.33) % 1.0;
      canvas.drawOval(
        Rect.fromCenter(
          center: c,
          width: (18 + phase * (rx * 1.45)),
          height: (12 + phase * (ry * 1.45)),
        ),
        Paint()
          ..color = Colors.white.withValues(alpha: (1 - phase) * 0.36)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    // Ortada küçük oymalı mermer fıskiye çanağı
    canvas.drawOval(
      Rect.fromCenter(center: c.translate(0, 2), width: 20, height: 14),
      Paint()..color = const Color(0xFF475569).withValues(alpha: 0.4),
    );
    canvas.drawOval(
      Rect.fromCenter(center: c, width: 16, height: 11),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.drawCircle(
      c.translate(0, -2),
      3.4,
      Paint()..color = const Color(0xFFCBD5E1),
    );
  }

  /// 2. Her kurnayı bağlı olduğu İKİ MERMER SÜTUNUN TAM ORTASINDA kendi mermer kabini içinde çizer!
  void _drawMarbleKurnaCabin(
    Canvas canvas,
    HamamKurnaDefinition k, {
    required bool isActive,
  }) {
    final colA = HamamLayout.columns[k.leftColIndex];
    final colB = HamamLayout.columns[k.rightColIndex];
    final p = k.kurnaPos;
    const center = HamamLayout.rotundaCenter;

    // İki sütun kaidesinden havuza doğru içe uzanan perspektif mermer kabin zemini!
    Offset stepInward(Offset base, double amount) {
      final v = center - base;
      final len = max(1.0, v.distance);
      return base + Offset(v.dx / len * amount, v.dy / len * amount);
    }

    final isFrontBay = k.id == 0 || k.id == 1;
    final inset = k.isTopArch ? 32.0 : (isFrontBay ? 38.0 : 35.0);
    final depthScale = k.isTopArch ? 0.88 : (isFrontBay ? 1.04 : 0.94);
    final inA = stepInward(colA.base, inset);
    final inB = stepInward(colB.base, inset);

    final cabinFloor = Path()
      ..moveTo(colA.base.dx, colA.base.dy)
      ..lineTo(colB.base.dx, colB.base.dy)
      ..lineTo(inB.dx, inB.dy)
      ..lineTo(inA.dx, inA.dy)
      ..close();

    canvas.drawPath(
      cabinFloor,
      Paint()
        ..color = isActive
            ? const Color(0xFFF8FAFC).withValues(alpha: 0.84)
            : const Color(0xFFCBD5E1).withValues(alpha: 0.48),
    );

    // Kabin mermer seki kenar çizgisi (aktif kabinde sıcak altın-mermer vurgu)
    canvas.drawPath(
      cabinFloor,
      Paint()
        ..color = isActive
            ? const Color(0xFFD97706).withValues(alpha: 0.58)
            : const Color(0xFF64748B).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isActive ? 1.8 : 1.1,
    );

    // İki sütunun kaidesinden içe uzanan alçak oymalı MERMER BÖLME DUVARLARI (mermer kabin yanları!)
    final partitionFill = Paint()..color = const Color(0xFFE2E8F0);
    final partitionStroke = Paint()
      ..color = const Color(0xFF64748B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    for (final (outerPt, innerPt) in [(colA.base, inA), (colB.base, inB)]) {
      final midInner = Offset.lerp(outerPt, innerPt, 0.72)!;
      final wallH = 14.5 * depthScale;
      final wallPath = Path()
        ..moveTo(outerPt.dx, outerPt.dy - wallH)
        ..lineTo(midInner.dx, midInner.dy - wallH * 0.65)
        ..lineTo(midInner.dx, midInner.dy)
        ..lineTo(outerPt.dx, outerPt.dy)
        ..close();
      canvas.drawPath(wallPath, partitionFill);
      canvas.drawPath(wallPath, partitionStroke);
    }

    // Derinliğe göre ölçeklenen kurna aynası, kurna teknesi, musluk, tas ve nalınlar
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.scale(depthScale, depthScale);

    // Arka duvarda oymalı mermer kurna aynası (fotoğraftaki taş kurna panosu)
    final mirrorRect = Rect.fromCenter(
      center: const Offset(0, -14),
      width: 24,
      height: 22,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        mirrorRect,
        topLeft: const Radius.circular(11),
        topRight: const Radius.circular(11),
        bottomLeft: const Radius.circular(2),
        bottomRight: const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFF1F5F9),
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        mirrorRect,
        topLeft: const Radius.circular(11),
        topRight: const Radius.circular(11),
        bottomLeft: const Radius.circular(2),
        bottomRight: const Radius.circular(2),
      ),
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Oymalı mermer kurna teknesi (iki sütunun TAM ORTASINDA!)
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 3), width: 30, height: 20),
      Paint()..color = Colors.black.withValues(alpha: 0.2),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 30, height: 20),
      Paint()..color = const Color(0xFFF8FAFC),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 30, height: 20),
      Paint()
        ..color = const Color(0xFF64748B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 20, height: 12),
      Paint()
        ..color = isActive
            ? const Color(0xFF38BDF8).withValues(alpha: 0.85)
            : const Color(0xFF94A3B8).withValues(alpha: 0.45),
    );

    // Pirinç musluklar (kurna aynasının üstünde)
    const tapPos = Offset(0, -12);
    canvas.drawCircle(
      tapPos.translate(-4.0, 0),
      2.6,
      Paint()..color = const Color(0xFFD97706),
    );
    canvas.drawCircle(
      tapPos.translate(4.0, 0),
      2.6,
      Paint()..color = const Color(0xFFF59E0B),
    );
    if (isActive) {
      canvas.drawLine(
        tapPos.translate(0, 2),
        Offset.zero,
        Paint()
          ..color = const Color(0xFFE0F2FE).withValues(alpha: 0.92)
          ..strokeWidth = 1.8,
      );
    }

    // Parlak bakır tas
    final tasPos = k.isTopArch
        ? const Offset(21, -1)
        : Offset(k.isLeftSide ? 11 : -11, 14);
    canvas.drawCircle(tasPos, 4.8, Paint()..color = const Color(0xFFB45309));
    canvas.drawCircle(tasPos, 3.1, Paint()..color = const Color(0xFFF59E0B));

    // Ahşap nalınlar
    final nalinPos = k.isTopArch
        ? const Offset(-21, -1)
        : Offset(k.isLeftSide ? 11 : -11, -14);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: nalinPos, width: 8.5, height: 4.2),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: nalinPos.translate(0, 5.0),
          width: 8.5,
          height: 4.2,
        ),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.restore();
  }

  void _drawDomeLightAndSteam(Canvas canvas) {
    final t = vm.elapsedTime;
    // Kubbedeki ışık deliklerinden süzülen sıcak ışık hüzmeleri (çok hafif şeffaf)
    for (final cx in const [96.0, 195.0, 294.0]) {
      final beam = Path()
        ..moveTo(cx - 10, 34)
        ..lineTo(cx + 10, 34)
        ..lineTo(cx + 46, 310)
        ..lineTo(cx - 46, 310)
        ..close();
      canvas.drawPath(
        beam,
        Paint()..color = const Color(0xFFFEF9C3).withValues(alpha: 0.08),
      );
    }

    // Yalnızca atmosferik hafif buhar (hedefleri ve nişanı ASLA kapatmaz!)
    final steamPaint = Paint()..color = Colors.white.withValues(alpha: 0.09);
    for (var i = 0; i < 6; i++) {
      final sx =
          (i * 74.0 + t * 14.0) % (SharedThrowMechanics.worldWidth + 60) - 30;
      final sy = 158.0 + (i % 3) * 140.0 + sin(t * 1.4 + i) * 12;
      canvas.drawOval(
        Rect.fromCenter(center: Offset(sx, sy), width: 64, height: 22),
        steamPaint,
      );
    }

    // Minik düşen su damlaları
    final dropPaint = Paint()
      ..color = const Color(0xFFE0F2FE).withValues(alpha: 0.42);
    for (var i = 0; i < 5; i++) {
      final dx = 48.0 + i * 74.0;
      final dy = (130.0 + (t * 95.0 + i * 115.0) % 420.0);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(dx, dy), width: 2.5, height: 6.5),
        dropPaint,
      );
    }
  }
}
