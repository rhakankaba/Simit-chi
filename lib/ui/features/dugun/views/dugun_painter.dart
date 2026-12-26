import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/dugun_models.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/scenery_picture_cache.dart';
import '../../../core/simitci_2d_painter.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/dugun_view_model.dart';

part 'dugun_scenery_painter.dart';
part 'dugun_targets_painter.dart';
part 'dugun_obstacles_painter.dart';

final SceneryPictureCache _dugunSceneryCache = SceneryPictureCache();

/// "Köy Düğünü" renkli, sıcak akşam ışıklı 2D CustomPainter sahne çizeri.
/// Sabit avlu arka planı `ui.Picture` ile önbelleklenir.
class DugunPainter extends CustomPainter {
  DugunPainter({required this.vm}) : super(repaint: vm);

  final DugunViewModel vm;

  ui.Picture _getOrBuildStaticScenery() {
    final chairs = vm.level.chairGuestCount;
    return _dugunSceneryCache.getOrBuild('$chairs', (recCanvas) {
      _drawStaticCourtyardBackdrop(recCanvas);
      _drawCoupleTableAndArch(recCanvas);
      _drawOrchestraCornerProps(recCanvas);
      _drawCauldronProps(recCanvas);
      _drawWeddingChairs(recCanvas, chairs);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // 1. Sabit köy düğünü avlusu, taş pist, gelin-damat masası, kemer, kazan & sandalyeler
    canvas.drawPicture(_getOrBuildStaticScenery());

    // 2. Canlı ışık dizileri (parlayan sarı ampuller), kazan buharı & müzik notaları
    _drawTwinklingGarlands(canvas);
    _drawCauldronSteam(canvas);
    _drawMusicNotes(canvas);

    // 3. Sahnedeki tüm düğün karakterleri (bekleyen + boşta oturan/oynayan)
    final lockedTarget = vm.lockedTarget;
    _drawAllSceneCharacters(canvas, lockedTarget);

    // 4. Bonus havada süzülen Gelin Çiçeği (+1 Can)
    if (vm.activeBouquet != null) {
      _drawBrideBouquet(
        canvas,
        vm.activeBouquet!,
        isLocked: vm.isLockedOnBouquet,
      );
    }

    // 5. Pistten alınmayan çocuklar (halayın yanında pistte koşan afacanlar)
    if (vm.activeRunawayKids != null) {
      _drawRunawayKids(canvas, vm.activeRunawayKids!);
    }

    // 6. Gelinin kız kardeşi (abartılı uzun saçlı ve aşırı makyajlı)
    if (vm.activeBrideSister != null) {
      _drawBrideSister(canvas, vm.activeBrideSister!);
    }

    // 7. Nişan kılavuzu ve mevcut 2D simitçi çocuk
    _drawAimAndPlayer(canvas, lockedTarget);

    // 8. Damadın yüksek promilli arkadaşları & baş dönmesi yıldızları
    if (vm.activeTipsyFriends != null) {
      _drawTipsyFriends(canvas, vm.activeTipsyFriends!);
    }

    // 9. Havadaki simitler
    for (final simit in vm.simits) {
      _drawFlyingSimit(canvas, simit);
    }

    // 10. Parçacıklar ve yüzen skor/uyarı yazıları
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

    // 11. Damadın amcası alnına para yapıştırdı (en üst katman — aşağı kaydırarak kaldır!)
    if (vm.activeUncleMoney != null) {
      _drawUncleMoney(canvas, vm.activeUncleMoney!);
    }

    // 12. Gelin çiçeği / çocuklar / kız kardeş renkli uyarı şeritleri
    _drawActiveObstacleBanners(canvas);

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
  bool shouldRepaint(covariant DugunPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
