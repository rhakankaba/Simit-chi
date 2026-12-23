import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../../core/app_config.dart';
import 'ad_consent_service.dart';

/// İsteğe bağlı "Reklam izle, +1 hak" ödüllü reklam arayüzü.
abstract class RewardedAdController {
  bool get isSupported;
  Future<void> preload();

  /// Ödüllü reklamı gösterir; kullanıcı ödülü kazanırsa `true` döner.
  Future<bool> showRewardedExtraLifeAd();

  void dispose();
}

/// Google Mobile Ads (AdMob) ödüllü reklam servisi.
/// - Debug modda yalnızca Google resmi TEST kimliklerini kullanır.
/// - Release modda `AppConfig` içindeki gerçek kimlikleri kullanır; kimlik
///   henüz girilmemişse reklam isteği atmaz ve uygulamayı çökertmez.
/// - SDK başlatması tekilleştirilmiştir (iki kez başlatılmaz).
class GoogleRewardedAdService implements RewardedAdController {
  static const String androidTestRewardedUnitId =
      AppConfig.androidTestRewardedUnitId;
  static const String iosTestRewardedUnitId = AppConfig.iosTestRewardedUnitId;

  static bool _sdkInitialized = false;
  static Future<void>? _initInFlight;

  /// MobileAds SDK başlatıldı mı (geçiş reklamı servisi de kullanır).
  static bool get sdkReady => _sdkInitialized;

  RewardedAd? _rewardedAd;
  bool _isLoading = false;
  bool _disposed = false;

  String get _adUnitId => AppConfig.rewardedAdUnitIdFor(defaultTargetPlatform);

  @override
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) &&
      _adUnitId.isNotEmpty;

  /// UMP onay akışını yürütür ve izin varsa MobileAds SDK'sını YALNIZCA BİR KEZ başlatır.
  static Future<void> initializeSdkIfSupported({
    AdConsentService? consentService,
  }) {
    if (_sdkInitialized || kIsWeb) return Future<void>.value();
    if (defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS) {
      return Future<void>.value();
    }
    if (AppConfig.rewardedAdUnitIdFor(defaultTargetPlatform).isEmpty &&
        AppConfig.interstitialAdUnitIdFor(defaultTargetPlatform).isEmpty) {
      return Future<void>.value();
    }
    final active = _initInFlight;
    if (active != null) return active;

    final future = _initializeOnce(consentService: consentService);
    _initInFlight = future;
    future.whenComplete(() {
      if (identical(_initInFlight, future)) {
        _initInFlight = null;
      }
    });
    return future;
  }

  static Future<void> _initializeOnce({
    AdConsentService? consentService,
  }) async {
    final consent = consentService ?? AdConsentService.instance;
    final allowed = await consent.gatherConsent();
    if (!allowed || _sdkInitialized) return;
    try {
      await MobileAds.instance.initialize();
      _sdkInitialized = true;
    } catch (e) {
      debugPrint('MobileAds SDK başlatılamadı: $e');
    }
  }

  @override
  Future<void> preload() async {
    if (_disposed || !isSupported || _isLoading || _rewardedAd != null) return;
    await initializeSdkIfSupported();
    if (_disposed ||
        !_sdkInitialized ||
        !AdConsentService.instance.canRequestAds) {
      return;
    }
    _isLoading = true;
    final completer = Completer<void>();

    RewardedAd.load(
      adUnitId: _adUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          if (_disposed) {
            ad.dispose();
            _isLoading = false;
            if (!completer.isCompleted) completer.complete();
            return;
          }
          _rewardedAd?.dispose();
          _rewardedAd = ad;
          _isLoading = false;
          if (!completer.isCompleted) completer.complete();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Ödüllü reklam yüklenemedi: ${error.message}');
          _rewardedAd = null;
          _isLoading = false;
          if (!completer.isCompleted) completer.complete();
        },
      ),
    );

    await completer.future.timeout(
      const Duration(seconds: 6),
      onTimeout: () {
        _isLoading = false;
      },
    );
  }

  @override
  Future<bool> showRewardedExtraLifeAd() async {
    if (_disposed || !isSupported) return false;
    if (_rewardedAd == null) {
      await preload();
    }
    if (_disposed) return false;
    final ad = _rewardedAd;
    if (ad == null) return false;

    _rewardedAd = null;
    final completer = Completer<bool>();
    var earned = false;

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (dismissedAd) {
        dismissedAd.dispose();
        if (!completer.isCompleted) completer.complete(earned);
        if (!_disposed) {
          unawaited(preload());
        }
      },
      onAdFailedToShowFullScreenContent: (failedAd, error) {
        debugPrint('Ödüllü reklam gösterilemedi: ${error.message}');
        failedAd.dispose();
        if (!completer.isCompleted) completer.complete(false);
        if (!_disposed) {
          unawaited(preload());
        }
      },
    );

    await ad.show(
      onUserEarnedReward: (_, _) {
        earned = true;
      },
    );

    return completer.future;
  }

  @override
  void dispose() {
    _disposed = true;
    _rewardedAd?.dispose();
    _rewardedAd = null;
  }
}
