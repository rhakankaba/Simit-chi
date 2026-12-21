import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:simit_chi/core/app_config.dart';
import 'package:simit_chi/data/asker_ugurlama_level_catalog.dart';
import 'package:simit_chi/data/level_catalog.dart';
import 'package:simit_chi/data/mahalle_maci_level_catalog.dart';
import 'package:simit_chi/data/repositories/progress_repository.dart';
import 'package:simit_chi/data/services/asker_ugurlama_audio_service.dart';
import 'package:simit_chi/data/services/interstitial_ad_service.dart';
import 'package:simit_chi/data/services/mahalle_maci_audio_service.dart';
import 'package:simit_chi/data/services/menu_music_service.dart';
import 'package:simit_chi/data/vapur_level_catalog.dart';
import 'package:simit_chi/domain/mechanics/throw_mechanics.dart';
import 'package:simit_chi/domain/models/asker_ugurlama_models.dart';
import 'package:simit_chi/domain/models/vapur_models.dart';
import 'package:simit_chi/ui/features/game/view_models/game_view_model.dart';
import 'package:simit_chi/ui/core/scenery_picture_cache.dart';
import 'package:simit_chi/ui/features/anitkabir/view_models/anitkabir_view_model.dart';
import 'package:simit_chi/ui/features/asker_ugurlama/view_models/asker_ugurlama_view_model.dart';
import 'package:simit_chi/ui/features/asker_ugurlama/views/asker_ugurlama_game_screen.dart';
import 'package:simit_chi/ui/features/game/views/game_screen.dart';
import 'package:simit_chi/ui/features/home/views/home_screen.dart';
import 'package:simit_chi/ui/features/mahalle_maci/view_models/mahalle_maci_view_model.dart';
import 'package:simit_chi/ui/features/splash/views/username_setup_screen.dart';
import 'package:simit_chi/ui/features/vapur/view_models/vapur_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'SceneryPictureCache iki sahneyi birlikte canli tutar, en eskiyi atar',
    () {
      final cache = SceneryPictureCache(maxEntries: 3);
      void rec(ui.Canvas c) =>
          c.drawRect(const ui.Rect.fromLTWH(0, 0, 4, 4), ui.Paint());
      final a = cache.getOrBuild('a', rec);
      final b = cache.getOrBuild('b', rec);
      expect(identical(cache.getOrBuild('a', rec), a), isTrue);
      expect(a.debugDisposed, isFalse);
      expect(b.debugDisposed, isFalse);
      cache.getOrBuild('c', rec);
      cache.getOrBuild('d', rec);
      expect(b.debugDisposed, isTrue);
      expect(a.debugDisposed, isFalse);
    },
  );

  test('Mahalle Maci restartLevel ipucu penceresini temizler', () {
    final vm = MahalleMaciViewModel(
      level: MahalleMaciLevelCatalog.levels.first,
      audioPlayer: _NoopMahalleAudio(),
      random: Random(1),
      enableHaptics: false,
    );
    vm.startLevel();
    vm.restartLevel();
    expect(vm.activeTip, isNull);
    vm.dispose();
  });

  test('AdPolicy ve InterstitialAdGate 3 galibiyet + 150 sn soguma kuralini uygular', () async {
    expect(AdPolicy.levelsPerInterstitial, 3);
    expect(AdPolicy.minSecondsBetweenInterstitials, 150);
    expect(AdPolicy.rewardedRevivesPerLevel, 1);

    expect(
      AppConfig.androidReleaseRewardedUnitId,
      'ca-app-pub-9526216170883067/9851897605',
    );
    expect(
      AppConfig.iosReleaseRewardedUnitId,
      'ca-app-pub-9526216170883067/9740537761',
    );
    expect(
      AppConfig.androidReleaseInterstitialUnitId,
      'ca-app-pub-9526216170883067/8632129368',
    );
    expect(
      AppConfig.iosReleaseInterstitialUnitId,
      'ca-app-pub-9526216170883067/4062328966',
    );

    var clock = DateTime(2026, 12, 9, 12, 0, 0);
    final gate = InterstitialAdGate.forTest(now: () => clock);

    gate.recordWin();
    expect(gate.isDue, isFalse);
    gate.recordWin();
    expect(gate.isDue, isFalse);
    gate.recordWin();
    expect(gate.isDue, isTrue);

    // Reklam yuklu degilken oyuncu bekletilmez ve sayac korunur (>= 3)
    await gate.onLevelCompleted();
    expect(gate.winsSinceAd, greaterThanOrEqualTo(3));

    // Gosterim sonrasi sayac sifirlanir ve 150 sn soguma baslar
    gate.markShownForTest();
    expect(gate.winsSinceAd, 0);
    expect(gate.isDue, isFalse);

    // 149 sn icinde 3 galibiyette bile erken reklam cikmaz
    clock = clock.add(const Duration(seconds: 149));
    gate.recordWin();
    gate.recordWin();
    gate.recordWin();
    expect(gate.isDue, isFalse);

    // 150. saniyede tekrar uygun hale gelir
    clock = clock.add(const Duration(seconds: 1));
    expect(gate.isDue, isTrue);
  });

  test('AskerUgurlamaViewModel restartLevel ipucunu temizler ve otobusu sabit tutar', () {
    final vm = AskerUgurlamaViewModel(
      level: AskerUgurlamaLevelCatalog.levels.first,
      audioPlayer: _NoopAskerAudio(),
      random: Random(7),
      enableHaptics: false,
    );
    vm.startLevel();
    vm.restartLevel();
    expect(vm.activeTip, isNull);
    expect(vm.bus.x, AskerUgurlamaLayout.parkedBusX);
    vm.dispose();
  });

  test(
    'Vapur PassingFerryEvent diger bolumlerle ayni 3 sn sure ve nisangah/guc salinimi uretir',
    () {
      final ferry = PassingFerryEvent(fromRight: true);
      expect(ferry.warningDuration, 0.8);
      expect(ferry.wakeDuration, 3.0);
      expect(ferry.isWarning, isTrue);
      expect(ferry.wakeStrength, 0.0);
      expect(ferry.aimWobbleRadians, 0.0);
      expect(ferry.chargeWobbleDelta, 0.0);

      var maxAim = 0.0;
      var maxCharge = 0.0;
      for (var t = 0.85; t <= 3.75; t += 0.05) {
        ferry.elapsed = t;
        expect(ferry.isWaking, isTrue);
        if (ferry.aimWobbleRadians.abs() > maxAim) {
          maxAim = ferry.aimWobbleRadians.abs();
        }
        if (ferry.chargeWobbleDelta.abs() > maxCharge) {
          maxCharge = ferry.chargeWobbleDelta.abs();
        }
      }
      expect(maxAim, greaterThan(0.25));
      expect(maxCharge, greaterThan(0.09));

      ferry.elapsed = 3.9;
      expect(ferry.isWaking, isFalse);
      expect(ferry.aimWobbleRadians, 0.0);
      expect(ferry.chargeWobbleDelta, 0.0);
    },
  );

  test('VapurViewModel hemen dispose edilirse asenkron album yuklemesi hata vermez', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = ProgressRepository();
    final vm = VapurViewModel(
      level: VapurLevelCatalog.byNumber(1),
      progressRepository: repo,
      enableHaptics: false,
      initialSoundEnabled: false,
    );
    vm.dispose();
    await Future<void>.delayed(Duration.zero);
  });

  testWidgets(
    'Dar ekran (320x568) ve 1.2x yazi olceginde GameScreen, AskerUgurlama ve HomeScreen tasmaz',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      Widget wrapNarrow(Widget child) {
        return MaterialApp(
          builder: (context, inner) {
            final mq = MediaQuery.of(context);
            return MediaQuery(
              data: mq.copyWith(textScaler: const TextScaler.linear(1.2)),
              child: inner ?? const SizedBox.shrink(),
            );
          },
          home: child,
        );
      }

      // 1. Bolum: Kiraathane (GameScreen)
      await tester.pumpWidget(
        wrapNarrow(
          GameScreen(
            level: LevelCatalog.byNumber(1),
            progressRepository: repo,
            initialAimAssist: true,
            initialSoundEnabled: false,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      // 10. Bolum: Asker Ugurlamasi
      await tester.pumpWidget(
        wrapNarrow(
          AskerUgurlamaGameScreen(
            level: AskerUgurlamaLevelCatalog.levels.first,
            progressRepository: repo,
            initialAimAssist: true,
            initialSoundEnabled: false,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      // Kullanici adi ekrani dar ekranda tasmaz
      await tester.pumpWidget(
        wrapNarrow(UsernameSetupScreen(progressRepository: repo)),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('username_input_field')), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Ana Ekran: Kiraathane aciklamasi ve tasmayan kartlar
      await repo.setPlayerUsername('BoğazSimitçisi');
      await tester.pumpWidget(wrapNarrow(HomeScreen(progressRepository: repo)));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.text('Hoş geldin, BoğazSimitçisi!'), findsOneWidget);
      expect(
        find.text(
          'Çay soğumadan masalardaki müdavimlere sıcak simit yetiştir! (10 Bölüm)',
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // Ticker, controller ve UMP zaman asimi temizligi
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 7));
      expect(tester.takeException(), isNull);
    },
  );

  test(
    'Kullanici adi yalnizca 1 kez kaydedilir ve Anitkabir vedasinda gorunur',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      await repo.setPlayerUsername('Emre');
      await repo.setPlayerUsername('BaskaAd');
      expect(await repo.getPlayerUsername(), 'Emre');

      expect(
        AnitkabirViewModel.farewellMessageFor('Emre'),
        'Yolun açık olsun Emre. Oynadığın için teşekkürler!',
      );
      expect(
        AnitkabirViewModel.farewellMessageFor(''),
        'Yolun açık olsun simitçi. Oynadığın için teşekkürler!',
      );
    },
  );

  test(
    'Menu muzigi dosyasi mevcut, bolume girince durur ve sessiz butonuyla kesilir',
    () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      final file = File('assets/${MenuMusicService.assetPath}');
      expect(file.existsSync(), isTrue);
      expect(file.lengthSync(), greaterThan(1000000));

      final music = MenuMusicService.instance;
      music.resetStateForTest();
      await music.ensurePlaying();
      expect(music.isPlaying, isTrue);

      // Oyuncu bolume girdiginde muzik aninda kapanir
      await music.enterGameplay();
      expect(music.isInGameplay, isTrue);
      expect(music.shouldPlay, isFalse);
      expect(music.isPlaying, isFalse);

      // Sonraki seviyeye geciste (pushReplacement) arada acilmaz
      await music.enterGameplay();
      await music.exitGameplay();
      expect(music.isInGameplay, isTrue);
      expect(music.isPlaying, isFalse);

      // Menuye donunce tekrar baslar
      await music.exitGameplay();
      expect(music.isInGameplay, isFalse);
      expect(music.isPlaying, isTrue);

      // Menudeki sessize alma butonu muzigi keser ve kaydeder
      await repo.setMenuMusicEnabled(false);
      expect(await repo.getMenuMusicEnabled(), isFalse);
      expect(music.isEnabled, isFalse);
      expect(music.isPlaying, isFalse);

      await repo.setMenuMusicEnabled(true);
      expect(music.isEnabled, isTrue);
      expect(music.isPlaying, isTrue);
      music.resetStateForTest();
    },
  );

  test(
    'RelativeAimController alt bolgede sicramadan baslar ve saga/sola dengeli kayar',
    () {
      final aim = RelativeAimController();

      // Sag alt basparmak bolgesine basildiginda tam karsidan (-pi/2) baslar
      final start = aim.onDown(const Offset(300, 580));
      expect(aim.isThumbDragActive, isTrue);
      expect(start, closeTo(-pi / 2, 0.0001));

      // Parmağı sola kaydırınca açı sola, sağa kaydırınca sağa doğrusal ve yumuşak döner
      final left = aim.onMove(const Offset(240, 580));
      final right = aim.onMove(const Offset(360, 580));
      expect(left, lessThan(start));
      expect(right, greaterThan(start));
      expect((start - left).abs(), closeTo((right - start).abs(), 0.0001));

      // Yukaridaki hedefe dogrudan basildiginda klasik hedefe nisan korunur
      final direct = aim.onDown(const Offset(100, 300));
      expect(aim.isThumbDragActive, isFalse);
      expect(
        direct,
        closeTo(SharedThrowMechanics.computeAimAngle(const Offset(100, 300)), 0.0001),
      );
    },
  );

  test(
    'Vapur rakip cift ile oyuncu simidi ayni anda martiya ulasinca kilitlenmez',
    () {
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(5),
        random: Random(42),
        enableHaptics: false,
        enableMechanicTutorials: false,
      );
      vm.startLevel();

      // Rakip ciftin atis asamasina (throwing) gecmesini bekle
      for (var i = 0; i < 600 && vm.rivalCouple.phase != RivalCouplePhase.throwing; i++) {
        for (final g in vm.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.rivalCouple.phase, RivalCouplePhase.throwing);
      final target = vm.seagulls.firstWhere((g) => g.targetedByCouple);

      // Oyuncu da ayni martiya simit atsin -> 2 simit (cift + oyuncu) ayni anda havada!
      vm.onPointerDown(target.position);
      for (var i = 0; i < 160 && vm.lockedSeagull?.id != target.id; i++) {
        vm.onPointerMove(target.position);
        vm.tick(0.01);
      }
      vm.onPointerUp();

      // Iki simit de inene kadar ilerlet: RangeError / kilitlenme olmamali!
      for (var i = 0; i < 80; i++) {
        vm.tick(0.03);
      }
      expect(vm.phase, GamePhase.playing);
      expect(vm.simits, isEmpty);
      expect(vm.rivalCouple.phase, isNot(RivalCouplePhase.throwing));
      vm.dispose();
    },
  );
}

class _NoopMahalleAudio implements MahalleMaciAudioPlayer {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _NoopAskerAudio implements AskerUgurlamaAudioPlayer {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
