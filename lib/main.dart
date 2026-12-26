import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/repositories/progress_repository.dart';
import 'data/services/analytics_service.dart';
import 'data/services/interstitial_ad_service.dart';
import 'data/services/menu_music_service.dart';
import 'data/services/rewarded_ad_service.dart';
import 'data/services/sprite_cache.dart';
import 'ui/core/theme.dart';
import 'ui/features/splash/views/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(AnalyticsService.instance.initializeIfSupported());
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  // Mobil cihazlarda (Android/iOS) ortam sesi, efektler ve sesli repliklerin
  // eşzamanlı çalabilmesi için küresel ses bağlamını ayarla.
  // Not: iOS `ambient` kategorisi zaten sessiz anahtarına uyar ve diğer seslerle karışır;
  // `mixWithOthers` eklemek `audioplayers` assert hatasına yol açtığı için verilmez.
  if (!kIsWeb) {
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
    } catch (e, st) {
      debugPrint('AudioContext ayarlanamadı: $e\n$st');
    }
  }

  await SpriteCache.instance.preloadAll();
  final progressRepository = ProgressRepository();
  runApp(SimitChiApp(progressRepository: progressRepository));
}

class SimitChiApp extends StatefulWidget {
  const SimitChiApp({
    super.key,
    required this.progressRepository,
    this.initializeAdsOnFirstFrame = true,
  });

  final ProgressRepository progressRepository;
  final bool initializeAdsOnFirstFrame;

  @override
  State<SimitChiApp> createState() => _SimitChiAppState();
}

class _SimitChiAppState extends State<SimitChiApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(
      widget.progressRepository.getMenuMusicEnabled().then(
        (enabled) => MenuMusicService.instance.setEnabled(enabled),
      ),
    );
    // Reklam onay formu (UMP) ve SDK başlatması ilk kare çizildikten sonra tetiklenir.
    if (widget.initializeAdsOnFirstFrame) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(
          GoogleRewardedAdService.initializeSdkIfSupported().then(
            (_) => InterstitialAdGate.instance.preload(),
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(MenuMusicService.instance.onAppBackgrounded());
    } else if (state == AppLifecycleState.resumed) {
      unawaited(MenuMusicService.instance.onAppResumed());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        unawaited(MenuMusicService.instance.ensurePlaying());
      },
      child: MaterialApp(
        title: 'Simit-chi',
        debugShowCheckedModeBanner: false,
        theme: KiraathaneTheme.themeData,
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: mq.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.20,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: SplashScreen(progressRepository: widget.progressRepository),
      ),
    );
  }
}
