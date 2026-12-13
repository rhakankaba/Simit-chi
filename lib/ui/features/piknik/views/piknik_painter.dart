import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/piknik_models.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/scenery_picture_cache.dart';
import '../../../core/simitci_2d_painter.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/piknik_view_model.dart';

part 'piknik_scenery_painter.dart';
part 'piknik_targets_painter.dart';
part 'piknik_obstacles_painter.dart';

final SceneryPictureCache _piknikSceneryCache = SceneryPictureCache();

/// "Göl Kenarı Pikniği" renkli, gün ışıklı, 2D CustomPainter sahne çizeri.
/// Gravür kullanmaz; sabit arka planı `ui.Picture` ile önbellekler.
class PiknikPainter extends CustomPainter {
  PiknikPainter({required this.vm}) : super(repaint: vm);

  final PiknikViewModel vm;

  ui.Picture _getOrBuildStaticScenery() {
    final hasSemaver = vm.level.hasSemaverciAndWatermelon;
    final hasHammock = vm.level.hasHammockUncle;
    final key = '${hasSemaver}_$hasHammock';
    return _piknikSceneryCache.getOrBuild(key, (recCanvas) {
      _drawStaticBackdropAndTrees(recCanvas);
      _drawUnbrandedOpenTrunkKombi(recCanvas);
      if (hasHammock) {
        _drawHammockPosts(recCanvas);
      }
      _drawPicnicBlanketAndFood(recCanvas);
      _drawMangalBase(recCanvas);
      if (hasSemaver) {
        _drawSemaverProp(recCanvas);
      }
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // 1. Sabit gökyüzü, göl kıyısı, ağaçlar, markasız açık bagajlı kombi araç,
    //    sol örtü/sofra ve sağ mangal/semaver (ui.Picture önbellekli)
    canvas.drawPicture(_getOrBuildStaticScenery());

    // 2. Canlı göl dalgaları, hafif mangal dumanı ve (seviye 5+) semaverci genç çocuk
    _drawLakeRipples(canvas);
    _drawAmbientMangalWisp(canvas);
    if (vm.level.hasSemaverciAndWatermelon) {
      _drawSemaverciBoy(canvas);
    }

    final smokeDensity = vm.activeSmoke?.density ?? 0.0;
    final showLockHighlight = smokeDensity <= 0.35;

    // 3. Gölde süzülen +1 can karpuzu
    if (vm.activeWatermelon != null) {
      _drawLakeWatermelon(
        canvas,
        vm.activeWatermelon!,
        isLocked: showLockHighlight && vm.isLockedOnWatermelon,
      );
    }

    // 4. Sabit ve hareketli piknik hedefleri (derinliğe göre sıralı)
    final lockedTarget = vm.lockedTarget;
    final sorted = [...vm.targets]
      ..sort((a, b) => a.position.dy.compareTo(b.position.dy));

    // Hamak ipi & bezi (dayı hamakta görünürken veya hamak açıkken)
    if (vm.level.hasHammockUncle) {
      final hammockTarget = vm.targets
          .where((t) => t.kind == PiknikTargetKind.hammockUncle)
          .firstOrNull;
      _drawHammockSling(canvas, hammockTarget);
    }

    for (final t in sorted) {
      _drawTarget(
        canvas,
        t,
        isLocked: showLockHighlight && identical(t, lockedTarget),
      );
    }

    // 5. Nişan kılavuzu (yoğun dumanda soluklaşır ve kilit halkası gizlenir!) ve mevcut 2D simitçi çocuk
    _drawAimAndPlayer(canvas, lockedTarget, smokeDensity: smokeDensity);

    // 7. Havadaki simitler
    for (final simit in vm.simits) {
      _drawFlyingSimit(canvas, simit);
    }

    // 8. Mangal devrilme duman bulutu (hedeflerin ve nişanın üstünde yarı saydam gri sis)
    if (vm.activeSmoke != null) {
      _drawMangalSmokeCloud(canvas, vm.activeSmoke!);
    }

    // 9. Kafaya gelen top engeli & yıldız sarsıntısı
    if (vm.activeBallBonk != null) {
      _drawBallBonkObstacle(canvas, vm.activeBallBonk!);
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
        fontSize: 12.0 * b.scale,
        color: b.color.withValues(alpha: alpha),
        bold: true,
        outlineColor: Colors.black.withValues(alpha: alpha * 0.85),
      );
    }

    // 11. Gökten alçalan uçurtma engeli (hamamdaki peştemal gibi en üstte!)
    if (vm.activeKite != null) {
      _drawKiteObstacle(canvas, vm.activeKite!);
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
    )..layout(maxWidth: 146);

    final bw = max(94.0, tp.width + 14.0);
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
      Paint()..color = const Color(0xFFFFFBEB).withValues(alpha: 0.95 * alpha),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFF15803D).withValues(alpha: 0.72 * alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  void _drawTopNotice(Canvas canvas) {
    final n = vm.topNotice;
    if (n == null || n.remaining <= 0) return;

    // Göle kaçan karpuz uyarısı özel canlı karpuz yeşili-mercan pankartıyla gösterilir!
    if (n.text.contains('Karpuz') || n.text.contains('karpuz')) {
      final alpha = (n.remaining * 2.2).clamp(0.0, 1.0);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 110),
        title: 'KARPUZ GÖLE KAÇTI, KURTAR!',
        subtitle: 'Gölde süzülen karpuza simit at → +1 ♥',
        theme: ObstacleAlertTheme.lakeWatermelon,
        elapsedTime: vm.elapsedTime,
        width: 306,
        height: 52,
        titleFontSize: 14.5,
        subtitleFontSize: 10.2,
        alpha: alpha,
      );
      return;
    }

    // Aktif engeller kendi büyük renkli pankartlarını zaten çizdiği için üst üste tekrar etme
    if (vm.activeSmoke != null ||
        vm.activeBallBonk != null ||
        vm.activeKite != null) {
      return;
    }

    final alpha = (n.remaining * 2.2).clamp(0.0, 1.0);
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 72, 350, 32),
      const Radius.circular(11),
    );
    canvas.drawRRect(
      rect,
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.88 * alpha),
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
      const Offset(195, 88),
      fontSize: 11.2,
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
    double maxWidth = 330,
  }) {
    final weight = bold ? FontWeight.w800 : FontWeight.w600;
    if (outlineColor != null) {
      final outline = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: weight,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2.6
              ..color = outlineColor,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: maxWidth);
      outline.paint(
        canvas,
        Offset(center.dx - outline.width / 2, center.dy - outline.height / 2),
      );
    }
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, fontWeight: weight, color: color),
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
  bool shouldRepaint(covariant PiknikPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
