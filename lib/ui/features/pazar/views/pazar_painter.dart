import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/pazar_models.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/simitci_2d_painter.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/pazar_view_model.dart';

/// "Semt Pazarı" renkli, sıcak gün ışıklı 2.5D açık hava pazar sahnesi çizeri.

part 'pazar_scenery_painter.dart';
part 'pazar_entities_painter.dart';

ui.Picture? _cachedPazarStaticPicture;

/// Gravür kullanmaz; tezgah üstü el yazısı kağıt tabelaları kodla çizer.
class PazarPainter extends CustomPainter {
  PazarPainter({required this.vm}) : super(repaint: vm);

  final PazarViewModel vm;

  ui.Picture _getOrBuildStaticBackgroundAndStalls() {
    if (_cachedPazarStaticPicture != null) {
      return _cachedPazarStaticPicture!;
    }
    final recorder = ui.PictureRecorder();
    final recCanvas = Canvas(recorder);
    _drawStaticBackgroundAndRoad(recCanvas);
    for (final stall in PazarLayout.stalls) {
      _drawStall(recCanvas, stall);
    }
    _cachedPazarStaticPicture = recorder.endRecording();
    return _cachedPazarStaticPicture!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    // Sabit arka plan, parke yol ve 4 tezgah (ui.Picture önbellekli)
    canvas.drawPicture(_getOrBuildStaticBackgroundAndStalls());
    // Üstteki rengarenk süs bayrakları rüzgârda her kare canlı salınır.
    _drawBuntingFlags(canvas);
    final locked = vm.lockedCustomer;
    // Tezgah sahipleri tezgahların ÖNÜNDE, tam görünür durur!
    for (final stall in PazarLayout.stalls) {
      final vendorCustomer = vm.customers
          .where(
            (c) =>
                c.kind == PazarCustomerKind.vendor &&
                c.stallId == stall.id &&
                c.status != PazarCustomerStatus.left,
          )
          .firstOrNull;
      _drawStallVendorBody(canvas, stall, vendorCustomer);
      if (vendorCustomer != null) {
        _drawHungryVendorOverlay(
          canvas,
          stall,
          vendorCustomer,
          isLocked: identical(vendorCustomer, locked),
        );
      }
    }
    _drawVendorBubble(canvas);

    // Zabıta 1,5 sn yol şerit uyarısı
    if (vm.activeZabita != null &&
        vm.activeZabita!.phase == ZabitaPhase.warning) {
      _drawZabitaWarningLane(canvas, vm.activeZabita!);
    }

    // Müşteri teyzeler (derinliğe göre sıralı; pazarcılar kendi tezgah başında çizilir)
    final sorted =
        vm.customers.where((c) => c.kind != PazarCustomerKind.vendor).toList()
          ..sort((a, b) => a.position.dy.compareTo(b.position.dy));
    for (final c in sorted) {
      _drawTeyze(canvas, c, isLocked: identical(c, locked));
    }

    // Geçen Zabıta
    if (vm.activeZabita != null &&
        vm.activeZabita!.phase == ZabitaPhase.passing) {
      _drawZabita(canvas, vm.activeZabita!);
    }

    // Şiddetli rüzgar akış çizgileri ve camgöbeği uyarı pankartı
    if (vm.isWindActive || vm.isWindWarning) {
      _drawWindStreaks(canvas);
      final dir = vm.windDirection >= 0 ? '→→' : '←←';
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 134),
        title: vm.isWindWarning
            ? 'RÜZGÂR GELİYOR! $dir'
            : 'ŞİDDETLİ RÜZGÂR! $dir',
        subtitle: vm.isWindWarning
            ? 'Pazar tenteleri savruluyor — Atışın kayacak!'
            : 'Nişan rüzgârla savruluyor — Yönü dengele!',
        theme: ObstacleAlertTheme.pazarWind,
        elapsedTime: vm.elapsedTime,
        width: 286,
        height: 50,
        titleFontSize: 15.8,
        subtitleFontSize: 10.0,
      );
    }

    // Sokak çocuğu (oyuncunun yanında)
    if (vm.activeStreetKid != null) {
      _drawStreetKid(canvas, vm.activeStreetKid!);
    }

    // Zor ve son bölümlerde uğrayan dost pazar kedisi (+1 hak!)
    if (vm.activeCat != null) {
      _drawBonusCat(canvas, vm.activeCat!, isLocked: vm.isLockedOnCat);
    }

    // Nişan çizgisi, rüzgar kayma halkası ve geleneksel simitçi çocuk
    _drawAimAndPlayer(canvas, locked);

    // Havadaki simitler
    for (final simit in vm.simits) {
      _drawFlyingSimit(canvas, simit);
    }

    // Parçacıklar ve uçan bildirimler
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

    _drawTopNotice(canvas);
    canvas.restore();
  }

  void _drawTopNotice(Canvas canvas) {
    final n = vm.topNotice;
    if (n == null || n.remaining <= 0) return;
    // Zabıta, sokak çocuğu ve rüzgar kendi ortak ObstacleAlertBanner pankartını zaten çizer;
    // çift uyarı çakışmasını önlemek için burada yalnızca Pazar Kedisi (+1 can) pankartı çizilir.
    if (!n.text.contains('KEDİ')) return;
    final alpha = (n.remaining * 2.2).clamp(0.0, 1.0);
    ObstacleAlertBannerPainter.draw(
      canvas,
      center: const Offset(195, 102),
      title: 'PAZAR KEDİSİ GELDİ!',
      subtitle: 'Simit ulaştırıp +1 ♥ can kazan!',
      theme: ObstacleAlertTheme.pazarCat,
      elapsedTime: vm.elapsedTime,
      width: 278,
      height: 50,
      titleFontSize: 15.8,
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
  bool shouldRepaint(covariant PazarPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
