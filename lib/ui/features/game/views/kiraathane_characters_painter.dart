part of 'kiraathane_painter.dart';

/// Koltuk, amcalar, ince belli çay bardakları, kedi ve gezen çaycı çizimleri.
extension KiraathaneCharactersPainter on KiraathanePainter {
  void _drawSeatTableItems(
    Canvas canvas,
    SeatInstance seat, {
    required bool isLocked,
  }) {
    final isDrinking = seat.status == SeatStatus.drinking;
    final popScale = 1.0 + sin(seat.hitPop * pi) * 0.18;

    // 1. Koltuk hedef alanı vurgusu (aktif amca varsa hafif halka, kilitliyse parlak yeşil!)
    if (isLocked) {
      canvas.drawCircle(
        seat.seatCenter,
        seat.hitRadius * 0.72,
        Paint()..color = const Color(0xFF4ADE80).withValues(alpha: 0.24),
      );
      canvas.drawCircle(
        seat.seatCenter,
        seat.hitRadius * 0.72,
        Paint()
          ..color = const Color(0xFF4ADE80)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // 2. Simit Tabağı
    canvas.save();
    canvas.translate(seat.plateOffset.dx, seat.plateOffset.dy);
    canvas.scale(popScale);

    final plateRadius = seat.hitRadius > 36 ? 12.5 : 10.0;
    if (!_drawSprite(
      canvas,
      'objects/plate_empty',
      Rect.fromCircle(center: Offset.zero, radius: plateRadius * 1.15),
    )) {
      canvas.drawCircle(
        Offset.zero,
        plateRadius,
        Paint()..color = const Color(0xFFF8FAFC),
      );
      canvas.drawCircle(
        Offset.zero,
        plateRadius,
        Paint()
          ..color = isLocked
              ? const Color(0xFF22C55E)
              : (isDrinking ? const Color(0xFFD97706) : const Color(0xFFCBD5E1))
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 2.2 : 1.4,
      );
    } else if (isLocked) {
      canvas.drawCircle(
        Offset.zero,
        plateRadius,
        Paint()
          ..color = const Color(0xFF22C55E)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
    }

    if (seat.status == SeatStatus.happy) {
      _drawSimitIcon(canvas, Offset.zero, plateRadius * 0.82, 0.35);
    }
    canvas.restore();

    // 2b. Kemal Amca gazete ön uyarısı veya aktif gazete engeli!
    if (seat.isNewspaperWarning || seat.isBlockingWithNewspaper) {
      final blocking = seat.isBlockingWithNewspaper;
      final wobble = blocking ? 0.0 : sin(vm.elapsedTime * 22) * 2.0;
      final newsW = blocking ? 36.0 : 22.0;
      final newsH = blocking ? 24.0 : 15.0;
      final newsCenter = seat.plateOffset + Offset(wobble, blocking ? -1 : -5);
      final usedNewsSprite =
          blocking &&
          _drawSprite(
            canvas,
            'objects/newspaper_open',
            Rect.fromCenter(center: newsCenter, width: newsW, height: newsH),
          );
      if (!usedNewsSprite) {
        final newsRect = RRect.fromRectAndRadius(
          Rect.fromCenter(center: newsCenter, width: newsW, height: newsH),
          const Radius.circular(3),
        );
        canvas.drawRRect(
          newsRect,
          Paint()
            ..color = blocking
                ? const Color(0xFFF1F5F9)
                : const Color(0xFFFEF3C7),
        );
        canvas.drawRRect(
          newsRect,
          Paint()
            ..color = blocking
                ? const Color(0xFFEF4444)
                : const Color(0xFFF59E0B)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6,
        );
        _drawText(
          canvas,
          blocking ? 'GAZETE' : '!',
          newsCenter,
          fontSize: blocking ? 7.2 : 10.0,
          color: blocking ? const Color(0xFF991B1B) : const Color(0xFFB45309),
          bold: true,
        );
      }
    }

    // 3. İnce Belli Çay Bardağı (Amca oturuyorsa dolu/azalan, kalktıysa çaycı toplayana kadar boş bardak)
    if (seat.uncle != null) {
      _drawTeaGlass(
        canvas,
        seat.teaOffset,
        ratio: seat.teaRatio,
        urgent: seat.isUrgent,
        empty: seat.status == SeatStatus.sad,
        compact: seat.hitRadius <= 36,
      );
    } else if (seat.hasEmptyGlass) {
      _drawTeaGlass(
        canvas,
        seat.teaOffset,
        ratio: 0.0,
        urgent: false,
        empty: true,
        compact: seat.hitRadius <= 36,
      );
    }
  }

  void _drawSeatCharacter(Canvas canvas, SeatInstance seat) {
    final anchor = seat.uncleAnchor;
    if (seat.uncle == null) {
      // Boş ahşap kıraathane sandalyesi
      canvas.save();
      canvas.translate(anchor.dx, anchor.dy);
      final isHorizontal =
          seat.side == SeatSide.west || seat.side == SeatSide.east;
      final chairKey = isHorizontal
          ? 'objects/chair_side'
          : 'objects/chair_top';
      if (!_drawSprite(
        canvas,
        chairKey,
        Rect.fromCenter(center: Offset.zero, width: 34, height: 34),
        flipX: seat.side == SeatSide.east,
      )) {
        final chairRect = isHorizontal
            ? Rect.fromCenter(center: Offset.zero, width: 15, height: 30)
            : Rect.fromCenter(center: Offset.zero, width: 30, height: 15);
        canvas.drawRRect(
          RRect.fromRectAndRadius(chairRect, const Radius.circular(4)),
          Paint()..color = const Color(0xFF4A2B17),
        );
      }
      canvas.restore();
      return;
    }

    final uncle = seat.uncle!;
    final bob = seat.status == SeatStatus.happy
        ? -sin(vm.elapsedTime * 11).abs() * 3.5
        : sin(vm.elapsedTime * 2.5 + anchor.dx) * 1.1;

    canvas.save();
    canvas.translate(anchor.dx, anchor.dy + bob);

    // Önce `assets/images/characters/{id}_{view}_{mood}.png` sprite'ını dene!
    final spriteKey = SpriteCache.uncleKey(
      uncleId: uncle.id,
      side: seat.side,
      status: seat.status,
      urgent: seat.isUrgent,
    );
    final usedSprite = _drawSprite(
      canvas,
      spriteKey,
      const Rect.fromLTWH(-28, -36, 56, 56),
      flipX: seat.side == SeatSide.east,
    );

    if (!usedSprite) {
      switch (seat.side) {
        case SeatSide.north:
          _drawFrontUncle(canvas, uncle, seat.status, seat.isUrgent);
        case SeatSide.south:
          _drawBackUncle(canvas, uncle, seat.status, seat.isUrgent);
        case SeatSide.west:
          _drawSideUncle(
            canvas,
            uncle,
            seat.status,
            seat.isUrgent,
            facingRight: true,
          );
        case SeatSide.east:
          _drawSideUncle(
            canvas,
            uncle,
            seat.status,
            seat.isUrgent,
            facingRight: false,
          );
      }
    }

    if (uncle.isMuhtar) {
      canvas.drawCircle(
        const Offset(8, 3),
        3.5,
        Paint()..color = const Color(0xFFFACC15),
      );
      final tagRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-22, -37, 44, 12),
        const Radius.circular(6),
      );
      canvas.drawRRect(tagRect, Paint()..color = const Color(0xFFB45309));
      _drawText(
        canvas,
        'MUHTAR',
        const Offset(0, -31),
        fontSize: 7.5,
        color: const Color(0xFFFEF08A),
        bold: true,
      );
    }

    canvas.restore();
  }

  /// Masanın ortasına zıplayan sevimli kıraathane tekir kedisi.
  void _drawTableCat(Canvas canvas, Offset center) {
    if (_drawSprite(
      canvas,
      'objects/cat_table',
      Rect.fromCenter(center: center, width: 42, height: 42),
    )) {
      return;
    }
    final sway = sin(vm.elapsedTime * 7) * 3.5;
    canvas.save();
    canvas.translate(center.dx, center.dy);

    final tail = Path()
      ..moveTo(9, 4)
      ..quadraticBezierTo(18, 2 + sway, 17, -7 + sway);
    canvas.drawPath(
      tail,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawOval(
      const Rect.fromLTWH(-12, -5, 24, 15),
      Paint()..color = const Color(0xFFF59E0B),
    );
    canvas.drawCircle(
      const Offset(-4, -9),
      8.0,
      Paint()..color = const Color(0xFFF59E0B),
    );
    final leftEar = Path()
      ..moveTo(-11, -13)
      ..lineTo(-9, -20)
      ..lineTo(-4, -15)
      ..close();
    final rightEar = Path()
      ..moveTo(-2, -15)
      ..lineTo(3, -20)
      ..lineTo(4, -13)
      ..close();
    canvas.drawPath(leftEar, Paint()..color = const Color(0xFFD97706));
    canvas.drawPath(rightEar, Paint()..color = const Color(0xFFD97706));
    canvas.drawCircle(
      const Offset(-6.5, -9.5),
      1.3,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      const Offset(-1.5, -9.5),
      1.3,
      Paint()..color = const Color(0xFF1F2937),
    );
    canvas.drawCircle(
      const Offset(-4, -7.2),
      1.2,
      Paint()..color = const Color(0xFFEC4899),
    );

    canvas.restore();
  }

  /// Kuzey kenarında yüzü oyuncuya dönük emekli amca.
  void _drawFrontUncle(
    Canvas canvas,
    UncleArchetype uncle,
    SeatStatus status,
    bool urgent,
  ) {
    // Sandalye sırtı
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-20, -14, 40, 22),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF4A2B17),
    );

