import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/app_config.dart';
import '../repositories/daily_wheel_repository.dart';
import 'ad_consent_service.dart';
import 'rewarded_ad_service.dart';

/// "Her N kazanılan seviyede bir" geçiş (interstitial) reklam kapısı.
///
/// - Reklam yalnızca seviye bittikten sonra, sonraki seviyeye geçerken gösterilir.
/// - Reklam hazır değilse veya hata olursa oyuncu ASLA bekletilmez.
/// - İki reklam arasında [AdPolicy.minSecondsBetweenInterstitials] sn geçmelidir.
/// - Final (Anıtkabir) öncesi ve içinde kullanılmaz (çağıran taraf çağırmaz).
class InterstitialAdGate {
  InterstitialAdGate._() : enablePreload = true;

  static final InterstitialAdGate instance = InterstitialAdGate._();

  /// Testlerde zaman ve platform bağımsız kullanım için.
  @visibleForTesting
  InterstitialAdGate.forTest({
    DateTime Function()? now,
    this.enablePreload = false,
  }) : _now = now ?? DateTime.now;

  final bool enablePreload;
  DateTime Function() _now = DateTime.now;

  InterstitialAd? _ad;
  bool _loading = false;
  bool _showing = false;
  int _winsSinceAd = 0;
  DateTime? _lastShownAt;

  @visibleForTesting
  int get winsSinceAd => _winsSinceAd;

  String get _adUnitId =>
      AppConfig.interstitialAdUnitIdFor(defaultTargetPlatform);

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) &&
      _adUnitId.isNotEmpty;

  /// Sayaç eşiğe ulaştı ve bekleme süresi doldu mu?
  @visibleForTesting
  bool get isDue {
    if (_winsSinceAd < AdPolicy.levelsPerInterstitial) return false;
    final last = _lastShownAt;
    if (last == null) return true;
    return _now().difference(last).inSeconds >=
        AdPolicy.minSecondsBetweenInterstitials;
  }

  /// Sayaç artırma (reklam göstermeden) — testlerde ve genel kayıt için.
  @visibleForTesting
  void recordWin() => _winsSinceAd++;

  /// Testlerde reklam gösterilmiş gibi sayacı sıfırlar ve soğuma süresini başlatır.
  @visibleForTesting
  void markShownForTest() {
    _winsSinceAd = 0;
    _lastShownAt = _now();
  }

  /// Reklamı arka planda önceden yükler. Hata sessizce yutulur.
  Future<void> preload() async {
    if (!enablePreload || !isSupported || _loading || _ad != null) return;
    _loading = true;
    try {
      await GoogleRewardedAdService.initializeSdkIfSupported();
      if (_ad != null ||
          !GoogleRewardedAdService.sdkReady ||
          !AdConsentService.instance.canRequestAds) {
        _loading = false;
        return;
      }
      await InterstitialAd.load(
        adUnitId: _adUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _ad?.dispose();
            _ad = ad;
            _loading = false;
          },
          onAdFailedToLoad: (error) {
            debugPrint('Geçiş reklamı yüklenemedi: ${error.message}');
            _ad = null;
            _loading = false;
          },
        ),
      );
    } catch (e) {
      debugPrint('Geçiş reklamı preload hatası: $e');
      _loading = false;
    }
  }

  /// Bir seviye KAZANILIP sonraki seviyeye geçilirken çağrılır.
  /// Gerekirse reklamı gösterir ve kapanana kadar bekler; aksi halde hemen döner.
  Future<void> onLevelCompleted() async {
    if (_showing) return;
    // 30/30 Büyük Ödülü: 3 gün boyunca geçiş reklamları kapalı (VIP).
    if (ActiveWheelPerkManager.instance.isVipAdFree) return;
    _winsSinceAd++;
    if (!isDue) return;
    final ad = _ad;
    if (ad == null) {
      // Reklam hazır değil: oyuncuyu bekletme, sayacı koru, sonraki fırsatta göster.
      unawaited(preload());
      return;
    }
    _ad = null;
    _showing = true;
    final done = Completer<void>();
    try {
      ad.fullScreenContentCallback = FullScreenContentCallback(
        onAdShowedFullScreenContent: (_) {
          _winsSinceAd = 0;
          _lastShownAt = _now();
        },
        onAdDismissedFullScreenContent: (shown) {
          shown.dispose();
          if (!done.isCompleted) done.complete();
        },
        onAdFailedToShowFullScreenContent: (failed, error) {
          debugPrint('Geçiş reklamı gösterilemedi: ${error.message}');
          failed.dispose();
          if (!done.isCompleted) done.complete();
        },
      );
      await ad.show();
      await done.future.timeout(const Duration(minutes: 2), onTimeout: () {});
    } catch (e) {
      debugPrint('Geçiş reklamı hatası: $e');
    } finally {
      _showing = false;
      unawaited(preload());
    }
  }
}
