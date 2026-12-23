import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Mutlu anlarda (ör. 3. bölümü geçince veya 3 yıldız kazanınca) iOS App Store
/// (`SKStoreReviewController`) ve Android Google Play (`Play In-App Review API`)
/// yerel puanlama penceresini nazikçe tetikler.
///
/// - Hem iOS hem Android'de resmi yerel pencereyi kullanır.
/// - Test / web / masaüstü ortamlarında sessizce atlar (asla hata fırlatmaz).
/// - Oyuncuyu sıkmamak için en az 14 gün arayla ve toplam en fazla 3 kez çağrılır.
class StoreReviewService {
  StoreReviewService._();

  static final StoreReviewService instance = StoreReviewService._();

  static const _keyPromptCount = 'store_review_prompt_count';
  static const _keyLastPromptMs = 'store_review_last_prompt_ms';
  static const int maxPrompts = 3;
  static const Duration minIntervalBetweenPrompts = Duration(days: 14);

  /// Testlerde gerçek platform kanalını kapatmak için devre dışı bırakılabilir.
  @visibleForTesting
  static bool enabledInTests = false;

  bool get _isMobilePlatform {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.android;
  }

  /// Bölüm zaferinde çağrılır.
  /// Koşul: [levelNumber] >= 3 ve ([earnedStars] >= 3 veya [levelNumber] == 3 veya [levelNumber] == 10).
  Future<bool> maybeRequestReviewOnVictory({
    required int levelNumber,
    required int earnedStars,
    SharedPreferences? prefsOverride,
  }) async {
    if (earnedStars < 1) return false;
    final isHappyMoment =
        (levelNumber >= 3 && earnedStars >= 3) ||
        levelNumber == 3 ||
        levelNumber == 10;
    if (!isHappyMoment) return false;

    final prefs = prefsOverride ?? await SharedPreferences.getInstance();
    final count = prefs.getInt(_keyPromptCount) ?? 0;
    if (count >= maxPrompts) return false;

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final lastMs = prefs.getInt(_keyLastPromptMs) ?? 0;
    if (lastMs > 0 &&
        (nowMs - lastMs) < minIntervalBetweenPrompts.inMilliseconds) {
      return false;
    }

    if (!_isMobilePlatform && !enabledInTests) {
      return false;
    }

    await prefs.setInt(_keyPromptCount, count + 1);
    await prefs.setInt(_keyLastPromptMs, nowMs);

    if (enabledInTests) {
      return true;
    }

    try {
      final review = InAppReview.instance;
      if (await review.isAvailable()) {
        // Zafer ekranı oturduktan hemen sonra doğal bir akışla açılır.
        await Future<void>.delayed(const Duration(milliseconds: 650));
        await review.requestReview();
        return true;
      }
    } catch (_) {
      // Mağaza inceleme API'si desteklenmiyorsa veya kota doluysa sessizce geç.
    }
    return false;
  }
}