    // Omuzlar & gömlek + örgü yelek
    canvas.drawOval(
      const Rect.fromLTWH(-20, -4, 40, 20),
      Paint()..color = uncle.shirtColor,
    );
    final vestPath = Path()
      ..moveTo(-18, 12)
      ..quadraticBezierTo(-17, -2, -7, -4)
      ..lineTo(0, 3)
      ..lineTo(7, -4)
      ..quadraticBezierTo(17, -2, 18, 12)
      ..close();
    canvas.drawPath(vestPath, Paint()..color = uncle.vestColor);

    // Kafa
    const headCenter = Offset(0, -13);
    canvas.drawCircle(headCenter, 13.5, Paint()..color = uncle.skinColor);

    if (!uncle.hasKasket) {
      // Kel kafa parlaması
      canvas.drawOval(
        const Rect.fromLTWH(-7, -23, 8, 4),
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
      // Yanlardan beyaz saçlar
      final hairPaint = Paint()..color = const Color(0xFFF3F4F6);
      canvas.drawCircle(const Offset(-12.5, -13), 4.2, hairPaint);
      canvas.drawCircle(const Offset(-11.2, -17), 3.2, hairPaint);
      canvas.drawCircle(const Offset(12.5, -13), 4.2, hairPaint);
      canvas.drawCircle(const Offset(11.2, -17), 3.2, hairPaint);
    } else {
      // Türk kasketi
      canvas.drawArc(
        const Rect.fromLTWH(-14.5, -27, 29, 13),
        pi,
        pi,
        true,
        Paint()..color = uncle.kasketColor,
      );
      canvas.drawRect(
        const Rect.fromLTWH(-14, -21, 28, 3.5),
        Paint()..color = uncle.kasketColor,
      );
      canvas.drawArc(
        const Rect.fromLTWH(-12, -20.5, 24, 5.5),
        0,
        pi,
        true,
        Paint()..color = const Color(0xFF1F2937),
      );
      final hairPaint = Paint()..color = const Color(0xFFF3F4F6);
      canvas.drawCircle(const Offset(-12.5, -14), 3.0, hairPaint);
      canvas.drawCircle(const Offset(12.5, -14), 3.0, hairPaint);
    }

    // Gözler & kaşlar
    final eyePaint = Paint()
      ..color = const Color(0xFF1F2937)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    if (status == SeatStatus.happy) {
      canvas.drawArc(
        const Rect.fromLTWH(-7.5, -15, 5, 4),
        pi,
        pi,
        false,
        eyePaint,
      );
      canvas.drawArc(
        const Rect.fromLTWH(2.5, -15, 5, 4),
        pi,
        pi,
        false,
        eyePaint,
      );
    } else if (status == SeatStatus.sad) {
      canvas.drawLine(
        const Offset(-7, -14),
        const Offset(-2.5, -12.5),
        eyePaint,
      );
      canvas.drawLine(const Offset(7, -14), const Offset(2.5, -12.5), eyePaint);
    } else {
      final r = urgent ? 2.0 : 1.5;
      canvas.drawCircle(
        const Offset(-4.8, -13),
        r,
        Paint()..color = const Color(0xFF1F2937),
      );
      canvas.drawCircle(
        const Offset(4.8, -13),
        r,
        Paint()..color = const Color(0xFF1F2937),
      );
      final browPaint = Paint()
        ..color = uncle.mustacheColor
        ..strokeWidth = 2.0;
      if (urgent) {
        canvas.drawLine(
          const Offset(-8, -17.5),
          const Offset(-2.5, -16),
          browPaint,
        );
        canvas.drawLine(
          const Offset(8, -17.5),
          const Offset(2.5, -16),
          browPaint,
        );
      } else {
        canvas.drawLine(
          const Offset(-8, -17),
          const Offset(-2.5, -17),
          browPaint,
        );
        canvas.drawLine(
          const Offset(2.5, -17),
          const Offset(8, -17),
          browPaint,
        );
      }
    }

    // Gözlük
    if (uncle.hasGlasses) {
      final glassPaint = Paint()
        ..color = const Color(0xFF374151)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1;
      canvas.drawCircle(const Offset(-4.8, -13), 3.8, glassPaint);
      canvas.drawCircle(const Offset(4.8, -13), 3.8, glassPaint);
      canvas.drawLine(const Offset(-1, -13), const Offset(1, -13), glassPaint);
    }

    // Burun
    canvas.drawCircle(
      const Offset(0, -10.5),
      2.0,
      Paint()..color = const Color(0xFFD99C72),
    );

    // Bıyık
    _drawMustache(canvas, uncle, const Offset(0, -8.5));

    // Tespih
    if (uncle.hasTespih) {
      final sway = sin(vm.elapsedTime * 5) * 3.5;
      final beadPaint = Paint()..color = const Color(0xFFD97706);
      for (var b = 0; b < 4; b++) {
        canvas.drawCircle(
          Offset(17 + sway * (b * 0.25), 1 + b * 3.0),
          1.6,
          beadPaint,
        );
      }
    }
  }

