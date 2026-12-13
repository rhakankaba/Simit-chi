import 'dart:math';

import 'package:flutter/material.dart';

/// Tüm 10 ana bölümde ortak kullanılan parabolik noktalı nişan yayı, hedef
/// halkası ve kompakt güç doldurma çubuğu çizeri (son bölümlerdeki temiz stil).
class AimGuidePainter {
  AimGuidePainter._();

  static void draw(
    Canvas canvas, {
    required Offset playerPos,
    required Offset landingPoint,
    required double aimAngle,
    required double chargeValue,
    required bool aimAssist,
    required bool isLocked,
    bool isThrowCancelled = false,
    bool isWobbling = false,
    double guideOpacity = 1.0,
    Offset? rawAimPoint,
    double powerBarOffsetY = 40.0,
  }) {
    if (isThrowCancelled) {
      final cancelRect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(playerPos.dx, playerPos.dy - 46),
          width: 124,
          height: 24,
        ),
        const Radius.circular(12),
      );
      canvas.drawRRect(cancelRect, Paint()..color = const Color(0xFF991B1B));
      canvas.drawRRect(
        cancelRect,
        Paint()
          ..color = const Color(0xFFFCA5A5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      final tp = TextPainter(
        text: const TextSpan(
          text: 'ATIŞ İPTAL (BIRAK)',
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            color: Color(0xFFFEE2E2),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(playerPos.dx - tp.width / 2, playerPos.dy - 46 - tp.height / 2),
      );
      return;
    }

    final safeOpacity = guideOpacity.clamp(0.12, 1.0);
    final dotColor = isLocked
        ? const Color(0xFF4ADE80)
        : (isWobbling ? const Color(0xFFFDE047) : const Color(0xFFFEF3C7));

    if (aimAssist) {
      // Rüzgar/esinti kayması varsa (ör. Semt Pazarı) saf nişan -> kaymış iniş oku
      if (rawAimPoint != null &&
          (landingPoint.dx - rawAimPoint.dx).abs() > 2.0) {
        canvas.drawCircle(
          rawAimPoint,
          7.0,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.42 * safeOpacity)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4,
        );
        canvas.drawLine(
          rawAimPoint,
          landingPoint,
          Paint()
            ..color = const Color(0xFF38BDF8)
                .withValues(alpha: 0.80 * safeOpacity)
            ..strokeWidth = 2.0,
        );
      }

      const steps = 11;
      for (var i = 1; i <= steps; i++) {
        final t = i / steps;
        final x = playerPos.dx + (landingPoint.dx - playerPos.dx) * t;
        final y =
            playerPos.dy - 14 + (landingPoint.dy - (playerPos.dy - 14)) * t;
        final arc = 4 * 56 * t * (1 - t);
        canvas.drawCircle(
          Offset(x, y - arc * 0.45),
          i == steps ? 4.8 : 2.6,
          Paint()..color = dotColor.withValues(alpha: 0.86 * safeOpacity),
        );
      }

      canvas.drawCircle(
        landingPoint,
        isLocked ? 17.5 : 14.0,
        Paint()
          ..color = dotColor.withValues(alpha: 0.75 * safeOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isLocked ? 2.8 : 1.9,
      );
    } else {
      // Nişan yardımı kapalıyken yalnızca kısa yön noktaları gösterilir
      const stubSteps = 5;
      for (var i = 1; i <= stubSteps; i++) {
        final dist = 16.0 * i;
        final pt = Offset(
          playerPos.dx + cos(aimAngle) * dist,
          playerPos.dy - 14 + sin(aimAngle) * dist,
        );
        canvas.drawCircle(
          pt,
          2.4,
          Paint()..color = dotColor.withValues(alpha: 0.65 * safeOpacity),
        );
      }
    }

    // Kompakt güç doldurma çubuğu (tüm bölümlerde aynı temiz tasarım!)
    final barRect = Rect.fromLTWH(
      playerPos.dx - 44,
      playerPos.dy + powerBarOffsetY,
      88,
      9,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(barRect, const Radius.circular(5)),
      Paint()..color = const Color(0xCC1C1917),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          barRect.left + 1.5,
          barRect.top + 1.5,
          (barRect.width - 3) * chargeValue.clamp(0.0, 1.0),
          barRect.height - 3,
        ),
        const Radius.circular(4),
      ),
      Paint()
        ..color = isLocked ? const Color(0xFF22C55E) : const Color(0xFFF59E0B),
    );
  }
}
