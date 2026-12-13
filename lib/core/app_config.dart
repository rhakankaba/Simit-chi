import 'package:flutter/foundation.dart';

/// Tüm ana bölümlerin ve Final bölümünün yıldız açılış eşikleri tek merkezde tutulur.
/// Her yeni bölüm (ve Final), bir önceki bölümdeki 10 seviyenin tamamı en az 1★ ile
/// bitirilip o bölümde en az [starsPerChapterToUnlockNext] (15) yıldız toplandığında açılır.
class ChapterUnlockThresholds {
  ChapterUnlockThresholds._();

  static const int starsPerChapterToUnlockNext = 15;
  static const int levelsPerChapter = 10;

  static const int vapur = 15;
  static const int pazar = 30;
  static const int hamam = 45;
  static const int piknik = 60;
  static const int dugun = 75;
  static const int bayram = 90;
  static const int altinGunu = 105;
  static const int mahalleMaci = 120;
  static const int askerUgurlama = 135;
  static const int finalChapter = 150;
  static const int maxTotalStars = 300;
}

/// Uygulama geneli yayın yapılandırması (Gizlilik Politikası ve AdMob kimlikleri).
///
/// Yayın öncesinde yalnızca bu dosyadaki değerleri (ve Android/iOS uygulama
/// kimlikleri için `AndroidManifest.xml` ile `ios/Runner/Info.plist` dosyalarını)
/// güncellemeniz yeterlidir.
class AppConfig {
  AppConfig._();

  /// Web sitenizdeki gerçek Gizlilik Politikası URL'si.
  /// Boş bırakılırsa uygulama içindeki "Gizlilik Politikasını Aç" butonu gizlenir.
  /// İsteğe bağlı olarak `--dart-define=PRIVACY_POLICY_URL=https://...` ile de verilebilir.
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: '',
  );

  /// Google resmi TEST ödüllü reklam birimi kimlikleri (yalnızca debug modda kullanılır).
  static const String androidTestRewardedUnitId =
      'ca-app-pub-3940256099942544/5224354917';
  static const String iosTestRewardedUnitId =
      'ca-app-pub-3940256099942544/1712485313';

  /// Release (yayın) için gerçek Android AdMob Ödüllü Reklam Birimi Kimliği.
  /// İsteğe bağlı olarak `--dart-define=ADMOB_ANDROID_REWARDED_ID=...` ile geçersiz kılınabilir.
  static const String androidReleaseRewardedUnitId = String.fromEnvironment(
    'ADMOB_ANDROID_REWARDED_ID',
    defaultValue: 'ca-app-pub-9526216170883067/9851897605',
  );

  /// Release (yayın) için gerçek iOS AdMob Ödüllü Reklam Birimi Kimliği.
  /// İsteğe bağlı olarak `--dart-define=ADMOB_IOS_REWARDED_ID=...` ile geçersiz kılınabilir.
  static const String iosReleaseRewardedUnitId = String.fromEnvironment(
    'ADMOB_IOS_REWARDED_ID',
    defaultValue: 'ca-app-pub-9526216170883067/9740537761',
  );

  /// Aktif derleme moduna (debug/release) ve platforma uygun ödüllü reklam birimi kimliği.
  /// Debug modda her zaman Google resmi TEST kimliğini kullanır.
  static String rewardedAdUnitIdFor(TargetPlatform platform) {
    if (kDebugMode) {
      return platform == TargetPlatform.iOS
          ? iosTestRewardedUnitId
          : androidTestRewardedUnitId;
    }
    return platform == TargetPlatform.iOS
        ? iosReleaseRewardedUnitId.trim()
        : androidReleaseRewardedUnitId.trim();
  }

  /// Google resmi TEST geçiş (interstitial) reklam birimi kimlikleri (yalnızca debug).
  static const String androidTestInterstitialUnitId =
      'ca-app-pub-3940256099942544/1033173712';
  static const String iosTestInterstitialUnitId =
      'ca-app-pub-3940256099942544/4411468910';

  /// Release için gerçek geçiş reklam birimi kimlikleri
  /// (isteğe bağlı `--dart-define=ADMOB_ANDROID_INTERSTITIAL_ID=...` / `ADMOB_IOS_INTERSTITIAL_ID=...`).
  static const String androidReleaseInterstitialUnitId = String.fromEnvironment(
    'ADMOB_ANDROID_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-9526216170883067/8632129368',
  );
  static const String iosReleaseInterstitialUnitId = String.fromEnvironment(
    'ADMOB_IOS_INTERSTITIAL_ID',
    defaultValue: 'ca-app-pub-9526216170883067/4062328966',
  );

  /// Debug modda test kimliği, release'te gerçek kimlik (girilmemişse boş döner).
  static String interstitialAdUnitIdFor(TargetPlatform platform) {
    if (kDebugMode) {
      return platform == TargetPlatform.iOS
          ? iosTestInterstitialUnitId
          : androidTestInterstitialUnitId;
    }
    return platform == TargetPlatform.iOS
        ? iosReleaseInterstitialUnitId.trim()
        : androidReleaseInterstitialUnitId.trim();
  }
}

/// Reklam sıklığı kuralları — tüm sayılar tek yerden ayarlanır.
class AdPolicy {
  AdPolicy._();

  /// Her kaç tamamlanan (kazanılan) seviyede bir geçiş reklamı gösterilir.
  static const int levelsPerInterstitial = 3;

  /// İki geçiş reklamı arasında geçmesi gereken en az süre (saniye).
  static const int minSecondsBetweenInterstitials = 150;

  /// Yenilgide "Reklam izle, 1 canla devam et" seviye başına en fazla bu kadar
  /// teklif edilir (mevcut `canUseRewardedRevive` kuralıdır).
  static const int rewardedRevivesPerLevel = 1;
}
