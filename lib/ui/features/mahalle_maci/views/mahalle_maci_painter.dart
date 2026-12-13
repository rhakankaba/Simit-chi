import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/mahalle_maci_models.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/scenery_picture_cache.dart';
import '../../../core/simitci_2d_painter.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/mahalle_maci_view_model.dart';

part 'mahalle_maci_scenery_painter.dart';
part 'mahalle_maci_targets_painter.dart';
part 'mahalle_maci_obstacles_painter.dart';

final SceneryPictureCache _mahalleSceneryCache = SceneryPictureCache();

/// "Mahalle Maçı" (9. Ana Bölüm) renkli, gerçekçi 2D CustomPainter sahne çizeri.
/// Sabit arsa, apartman arka cepheleri, bakkal, tel örgü, taş kaleler ve akşamüstü
/// ışığını `ui.Picture` ile önbellekler.
class MahalleMaciPainter extends CustomPainter {
  MahalleMaciPainter({required this.vm}) : super(repaint: vm);

  final MahalleMaciViewModel vm;

  ui.Picture _getOrBuildStaticScenery() {
    final key =
        '${vm.level.sunsetFactor.toStringAsFixed(2)}_${vm.level.streetLampsOn}_${vm.level.hasBakkalAmca}_${vm.level.hasBalconyAuntie}';
    return _mahalleSceneryCache.getOrBuild(key, (recCanvas) {
      _drawSkyAndApartments(recCanvas);
      _drawBakkalWireFenceAndCar(recCanvas);
      _drawDirtPitchAndProps(recCanvas);
      _drawStoneGoalsAndChalkLines(recCanvas);
      _drawStreetLampsStatic(recCanvas);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // 1. Sabit arsa, arka cepheler, bakkal, eski araç, taş kaleler, sokak lambaları
    canvas.drawPicture(_getOrBuildStaticScenery());

    // 2. Akşam sokak lambası sıcak ışık hüzmeleri (Seviye 8–10)
    if (vm.level.streetLampsOn) {
      _drawStreetLampGlows(canvas);
    }

    final dustDensity = vm.activeDust?.density ?? 0.0;
    final showLockHighlight = dustDensity <= 0.42;

    // 3. Sahadaki hareketli futbol topu
    _drawMatchSoccerBall(canvas, vm.matchBall);

    // 4. Mahalle Abisi ön uyarı koridoru
    if (vm.activeAbi != null &&
        vm.activeAbi!.phase == MahalleAbisiPhase.warning) {
      _drawAbiWarningLane(canvas, vm.activeAbi!);
    }

    // 5. Hedefler + Mahalle Abisi (derinliğe göre sıralı)
    final lockedTarget = vm.lockedTarget;
    final sortedTargets = [...vm.targets]
      ..sort((a, b) => a.position.dy.compareTo(b.position.dy));

    final abi = vm.activeAbi;
    final abiCrossing = abi != null && abi.phase == MahalleAbisiPhase.crossing;

    for (final t in sortedTargets) {
      if (abiCrossing && t.position.dy >= abi.laneY) continue;
      _drawTarget(
        canvas,
        t,
        isLocked: showLockHighlight && identical(t, lockedTarget),
      );
    }

    if (abiCrossing) {
      _drawMahalleAbisi(canvas, abi);
    }

    for (final t in sortedTargets) {
      if (!abiCrossing || t.position.dy < abi.laneY) continue;
      _drawTarget(
        canvas,
        t,
        isLocked: showLockHighlight && identical(t, lockedTarget),
      );
    }

    // "Annesi yemeğe çağırdı!" evine koşan çocuk animasyonu
    if (vm.activeMomCall != null) {
      _drawMomDinnerCallVisual(canvas, vm.activeMomCall!);
    }

    // 6. Bonus Salçalı Ekmek (+1 Can)
    if (vm.activeSalcaliEkmek != null) {
      _drawSalcaliEkmekBonus(
        canvas,
        vm.activeSalcaliEkmek!,
        isLocked: showLockHighlight && vm.isLockedOnSalcaliEkmek,
      );
    }

    // 7. Nişan kılavuzu ve mevcut 2D simitçi çocuk
    _drawAimAndPlayer(canvas, lockedTarget, dustDensity: dustDensity);

    // 8. Havadaki simitler
    for (final simit in vm.simits) {
      _drawFlyingSimit(canvas, simit);
    }

    // 9. Yumuşak solgun toz bulutu (sert beyaz flaş YOK!)
    if (vm.activeDust != null) {
      _drawDustCloudObstacle(canvas, vm.activeDust!);
    }

    // 10. Top sana çarptı engeli (çizgi film tonunda sevimli top + baş dönmesi yıldızları)
    if (vm.activeBallHit != null) {
      _drawBallHitObstacle(canvas, vm.activeBallHit!);
    }

    // 11. Parçacıklar ve uçan yazılar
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

    // 12. Üst bildirim şeridi (engel/bonus uyarıları)
    if (vm.topNotice != null) {
      _drawTopNotice(canvas, vm.topNotice!);
    }

    canvas.restore();
  }

  void _drawAimAndPlayer(
    Canvas canvas,
    MahalleTargetInstance? lockedTarget, {
    required double dustDensity,
  }) {
    final playerPos = SharedThrowMechanics.playerPos;

    if (vm.isCharging && vm.phase == GamePhase.playing) {
      final isLocked = lockedTarget != null || vm.isLockedOnSalcaliEkmek;
      final guideOpacity = (1.0 - dustDensity * 0.72).clamp(0.18, 1.0);
      AimGuidePainter.draw(
        canvas,
        playerPos: playerPos,
        landingPoint: vm.predictedLandingPoint,
        aimAngle: vm.effectiveAimAngle,
        chargeValue: vm.effectiveChargeValue,
        aimAssist: vm.aimAssist,
        isLocked: isLocked,
        isThrowCancelled: vm.isThrowCancelled,
        isWobbling: vm.isBallDazed,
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

  void _drawFlyingSimit(Canvas canvas, MahalleFlyingSimit simit) {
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
    Color borderColor = const Color(0xFF92400E),
    Color textColor = const Color(0xFF1C1917),
    double maxWidth = 148.0,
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

  void _drawTopNotice(Canvas canvas, MahalleTopNotice notice) {
    final alpha = (notice.remaining < 0.35 ? notice.remaining / 0.35 : 1.0)
        .clamp(0.0, 1.0);
    final text = notice.text;
    ObstacleAlertTheme theme;
    String subtitle;
    if (text.contains('toz') || text.contains('Toz')) {
      theme = ObstacleAlertTheme.mahalleDust;
      subtitle = 'Birkaç saniyede kendiliğinden dağılır';
    } else if (text.contains('Top') || text.contains('top')) {
      theme = ObstacleAlertTheme.mahalleBallBonk;
      subtitle = 'Nişangâh bir süre sallanacak!';
    } else if (text.contains('abi') || text.contains('Abi')) {
      theme = ObstacleAlertTheme.mahalleAbi;
      subtitle = 'Simit çarpma (-1 ♥) — geçmesini bekle!';
    } else if (text.contains('Annesi') || text.contains('anne')) {
      theme = ObstacleAlertTheme.mahalleMomCall;
      subtitle = 'Ceza yok! Sıradaki hedefe odaklan';
    } else if (text.contains('Salçalı')) {
      theme = ObstacleAlertTheme.mahalleSalcaliEkmek;
      subtitle = 'Simitle vur, +1 ♥ ekstra can kap!';
    } else {
      theme = ObstacleAlertTheme.mahalleDust;
      subtitle = 'Mahalle Maçı';
    }

    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 114),
      title: text,
      subtitle: subtitle,
      theme: theme,
      elapsedTime: vm.elapsedTime,
      width: 292,
      height: 54,
      titleFontSize: 15.2,
      subtitleFontSize: 10.2,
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

  @override
  bool shouldRepaint(covariant MahalleMaciPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
