import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/bayram_models.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/simitci_2d_painter.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/bayram_view_model.dart';

part 'bayram_scenery_painter.dart';
part 'bayram_targets_painter.dart';
part 'bayram_obstacles_painter.dart';

ui.Picture? _cachedBayramStaticPicture;

/// "Bayram Sabahı" güneşli, sıcak mahalle sokağı 2D CustomPainter sahne çizeri.
/// Sabit sokak arka planı `ui.Picture` ile önbelleklenir.
class BayramPainter extends CustomPainter {
  BayramPainter({required this.vm}) : super(repaint: vm);

  final BayramViewModel vm;

  ui.Picture _getOrBuildStaticScenery() {
    if (_cachedBayramStaticPicture != null) {
      return _cachedBayramStaticPicture!;
    }
    final recorder = ui.PictureRecorder();
    final recCanvas = Canvas(recorder);
    _drawStaticBayramStreet(recCanvas);
    _drawMosqueAndCourtyard(recCanvas);
    _drawSideApartmentsAndBalconies(recCanvas);
    _drawOverheadBayramPennants(recCanvas);
    _cachedBayramStaticPicture = recorder.endRecording();
    return _cachedBayramStaticPicture!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // 1. Sabit güneşli bayram sabahı gökyüzü, cami, apartmanlar, balkonlar, bakkal & sokak
    canvas.drawPicture(_getOrBuildStaticScenery());

    // 2. Uçan sabah güvercinleri
    _drawMorningBirds(canvas);

    final smokeDensity = vm.activeTorpilSmoke?.density ?? 0.0;
    final showLockHighlight = smokeDensity <= 0.35;

    // 3. Balkondaki teyzeler (her zaman görünür; sepet bekliyorsa ipten sepet sarkar!)
    _drawBalconyAunties(canvas);

    // 4. Bonus Baklava Tepsisi (+1 Can)
    if (vm.activeBaklava != null) {
      _drawBaklavaTray(
        canvas,
        vm.activeBaklava!,
        isLocked: showLockHighlight && vm.isLockedOnBaklava,
      );
    }

    // 5. Tüm sokak hedefleri (sabit kaldırım, balkon sepetleri, camiye yetişen adam, cemaat, İmam)
    final lockedTarget = vm.lockedTarget;
    _drawAllStreetTargets(
      canvas,
      lockedTarget,
      showLockHighlight: showLockHighlight,
    );

    // 6. Acemi Kasap (eli sargılı ortadan geçiyor)
    if (vm.activeAmateurButcher != null) {
      _drawAmateurButcher(canvas, vm.activeAmateurButcher!);
    }

    // 7. Nişan kılavuzu (torpil sisinde soluklaşır ve kilit halkası gizlenir!) ve 2D simitçi çocuk
    _drawAimAndPlayer(canvas, lockedTarget, smokeDensity: smokeDensity);

    // 8. Kaçan kurbanlık koyun & baş dönmesi yıldızları
    if (vm.activeEscapedSheep != null) {
      _drawEscapedSheep(canvas, vm.activeEscapedSheep!);
    }

    // 9. Havadaki simitler
    for (final simit in vm.simits) {
      _drawFlyingSimit(canvas, simit);
    }

    // 10. Torpil patlatan çocuklar ve barut dumanı / sis bulutu!
    if (vm.activeTorpilSmoke != null) {
      _drawTorpilSmoke(canvas, vm.activeTorpilSmoke!);
    }

    // 11. Parçacıklar ve yüzen skor/uyarı yazıları
    for (final p in vm.particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      canvas.drawCircle(
        p.position,
        p.size,
        Paint()..color = p.color.withValues(alpha: alpha),
      );
    }
    for (final b in vm.banners) {
      final alpha = (b.life / 1.05).clamp(0.0, 1.0);
      _drawText(
        canvas,
        b.text,
        b.position,
        fontSize: 13.5 * b.scale,
        color: b.color.withValues(alpha: alpha),
        bold: true,
        outlineColor: Colors.black.withValues(alpha: alpha * 0.85),
      );
    }

    // 12. Renkli dikkat çekici engel / baklava uyarı şeritleri
    _drawActiveBayramBanners(canvas);

    canvas.restore();
  }

  void _drawDashedLine(Canvas canvas, Offset a, Offset b, Paint paint) {
    final diff = b - a;
    final len = diff.distance;
    if (len < 2) return;
    final dir = diff / len;
    const dash = 7.0;
    const gap = 5.0;
    var cur = 0.0;
    while (cur < len) {
      final end = min(len, cur + dash);
      canvas.drawLine(a + dir * cur, a + dir * end, paint);
      cur += dash + gap;
    }
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center, {
    double fontSize = 12,
    Color color = Colors.white,
    bool bold = false,
    Color? outlineColor,
    double maxWidth = 340,
  }) {
    final style = TextStyle(
      fontSize: fontSize,
      fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
      fontFamily: ObstacleAlertBannerPainter.fontFamilyOverride,
      color: color,
    );
    if (outlineColor != null) {
      final strokePainter = TextPainter(
        text: TextSpan(
          text: text,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.0
              ..color = outlineColor,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: maxWidth);
      strokePainter.paint(
        canvas,
        Offset(
          center.dx - strokePainter.width / 2,
          center.dy - strokePainter.height / 2,
        ),
      );
    }
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: maxWidth);
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant BayramPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
