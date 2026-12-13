import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../domain/mechanics/throw_mechanics.dart';
import '../../../../domain/models/vapur_models.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/simitci_2d_painter.dart';
import '../../game/view_models/game_view_model.dart';
import '../view_models/vapur_view_model.dart';

part 'vapur_scenery_painter.dart';
part 'vapur_entities_painter.dart';

ui.Picture? _cachedVapurDeckPicture;

/// Kadıköy–Beşiktaş vapur kıçını, katmanlı İstanbul Boğazı manzarasını
/// (Kız Kulesi, Galata, vapur izi), hedef gölgeli martıları, Rakip Çifti ve
/// çizgi film tarzı oltayı renkli yarı gerçekçi tarzda çizer.
class VapurPainter extends CustomPainter {
  VapurPainter({required this.vm}) : super(repaint: vm);

  final VapurViewModel vm;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / SharedThrowMechanics.worldWidth;
    final scaleY = size.height / SharedThrowMechanics.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    _drawLayeredBosphorus(canvas);
    _drawPassingFerry(canvas);
    _drawDolphins(canvas);
    _drawWaterSimits(canvas);
    _drawFerrySternDeck(canvas);

    final locked = vm.aimAssist ? vm.lockedSeagull : null;
    // Martıları uzaktan yakına doğru çiz
    final sorted = [...vm.seagulls]
      ..sort((a, b) => a.position.dy.compareTo(b.position.dy));
    for (final g in sorted) {
      _drawSeagull(canvas, g, isLocked: identical(g, locked));
    }
    _drawNamedCompanion(canvas);

    _drawFishingRod(canvas);
    if (vm.level.hasRivalCouple) {
      _drawRivalCouple(canvas);
    }
    _drawDeckMusician(canvas);
    _drawCuriousChild(canvas);
    _drawAdvisorUncle(canvas);
    _drawDeckCayci(canvas);
    _drawVisibilityHazard(canvas);
    _drawWeatherEffect(canvas);
    _drawPassengerBubble(canvas);
    _drawAimAndPlayer(canvas, locked);
    _drawDeckCat(canvas);
    _drawFlyingSimits(canvas);
    _drawWindOverlay(canvas);
    _drawTopStatusAndNotice(canvas);
    _drawVapurObstacleAlerts(canvas);
    _drawParticlesAndBanners(canvas);

