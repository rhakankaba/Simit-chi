import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/anitkabir_models.dart';
import '../../../core/simitci_2d_painter.dart';
import '../view_models/anitkabir_view_model.dart';

/// "Final: Anıtkabir" sahne çizeri.
/// Renkli, realistik ve vakur üslup: açık mavi gökyüzünden sıcak gün batımına geçiş,
/// Anıtkabir Şeref Holü, kapıda hareketsiz 2 nöbetçi asker, resmi 3:2 oranlı ve renkli
/// dalgalanan Türk bayrağı, ön meydanda yalnızca Hayri Amca, veda anı fotoğrafları.
class AnitkabirPainter extends CustomPainter {
  AnitkabirPainter({required this.vm}) : super(repaint: vm);

  final AnitkabirViewModel vm;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // 1. Açık mavi gökyüzü -> ufukta gün batımına dönen sıcak altın ışık
    _drawSunsetSky(canvas, 0.0);

    // 2. Anıtkabir, 2 hareketsiz nöbetçi asker, yerinde sağa doğru vakur dalgalanan Türk bayrağı, Hayri Amca ve çocuk
    _drawAnitkabirAndPlaza(canvas);
    _drawHonorGuards(canvas);
    _drawTurkishFlag(
      canvas,
      poleBase: const Offset(310, 276),
      poleTopY: 50.0,
      flagHeight: 46.0,
    );

    // Nişan çizgisi & halka (yalnızca playing aşamasında ve Hayri Amca'nın çevresinde!)
    if (vm.phase == AnitkabirPhase.playing) {
      _drawGentleAim(canvas);
    }

    _drawHayriAmcaAndChild(canvas);

    // Nazik yayla uçan simit
    if (vm.activeSimit != null) {
      _drawGentleFlyingSimit(canvas, vm.activeSimit!);
    }

    // 3. Veda anı fotoğrafları (kıraathane -> vapur -> pazar -> hamam -> piknik)
    if (vm.phase == AnitkabirPhase.memories) {
      _drawMemoryPhotoCard(
        canvas,
        FarewellMemoryCard.all[vm.currentMemoryIndex],
        vm.currentMemoryProgress,
      );
    }

