import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Firebase Core & Google Analytics başlatıcısı (iOS + Android).
/// Masaüstü, web ve test ortamlarında sessizce atlanır; uygulamayı asla bloklamaz.
class AnalyticsService {
  AnalyticsService._();

  static final AnalyticsService instance = AnalyticsService._();

  bool _initialized = false;
  FirebaseAnalytics? _analytics;

  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> initializeIfSupported() async {
    if (_initialized || !isSupported) return;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      _analytics = FirebaseAnalytics.instance;
      _initialized = true;
      unawaited(_analytics?.logAppOpen());
    } catch (e) {
      debugPrint('Firebase Analytics başlatılamadı: $e');
    }
  }

  Future<void> logLevelVictory({
    required int levelNumber,
    required int earnedStars,
  }) async {
    if (!_initialized || _analytics == null) return;
    try {
      await _analytics!.logEvent(
        name: 'level_victory',
        parameters: {'level_number': levelNumber, 'earned_stars': earnedStars},
      );
    } catch (_) {
      // Analitik hatası oyunu etkilemez.
    }
  }
}
