import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/hamam_models.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/scenery_picture_cache.dart';
import '../../../core/simitci_2d_painter.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/hamam_view_model.dart';

/// "Türk Hamamı" renkli, ıslak mermerli, kubbe ışıklı 2.5D sahne çizeri.

part 'hamam_scenery_painter.dart';
part 'hamam_entities_painter.dart';

final SceneryPictureCache _hamamArchCache = SceneryPictureCache();

/// Gravür kullanmaz; buhar yalnızca atmosferiktir ve hedefleri gizlemez.
class HamamPainter extends CustomPainter {
  HamamPainter({required this.vm}) : super(repaint: vm);

  final HamamViewModel vm;

  ui.Picture _getOrBuildStaticArchitecture(Set<int> activeIds) {
    final key = vm.level.activeKurnaIds.join(',');
    return _hamamArchCache.getOrBuild(key, (recCanvas) {
      _drawDomeGalleryAndFloor(recCanvas);
      for (final kurna in HamamLayout.kurnas) {
        _drawMarbleKurnaCabin(
          recCanvas,
          kurna,
          isActive: activeIds.contains(kurna.id),
        );
      }
      _drawColonnadeAndArches(recCanvas);
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // 1-3. Sabit kubbe, mermer zemin, 5 kurna kabini ve 6 sütunlu revak (ui.Picture önbellekli)
    final activeIds = vm.level.activeKurnaIds.toSet();
    canvas.drawPicture(_getOrBuildStaticArchitecture(activeIds));

    // 4. Ortada basamaklı sekizgen mermer havuz!
    _drawCentralPool(canvas);

    // Havuzda yüzen ıska simitler ("Simit banyo yaptı!")
    for (final ps in vm.poolSimits) {
      _drawPoolFloatingSimit(canvas, ps);
    }

    // Tellak 1,5 sn "Destuuur!" yol uyarısı
    if (vm.activeTellak != null &&
        vm.activeTellak!.phase == TellakPhase.warning) {
      _drawTellakWarningLane(canvas, vm.activeTellak!);
    }

    // Kurna müşterileri & havuz yüzücüleri (derinliğe göre sıralı)
    final lockedBather = vm.lockedBather;
    final sorted = [...vm.bathers]
      ..sort((a, b) => a.position.dy.compareTo(b.position.dy));
    for (final b in sorted) {
      if (b.isSwimmer) {
        _drawSwimmer(canvas, b, isLocked: identical(b, lockedBather));
      } else {
        _drawKurnaBather(canvas, b, isLocked: identical(b, lockedBather));
      }
    }

    // Kalpli Hamam Ağası (Tellak geçerken ortada dolaşır — +1 can!)
    if (vm.activeAgasi != null) {
      _drawHamamAgasi(canvas, vm.activeAgasi!, isLocked: vm.isLockedOnAgasi);
    }

    // Geçen Tellak
    if (vm.activeTellak != null &&
        vm.activeTellak!.phase == TellakPhase.passing) {
      _drawTellak(canvas, vm.activeTellak!);
    }

    // Sabun (ayak ucunda 1 sn uyarı + kayma efektleri)
    if (vm.activeSoap != null) {
      _drawSoap(canvas, vm.activeSoap!);
    }

    // Kubbe ışık hüzmeleri, hafif atmosferik buhar ve su damlaları
    // (Hedefleri ve nişanı asla gizlemeyecek kadar şeffaf!)
    _drawDomeLightAndSteam(canvas);

    // Nişan çizgisi & geleneksel kıyafetli simitçi çocuk
    _drawAimAndPlayer(canvas, lockedBather);

    // Havadaki simitler
    for (final simit in vm.simits) {
      _drawFlyingSimit(canvas, simit);
    }

    // Parçacıklar ve uçan yazılar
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
        fontSize: 12.2 * b.scale,
        color: b.color.withValues(alpha: alpha),
        bold: true,
        outlineColor: Colors.black.withValues(alpha: alpha * 0.85),
      );
    }

    // Uçan Peştemal 1 sn uyarısı veya ekranı kapatan yedek peştemal!
    if (vm.activePestemal != null) {
      _drawPestemalObstacle(canvas, vm.activePestemal!);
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
          fontFamily: ObstacleAlertBannerPainter.fontFamilyOverride,
          color: const Color(0xFF78350F).withValues(alpha: alpha),
        ),
      ),
      textAlign: TextAlign.center,
      maxLines: 2,
      ellipsis: '…',
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 152);
    final bw = max(92.0, tp.width + 14.0);
    final bh = max(21.0, tp.height + 8.0);
    final cx = pos.dx.clamp(
      bw / 2 + 8.0,
      SharedThrowMechanics.worldWidth - bw / 2 - 8.0,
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
      Paint()..color = const Color(0xFFFFFBEB).withValues(alpha: alpha),
    );
    canvas.drawRRect(
      rect,
      Paint()
        ..color = const Color(0xFFD97706).withValues(alpha: alpha)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  void _drawTopNotice(Canvas canvas) {
    // Sabun, Peştemal, Tellak ve Hamam Ağası uyarılarının tamamı hamam_entities_painter.dart
    // içinde ortak ObstacleAlertBannerPainter ile çizilir; çift üst uyarı çakışması engellenir.
    final n = vm.topNotice;
    if (n == null || n.remaining <= 0) return;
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
            fontFamily: ObstacleAlertBannerPainter.fontFamilyOverride,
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
          fontFamily: ObstacleAlertBannerPainter.fontFamilyOverride,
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
  bool shouldRepaint(covariant HamamPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
