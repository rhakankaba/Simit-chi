import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

/// Skor metnini telefonun yerel paylaşım menüsü (`share_plus`) ile paylaşır.
/// iPadOS uyumluluğu için geçerli bir `sharePositionOrigin` sağlar;
/// desteklenmeyen ortamlarda otomatik olarak panoya kopyalamaya düşer.
class ScoreShareService {
  ScoreShareService({Future<ShareResult> Function(ShareParams params)? shareFn})
    : _shareFn = shareFn ?? SharePlus.instance.share;

  final Future<ShareResult> Function(ShareParams params) _shareFn;

  /// iPadOS `UIActivityViewController` popover konumu için güvenli ekran dikdörtgeni üretir.
  static Rect originFromContext(BuildContext? context) {
    if (context != null) {
      final renderObject = context.findRenderObject();
      if (renderObject is RenderBox &&
          renderObject.hasSize &&
          renderObject.size.width > 0 &&
          renderObject.size.height > 0) {
        final offset = renderObject.localToGlobal(Offset.zero);
        return offset & renderObject.size;
      }
    }
    return const Rect.fromLTWH(0, 0, 1, 1);
  }

  /// Paylaşım menüsünü açar; yerel paylaşım başarısız olursa panoya kopyalar.
  /// Yerel paylaşım açıldıysa `true`, panoya yedeklendiyse `false` döndürür.
  Future<bool> shareScoreText({
    required String text,
    String subject = 'Simit-chi Skorum',
    Rect? sharePositionOrigin,
  }) async {
    try {
      final result = await _shareFn(
        ShareParams(
          text: text,
          subject: subject,
          sharePositionOrigin:
              sharePositionOrigin ?? const Rect.fromLTWH(0, 0, 1, 1),
        ),
      );
      if (result.status != ShareResultStatus.unavailable) {
        return true;
      }
    } catch (_) {
      // Paylaşım menüsü desteklenmiyorsa panoya yedekle.
    }
    await Clipboard.setData(ClipboardData(text: text));
    return false;
  }
}
