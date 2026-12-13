import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/asker_ugurlama_models.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/scenery_picture_cache.dart';
import '../../../core/simitci_2d_painter.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/asker_ugurlama_view_model.dart';

part 'asker_ugurlama_scenery_painter.dart';
part 'asker_ugurlama_targets_painter.dart';
part 'asker_ugurlama_obstacles_painter.dart';

final SceneryPictureCache _askerSceneryCache = SceneryPictureCache();

/// "Asker Uğurlaması" (10. ve Son Ana Bölüm) renkli, gerçekçi 2D Otogar sahne çizeri.
class AskerUgurlamaPainter extends CustomPainter {
  AskerUgurlamaPainter({required this.vm}) : super(repaint: vm);

  final AskerUgurlamaViewModel vm;

  ui.Picture _getOrBuildStaticScenery() {
    final key = vm.level.nightFactor.toStringAsFixed(2);
    return _askerSceneryCache.getOrBuild(key, (recCanvas) {
      _drawOtogarSkyAndCanopy(recCanvas);
      _drawBusRoadAndPlatforms(recCanvas);
      _drawPlatformBenchesAndProps(recCanvas);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // Konvoy geçerken hafif, sevimli kamera titreşimi!
    if (vm.isConvoyShaking) {
      final shakeX = sin(vm.elapsedTime * 34.0) * 2.2;
      final shakeY = cos(vm.elapsedTime * 29.0) * 1.6;
      canvas.translate(shakeX, shakeY);
    }

    // 1. Sabit otogar gökyüzü, peron çatısı, asfalt yol ve bekleme bankları
    canvas.drawPicture(_getOrBuildStaticScenery());

    // 2. Arka plandan geçen asker konvoyu (otobüsün arkasında!)
    if (vm.activeConvoy != null) {
      _drawPassingConvoy(canvas, vm.activeConvoy!);
    }

    // 3. Perona yanaşmış SABİT şehirlerarası yolcu otobüsü (tüm uğurlama yanında geçer!)
    _drawParkedIntercityBus(canvas, vm.bus);

    final flareDensity = vm.activeFlare?.density ?? 0.0;
    final showLockHighlight = flareDensity <= 0.42 && !vm.isTulleCovered;

    // 4. Kına tepsisi taşıyan yenge ön uyarı koridoru
    if (vm.activeYenge != null &&
        vm.activeYenge!.phase == HennaYengePhase.warning) {
      _drawYengeWarningLane(canvas, vm.activeYenge!);
    }

    // 5. Hedefler + Kına Tepsili Yenge (derinliğe göre sıralı)
    final lockedTarget = vm.lockedTarget;
    final sortedTargets = [...vm.targets]
      ..sort((a, b) => a.position.dy.compareTo(b.position.dy));

    final yenge = vm.activeYenge;
    final yengeCrossing =
        yenge != null && yenge.phase == HennaYengePhase.crossing;

    for (final t in sortedTargets) {
      if (yengeCrossing && t.position.dy >= yenge.laneY) continue;
      _drawTarget(
        canvas,
        t,
        isLocked: showLockHighlight && identical(t, lockedTarget),
      );
    }

    if (yengeCrossing) {
      _drawHennaTrayYenge(canvas, yenge);
    }

    for (final t in sortedTargets) {
      if (!yengeCrossing || t.position.dy < yenge.laneY) continue;
      _drawTarget(
        canvas,
        t,
        isLocked: showLockHighlight && identical(t, lockedTarget),
      );
    }

    // 6. Bonus Enişteden Harçlık (+1 Can)
    if (vm.activeHarclik != null) {
      _drawHarclikBonus(
        canvas,
        vm.activeHarclik!,
        isLocked: showLockHighlight && vm.isLockedOnHarclik,
      );
    }

    // 7. Nişan kılavuzu ve mevcut 2D simitçi çocuk
    _drawAimAndPlayer(canvas, lockedTarget, flareDensity: flareDensity);

    // 8. Havadaki simitler
    for (final simit in vm.simits) {
      _drawFlyingSimit(canvas, simit);
    }

    // 9. Meşale dumanı (yumuşak sıcak sis — sert beyaz flaş YOK!)
    if (vm.activeFlare != null) {
      _drawFlareSmokeObstacle(canvas, vm.activeFlare!);
    }

    // 10. Parçacıklar ve uçan yazılar
    for (final p in vm.particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      canvas.drawCircle(
        p.position,
        p.size,
        Paint()..color = p.color.withValues(alpha: alpha),
      );
    }
    for (final b in vm.banners) {
      final alpha = (b.life / b.maxLife).clamp(0.0, 1.0);
      _drawText(
        canvas,
        b.text,
        b.position,
        fontSize: 11.8 * b.scale,
        color: b.color.withValues(alpha: alpha),
        bold: true,
        outlineColor: Colors.black.withValues(alpha: alpha * 0.85),
      );
    }

    // 11. Ay-yıldızlı tül perde ekran örtüsü (aşağı kaydırarak kaldırılır!)
    if (vm.activeTulle != null) {
      _drawCrescentTulleOverlay(canvas, vm.activeTulle!);
    }

    // 12. Üst bildirim pankartı
    if (vm.topNotice != null) {
      _drawTopNotice(canvas, vm.topNotice!);
    }

    canvas.restore();
  }

  void _drawAimAndPlayer(
    Canvas canvas,
    AskerTargetInstance? lockedTarget, {
    required double flareDensity,
  }) {
    final playerPos = SharedThrowMechanics.playerPos;

    if (vm.isCharging && vm.phase == GamePhase.playing && !vm.isTulleCovered) {
      final isLocked = lockedTarget != null || vm.isLockedOnHarclik;
      final guideOpacity = (1.0 - flareDensity * 0.72).clamp(0.18, 1.0);
      AimGuidePainter.draw(
        canvas,
        playerPos: playerPos,
        landingPoint: vm.predictedLandingPoint,
        aimAngle: vm.effectiveAimAngle,
        chargeValue: vm.effectiveChargeValue,
        aimAssist: vm.aimAssist,
        isLocked: isLocked,
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: vm.isConvoyShaking,
        guideOpacity: guideOpacity,
      );
    }

    Simitci2DPainter.draw(
      canvas,
      position: playerPos,
      pose: vm.simitciPose,
      elapsedTime: vm.elapsedTime,
      chargeValue: vm.isCharging ? vm.effectiveChargeValue : 0.0,
      aimAngle: vm.effectiveAimAngle,
      traySimits: vm.traySimits,
      outfit: vm.cosmetics.outfit,
      tray: vm.cosmetics.tray,
    );

    // Tepsi simit stoğu göstergesi (6 simit noktası — diğer bölümlerle aynı!)
    final startX = playerPos.dx - 25;
    final y = playerPos.dy + 26;
    for (var i = 0; i < SharedThrowMechanics.maxTraySimits; i++) {
      final filled = i < vm.traySimits;
      canvas.drawCircle(
        Offset(startX + i * 10.0, y),
        3.6,
        Paint()
          ..color = filled
              ? const Color(0xFFF59E0B)
              : Colors.white.withValues(alpha: 0.25),
      );
    }
  }

  void _drawFlyingSimit(Canvas canvas, AskerFlyingSimit simit) {
    final g = simit.groundPosition;
    canvas.drawOval(
      Rect.fromCenter(center: g, width: 22, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.28),
    );
    final v = simit.visualPosition;
    canvas.save();
    canvas.translate(v.dx, v.dy);
    canvas.rotate(simit.rotation);
    canvas.scale(simit.scale, simit.scale);
    canvas.drawCircle(
      Offset.zero,
      10.5,
      Paint()
        ..color = const Color(0xFF9A3412)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.2,
    );
    canvas.drawCircle(
      Offset.zero,
      10.5,
      Paint()
        ..color = const Color(0xFFD97706)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4.4,
    );
    final seedPaint = Paint()..color = const Color(0xFFFEF3C7);
    for (var i = 0; i < 8; i++) {
      final a = i * pi / 4;
      canvas.drawCircle(Offset(cos(a) * 10.5, sin(a) * 10.5), 1.0, seedPaint);
    }
    canvas.restore();
  }

  void _drawFlatPatienceBar(
    Canvas canvas,
    Offset center,
    double ratio, {
    double width = 36.0,
    bool urgent = false,
  }) {
    final rect = Rect.fromCenter(center: center, width: width, height: 5.5);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      Paint()..color = const Color(0xCC1C1917),
    );
    final fillColor = ratio > 0.55
        ? const Color(0xFF22C55E)
        : (ratio > 0.30 ? const Color(0xFFF59E0B) : const Color(0xFFEF4444));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          rect.left + 1,
          rect.top + 1,
          max(0.0, (rect.width - 2) * ratio),
          rect.height - 2,
        ),
        const Radius.circular(2.5),
      ),
      Paint()..color = fillColor,
    );
    if (urgent) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(3)),
        Paint()
          ..color = const Color(0xFFFCA5A5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1,
      );
    }
  }

  void _drawSpeechBubble(
    Canvas canvas,
    Offset anchor,
    String text, {
    Color bgColor = const Color(0xFFFFFBEB),
    Color borderColor = const Color(0xFF991B1B),
    Color textColor = const Color(0xFF1C1917),
    double maxWidth = 152.0,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 9.6,
          fontWeight: FontWeight.w800,
          color: textColor,
          height: 1.15,
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);

    final w = tp.width + 14;
    final h = tp.height + 10;
    final cx = anchor.dx.clamp(
      w / 2 + 8,
      SharedThrowMechanics.worldWidth - w / 2 - 8,
    );
    final cy = (anchor.dy - h / 2 - 4).clamp(
      64.0,
      SharedThrowMechanics.worldHeight - 100,
    );
    final rect = Rect.fromCenter(center: Offset(cx, cy), width: w, height: h);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(9));

    canvas.drawRRect(
      rrect.shift(const Offset(0, 2)),
      Paint()..color = Colors.black.withValues(alpha: 0.24),
    );
    canvas.drawRRect(rrect, Paint()..color = bgColor);
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    tp.paint(canvas, Offset(rect.left + 7, rect.top + 5));
  }

  void _drawTopNotice(Canvas canvas, AskerTopNotice notice) {
    final alpha = (notice.remaining < 0.35 ? notice.remaining / 0.35 : 1.0)
        .clamp(0.0, 1.0);
    final text = notice.text;
    ObstacleAlertTheme theme;
    String subtitle;
    if (text.contains('meşale') || text.contains('Meşale')) {
      theme = ObstacleAlertTheme.askerFlare;
      subtitle = 'Duman birkaç saniyede kendiliğinden dağılır';
    } else if (text.contains('tül') || text.contains('Tül')) {
      theme = ObstacleAlertTheme.askerTulle;
      subtitle = 'Aşağı kaydırarak hemen kaldır!';
    } else if (text.contains('konvoy') || text.contains('Konvoy')) {
      theme = ObstacleAlertTheme.askerConvoy;
      subtitle = 'Nişangâh bir süre sallanacak!';
    } else if (text.contains('yenge') ||
        text.contains('Kına') ||
        text.contains('kına')) {
      theme = ObstacleAlertTheme.askerYenge;
      subtitle = 'Simit çarpma (-1 ♥) — geçmesini bekle!';
    } else if (text.contains('harçlı') || text.contains('Harçlı')) {
      theme = ObstacleAlertTheme.askerHarclik;
      subtitle = 'Uçan parayı simitle vur, +1 ♥ kap!';
    } else {
      theme = ObstacleAlertTheme.askerFlare;
      subtitle = 'Asker Uğurlaması';
    }

    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 114),
      title: text,
      subtitle: subtitle,
      theme: theme,
      elapsedTime: vm.elapsedTime,
      width: 304,
      height: 54,
      titleFontSize: 14.4,
      subtitleFontSize: 10.0,
      alpha: alpha,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    required double fontSize,
    required Color color,
    bool bold = false,
    Color? outlineColor,
  }) {
    if (outlineColor != null) {
      final sp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6
              ..color = outlineColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      sp.paint(
        canvas,
        Offset(center.dx - sp.width / 2, center.dy - sp.height / 2),
      );
    }
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w900 : FontWeight.w600,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  /// Beyaz ay-yıldız çizim yardımcısı (asker sırt tülü ve ekran tülü için).
  void _drawCrescentAndStar(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: center, radius: radius)),
      Path()..addOval(
        Rect.fromCircle(
          center: center.translate(radius * 0.32, 0),
          radius: radius * 0.80,
        ),
      ),
    );
    canvas.drawPath(crescent, Paint()..color = color);

    final starCenter = center.translate(radius * 0.96, 0);
    final starPath = Path();
    for (var i = 0; i < 10; i++) {
      final ang = -pi / 2 + i * pi / 5;
      final r = i.isEven ? radius * 0.42 : radius * 0.18;
      final pt = starCenter + Offset(cos(ang) * r, sin(ang) * r);
      if (i == 0) {
        starPath.moveTo(pt.dx, pt.dy);
      } else {
        starPath.lineTo(pt.dx, pt.dy);
      }
    }
    starPath.close();
    canvas.drawPath(starPath, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant AskerUgurlamaPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