  /// Güney kenarında sırtı kısmen oyuncuya dönük, masaya bakan emekli amca.
  void _drawBackUncle(
    Canvas canvas,
    UncleArchetype uncle,
    SeatStatus status,
    bool urgent,
  ) {
    // Omuzlar & örgü yelek arkası
    canvas.drawOval(
      const Rect.fromLTWH(-19, -4, 38, 18),
      Paint()..color = uncle.vestColor,
    );
    // Sandalye sırtı (en önde)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-16, 4, 32, 12),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF4A2B17),
    );

    // Kafa (üstten & arkadan görünüm — kel tepe + beyaz ense/yan saç!)
    const headCenter = Offset(0, -7);
    canvas.drawCircle(headCenter, 12.5, Paint()..color = uncle.skinColor);

    if (!uncle.hasKasket) {
      // Parlayan kel tepe
      canvas.drawOval(
        const Rect.fromLTWH(-5, -15, 9, 5),
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
      // Yanlardan ve enseden gür beyaz saç hilali
      final hairPaint = Paint()..color = const Color(0xFFF3F4F6);
      canvas.drawArc(
        const Rect.fromLTWH(-13, -15, 26, 20),
        0.15,
        pi - 0.3,
        false,
        Paint()
          ..color = const Color(0xFFF3F4F6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(const Offset(-11.5, -8), 3.4, hairPaint);
      canvas.drawCircle(const Offset(11.5, -8), 3.4, hairPaint);
    } else {
      // Kasket arkası
      canvas.drawCircle(headCenter, 12.8, Paint()..color = uncle.kasketColor);
      canvas.drawArc(
        const Rect.fromLTWH(-12.5, -14, 25, 19),
        0.25,
        pi - 0.5,
        false,
        Paint()
          ..color = const Color(0xFFF3F4F6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2,
      );
    }

    // Pala bıyığın yanlardan minik ucu :)
    if (uncle.mustacheStyle == MustacheStyle.pala) {
      final mPaint = Paint()..color = uncle.mustacheColor;
      canvas.drawCircle(const Offset(-12.5, -10.5), 2.3, mPaint);
      canvas.drawCircle(const Offset(12.5, -10.5), 2.3, mPaint);
    }

    // Mutlu / acil minik durum işareti
    if (urgent) {
      _drawText(
        canvas,
        '!',
        const Offset(0, -24),
        fontSize: 13,
        color: const Color(0xFFEF4444),
        bold: true,
      );
    }
  }

  /// Batı veya Doğu kenarında masaya doğru yandan bakan emekli amca.
  void _drawSideUncle(
    Canvas canvas,
    UncleArchetype uncle,
    SeatStatus status,
    bool urgent, {
    required bool facingRight,
  }) {
    canvas.save();
    if (!facingRight) {
      canvas.scale(-1, 1);
    }

    // Sandalye arkası (sol tarafta)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-15, -16, 10, 32),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF4A2B17),
    );

    // Gövde & örgü yelek
    canvas.drawOval(
      const Rect.fromLTWH(-11, -13, 22, 28),
      Paint()..color = uncle.shirtColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, -11, 18, 24),
        const Radius.circular(7),
      ),
      Paint()..color = uncle.vestColor,
    );

    // Kafa (profil sağa dönük)
    const head = Offset(2, -10);
    canvas.drawCircle(head, 12.2, Paint()..color = uncle.skinColor);

    if (!uncle.hasKasket) {
      // Kel tepe + arka/yan beyaz saç
      canvas.drawOval(
        const Rect.fromLTWH(-2, -20, 7, 3.5),
        Paint()..color = Colors.white.withValues(alpha: 0.35),
      );
      final hair = Paint()..color = const Color(0xFFF3F4F6);
      canvas.drawCircle(const Offset(-8.5, -10), 4.2, hair);
      canvas.drawCircle(const Offset(-7, -14.5), 3.4, hair);
      canvas.drawCircle(const Offset(-7, -5.5), 3.2, hair);
    } else {
      // Yandan kasket + siperlik sağa uzanır
      canvas.drawArc(
        const Rect.fromLTWH(-10, -23, 24, 12),
        pi,
        pi,
        true,
        Paint()..color = uncle.kasketColor,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(6, -18, 12, 3.5),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFF1F2937),
      );
      canvas.drawCircle(
        const Offset(-8, -11),
        3.0,
        Paint()..color = const Color(0xFFF3F4F6),
      );
    }

