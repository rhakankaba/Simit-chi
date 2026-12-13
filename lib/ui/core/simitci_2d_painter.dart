import 'dart:math';

import 'package:flutter/material.dart';

import '../../domain/mechanics/throw_mechanics.dart';
import '../../domain/models/cosmetics.dart';

/// Oyunun tüm bölümlerinde kullanılan, diğer 2D karakterlerle birebir aynı
/// temiz vektör çizim tarzında, elinde susamlı simit tepsisi tutan Simitçi Çocuk çizeri.
class Simitci2DPainter {
  Simitci2DPainter._();

  /// [position]: Oyuncunun dünya koordinatı (`SharedThrowMechanics.playerPos`).
  /// [pose]: Aktif karakter pozu (`idle`, `charge`, `throwPose`, `happy`, `sad`).
  /// [aimAngle]: Nişan açısı (radyan, yukarı = `-pi / 2`).
  /// [chargeValue]: Basılı tutma gerilimi (`0.0..1.0`).
  /// [traySimits]: Tepside görünen kalan simit sayısı (`0..6`).
  /// [elapsedTime]: Canlı nefes/sevinç animasyonu zamanı.
  /// [outfit] ve [tray]: Oyuncunun seçtiği yelek ve tepsi kozmetikleri.
  static void draw(
    Canvas canvas, {
    required Offset position,
    required SimitciPose pose,
    required double aimAngle,
    required double chargeValue,
    required int traySimits,
    required double elapsedTime,
    SimitciOutfit outfit = CosmeticsCatalog.classicBurgundy,
    SimitTrayStyle tray = CosmeticsCatalog.woodTray,
    bool isGoldenNext = false,
    double tiltRadians = 0.0,
    double scale = 1.0,
  }) {
    final outlinePaint = Paint()
      ..color = const Color(0xFF23160E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final breath = sin(elapsedTime * 3.2) * 1.1;
    final happyBounce = pose == SimitciPose.happy
        ? -sin(elapsedTime * 13.0).abs() * 5.0
        : 0.0;
    final sadDrop = pose == SimitciPose.sad ? 2.8 : 0.0;
    final chargeSquash = pose == SimitciPose.charge
        ? chargeValue.clamp(0.0, 1.0) * 3.0
        : 0.0;
    final leanX = ((aimAngle + pi / 2) * 10.0).clamp(-6.5, 6.5);

    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.scale(scale, scale);

    // 1. Zemin gölgesi
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 14), width: 50, height: 14),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );

    // Altın simit parıltısı (varsa)
    if (isGoldenNext) {
      canvas.drawCircle(
        const Offset(0, -14),
        34,
        Paint()
          ..shader =
              RadialGradient(
                colors: [
                  const Color(0xFFFDE047).withValues(alpha: 0.36),
                  const Color(0xFFFDE047).withValues(alpha: 0.0),
                ],
              ).createShader(
                Rect.fromCircle(center: const Offset(0, -14), radius: 34),
              ),
      );
    }

    // Sabun kayması gibi dış eğilme efektleri için ayak pivotundan döndür
    canvas.translate(0, 12);
    canvas.rotate(tiltRadians);
    canvas.translate(0, -12 + happyBounce + sadDrop + chargeSquash);

    // 2. Bacaklar ve koyu kahve ayakkabılar
    final pantsPaint = Paint()..color = const Color(0xFF334155);
    final shoePaint = Paint()..color = const Color(0xFF451A03);

    final leftLeg = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-11.5, 1, 9.0, 12.5),
      const Radius.circular(4),
    );
    final rightLeg = RRect.fromRectAndRadius(
      const Rect.fromLTWH(2.5, 1, 9.0, 12.5),
      const Radius.circular(4),
    );
    canvas.drawRRect(leftLeg, pantsPaint);
    canvas.drawRRect(rightLeg, pantsPaint);
    canvas.drawRRect(leftLeg, outlinePaint);
    canvas.drawRRect(rightLeg, outlinePaint);

    // Ayakkabılar
    final leftShoe = Rect.fromCenter(
      center: const Offset(-7.5, 13.5),
      width: 12,
      height: 6,
    );
    final rightShoe = Rect.fromCenter(
      center: const Offset(7.5, 13.5),
      width: 12,
      height: 6,
    );
    canvas.drawOval(leftShoe, shoePaint);
    canvas.drawOval(rightShoe, shoePaint);
    canvas.drawOval(leftShoe, outlinePaint);
    canvas.drawOval(rightShoe, outlinePaint);

    // 3. Gövde (Beyaz gömlek + kozmetik renkli simitçi yeleği + kemer)
    final bodyOffset = Offset(leanX * 0.28, breath * 0.5);
    canvas.save();
    canvas.translate(bodyOffset.dx, bodyOffset.dy);

    final torsoRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-15.5, -21, 31, 25),
      const Radius.circular(9),
    );
    // Beyaz gömlek tabanı
    canvas.drawRRect(torsoRect, Paint()..color = const Color(0xFFFFFBEB));
    // Kozmetik yelek (omuzlardan bele)
    final vestRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-14.8, -19.5, 29.6, 21.5),
      const Radius.circular(8),
    );
    canvas.drawRRect(vestRect, Paint()..color = outfit.vestColor);

    // Ortada V-yaka beyaz gömlek açıklığı ve fular/düğmeler
    final vCollar = Path()
      ..moveTo(-5.8, -19.5)
      ..lineTo(0, -7.5)
      ..lineTo(5.8, -19.5)
      ..close();
    canvas.drawPath(vCollar, Paint()..color = const Color(0xFFFFFBEB));

    // Yelek nakış/şerit süslemesi (kozmetik vurgu rengi)
    final trimPaint = Paint()
      ..color = outfit.accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawLine(
      const Offset(-5.5, -18.5),
      const Offset(-1.0, -7.5),
      trimPaint,
    );
    canvas.drawLine(
      const Offset(5.5, -18.5),
      const Offset(1.0, -7.5),
      trimPaint,
    );
    // Küçük altın düğmeler
    canvas.drawCircle(
      const Offset(0, -4.5),
      1.5,
      Paint()..color = outfit.accentColor,
    );
    canvas.drawCircle(
      const Offset(0, -0.5),
      1.5,
      Paint()..color = outfit.accentColor,
    );

    // Bel kemeri
    canvas.drawRect(
      const Rect.fromLTWH(-15.0, 0.5, 30.0, 3.6),
      Paint()..color = const Color(0xFF451A03),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-2.8, 0.3, 5.6, 4.0),
      Paint()..color = const Color(0xFFFBBF24),
    );
    canvas.drawRRect(torsoRect, outlinePaint);

    // 4. Sağ Atış Kolu (poza ve nişana göre hareketli!)
    _drawThrowingArm(
      canvas,
      pose: pose,
      aimAngle: aimAngle,
      chargeValue: chargeValue,
      isGoldenNext: isGoldenNext,
      outlinePaint: outlinePaint,
    );

    // 5. Sol Kol + ELDE TUTULAN BÜYÜK 2D SİMİT TEPSİSİ (susamlı simitlerle!)
    _drawHeldSimitTray(
      canvas,
      pose: pose,
      chargeValue: chargeValue,
      traySimits: traySimits,
      tray: tray,
      isGoldenNext: isGoldenNext,
      outlinePaint: outlinePaint,
    );

    // 6. Kafa, ifade ve geleneksel Türk simitçi kasketi
    _drawHeadAndCap(
      canvas,
      pose: pose,
      outfit: outfit,
      leanX: leanX,
      outlinePaint: outlinePaint,
    );

    canvas.restore();
    canvas.restore();
  }

  static void _drawThrowingArm(
    Canvas canvas, {
    required SimitciPose pose,
    required double aimAngle,
    required double chargeValue,
    required bool isGoldenNext,
    required Paint outlinePaint,
  }) {
    const shoulder = Offset(14.0, -14.0);
    final Offset hand;
    switch (pose) {
      case SimitciPose.charge:
        final pull = chargeValue.clamp(0.0, 1.0);
        hand = Offset(22.0 + pull * 6.0, -4.0 + pull * 8.0);
      case SimitciPose.throwPose:
        hand = Offset(
          14.0 + cos(aimAngle) * 20.0,
          -14.0 + sin(aimAngle) * 18.0,
        );
      case SimitciPose.happy:
        hand = const Offset(24.0, -29.0);
      case SimitciPose.sad:
        hand = const Offset(19.0, 1.0);
      case SimitciPose.idle:
        hand = const Offset(21.0, -5.0);
    }

    // Beyaz gömlek kolu (dış çizgi + iç dolgu)
    canvas.drawLine(
      shoulder,
      hand,
      Paint()
        ..color = const Color(0xFF23160E)
        ..strokeWidth = 8.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      shoulder,
      hand,
      Paint()
        ..color = const Color(0xFFFFFBEB)
        ..strokeWidth = 5.6
        ..strokeCap = StrokeCap.round,
    );

    // El
    canvas.drawCircle(hand, 4.3, Paint()..color = const Color(0xFFF3C7A4));
    canvas.drawCircle(hand, 4.3, outlinePaint);

    // Nişan alırken (charge) sağ elinde fırlatılmaya hazır sıcak simit görünsün!
    if (pose == SimitciPose.charge) {
      drawMiniSimit(
        canvas,
        hand.translate(3.0, -2.5),
        radius: 6.4,
        golden: isGoldenNext,
      );
    }
  }

  /// Sol kolda/elde açıkça tutulan 2D simit tepsisi ve üstündeki simitler.
  static void _drawHeldSimitTray(
    Canvas canvas, {
    required SimitciPose pose,
    required double chargeValue,
    required int traySimits,
    required SimitTrayStyle tray,
    required bool isGoldenNext,
    required Paint outlinePaint,
  }) {
    final tilt = pose == SimitciPose.charge ? -0.10 * chargeValue : 0.0;
    final trayCenter = Offset(-21.0, pose == SimitciPose.happy ? -12.0 : -8.5);

    // Sol kol (omuzdan tepsinin altına destek)
    const leftShoulder = Offset(-14.0, -14.0);
    final leftHand = trayCenter.translate(2.5, 6.5);
    canvas.drawLine(
      leftShoulder,
      leftHand,
      Paint()
        ..color = const Color(0xFF23160E)
        ..strokeWidth = 8.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      leftShoulder,
      leftHand,
      Paint()
        ..color = const Color(0xFFFFFBEB)
        ..strokeWidth = 5.6
        ..strokeCap = StrokeCap.round,
    );

    // Boyun askısı (geleneksel deri/kumaş kayış: boyundan tepsinin iki yanına uzanır!)
    final strapPaint = Paint()
      ..color = const Color(0xFF78350F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final strapBack = Path()
      ..moveTo(-4.0, -20.0)
      ..quadraticBezierTo(
        -18.0,
        -19.0,
        trayCenter.dx - 16.0,
        trayCenter.dy - 1.0,
      );
    final strapFront = Path()
      ..moveTo(4.0, -20.0)
      ..quadraticBezierTo(
        -4.0,
        -14.0,
        trayCenter.dx + 14.0,
        trayCenter.dy - 1.5,
      );
    canvas.drawPath(strapBack, strapPaint);
    canvas.drawPath(strapFront, strapPaint);

    canvas.save();
    canvas.translate(trayCenter.dx, trayCenter.dy);
    canvas.rotate(tilt);

    // Tepsi gölgesi / alt kenarı (3D kalınlık hissi veren 2D alt şerit)
    final trayBottom = Rect.fromCenter(
      center: const Offset(0, 3.0),
      width: 38,
      height: 18,
    );
    canvas.drawOval(trayBottom, Paint()..color = const Color(0xFF451A03));
    canvas.drawOval(trayBottom, outlinePaint);

    // Tepsi üst yüzeyi (ahşap / bakır / altın kozmetik!)
    final trayTop = Rect.fromCenter(center: Offset.zero, width: 38, height: 17);
    canvas.drawOval(trayTop, Paint()..color = tray.fillColor);
    // Beyaz temiz simitçi bezi / kağıdı
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, 0.5), width: 30, height: 12),
      Paint()..color = const Color(0xFFFFF7ED).withValues(alpha: 0.78),
    );
    // Parlak tepsi çerçevesi
    canvas.drawOval(
      trayTop,
      Paint()
        ..color = isGoldenNext ? const Color(0xFFFEF08A) : tray.rimColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.drawOval(trayTop, outlinePaint);

    // Tepsi üstündeki susamlı simit yığını (kalan simit sayısına göre canlı!)
    const stackSpots = [
      Offset(-9.0, 0.5),
      Offset(0.0, 1.5),
      Offset(9.0, 0.5),
      Offset(-5.0, -4.0),
      Offset(5.0, -4.0),
      Offset(0.0, -8.5),
    ];
    final visibleCount = traySimits.clamp(0, stackSpots.length);
    for (var i = 0; i < visibleCount; i++) {
      final isTopGolden = isGoldenNext && i == visibleCount - 1;
      drawMiniSimit(canvas, stackSpots[i], radius: 5.5, golden: isTopGolden);
    }

    canvas.restore();

    // Tepsiyi alttan kavrayan sol el parmakları
    canvas.drawCircle(leftHand, 4.3, Paint()..color = const Color(0xFFF3C7A4));
    canvas.drawCircle(leftHand, 4.3, outlinePaint);
  }

  static void _drawHeadAndCap(
    Canvas canvas, {
    required SimitciPose pose,
    required SimitciOutfit outfit,
    required double leanX,
    required Paint outlinePaint,
  }) {
    final headCenter = Offset(leanX * 0.22, -31.0);

    // Boyun
    canvas.drawRect(
      Rect.fromCenter(
        center: headCenter.translate(0, 10.5),
        width: 7.5,
        height: 6.0,
      ),
      Paint()..color = const Color(0xFFE6B58E),
    );

    // Kulaklar
    canvas.drawCircle(
      headCenter.translate(-11.2, 1.0),
      3.0,
      Paint()..color = const Color(0xFFF3C7A4),
    );
    canvas.drawCircle(
      headCenter.translate(11.2, 1.0),
      3.0,
      Paint()..color = const Color(0xFFF3C7A4),
    );

    // Yüz (sıcak ten rengi + ince kontur)
    canvas.drawCircle(
      headCenter,
      11.6,
      Paint()..color = const Color(0xFFF5CCA8),
    );
    canvas.drawCircle(headCenter, 11.6, outlinePaint);

    // Pembe yanaklar
    final cheekPaint = Paint()
      ..color = const Color(0xFFF87171).withValues(alpha: 0.34);
    canvas.drawOval(
      Rect.fromCenter(
        center: headCenter.translate(-6.2, 3.2),
        width: 4.4,
        height: 2.6,
      ),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: headCenter.translate(6.2, 3.2),
        width: 4.4,
        height: 2.6,
      ),
      cheekPaint,
    );

    // Gözler (poza göre sevinçli veya odaklı)
    final eyeLookX = (leanX * 0.14).clamp(-1.2, 1.2);
    if (pose == SimitciPose.happy) {
      // Mutlu yay gözler ^_^
      final arcPaint = Paint()
        ..color = const Color(0xFF1F2937)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCenter(
          center: headCenter.translate(-4.0, -0.5),
          width: 4.4,
          height: 3.4,
        ),
        pi,
        pi,
        false,
        arcPaint,
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: headCenter.translate(4.0, -0.5),
          width: 4.4,
          height: 3.4,
        ),
        pi,
        pi,
        false,
        arcPaint,
      );
    } else {
      canvas.drawCircle(
        headCenter.translate(-4.0 + eyeLookX, -0.6),
        1.75,
        Paint()..color = const Color(0xFF1F2937),
      );
      canvas.drawCircle(
        headCenter.translate(4.0 + eyeLookX, -0.6),
        1.75,
        Paint()..color = const Color(0xFF1F2937),
      );
      // Göz ışıltısı
      canvas.drawCircle(
        headCenter.translate(-3.4 + eyeLookX, -1.2),
        0.55,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        headCenter.translate(4.6 + eyeLookX, -1.2),
        0.55,
        Paint()..color = Colors.white,
      );
    }

    // Kaşlar
    final browPaint = Paint()
      ..color = const Color(0xFF451A03)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    if (pose == SimitciPose.charge) {
      // Odaklı nişan kaşları
      canvas.drawLine(
        headCenter.translate(-6.2, -4.4),
        headCenter.translate(-2.0, -3.5),
        browPaint,
      );
      canvas.drawLine(
        headCenter.translate(6.2, -4.4),
        headCenter.translate(2.0, -3.5),
        browPaint,
      );
    } else if (pose == SimitciPose.sad) {
      canvas.drawLine(
        headCenter.translate(-6.2, -3.4),
        headCenter.translate(-2.2, -4.5),
        browPaint,
      );
      canvas.drawLine(
        headCenter.translate(6.2, -3.4),
        headCenter.translate(2.2, -4.5),
        browPaint,
      );
    } else {
      canvas.drawLine(
        headCenter.translate(-6.0, -4.2),
        headCenter.translate(-2.2, -4.2),
        browPaint,
      );
      canvas.drawLine(
        headCenter.translate(6.0, -4.2),
        headCenter.translate(2.2, -4.2),
        browPaint,
      );
    }

    // Ağız
    final mouthPaint = Paint()
      ..color = const Color(0xFF7C2D12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.7
      ..strokeCap = StrokeCap.round;
    if (pose == SimitciPose.sad) {
      canvas.drawArc(
        Rect.fromCenter(
          center: headCenter.translate(0, 6.4),
          width: 6.4,
          height: 3.6,
        ),
        pi,
        pi,
        false,
        mouthPaint,
      );
    } else if (pose == SimitciPose.happy) {
      canvas.drawArc(
        Rect.fromCenter(
          center: headCenter.translate(0, 3.8),
          width: 8.6,
          height: 6.0,
        ),
        0,
        pi,
        true,
        Paint()..color = const Color(0xFF991B1B),
      );
      canvas.drawArc(
        Rect.fromCenter(
          center: headCenter.translate(0, 3.8),
          width: 8.6,
          height: 6.0,
        ),
        0,
        pi,
        false,
        mouthPaint,
      );
    } else {
      canvas.drawArc(
        Rect.fromCenter(
          center: headCenter.translate(0, 3.8),
          width: 6.8,
          height: 4.0,
        ),
        0.15,
        pi - 0.3,
        false,
        mouthPaint,
      );
    }

    // Koyu kahve saç kenarları
    final hairPaint = Paint()..color = const Color(0xFF3E2723);
    canvas.drawCircle(headCenter.translate(-9.8, -4.2), 3.0, hairPaint);
    canvas.drawCircle(headCenter.translate(9.8, -4.2), 3.0, hairPaint);

    // Geleneksel Türk Simitçi Kasketi (kıyafet rengiyle uyumlu!)
    final capBaseColor = Color.lerp(
      outfit.vestColor,
      const Color(0xFF1F2937),
      0.38,
    )!;
    final capPath = Path()
      ..moveTo(headCenter.dx - 13.0, headCenter.dy - 5.2)
      ..quadraticBezierTo(
        headCenter.dx - 12.5,
        headCenter.dy - 17.5,
        headCenter.dx + 1.0,
        headCenter.dy - 17.0,
      )
      ..quadraticBezierTo(
        headCenter.dx + 14.0,
        headCenter.dy - 16.0,
        headCenter.dx + 13.0,
        headCenter.dy - 5.2,
      )
      ..close();
    canvas.drawPath(capPath, Paint()..color = capBaseColor);
    canvas.drawPath(capPath, outlinePaint);

    // Kasket siperliği (güneşlik)
    final visorRect = Rect.fromCenter(
      center: headCenter.translate(2.5, -5.2),
      width: 24.0,
      height: 5.2,
    );
    canvas.drawOval(visorRect, Paint()..color = const Color(0xFF1F2937));
    canvas.drawOval(visorRect, outlinePaint);

    // Kasket tepesi düğmesi
    canvas.drawCircle(
      headCenter.translate(0, -16.6),
      1.8,
      Paint()..color = outfit.accentColor,
    );
  }

  /// Tepside veya elde çizilen çıtır susamlı 2D simit ikonu.
  static void drawMiniSimit(
    Canvas canvas,
    Offset center, {
    double radius = 5.5,
    bool golden = false,
  }) {
    final crust = golden ? const Color(0xFFFACC15) : const Color(0xFFD97706);
    final edge = golden ? const Color(0xFFA16207) : const Color(0xFF78350F);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.62,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = crust
        ..style = PaintingStyle.stroke
        ..strokeWidth = radius * 0.44,
    );

    // Susam taneleri
    final sesame = Paint()..color = const Color(0xFFFEF3C7);
    for (var i = 0; i < 6; i++) {
      final a = i * (pi / 3);
      canvas.drawCircle(
        Offset(center.dx + cos(a) * radius, center.dy + sin(a) * radius),
        0.9,
        sesame,
      );
    }
  }
}