    canvas.restore();
  }

  void _drawWindOverlay(Canvas canvas) {
    if (vm.level.windStrength <= 0) return;
    final wx = vm.currentWindX;
    final absW = wx.abs();
    const w = SharedThrowMechanics.worldWidth;

    // Uçuşan poyraz rüzgâr çizgileri
    if (absW > 4.0) {
      final dir = wx >= 0 ? 1.0 : -1.0;
      final streakPaint = Paint()
        ..color = Colors.white.withValues(
          alpha: (absW / 95.0).clamp(0.10, 0.34),
        )
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < 6; i++) {
        final sy = 185.0 + i * 62.0;
        final rawX = (vm.elapsedTime * 110.0 * dir + i * 73.0) % (w + 60.0);
        final sx = rawX < 0 ? rawX + w + 60.0 - 30.0 : rawX - 30.0;
        canvas.drawLine(
          Offset(sx, sy),
          Offset(sx + 34 * dir, sy + 2),
          streakPaint,
        );
      }
    }

    // Sağ üst Poyraz rüzgâr göstergesi
    final badge = RRect.fromRectAndRadius(
      const Rect.fromLTWH(w - 110, 10, 100, 24),
      const Radius.circular(10),
    );
    canvas.drawRRect(
      badge,
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.78),
    );
    canvas.drawRRect(
      badge,
      Paint()
        ..color = const Color(0xFF38BDF8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final arrow = absW < 5.0 ? '•' : (wx > 0 ? '→' : '←');
    _drawText(
      canvas,
      'POYRAZ $arrow',
      const Offset(w - 60, 22),
      fontSize: 10.0,
      color: const Color(0xFFBAE6FD),
      bold: true,
    );
  }

  /// Çakışmayan üst gökyüzü durum rozetleri (Altın Simit, Martı Akını) + tek satır uyarı bandı.
  void _drawTopStatusAndNotice(Canvas canvas) {
    const w = SharedThrowMechanics.worldWidth;

    // Sol üst: Altın Simit 10 sn geri sayımı (y=10 bandı — martılardan çok yukarıda!)
    if (vm.isGoldenBuffActive) {
      final ratio =
          (vm.goldenBuffRemaining / VapurViewModel.goldenBuffDurationSeconds)
              .clamp(0.0, 1.0);
      final box = RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, 10, 118, 24),
        const Radius.circular(10),
      );
      canvas.drawRRect(
        box,
        Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.82),
      );
      canvas.drawRRect(
        box,
        Paint()
          ..color = const Color(0xFFFACC15)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(14, 28, 110 * ratio, 3),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFFACC15),
      );
      _drawText(
        canvas,
        'ALTIN ${vm.goldenBuffRemaining.ceil()}s',
        const Offset(69, 19.5),
        fontSize: 9.8,
        color: const Color(0xFFFEF08A),
        bold: true,
      );
    } else if (vm.isBonusRush) {
      final box = RRect.fromRectAndRadius(
        const Rect.fromLTWH(10, 10, 146, 24),
        const Radius.circular(10),
      );
      canvas.drawRRect(
        box,
        Paint()..color = const Color(0xFF78350F).withValues(alpha: 0.90),
      );
      canvas.drawRRect(
        box,
        Paint()
          ..color = const Color(0xFFFDE047)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
      _drawText(
        canvas,
        'MARTI AKINI! ${vm.bonusRushRemaining.ceil()}s',
        const Offset(83, 22),
        fontSize: 10.0,
        color: const Color(0xFFFEF08A),
        bold: true,
      );
    }

    // Üst gökyüzü bandında (y=52) yalnızca pankartı olmayan bilgi mesajları (örn. Martı Akını) için
    final hasActiveObstacleBanner =
        (vm.activeRod?.phase == FishingRodPhase.warning) ||
        (vm.level.hasRivalCouple &&
            vm.rivalCouple.phase == RivalCouplePhase.preparing) ||
        ((vm.activeVisibilityHazard?.intensity ?? 0.0) > 0.15) ||
        (vm.activePassingFerry != null &&
            (vm.activePassingFerry!.isWarning ||
                vm.activePassingFerry!.wakeStrength > 0.05));
    final notice = vm.topNotice;
    if (!hasActiveObstacleBanner && notice != null && notice.remaining > 0) {
      final alpha = (notice.remaining * 2.4).clamp(0.0, 1.0);
      final tp = _cachedTextPainter(
        text: notice.text,
        fontSize: 10.2,
        color: notice.accentColor.withValues(alpha: alpha),
        bold: true,
      );
      final bw = (tp.width + 24.0).clamp(150.0, w - 24.0);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(w / 2, 52), width: bw, height: 24),
        const Radius.circular(11),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = const Color(0xFF0F172A).withValues(alpha: alpha * 0.86),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = notice.accentColor.withValues(alpha: alpha * 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3,
      );
      tp.paint(canvas, Offset((w - tp.width) / 2, 52 - tp.height / 2));
    }
  }

  /// Vapur bölümündeki tüm engeller için birbirinden farklı renkli, dikkat çekici uyarı pankartları.
  void _drawVapurObstacleAlerts(Canvas canvas) {
    var topSlotY = 104.0;

    // 1) Olta uyarısı (al kırmızı)
    final rod = vm.activeRod;
    if (rod != null && rod.phase == FishingRodPhase.warning) {
      final sec = rod.warningRemaining.clamp(0.0, 1.5).toStringAsFixed(1);
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: Offset(195, topSlotY),
        title: 'OLTA GELİYOR!',
        subtitle: 'Martıyı hemen besleyip kurtar! ($sec sn)',
        theme: ObstacleAlertTheme.fishingRod,
        elapsedTime: vm.elapsedTime,
        width: 282,
        height: 50,
        titleFontSize: 16.5,
        subtitleFontSize: 10.2,
      );
      topSlotY += 58.0;
    }

    // 2) Rakip Çift atışa hazırlanıyor (canlı gül pembesi)
    if (vm.level.hasRivalCouple &&
        vm.rivalCouple.phase == RivalCouplePhase.preparing) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: Offset(195, topSlotY),
        title: 'RAKİP ÇİFT ATACAK!',
        subtitle: 'Kalpli martıya onlardan önce yetiş!',
        theme: ObstacleAlertTheme.rivalCouple,
        elapsedTime: vm.elapsedTime,
        width: 282,
        height: 50,
        titleFontSize: 16.0,
        subtitleFontSize: 10.2,
      );
      topSlotY += 58.0;
    }

    // 3) Boğaz sisi veya köprü gölgesi (derin çivit mor-mavi)
    final vis = vm.activeVisibilityHazard;
    if (vis != null && vis.intensity > 0.15) {
      final isFog = vis.type == VisibilityHazardType.fog;
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: Offset(195, topSlotY),
        title: isFog ? 'BOĞAZ SİSİ ÇÖKTÜ!' : 'KÖPRÜ GÖLGESİ!',
        subtitle: isFog
            ? 'Görüş azaldı — Martıları gözden kaçırma!'
            : 'Köprü altından geçiyoruz — Nişanına güven!',
        theme: ObstacleAlertTheme.bosphorusFog,
        elapsedTime: vm.elapsedTime,
        width: 284,
        height: 50,
        titleFontSize: 15.8,
        subtitleFontSize: 10.0,
        alpha: (vis.intensity * 1.3).clamp(0.0, 1.0),
      );
      topSlotY += 58.0;
    }

    // 4) Karşıdan geçen vapur uyarısı ve 3 sn dalga sallantısı (deniz turkuazı)
    final ferry = vm.activePassingFerry;
    if (ferry != null && ferry.isWarning) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: Offset(195, topSlotY),
        title: 'KARŞIDAN VAPUR!',
        subtitle: 'Dalga geliyor — Dengeyi koru!',
        theme: ObstacleAlertTheme.passingFerry,
        elapsedTime: vm.elapsedTime,
        width: 278,
        height: 48,
        titleFontSize: 15.8,
        subtitleFontSize: 10.2,
      );
    } else if (ferry != null && ferry.wakeStrength > 0.05) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: Offset(195, topSlotY),
        title: 'VAPUR DALGASI!',
        subtitle: 'Güverte 3 sn sallanıyor — Nişan oynuyor!',
        theme: ObstacleAlertTheme.passingFerry,
        elapsedTime: vm.elapsedTime,
        width: 282,
        height: 48,
        titleFontSize: 15.8,
        subtitleFontSize: 10.0,
        alpha: (ferry.wakeStrength * 1.4).clamp(0.45, 1.0),
      );
    }

    // 5) Güverte kedisi tepsiye yaklaşırken (mandalina turuncusu — alt alanda!)
    final cat = vm.activeDeckCat;
    if (cat != null && cat.phase == DeckCatPhase.approaching) {
      ObstacleAlertBannerPainter.draw(
        canvas,
        center: const Offset(195, 530),
        title: 'GÜVERTE KEDİSİ!',
        subtitle: 'Kediye dokunup kov — Tepsiyi koru!',
        theme: ObstacleAlertTheme.deckCat,
        elapsedTime: vm.elapsedTime,
        width: 276,
        height: 48,
        titleFontSize: 15.8,
        subtitleFontSize: 10.2,
      );
    }
  }

  void _drawParticlesAndBanners(Canvas canvas) {
    for (final p in vm.particles) {
      final alpha = (p.life / p.maxLife).clamp(0.0, 1.0);
      canvas.drawCircle(
        p.position,
        p.size,
        Paint()..color = p.color.withValues(alpha: alpha),
      );
    }
    for (final b in vm.banners) {
      final alpha = (b.life / b.maxLife * 1.6).clamp(0.0, 1.0);
      _drawText(
        canvas,
        b.text,
        b.position,
        fontSize: 12.0 * b.scale,
        color: b.color.withValues(alpha: alpha),
        bold: true,
        outlineColor: Colors.black.withValues(alpha: alpha * 0.8),
      );
    }
  }

  static final Map<String, TextPainter> _textCache = <String, TextPainter>{};

  static TextPainter _cachedTextPainter({
    required String text,
    required double fontSize,
    required Color color,
    required bool bold,
    bool stroke = false,
  }) {
    final key =
        '$text|${fontSize.toStringAsFixed(1)}|${color.toARGB32()}|$bold|$stroke';
    final cached = _textCache[key];
    if (cached != null) return cached;
    if (_textCache.length > 260) {
      _textCache.clear();
    }
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: stroke
            ? TextStyle(
                fontSize: fontSize,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 2.6
                  ..color = color,
              )
            : TextStyle(
                fontSize: fontSize,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
                color: color,
              ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    _textCache[key] = tp;
    return tp;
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
      final outline = _cachedTextPainter(
        text: text,
        fontSize: fontSize,
        color: outlineColor,
        bold: bold,
        stroke: true,
      );
      outline.paint(
        canvas,
        Offset(center.dx - outline.width / 2, center.dy - outline.height / 2),
      );
    }
    final tp = _cachedTextPainter(
      text: text,
      fontSize: fontSize,
      color: color,
      bold: bold,
    );
    tp.paint(
      canvas,
      Offset(center.dx - tp.width / 2, center.dy - tp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant VapurPainter oldDelegate) =>
      oldDelegate.vm != vm;
}
