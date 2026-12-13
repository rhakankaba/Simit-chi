# Simit-chi — Yayın Rehberi (Android + iOS)

Paket kimliği (iki platformda aynı): `com.simitchi.app`

> Bu kimlik mağazaya ilk yüklemeden sonra değiştirilemez. Yüklemeden önce
> Google Play ve App Store'da müsait olduğunu doğrula.

## 1. Yayın öncesi kontrol listesi
- [x] AdMob hesabı; Android ve iOS uygulamaları `com.simitchi.app` ile kayıtlı.
- [x] `AndroidManifest.xml` içindeki `com.google.android.gms.ads.APPLICATION_ID` gerçek AdMob uygulama kimliği (`ca-app-pub-9526216170883067~3954517755`).
- [x] `ios/Runner/Info.plist` içindeki `GADApplicationIdentifier` gerçek AdMob uygulama kimliği (`ca-app-pub-9526216170883067~3762946069`).
- [x] Ödüllü ve geçiş (interstitial) reklam birimi kimlikleri (Android + iOS) `lib/core/app_config.dart` içinde tanımlı (debug modda yine Google test kimlikleri kullanılır).
- [ ] Herkese açık gizlilik politikası URL'si (TR + EN).
- [ ] Gemini TTS ses lisansı/şartları kontrol edildi (https://ai.google.dev/terms).
- [ ] Gerçek cihazda test: en az bir düşük seviye Android, bir iPhone.
- [x] `flutter analyze` ve `flutter test` temiz.
- [ ] İkon, ekran görüntüleri, açıklama metinleri, yaş derecelendirmesi anketi.
- [ ] Mağaza veri güvenliği / App Privacy formları reklam SDK'sına göre dolduruldu.

## 2. Derleme değerleri (`--dart-define`)
Reklam birimi kimlikleri `lib/core/app_config.dart` içine varsayılan olarak işlenmiştir (isteğe bağlı `--dart-define` ile değiştirilebilir). Release derlemede yalnızca `PRIVACY_POLICY_URL` vermeniz yeterlidir.

| Anahtar | Varsayılan / Anlamı |
|---|---|
| `ADMOB_ANDROID_REWARDED_ID` | `ca-app-pub-9526216170883067/9851897605` (Android ödüllü) |
| `ADMOB_IOS_REWARDED_ID` | `ca-app-pub-9526216170883067/9740537761` (iOS ödüllü) |
| `ADMOB_ANDROID_INTERSTITIAL_ID` | `ca-app-pub-9526216170883067/8632129368` (Android geçiş — 3 galibiyet, min 150 sn, Anıtkabir'de kapalı) |
| `ADMOB_IOS_INTERSTITIAL_ID` | `ca-app-pub-9526216170883067/4062328966` (iOS geçiş — 3 galibiyet, min 150 sn, Anıtkabir'de kapalı) |
| `PRIVACY_POLICY_URL` | Gizlilik politikası adresi (`https://...`) |

## 3. Android
1. Google Play Console hesabı aç (tek seferlik ücret).
2. Keystore üret ve **yedekle** (kaybedersen güncelleme yapamazsın):
   ```
   keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
3. `android/key.properties.example` dosyasını `android/key.properties` olarak kopyala ve `storePassword`, `keyPassword`, `keyAlias`, `storeFile` alanlarını doldur. Bu dosyayı ve `.jks` dosyasını depoya EKLEME.
4. Paketi derle:
   ```
   flutter build appbundle --release ^
     --dart-define=PRIVACY_POLICY_URL=https://ornek.com/gizlilik
   ```
   Çıktı: `build/app/outputs/bundle/release/app-release.aab`
5. Play Console'da kapalı test kanalına yükle, Play App Signing'i aç.
   Yeni kişisel hesaplarda yayın öncesi kapalı test şartı olabilir; güncel kuralı Play Console'da doğrula.
6. Formlar: veri güvenliği, reklam beyanı, içerik derecelendirmesi, hedef kitle
   ("çocuklara yönelik" seçmek reklam politikalarını sertleştirir).

## 4. iOS (Mac + Xcode gerekir)
1. Apple Developer Program üyeliği (yıllık ücret).
2. App Store Connect'te `com.simitchi.app` ile uygulama kaydı oluştur.
3. Xcode'da `ios/Runner.xcworkspace` aç; Signing & Capabilities altında takımını seç.
4. Derle:
   ```
   flutter build ipa --release \
     --dart-define=PRIVACY_POLICY_URL=https://ornek.com/gizlilik
   ```
5. Xcode Organizer veya Transporter ile TestFlight'a yükle, sonra incelemeye gönder.
6. `NSUserTrackingUsageDescription` mevcut. App Privacy formunu doldur.

## 5. Sürüm yönetimi
`pubspec.yaml` içindeki `version: 1.0.0+1` — `+N` her yüklemede artmalı.

## 6. Bilinen eksikler (yayın öncesi)
- `assets/images/postcards/` içinde Vapur kartpostal PNG'leri yok; oyun yedek çizim gösteriyor.
- Gerçek cihaz ve gerçek kullanıcı testi yapılmadı.
- Android/iOS release derlemeleri bu ortamda denenmedi.

## 7. Web
`flutter build web --release` çıktısı `build/web` içindedir. Yerel önizleme
(`localhost`) bölümleri açık tutar; gerçek alan adında normal ilerleme geçerlidir.
