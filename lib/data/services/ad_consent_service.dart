import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Google User Messaging Platform (UMP) kullanıcı reklam onay akışı.
///
/// Android ve iOS'ta reklam SDK'sı başlatılmadan önce kullanıcıdan GDPR/gizlilik
/// onay durumunu günceller, gerekiyorsa onay formunu gösterir (iOS'ta AdMob
/// Privacy & Messaging yapılandırmasıyla uyumlu ATT/IDFA akışını yönetir) ve
/// reklam isteği atılıp atılamayacağını (`canRequestAds`) bildirir.
class AdConsentService {
  AdConsentService({
    this._gatherPlatformConsent,
    this._checkPrivacyOptionsRequired,
    this._presentPrivacyOptionsForm,
    this._overrideSupported,
    this.infoUpdateTimeout = const Duration(seconds: 6),
  });

  static final AdConsentService instance = AdConsentService();
  static const MethodChannel _attChannel = MethodChannel(
    'com.simitchi.app/att',
  );

  final Future<bool> Function()? _gatherPlatformConsent;
  final Future<bool> Function()? _checkPrivacyOptionsRequired;
  final Future<void> Function()? _presentPrivacyOptionsForm;
  final bool? _overrideSupported;
  final Duration infoUpdateTimeout;

  bool _canRequestAds = false;
  bool _consentAttempted = false;
  Future<bool>? _inFlightConsent;

  /// UMP izin akışı tamamlandığında artar; `HomeScreen` gibi dinleyiciler
  /// "Reklam Gizlilik Tercihleri" butonunu anında güncelleyebilir.
  final ValueNotifier<int> consentUpdateNotifier = ValueNotifier<int>(0);

  bool get canRequestAds => _canRequestAds;
  bool get consentAttempted => _consentAttempted;

  bool get isSupported {
    if (_overrideSupported != null) return _overrideSupported;
    return !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
  }

  /// UMP onay bilgisini günceller, gerekiyorsa formu gösterir ve reklam isteği
  /// izni varsa `true` döndürür.
  ///
  /// - 6 saniyelik zaman aşımı YALNIZCA ağdan izin bilgisinin (`requestConsentInfoUpdate`)
  ///   alınmasını kapsar; kullanıcı onay formunu okurken süre işlemez.
  /// - Eşzamanlı çağrılar tek bir aktif işlemde birleştirilir.
  Future<bool> gatherConsent() {
    final existing = _inFlightConsent;
    if (existing != null) return existing;
    final future = _gatherConsentInternal();
    _inFlightConsent = future;
    future.whenComplete(() {
      if (identical(_inFlightConsent, future)) {
        _inFlightConsent = null;
      }
      consentUpdateNotifier.value++;
    });
    return future;
  }

  Future<bool> _gatherConsentInternal() async {
    _consentAttempted = true;
    if (!isSupported) {
      _canRequestAds = false;
      return false;
    }

    if (_gatherPlatformConsent != null) {
      try {
        _canRequestAds = await _gatherPlatformConsent();
      } catch (e) {
        debugPrint('UMP izin akışı hatası: $e');
        _canRequestAds = false;
      }
      return _canRequestAds;
    }

    // 1. Aşama: Ağdan izin bilgisini çek (6 sn zaman aşımı YALNIZCA bu adım için geçerlidir!)
    final infoCompleter = Completer<bool>();
    final params = ConsentRequestParameters();
    runZonedGuarded(
      () {
        ConsentInformation.instance.requestConsentInfoUpdate(
          params,
          () {
            if (!infoCompleter.isCompleted) infoCompleter.complete(true);
          },
          (FormError error) {
            debugPrint('UMP izin bilgisi güncellenemedi: ${error.message}');
            if (!infoCompleter.isCompleted) infoCompleter.complete(false);
          },
        );
      },
      (error, _) {
        debugPrint('UMP requestConsentInfoUpdate istisnası: $error');
        if (!infoCompleter.isCompleted) infoCompleter.complete(false);
      },
    );

    final infoUpdated = await infoCompleter.future.timeout(
      infoUpdateTimeout,
      onTimeout: () {
        debugPrint('UMP izin bilgisi zaman aşımına uğradı.');
        return false;
      },
    );

    if (!infoUpdated) {
      // Ağ hatasında veya zaman aşımında önceki önbellek iznine bak.
      _canRequestAds = await _safeCanRequestAds();
      return _canRequestAds;
    }

    // 2. Aşama: Gerekliyse onay formunu göster (ZAMAN AŞIMI YOK — kullanıcı rahatça okuyabilir!)
    final formCompleter = Completer<void>();
    runZonedGuarded(
      () {
        ConsentForm.loadAndShowConsentFormIfRequired((FormError? formError) {
          if (formError != null) {
            debugPrint('UMP onay formu hatası: ${formError.message}');
          }
          if (!formCompleter.isCompleted) formCompleter.complete();
        });
      },
      (error, _) {
        debugPrint('UMP onay formu istisnası: $error');
        if (!formCompleter.isCompleted) formCompleter.complete();
      },
    );
    await formCompleter.future;

    // 3. Aşama (iOS): UMP sonrası ATT durumu hâlâ belirsizse yerel ATT iznini iste.
    // UMP panelinde IDFA mesajı zaten gösterildiyse iOS tekrar sormadan mevcut durumu döndürür.
    await _requestIosTrackingAuthorizationIfNeeded();

    _canRequestAds = await _safeCanRequestAds();
    return _canRequestAds;
  }

  Future<void> _requestIosTrackingAuthorizationIfNeeded() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
    try {
      await _attChannel.invokeMethod<int>('requestTrackingAuthorization');
    } catch (e) {
      debugPrint('iOS ATT izin isteği atlandı: $e');
    }
  }

  Future<bool> isPrivacyOptionsRequired() async {
    if (!isSupported) return false;
    if (_checkPrivacyOptionsRequired != null) {
      return _checkPrivacyOptionsRequired();
    }
    if (!_consentAttempted) return false;
    try {
      final status = await ConsentInformation.instance
          .getPrivacyOptionsRequirementStatus()
          .timeout(
            const Duration(seconds: 2),
            onTimeout: () => PrivacyOptionsRequirementStatus.notRequired,
          );
      return status == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  Future<void> showPrivacyOptionsForm() async {
    if (!isSupported) return;
    if (_presentPrivacyOptionsForm != null) {
      await _presentPrivacyOptionsForm();
      return;
    }
    final completer = Completer<void>();
    try {
      ConsentForm.showPrivacyOptionsForm((FormError? formError) async {
        if (formError != null) {
          debugPrint(
            'UMP gizlilik tercihleri formu hatası: ${formError.message}',
          );
        }
        _canRequestAds = await _safeCanRequestAds();
        if (!completer.isCompleted) completer.complete();
      });
      await completer.future;
    } catch (e) {
      debugPrint('UMP gizlilik tercihleri istisnası: $e');
    }
  }

  Future<bool> _safeCanRequestAds() async {
    try {
      return await ConsentInformation.instance.canRequestAds();
    } catch (_) {
      return false;
    }
  }
}