    canvas.restore();
  }

  void _drawSunsetSky(Canvas canvas, double rise) {
    const w = SharedThrowMechanics.worldWidth;
    const h = SharedThrowMechanics.worldHeight;

    // Açık mavi gökyüzü, ufukta gün batımına dönen sıcak altın-şeftali ışık
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(
              const Color(0xFF1D6FA5),
              const Color(0xFF1E3A8A),
              rise * 0.55,
            )!,
            Color.lerp(
              const Color(0xFF4CA4D8),
              const Color(0xFF3B82F6),
              rise * 0.45,
            )!,
            Color.lerp(
              const Color(0xFF93C5FD),
              const Color(0xFFFDBA74),
              0.35 + rise * 0.35,
            )!,
            const Color(0xFFFED7AA),
            const Color(0xFFF59E0B),
          ],
          stops: const [0.0, 0.24, 0.52, 0.78, 1.0],
        ).createShader(const Rect.fromLTWH(0, 0, w, h)),
    );

    // Gün batımı güneşi ve yumuşak sıcak hale (Anıtkabir'in sol arkasında)
    final sunPos = Offset(72, 224 + rise * 90);
    canvas.drawCircle(
      sunPos,
      86,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFFBEB).withValues(alpha: 0.72),
            const Color(0xFFFDE68A).withValues(alpha: 0.34),
            const Color(0xFFF59E0B).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: sunPos, radius: 86)),
    );

    // Yumuşak altın kenarlı bulutlar
    final cloudPaint = Paint()
      ..color = const Color(0xFFFFF7ED).withValues(alpha: 0.52);
    for (final (cx, cy, cw) in [
      (84.0 + sin(vm.elapsedTime * 0.12) * 8, 92.0 + rise * 30, 82.0),
      (286.0 - sin(vm.elapsedTime * 0.10) * 6, 118.0 + rise * 45, 76.0),
      (192.0 + sin(vm.elapsedTime * 0.08) * 5, 162.0 + rise * 60, 64.0),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: cw, height: 18),
        cloudPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(cx - cw * 0.22, cy + 3),
          width: cw * 0.55,
          height: 14,
        ),
        cloudPaint,
      );
    }
  }

  /// Anıtkabir Şeref Holü (vakur traverten taş mimari, anıtsal merdivenler, Tören Meydanı).
  void _drawAnitkabirAndPlaza(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;
    const h = SharedThrowMechanics.worldHeight;

    // 1. Uzak tepeler & Anıtkabir Barış Parkı selvileri/çamları
    final hillPath = Path()
      ..moveTo(0, 290)
      ..quadraticBezierTo(78, 250, 155, 266)
      ..quadraticBezierTo(245, 248, 390, 276)
      ..lineTo(w, 320)
      ..lineTo(0, 320)
      ..close();
    canvas.drawPath(hillPath, Paint()..color = const Color(0xFF4D6B53));

    // Park servileri (sol ve sağ kenarlarda vakur dikey ağaçlar)
    for (final (tx, th) in const [
      (14.0, 54.0),
      (30.0, 46.0),
      (46.0, 50.0),
      (348.0, 48.0),
      (364.0, 56.0),
      (378.0, 44.0),
    ]) {
      final tree = Path()
        ..moveTo(tx, 278 - th)
        ..quadraticBezierTo(tx - 8, 278 - th * 0.4, tx - 6, 282)
        ..lineTo(tx + 6, 282)
        ..quadraticBezierTo(tx + 8, 278 - th * 0.4, tx, 278 - th)
        ..close();
      canvas.drawPath(tree, Paint()..color = const Color(0xFF2F4F39));
    }

    // 2. Anıtkabir Şeref Holü (altın-krem traverten taş cephe & 8 anıtsal sütun!)
    const leftX = 56.0;
    const rightX = 304.0;
    const roofY = 122.0;
    const colTopY = 152.0;
    const colBotY = 232.0;

    // Üst alınlık / entablatür (traverten taş)
    final entabRect = const Rect.fromLTRB(
      leftX - 4,
      roofY,
      rightX + 4,
      colTopY,
    );
    canvas.drawRect(
      entabRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF5E6C8), Color(0xFFE2C99E), Color(0xFFCBB082)],
        ).createShader(entabRect),
    );
    canvas.drawRect(
      entabRect,
      Paint()
        ..color = const Color(0xFF8C7355)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // Friz yatay taş silmesi
    canvas.drawLine(
      const Offset(leftX - 4, roofY + 12),
      const Offset(rightX + 4, roofY + 12),
      Paint()
        ..color = const Color(0xFF9E8464)
        ..strokeWidth = 1.4,
    );

    // Sütunların arkasındaki gölgeli revak iç duvarı + bronz anıtsal giriş kapısı
    canvas.drawRect(
      const Rect.fromLTRB(leftX + 4, colTopY, rightX - 4, colBotY),
      Paint()..color = const Color(0xFF7D6B57),
    );
    // Orta anıtsal giriş kapısı (koyu bronz)
    final doorRect = Rect.fromCenter(
      center: const Offset(180, 206),
      width: 34,
      height: 52,
    );
    canvas.drawRect(doorRect, Paint()..color = const Color(0xFF3E3125));
    canvas.drawRect(
      doorRect,
      Paint()
        ..color = const Color(0xFFD6BE96)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    // 8 vakur dikdörtgen traverten sütun (gün batımı soldan sıcak vurur)
    const colCount = 8;
    for (var i = 0; i < colCount; i++) {
      final t = i / (colCount - 1);
      final cx = (leftX + 8) + t * ((rightX - 8) - (leftX + 8));
      final colRect = Rect.fromLTWH(cx - 7.0, colTopY, 14.0, colBotY - colTopY);
      canvas.drawRect(
        colRect,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFDF3DC), Color(0xFFE7CFA4), Color(0xFFB59B72)],
          ).createShader(colRect),
      );
      canvas.drawRect(
        colRect,
        Paint()
          ..color = const Color(0xFF8C7355).withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9,
      );
    }

    // 3. Anıtkabir podyum duvarı ve geniş anıtsal taş merdivenler
    final podiumRect = const Rect.fromLTRB(34, colBotY, 326, 286);
    canvas.drawRect(
      podiumRect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE5CFA8), Color(0xFFCBB288)],
        ).createShader(podiumRect),
    );
    // Geniş merkezi merdiven basamakları
    for (var step = 0; step < 7; step++) {
      final sy = colBotY + 4.0 + step * 7.5;
      final pad = step * 3.0;
      canvas.drawRect(
        Rect.fromLTRB(124 - pad, sy, 236 + pad, sy + 5.5),
        Paint()
          ..color = step.isEven
              ? const Color(0xFFF3E2C2)
              : const Color(0xFFD9C096),
      );
      canvas.drawLine(
        Offset(124 - pad, sy + 5.5),
        Offset(236 + pad, sy + 5.5),
        Paint()
          ..color = const Color(0xFF8C7355).withValues(alpha: 0.55)
          ..strokeWidth = 0.9,
      );
    }

    // 4. Tören Meydanı (sıcak gün batımı ışığı vuran traverten taş döşeme)
    canvas.drawRect(
      const Rect.fromLTWH(0, 286, w, h - 286),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFE8D5B5),
            Color(0xFFF1E2C8),
            Color(0xFFDEC7A2),
            Color(0xFFC9AE84),
          ],
        ).createShader(const Rect.fromLTWH(0, 286, w, h - 286)),
    );

    // Tören Meydanı geometrik kilim/traverten taş çizgileri
    final stoneLine = Paint()
      ..color = const Color(0xFF9C815F).withValues(alpha: 0.28)
      ..strokeWidth = 1.0;
    for (final py in const [314.0, 354.0, 404.0, 464.0, 534.0, 614.0]) {
      canvas.drawLine(Offset(0, py), Offset(w, py), stoneLine);
    }
    for (var i = -4; i <= 4; i++) {
      canvas.drawLine(
        Offset(195 + i * 34.0, 286),
        Offset(195 + i * 76.0, h),
        stoneLine,
      );
    }
  }

  /// Kapıda hareketsiz ve vakur duran 2 nöbetçi asker (asla hareket etmez, asla hedef olmaz).
  void _drawHonorGuards(Canvas canvas) {
    for (final gx in const [148.0, 212.0]) {
      const gy = 232.0;
      canvas.save();
      canvas.translate(gx, gy);

      // Gölge
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 1), width: 12, height: 4),
        Paint()..color = Colors.black.withValues(alpha: 0.24),
      );
      // Siyah botlar & haki tören pantolonu (hazır ol duruşu)
      canvas.drawRect(
        const Rect.fromLTWH(-3.6, -12, 3.0, 12),
        Paint()..color = const Color(0xFF4B5538),
      );
      canvas.drawRect(
        const Rect.fromLTWH(0.6, -12, 3.0, 12),
        Paint()..color = const Color(0xFF4B5538),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-3.8, -2.5, 3.2, 2.5),
        Paint()..color = const Color(0xFF111827),
      );
      canvas.drawRect(
        const Rect.fromLTWH(0.6, -2.5, 3.2, 2.5),
        Paint()..color = const Color(0xFF111827),
      );

      // Tören ceketi + beyaz kemer & omuz kordonu
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-5.2, -26, 10.4, 15),
          const Radius.circular(2.5),
        ),
        Paint()..color = const Color(0xFF556340),
      );
      canvas.drawRect(
        const Rect.fromLTWH(-5.2, -14.5, 10.4, 2.0),
        Paint()..color = Colors.white,
      );
      // Hareketsiz dik tören tüfeği (sağ yanda)
      canvas.drawLine(
        const Offset(5.2, -2),
        const Offset(5.2, -31),
        Paint()
          ..color = const Color(0xFF334155)
          ..strokeWidth = 1.4,
      );
      // Baş ve vakur şapka/miğfer
      canvas.drawCircle(
        const Offset(0, -30.5),
        3.6,
        Paint()..color = const Color(0xFFEAC09B),
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: const Offset(0, -32.2),
          width: 8.6,
          height: 5.2,
        ),
        pi,
        pi,
        true,
        Paint()..color = const Color(0xFF3F4B2F),
      );

      canvas.restore();
    }
  }

  /// Resmi 2893 Sayılı Türk Bayrağı Kanunu oranlarına (3:2, #E30A17 al kırmızı,
  /// beyaz ay-yıldız geometrisi) uygun, hafif rüzgârda vakur dalgalanan Türk bayrağı!
  void _drawTurkishFlag(
    Canvas canvas, {
    required Offset poleBase,
    required double poleTopY,
    required double flagHeight,
  }) {
    final g = flagHeight; // Kanundaki 'G' (en) birimi
    final w = g * 1.5; // Resmi boy = 1.5 * G (3:2 oranı!)
    final hoistW = g / 30.0; // Resmi uçkurluk genişliği M = G/30
    final flagTop = poleTopY + 3.0;
    final x0 = poleBase.dx + hoistW;

    // Anıtsal bayrak direği (gümüş-beyaz metalik + altın alem)
    canvas.drawLine(
      poleBase,
      Offset(poleBase.dx, poleTopY),
      Paint()
        ..color = const Color(0xFFE2E8F0)
        ..strokeWidth = 3.2,
    );
    canvas.drawLine(
      poleBase.translate(-1, 0),
      Offset(poleBase.dx - 1, poleTopY),
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..strokeWidth = 1.1,
    );
    canvas.drawCircle(
      Offset(poleBase.dx, poleTopY - 2),
      3.5,
      Paint()..color = const Color(0xFFF59E0B),
    );

    // Resmi beyaz uçkurluk (direğin hemen sağında)
    canvas.drawRect(
      Rect.fromLTWH(poleBase.dx, flagTop, hoistW + 0.6, g),
      Paint()..color = Colors.white,
    );

    // Bayrak HER ZAMAN direkten SAĞA doğru (+x) hafif rüzgârda vakur dalgalanır!
    final t = vm.elapsedTime * 2.4;
    double waveY(double u) => sin(u * 3.8 - t) * (2.2 * u);

    // 1. Resmi Al Kırmızı (#E30A17) dalgalanan bayrak yüzeyi (soldan sağa)
    const steps = 18;
    final flagPath = Path()..moveTo(x0, flagTop);
    for (var i = 1; i <= steps; i++) {
      final u = i / steps;
      flagPath.lineTo(x0 + w * u, flagTop + waveY(u));
    }
    for (var i = steps; i >= 0; i--) {
      final u = i / steps;
      flagPath.lineTo(x0 + w * u, flagTop + g + waveY(u));
    }
    flagPath.close();

    canvas.drawPath(flagPath, Paint()..color = const Color(0xFFE30A17));

    // Hafif kumaş ışık-gölge dalgaları (bayrak sınırına kırpılmış)
    canvas.save();
    canvas.clipPath(flagPath);
    for (var i = 1; i <= 3; i++) {
      final u = i * 0.25;
      final sx = x0 + w * u;
      final shadeAlpha = (0.07 + 0.05 * sin(u * 5.5 - t)).clamp(0.0, 0.14);
      canvas.drawLine(
        Offset(sx, flagTop + waveY(u) - 2),
        Offset(sx, flagTop + g + waveY(u) + 2),
        Paint()
          ..color = Colors.black.withValues(alpha: shadeAlpha)
          ..strokeWidth = w * 0.11,
      );
    }

    // 2. Resmi Ay-Yıldız geometrisi (2893 Sayılı Türk Bayrağı Kanunu, sağa dalgalanan):
    // - A = 0.50*G (dış ay merkezi uçkurluktan), B/2 = 0.25*G (dış ay yarıçapı)
    // - C = 0.0625*G (iç ay merkezi dış merkezden sağa), D/2 = 0.20*G (iç ay yarıçapı)
    // - Hilalin sırtı SOLDA (direğe dönük), uçları SAĞA (yıldıza doğru) açık!
    final crescentY = flagTop + g * 0.5 + waveY(0.50 / 1.5);
    final outerC = Offset(x0 + 0.50 * g, crescentY);
    final innerC = Offset(x0 + 0.5625 * g, crescentY);

    final outerMoon = Path()
      ..addOval(Rect.fromCircle(center: outerC, radius: 0.25 * g));
    final innerMoon = Path()
      ..addOval(Rect.fromCircle(center: innerC, radius: 0.20 * g));
    final crescentPath = Path.combine(
      PathOperation.difference,
      outerMoon,
      innerMoon,
    );
    canvas.drawPath(crescentPath, Paint()..color = Colors.white);

    // - E = (1/3)*G (yıldız dairesi sol kenarının iç ay dairesi sol noktasından uzaklığı)
    // - F/2 = 0.125*G (yıldız yarıçapı); yıldızın bir ucu tam SOLA (pi rad) hilal merkezine bakar!
    final starCenterX = x0 + (0.5625 - 0.20 + (1.0 / 3.0) + 0.125) * g;
    final starU = (starCenterX - x0) / w;
    final starC = Offset(starCenterX, flagTop + g * 0.5 + waveY(starU));
    final starOuterR = 0.125 * g;
    final starInnerR = starOuterR * 0.38196601125;
    final starPath = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? starOuterR : starInnerR;
      final a = pi + i * (pi / 5);
      final pt = Offset(starC.dx + cos(a) * r, starC.dy + sin(a) * r);
      if (i == 0) {
        starPath.moveTo(pt.dx, pt.dy);
      } else {
        starPath.lineTo(pt.dx, pt.dy);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, Paint()..color = Colors.white);
    canvas.restore();
  }

  /// Nişan çizgisi — yalnızca Hayri Amca'nın çevresinde!
  void _drawGentleAim(Canvas canvas) {
    if (!vm.isCharging) return;
    final player = SharedThrowMechanics.playerPos;
    if (vm.isThrowCancelled) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(player.dx, player.dy - 54),
          width: 112,
          height: 24,
        ),
        const Radius.circular(12),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = const Color(0xFF475569).withValues(alpha: 0.9),
      );
      _drawText(
        canvas,
        'Vazgeçildi',
        Offset(player.dx, player.dy - 54),
        fontSize: 10.5,
        color: Colors.white,
        bold: true,
      );
      return;
    }

    final land = vm.predictedLandingPoint;
    if (vm.aimAssist) {
      final dotPaint = Paint()
        ..color = const Color(0xFFFFFBEB).withValues(alpha: 0.72);
      for (var i = 1; i <= 8; i++) {
        final t = i / 9;
        final pt = Offset.lerp(player.translate(0, -18), land, t)!;
        canvas.drawCircle(pt, 2.2, dotPaint);
      }
      final ringColor = vm.isLockedOnHayri
          ? const Color(0xFFFDE047)
          : Colors.white.withValues(alpha: 0.72);
      canvas.drawCircle(
        land,
        vm.isLockedOnHayri ? 26 : 18,
        Paint()..color = ringColor.withValues(alpha: 0.16),
      );
      canvas.drawCircle(
        land,
        vm.isLockedOnHayri ? 26 : 18,
        Paint()
          ..color = ringColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = vm.isLockedOnHayri ? 2.4 : 1.5,
      );
    }
  }

  /// Kıraathaneden tanıdığımız Hayri Amca + Simitçi Çocuk + 3. simitte yarısını paylaşma anı!
  void _drawHayriAmcaAndChild(Canvas canvas) {
    final shareT = vm.shareProgress;
    // Paylaşma anında Hayri Amca yavaşça simitçi çocuğa doğru birkaç adım yaklaşır
    final hayriPos = Offset.lerp(
      AnitkabirLayout.hayriPos,
      const Offset(195.0, 524.0),
      (shareT * 1.45).clamp(0.0, 1.0),
    )!;
    final playerPos = SharedThrowMechanics.playerPos;

    // 1. Hayri Amca (sevimli, vakur, kır saçlı, yelekli ve güler yüzlü)
    canvas.drawOval(
      Rect.fromCenter(center: hayriPos.translate(0, 26), width: 38, height: 12),
      Paint()..color = Colors.black.withValues(alpha: 0.22),
    );
    if (vm.phase == AnitkabirPhase.playing) {
      canvas.drawCircle(
        hayriPos,
        AnitkabirLayout.hayriHitRadius * 0.82,
        Paint()
          ..color = vm.isLockedOnHayri
              ? const Color(0xFFFDE047)
              : Colors.white.withValues(alpha: 0.38)
          ..style = PaintingStyle.stroke
          ..strokeWidth = vm.isLockedOnHayri ? 2.6 : 1.3,
      );
    }

    canvas.save();
    canvas.translate(hayriPos.dx, hayriPos.dy);

    // Hayri Amca gövde (sıcak kahve hırka + krem gömlek + koyu pantolon)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, 16, 8, 13),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF334155),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(2, 16, 8, 13),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF334155),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-14, -4, 28, 23),
        const Radius.circular(7),
      ),
      Paint()..color = const Color(0xFF78350F),
    );
    // İç krem gömlek yakası
    final shirt = Path()
      ..moveTo(-5, -4)
      ..lineTo(0, 11)
      ..lineTo(5, -4)
      ..close();
    canvas.drawPath(shirt, Paint()..color = const Color(0xFFFEF3C7));

    // Kollar (paylaşma anında öne uzanıp yarım simidi çocuğa verir!)
    final reachDown = shareT > 0.35
        ? ((shareT - 0.35) / 0.35).clamp(0.0, 1.0)
        : 0.0;
    final armPaint = Paint()
      ..color = const Color(0xFF78350F)
      ..strokeWidth = 4.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(-12, 2),
      Offset(-16, 12 + reachDown * 8),
      armPaint,
    );
    canvas.drawLine(
      const Offset(12, 2),
      Offset(14 - reachDown * 6, 12 + reachDown * 14),
      armPaint,
    );

    // Baş, kır saç, sıcak bıyık ve dostça gülümseme
    const headC = Offset(0, -14);
    canvas.drawCircle(headC, 9.2, Paint()..color = const Color(0xFFF3C7A4));
    canvas.drawArc(
      Rect.fromCenter(center: headC.translate(0, -2.5), width: 19, height: 12),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFFE5E7EB),
    );
    canvas.drawCircle(
      headC.translate(-2.8, -1.0),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      headC.translate(2.8, -1.0),
      1.2,
      Paint()..color = const Color(0xFF1F2937),
    );
    // Kır bıyık
    canvas.drawArc(
      Rect.fromCenter(center: headC.translate(0, 2.8), width: 9.2, height: 4.0),
      pi,
      pi,
      false,
      Paint()
        ..color = const Color(0xFFD1D5DB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );

    // 3. simitten sonra Hayri Amca simidi İKİYE BÖLER, yarısını çocuğa uzatır!
    if (shareT > 0.25) {
      final splitGap = ((shareT - 0.25) / 0.35).clamp(0.0, 1.0);
      // Hayri Amca'nın elindeki yarım simit
      _drawHalfSimit(canvas, Offset(-8 - splitGap * 3, 18), leftHalf: true);
      // Çocuğa uzatılan yarım simit
      final childHalfPos = Offset.lerp(
        Offset(8 + splitGap * 3, 18),
        Offset(0, playerPos.dy - hayriPos.dy - 30),
        ((shareT - 0.55) / 0.35).clamp(0.0, 1.0),
      )!;
      _drawHalfSimit(canvas, childHalfPos, leftHalf: false);
    }

    canvas.restore();

    // Hayri Amca konuşma balonu ("Ne Mutlu Türküm Diyene!" veya "Hep sen dağıttın evlat, bu da senin hakkın.")
    if (vm.hayriSpeech.isNotEmpty && vm.hayriSpeechTimer > 0) {
      _drawSpeechBubble(
        canvas,
        Offset(hayriPos.dx, hayriPos.dy - 40),
        vm.hayriSpeech,
        vm.hayriSpeechTimer,
      );
    }

    // 2. Simitçi Çocuk (ön meydanda, elinde simit tepsisi tutan 2D karakter!)
    Simitci2DPainter.draw(
      canvas,
      position: playerPos,
      pose: vm.playerPose,
      aimAngle: vm.aimAngle,
      chargeValue: vm.chargeValue,
      traySimits: vm.traySimits,
      elapsedTime: vm.elapsedTime,
      outfit: vm.cosmetics.outfit,
      tray: vm.cosmetics.tray,
    );

    // Tepsideki nazik simit göstergesi (1 -> 0; ıskalarsa yumuşakça geri döner)
    if (vm.phase == AnitkabirPhase.playing && vm.traySimits > 0) {
      final startX = playerPos.dx - (vm.traySimits - 1) * 8.0;
      for (var i = 0; i < vm.traySimits; i++) {
        _drawSimitIcon(
          canvas,
          Offset(startX + i * 16.0, playerPos.dy + 34),
          6.2,
          0.1 * i,
          alpha: 0.95,
        );
      }
    }
  }

  void _drawGentleFlyingSimit(Canvas canvas, GentleAnitkabirSimit s) {
    final alpha = s.opacity;
    if (alpha <= 0.01) return;
    final g = s.groundPosition;
    final v = s.visualPosition;
    canvas.drawOval(
      Rect.fromCenter(center: g.translate(0, 4), width: 16, height: 6),
      Paint()..color = Colors.black.withValues(alpha: 0.16 * alpha),
    );
    _drawSimitIcon(canvas, v, 11.5 * s.scale, s.rotation, alpha: alpha);
  }

  void _drawSimitIcon(
    Canvas canvas,
    Offset c,
    double r,
    double rot, {
    double alpha = 1.0,
  }) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(rot);
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = const Color(0xFFB45309).withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.48,
    );
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..color = const Color(0xFFF59E0B).withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.30,
    );
    for (var i = 0; i < 6; i++) {
      final a = i * pi / 3;
      canvas.drawCircle(
        Offset(cos(a) * r, sin(a) * r),
        1.1,
        Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: alpha),
      );
    }
    canvas.restore();
  }

  void _drawHalfSimit(Canvas canvas, Offset c, {required bool leftHalf}) {
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 9.0),
      leftHalf ? pi * 0.55 : -pi * 0.45,
      pi * 0.90,
      false,
      Paint()
        ..color = const Color(0xFFB45309)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: 9.0),
      leftHalf ? pi * 0.55 : -pi * 0.45,
      pi * 0.90,
      false,
      Paint()
        ..color = const Color(0xFFF59E0B)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  /// Veda anı fotoğrafı (Polaroid çerçeve içinde 5 mekân + el sallayan karakterler!).
  void _drawMemoryPhotoCard(
    Canvas canvas,
    FarewellMemoryCard card,
    double progress,
  ) {
    // Yumuşak giriş ve çıkış saydamlığı
    final fadeIn = (progress / 0.18).clamp(0.0, 1.0);
    final fadeOut = ((1.0 - progress) / 0.18).clamp(0.0, 1.0);
    final alpha = min(fadeIn, fadeOut);
    if (alpha <= 0.01) return;

    final slideY = (1.0 - fadeIn) * 18.0 - (1.0 - fadeOut) * 12.0;
    const center = Offset(195.0, 422.0);

    canvas.save();
    canvas.translate(center.dx, center.dy + slideY);
    canvas.rotate(sin(vm.elapsedTime * 0.8) * 0.018);

    canvas.saveLayer(
      const Rect.fromLTWH(-150, -140, 300, 280),
      Paint()..color = Colors.white.withValues(alpha: alpha),
    );

    // Polaroid sıcak krem fotoğraf çerçevesi
    final frameRect = const Rect.fromLTWH(-128, -118, 256, 236);
    final frameRRect = RRect.fromRectAndRadius(
      frameRect,
      const Radius.circular(14),
    );
    canvas.drawRRect(
      frameRRect.shift(const Offset(0, 6)),
      Paint()..color = Colors.black.withValues(alpha: 0.30),
    );
    canvas.drawRRect(frameRRect, Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawRRect(
      frameRRect,
      Paint()
        ..color = const Color(0xFFD6C2A3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    // Fotoğraf içi (232 × 154)
    final photoRect = const Rect.fromLTWH(-116, -106, 232, 152);
    canvas.save();
    canvas.clipRRect(
      RRect.fromRectAndRadius(photoRect, const Radius.circular(8)),
    );
    _drawMemorySceneIllustration(canvas, photoRect, card.place);
    canvas.restore();

    // Fotoğraf başlığı ve sıcak anı notu
    _drawText(
      canvas,
      card.title,
      const Offset(0, 68),
      fontSize: 15.5,
      color: const Color(0xFF451A03),
      bold: true,
    );
    _drawText(
      canvas,
      card.caption,
      const Offset(0, 92),
      fontSize: 9.8,
      color: const Color(0xFF78350F),
    );

    canvas.restore();
    canvas.restore();
  }

  /// Her bir anı fotoğrafının minyatür mekânı ve el sallayan karakterleri!
  void _drawMemorySceneIllustration(
    Canvas canvas,
    Rect r,
    FarewellMemoryPlace place,
  ) {
    final wave = sin(vm.elapsedTime * 6.5) * 6.0;

    switch (place) {
      case FarewellMemoryPlace.kiraathane:
        // Sıcak ahşap kıraathane + yeşil okey masası + el sallayan 3 amca
        canvas.drawRect(r, Paint()..color = const Color(0xFF7C2D12));
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.bottom - 52, r.width, 52),
          Paint()..color = const Color(0xFF92400E),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(0, r.bottom - 30),
              width: 112,
              height: 34,
            ),
            const Radius.circular(8),
          ),
          Paint()..color = const Color(0xFF15803D),
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(-56, r.bottom - 48),
          const Color(0xFF78350F),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(0, r.bottom - 52),
          const Color(0xFF1D4ED8),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(56, r.bottom - 48),
          const Color(0xFF374151),
          wave,
        );

      case FarewellMemoryPlace.vapur:
        // Boğaz mavisi + vapur güvertesi + martılar + el sallayan yolcular
        canvas.drawRect(r, Paint()..color = const Color(0xFF38BDF8));
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top + 74, r.width, r.height - 74),
          Paint()..color = const Color(0xFF0284C7),
        );
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.bottom - 38, r.width, 38),
          Paint()..color = const Color(0xFFF8FAFC),
        );
        // Minik uçan martılar
        for (final gx in const [-68.0, 0.0, 62.0]) {
          canvas.drawArc(
            Rect.fromCenter(
              center: Offset(gx, r.top + 32 + wave * 0.3),
              width: 16,
              height: 8,
            ),
            pi,
            pi,
            false,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.0,
          );
        }
        _drawWavingMiniPerson(
          canvas,
          Offset(-48, r.bottom - 46),
          const Color(0xFFE11D48),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(10, r.bottom - 46),
          const Color(0xFF0F766E),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(62, r.bottom - 46),
          const Color(0xFFCA8A04),
          wave,
        );

      case FarewellMemoryPlace.pazar:
        // Renkli pazar tenteleri + tezgâhlar + el sallayan teyzeler & pazarcı
        canvas.drawRect(r, Paint()..color = const Color(0xFFFEF3C7));
        for (var i = 0; i < 6; i++) {
          canvas.drawRect(
            Rect.fromLTWH(r.left + i * (r.width / 6), r.top, r.width / 6, 30),
            Paint()
              ..color = i.isEven
                  ? const Color(0xFFEA580C)
                  : const Color(0xFFFEF9C3),
          );
        }
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.bottom - 36, r.width, 36),
          Paint()..color = const Color(0xFFD6D3D1),
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(-58, r.bottom - 44),
          const Color(0xFF9333EA),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(0, r.bottom - 46),
          const Color(0xFF0D9488),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(58, r.bottom - 44),
          const Color(0xFF16A34A),
          wave,
        );

      case FarewellMemoryPlace.hamam:
        // Gümüş mermer kubbe + turkuaz sekizgen havuz + el sallayan hamam müdavimleri
        canvas.drawRect(r, Paint()..color = const Color(0xFFE2E8F0));
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(0, r.bottom - 24),
            width: 92,
            height: 34,
          ),
          Paint()..color = const Color(0xFF06B6D4),
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(-62, r.bottom - 44),
          const Color(0xFFB91C1C),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(0, r.bottom - 62),
          const Color(0xFF1D4ED8),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(62, r.bottom - 44),
          const Color(0xFF0F766E),
          wave,
        );

      case FarewellMemoryPlace.piknik:
        // Gün ışıklı göl kıyısı + yemyeşil piknik çayırı + kareli örtü & mangal + el sallayan aile
        canvas.drawRect(r, Paint()..color = const Color(0xFF7DD3FC));
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top + 36, r.width, 32),
          Paint()..color = const Color(0xFF0EA5E9),
        );
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top + 66, r.width, r.height - 66),
          Paint()..color = const Color(0xFF4D7C0F),
        );
        // Sol kareli piknik örtüsü & sağ mangal
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(r.left + 16, r.bottom - 38, 66, 26),
            const Radius.circular(5),
          ),
          Paint()..color = const Color(0xFFFEF3C7),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(r.right - 52, r.bottom - 34, 30, 14),
            const Radius.circular(3),
          ),
          Paint()..color = const Color(0xFF374151),
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(-56, r.bottom - 44),
          const Color(0xFF0D9488),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(0, r.bottom - 52),
          const Color(0xFF60A5FA),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(56, r.bottom - 44),
          const Color(0xFFF8FAFC),
          wave,
        );

      case FarewellMemoryPlace.dugun:
        // Sıcak köy düğünü akşamı + sarı ampul dizileri + el sallayan gelin, damat & halaycılar
        canvas.drawRect(r, Paint()..color = const Color(0xFF312E81));
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top + 62, r.width, r.height - 62),
          Paint()..color = const Color(0xFF7B5B3F),
        );
        // Parlayan sarı düğün ampulleri
        for (var i = 0; i < 7; i++) {
          final bx = r.left + 18.0 + i * 32.0;
          final by = r.top + 24.0 + (i.isEven ? 0.0 : 8.0);
          canvas.drawCircle(
            Offset(bx, by),
            4.0,
            Paint()..color = const Color(0xFFFEF08A),
          );
        }
        _drawWavingMiniPerson(
          canvas,
          Offset(-56, r.bottom - 44),
          const Color(0xFFFFFBEB),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(0, r.bottom - 48),
          const Color(0xFF1E293B),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(56, r.bottom - 44),
          const Color(0xFFDC2626),
          wave,
        );

      case FarewellMemoryPlace.bayram:
        // Güneşli bayram sabahı mahalle sokağı + cami kubbesi + el sallayan komşular
        canvas.drawRect(r, Paint()..color = const Color(0xFF7DD3FC));
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top + 66, r.width, r.height - 66),
          Paint()..color = const Color(0xFFC4B39B),
        );
        canvas.drawArc(
          Rect.fromCenter(center: Offset(0, r.top + 66), width: 64, height: 48),
          pi,
          pi,
          true,
          Paint()..color = const Color(0xFF64748B),
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(-56, r.bottom - 44),
          const Color(0xFF0D9488),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(0, r.bottom - 48),
          const Color(0xFF1E293B),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(56, r.bottom - 44),
          const Color(0xFFDB2777),
          wave,
        );

      case FarewellMemoryPlace.altinGunu:
        // Sıcak öğleden sonra salonu + yemek masası + çeyrek altın parıltısı + el sallayan teyzeler
        canvas.drawRect(r, Paint()..color = const Color(0xFFFDE6C4));
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top + 64, r.width, r.height - 64),
          Paint()..color = const Color(0xFFC28E5C),
        );
        // Beyaz örtülü yemek masası & kısır/börek
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(0, r.bottom - 26),
              width: 112,
              height: 30,
            ),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFFFFBEB),
        );
        canvas.drawCircle(
          Offset(-24, r.bottom - 26),
          6.5,
          Paint()..color = const Color(0xFFEA580C),
        );
        canvas.drawCircle(
          Offset(0, r.bottom - 26),
          6.5,
          Paint()..color = const Color(0xFFF59E0B),
        );
        canvas.drawCircle(
          Offset(24, r.bottom - 26),
          6.5,
          Paint()..color = const Color(0xFF16A34A),
        );
        // Parlayan çeyrek altın
        canvas.drawCircle(
          Offset(0, r.top + 24),
          8.0,
          Paint()..color = const Color(0xFFFACC15),
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(-56, r.bottom - 44),
          const Color(0xFF9F1239),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(0, r.bottom - 52),
          const Color(0xFF0D9488),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(56, r.bottom - 44),
          const Color(0xFF7C3AED),
          wave,
        );

      case FarewellMemoryPlace.mahalleMaci:
        // Akşamüstü gün batımı + sokak arası toprak arsa + taş kaleler + futbol topu + el sallayan çocuklar
        canvas.drawRect(r, Paint()..color = const Color(0xFFF59E0B));
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top + 62, r.width, r.height - 62),
          Paint()..color = const Color(0xFFB5835A),
        );
        // Taş kaleler & tebeşir orta çizgi
        canvas.drawLine(
          Offset(0, r.top + 66),
          Offset(0, r.bottom - 4),
          Paint()
            ..color = const Color(0xFFFFFBEB).withValues(alpha: 0.72)
            ..strokeWidth = 2.0,
        );
        canvas.drawCircle(
          Offset(0, r.bottom - 24),
          7.5,
          Paint()..color = const Color(0xFFF8FAFC),
        );
        canvas.drawCircle(
          Offset(0, r.bottom - 24),
          3.0,
          Paint()..color = const Color(0xFF1E293B),
        );
        // Sıcak akşam sokak lambası parıltısı
        canvas.drawCircle(
          Offset(r.right - 26, r.top + 22),
          9.0,
          Paint()..color = const Color(0xFFFEF08A),
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(-56, r.bottom - 44),
          const Color(0xFFDC2626),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(0, r.bottom - 50),
          const Color(0xFF2563EB),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(56, r.bottom - 44),
          const Color(0xFF16A34A),
          wave,
        );

      case FarewellMemoryPlace.askerUgurlama:
        // Otogar gecesi + yolcu otobüsü + kırmızı tüllü asker ve el sallayan kalabalık
        canvas.drawRect(r, Paint()..color = const Color(0xFF1E293B));
        canvas.drawRect(
          Rect.fromLTWH(r.left, r.top + 66, r.width, r.height - 66),
          Paint()..color = const Color(0xFF94A3B8),
        );
        // Minyatür yolcu otobüsü
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(0, r.top + 48),
              width: 120,
              height: 30,
            ),
            const Radius.circular(6),
          ),
          Paint()..color = const Color(0xFFF8FAFC),
        );
        canvas.drawRect(
          Rect.fromCenter(center: Offset(0, r.top + 52), width: 112, height: 5),
          Paint()..color = const Color(0xFFDC2626),
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(-56, r.bottom - 44),
          const Color(0xFF9F1239),
          wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(0, r.bottom - 50),
          const Color(0xFFDC2626),
          -wave,
        );
        _drawWavingMiniPerson(
          canvas,
          Offset(56, r.bottom - 44),
          const Color(0xFF1D4ED8),
          wave,
        );
    }
  }

  void _drawWavingMiniPerson(
    Canvas canvas,
    Offset p,
    Color outfitColor,
    double waveOffset,
  ) {
    final arm = Paint()
      ..color = outfitColor
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      p.translate(-6, 4),
      p.translate(-13, -7 + waveOffset * 0.5),
      arm,
    );
    canvas.drawLine(
      p.translate(6, 4),
      p.translate(13, -8 - waveOffset * 0.5),
      arm,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: p.translate(0, 10), width: 16, height: 18),
        const Radius.circular(5),
      ),
      Paint()..color = outfitColor,
    );
    canvas.drawCircle(
      p.translate(0, -4),
      6.2,
      Paint()..color = const Color(0xFFF3C7A4),
    );
    canvas.drawArc(
      Rect.fromCenter(center: p.translate(0, -6), width: 13, height: 8),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFF374151),
    );
  }

  void _drawSpeechBubble(Canvas canvas, Offset pos, String text, double timer) {
    final alpha = (timer / 0.45).clamp(0.0, 1.0);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 10.6,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF1C1917).withValues(alpha: alpha),
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 230);

    final bw = tp.width + 20;
    final bh = tp.height + 12;
    final cx = pos.dx.clamp(
      bw / 2 + 8,
      SharedThrowMechanics.worldWidth - bw / 2 - 8,
    );
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, pos.dy), width: bw, height: bh),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFFFFFBEB).withValues(alpha: 0.95 * alpha),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFFB45309).withValues(alpha: 0.65 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    tp.paint(canvas, Offset(cx - tp.width / 2, pos.dy - tp.height / 2));
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    required Color color,
    bool bold = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          color: color,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 236);
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant AnitkabirPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
