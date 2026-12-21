import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../../data/services/sprite_cache.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/seat_slot.dart';
import '../../../../domain/models/uncle_archetype.dart';
import '../../../core/aim_guide_painter.dart';
import '../../../core/obstacle_alert_banner_painter.dart';
import '../../../core/scenery_picture_cache.dart';
import '../../../core/simitci_2d_painter.dart';
import '../view_models/game_view_model.dart';

part 'kiraathane_scenery_painter.dart';
part 'kiraathane_characters_painter.dart';
part 'kiraathane_effects_painter.dart';

// Sabit arka plan önbelleği (dekora göre sahne geçişinde güvenli LRU önbellek)
final SceneryPictureCache _kiraathaneBgCache = SceneryPictureCache();

final Paint _spritePaint = Paint()
  ..filterQuality = FilterQuality.medium
  ..isAntiAlias = true;

/// Önbellekteki şeffaf PNG sprite'ı belirtilen hedef dikdörtgene `drawImageRect` ile çizer.
bool _drawSprite(Canvas canvas, String key, Rect dst, {bool flipX = false}) {
  final img = SpriteCache.instance.get(key);
  if (img == null) return false;
  final src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
  if (flipX) {
    canvas.save();
    canvas.translate(dst.center.dx, dst.center.dy);
    canvas.scale(-1, 1);
    final localDst = Rect.fromCenter(
      center: Offset.zero,
      width: dst.width,
      height: dst.height,
    );
    canvas.drawImageRect(img, src, localDst, _spritePaint);
    canvas.restore();
  } else {
    canvas.drawImageRect(img, src, dst, _spritePaint);
  }
  return true;
}

// TextPainter yerleşim önbelleği (her karede tekrar layout yapılmasını önler)
final Map<String, TextPainter> _textCache = {};
const int _maxTextCacheEntries = 180;

ui.Picture _getOrBuildStaticBackground(KiraathaneDecor decor) {
  final loadedSprites = SpriteCache.instance.loadedCount;
  final key = '${decor.id}_$loadedSprites';
  return _kiraathaneBgCache.getOrBuild(key, (canvas) {
    _recordStaticBackground(canvas, decor);
  });
}

TextPainter _getCachedTextPainter(
  String text, {
  required double fontSize,
  required Color color,
  required bool bold,
  Color? outlineColor,
}) {
  final key =
      '$text|${fontSize.toStringAsFixed(1)}|${color.toARGB32()}|$bold|${outlineColor?.toARGB32()}';
  final existing = _textCache[key];
  if (existing != null) return existing;

  if (_textCache.length >= _maxTextCacheEntries) {
    _textCache.clear();
  }

  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: outlineColor != null
          ? TextStyle(
              fontFamily: ObstacleAlertBannerPainter.fontFamilyOverride,
              fontSize: fontSize,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 2.8
                ..color = outlineColor,
            )
          : TextStyle(
              fontFamily: ObstacleAlertBannerPainter.fontFamilyOverride,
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

void _paintCachedText(
  Canvas canvas,
  String text,
  Offset center, {
  required double fontSize,
  required Color color,
  bool bold = false,
  Color? outlineColor,
}) {
  if (outlineColor != null) {
    final outline = _getCachedTextPainter(
      text,
      fontSize: fontSize,
      color: color,
      bold: bold,
      outlineColor: outlineColor,
    );
    outline.paint(
      canvas,
      Offset(center.dx - outline.width / 2, center.dy - outline.height / 2),
    );
  }

  final tp = _getCachedTextPainter(
    text,
    fontSize: fontSize,
    color: color,
    bold: bold,
  );
  tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
}

/// Klasik Türk kıraathanesini, 1-4 kişilik yeşil çuhalı masaları,
/// bıyıklı-beyaz saçlı emekli amcaları ve uçan simitleri 2.5D olarak çizer.
/// Performans için sabit kıraathane arka planını (`ui.Picture`) ve `TextPainter`'ları önbelleğe alır.
class KiraathanePainter extends CustomPainter {
  KiraathanePainter({required this.vm}) : super(repaint: vm);

  final GameViewModel vm;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / GameViewModel.worldWidth;
    final scaleY = size.height / GameViewModel.worldHeight;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    _drawBackground(canvas);

    // Masaları uzaktan yakına doğru (painter's order) çiz
    final sortedTables = [...vm.tables]
      ..sort((a, b) => a.center.dy.compareTo(b.center.dy));
    final locked = vm.aimAssist ? vm.lockedSeat : null;

    for (final table in sortedTables) {
      _drawTableWithSeats(canvas, table, locked);
    }

    _drawCayci(canvas, isLocked: vm.aimAssist && vm.isLockedOnCayci);
    _drawBillPayingUncle(canvas);
    _drawAimGuideAndPlayer(canvas, locked);
    _drawFlyingSimits(canvas);
    _drawOkeyTileAndDaze(canvas);
    _drawFanGustOverlay(canvas);
    _drawParticles(canvas);
    _drawSpeechBubbles(canvas, sortedTables);
    _drawFloatingBanners(canvas);
    _drawKiraathaneObstacleBanner(canvas);
    _drawWindBadgeIfNeeded(canvas);

    canvas.restore();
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
    _paintCachedText(
      canvas,
      text,
      center,
      fontSize: fontSize,
      color: color,
      bold: bold,
      outlineColor: outlineColor,
    );
  }

  @override
  bool shouldRepaint(covariant KiraathanePainter oldDelegate) =>
      oldDelegate.vm != vm;
}
