import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/altin_gunu_models.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/scenery_picture_cache.dart';
import '../../../core/simitci_2d_painter.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/altin_gunu_view_model.dart';

part 'altin_gunu_scenery_painter.dart';
part 'altin_gunu_targets_painter.dart';
part 'altin_gunu_obstacles_painter.dart';

final SceneryPictureCache _altinSceneryCache = SceneryPictureCache();

/// "Altın Günü" (8. Ana Bölüm) renkli, öğleden sonra güneşli, 2D CustomPainter sahne çizeri.
/// Sabit salon, vitrin, koltuklar ve yemek masasını `ui.Picture` ile önbellekler.
class AltinGunuPainter extends CustomPainter {
  AltinGunuPainter({required this.vm}) : super(repaint: vm);

  final AltinGunuViewModel vm;

  ui.Picture _getOrBuildStaticScenery() {
    final key =
        '${vm.level.teyzeSeatCount}_${vm.level.hasMotherInLaw}_${vm.level.hasYoungWoman}';
    return _altinSceneryCache.getOrBuild(key, (recCanvas) {
      _drawLivingRoomBackdrop(recCanvas);
      _drawVitrinAndWallDecor(recCanvas);
      _drawWindowAndSunbeams(recCanvas);
      _drawSamovarAndSideboard(recCanvas);
      _drawSofasAndLaceCoffeeTables(recCanvas);
      _drawDiningTableWithFeast(recCanvas);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // 1. Sabit büyük salon, pencere güneşi, vitrin, koltuklar ve yemek masası
    canvas.drawPicture(_getOrBuildStaticScenery());

    // 2. Canlı semaver hafif buharı & pencere tül salınımı
    _drawAmbientSamovarWisp(canvas);

    final steamDensity = vm.activeSteam?.density ?? 0.0;
    final showLockHighlight = steamDensity <= 0.42;

    // 3. Çay dağıtan gelin ön uyarı koridoru
    if (vm.activeTeaBride != null &&
        vm.activeTeaBride!.phase == TeaBridePhase.warning) {
      _drawTeaBrideWarningLane(canvas, vm.activeTeaBride!);
    }

    // 4. Sabit ve hareketli hedefler + Seviye 9–10 çocukları (derinliğe göre sıralı)
    final lockedTarget = vm.lockedTarget;
    final sortedTargets = [...vm.targets]
      ..sort((a, b) => a.position.dy.compareTo(b.position.dy));

    // Gelin geçerken hedeflerin önünden geçebilir (görüşü kısmen kapatabilir)
    final bride = vm.activeTeaBride;
    final brideCrossing =
        bride != null && bride.phase == TeaBridePhase.crossing;

    for (final t in sortedTargets) {
      if (brideCrossing && t.position.dy >= bride.laneY) continue;
      _drawTarget(
        canvas,
        t,
        isLocked: showLockHighlight && identical(t, lockedTarget),
      );
    }

    if (brideCrossing) {
      _drawTeaServingBride(canvas, bride);
    }

    for (final t in sortedTargets) {
      if (!brideCrossing || t.position.dy < bride.laneY) continue;
      _drawTarget(
        canvas,
        t,
        isLocked: showLockHighlight && identical(t, lockedTarget),
      );
    }

    // Seviye 9–10 simit kapıp kaçan çocuklar
    for (final kid in vm.kids) {
      _drawSnatcherKid(canvas, kid);
    }

    // 5. Bonus havada süzülen çeyrek altın (+1 Can)
    if (vm.activeQuarterGold != null) {
      _drawQuarterGoldBonus(
        canvas,
        vm.activeQuarterGold!,
        isLocked: showLockHighlight && vm.isLockedOnQuarterGold,
      );
    }

    // 6. Nişan kılavuzu ve mevcut 2D simitçi çocuk
    _drawAimAndPlayer(canvas, lockedTarget, steamDensity: steamDensity);

    // 7. Havadaki simitler
    for (final simit in vm.simits) {
      _drawFlyingSimit(canvas, simit);
    }

    // 8. Taşan çaydanlık buharı (yumuşak, solgun, yarı saydam — flaşsız!)
    if (vm.activeSteam != null) {
      _drawTeapotSteamCloud(canvas, vm.activeSteam!);
    }

    // 9. Anne terliği engeli (çizgi film tonunda sevimli terlik + yıldız sarsıntısı)
    if (vm.activeSlipper != null) {
      _drawMotherSlipperObstacle(canvas, vm.activeSlipper!);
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

    // 11. Tül perde engeli (en üstte — aşağı kaydırarak kaldırılır!)
    if (vm.activeTulle != null) {
      _drawTulleCurtainObstacle(canvas, vm.activeTulle!);
    }

    _drawTopNotice(canvas);
    canvas.restore();
  }

  void _drawSpeechBubble(Canvas canvas, Offset pos, String text, double timer) {
    final alpha = (timer * 2.0).clamp(0.0, 1.0);
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: 8.6,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF1C1917).withValues(alpha: alpha),
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 152);

    final bw = max(92.0, tp.width + 14.0);
    final bh = max(20.0, tp.height + 8.0);
    final cx = pos.dx.clamp(
      bw / 2 + 6,
      SharedThrowMechanics.worldWidth - bw / 2 - 6,
    );
    final cy = pos.dy.clamp(
      64.0 + bh / 2,
      SharedThrowMechanics.worldHeight - 100.0,
    );
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: bw, height: bh),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFFFFFBEB).withValues(alpha: 0.96 * alpha),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFFBE185D).withValues(alpha: 0.72 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  /// Düz yatay sabır çubuğu (Köy Düğünü ve Bayram Sabahı ile uyumlu).
  void _drawPatienceBar(
    Canvas canvas,
    Offset center,
    double ratio, {
    required bool isUrgent,
  }) {
    const barW = 34.0;
    const barH = 5.0;
    final left = center.dx - barW / 2;
    final top = center.dy;
    final bg = RRect.fromRectAndRadius(
      Rect.fromLTWH(left, top, barW, barH),
      const Radius.circular(3),
    );
    canvas.drawRRect(bg, Paint()..color = const Color(0xCC1E293B));
    final fillW = (barW - 2.0) * ratio.clamp(0.0, 1.0);
    if (fillW > 0.5) {
      final fillColor = isUrgent
          ? const Color(0xFFEF4444)
          : (ratio < 0.60 ? const Color(0xFFF59E0B) : const Color(0xFF22C55E));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left + 1.0, top + 1.0, fillW, barH - 2.0),
          const Radius.circular(2),
        ),
        Paint()..color = fillColor,
      );
    }
  }

  void _drawTopNotice(Canvas canvas) {
    final n = vm.topNotice;
    if (n == null || n.remaining <= 0) return;

    if (n.text.contains('çeyrek altın') || n.text.contains('Altın kurtuldu')) {
      final alpha = (n.remaining * 2.2).clamp(0.0, 1.0);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 108),
        title: n.text.contains('kurtuldu')
            ? 'ALTIN KURTULDU!'
            : 'ÇEYREK ALTINI HAVADA KAP!',
        subtitle: n.text,
        theme: ObstacleAlertTheme.altinQuarterGold,
        elapsedTime: vm.elapsedTime,
        width: 312,
        height: 52,
        titleFontSize: 14.5,
        subtitleFontSize: 9.8,
        alpha: alpha,
      );
      return;
    }

    if (vm.activeSlipper != null ||
        vm.activeTulle != null ||
        vm.activeSteam != null ||
        vm.activeTeaBride != null) {
      return;
    }

    final alpha = (n.remaining * 2.2).clamp(0.0, 1.0);
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(18, 74, 354, 32),
      const Radius.circular(11),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFF1F130C).withValues(alpha: 0.88 * alpha),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = n.accentColor.withValues(alpha: 0.9 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    _drawText(
      canvas,
      n.text,
      const Offset(195, 90),
      fontSize: 10.6,
      color: n.accentColor.withValues(alpha: alpha),
      bold: true,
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
    double maxWidth = 340,
  }) {
    if (outlineColor != null) {
      final strokeTp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.8
              ..color = outlineColor,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxWidth);
      strokeTp.paint(
        canvas,
        Offset(center.dx - strokeTp.width / 2, center.dy - strokeTp.height / 2),
      );
    }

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
    )..layout(maxWidth: maxWidth);
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant AltinGunuPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