    // Göz
    if (status == SeatStatus.happy) {
      canvas.drawArc(
        const Rect.fromLTWH(5, -13, 5, 4),
        pi,
        pi,
        false,
        Paint()
          ..color = const Color(0xFF1F2937)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    } else {
      canvas.drawCircle(
        const Offset(8, -11),
        urgent ? 2.0 : 1.6,
        Paint()..color = const Color(0xFF1F2937),
      );
    }

    if (uncle.hasGlasses) {
      canvas.drawCircle(
        const Offset(8, -11),
        3.6,
        Paint()
          ..color = const Color(0xFF374151)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }

    // Burun ve sağa uzanan gür bıyık!
    canvas.drawCircle(
      const Offset(13.5, -9),
      2.1,
      Paint()..color = const Color(0xFFD99C72),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(5, -7.5, 11, 4.4),
        const Radius.circular(2.2),
      ),
      Paint()..color = uncle.mustacheColor,
    );

    canvas.restore();
  }

  void _drawMustache(Canvas canvas, UncleArchetype uncle, Offset center) {
    final paint = Paint()..color = uncle.mustacheColor;
    final stroke = Paint()
      ..color = Colors.black.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    if (uncle.mustacheStyle == MustacheStyle.pala) {
      final path = Path()
        ..moveTo(center.dx, center.dy - 1)
        ..quadraticBezierTo(
          center.dx - 8,
          center.dy - 2,
          center.dx - 12,
          center.dy + 3.5,
        )
        ..quadraticBezierTo(
          center.dx - 6,
          center.dy + 3.5,
          center.dx,
          center.dy + 1.5,
        )
        ..quadraticBezierTo(
          center.dx + 6,
          center.dy + 3.5,
          center.dx + 12,
          center.dy + 3.5,
        )
        ..quadraticBezierTo(
          center.dx + 8,
          center.dy - 2,
          center.dx,
          center.dy - 1,
        )
        ..close();
      canvas.drawPath(path, paint);
      canvas.drawPath(path, stroke);
    } else if (uncle.mustacheStyle == MustacheStyle.thick) {
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + const Offset(0, 1),
          width: 18,
          height: 4.8,
        ),
        const Radius.circular(2.5),
      );
      canvas.drawRRect(r, paint);
      canvas.drawRRect(r, stroke);
    } else {
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center + const Offset(0, 1),
          width: 15,
          height: 3.8,
        ),
        const Radius.circular(2),
      );
      canvas.drawRRect(r, paint);
      canvas.drawRRect(r, stroke);
    }
  }

  void _drawTeaGlass(
    Canvas canvas,
    Offset center, {
    required double ratio,
    required bool urgent,
    required bool empty,
    required bool compact,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (compact) {
      canvas.scale(0.84);
    }
    if (urgent && !empty) {
      canvas.translate(sin(vm.elapsedTime * 36) * 1.8, 0);
    }

    // Acil kırmızı uyarı halkası
    if (urgent && !empty) {
      final pulse = 0.5 + 0.5 * sin(vm.elapsedTime * 10);
      canvas.drawCircle(
        const Offset(0, 1),
        15.5 + pulse * 3,
        Paint()
          ..color = const Color(0xFFEF4444)
              .withValues(alpha: 0.45 + pulse * 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }

    // Varsa yarı gerçekçi ince belli çay bardağı sprite'ını çiz (dolu/yarım/boş)
    final teaSpriteKey = SpriteCache.teaGlassKey(ratio: ratio, empty: empty);
    final usedTeaSprite = _drawSprite(
      canvas,
      teaSpriteKey,
      const Rect.fromLTWH(-14, -14, 28, 28),
    );

    if (!usedTeaSprite) {
      // Çay tabağı
      canvas.drawOval(
        const Rect.fromLTWH(-11, 5, 22, 10),
        Paint()..color = const Color(0xFFF8FAFC),
      );
      canvas.drawOval(
        const Rect.fromLTWH(-8.5, 6.5, 17, 7),
        Paint()
          ..color = const Color(0xFFDC2626)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );

      // İnce belli bardak yolu
      final glassPath = Path()
        ..moveTo(-6.5, -10)
        ..cubicTo(-4.5, -3, -4.5, 1, -7.0, 8)
        ..quadraticBezierTo(0, 10.5, 7.0, 8)
        ..cubicTo(4.5, 1, 4.5, -3, 6.5, -10)
        ..close();

      canvas.drawPath(
        glassPath,
        Paint()..color = Colors.white.withValues(alpha: 0.34),
      );

      if (!empty && ratio > 0) {
        canvas.save();
        canvas.clipPath(glassPath);
        final clamped = ratio.clamp(0.0, 1.0);
        final topY = 9.0 - clamped * 17.5;
        final teaPaint = Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: const [
              Color(0xFFC2410C),
              Color(0xFF991B1B),
              Color(0xFF581010),
            ],
          ).createShader(Rect.fromLTWH(-10, topY, 20, 22));
        canvas.drawRect(Rect.fromLTWH(-10, topY, 20, 22), teaPaint);
        canvas.restore();
      }

      // Bardak cam çizgisi
      canvas.drawPath(
        glassPath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    // Dairesel çay zamanlayıcı halkası
    if (!empty) {
      canvas.drawCircle(
        const Offset(0, 1),
        14.5,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8,
      );
      final arcColor = ratio < 0.35
          ? const Color(0xFFEF4444)
          : (ratio < 0.6 ? const Color(0xFFF59E0B) : const Color(0xFF4ADE80));
      canvas.drawArc(
        Rect.fromCircle(center: const Offset(0, 1), radius: 14.5),
        -pi / 2,
        pi * 2 * ratio.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = arcColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8
          ..strokeCap = StrokeCap.round,
      );
    }

    // Sıcak çay buharı
    if (!empty && ratio > 0.15) {
      final p = (vm.elapsedTime * 2.1 + center.dx) % 1.0;
      final steam = Path()
        ..moveTo(-2, -11 - p * 7)
        ..quadraticBezierTo(2, -14 - p * 7, -1, -17 - p * 7);
      canvas.drawPath(
        steam,
        Paint()
          ..color = Colors.white.withValues(alpha: (1 - p) * 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }

    canvas.restore();
  }

  void _drawCayci(Canvas canvas, {required bool isLocked}) {
    final c = vm.cayci;
    final bob = sin(c.walkPhase * 2) * 1.8;
    final traySwing = sin(c.walkPhase) * 3.0;
    final side = c.facingX >= 0 ? 1.0 : -1.0;

    canvas.save();
    canvas.translate(c.position.dx, c.position.dy);

    // Kilitli hedef halkası (2x bonus vurgusu)
    if (isLocked) {
      canvas.drawCircle(
        Offset.zero,
        c.hitRadius * 0.85,
        Paint()..color = const Color(0xFF38BDF8).withValues(alpha: 0.22),
      );
      canvas.drawCircle(
        Offset.zero,
        c.hitRadius * 0.85,
        Paint()
          ..color = const Color(0xFF38BDF8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
    }

    // Yer gölgesi
    canvas.drawOval(
      const Rect.fromLTWH(-18, 10, 36, 12),
      Paint()..color = Colors.black.withValues(alpha: 0.34),
    );

    canvas.translate(0, bob);

    // Varsa 4 karelik yürüyen çaycı sprite'ını kullan!
    final walkFrame = (c.walkPhase ~/ 1.6) % 4;
    final usedCayciSprite = _drawSprite(
      canvas,
      SpriteCache.cayciWalkKey(walkFrame),
      const Rect.fromLTWH(-28, -32, 56, 56),
      flipX: side < 0,
    );

    if (!usedCayciSprite) {
      // Hareketli ayaklar
      final legShift = sin(c.walkPhase) * 3.5;
      final footPaint = Paint()..color = const Color(0xFF1F2937);
      canvas.drawCircle(Offset(-5, 11 + legShift), 3.4, footPaint);
      canvas.drawCircle(Offset(5, 11 - legShift), 3.4, footPaint);

      // Beyaz gömlek & klasik çaycı önlüğü (koyu lacivert/bordo)
      canvas.drawOval(
        const Rect.fromLTWH(-15, -6, 30, 20),
        Paint()..color = const Color(0xFFF8FAFC),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-11, -3, 22, 16),
          const Radius.circular(5),
        ),
        Paint()..color = const Color(0xFF0F4C81),
      );
      canvas.drawLine(
        const Offset(-6, -7),
        const Offset(-6, -2),
        Paint()
          ..color = const Color(0xFF0F4C81)
          ..strokeWidth = 2.2,
      );
      canvas.drawLine(
        const Offset(6, -7),
        const Offset(6, -2),
        Paint()
          ..color = const Color(0xFF0F4C81)
          ..strokeWidth = 2.2,
      );

      // Kafa & enerjik saç/bıyık
      canvas.drawCircle(
        const Offset(0, -14),
        10.5,
        Paint()..color = const Color(0xFFEBC09A),
      );
      canvas.drawArc(
        const Rect.fromLTWH(-10.8, -25.5, 21.6, 12.5),
        pi,
        pi,
        true,
        Paint()..color = const Color(0xFF292524),
      );
      canvas.drawCircle(
        Offset(side * 2 - 2.5, -14),
        1.4,
        Paint()..color = const Color(0xFF1F2937),
      );
      canvas.drawCircle(
        Offset(side * 2 + 2.5, -14),
        1.4,
        Paint()..color = const Color(0xFF1F2937),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(side * 1.5, -10.5),
            width: 9,
            height: 2.2,
          ),
          const Radius.circular(1.2),
        ),
        Paint()..color = const Color(0xFF292524),
      );
      if (c.isCelebrating) {
        canvas.drawCircle(
          Offset(side * 1.5, -7.8),
          2.6,
          Paint()..color = const Color(0xFF991B1B),
        );
      }

      // Klasik Askılı Metal Çay Tepsisi (yürürken hafif sallanır!)
      final trayX = side * 19.0 + traySwing * 0.4;
      const trayY = 3.0;
      final metalPaint = Paint()
        ..color = const Color(0xFFE2E8F0)
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      canvas.drawLine(
        Offset(side * 13, -3),
        Offset(trayX, trayY - 12),
        metalPaint,
      );
      canvas.drawLine(
        Offset(trayX, trayY - 12),
        Offset(trayX - 9, trayY),
        metalPaint,
      );
      canvas.drawLine(
        Offset(trayX, trayY - 12),
        Offset(trayX + 9, trayY),
        metalPaint,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(trayX, trayY + 1),
          width: 22,
          height: 10,
        ),
        Paint()..color = const Color(0xFFCBD5E1),
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(trayX, trayY + 1),
          width: 22,
          height: 10,
        ),
        Paint()
          ..color = const Color(0xFF64748B)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );

      if (c.deliveringTeaToPlayer) {
        final glassPath = Path()
          ..moveTo(trayX - 4.2, trayY - 10)
          ..cubicTo(
            trayX - 2.8,
            trayY - 5,
            trayX - 2.8,
            trayY - 2,
            trayX - 4.5,
            trayY + 1,
          )
          ..lineTo(trayX + 4.5, trayY + 1)
          ..cubicTo(
            trayX + 2.8,
            trayY - 2,
            trayX + 2.8,
            trayY - 5,
            trayX + 4.2,
            trayY - 10,
          )
          ..close();
        canvas.drawPath(glassPath, Paint()..color = const Color(0xFFB91C1C));
        canvas.drawPath(
          glassPath,
          Paint()
            ..color = const Color(0xFFFDE68A)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2,
        );
        final sp = (vm.elapsedTime * 3.0) % 1.0;
        canvas.drawCircle(
          Offset(trayX, trayY - 12 - sp * 7),
          2.0,
          Paint()
            ..color = Colors.white.withValues(alpha: (1 - sp) * 0.75)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1,
        );
      } else {
        final shownGlasses = min(3, c.carriedEmptyGlasses);
        for (var i = 0; i < shownGlasses; i++) {
          final gx = trayX - 5.0 + i * 5.0;
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(gx, trayY - 3),
                width: 4.5,
                height: 7.5,
              ),
              const Radius.circular(1.5),
            ),
            Paint()..color = Colors.white.withValues(alpha: 0.75),
          );
        }
        if (c.isCelebrating) {
          _drawSimitIcon(canvas, Offset(trayX, trayY - 3), 7.5, 0.3);
        }
      }
    }

    // Üst rozet: çay getiriyorsa "+1 HAK", aksi halde "2x" veya "2x · 1/2"
    if (c.deliveringTeaToPlayer) {
      final badgeRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-27, -38, 54, 14),
        const Radius.circular(7),
      );
      canvas.drawRRect(badgeRect, Paint()..color = const Color(0xFF15803D));
      _drawText(
        canvas,
        '+1 HAK ☕',
        const Offset(0, -31),
        fontSize: 8.6,
        color: const Color(0xFFDCFCE7),
        bold: true,
      );
    } else if (c.canCatchSimit) {
      final hasOne = c.simitsCaughtTowardsTea > 0;
      final bw = hasOne ? 46.0 : 30.0;
      final badgeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(-bw / 2, -37, bw, 13),
        const Radius.circular(6),
      );
      canvas.drawRRect(badgeRect, Paint()..color = const Color(0xFF0284C7));
      _drawText(
        canvas,
        hasOne ? '2x 1/2' : '2x',
        const Offset(0, -30.5),
        fontSize: 8.5,
        color: const Color(0xFFFEF08A),
        bold: true,
      );
    }

    // Çaycı konuşma baloncuğu ("ÇAYLAAAR!!", "Sana çay geliyor!", "Afiyet olsun! +1 Hak")
    if (c.speech.isNotEmpty && c.speechTimer > 0) {
      final alpha = (c.speechTimer * 2.5).clamp(0.0, 1.0);
      final tp = TextPainter(
        text: TextSpan(
          text: c.speech,
          style: TextStyle(
            fontSize: 10.0,
            fontWeight: FontWeight.w800,
            color: const Color(0xFFFEF9C3).withValues(alpha: alpha),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final bw = max(92.0, tp.width + 16);
      const bh = 23.0;
      final bx = (-bw / 2).clamp(
        8.0 - c.position.dx,
        GameViewModel.worldWidth - bw - 8.0 - c.position.dx,
      );
      const by = -60.0;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(bx, by, bw, bh),
        const Radius.circular(9),
      );
      final bg = c.deliveringTeaToPlayer
          ? const Color(0xFF15803D)
          : const Color(0xFF0284C7);
      canvas.drawRRect(rrect, Paint()..color = bg.withValues(alpha: alpha));
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = const Color(0xFFFDE047).withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      tp.paint(
        canvas,
        Offset(bx + (bw - tp.width) / 2, by + (bh - tp.height) / 2),
      );
    }

    canvas.restore();
  }
}
