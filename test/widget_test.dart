import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:simit_chi/data/altin_gunu_level_catalog.dart';
import 'package:simit_chi/data/altin_gunu_voice_lines.dart';
import 'package:simit_chi/data/asker_ugurlama_level_catalog.dart';
import 'package:simit_chi/data/asker_ugurlama_voice_lines.dart';
import 'package:simit_chi/data/bayram_level_catalog.dart';
import 'package:simit_chi/data/bayram_voice_lines.dart';
import 'package:simit_chi/data/dugun_level_catalog.dart';
import 'package:simit_chi/data/dugun_voice_lines.dart';
import 'package:simit_chi/data/hamam_level_catalog.dart';
import 'package:simit_chi/data/level_catalog.dart';
import 'package:simit_chi/data/mahalle_maci_level_catalog.dart';
import 'package:simit_chi/data/mahalle_maci_voice_lines.dart';
import 'package:simit_chi/data/pazar_level_catalog.dart';
import 'package:simit_chi/data/piknik_level_catalog.dart';
import 'package:simit_chi/data/piknik_voice_lines.dart';
import 'package:simit_chi/data/repositories/progress_repository.dart';
import 'package:simit_chi/data/services/ad_consent_service.dart';
import 'package:simit_chi/data/services/altin_gunu_audio_service.dart';
import 'package:simit_chi/data/services/anitkabir_audio_service.dart';
import 'package:simit_chi/data/services/asker_ugurlama_audio_service.dart';
import 'package:simit_chi/data/services/bayram_audio_service.dart';
import 'package:simit_chi/data/services/dugun_audio_service.dart';
import 'package:simit_chi/data/services/hamam_audio_service.dart';
import 'package:simit_chi/data/services/mahalle_maci_audio_service.dart';
import 'package:simit_chi/data/services/pazar_audio_service.dart';
import 'package:simit_chi/data/services/piknik_audio_service.dart';
import 'package:simit_chi/data/services/rewarded_ad_service.dart';
import 'package:simit_chi/data/services/score_share_service.dart';
import 'package:simit_chi/data/services/sfx_audio_service.dart';
import 'package:simit_chi/data/services/sprite_cache.dart';
import 'package:simit_chi/data/services/vapur_audio_service.dart';
import 'package:simit_chi/data/services/voice_audio_service.dart';
import 'package:simit_chi/data/vapur_level_catalog.dart';
import 'package:simit_chi/domain/mechanics/throw_mechanics.dart';
import 'package:simit_chi/domain/models/altin_gunu_models.dart';
import 'package:simit_chi/domain/models/anitkabir_models.dart';
import 'package:simit_chi/domain/models/asker_ugurlama_models.dart';
import 'package:simit_chi/domain/models/bayram_models.dart';
import 'package:simit_chi/domain/models/cosmetics.dart';
import 'package:simit_chi/domain/models/daily_quest.dart';
import 'package:simit_chi/domain/models/dugun_models.dart';
import 'package:simit_chi/domain/models/hamam_models.dart';
import 'package:simit_chi/domain/models/mahalle_maci_models.dart';
import 'package:simit_chi/domain/models/pazar_models.dart';
import 'package:simit_chi/domain/models/piknik_models.dart';
import 'package:simit_chi/domain/models/seat_slot.dart';
import 'package:simit_chi/domain/models/uncle_archetype.dart';
import 'package:simit_chi/domain/models/vapur_models.dart';
import 'package:simit_chi/domain/models/vapur_rewards.dart';
import 'package:simit_chi/main.dart';
import 'package:simit_chi/ui/core/obstacle_alert_banner_painter.dart';
import 'package:simit_chi/ui/core/simitci_2d_painter.dart';
import 'package:simit_chi/ui/core/single_touch_arena.dart';
import 'package:simit_chi/ui/features/anitkabir/view_models/anitkabir_view_model.dart';
import 'package:simit_chi/ui/features/anitkabir/views/anitkabir_game_screen.dart';
import 'package:simit_chi/ui/features/game/view_models/game_view_model.dart';
import 'package:simit_chi/ui/features/home/views/home_screen.dart';
import 'package:simit_chi/ui/features/levels/views/level_select_screen.dart';
import 'package:simit_chi/ui/features/shop/views/cosmetics_screen.dart';
import 'package:simit_chi/ui/features/splash/views/intro_screen.dart';
import 'package:flutter/material.dart';
import 'package:simit_chi/ui/features/altin_gunu/view_models/altin_gunu_view_model.dart';
import 'package:simit_chi/ui/features/altin_gunu/views/altin_gunu_painter.dart';
import 'package:simit_chi/ui/features/asker_ugurlama/view_models/asker_ugurlama_view_model.dart';
import 'package:simit_chi/ui/features/asker_ugurlama/views/asker_ugurlama_painter.dart';
import 'package:simit_chi/ui/features/bayram/view_models/bayram_view_model.dart';
import 'package:simit_chi/ui/features/bayram/views/bayram_painter.dart';
import 'package:simit_chi/ui/features/dugun/view_models/dugun_view_model.dart';
import 'package:simit_chi/ui/features/dugun/views/dugun_painter.dart';
import 'package:simit_chi/ui/features/hamam/view_models/hamam_view_model.dart';
import 'package:simit_chi/ui/features/mahalle_maci/view_models/mahalle_maci_view_model.dart';
import 'package:simit_chi/ui/features/mahalle_maci/views/mahalle_maci_painter.dart';
import 'package:simit_chi/ui/features/pazar/view_models/pazar_view_model.dart';
import 'package:simit_chi/ui/features/piknik/view_models/piknik_view_model.dart';
import 'package:simit_chi/ui/features/piknik/views/piknik_painter.dart';
import 'package:simit_chi/ui/features/vapur/view_models/vapur_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAnitkabirAudio implements AnitkabirAudioPlayer {
  @override
  bool enabled = true;
  int throwCalls = 0;
  int hitCalls = 0;
  int shareCalls = 0;
  int ambienceStartCalls = 0;
  int ambienceStopCalls = 0;

  @override
  void playGentleThrow() => throwCalls++;
  @override
  void playHayriHitLine() => hitCalls++;
  @override
  void playHayriShareLine() => shareCalls++;
  @override
  void startAmbienceAndMusic() => ambienceStartCalls++;
  @override
  void stopAmbienceAndMusic() => ambienceStopCalls++;
  @override
  Future<void> dispose() async {}
}

class _FakeHamamAudio implements HamamAudioPlayer {
  @override
  bool enabled = true;
  int throwCalls = 0;
  int tasCalls = 0;
  int nalinCalls = 0;
  int soapCalls = 0;
  int pestemalCalls = 0;
  int splashCalls = 0;
  int destuurCalls = 0;
  int agasiCalls = 0;
  int thanksCalls = 0;
  int missCalls = 0;
  final List<String> playedThanksAssets = [];
  final List<String> playedMissAssets = [];

  @override
  void playThrow() => throwCalls++;
  @override
  void playTasSplash() => tasCalls++;
  @override
  void playNalinClack() => nalinCalls++;
  @override
  void playSoapSlip() => soapCalls++;
  @override
  void playPestemalSlap() => pestemalCalls++;
  @override
  void playSimitSplash() => splashCalls++;
  @override
  void playTellakDestuur() => destuurCalls++;
  @override
  void playAgasiBereket() => agasiCalls++;
  @override
  void playBatherThanks([String? assetPath]) {
    thanksCalls++;
    if (assetPath != null) playedThanksAssets.add(assetPath);
  }

  @override
  void playBatherMiss([String? assetPath]) {
    missCalls++;
    if (assetPath != null) playedMissAssets.add(assetPath);
  }
  @override
  void startWaterAmbience() {}
  @override
  void stopWaterAmbience() {}
  @override
  Future<void> dispose() async {}
}

class _FakePazarAudio implements PazarAudioPlayer {
  @override
  bool enabled = true;
  int throwCalls = 0;
  int whistleCalls = 0;
  int windCalls = 0;
  int vendorCalls = 0;
  int vendorThanksCalls = 0;
  int thanksCalls = 0;
  int missCalls = 0;
  int shooCalls = 0;
  int stealCalls = 0;
  int catMeowCalls = 0;

  @override
  void playThrow() => throwCalls++;
  @override
  void playZabitaWhistle() => whistleCalls++;
  @override
  void playWindGust() => windCalls++;
  @override
  void playVendorShout([String? assetPath]) => vendorCalls++;
  @override
  void playVendorThanks([String? assetPath]) => vendorThanksCalls++;
  @override
  void playTeyzeThanks([String? assetPath]) => thanksCalls++;
  @override
  void playMissReaction([String? assetPath]) => missCalls++;
  @override
  void playStreetKidShoo() => shooCalls++;
  @override
  void playStreetKidSteal() => stealCalls++;
  @override
  void playCatMeow() => catMeowCalls++;
  @override
  void startMarketAmbience() {}
  @override
  void stopMarketAmbience() {}
  @override
  Future<void> dispose() async {}
}

class _FakeVapurAudio implements VapurAudioPlayer {
  @override
  bool enabled = true;
  int noRomanceCalls = 0;
  int rodCalls = 0;
  int seagullCalls = 0;
  int ferryHornCalls = 0;
  int deckCayciCalls = 0;
  int musicianCalls = 0;
  int catMeowCalls = 0;
  final List<String> playedPassengerAssets = [];
  final List<String> playedAdvisorAssets = [];

  @override
  void playFerryHorn() => ferryHornCalls++;
  @override
  void playFishingReel() => rodCalls++;
  @override
  void playNoRomanceLine() => noRomanceCalls++;
  @override
  void playAdvisorTip(String assetPath) => playedAdvisorAssets.add(assetPath);
  @override
  void playDeckCayci([String? assetPath]) => deckCayciCalls++;
  @override
  void playMusicianRiff() => musicianCalls++;
  @override
  void playCatMeow() => catMeowCalls++;
  @override
  void playPassengerCheer([String? assetPath]) {
    playedPassengerAssets.add(assetPath ?? VapurAudioService.passengerCheerAsset);
  }
  @override
  void playSeagull() => seagullCalls++;
  @override
  void playTazeSimit([String? assetPath]) {}
  @override
  void playThrow() {}
  @override
  void startWavesAmbience() {}
  @override
  void stopWavesAmbience() {}
  @override
  Future<void> dispose() async {}
}

class _FakeSfxPlayer implements GameSfxPlayer {
  @override
  bool enabled = true;

  int throwCalls = 0;
  int plateHitCalls = 0;
  int glassClinkCalls = 0;
  int ambienceStarts = 0;
  int ambienceStops = 0;

  @override
  void playThrow() => throwCalls++;

  @override
  void playPlateHit() => plateHitCalls++;

  @override
  void playGlassClink() => glassClinkCalls++;

  @override
  void startAmbience() => ambienceStarts++;

  @override
  void stopAmbience() => ambienceStops++;

  @override
  Future<void> dispose() async {}
}

class _FakeVoicePlayer implements UncleVoicePlayer {
  @override
  bool enabled = true;

  int hitCalls = 0;
  int missCalls = 0;
  int cayciCalls = 0;
  int stopAllCalls = 0;

  @override
  void stopAll() => stopAllCalls++;

  @override
  VoiceLine playRandomHit() {
    final line = VoiceAudioService.hitLines[hitCalls % VoiceAudioService.hitLines.length];
    hitCalls++;
    return line;
  }

  @override
  VoiceLine playRandomMiss() {
    final line = VoiceAudioService.missLines[missCalls % VoiceAudioService.missLines.length];
    missCalls++;
    return line;
  }

  @override
  VoiceLine playCayciShout() {
    cayciCalls++;
    return VoiceAudioService.cayciLine;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  group('LevelCatalog progression', () {
    test('contains 10 levels progressing from 1 to 4 people per table', () {
      expect(LevelCatalog.levels.length, 10);
      expect(LevelCatalog.byNumber(1).maxPeoplePerTable, 1);
      expect(LevelCatalog.byNumber(4).maxPeoplePerTable, 2);
      expect(LevelCatalog.byNumber(6).maxPeoplePerTable, 3);
      expect(LevelCatalog.byNumber(8).maxPeoplePerTable, 4);
      expect(LevelCatalog.byNumber(10).maxPeoplePerTable, 4);
    });

    test('consecutive levels have different table layouts', () {
      for (var i = 1; i < LevelCatalog.levels.length; i++) {
        final prev = LevelCatalog.levels[i - 1].tables;
        final curr = LevelCatalog.levels[i].tables;
        final prevCoords = prev.map((t) => '${t.center.dx},${t.center.dy}').toList();
        final currCoords = curr.map((t) => '${t.center.dx},${t.center.dy}').toList();
        expect(currCoords, isNot(equals(prevCoords)));
      }
    });
  });

  group('GameViewModel mechanics', () {
    test('holding longer increases simit throw distance', () {
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(1),
        random: Random(42),
        enableHaptics: false,
      );
      vm.startLevel();
      vm.onPointerDown(const Offset(195, 300));
      final shortDist = vm.currentThrowDistance;

      for (var i = 0; i < 12; i++) {
        vm.tick(0.04);
      }
      final longDist = vm.currentThrowDistance;

      expect(longDist, greaterThan(shortDist + 100));
    });

    test('seat-based targeting feeds only the aimed uncle on a 4-person table', () {
      final level8 = LevelCatalog.byNumber(8); // 4-person central Okey table
      final vm = GameViewModel(
        level: level8,
        random: Random(7),
        enableHaptics: false,
      );
      vm.startLevel();

      // Ensure at least two seats on the 4-person table (table 0) are drinking
      final okeyTable = vm.tables.first;
      expect(okeyTable.maxSeats, 4);
      for (final seat in okeyTable.seats) {
        if (seat.status != SeatStatus.drinking) {
          seat.status = SeatStatus.drinking;
          seat.uncle = level8.allowedUncles.first;
          seat.teaMax = 12.0;
          seat.teaLeft = 12.0;
        }
      }

      final westSeat = okeyTable.seats.firstWhere((s) => s.side == SeatSide.west);
      final eastSeat = okeyTable.seats.firstWhere((s) => s.side == SeatSide.east);

      // Aim specifically at the West seat and charge until predicted landing hits West
      vm.onPointerDown(westSeat.seatCenter);
      var guard = 0;
      while (!identical(vm.lockedSeat, westSeat) && guard < 120) {
        vm.tick(0.01);
        guard++;
      }
      expect(identical(vm.lockedSeat, westSeat), isTrue);

      vm.onPointerUp();
      expect(vm.simits.length, 1);

      // Advance simulation until simit lands
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }

      expect(westSeat.status, SeatStatus.happy);
      expect(eastSeat.status, SeatStatus.drinking);
      expect(vm.servedCount, 1);
      expect(vm.score, greaterThan(0));
    });

    test('surviving shift duration wins level and awards stars', () {
      final level1 = LevelCatalog.byNumber(1);
      final vm = GameViewModel(
        level: level1,
        random: Random(1),
        enableHaptics: false,
      );
      vm.startLevel();

      // Keep resetting teas so no life is lost while simulating full shift
      final steps = (level1.shiftDurationSeconds / 0.05).ceil() + 5;
      for (var i = 0; i < steps && vm.phase == GamePhase.playing; i++) {
        for (final t in vm.tables) {
          for (final s in t.seats) {
            if (s.status == SeatStatus.drinking) {
              s.teaLeft = s.teaMax;
            }
          }
        }
        vm.tick(0.05);
      }

      expect(vm.phase, GamePhase.won);
      expect(vm.earnedStars, inInclusiveRange(1, 3));
    });

    test('letting 3 teas expire ends level in defeat', () {
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(1),
        random: Random(3),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1000 && vm.phase == GamePhase.playing; i++) {
        vm.tick(0.05);
      }

      expect(vm.phase, GamePhase.lost);
      expect(vm.lives, 0);
    });

    test('triggers elderly Turkish hit and miss voice lines and mute toggle', () {
      // Verify all 19 generated MP3 assets exist on disk (9 hit + 9 miss + 1 çaycı)
      expect(VoiceAudioService.hitLines.length, 9);
      expect(VoiceAudioService.missLines.length, 9);
      final allLines = [
        ...VoiceAudioService.hitLines,
        ...VoiceAudioService.missLines,
        VoiceAudioService.cayciLine,
      ];
      for (final line in allLines) {
        final file = File('assets/${line.assetPath}');
        expect(file.existsSync(), isTrue, reason: 'Missing ${file.path}');
        expect(file.lengthSync(), greaterThan(5000));
      }
      // Verify all 3 active SFX MP3 assets exist on disk (ambience loop removed per preference)
      for (final path in const [
        'assets/${SfxAudioService.throwAsset}',
        'assets/${SfxAudioService.plateHitAsset}',
        'assets/${SfxAudioService.glassClinkAsset}',
      ]) {
        final file = File(path);
        expect(file.existsSync(), isTrue, reason: 'Missing ${file.path}');
        expect(file.lengthSync(), greaterThan(3000));
      }
      // Verify branding icon/splash assets exist on disk and old splash/poster are removed
      for (final p in const [
        'assets/branding/app_icon.png',
        'assets/branding/app_icon_foreground.png',
        'assets/branding/splash_screen.jpg',
      ]) {
        expect(File(p).existsSync(), isTrue, reason: 'Missing $p');
      }
      expect(File('assets/branding/splash_logo.png').existsSync(), isFalse);
      expect(File('assets/branding/poster_gravur.png').existsSync(), isFalse);

      final fakeVoice = _FakeVoicePlayer();
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(1),
        voicePlayer: fakeVoice,
        random: Random(5),
        enableHaptics: false,
      );
      vm.startLevel();

      // 1. Trigger a hit on an active seat
      final activeSeat = vm.tables
          .expand((t) => t.seats)
          .firstWhere((s) => s.status == SeatStatus.drinking);
      vm.onPointerDown(activeSeat.seatCenter);
      var guard = 0;
      while (!identical(vm.lockedSeat, activeSeat) && guard < 140) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(fakeVoice.hitCalls, 1);
      expect(activeSeat.speech, VoiceAudioService.hitLines.first.text);

      // 2. Trigger a miss into empty floor space (wait past 0.4s throw cooldown first)
      for (var i = 0; i < 15; i++) {
        vm.tick(0.03);
      }
      vm.onPointerDown(const Offset(195, 520));
      vm.onPointerUp();
      for (var i = 0; i < 30; i++) {
        vm.tick(0.03);
      }
      expect(fakeVoice.missCalls, 1);

      // 3. Toggle mute
      expect(vm.soundEnabled, isTrue);
      vm.toggleSound();
      expect(vm.soundEnabled, isFalse);
      expect(fakeVoice.enabled, isFalse);
    });

    test('no fan gusts in levels 1-3; levels 4-10 warn 1.5s ahead and allow gust-compensated hits', () {
      for (final level in LevelCatalog.levels) {
        final vm = GameViewModel(
          level: level,
          random: Random(level.levelNumber),
          enableHaptics: false,
        );
        if (level.levelNumber <= 3) {
          expect(vm.scheduledGusts, isEmpty);
        } else {
          expect(vm.scheduledGusts.length, 2);
          expect(
            vm.scheduledGusts[0].triggerAtElapsed,
            lessThan(vm.scheduledGusts[1].triggerAtElapsed),
          );
          expect(
            vm.scheduledGusts[1].triggerAtElapsed,
            lessThan(level.shiftDurationSeconds),
          );
        }
      }

      // Level 4: verify 1.5s warning precedes gust and predictedLandingPoint accounts for gust drift
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(4),
        random: Random(11),
        enableHaptics: false,
      );
      vm.startLevel();

      var steps = 0;
      while (!vm.isFanGustWarning && steps < 600) {
        for (final t in vm.tables) {
          for (final s in t.seats) {
            if (s.status == SeatStatus.drinking) s.teaLeft = s.teaMax;
          }
        }
        vm.tick(0.05);
        steps++;
      }
      expect(vm.isFanGustWarning, isTrue);
      expect(vm.isFanGustActive, isFalse);

      // Advance until gust becomes active
      while (!vm.isFanGustActive && steps < 700) {
        for (final t in vm.tables) {
          for (final s in t.seats) {
            if (s.status == SeatStatus.drinking) s.teaLeft = s.teaMax;
          }
        }
        vm.tick(0.05);
        steps++;
      }
      expect(vm.isFanGustActive, isTrue);
      expect(vm.gustsTriggeredCount, 1);

      // Lead into the wind so predictedLandingPoint lands on the target seat and hits!
      final targetSeat = vm.tables
          .expand((t) => t.seats)
          .firstWhere((s) => s.status == SeatStatus.drinking);
      final leadOffsetX = -vm.gustDirection * GameViewModel.gustPushSpeedPerSecond * 0.5;
      vm.onPointerDown(Offset(targetSeat.seatCenter.dx + leadOffsetX, targetSeat.seatCenter.dy));
      var guard = 0;
      while (!identical(vm.lockedSeat, targetSeat) && guard < 150) {
        vm.tick(0.01);
        guard++;
      }
      expect(identical(vm.lockedSeat, targetSeat), isTrue);

      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(targetSeat.status, SeatStatus.happy);
      expect(vm.servedCount, 1);

      // Finish shift and confirm both gusts triggered
      for (var i = 0; i < 1400 && vm.phase == GamePhase.playing; i++) {
        for (final t in vm.tables) {
          for (final s in t.seats) {
            if (s.status == SeatStatus.drinking) s.teaLeft = s.teaMax;
          }
        }
        vm.tick(0.05);
      }
      expect(vm.phase, GamePhase.won);
      expect(vm.gustsTriggeredCount, 2);
    });

    test('tray stock (6 simits), 0.4s throw cooldown, 1.5s refill, and drag-below cancel', () {
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(1),
        random: Random(2),
        enableHaptics: false,
      );
      vm.startLevel();
      expect(vm.traySimits, 6);

      // Drag below Simitçi cancels throw without consuming simit
      vm.onPointerDown(const Offset(195, 400));
      vm.onPointerMove(const Offset(195, 660));
      expect(vm.isThrowCancelled, isTrue);
      vm.onPointerUp();
      expect(vm.simits, isEmpty);
      expect(vm.traySimits, 6);

      // Normal throw consumes 1 simit and activates 0.4s cooldown
      vm.onPointerDown(const Offset(195, 400));
      vm.onPointerUp();
      expect(vm.traySimits, 5);
      expect(vm.simits.length, 1);
      expect(vm.canThrowNow, isFalse);

      // Immediate second attempt during 0.4s cooldown is ignored
      vm.onPointerDown(const Offset(195, 400));
      expect(vm.isCharging, isFalse);

      // Wait 0.45s -> can throw again
      for (var i = 0; i < 15; i++) {
        vm.tick(0.03);
      }
      expect(vm.canThrowNow, isTrue);

      // Wait remaining ~1.1s (total > 1.5s) -> tray refills back to 6
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(vm.traySimits, 6);
    });

    test('moving cayci collects empty glasses and awards 2x score with CAYLAAAR shout', () {
      final fakeVoice = _FakeVoicePlayer();
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(5),
        voicePlayer: fakeVoice,
        random: Random(9),
        enableHaptics: false,
      );
      vm.startLevel();

      // 1. Place an empty glass on an empty seat and let Çaycı walk over to collect it
      final emptySeat = vm.tables
          .expand((t) => t.seats)
          .firstWhere((s) => s.status == SeatStatus.empty);
      emptySeat.hasEmptyGlass = true;
      emptySeat.respawnTimer = 99.0; // prevent respawn while testing collection

      var steps = 0;
      while (emptySeat.hasEmptyGlass && steps < 400) {
        for (final t in vm.tables) {
          for (final s in t.seats) {
            if (s.status == SeatStatus.drinking) s.teaLeft = s.teaMax;
          }
        }
        vm.tick(0.05);
        steps++;
      }
      expect(emptySeat.hasEmptyGlass, isFalse);
      expect(vm.cayci.totalCollectedGlasses, greaterThanOrEqualTo(1));

      // 2. Position Çaycı in open aisle and throw a simit right onto him
      vm.cayci.position = const Offset(195, 380);
      vm.cayci.targetPosition = const Offset(195, 380);
      vm.onPointerDown(const Offset(195, 380));
      var guard = 0;
      while (!vm.isLockedOnCayci && guard < 140) {
        vm.tick(0.01);
        guard++;
      }
      expect(vm.isLockedOnCayci, isTrue);

      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.cayci.position = const Offset(195, 380);
        vm.tick(0.03);
      }

      expect(vm.cayciHitsCount, 1);
      expect(vm.score, GameViewModel.cayciBasePoints * 2);
      expect(fakeVoice.cayciCalls, 1);
      expect(vm.cayci.speech, 'ÇAYLAAAR!!');
      expect(vm.cayci.simitsCaughtTowardsTea, 1);
      expect(vm.cayci.deliveringTeaToPlayer, isFalse);

      // 3. After cooldown, hit Çaycı a 2nd time -> delivers hot tea to player for +1 life!
      vm.cayci.hitCooldown = 0.0;
      vm.cayci.position = const Offset(195, 380);
      vm.cayci.targetPosition = const Offset(195, 380);
      final livesBefore = vm.lives;

      vm.onPointerDown(const Offset(195, 380));
      var guard2 = 0;
      while (!vm.isLockedOnCayci && guard2 < 140) {
        vm.tick(0.01);
        guard2++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        if (!vm.cayci.deliveringTeaToPlayer) {
          vm.cayci.position = const Offset(195, 380);
        }
        vm.tick(0.03);
      }

      expect(vm.cayciHitsCount, 2);
      expect(vm.cayci.deliveringTeaToPlayer, isTrue);

      // Let Çaycı run down to the player to deliver the tea
      var walkSteps = 0;
      while (vm.cayci.deliveringTeaToPlayer && walkSteps < 200) {
        for (final t in vm.tables) {
          for (final s in t.seats) {
            if (s.status == SeatStatus.drinking) s.teaLeft = s.teaMax;
          }
        }
        vm.tick(0.05);
        walkSteps++;
      }

      expect(vm.cayci.deliveringTeaToPlayer, isFalse);
      expect(vm.lives, livesBefore + 1);
    });

    test('separate SFX/ambience player triggers independently and level 1 tutorial dismisses on throw', () {
      final fakeVoice = _FakeVoicePlayer();
      final fakeSfx = _FakeSfxPlayer();
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(1),
        voicePlayer: fakeVoice,
        sfxPlayer: fakeSfx,
        initialShowTutorial: true,
        random: Random(6),
        enableHaptics: false,
      );

      expect(vm.showTutorial, isFalse); // Not playing yet
      vm.startLevel();
      expect(vm.showTutorial, isTrue);
      expect(fakeSfx.ambienceStarts, 1);

      // Aim and hit an active seat
      final seat = vm.tables
          .expand((t) => t.seats)
          .firstWhere((s) => s.status == SeatStatus.drinking);
      vm.onPointerDown(seat.seatCenter);
      var guard = 0;
      while (!identical(vm.lockedSeat, seat) && guard < 140) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      expect(vm.showTutorial, isFalse); // Dismissed automatically on first throw
      expect(fakeSfx.throwCalls, 1);

      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(fakeSfx.plateHitCalls, 1);
      expect(fakeVoice.hitCalls, 1);

      // Pause stops ambience, resume restarts it
      vm.pauseGame();
      expect(fakeSfx.ambienceStops, 1);
      vm.resumeGame();
      expect(fakeSfx.ambienceStarts, 2);
    });

    test('Kemal newspaper blocks simit and Hayri big gulp drains tea chunk', () {
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(3),
        random: Random(12),
        enableHaptics: false,
      );
      vm.startLevel();

      // Test Kemal Amca newspaper block
      final seat0 = vm.tables.first.seats.first;
      seat0.status = SeatStatus.drinking;
      seat0.uncle = UncleCatalog.kemal;
      seat0.teaMax = 12.0;
      seat0.teaLeft = 10.0;
      seat0.newspaperWarningTimer = 0.05;
      seat0.newspaperBlockTimer = 0.0;

      // Warning expires -> active newspaper block starts
      vm.tick(0.05);
      vm.tick(0.05);
      expect(seat0.isBlockingWithNewspaper, isTrue);

      // Aim and throw directly at Kemal while newspaper is raised -> blocked!
      vm.onPointerDown(seat0.seatCenter);
      var guard = 0;
      while (!identical(vm.lockedSeat, seat0) && guard < 150) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(seat0.status, SeatStatus.drinking);
      expect(vm.servedCount, 0);
      expect(vm.missedCount, 1);

      // Test Hayri Amca big gulp
      final seat1 = vm.tables[1].seats.first;
      seat1.status = SeatStatus.drinking;
      seat1.uncle = UncleCatalog.hayri;
      seat1.teaMax = 10.0;
      seat1.teaLeft = 9.0;
      seat1.specialBehaviorCooldown = 0.02;

      vm.tick(0.03);
      // Drained 0.03 normal + 2.2 (22% gulp) -> clearly below 7.0!
      expect(seat1.teaLeft, lessThan(7.0));
    });

    test('Endless mode scales waves and persists best score, cosmetics and daily quest', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      final vm = GameViewModel(
        level: LevelCatalog.endlessLevel,
        progressRepository: repo,
        random: Random(15),
        enableHaptics: false,
      );
      vm.startLevel();
      expect(vm.isEndless, isTrue);
      expect(vm.endlessWave, 1);

      // Advance 25s -> wave increases to 2 and does not end in victory
      for (var i = 0; i < 500; i++) {
        for (final t in vm.tables) {
          for (final s in t.seats) {
            if (s.status == SeatStatus.drinking) s.teaLeft = s.teaMax;
          }
        }
        vm.tick(0.05);
      }
      expect(vm.phase, GamePhase.playing);
      expect(vm.endlessWave, greaterThanOrEqualTo(2));

      // Verify Endless best score, cosmetics, and daily quest persistence
      expect(await repo.saveEndlessBestScore(1850), isTrue);
      expect(await repo.getEndlessBestScore(), 1850);

      const customLoadout = CosmeticLoadout(
        outfit: CosmeticsCatalog.masterGold,
        tray: CosmeticsCatalog.copperTray,
        decor: CosmeticsCatalog.winterStove,
      );
      await repo.saveCosmeticLoadout(customLoadout);
      final loaded = await repo.loadCosmeticLoadout();
      expect(loaded.outfit.id, CosmeticsCatalog.masterGold.id);
      expect(loaded.decor.hasStove, isTrue);

      final fixedDate = DateTime(2026, 12, 3);
      final q0 = await repo.loadDailyQuest(fixedDate);
      expect(q0.progress, 0);
      final q1 = await repo.recordDailyQuestProgress(
        servedDelta: 20,
        cayciHitsDelta: 3,
        bestCombo: 6,
        completedShift: true,
        now: fixedDate,
      );
      expect(q1.isCompleted, isTrue);
    });

    test('hudNotifier avoids per-frame rebuild notifications when HUD values are unchanged', () {
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(1),
        random: Random(4),
        enableHaptics: false,
      );
      vm.startLevel();

      var hudNotifications = 0;
      vm.hudNotifier.addListener(() => hudNotifications++);

      // 10 frames of 16ms = 0.16s: timer ceiling (40s) and all HUD values stay identical!
      for (var i = 0; i < 10; i++) {
        vm.tick(0.016);
      }
      expect(hudNotifications, 0);

      // Advance past 1 full second -> timer ticks from 40s to 39s -> notifies once!
      for (var i = 0; i < 65; i++) {
        vm.tick(0.016);
      }
      expect(hudNotifications, greaterThanOrEqualTo(1));
      expect(hudNotifications, lessThanOrEqualTo(2));
    });

    test('rewarded ad revive grants +1 life at most once per level attempt', () {
      final vm = GameViewModel(
        level: LevelCatalog.byNumber(5),
        random: Random(8),
        enableHaptics: false,
      );
      vm.startLevel();

      // Let 3 teas expire -> defeat
      for (var i = 0; i < 1000 && vm.phase == GamePhase.playing; i++) {
        vm.tick(0.05);
      }
      expect(vm.phase, GamePhase.lost);
      expect(vm.expiredTeaCount, 3);
      expect(vm.canUseRewardedRevive, isTrue);

      // 1st rewarded revive succeeds
      expect(vm.reviveWithRewardedLife(), isTrue);
      expect(vm.phase, GamePhase.playing);
      expect(vm.lives, 1);
      expect(vm.canUseRewardedRevive, isFalse);

      // Lose again -> expiredTeaCount is now 4 and revive is STILL available!
      for (var i = 0; i < 1000 && vm.phase == GamePhase.playing; i++) {
        vm.tick(0.05);
      }
      expect(vm.phase, GamePhase.lost);
      expect(vm.expiredTeaCount, 4);
      expect(vm.canUseRewardedRevive, isTrue);
      expect(vm.reviveWithRewardedLife(), isTrue);
      expect(vm.phase, GamePhase.playing);
      expect(vm.lives, 1);
    });

    test('SpriteCache generates consistent keys for uncle poses, tea levels, and cayci frames', () {
      expect(
        SpriteCache.uncleKey(
          uncleId: 'hayri',
          side: SeatSide.north,
          status: SeatStatus.drinking,
          urgent: false,
        ),
        'characters/hayri_front_drinking',
      );
      expect(
        SpriteCache.uncleKey(
          uncleId: 'kemal',
          side: SeatSide.east,
          status: SeatStatus.drinking,
          urgent: true,
        ),
        'characters/kemal_side_impatient',
      );
      expect(
        SpriteCache.uncleKey(
          uncleId: 'riza',
          side: SeatSide.south,
          status: SeatStatus.happy,
          urgent: false,
        ),
        'characters/riza_back_happy',
      );
      expect(SpriteCache.teaGlassKey(ratio: 0.9, empty: false), 'objects/tea_full');
      expect(SpriteCache.teaGlassKey(ratio: 0.4, empty: false), 'objects/tea_half');
      expect(SpriteCache.teaGlassKey(ratio: 0.0, empty: true), 'objects/tea_empty');
      expect(SpriteCache.cayciWalkKey(5), 'characters/cayci_walk_1');
      expect(SpriteCache.allExpectedKeys.length, greaterThanOrEqualTo(80));
    });
  });

  group('Kadıköy-Beşiktaş Vapur chapter (all 10 levels)', () {
    test('all 10 chapters are ready, unlock at 15 Kıraathane stars, and persist separately', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      // All 10 Vapur chapters are now active with strictly increasing Bosphorus progress
      expect(VapurLevelCatalog.levels.length, 10);
      expect(VapurLevelCatalog.levels.every((l) => l.isPilotReady), isTrue);
      for (var i = 1; i < VapurLevelCatalog.levels.length; i++) {
        expect(
          VapurLevelCatalog.levels[i].bosphorusProgress,
          greaterThan(VapurLevelCatalog.levels[i - 1].bosphorusProgress),
        );
      }
      expect(VapurLevelCatalog.byNumber(7).boatSwayStrength, greaterThan(0));
      expect(VapurLevelCatalog.byNumber(8).windStrength, greaterThan(0));
      expect(VapurLevelCatalog.byNumber(9).isSunset, isTrue);
      expect(
        VapurLevelCatalog.byNumber(10)
            .allowedSeagulls
            .any((g) => g.type == SeagullType.reis),
        isTrue,
      );

      // 15 stars from only 5 levels in Kıraathane -> STILL LOCKED (10/10 levels required!)
      for (var lv = 1; lv <= 5; lv++) {
        await repo.saveLevelResult(levelNumber: lv, stars: 3, score: 1000);
      }
      expect(await repo.getTotalStars(), 15);
      expect(await repo.isVapurChapterUnlocked(), isFalse);

      // Complete levels 6..10 with 1 star each -> 10/10 completed + 20 >= 15 stars -> unlocked!
      for (var lv = 6; lv <= 10; lv++) {
        await repo.saveLevelResult(levelNumber: lv, stars: 1, score: 400);
      }
      expect(await repo.isVapurChapterUnlocked(), isTrue);

      // Separate persistence: saving Vapur level 1 unlocks Vapur level 2 only
      // and does NOT affect Kıraathane level 1
      await repo.saveVapurLevelResult(levelNumber: 1, stars: 2, score: 650);
      final vapurProg = await repo.loadVapurProgress([1, 2, 3]);
      final kiraProg = await repo.loadAllProgress();
      expect(vapurProg[0].stars, 2);
      expect(vapurProg[0].bestScore, 650);
      expect(vapurProg[1].unlocked, isTrue);
      expect(vapurProg[2].unlocked, isFalse);
      expect(await repo.getVapurTotalStars(), 2);
      expect(kiraProg.first.stars, 3);
      expect(kiraProg.first.bestScore, 1000);
    });

    test('Level 5 Rival Couple: beating couple awards bonus & "Burda romantizme yer yok!"', () {
      final audio = _FakeVapurAudio();
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(5),
        enableHaptics: false,
      );
      vm.startLevel();

      // Advance until rival couple prepares to throw at a hearted seagull
      var steps = 0;
      while (vm.rivalCouple.phase != RivalCouplePhase.preparing && steps < 400) {
        for (final g in vm.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm.tick(0.05);
        steps++;
      }
      expect(vm.rivalCouple.phase, RivalCouplePhase.preparing);

      final hearted = vm.seagulls.firstWhere((g) => g.targetedByCouple);
      hearted.velocity = Offset.zero; // stabilize for deterministic test shot
      hearted.position = Offset(195, hearted.baseY);
      vm.seagulls.removeWhere((g) => !identical(g, hearted));

      vm.onPointerDown(hearted.targetShadowCenter);
      var guard = 0;
      while (!identical(vm.lockedSeagull, hearted) && guard < 180) {
        vm.tick(0.01);
        guard++;
      }
      expect(identical(vm.lockedSeagull, hearted), isTrue);

      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }

      expect(vm.coupleBeatsCount, 1);
      expect(vm.playerSpeech, 'Burda romantizme yer yok!');
      expect(audio.noRomanceCalls, 1);
      expect(vm.lives, 3);
    });

    test('Level 6 Fishing Rod 1.5s warning rescues on hit and loses 1 life on timeout', () {
      final audio = _FakeVapurAudio();
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(6),
        audioPlayer: audio,
        random: Random(6),
        enableHaptics: false,
      );
      vm.startLevel();

      // Advance until fishing rod warning appears
      var steps = 0;
      while (vm.activeRod == null && steps < 400) {
        for (final g in vm.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm.tick(0.05);
        steps++;
      }
      expect(vm.activeRod, isNotNull);
      expect(vm.activeRod!.phase, FishingRodPhase.warning);

      // Let 1.5s warning expire without feeding -> caught by amateur fisherman!
      for (var i = 0; i < 40 && vm.activeRod?.phase == FishingRodPhase.warning; i++) {
        for (final g in vm.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.lives, 2);
      expect(
        vm.banners.any((b) => b.text == 'Acemi bir balıkçı martı yakaladı!'),
        isTrue,
      );
    });

    test('Reis seagull requires 2 simits and Hırsız steals nearby simits', () {
      // Part 1: Reis requires 2 simits (tested cleanly on Level 1 with no thieves)
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(1),
        random: Random(9),
        enableHaptics: false,
      );
      vm.startLevel();
      vm.seagulls.clear();

      final reis = SeagullInstance(
        id: 901,
        archetype: SeagullCatalog.reis,
        position: const Offset(195, 340),
        velocity: Offset.zero,
        minX: 50,
        maxX: 340,
        baseY: 340,
        patienceMax: 15,
        patienceLeft: 15,
      );
      vm.seagulls.add(reis);

      // 1st simit -> still flying (1/2)
      vm.onPointerDown(reis.targetShadowCenter);
      var guard = 0;
      while (!identical(vm.lockedSeagull, reis) && guard < 150) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 35; i++) {
        vm.tick(0.03);
      }
      expect(reis.status, SeagullStatus.flying);
      expect(reis.simitsReceived, 1);

      // Keep only Reis so spawned birds don't intercept the 2nd test throw
      vm.seagulls.removeWhere((g) => !identical(g, reis));

      // 2nd simit -> fed!
      vm.onPointerDown(reis.targetShadowCenter);
      guard = 0;
      while (!identical(vm.lockedSeagull, reis) && guard < 150) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 35; i++) {
        vm.tick(0.03);
      }
      expect(reis.status, SeagullStatus.fed);
      expect(vm.servedCount, 1);

      // Part 2: Hırsız steals a simit aimed at another seagull nearby
      final vmThief = VapurViewModel(
        level: VapurLevelCatalog.byNumber(6),
        random: Random(10),
        enableHaptics: false,
      );
      vmThief.startLevel();
      vmThief.seagulls.clear();

      final targetGull = SeagullInstance(
        id: 902,
        archetype: SeagullCatalog.acemi,
        position: const Offset(195, 340),
        velocity: Offset.zero,
        minX: 50,
        maxX: 340,
        baseY: 340,
        patienceMax: 15,
        patienceLeft: 15,
      );
      final thiefGull = SeagullInstance(
        id: 903,
        archetype: SeagullCatalog.hirsiz,
        position: const Offset(245, 345),
        velocity: Offset.zero,
        minX: 50,
        maxX: 340,
        baseY: 345,
        patienceMax: 15,
        patienceLeft: 15,
      );
      vmThief.seagulls.addAll([targetGull, thiefGull]);

      vmThief.onPointerDown(targetGull.targetShadowCenter);
      guard = 0;
      while (!identical(vmThief.lockedSeagull, targetGull) && guard < 150) {
        vmThief.tick(0.01);
        guard++;
      }
      vmThief.onPointerUp();
      for (var i = 0; i < 35; i++) {
        vmThief.tick(0.03);
      }
      expect(vmThief.thiefStealsCount, 1);
      expect(targetGull.status, SeagullStatus.flying);
    });

    test('Rival Couple and Fishing Rod never overlap and keep >=3s gap', () {
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(9),
        random: Random(42),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1000 && vm.phase == GamePhase.playing; i++) {
        vm.tick(0.05);
        final coupleActive = vm.rivalCouple.phase == RivalCouplePhase.preparing ||
            vm.rivalCouple.phase == RivalCouplePhase.throwing;
        final rodActive = vm.activeRod != null;
        expect(
          coupleActive && rodActive,
          isFalse,
          reason: 'Rakip çift ve olta aynı anda aktif olmamalı',
        );
      }
    });

    test('Level 10 Beşiktaş finale guarantees Reis Martı spawn and non-overlapping hazards', () {
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(10),
        random: Random(100),
        enableHaptics: false,
      );
      vm.startLevel();

      // Run 15 seconds keeping seagulls patient so shift stays alive
      for (var i = 0; i < 300; i++) {
        for (final g in vm.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm.tick(0.05);
        final coupleActive = vm.rivalCouple.phase == RivalCouplePhase.preparing ||
            vm.rivalCouple.phase == RivalCouplePhase.throwing;
        final rodActive = vm.activeRod != null;
        expect(coupleActive && rodActive, isFalse);
      }
      expect(vm.reisSpawnedCount, greaterThanOrEqualTo(1));
      expect(vm.level.boatSwayStrength, greaterThan(0));
      expect(vm.level.windStrength, greaterThan(0));
      expect(vm.level.isSunset, isTrue);
    });

    test('Passenger cheers rotate through varied ferry voice lines without back-to-back repeats', () {
      final audio = _FakeVapurAudio();
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(1),
        audioPlayer: audio,
        random: Random(123),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 900 && vm.phase == GamePhase.playing; i++) {
        for (final g in vm.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm.tick(0.05);
      }

      expect(VapurAudioService.passengerLines.length, greaterThanOrEqualTo(16));
      expect(VapurAudioService.simitciStartLines.length, greaterThanOrEqualTo(4));
      expect(VapurAudioService.deckCayciLines.length, greaterThanOrEqualTo(3));
      for (final p in VapurAudioService.requiredVapurAssetPaths) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: 'Missing $p');
        expect(f.lengthSync(), greaterThan(3000), reason: 'Too small: $p');
      }
      expect(audio.playedPassengerAssets.length, greaterThanOrEqualTo(3));
      expect(audio.playedPassengerAssets.toSet().length, greaterThanOrEqualTo(2));
      final groupByAsset = {
        for (final l in VapurAudioService.passengerLines) l.assetPath: l.voiceGroup,
      };
      for (var i = 1; i < audio.playedPassengerAssets.length; i++) {
        expect(
          audio.playedPassengerAssets[i],
          isNot(audio.playedPassengerAssets[i - 1]),
        );
        expect(
          groupByAsset[audio.playedPassengerAssets[i]],
          isNot(groupByAsset[audio.playedPassengerAssets[i - 1]]),
        );
      }
    });

    test('Stage 1: Mid-air catch awards "Havada kaptı!" bonus and missed simit floats for duck/fish', () {
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(1),
        random: Random(7),
        enableHaptics: false,
      );
      vm.startLevel();
      vm.seagulls.clear();

      // 1) Missed simit floats in water and gets snatched visually by duck/fish
      vm.onPointerDown(const Offset(195, 250));
      for (var i = 0; i < 40; i++) {
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(vm.waterSimits.length, 1);
      expect(vm.lives, 3); // no penalty from water critter
      while (vm.waterSimits.isNotEmpty && !vm.waterSimits.first.snatched) {
        vm.tick(0.05);
      }
      expect(vm.waterSimits.isNotEmpty, isTrue);
      expect(vm.waterSimits.first.snatched, isTrue);
      for (var i = 0; i < 30; i++) {
        vm.tick(0.05); // +1.5s -> cleaned up
      }
      expect(vm.waterSimits, isEmpty);

      // 2) Mid-air catch: place a seagull directly on the ascending/mid-arc visual path
      final midAirGull = SeagullInstance(
        id: 777,
        archetype: SeagullCatalog.acemi,
        position: const Offset(195, 360),
        velocity: Offset.zero,
        minX: 50,
        maxX: 340,
        baseY: 360,
        patienceMax: 15,
        patienceLeft: 15,
      );
      vm.seagulls.add(midAirGull);
      // Throw far beyond the seagull (up toward y=190) so its flight arc passes right through midAirGull at ~progress 0.5
      vm.onPointerDown(const Offset(195, 190));
      for (var i = 0; i < 95; i++) {
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 25; i++) {
        vm.tick(0.02);
      }
      expect(vm.airCatchesCount, 1);
      expect(midAirGull.status, SeagullStatus.fed);
      expect(
        vm.banners.any((b) => b.text == 'Havada kaptı!'),
        isTrue,
      );
      expect(
        vm.banners.any((b) => b.text.contains('VapurViewModel')),
        isFalse,
      );
    });

    test('Hırsız Martı is capped to max 1 active and suddenly accelerates to snatch another seagull simit', () {
      // 1) Max 1 active Hırsız Martı at any time during level 6 spawns
      final vmCap = VapurViewModel(
        level: VapurLevelCatalog.byNumber(6),
        random: Random(61),
        enableHaptics: false,
      );
      vmCap.startLevel();
      for (var i = 0; i < 600 && vmCap.phase == GamePhase.playing; i++) {
        for (final g in vmCap.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vmCap.tick(0.05);
        final activeThieves = vmCap.seagulls
            .where((g) => g.status == SeagullStatus.flying && g.archetype.type == SeagullType.hirsiz)
            .length;
        expect(activeThieves, lessThanOrEqualTo(1));
      }

      // 2) Hırsız 125px away suddenly accelerates (isDashingToSteal) and snatches simit thrown to another seagull
      final vmDash = VapurViewModel(
        level: VapurLevelCatalog.byNumber(6),
        random: Random(62),
        enableHaptics: false,
      );
      vmDash.startLevel();
      vmDash.seagulls.clear();

      final victimGull = SeagullInstance(
        id: 951,
        archetype: SeagullCatalog.acemi,
        position: const Offset(170, 320),
        velocity: Offset.zero,
        minX: 50,
        maxX: 340,
        baseY: 320,
        patienceMax: 15,
        patienceLeft: 15,
      );
      final thiefGull = SeagullInstance(
        id: 952,
        archetype: SeagullCatalog.hirsiz,
        position: const Offset(295, 320), // 125 px away!
        velocity: Offset.zero,
        minX: 50,
        maxX: 340,
        baseY: 320,
        patienceMax: 15,
        patienceLeft: 15,
      );
      vmDash.seagulls.addAll([victimGull, thiefGull]);

      vmDash.onPointerDown(victimGull.targetShadowCenter);
      var guard = 0;
      while (!identical(vmDash.lockedSeagull, victimGull) && guard < 180) {
        vmDash.tick(0.01);
        guard++;
      }
      vmDash.onPointerUp();

      var sawDash = false;
      final startX = thiefGull.position.dx;
      for (var i = 0; i < 45; i++) {
        vmDash.tick(0.02);
        if (thiefGull.isDashingToSteal) sawDash = true;
      }
      expect(sawDash, isTrue);
      expect(thiefGull.position.dx, lessThan(startX - 50.0));
      expect(vmDash.thiefStealsCount, 1);
      expect(vmDash.servedCount, 1);
      expect(thiefGull.status, SeagullStatus.fed);
      expect(victimGull.status, SeagullStatus.flying);

      // Uçup ekrandan çıkmalı (0.9 sn sonra listeden silinir)
      for (var i = 0; i < 30; i++) {
        vmDash.tick(0.04);
      }
      expect(vmDash.seagulls.any((g) => g.id == thiefGull.id), isFalse);
    });

    test('Stage 1: Levels 1-2 stay simple; fog/bridge, passing ferry, golden simit & max-2-hazards work', () {
      // Levels 1 & 2 remain clean & simple
      for (final lv in [1, 2]) {
        final def = VapurLevelCatalog.byNumber(lv);
        expect(def.hasVisibilityHazard, isFalse);
        expect(def.hasPassingFerry, isFalse);
        expect(def.hasGoldenSimit, isFalse);
        expect(def.hasRivalCouple, isFalse);
        expect(def.hasFishingRod, isFalse);
      }

      // Level 3: Fog/Bridge Shadow + Golden Simit (10s wider hitbox)
      final vm3 = VapurViewModel(
        level: VapurLevelCatalog.byNumber(3),
        random: Random(33),
        enableHaptics: false,
      );
      vm3.startLevel();
      var sawVisibility = false;
      var sawGoldenReady = false;
      for (var i = 0; i < 300; i++) {
        for (final g in vm3.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm3.tick(0.05);
        if (vm3.activeVisibilityHazard != null) sawVisibility = true;
        if (vm3.nextSimitGolden) {
          sawGoldenReady = true;
          break;
        }
      }
      expect(sawVisibility, isTrue);
      expect(sawGoldenReady, isTrue);

      // Hit a seagull with the golden simit -> 10s wider hitbox buff activates!
      vm3.seagulls.clear();
      final g3 = SeagullInstance(
        id: 888,
        archetype: SeagullCatalog.acemi,
        position: const Offset(195, 340),
        velocity: Offset.zero,
        minX: 50,
        maxX: 340,
        baseY: 340,
        patienceMax: 15,
        patienceLeft: 15,
      );
      vm3.seagulls.add(g3);
      vm3.onPointerDown(g3.targetShadowCenter);
      var guard = 0;
      while (!identical(vm3.lockedSeagull, g3) && guard < 180) {
        vm3.tick(0.01);
        guard++;
      }
      vm3.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm3.tick(0.03);
      }
      expect(vm3.isGoldenBuffActive, isTrue);
      expect(vm3.activeHitRadiusBonus, VapurViewModel.goldenHitRadiusBonus);

      // Level 4: Passing ferry sounds horn & creates short sway wave
      final audio4 = _FakeVapurAudio();
      final vm4 = VapurViewModel(
        level: VapurLevelCatalog.byNumber(4),
        audioPlayer: audio4,
        random: Random(44),
        enableHaptics: false,
      );
      vm4.startLevel();
      var sawFerryWakeSway = false;
      for (var i = 0; i < 320; i++) {
        for (final g in vm4.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm4.tick(0.05);
        if (vm4.activePassingFerry != null && vm4.boatSwayValue.abs() > 0.05) {
          sawFerryWakeSway = true;
          break;
        }
      }
      expect(sawFerryWakeSway, isTrue);
      expect(audio4.ferryHornCalls, greaterThanOrEqualTo(2));

      // Level 10: Max 2 concurrent hazards enforced at every single frame
      final vm10 = VapurViewModel(
        level: VapurLevelCatalog.byNumber(10),
        random: Random(101),
        enableHaptics: false,
      );
      vm10.startLevel();
      for (var i = 0; i < 1200 && vm10.phase == GamePhase.playing; i++) {
        for (final g in vm10.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm10.tick(0.05);
        expect(
          vm10.activeHazardCount,
          lessThanOrEqualTo(VapurViewModel.maxConcurrentHazards),
        );
      }
    });

    test('Stage 1: End-of-level 8s Martı Akını bonus rush has zero life loss and then wins', () {
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(1),
        random: Random(15),
        enableHaptics: false,
      );
      vm.startLevel();

      // Survive normal 40s shift -> enters 8s Martı Akını bonus rush!
      for (var i = 0; i < 820 && !vm.isBonusRush; i++) {
        for (final g in vm.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isBonusRush, isTrue);
      expect(vm.phase, GamePhase.playing);

      // Force a seagull's patience to expire during bonus rush -> ZERO life loss!
      final livesBefore = vm.lives;
      if (vm.seagulls.isNotEmpty) {
        vm.seagulls.first.patienceLeft = 0.01;
      }
      for (var i = 0; i < 200 && vm.phase == GamePhase.playing; i++) {
        vm.tick(0.05);
      }
      expect(vm.lives, livesBefore);
      expect(vm.phase, GamePhase.won);
    });

    test('Stage 2: Deck characters — Cayci blocks throws, Child bonus/no-penalty, Musician combo boost', () {
      // Levels 1 & 2 stay completely free of deck characters
      for (final lv in [1, 2]) {
        final d = VapurLevelCatalog.byNumber(lv);
        expect(d.hasDeckCayci, isFalse);
        expect(d.hasCuriousChild, isFalse);
        expect(d.hasDeckMusician, isFalse);
        expect(d.hasDeckCat, isFalse);
        expect(d.hasAdvisorUncle, isFalse);
      }

      // Level 3: Curious Child + Street Musician + Advisor Uncle
      final audio3 = _FakeVapurAudio();
      final vm3 = VapurViewModel(
        level: VapurLevelCatalog.byNumber(3),
        audioPlayer: audio3,
        random: Random(31),
        enableHaptics: false,
      );
      vm3.startLevel();
      final baseMult = vm3.currentComboMultiplier; // 1.0 before musician starts

      // Advance until Curious Child arrives, then let child leave unfed -> ZERO penalty!
      var guard = 0;
      while (vm3.activeCuriousChild == null && guard < 300) {
        for (final g in vm3.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm3.tick(0.05);
        guard++;
      }
      expect(vm3.activeCuriousChild, isNotNull);
      final livesBefore = vm3.lives;
      while (vm3.activeCuriousChild != null && guard < 550) {
        for (final g in vm3.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm3.tick(0.05);
        guard++;
      }
      expect(vm3.lives, livesBefore); // No penalty when child is not fed!

      // Advance until Street Musician plays -> combo multiplier increases by +0.35!
      while (!vm3.isMusicianPlaying && guard < 900) {
        for (final g in vm3.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm3.tick(0.05);
        guard++;
      }
      expect(vm3.isMusicianPlaying, isTrue);
      expect(audio3.musicianCalls, greaterThanOrEqualTo(1));
      expect(
        vm3.currentComboMultiplier,
        closeTo(baseMult + VapurViewModel.musicianComboBonus, 0.001),
      );

      // Feed child on next appearance -> bonus points!
      while (vm3.activeCuriousChild == null && guard < 1300) {
        for (final g in vm3.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm3.tick(0.05);
        guard++;
      }
      if (vm3.activeCuriousChild != null) {
        final scoreBefore = vm3.score;
        vm3.onPointerDown(vm3.activeCuriousChild!.position);
        expect(vm3.childFedCount, 1);
        expect(vm3.score, scoreBefore + VapurViewModel.childFeedBonus);
      }

      // Level 4: Deck Cayci ("Tost, ayran, çay!") blocks throws passing through his path
      final audio4 = _FakeVapurAudio();
      final vm4 = VapurViewModel(
        level: VapurLevelCatalog.byNumber(4),
        audioPlayer: audio4,
        random: Random(41),
        enableHaptics: false,
      );
      vm4.startLevel();
      var g4 = 0;
      while (vm4.activeDeckCayci == null && g4 < 400) {
        for (final g in vm4.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm4.tick(0.05);
        g4++;
      }
      expect(vm4.activeDeckCayci, isNotNull);
      expect(audio4.deckCayciCalls, greaterThanOrEqualTo(1));

      // Wait until Cayci crosses center x ~ 195 without ferry wake shaking aim,
      // then throw straight ahead -> blocked!
      var cayciGuard = 0;
      while ((vm4.activeDeckCayci == null ||
              vm4.isWakeShaking ||
              (vm4.activeDeckCayci!.positionForWidth(390).dx - 195).abs() >
                  14) &&
          cayciGuard < 1500) {
        for (final g in vm4.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm4.tick(0.02);
        cayciGuard++;
      }
      expect(vm4.activeDeckCayci, isNotNull);
      expect(vm4.isWakeShaking, isFalse);
      vm4.onPointerDown(const Offset(195, 320));
      for (var i = 0; i < 30; i++) {
        vm4.tick(0.01);
      }
      vm4.onPointerUp();
      for (var i = 0; i < 20; i++) {
        vm4.tick(0.02);
      }
      expect(vm4.cayciBlockedThrowsCount, 1);
    });

    test('Stage 2: Deck Cat tap shoos cat without counting as a throw, and Advisor Uncle gives contextual tips', () {
      final audio = _FakeVapurAudio();
      final vm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(4),
        audioPlayer: audio,
        random: Random(55),
        enableHaptics: false,
      );
      vm.startLevel();

      // Contextual tip for left-side urgent seagull -> "Biraz daha sola yeğenim!"
      vm.seagulls.clear();
      vm.seagulls.add(
        SeagullInstance(
          id: 501,
          archetype: SeagullCatalog.acemi,
          position: const Offset(95, 360),
          velocity: Offset.zero,
          minX: 50,
          maxX: 340,
          baseY: 360,
          patienceMax: 15,
          patienceLeft: 4,
        ),
      );
      expect(vm.computeContextualAdvisorTip(), 'Biraz daha sola yeğenim!');

      // Advance until Deck Cat approaches the tray
      var guard = 0;
      while (vm.activeDeckCat == null && guard < 400) {
        for (final g in vm.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm.tick(0.05);
        guard++;
      }
      expect(vm.activeDeckCat, isNotNull);
      expect(
        vm.computeContextualAdvisorTip(),
        'Tekir tepsiye geliyor, dokun kovala!',
      );

      // Tap the cat -> shoos cat, does NOT start charging, does NOT spend a simit or launch throw!
      final trayBefore = vm.traySimits;
      final catPos = vm.activeDeckCat!.position;
      vm.onPointerDown(catPos);
      vm.onPointerUp();
      expect(vm.catsShooedCount, 1);
      expect(vm.isCharging, isFalse);
      expect(vm.traySimits, trayBefore);
      expect(vm.simits, isEmpty);
      expect(audio.catMeowCalls, greaterThanOrEqualTo(2));
      // Akıl veren dayı da sesli ipucu çalar!
      expect(audio.playedAdvisorAssets, isNotEmpty);
      expect(
        audio.playedAdvisorAssets.every((p) => p.startsWith('audio/vapur/advisor_')),
        isTrue,
      );
    });

    test('Stage 3: Jumping dolphins are purely visual and optional Rain/Snow levels keep main 10 levels intact', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      // Main 10 levels remain clear weather & intact
      expect(VapurLevelCatalog.levels.length, 10);
      expect(
        VapurLevelCatalog.levels.every((l) => l.weather == VapurWeather.clear && !l.isSpecialOptional),
        isTrue,
      );

      // Optional Rain & Snow special weather levels exist separately
      expect(VapurLevelCatalog.specialWeatherLevels.length, 2);
      final rainLevel = VapurLevelCatalog.byNumber(101);
      final snowLevel = VapurLevelCatalog.byNumber(102);
      expect(rainLevel.weather, VapurWeather.rain);
      expect(rainLevel.isSpecialOptional, isTrue);
      expect(snowLevel.weather, VapurWeather.snow);
      expect(snowLevel.isSpecialOptional, isTrue);
      expect(snowLevel.isSunset, isTrue); // Sunset city lights active in snowy evening

      // Saving optional level result persists its own stars without altering main 1..10 unlock
      await repo.saveVapurLevelResult(levelNumber: 101, stars: 3, score: 2200);
      expect(await repo.getVapurHighestUnlockedLevel(), 1);
      final specialProg = await repo.loadVapurProgress([101, 102]);
      expect(specialProg[0].stars, 3);
      expect(specialProg[0].bestScore, 2200);

      // Dolphins jump periodically without increasing activeHazardCount
      final vm = VapurViewModel(
        level: rainLevel,
        random: Random(77),
        enableHaptics: false,
      );
      vm.startLevel();
      var sawDolphin = false;
      for (var i = 0; i < 300; i++) {
        for (final g in vm.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm.tick(0.05);
        expect(vm.activeHazardCount, lessThanOrEqualTo(VapurViewModel.maxConcurrentHazards));
        if (vm.dolphins.isNotEmpty) {
          sawDolphin = true;
          break;
        }
      }
      expect(sawDolphin, isTrue);
    });

    test('Stage 4: Seagull Album, Named Companion (max 1 help/level), and 3-star Postcards', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      // 1) Martı Albümü: beslenen türler koleksiyona eklenir; 5 beslemede isimli dost martı açılır
      var album = await repo.loadSeagullAlbum();
      expect(album.discoveredCount, 0);
      expect(album.hasNamedCompanion, isFalse);

      await repo.recordSeagullFed(SeagullType.acemi);
      for (var i = 0; i < 4; i++) {
        await repo.recordSeagullFed(SeagullType.obur);
      }
      album = await repo.loadSeagullAlbum();
      expect(album.discoveredCount, 2);
      expect(album.isDiscovered(SeagullType.acemi), isTrue);
      expect(album.isDiscovered(SeagullType.obur), isTrue);
      expect(album.isDiscovered(SeagullType.reis), isFalse);
      expect(album.hasNamedCompanion, isTrue);
      expect(album.favoriteType, SeagullType.obur);
      expect(album.companionName, 'Tonton');

      // 2) Vapur Kartpostalları: yalnızca 3★ alınan bölümler açılır; 10 değiştirilebilir asset yolu var
      expect(VapurPostcardCatalog.all.length, 10);
      expect(
        VapurPostcardCatalog.all.every((p) => p.assetPath.startsWith('assets/images/postcards/')),
        isTrue,
      );
      await repo.saveVapurLevelResult(levelNumber: 1, stars: 2, score: 500);
      await repo.saveVapurLevelResult(levelNumber: 6, stars: 3, score: 1900);
      final unlockedCards = await repo.getUnlockedPostcardLevels();
      expect(unlockedCards.contains(1), isFalse);
      expect(unlockedCards.contains(6), isTrue);

      // 3a) İsimli Martı — Bölüm 6'da oltadan en fazla 1 kez kurtarır!
      final vmRod = VapurViewModel(
        level: VapurLevelCatalog.byNumber(6),
        companionName: 'Kaptan Pırpır',
        companionType: SeagullType.reis,
        random: Random(6),
        enableHaptics: false,
      );
      vmRod.startLevel();
      var guard = 0;
      while (vmRod.companionHelpsCount == 0 && guard < 450) {
        for (final g in vmRod.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vmRod.tick(0.05);
        guard++;
      }
      expect(vmRod.companionHelpsCount, 1);
      expect(vmRod.companion!.helpedThisLevel, isTrue);
      expect(vmRod.lives, 3); // Oltadan kurtardığı için can gitmedi!

      // Kalan bölüm boyunca ikinci kez yardım ETMEZ (bölüm başına en fazla 1 kez!)
      for (var i = 0; i < 400 && vmRod.phase == GamePhase.playing; i++) {
        for (final g in vmRod.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vmRod.tick(0.05);
      }
      expect(vmRod.companionHelpsCount, 1);

      // 3b) İsimli Martı — Olta yoksa vardiya ilerleyince en fazla 1 kez +150 bonus getirir!
      final vmBonus = VapurViewModel(
        level: VapurLevelCatalog.byNumber(1),
        companionName: 'Pamuk',
        companionType: SeagullType.acemi,
        random: Random(1),
        enableHaptics: false,
      );
      vmBonus.startLevel();
      for (var i = 0; i < 700 && vmBonus.phase == GamePhase.playing; i++) {
        for (final g in vmBonus.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vmBonus.tick(0.05);
      }
      expect(vmBonus.companionHelpsCount, 1);
      expect(vmBonus.score, greaterThanOrEqualTo(VapurViewModel.companionBonusPoints));
    });

    test('Release prep: Rival Couple & Fishing Rod show one-time tutorials on first appearance', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      // 1) Rival Couple first appearance tutorial
      final vm5 = VapurViewModel(
        level: VapurLevelCatalog.byNumber(5),
        progressRepository: repo,
        enableMechanicTutorials: true,
        random: Random(5),
        enableHaptics: false,
      );
      vm5.startLevel();
      var guard = 0;
      while (vm5.activeMechanicTutorial == null && guard < 400) {
        for (final g in vm5.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm5.tick(0.05);
        guard++;
      }
      expect(vm5.activeMechanicTutorial, VapurMechanicTutorial.rivalCouple);
      final pausedTime = vm5.elapsedTime;
      vm5.tick(0.05);
      expect(vm5.elapsedTime, pausedTime); // Oyun öğretici açıkken bekler!
      vm5.dismissMechanicTutorial();
      expect(vm5.activeMechanicTutorial, isNull);
      expect(await repo.getVapurCoupleTutorialSeen(), isTrue);

      // 2) Fishing Rod first appearance tutorial
      final vm6 = VapurViewModel(
        level: VapurLevelCatalog.byNumber(6),
        progressRepository: repo,
        enableMechanicTutorials: true,
        random: Random(6),
        enableHaptics: false,
      );
      vm6.startLevel();
      guard = 0;
      while (vm6.activeMechanicTutorial == null && guard < 400) {
        for (final g in vm6.seagulls) {
          g.patienceLeft = g.patienceMax;
        }
        vm6.tick(0.05);
        guard++;
      }
      expect(vm6.activeMechanicTutorial, VapurMechanicTutorial.fishingRod);
      vm6.dismissMechanicTutorial();
      expect(vm6.activeMechanicTutorial, isNull);
      expect(await repo.getVapurRodTutorialSeen(), isTrue);
    });

    test('Release prep: Native share sheet (share_plus) and AdMob UMP consent flow preserve test IDs', () async {
      // 1) Native share sheet invocation
      String? sharedText;
      final shareService = ScoreShareService(
        shareFn: (params) async {
          sharedText = params.text;
          return const ShareResult('shared', ShareResultStatus.success);
        },
      );
      final opened = await shareService.shareScoreText(text: 'Skorum: 1500');
      expect(opened, isTrue);
      expect(sharedText, 'Skorum: 1500');

      // 2) AdMob UMP consent flow + official test IDs preserved
      expect(
        GoogleRewardedAdService.androidTestRewardedUnitId,
        contains('3940256099942544'),
      );
      expect(
        GoogleRewardedAdService.iosTestRewardedUnitId,
        contains('3940256099942544'),
      );

      final grantedConsent = AdConsentService(
        overrideSupported: true,
        gatherPlatformConsent: () async => true,
      );
      expect(await grantedConsent.gatherConsent(), isTrue);
      expect(grantedConsent.canRequestAds, isTrue);

      final deniedConsent = AdConsentService(
        overrideSupported: true,
        gatherPlatformConsent: () async => false,
      );
      expect(await deniedConsent.gatherConsent(), isFalse);
      expect(deniedConsent.canRequestAds, isFalse);
    });

    test('Simitçi character poses connect to throw states in both Kıraathane and Vapur & transparent PNGs exist', () {
      // 1) Generated transparent 256x256 PNGs exist on disk
      for (final p in const [
        'assets/images/characters/simitci_player.png',
        'assets/images/characters/simitci_idle.png',
        'assets/images/characters/simitci_charge.png',
        'assets/images/characters/simitci_throw.png',
        'assets/images/characters/simitci_happy.png',
        'assets/images/characters/simitci_sad.png',
      ]) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: 'Missing $p');
        expect(f.lengthSync(), greaterThan(5000));
      }
      expect(SpriteCache.simitciPoseKey(SimitciPose.idle), 'characters/simitci_idle');
      expect(SpriteCache.simitciPoseKey(SimitciPose.charge), 'characters/simitci_charge');
      expect(SpriteCache.simitciPoseKey(SimitciPose.throwPose), 'characters/simitci_throw');
      expect(SpriteCache.simitciPoseKey(SimitciPose.happy), 'characters/simitci_happy');
      expect(SpriteCache.simitciPoseKey(SimitciPose.sad), 'characters/simitci_sad');

      // 2) Kıraathane pose transitions: idle -> charge -> throwPose
      final kVm = GameViewModel(
        level: LevelCatalog.byNumber(1),
        random: Random(1),
        enableHaptics: false,
      );
      kVm.startLevel();
      expect(kVm.simitciPose, SimitciPose.idle);
      kVm.onPointerDown(const Offset(195, 320));
      expect(kVm.simitciPose, SimitciPose.charge);
      kVm.tick(0.2);
      kVm.onPointerUp();
      expect(kVm.simitciPose, SimitciPose.throwPose);

      // 3) Vapur pose transitions: idle -> charge -> throwPose -> sad (on miss)
      final vVm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(1),
        random: Random(2),
        enableHaptics: false,
      );
      vVm.startLevel();
      vVm.seagulls.clear();
      expect(vVm.simitciPose, SimitciPose.idle);
      vVm.onPointerDown(const Offset(195, 280));
      expect(vVm.simitciPose, SimitciPose.charge);
      vVm.tick(0.2);
      vVm.onPointerUp();
      expect(vVm.simitciPose, SimitciPose.throwPose);
      for (var i = 0; i < 30; i++) {
        vVm.seagulls.clear();
        vVm.tick(0.03);
      }
      expect(vVm.simitciPose, SimitciPose.sad);
    });
  });

  testWidgets('First launch shows short splash (tap-to-skip) -> Intro -> Home; second launch skips Intro; menu reopens Intro', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = ProgressRepository();

    await tester.pumpWidget(
      SimitChiApp(
        progressRepository: repo,
        initializeAdsOnFirstFrame: false,
      ),
    );
    await tester.pump();

    // 0s & 800ms: Açılış görseli ekranda, henüz menüye geçilmedi
    expect(find.byKey(const Key('splash_screen_image')), findsOneWidget);
    expect(find.text('Simit-chi'), findsNothing);
    await tester.pump(const Duration(milliseconds: 800));
    expect(find.byKey(const Key('splash_screen_image')), findsOneWidget);

    // 1.6s dolunca ilk açılışta kısa tanıtım ekranına ("Hadi Başlayalım!") geçer
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('splash_screen_image')), findsNothing);
    expect(find.text('Simit-chi'), findsOneWidget);
    expect(find.text('Hadi Başlayalım!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('intro_start_button')));
    await tester.pumpAndSettle();

    // İlk açılış tanıtımı görüldü olarak kaydedildi ve kullanıcı adı ekranı açıldı
    expect(await repo.getIntroSeen(), isTrue);
    expect(find.byKey(const Key('username_input_field')), findsOneWidget);

    // Boş kullanıcı adı reddedilir
    await tester.tap(find.byKey(const Key('username_submit_button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('En az 2 karakterli'), findsOneWidget);
    expect(await repo.hasPlayerUsername(), isFalse);

    // Geçerli kullanıcı adı kaydedilip ana ekrana geçilir
    await tester.enterText(
      find.byKey(const Key('username_input_field')),
      'UstaSimitçi',
    );
    await tester.tap(find.byKey(const Key('username_submit_button')));
    await tester.pumpAndSettle();

    expect(await repo.getPlayerUsername(), 'UstaSimitçi');
    expect(find.text('Hoş geldin, UstaSimitçi!'), findsOneWidget);

    // Ana menüde çıkarılan üst blok görünmez; 4 bölüm kartı ve Final aynen durur
    expect(find.text('KLASİK TÜRK KIRAATHANESİ'), findsNothing);
    expect(find.text('GÜNLÜK GÖREV'), findsNothing);
    expect(find.text('Kıraathane'), findsOneWidget);
    expect(find.text('Kadıköy–Beşiktaş'), findsOneWidget);
    expect(find.text('Semt Pazarı'), findsOneWidget);
    expect(find.text('Türk Hamamı'), findsOneWidget);
    expect(find.text('Göl Kenarı Pikniği'), findsOneWidget);
    expect(find.text('Final'), findsOneWidget);
    expect(find.text('Bonus Pack'), findsNothing);
    expect(find.text('Bölüm Seç (10 Bölüm)'), findsOneWidget);

    // Menüden tanıtım ekranı tekrar açılabiliyor ve geri dönülebiliyor
    await tester.ensureVisible(find.byKey(const Key('home_reopen_intro_button')));
    await tester.tap(find.byKey(const Key('home_reopen_intro_button')));
    await tester.pumpAndSettle();
    expect(find.text('Ana Menüye Dön'), findsOneWidget);
    await tester.tap(find.byKey(const Key('intro_start_button')));
    await tester.pumpAndSettle();
    expect(find.text('Kıraathane'), findsOneWidget);

    // Bölüm seçimi ekranı
    await tester.ensureVisible(find.text('Bölüm Seç (10 Bölüm)'));
    await tester.tap(find.text('Bölüm Seç (10 Bölüm)'));
    await tester.pumpAndSettle();
    expect(find.text('Bölüm Seçimi'), findsOneWidget);
    expect(find.text('Sabah Açılışı'), findsOneWidget);

    // İkinci açılış: Splash'a dokununca anında geçer ve Intro yerine doğrudan Home açılır!
    await tester.pumpWidget(
      SimitChiApp(
        key: const ValueKey('second_launch_app'),
        progressRepository: repo,
        initializeAdsOnFirstFrame: false,
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('splash_screen_image')), findsOneWidget);
    await tester.tap(find.byKey(const Key('splash_tap_to_skip')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('splash_screen_image')), findsNothing);
    expect(find.text('Hadi Başlayalım!'), findsNothing);
    expect(find.text('Kıraathane'), findsOneWidget);
  });

  group('Semt Pazarı (3rd chapter — Pilot Levels 1, 5, 7 + full rules)', () {
    test('Catalog, 4 stall signs, all 10 levels ready, separate persistence & audio assets', () async {
      expect(PazarLevelCatalog.levels.length, 10);
      expect(
        PazarLevelCatalog.pilotLevels.map((l) => l.levelNumber).toList(),
        [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
      );
      for (final stall in PazarLayout.stalls) {
        final dist = (stall.vendorSpot - SharedThrowMechanics.playerPos).distance;
        expect(dist, lessThanOrEqualTo(SharedThrowMechanics.maxThrowDistance));
      }

      final signs = PazarLayout.stalls.map((s) => s.signText.replaceAll('\n', ' ')).toSet();
      expect(signs, contains('İkizlere takke'));
      expect(signs, contains('Tanesi 40, üç tanesi 100'));
      expect(signs, contains('Evde aynısından kendim kullanıyorum'));
      expect(signs, contains('Al giy, enişteyi sevindir'));

      for (final p in PazarAudioService.requiredPazarAssetPaths) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: 'Missing $p');
        expect(f.lengthSync(), greaterThan(3000), reason: 'Too small: $p');
      }
      // Verify expanded hit/miss voice pools & that vendor shouts do NOT repeat stall sign texts
      expect(PazarAudioService.teyzeThanksLines.length, greaterThanOrEqualTo(8));
      expect(PazarAudioService.vendorThanksLines.length, greaterThanOrEqualTo(6));
      expect(PazarAudioService.missReactionLines.length, greaterThanOrEqualTo(5));
      for (final shout in PazarAudioService.vendorShoutLines) {
        for (final sign in signs) {
          expect(shout.text.toLowerCase(), isNot(contains(sign.toLowerCase())));
        }
      }

      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      await repo.savePazarLevelResult(levelNumber: 1, stars: 3, score: 1200);
      expect(await repo.getPazarTotalStars(), 3);
      expect(await repo.getTotalStars(), 0); // Kıraathane etkilenmedi
      expect(await repo.getVapurTotalStars(), 0); // Vapur etkilenmedi
    });

    test('Level 1: stall-front teyzeler serve and patience timeout loses 1 life', () {
      final audio = _FakePazarAudio();
      final vm = PazarViewModel(
        level: PazarLevelCatalog.byNumber(1),
        audioPlayer: audio,
        random: Random(11),
        enableHaptics: false,
      );
      vm.startLevel();
      expect(vm.customers, isNotEmpty);
      expect(
        vm.customers.every((c) => c.kind == PazarCustomerKind.stallFront),
        isTrue,
      );

      // Serve first customer
      final target = vm.customers.first;
      vm.onPointerDown(target.position);
      var guard = 0;
      while (!identical(vm.lockedCustomer, target) && guard < 180) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 35; i++) {
        vm.tick(0.03);
      }
      expect(vm.servedCount, 1);
      expect(audio.thanksCalls, 1);

      // Letting patience expire costs 1 life and triggers a varied miss voice reaction
      final livesBefore = vm.lives;
      final waiting = vm.customers.firstWhere((c) => c.status == PazarCustomerStatus.waiting);
      waiting.patienceLeft = 0.02;
      vm.tick(0.05);
      expect(vm.lives, livesBefore - 1);
      expect(audio.missCalls, greaterThanOrEqualTo(1));
    });

    test('Level 5: Zabıta 1.5s warning, half-speed patience decay, and simit hit costs 1 life', () {
      final audio = _FakePazarAudio();
      final vm = PazarViewModel(
        level: PazarLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(55),
        enableHaptics: false,
      );
      vm.startLevel();

      // Advance until Zabıta spawns in 1.5s warning phase
      for (var i = 0; i < 160 && vm.activeZabita == null; i++) {
        for (final c in vm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeZabita, isNotNull);
      expect(vm.activeZabita!.phase, ZabitaPhase.warning);
      expect(audio.whistleCalls, greaterThanOrEqualTo(1));

      // Verify patience decays at HALF speed (0.5x * globalTempoEase) while Zabıta is active
      final teyze = vm.customers.firstWhere((c) => c.status == PazarCustomerStatus.waiting);
      teyze.patienceLeft = 10.0;
      vm.tick(0.05);
      expect(
        teyze.patienceLeft,
        closeTo(10.0 - 0.025 * SharedThrowMechanics.globalTempoEase, 0.002),
      );

      // Wait for 1.5s warning to finish -> enters passing phase
      for (var i = 0; i < 40 && vm.activeZabita?.phase == ZabitaPhase.warning; i++) {
        for (final c in vm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeZabita?.phase, ZabitaPhase.passing);

      // Throw a simit directly into passing Zabıta -> -1 life!
      final z = vm.activeZabita!;
      z.position = const Offset(195, 420);
      final livesBefore = vm.lives;
      vm.onPointerDown(const Offset(195, 360));
      for (var i = 0; i < 60; i++) {
        z.position = const Offset(195, 420);
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 30 && vm.zabitaHitsCount == 0; i++) {
        z.position = const Offset(195, 420);
        vm.tick(0.02);
      }
      expect(vm.zabitaHitsCount, 1);
      expect(vm.lives, livesBefore - 1);
    });

    test('Level 7: Street Kid tap shoo does not count as throw; unshooed steals 3 simits & resets combo', () {
      final audio = _FakePazarAudio();
      final vm = PazarViewModel(
        level: PazarLevelCatalog.byNumber(7),
        audioPlayer: audio,
        random: Random(77),
        enableHaptics: false,
      );
      vm.startLevel();

      // Advance until Street Kid approaches
      for (var i = 0; i < 200 && vm.activeStreetKid == null; i++) {
        for (final c in vm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeStreetKid, isNotNull);

      // 1) Tap on Street Kid -> shooed without counting as a throw!
      final kidPos = vm.activeStreetKid!.position;
      final trayBefore = vm.traySimits;
      vm.onPointerDown(kidPos);
      expect(vm.streetKidsShooedCount, 1);
      expect(vm.isCharging, isFalse);
      expect(vm.throwsCount, 0);
      expect(vm.traySimits, trayBefore);
      expect(audio.shooCalls, 1);

      // 2) Second Street Kid NOT shooed -> steals 3 simits and resets combo to 0!
      // First earn a combo of 1 by serving a customer
      final victim = vm.customers.firstWhere((c) => c.status == PazarCustomerStatus.waiting);
      vm.onPointerDown(victim.position);
      var guard = 0;
      while (!identical(vm.lockedCustomer, victim) && guard < 180) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(vm.combo, greaterThanOrEqualTo(1));

      // Wait for next Street Kid and let him reach the tray
      for (var i = 0; i < 450 && vm.streetKidStealsCount == 0; i++) {
        for (final c in vm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.streetKidStealsCount, 1);
      expect(vm.combo, 0);
      expect(vm.traySimits, lessThanOrEqualTo(3));
      expect(audio.stealCalls, 1);
    });

    test('Level 8-10: Wind shifts aim ring, Zabıta and Wind never overlap, max 2 obstacles', () {
      final vm = PazarViewModel(
        level: PazarLevelCatalog.byNumber(10),
        random: Random(109),
        enableHaptics: false,
      );
      vm.startLevel();

      var sawWindDrift = false;
      for (var i = 0; i < 1000 && vm.phase == GamePhase.playing; i++) {
        for (final c in vm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        vm.tick(0.05);
        // Never Zabıta and Wind at the same time
        final windUp = vm.isWindWarning || vm.isWindActive;
        expect(vm.isZabitaActive && windUp, isFalse);
        // Never more than 2 concurrent obstacles
        expect(vm.activeObstacleCount, lessThanOrEqualTo(2));

        if (vm.isWindActive && !sawWindDrift) {
          vm.onPointerDown(const Offset(195, 320));
          vm.tick(0.2);
          final raw = vm.rawAimPoint;
          final drifted = vm.predictedLandingPoint;
          if ((drifted.dx - raw.dx).abs() > 5.0) {
            sawWindDrift = true;
          }
          vm.onPointerCancel();
        }
      }
      expect(sawWindDrift, isTrue);
    });

    test('Level 6+: Hungry stall vendors ask for simits and can be fed for bonus + voice', () {
      final audio = _FakePazarAudio();
      final vm = PazarViewModel(
        level: PazarLevelCatalog.byNumber(6),
        audioPlayer: audio,
        random: Random(66),
        enableHaptics: false,
      );
      vm.startLevel();
      expect(PazarLevelCatalog.byNumber(1).hasHungryVendors, isFalse);
      expect(PazarLevelCatalog.byNumber(6).hasHungryVendors, isTrue);

      // Spawn a hungry vendor directly at Stall 0 and throw a simit to them
      final stall = PazarLayout.stalls.first;
      vm.customers.clear();
      final vendor = PazarCustomerInstance(
        id: 888,
        kind: PazarCustomerKind.vendor,
        style: PazarTeyzeStyle.all.first,
        stallId: stall.id,
        position: stall.vendorSpot,
        patienceMax: 15.0,
        patienceLeft: 15.0,
        hitRadius: 34.0,
      );
      vm.customers.add(vendor);

      vm.onPointerDown(stall.vendorSpot);
      var guard = 0;
      while (!identical(vm.lockedCustomer, vendor) && guard < 200) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(vm.vendorsServedCount, 1);
      expect(vm.servedCount, 1);
      expect(vendor.status, PazarCustomerStatus.served);
      expect(audio.vendorThanksCalls, 1);
    });

    test('Bonus Pazar Cat appears only in later/hard levels and feeding it grants +1 life', () {
      // Early levels 1-4 never spawn bonus cat; levels 5-10 spawn it (L10 guaranteed)
      for (final lv in [1, 2, 3, 4]) {
        expect(PazarLevelCatalog.byNumber(lv).hasBonusCat, isFalse);
      }
      expect(PazarLevelCatalog.byNumber(5).hasBonusCat, isTrue);
      expect(PazarLevelCatalog.byNumber(8).hasBonusCat, isTrue);
      expect(PazarLevelCatalog.byNumber(9).hasBonusCat, isTrue);
      expect(PazarLevelCatalog.byNumber(10).hasBonusCat, isTrue);
      expect(PazarLevelCatalog.byNumber(10).catSpawnChance, 1.0);

      // Level 10: Cat visits during shift and feeding it grants +1 life!
      final audio = _FakePazarAudio();
      final vm = PazarViewModel(
        level: PazarLevelCatalog.byNumber(10),
        audioPlayer: audio,
        random: Random(101),
        enableHaptics: false,
      );
      vm.startLevel();
      for (var i = 0; i < 900 && vm.activeCat == null; i++) {
        for (final c in vm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeCat, isNotNull);

      // Wait until cat settles at stopSpot and wind is not active so throw is clean
      final cat = vm.activeCat!;
      for (var i = 0; i < 40 && cat.phase == PazarCatPhase.entering; i++) {
        for (final c in vm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        vm.tick(0.05);
      }
      // Make sure we are not blocked by wind/zabita while testing direct cat feed
      final livesBefore = vm.lives;
      vm.onPointerDown(cat.position);
      var guard = 0;
      while (!vm.isLockedOnCat && guard < 180) {
        for (final c in vm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 40 && vm.catsFedCount == 0; i++) {
        for (final c in vm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        vm.tick(0.03);
      }
      expect(vm.catsFedCount, 1);
      expect(vm.lives, livesBefore + 1);
      expect(audio.catMeowCalls, greaterThanOrEqualTo(2));
    });
  });

  group('Türk Hamamı (4th chapter — Pilot Levels 1, 5, 8 + full rules)', () {
    test('Catalog (10 levels), pilot readiness (1, 5, 8), separate persistence & 13 audio assets', () async {
      expect(HamamLevelCatalog.levels.length, 10);
      expect(
        HamamLevelCatalog.pilotLevels.map((l) => l.levelNumber).toList(),
        [1, 2, 3, 4, 5, 6, 7, 8, 9, 10],
      );
      // Sabun kayması 3. seviyeden itibaren aktif ve bölüm başına tam 2 kez!
      for (final lv in HamamLevelCatalog.levels) {
        expect(
          lv.hasSoap,
          lv.levelNumber >= 3,
          reason: 'Level ${lv.levelNumber} soap unlock should start at level 3',
        );
        expect(lv.maxSoapSlips, 2, reason: 'Level ${lv.levelNumber} should cap soap slips at 2');
      }
      for (final k in HamamLayout.kurnas) {
        expect(
          (k.singleSeat - SharedThrowMechanics.playerPos).distance,
          lessThanOrEqualTo(SharedThrowMechanics.maxThrowDistance),
        );
      }
      expect(HamamAudioService.batherThanksAssets.length, 11);
      expect(HamamAudioService.batherMissAssets.length, 6);
      expect(HamamAudioService.requiredHamamAssetPaths.length, 25);
      for (final p in HamamAudioService.requiredHamamAssetPaths) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: 'Missing $p');
        expect(f.lengthSync(), greaterThan(3000), reason: 'Too small: $p');
      }

      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      await repo.saveHamamLevelResult(levelNumber: 1, stars: 3, score: 1100);
      expect(await repo.getHamamTotalStars(), 3);
      expect(await repo.getTotalStars(), 0);
      expect(await repo.getVapurTotalStars(), 0);
      expect(await repo.getPazarTotalStars(), 0);
    });

    test('Level 1: 2 kurnas, serve customer, patience timeout -1 life, and pool splash "Simit banyo yaptı!"', () {
      final audio = _FakeHamamAudio();
      final vm = HamamViewModel(
        level: HamamLevelCatalog.byNumber(1),
        audioPlayer: audio,
        random: Random(11),
        enableHaptics: false,
      );
      vm.startLevel();
      expect(vm.level.activeKurnaIds, [0, 1]);
      expect(vm.bathers.length, 2);

      // 1) Serve a kurna customer
      final target = vm.bathers.first;
      vm.onPointerDown(target.position);
      var guard = 0;
      while (!identical(vm.lockedBather, target) && guard < 180) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(vm.servedCount, 1);
      expect(audio.thanksCalls, 1);

      // 2) Missed simit landing in pool floats & shows "Simit banyo yaptı!"
      vm.onPointerDown(HamamLayout.poolCenter);
      guard = 0;
      while ((vm.predictedLandingPoint - HamamLayout.poolCenter).distance > 14 &&
          guard < 180) {
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 40; i++) {
        vm.tick(0.03);
      }
      expect(vm.poolSplashesCount, 1);
      expect(vm.poolSimits, isNotEmpty);
      expect(
        vm.banners.any((b) => b.text == 'Simit banyo yaptı!'),
        isTrue,
      );
      expect(audio.splashCalls, 1);
      expect(audio.missCalls, greaterThanOrEqualTo(1));

      // 3) Patience expiry loses 1 life and triggers "Beklemekten buruştum!" voice
      final livesBefore = vm.lives;
      final waiting = vm.bathers.firstWhere((b) => b.status == HamamBatherStatus.waiting);
      waiting.patienceLeft = 0.02;
      vm.tick(0.05);
      expect(vm.lives, livesBefore - 1);
      expect(audio.playedMissAssets, contains('audio/hamam/hamam_miss_5.mp3'));
    });

    test('Level 5: Tellak 1.5s Destuur warning, hit costs -1 life, Hamam Ağası gives +1 life (or bonus at 5)', () {
      final audio = _FakeHamamAudio();
      final vm = HamamViewModel(
        level: HamamLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(51),
        enableHaptics: false,
      );
      vm.startLevel();

      // Advance until Tellak warns ("Destuuur!")
      for (var i = 0; i < 200 && vm.activeTellak == null; i++) {
        for (final b in vm.bathers) {
          b.patienceLeft = b.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeTellak?.phase, TellakPhase.warning);
      expect(audio.destuurCalls, greaterThanOrEqualTo(1));

      // Wait 1.5s -> Tellak enters passing phase & Hamam Ağası appears!
      for (var i = 0; i < 40 && vm.activeTellak?.phase == TellakPhase.warning; i++) {
        for (final b in vm.bathers) {
          b.patienceLeft = b.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeTellak?.phase, TellakPhase.passing);
      expect(vm.activeAgasi, isNotNull);

      // Feed Hamam Ağası -> +1 life ("Bereket versin evlat!")
      final aga = vm.activeAgasi!;
      // Keep tellak off center path and track moving Ağası cleanly
      vm.activeTellak!.position = Offset(20, vm.activeTellak!.laneY);
      aga.position = const Offset(195, 242);
      final livesBefore = vm.lives;
      vm.onPointerDown(aga.position);
      var guard = 0;
      while (!vm.isLockedOnAgasi && guard < 200) {
        vm.activeTellak!.position = Offset(20, vm.activeTellak!.laneY);
        aga.position = const Offset(195, 242);
        vm.tick(0.01);
        guard++;
      }
      vm.onPointerUp();
      for (var i = 0; i < 40 && vm.agasiFedCount == 0; i++) {
        vm.activeTellak!.position = Offset(20, vm.activeTellak!.laneY);
        aga.position = const Offset(195, 242);
        vm.tick(0.03);
      }
      expect(vm.agasiFedCount, 1);
      expect(vm.lives, livesBefore + 1);
      expect(audio.agasiCalls, 1);

      // Now hit Tellak directly -> -1 life!
      final livesBeforeHit = vm.lives;
      vm.activeTellak!.position = const Offset(195, 486);
      vm.onPointerDown(const Offset(195, 380));
      for (var i = 0; i < 45; i++) {
        vm.activeTellak!.position = const Offset(195, 486);
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 30 && vm.tellakHitsCount == 0; i++) {
        vm.activeTellak!.position = const Offset(195, 486);
        vm.tick(0.02);
      }
      expect(vm.tellakHitsCount, 1);
      expect(vm.lives, livesBeforeHit - 1);
    });

    test('Level 8: Swimmers (no life penalty on exit), Peştemal swipe-down (not a throw) & half-speed timer/patience', () {
      final audio = _FakeHamamAudio();
      final vm = HamamViewModel(
        level: HamamLevelCatalog.byNumber(8),
        audioPlayer: audio,
        random: Random(88),
        enableHaptics: false,
      );
      vm.startLevel();

      // Advance until a swimmer spawns AND Peştemal covers screen
      var sawSwimmer = false;
      for (var i = 0; i < 460 && !vm.isPestemalCovered; i++) {
        for (final b in vm.bathers) {
          b.patienceLeft = b.patienceMax;
        }
        vm.tick(0.05);
        if (vm.activeSwimmerCount > 0) sawSwimmer = true;
      }
      expect(sawSwimmer, isTrue);
      expect(vm.isPestemalCovered, isTrue);
      expect(audio.pestemalCalls, greaterThanOrEqualTo(1));

      // Verify shift timer AND kurna patience run at HALF speed (0.5x) while Peştemal covers screen!
      final timeBefore = vm.shiftTimeRemaining;
      final kurnaBather = vm.bathers.firstWhere((b) => !b.isSwimmer && b.status == HamamBatherStatus.waiting);
      kurnaBather.patienceLeft = 10.0;
      vm.tick(0.05);
      expect(timeBefore - vm.shiftTimeRemaining, closeTo(0.025, 0.002));
      expect(
        kurnaBather.patienceLeft,
        closeTo(10.0 - 0.025 * SharedThrowMechanics.globalTempoEase, 0.002),
      );

      // Swipe down to dismiss Peştemal -> NOT counted as a throw!
      final throwsBefore = vm.throwsCount;
      final trayBefore = vm.traySimits;
      vm.onPointerDown(const Offset(195, 250));
      vm.onPointerMove(const Offset(195, 325));
      vm.onPointerUp();
      expect(vm.isPestemalCovered, isFalse);
      expect(vm.pestemalSwipedDismissCount, 1);
      expect(vm.throwsCount, throwsBefore);
      expect(vm.traySimits, trayBefore);
      expect(vm.isCharging, isFalse);

      // Swimmer leaving unfed causes ZERO life loss!
      final swimmer = vm.bathers.where((b) => b.isSwimmer && b.status == HamamBatherStatus.waiting).firstOrNull;
      if (swimmer != null) {
        final livesBefore = vm.lives;
        swimmer.swimElapsed = swimmer.swimDuration - 0.01;
        vm.tick(0.05);
        expect(vm.lives, livesBefore);
      }
    });

    test('Level 10 balance: Soap wobble still allows throw, max 2 obstacles, Peştemal & Tellak never overlap', () {
      final vm = HamamViewModel(
        level: HamamLevelCatalog.byNumber(10),
        random: Random(1010),
        enableHaptics: false,
      );
      vm.startLevel();

      var sawSoapSlipThrow = false;
      for (var i = 0; i < 1200 && vm.phase == GamePhase.playing; i++) {
        for (final b in vm.bathers) {
          b.patienceLeft = b.patienceMax;
        }
        vm.tick(0.05);
        // Never more than 2 obstacles
        expect(vm.activeObstacleCount, lessThanOrEqualTo(2));
        // Peştemal and Tellak NEVER overlap
        expect(vm.isPestemalActive && vm.isTellakActive, isFalse);

        if (vm.isSlipping && !sawSoapSlipThrow && vm.canThrowNow && !vm.isPestemalCovered) {
          final before = vm.throwsCount;
          vm.onPointerDown(const Offset(195, 320));
          vm.tick(0.15);
          vm.onPointerUp();
          if (vm.throwsCount == before + 1) {
            sawSoapSlipThrow = true;
          }
        }
      }
      expect(sawSoapSlipThrow, isTrue);
      // Bölüm başına tam 2 kez sabuna basar (ne eksik ne fazla!)
      expect(vm.soapSpawnsCount, 2);
    });
  });

  group('Stage 3 — Miting & Bonus Pack completely removed', () {
    test('No Miting code, Bonus Pack screen, or Miting audio assets remain', () {
      expect(Directory('lib/ui/features/miting').existsSync(), isFalse);
      expect(Directory('lib/ui/features/bonus').existsSync(), isFalse);
      expect(File('lib/domain/models/miting_models.dart').existsSync(), isFalse);
      expect(File('lib/data/services/miting_audio_service.dart').existsSync(), isFalse);
      expect(Directory('assets/audio/miting').existsSync(), isFalse);
      expect(FarewellMemoryCard.all.length, 10);
    });
  });

  group('Progression — 1-star sequential & 15/35/60/80/105/130/160/190/220/250 chapter star unlocks + Final', () {
    test('Sequential levels require >=1 star and chapters unlock at 15/35/60/80/105/130/160/190/220/250 total stars', () async {
      for (final p in AnitkabirAudioService.requiredAnitkabirAssetPaths) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: 'Missing $p');
        expect(f.lengthSync(), greaterThan(3000), reason: 'Too small: $p');
      }

      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      // Başlangıçta yalnızca 1. seviye açık ve 2., 3., 4., 5. bölüm ile Final kilitli!
      expect(await repo.getHighestUnlockedLevel(), 1);
      expect(await repo.isVapurChapterUnlocked(), isFalse);
      expect(await repo.isPazarChapterUnlocked(), isFalse);
      expect(await repo.isHamamChapterUnlocked(), isFalse);
      expect(await repo.isPiknikChapterUnlocked(), isFalse);
      expect(await repo.isFinalChapterUnlocked(), isFalse);

      // 0 yıldız sonraki seviyeyi AÇMAZ!
      await repo.saveLevelResult(levelNumber: 1, stars: 0, score: 120);
      expect(await repo.getHighestUnlockedLevel(), 1);
      await repo.savePazarLevelResult(levelNumber: 1, stars: 0, score: 120);
      expect(await repo.getPazarHighestUnlockedLevel(), 1);
      await repo.saveHamamLevelResult(levelNumber: 1, stars: 0, score: 120);
      expect(await repo.getHamamHighestUnlockedLevel(), 1);
      await repo.savePiknikLevelResult(levelNumber: 1, stars: 0, score: 120);
      expect(await repo.getPiknikHighestUnlockedLevel(), 1);

      // Minimum 1 yıldız alınca sıradaki seviye açılır!
      await repo.saveLevelResult(levelNumber: 1, stars: 1, score: 300);
      expect(await repo.getHighestUnlockedLevel(), 2);

      // Sadece 5 seviyede 15 ★ -> Vapur HALA kilitli (10/10 seviye şartı!)
      for (var n = 1; n <= 5; n++) {
        await repo.saveLevelResult(levelNumber: n, stars: 3, score: 1000);
      }
      expect(await repo.getTotalStars(), 15);
      expect(await repo.isVapurChapterUnlocked(), isFalse);

      // 6..10 seviyelerini 1 ★ ile bitirince (10/10 + 20 ★) -> 2. bölüm (Vapur) açılır!
      for (var n = 6; n <= 10; n++) {
        await repo.saveLevelResult(levelNumber: n, stars: 1, score: 400);
      }
      expect(await repo.isVapurChapterUnlocked(), isTrue);
      expect(await repo.isPazarChapterUnlocked(), isFalse);

      // Vapur'da 10/10 ama yalnızca 10 ★ (her biri 1 ★) -> Semt Pazarı HALA kilitli (15 ★ şartı!)
      for (var n = 1; n <= 10; n++) {
        await repo.saveVapurLevelResult(levelNumber: n, stars: 1, score: 400);
      }
      expect(await repo.getVapurTotalStars(), 10);
      expect(await repo.isPazarChapterUnlocked(), isFalse);

      // Vapur'da 15 ★'a çıkınca -> 3. bölüm (Semt Pazarı) açılır!
      for (var n = 1; n <= 5; n++) {
        await repo.saveVapurLevelResult(levelNumber: n, stars: 2, score: 700);
      }
      expect(await repo.getVapurTotalStars(), 15);
      expect(await repo.isPazarChapterUnlocked(), isTrue);
      expect(await repo.isHamamChapterUnlocked(), isFalse);

      // Semt Pazarı 10/10 + 15 ★ -> 4. bölüm (Türk Hamamı) açılır!
      for (var n = 1; n <= 10; n++) {
        await repo.savePazarLevelResult(
          levelNumber: n,
          stars: n <= 5 ? 2 : 1,
          score: 700,
        );
      }
      expect(await repo.isHamamChapterUnlocked(), isTrue);
      expect(await repo.isPiknikChapterUnlocked(), isFalse);
      expect(await repo.isFinalChapterUnlocked(), isFalse);

      // Türk Hamamı 10/10 + 15 ★ -> 5. bölüm (Piknik) açılır!
      for (var n = 1; n <= 10; n++) {
        await repo.saveHamamLevelResult(
          levelNumber: n,
          stars: n <= 5 ? 2 : 1,
          score: 700,
        );
      }
      expect(await repo.isPiknikChapterUnlocked(), isTrue);
      expect(await repo.isDugunChapterUnlocked(), isFalse);
      expect(await repo.isFinalChapterUnlocked(), isFalse);

      // Piknik 10/10 + 15 ★ -> 6. bölüm (Köy Düğünü) açılır!
      for (var n = 1; n <= 10; n++) {
        await repo.savePiknikLevelResult(
          levelNumber: n,
          stars: n <= 5 ? 2 : 1,
          score: 700,
        );
      }
      expect(await repo.isDugunChapterUnlocked(), isTrue);
      expect(await repo.isBayramChapterUnlocked(), isFalse);
      expect(await repo.isFinalChapterUnlocked(), isFalse);

      // Köy Düğünü 10/10 + 15 ★ -> 7. bölüm (Bayram Sabahı) açılır!
      for (var n = 1; n <= 10; n++) {
        await repo.saveDugunLevelResult(
          levelNumber: n,
          stars: n <= 5 ? 2 : 1,
          score: 700,
        );
      }
      expect(await repo.isBayramChapterUnlocked(), isTrue);
      expect(await repo.isAltinGunuChapterUnlocked(), isFalse);
      expect(await repo.isFinalChapterUnlocked(), isFalse);

      // Bayram Sabahı 10/10 + 15 ★ -> 8. bölüm (Altın Günü) açılır!
      for (var n = 1; n <= 10; n++) {
        await repo.saveBayramLevelResult(
          levelNumber: n,
          stars: n <= 5 ? 2 : 1,
          score: 700,
        );
      }
      expect(await repo.isAltinGunuChapterUnlocked(), isTrue);
      expect(await repo.isMahalleMaciChapterUnlocked(), isFalse);
      expect(await repo.isFinalChapterUnlocked(), isFalse);

      // Altın Günü 10/10 + 15 ★ -> 9. bölüm (Mahalle Maçı) açılır!
      for (var n = 1; n <= 10; n++) {
        await repo.saveAltinGunuLevelResult(
          levelNumber: n,
          stars: n <= 5 ? 2 : 1,
          score: 700,
        );
      }
      expect(await repo.isMahalleMaciChapterUnlocked(), isTrue);
      expect(await repo.isAskerUgurlamaChapterUnlocked(), isFalse);
      expect(await repo.isFinalChapterUnlocked(), isFalse);

      // Mahalle Maçı 10/10 + 15 ★ -> 10. bölüm (Asker Uğurlaması) açılır!
      for (var n = 1; n <= 10; n++) {
        await repo.saveMahalleMaciLevelResult(
          levelNumber: n,
          stars: n <= 5 ? 2 : 1,
          score: 700,
        );
      }
      expect(await repo.isAskerUgurlamaChapterUnlocked(), isTrue);
      expect(await repo.isFinalChapterUnlocked(), isFalse);

      // Asker Uğurlaması 10/10 + 14 ★ -> Final HALA kilitli!
      for (var n = 1; n <= 10; n++) {
        await repo.saveAskerUgurlamaLevelResult(
          levelNumber: n,
          stars: n <= 4 ? 2 : 1,
          score: 700,
        );
      }
      expect(await repo.getAskerUgurlamaTotalStars(), 14);
      expect(await repo.isFinalChapterUnlocked(), isFalse);

      // Asker Uğurlaması 15. yıldız -> Final açılır!
      await repo.saveAskerUgurlamaLevelResult(
        levelNumber: 5,
        stars: 2,
        score: 900,
      );
      expect(await repo.isFinalChapterUnlocked(), isTrue);
      final status = await repo.getFinalAnitkabirUnlockStatus();
      expect(status.allRequirementsMet, isTrue);
      expect(status.isUnlocked, isTrue);
    });

    test('Aiming stays strictly around Hayri Amca, soft miss returns to tray, 1 hit triggers farewell & skip/replay', () {
      // Nişan asla Anıtkabir yapısına, askerlere veya bayrağa ulaşamaz!
      for (final ang in [-pi, -pi * 0.85, -pi * 0.5, -pi * 0.15, 0.0]) {
        for (final ch in [0.0, 0.5, 1.0]) {
          final pt = AnitkabirLayout.clampLandingPoint(ang, ch);
          expect(pt.dy, greaterThan(AnitkabirLayout.monumentSafeBottomY + 40));
        }
      }

      final audio = _FakeAnitkabirAudio();
      final vm = AnitkabirViewModel(
        audioPlayer: audio,
        enableHaptics: false,
      );

      // 1) Iska atış: yere düşmeden yumuşakça kaybolur ve tepsiye geri döner (ceza yok!)
      vm.onPointerDown(const Offset(120, 420));
      vm.tick(0.05);
      vm.onPointerUp();
      expect(vm.traySimits, 0);
      for (var i = 0; i < 40 && vm.activeSimit != null; i++) {
        vm.tick(0.03);
      }
      expect(vm.softReturnsCount, 1);
      expect(vm.traySimits, 1); // Tek simit tepsiye geri döndü!
      expect(vm.hitsCount, 0);

      // 2) Hayri Amca'ya tek simit isabeti -> hemen vedaya geçer!
      vm.onPointerDown(AnitkabirLayout.hayriPos);
      var guard = 0;
      while (!vm.isLockedOnHayri && guard < 180) {
        vm.tick(0.01);
        guard++;
      }
      expect(vm.isLockedOnHayri, isTrue);
      vm.onPointerUp();
      for (var i = 0; i < 40 && vm.activeSimit != null; i++) {
        vm.tick(0.03);
      }
      expect(vm.hitsCount, 1);
      expect(audio.hitCalls, 1);
      expect(vm.phase, AnitkabirPhase.sharingSimit);
      expect(vm.hayriSpeech, AnitkabirViewModel.hayriHitLine);
      expect(vm.cameraRiseProgress, 0.0); // Türk bayrağı göğe yükselmez!

      // Kısa veda beat'i sonrası Hayri Amca simidi bölüp paylaşır -> doğrudan 4 anı fotoğrafına geçer (Seçim Otobüsü yok!)
      for (var i = 0; i < 160 && vm.phase == AnitkabirPhase.sharingSimit; i++) {
        vm.tick(0.05);
      }
      expect(audio.shareCalls, 1);
      expect(vm.phase, AnitkabirPhase.memories);
      expect(vm.cameraRiseProgress, 0.0);
      expect(
        FarewellMemoryCard.all.map((c) => c.place).toList(),
        [
          FarewellMemoryPlace.kiraathane,
          FarewellMemoryPlace.vapur,
          FarewellMemoryPlace.pazar,
          FarewellMemoryPlace.hamam,
          FarewellMemoryPlace.piknik,
          FarewellMemoryPlace.dugun,
          FarewellMemoryPlace.bayram,
          FarewellMemoryPlace.altinGunu,
          FarewellMemoryPlace.mahalleMaci,
          FarewellMemoryPlace.askerUgurlama,
        ],
      );

      // Vedayı atlama doğrudan son ekrana geçer
      vm.skipFarewell();
      expect(vm.phase, AnitkabirPhase.farewell);

      // "Vedayı Tekrar İzle" baştan oynatır
      vm.replayFarewell();
      expect(vm.phase, AnitkabirPhase.sharingSimit);
      expect(audio.shareCalls, 2);
    });

    testWidgets('Home screen removes Miting, enforces 15/35/60/80/110 locks, and Final hides missing stats', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      // Ana menüde Miting / Bonus Pack yok; Piknik 80★, Final 110★ ile kilitli!
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(progressRepository: repo),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Bonus Pack'), findsNothing);
      expect(find.textContaining('Miting'), findsNothing);
      expect(find.textContaining('Anıtkabir'), findsNothing);
      expect(find.text('Göl Kenarı Pikniği'), findsOneWidget);
      expect(find.text('Köy Düğünü'), findsOneWidget);
      expect(find.text('Bayram Sabahı'), findsOneWidget);
      expect(find.text('Final'), findsOneWidget);
      expect(find.text('0/10 · 0/15 ★'), findsNWidgets(10));

      // Final ekranında veri yokken (0 yıldız, 0 simit) istatistik satırları gizlenir ve başlık "Final" olur!
      await tester.pumpWidget(
        MaterialApp(
          home: AnitkabirGameScreen(
            progressRepository: repo,
            initialTotalStars: 0,
            initialTotalSimitsServed: 0,
            initialAimAssist: true,
            initialSoundEnabled: false,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Final'), findsOneWidget);
      expect(find.textContaining('Anıtkabir'), findsNothing);
      expect(find.byKey(const Key('farewell_total_stars_text')), findsNothing);
      expect(find.byKey(const Key('farewell_total_simits_text')), findsNothing);
    });

    test('Stage 1: Simitci2DPainter renders all 5 poses and 0..6 tray stock cleanly', () {
      for (final pose in SimitciPose.values) {
        for (var stock = 0; stock <= 6; stock++) {
          final recorder = ui.PictureRecorder();
          final canvas = Canvas(recorder);
          Simitci2DPainter.draw(
            canvas,
            position: SharedThrowMechanics.playerPos,
            pose: pose,
            aimAngle: -pi / 2,
            chargeValue: pose == SimitciPose.charge ? 0.65 : 0.0,
            traySimits: stock,
            elapsedTime: 1.25,
            outfit: CosmeticsCatalog.masterGold,
            tray: CosmeticsCatalog.goldenTray,
            isGoldenNext: stock == 6,
          );
          final picture = recorder.endRecording();
          expect(picture, isNotNull);
          picture.dispose();
        }
      }
    });

    testWidgets('Stage 2: Best-only star preservation and one-time unlock celebration dialog', (tester) async {
      // Eski kayıttaki yıldızlar korunur ve daha düşük yıldızla tekrar oynanınca düşmez!
      SharedPreferences.setMockInitialValues({
        'level_1_stars': 2,
        'level_2_stars': 2,
        'level_3_stars': 2,
        'level_4_stars': 2,
        'level_5_stars': 2,
        'level_6_stars': 1,
        'level_7_stars': 1,
        'level_8_stars': 1,
        'level_9_stars': 1,
        'level_10_stars': 1, // 10/10 seviye + 15 ★ -> Vapur yeni açıldı!
      });
      final repo = ProgressRepository();

      // Daha düşük yıldızla tekrar kaydetmek en iyi yıldızı düşürmez!
      await repo.saveLevelResult(levelNumber: 1, stars: 1, score: 100);
      expect(await repo.getTotalStars(), 15);
      expect(await repo.getAllChaptersTotalStars(), 15);

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(progressRepository: repo),
        ),
      );
      await tester.pumpAndSettle();

      // Kutlama bildirimi ilk açılışta 1 kez gösterilir!
      expect(find.byKey(const Key('chapter_unlock_celebration_dialog')), findsOneWidget);
      expect(find.text('Yeni Bölüm Açıldı!'), findsOneWidget);
      expect(find.text('Kadıköy–Beşiktaş Vapuru (15 ★)'), findsOneWidget);

      await tester.tap(find.text('Harika!'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('chapter_unlock_celebration_dialog')), findsNothing);

      // İkinci kez çağrıldığında tekrar gösterilmez!
      expect(await repo.consumeNewlyUnlockedChapters(), isEmpty);
    });
  });

  group('Stage 4 — Full 40-level audit, multi-touch, responsive layout & persistence', () {
    test('All 40 levels have valid 1-to-3 star targets and 15/35/60/80 thresholds have zero deadlocks', () {
      expect(LevelCatalog.levels.length, 10);
      expect(VapurLevelCatalog.levels.length, 10);
      expect(PazarLevelCatalog.levels.length, 10);
      expect(HamamLevelCatalog.levels.length, 10);

      for (final l in LevelCatalog.levels) {
        expect(l.shiftDurationSeconds, greaterThanOrEqualTo(30));
        expect(l.twoStarScore, greaterThan(0));
        expect(l.threeStarScore, greaterThan(l.twoStarScore));
      }
      for (final l in VapurLevelCatalog.levels) {
        expect(l.shiftDurationSeconds, greaterThanOrEqualTo(30));
        expect(l.twoStarScore, greaterThan(0));
        expect(l.threeStarScore, greaterThan(l.twoStarScore));
        expect(
          SharedThrowMechanics.calculateStars(
            score: 0,
            lives: 1,
            twoStarScore: l.twoStarScore,
            threeStarScore: l.threeStarScore,
          ),
          1,
        );
        expect(
          SharedThrowMechanics.calculateStars(
            score: l.threeStarScore,
            lives: SharedThrowMechanics.maxLives,
            twoStarScore: l.twoStarScore,
            threeStarScore: l.threeStarScore,
          ),
          3,
        );
      }
      for (final l in PazarLevelCatalog.levels) {
        expect(l.shiftDurationSeconds, greaterThanOrEqualTo(30));
        expect(l.twoStarScore, greaterThan(0));
        expect(l.threeStarScore, greaterThan(l.twoStarScore));
      }
      for (final l in HamamLevelCatalog.levels) {
        expect(l.shiftDurationSeconds, greaterThanOrEqualTo(30));
        expect(l.twoStarScore, greaterThan(0));
        expect(l.threeStarScore, greaterThan(l.twoStarScore));
      }
      expect(PiknikLevelCatalog.levels.length, 10);
      for (final l in PiknikLevelCatalog.levels) {
        expect(l.shiftDurationSeconds, greaterThanOrEqualTo(30));
        expect(l.twoStarScore, greaterThan(0));
        expect(l.threeStarScore, greaterThan(l.twoStarScore));
      }
      expect(DugunLevelCatalog.levels.length, 10);
      for (final l in DugunLevelCatalog.levels) {
        expect(l.shiftDurationSeconds, greaterThanOrEqualTo(30));
        expect(l.twoStarScore, greaterThan(0));
        expect(l.threeStarScore, greaterThan(l.twoStarScore));
      }
      expect(BayramLevelCatalog.levels.length, 10);
      for (final l in BayramLevelCatalog.levels) {
        expect(l.shiftDurationSeconds, greaterThanOrEqualTo(30));
        expect(l.twoStarScore, greaterThan(0));
        expect(l.threeStarScore, greaterThan(l.twoStarScore));
      }

      // Kilitlenme (deadlock) olmaması için her bölüm öncesindeki maksimum yıldız eşiği aşmalıdır:
      expect(10 * 3, greaterThanOrEqualTo(ProgressRepository.vapurUnlockRequiredStars)); // 30 >= 15
      expect(20 * 3, greaterThanOrEqualTo(ProgressRepository.pazarUnlockRequiredStars)); // 60 >= 35
      expect(30 * 3, greaterThanOrEqualTo(ProgressRepository.hamamUnlockRequiredStars)); // 90 >= 60
      expect(40 * 3, greaterThanOrEqualTo(ProgressRepository.piknikUnlockRequiredStars)); // 120 >= 80
      expect(50 * 3, greaterThanOrEqualTo(ProgressRepository.dugunUnlockRequiredStars)); // 150 >= 105
      expect(60 * 3, greaterThanOrEqualTo(ProgressRepository.bayramUnlockRequiredStars)); // 180 >= 130
      expect(70 * 3, greaterThanOrEqualTo(ProgressRepository.altinGunuUnlockRequiredStars)); // 210 >= 160
      expect(80 * 3, greaterThanOrEqualTo(ProgressRepository.mahalleMaciUnlockRequiredStars)); // 240 >= 190
      expect(90 * 3, greaterThanOrEqualTo(ProgressRepository.askerUgurlamaUnlockRequiredStars)); // 270 >= 220
      expect(100 * 3, greaterThanOrEqualTo(ProgressRepository.finalUnlockRequiredStars)); // 300 >= 250
    });

    testWidgets('SingleTouchArena ignores second simultaneous finger to prevent aim jump', (tester) async {
      final downs = <Offset>[];
      final moves = <Offset>[];
      var ups = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              height: 400,
              child: SingleTouchArena(
                onDown: downs.add,
                onMove: moves.add,
                onUp: () => ups++,
                onCancel: () {},
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

      final g1 = await tester.startGesture(const Offset(100, 200), pointer: 1);
      final g2 = await tester.startGesture(const Offset(250, 50), pointer: 2);
      await g2.moveTo(const Offset(260, 60));
      await g2.up();
      await g1.moveTo(const Offset(110, 190));
      await g1.up();

      // İkinci parmak tamamen yok sayıldı!
      expect(downs.length, 1);
      expect(downs.first, const Offset(100, 200));
      expect(moves.length, 1);
      expect(moves.first, const Offset(110, 190));
      expect(ups, 1);
    });

    testWidgets('Narrow phone (320x568), tablet (768x1024), large font & Privacy Policy dialog have zero overflows', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();

      for (final size in const [Size(320, 568), Size(768, 1024)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        for (final screen in [
          IntroScreen(progressRepository: repo),
          HomeScreen(progressRepository: repo),
          LevelSelectScreen(progressRepository: repo),
          CosmeticsScreen(progressRepository: repo),
          AnitkabirGameScreen(
            progressRepository: repo,
            initialTotalStars: 80,
            initialTotalSimitsServed: 420,
            initialAimAssist: true,
            initialSoundEnabled: false,
          ),
        ]) {
          await tester.pumpWidget(
            MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: const TextScaler.linear(1.2),
                ),
                child: child!,
              ),
              home: screen,
            ),
          );
          await tester.pump(const Duration(milliseconds: 50));
          expect(tester.takeException(), isNull);
        }
      }

      // Gizlilik Politikası penceresi açılıp kapanabiliyor
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(MaterialApp(home: HomeScreen(progressRepository: repo)));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('home_privacy_policy_button')));
      await tester.tap(find.byKey(const Key('home_privacy_policy_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('privacy_policy_dialog')), findsOneWidget);
      await tester.tap(find.text('Kapat'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('privacy_policy_dialog')), findsNothing);

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    test('Persistence survives fresh ProgressRepository instance (simulated app restart)', () async {
      SharedPreferences.setMockInitialValues({});
      final repo1 = ProgressRepository();
      await repo1.saveLevelResult(levelNumber: 1, stars: 3, score: 1500);
      await repo1.savePazarLevelResult(levelNumber: 1, stars: 2, score: 1200);
      await repo1.saveHamamLevelResult(levelNumber: 1, stars: 3, score: 1700);
      await repo1.setSoundEnabled(false);
      await repo1.recordServedSimits(25);
      await repo1.saveCosmeticLoadout(
        const CosmeticLoadout(
          outfit: CosmeticsCatalog.navyVest,
          tray: CosmeticsCatalog.copperTray,
          decor: CosmeticsCatalog.winterStove,
        ),
      );

      // Yeni repo örneği (uygulama yeniden başlatma simülasyonu)
      final repo2 = ProgressRepository();
      expect(await repo2.getAllChaptersTotalStars(), 8);
      expect(await repo2.getHighestUnlockedLevel(), 2);
      expect(await repo2.getPazarHighestUnlockedLevel(), 2);
      expect(await repo2.getHamamHighestUnlockedLevel(), 2);
      expect(await repo2.getSoundEnabled(), isFalse);
      expect(await repo2.getTotalSimitsServed(), 25);
      final loadout = await repo2.loadCosmeticLoadout();
      expect(loadout.outfit.id, CosmeticsCatalog.navyVest.id);
      expect(loadout.tray.id, CosmeticsCatalog.copperTray.id);
    });

    testWidgets('Stage 1: Privacy policy URL hides button when empty and shows when set; Ad privacy options respects UMP flag', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      var privacyFormCalls = 0;

      // 1) URL boş & isPrivacyOptionsRequired == false -> iki buton da gizli
      final consentHidden = AdConsentService(
        overrideSupported: true,
        checkPrivacyOptionsRequired: () async => false,
        presentPrivacyOptionsForm: () async => privacyFormCalls++,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            progressRepository: repo,
            consentService: consentHidden,
            privacyPolicyUrlOverride: '',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home_ad_privacy_options_button')), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('home_privacy_policy_button')));
      await tester.tap(find.byKey(const Key('home_privacy_policy_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('open_privacy_policy_url_button')), findsNothing);
      expect(find.textContaining('Google Play Console'), findsNothing); // geliştirici notu yok!
      await tester.tap(find.text('Kapat'));
      await tester.pumpAndSettle();

      // 2) URL dolu & isPrivacyOptionsRequired == true -> iki buton da görünür ve formu çağırır
      final consentRequired = AdConsentService(
        overrideSupported: true,
        checkPrivacyOptionsRequired: () async => true,
        presentPrivacyOptionsForm: () async => privacyFormCalls++,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            key: const ValueKey('home_privacy_required'),
            progressRepository: repo,
            consentService: consentRequired,
            privacyPolicyUrlOverride: 'https://example.com/privacy',
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('home_ad_privacy_options_button')));
      expect(find.byKey(const Key('home_ad_privacy_options_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('home_ad_privacy_options_button')));
      await tester.pumpAndSettle();
      expect(privacyFormCalls, 1);

      await tester.ensureVisible(find.byKey(const Key('home_privacy_policy_button')));
      await tester.tap(find.byKey(const Key('home_privacy_policy_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('open_privacy_policy_url_button')), findsOneWidget);
    });

    test('Stage 2: Daily quest progresses across Vapur, Pazar, Hamam without double-counting after revive', () async {
      // 1) Vapur: serve 1 seagull, lose, revive once (max 1), lose again -> total served counted ONCE!
      SharedPreferences.setMockInitialValues({});
      final vapurRepo = ProgressRepository();
      final vVm = VapurViewModel(
        level: VapurLevelCatalog.byNumber(1),
        progressRepository: vapurRepo,
        random: Random(7),
        enableHaptics: false,
      );
      vVm.startLevel();
      // Feed 1 seagull
      final target = vVm.seagulls.first;
      vVm.onPointerDown(target.targetShadowCenter);
      var guard = 0;
      while (!identical(vVm.lockedSeagull, target) && guard < 200) {
        vVm.tick(0.01);
        guard++;
      }
      vVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        vVm.tick(0.03);
      }
      expect(vVm.servedCount, greaterThanOrEqualTo(1));
      final vapurServed = vVm.servedCount;

      // Force defeat by draining patience
      for (var i = 0; i < 120 && vVm.phase == GamePhase.playing; i++) {
        for (final g in vVm.seagulls) {
          g.patienceLeft = 0.01;
        }
        vVm.tick(0.05);
      }
      expect(vVm.phase, GamePhase.lost);
      expect(vVm.canUseRewardedRevive, isTrue);

      // Revive once -> succeeds, second revive must be denied
      expect(vVm.reviveWithRewardedLife(), isTrue);
      expect(vVm.phase, GamePhase.playing);
      expect(vVm.lives, 1);
      expect(vVm.canUseRewardedRevive, isFalse);
      expect(vVm.reviveWithRewardedLife(), isFalse);

      // Force second defeat without extra serves -> must NOT double-count served simits
      for (var i = 0; i < 120 && vVm.phase == GamePhase.playing; i++) {
        for (final g in vVm.seagulls) {
          g.patienceLeft = 0.01;
        }
        vVm.tick(0.05);
      }
      expect(vVm.phase, GamePhase.lost);
      expect(vVm.canUseRewardedRevive, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(await vapurRepo.getTotalSimitsServed(), vapurServed);

      // 2) Pazar: serve 1 customer, lose, revive once, lose again -> counted ONCE & quest updated
      SharedPreferences.setMockInitialValues({});
      final pazarRepo = ProgressRepository();
      final pVm = PazarViewModel(
        level: PazarLevelCatalog.byNumber(1),
        progressRepository: pazarRepo,
        random: Random(11),
        enableHaptics: false,
      );
      pVm.startLevel();
      final pTarget = pVm.customers.first;
      pVm.onPointerDown(pTarget.position);
      guard = 0;
      while (!identical(pVm.lockedCustomer, pTarget) && guard < 200) {
        pVm.tick(0.01);
        guard++;
      }
      pVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        pVm.tick(0.03);
      }
      expect(pVm.servedCount, 1);
      for (var i = 0; i < 120 && pVm.phase == GamePhase.playing; i++) {
        for (final c in pVm.customers) {
          c.patienceLeft = 0.01;
        }
        pVm.tick(0.05);
      }
      expect(pVm.phase, GamePhase.lost);
      expect(pVm.canUseRewardedRevive, isTrue);
      expect(pVm.reviveWithRewardedLife(), isTrue);
      expect(pVm.canUseRewardedRevive, isFalse);
      for (var i = 0; i < 120 && pVm.phase == GamePhase.playing; i++) {
        for (final c in pVm.customers) {
          c.patienceLeft = 0.01;
        }
        pVm.tick(0.05);
      }
      expect(pVm.phase, GamePhase.lost);
      await Future<void>.delayed(Duration.zero);
      expect(await pazarRepo.getTotalSimitsServed(), 1);
      final pQuest = await pazarRepo.loadDailyQuest(DateTime(2026, 4, 15));
      // Quest may be served, combo, or shift; regardless total served is exact and never doubled.
      expect(pQuest.progress, greaterThanOrEqualTo(0));

      // 3) Hamam: serve 1 bather, lose, revive once, lose again -> counted ONCE!
      SharedPreferences.setMockInitialValues({});
      final hamamRepo = ProgressRepository();
      final hVm = HamamViewModel(
        level: HamamLevelCatalog.byNumber(1),
        progressRepository: hamamRepo,
        random: Random(13),
        enableHaptics: false,
      );
      hVm.startLevel();
      final hTarget = hVm.bathers.first;
      hVm.onPointerDown(hTarget.position);
      guard = 0;
      while (!identical(hVm.lockedBather, hTarget) && guard < 200) {
        hVm.tick(0.01);
        guard++;
      }
      hVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        hVm.tick(0.03);
      }
      expect(hVm.servedCount, 1);
      for (var i = 0; i < 120 && hVm.phase == GamePhase.playing; i++) {
        for (final b in hVm.bathers) {
          b.patienceLeft = 0.01;
        }
        hVm.tick(0.05);
      }
      expect(hVm.phase, GamePhase.lost);
      expect(hVm.canUseRewardedRevive, isTrue);
      expect(hVm.reviveWithRewardedLife(), isTrue);
      expect(hVm.canUseRewardedRevive, isFalse);
      for (var i = 0; i < 120 && hVm.phase == GamePhase.playing; i++) {
        for (final b in hVm.bathers) {
          b.patienceLeft = 0.01;
        }
        hVm.tick(0.05);
      }
      expect(hVm.phase, GamePhase.lost);
      await Future<void>.delayed(Duration.zero);
      expect(await hamamRepo.getTotalSimitsServed(), 1);

      // 4) Daily quest specifically verifies servedDelta accumulation across chapters on a serve quest date
      SharedPreferences.setMockInitialValues({});
      final qRepo = ProgressRepository();
      // Find a date whose daily quest is serveSimits
      var serveDate = DateTime(2026, 4, 1);
      while ((await qRepo.loadDailyQuest(serveDate)).type != DailyQuestType.serveSimits) {
        serveDate = serveDate.add(const Duration(days: 1));
      }
      await qRepo.recordDailyQuestProgress(
        servedDelta: 4,
        bestCombo: 2,
        completedShift: false,
        now: serveDate,
      );
      await qRepo.recordDailyQuestProgress(
        servedDelta: 3,
        bestCombo: 2,
        completedShift: false,
        now: serveDate,
      );
      final qState = await qRepo.loadDailyQuest(serveDate);
      expect(qState.progress, 7);

      // 5) Kıraathane ambience asset exists and is valid non-empty MP3
      final ambienceFile = File('assets/audio/ambience/kiraathane_loop.mp3');
      expect(ambienceFile.existsSync(), isTrue);
      expect(ambienceFile.lengthSync(), greaterThan(50000));
    });

    testWidgets('Stage 3: Second finger shoos obstacle while first finger keeps charging without aim shift', (tester) async {
      tester.view.physicalSize = const Size(
        SharedThrowMechanics.worldWidth,
        SharedThrowMechanics.worldHeight,
      );
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final pVm = PazarViewModel(
        level: PazarLevelCatalog.byNumber(7),
        random: Random(77),
        enableHaptics: false,
      );
      pVm.startLevel();
      // Wait for Street Kid to appear
      for (var i = 0; i < 200 && pVm.activeStreetKid == null; i++) {
        for (final c in pVm.customers) {
          c.patienceLeft = c.patienceMax;
        }
        pVm.tick(0.05);
      }
      expect(pVm.activeStreetKid, isNotNull);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: SharedThrowMechanics.worldWidth,
              height: SharedThrowMechanics.worldHeight,
              child: SingleTouchArena(
                onDown: pVm.onPointerDown,
                onMove: pVm.onPointerMove,
                onUp: pVm.onPointerUp,
                onCancel: pVm.onPointerCancel,
                onSecondaryDown: pVm.onSecondaryPointerDown,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
      );

      // 1st finger starts charging aim at (195, 320)
      final g1 = await tester.startGesture(const Offset(195, 320), pointer: 10);
      pVm.tick(0.2);
      expect(pVm.isCharging, isTrue);
      final aimBefore = pVm.aimAngle;
      final chargeBefore = pVm.chargeValue;
      final kidPos = pVm.activeStreetKid!.position;

      // 2nd finger taps Street Kid -> shoos kid WITHOUT cancelling charge or shifting aim!
      final g2 = await tester.startGesture(kidPos, pointer: 11);
      await g2.up();
      expect(pVm.streetKidsShooedCount, 1);
      expect(pVm.isCharging, isTrue);
      expect(pVm.aimAngle, closeTo(aimBefore, 0.0001));
      expect(pVm.chargeValue, closeTo(chargeBefore, 0.0001));

      // 1st finger continues & releases to throw cleanly
      await g1.up();
      expect(pVm.isCharging, isFalse);
      expect(pVm.throwsCount, 1);
    });

    test('Store compliance: iPad sharePositionOrigin, PrivacyInfo.xcprivacy, Info.plist & AndroidManifest queries', () async {
      ShareParams? captured;
      final shareService = ScoreShareService(
        shareFn: (params) async {
          captured = params;
          return const ShareResult('ok', ShareResultStatus.success);
        },
      );
      final ok = await shareService.shareScoreText(text: 'Simit-chi 1500 p');
      expect(ok, isTrue);
      expect(captured?.sharePositionOrigin, isNotNull);

      final privacyManifest = File('ios/Runner/PrivacyInfo.xcprivacy');
      expect(privacyManifest.existsSync(), isTrue);
      final privacyXml = privacyManifest.readAsStringSync();
      expect(privacyXml, contains('NSPrivacyAccessedAPICategoryUserDefaults'));
      expect(privacyXml, contains('CA92.1'));

      final infoPlist = File('ios/Runner/Info.plist').readAsStringSync();
      expect(infoPlist, contains('<key>UIRequiresFullScreen</key>'));
      expect(infoPlist, contains('<key>ITSAppUsesNonExemptEncryption</key>'));
      expect(infoPlist, contains('<key>NSUserTrackingUsageDescription</key>'));

      final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
      expect(manifest, contains('android:scheme="https"'));
    });

    testWidgets('App-level polish: HomeScreen reacts to late UMP consent update & Tellak DESTUR audio exists', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      var privacyRequiredNow = false;
      final consent = AdConsentService(
        overrideSupported: true,
        gatherPlatformConsent: () async {
          privacyRequiredNow = true;
          return true;
        },
        checkPrivacyOptionsRequired: () async => privacyRequiredNow,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: HomeScreen(
            progressRepository: repo,
            consentService: consent,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home_ad_privacy_options_button')), findsNothing);

      // Consent completes AFTER HomeScreen already mounted -> button appears automatically!
      await consent.gatherConsent();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home_ad_privacy_options_button')), findsOneWidget);

      final tellakFile = File('assets/audio/hamam/tellak_destuur.mp3');
      expect(tellakFile.existsSync(), isTrue);
      expect(tellakFile.lengthSync(), greaterThan(5000));
    });
  });

  group('Göl Kenarı Pikniği (5th chapter — 10 levels, targets, obstacles, watermelon, kite, locks)', () {
    test('Catalog target & obstacle progression rules and full reachability within maxThrowDistance', () {
      expect(PiknikLevelCatalog.levels.length, 10);

      // Tüm sabit ve hareketli hedef bölgeleri ve gölde karpuz menzil içinde!
      for (final pt in [
        PiknikLayout.enistePos,
        ...PiknikLayout.blanketSeats,
        PiknikLayout.hammockCenter,
        Offset(
          PiknikLayout.hammockCenter.dx - PiknikLayout.hammockSwingRangeX,
          PiknikLayout.hammockCenter.dy,
        ),
        Offset(
          PiknikLayout.hammockCenter.dx + PiknikLayout.hammockSwingRangeX,
          PiknikLayout.hammockCenter.dy,
        ),
        Offset(PiknikLayout.watermelonMinX, PiknikLayout.watermelonSwimY),
        Offset(PiknikLayout.watermelonMaxX, PiknikLayout.watermelonSwimY),
        for (final y in PiknikLayout.kidsLaneYs) Offset(PiknikLayout.kidsMinX, y),
        for (final y in PiknikLayout.kidsLaneYs) Offset(PiknikLayout.kidsMaxX, y),
      ]) {
        final dist = (pt - SharedThrowMechanics.playerPos).distance;
        expect(
          dist,
          lessThanOrEqualTo(SharedThrowMechanics.maxThrowDistance),
          reason: 'Out of throw range: $pt ($dist px)',
        );
      }

      // Seviye 1: yalnızca Enişte + Teyze (ek misafir, hamak, çocuk, engel, karpuz yok)
      final l1 = PiknikLevelCatalog.byNumber(1);
      expect(l1.totalBlanketSeats, 1);
      expect(l1.hasHammockUncle, isFalse);
      expect(l1.playingKidsCount, 0);
      expect(l1.hasSmoke, isFalse);
      expect(l1.hasBallBonk, isFalse);
      expect(l1.hasKite, isFalse);
      expect(l1.hasSemaverciAndWatermelon, isFalse);

      // Sofraya +1 kişi: Lv 2 (2), Lv 4 (3), Lv 6 (4), Lv 8 (5 — maks 5 kişi!)
      expect(PiknikLevelCatalog.byNumber(2).totalBlanketSeats, 2);
      expect(PiknikLevelCatalog.byNumber(4).totalBlanketSeats, 3);
      expect(PiknikLevelCatalog.byNumber(6).totalBlanketSeats, 4);
      expect(PiknikLevelCatalog.byNumber(8).totalBlanketSeats, 5);
      expect(PiknikLevelCatalog.byNumber(10).totalBlanketSeats, 5);

      // Engellerin açılış seviyeleri: Sis Lv 3, Top Lv 6 (çocuklarla aynı!), Uçurtma Lv 7
      expect(PiknikLevelCatalog.byNumber(2).hasSmoke, isFalse);
      expect(PiknikLevelCatalog.byNumber(3).hasSmoke, isTrue);
      expect(PiknikLevelCatalog.byNumber(5).hasBallBonk, isFalse);
      expect(PiknikLevelCatalog.byNumber(5).playingKidsCount, 0);
      expect(PiknikLevelCatalog.byNumber(6).hasBallBonk, isTrue);
      expect(PiknikLevelCatalog.byNumber(6).playingKidsCount, 2);
      expect(PiknikLevelCatalog.byNumber(6).hasKite, isFalse);
      expect(PiknikLevelCatalog.byNumber(7).hasKite, isTrue);

      // Hamak Lv 4+, Karpuz Lv 5+ (Lv 5-6: 1 kez, Lv 7-10: 1-2 kez), 3 çocuk Lv 9+
      expect(PiknikLevelCatalog.byNumber(3).hasHammockUncle, isFalse);
      expect(PiknikLevelCatalog.byNumber(4).hasHammockUncle, isTrue);
      expect(PiknikLevelCatalog.byNumber(4).hasSemaverciAndWatermelon, isFalse);
      expect(PiknikLevelCatalog.byNumber(5).hasSemaverciAndWatermelon, isTrue);
      expect(PiknikLevelCatalog.byNumber(5).maxWatermelons, 1);
      expect(PiknikLevelCatalog.byNumber(6).maxWatermelons, 1);
      expect(PiknikLevelCatalog.byNumber(7).maxWatermelons, 2);
      expect(PiknikLevelCatalog.byNumber(8).playingKidsCount, 2);
      expect(PiknikLevelCatalog.byNumber(9).playingKidsCount, 3);
      expect(PiknikLevelCatalog.byNumber(10).playingKidsCount, 3);

      // Hareket hızları seviye ilerledikçe artar
      expect(
        PiknikLevelCatalog.byNumber(10).hammockSpeed,
        greaterThan(PiknikLevelCatalog.byNumber(4).hammockSpeed),
      );
      expect(
        PiknikLevelCatalog.byNumber(10).kidsSpeed,
        greaterThan(PiknikLevelCatalog.byNumber(6).kidsSpeed),
      );

      // Yakın göl, göl kıyısındaki semaverci çocuk ve alt alta dikey hamak ağaçları
      expect(PiknikLayout.lakeBottomY, greaterThanOrEqualTo(240.0));
      expect(
        (PiknikLayout.semaverBoyPos.dy - PiknikLayout.lakeBottomY).abs(),
        lessThanOrEqualTo(24.0),
      );
      expect(
        PiknikLayout.hammockTopPost.dx,
        equals(PiknikLayout.hammockBottomPost.dx),
      );
      expect(
        PiknikLayout.hammockTopPost.dy,
        lessThan(PiknikLayout.hammockBottomPost.dy),
      );

      // Tüm bölümlerdeki engel uyarı pankartları ayrı renklere sahiptir ve hatasız çizilir
      final allThemes = [
        ObstacleAlertTheme.fanGust,
        ObstacleAlertTheme.tableCat,
        ObstacleAlertTheme.fishingRod,
        ObstacleAlertTheme.rivalCouple,
        ObstacleAlertTheme.deckCat,
        ObstacleAlertTheme.bosphorusFog,
        ObstacleAlertTheme.passingFerry,
        ObstacleAlertTheme.zabita,
        ObstacleAlertTheme.streetKid,
        ObstacleAlertTheme.pazarWind,
        ObstacleAlertTheme.soapWarning,
        ObstacleAlertTheme.soapSlip,
        ObstacleAlertTheme.tellak,
        ObstacleAlertTheme.pestemal,
        ObstacleAlertTheme.mangalSmoke,
        ObstacleAlertTheme.ballBonk,
        ObstacleAlertTheme.flyingKite,
        ObstacleAlertTheme.lakeWatermelon,
      ];
      // Her bölüm içi engel renkleri birbirinden farklıdır
      expect(
        {
          ObstacleAlertTheme.mangalSmoke.topColor,
          ObstacleAlertTheme.ballBonk.topColor,
          ObstacleAlertTheme.flyingKite.topColor,
          ObstacleAlertTheme.lakeWatermelon.topColor,
        }.length,
        4,
      );
      expect(
        {
          ObstacleAlertTheme.soapWarning.topColor,
          ObstacleAlertTheme.soapSlip.topColor,
          ObstacleAlertTheme.tellak.topColor,
          ObstacleAlertTheme.pestemal.topColor,
        }.length,
        4,
      );
      expect(
        {
          ObstacleAlertTheme.zabita.topColor,
          ObstacleAlertTheme.streetKid.topColor,
          ObstacleAlertTheme.pazarWind.topColor,
        }.length,
        3,
      );
      expect(
        {
          ObstacleAlertTheme.fishingRod.topColor,
          ObstacleAlertTheme.rivalCouple.topColor,
          ObstacleAlertTheme.deckCat.topColor,
          ObstacleAlertTheme.bosphorusFog.topColor,
          ObstacleAlertTheme.passingFerry.topColor,
        }.length,
        5,
      );
      final rec = ui.PictureRecorder();
      final canvas = Canvas(rec);
      for (final th in allThemes) {
        ObstacleAlertBannerPainter.draw(
          canvas,
          center: const Offset(195, 200),
          title: 'TEST UYARI!',
          subtitle: 'Alt bilgi metni',
          theme: th,
          elapsedTime: 1.25,
        );
      }
      rec.endRecording().dispose();

      // Mangal dumanı aktifken nişan sapması üreterek nişan almayı zorlaştırır
      final smokeCheck = MangalSmokeEvent(phase: MangalSmokePhase.active);
      smokeCheck.activeRemaining = smokeCheck.activeDuration - 1.2;
      smokeCheck.driftPhase = 0.5;
      expect(smokeCheck.aimDriftRadians.abs(), greaterThan(0.01));
      expect(smokeCheck.chargeDriftDelta.abs(), greaterThan(0.001));

      // Üretilen telifsiz piknik ortam sesi mevcut
      final amb = File('assets/audio/piknik/piknik_ambience.mp3');
      expect(amb.existsSync(), isTrue);
      expect(amb.lengthSync(), greaterThan(30000));
    });

    test('All 10 Piknik levels can reach 3 stars with simulated perfect play & never overlap two obstacles', () {
      for (final def in PiknikLevelCatalog.levels) {
        final vm = PiknikViewModel(
          level: def,
          random: Random(100 + def.levelNumber),
          enableHaptics: false,
          enableMechanicTips: false,
        );
        vm.startLevel();

        var guard = 0;
        while (vm.phase == GamePhase.playing && guard < 4000) {
          guard++;
          // İki engel asla aynı anda başlamaz!
          expect(vm.activeObstacleCount, lessThanOrEqualTo(1));

          // Uçurtma ekranı kapattıysa hemen aşağı kaydırarak kaldır
          if (vm.isKiteCovered) {
            vm.onPointerDown(const Offset(195, 280));
            vm.onPointerMove(const Offset(195, 360));
            vm.onPointerUp();
          }

          // Bekleyen en acil hedefe mükemmel nişan al ve at (hareketli hedeflerde uçuş öngörüsüyle)
          if (!vm.isCharging && vm.canThrowNow && vm.simits.isEmpty) {
            final waiting = vm.targets
                .where((t) => t.status == PiknikTargetStatus.waiting)
                .toList()
              ..sort((a, b) => a.patienceLeft.compareTo(b.patienceLeft));
            if (waiting.isNotEmpty) {
              final target = waiting.first;

              Offset aimPointFor(PiknikTargetInstance t) {
                if (!t.isMoving) return t.position;
                final dist =
                    (t.position - SharedThrowMechanics.playerPos).distance;
                final approxCharge =
                    ((dist - SharedThrowMechanics.minThrowDistance) /
                            (SharedThrowMechanics.maxThrowDistance -
                                SharedThrowMechanics.minThrowDistance))
                        .clamp(0.0, 1.0);
                final flightSec =
                    SharedThrowMechanics.flightDurationForCharge(approxCharge);
                if (t.kind == PiknikTargetKind.playingChild) {
                  final predX = (t.position.dx + t.moveDirX * t.moveSpeed * flightSec)
                      .clamp(PiknikLayout.kidsMinX, PiknikLayout.kidsMaxX);
                  return Offset(predX, t.position.dy);
                }
                if (t.kind == PiknikTargetKind.hammockUncle) {
                  final nextPhase = t.swingPhase + t.moveSpeed * flightSec;
                  final predX = PiknikLayout.hammockCenter.dx +
                      sin(nextPhase) * PiknikLayout.hammockSwingRangeX;
                  final predY = PiknikLayout.hammockCenter.dy +
                      (1.0 - cos(nextPhase).abs()) * 6.5;
                  return Offset(predX, predY);
                }
                return t.position;
              }

              final initialAim = aimPointFor(target);
              vm.onPointerDown(initialAim);
              var chargeGuard = 0;
              while (vm.isCharging && chargeGuard < 220) {
                final aim = aimPointFor(target);
                vm.onPointerMove(aim);
                if ((vm.predictedLandingPoint - aim).distance <= 14.0) {
                  break;
                }
                vm.tick(0.01);
                chargeGuard++;
              }
              if (vm.isCharging) {
                vm.onPointerUp();
              } else {
                vm.onPointerCancel();
              }
            }
          }

          vm.tick(0.03);
        }

        expect(
          vm.phase,
          GamePhase.won,
          reason: 'Piknik Lv ${def.levelNumber} should be winnable',
        );
        expect(
          vm.earnedStars,
          3,
          reason:
              'Piknik Lv ${def.levelNumber} perfect play got score=${vm.score} (need ${def.threeStarScore}) lives=${vm.lives}',
        );
      }
    });

    test('Watermelon gives +1 life up to max 5 without adding score/servedCount; miss has zero penalty', () {
      final vm = PiknikViewModel(
        level: PiknikLevelCatalog.byNumber(5),
        random: Random(55),
        enableHaptics: false,
      );
      vm.startLevel();

      // Karpuz çıkana kadar ilerlet (sabrı koru)
      for (var i = 0; i < 600 && vm.activeWatermelon == null; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeWatermelon, isNotNull);
      expect(vm.topNotice?.text, 'Karpuz göle kaçtı, kurtar!');
      expect(vm.activeWatermelon!.isDropping, isTrue);

      // Karpuz semaverci çocuğun elinden göle düşsün (0.5 sn)
      for (var i = 0; i < 12 && vm.activeWatermelon!.isDropping; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeWatermelon!.isDropping, isFalse);

      final scoreBefore = vm.score;
      final servedBefore = vm.servedCount;
      final livesBefore = vm.lives; // 3

      // Karpuza simit isabet ettir!
      final melon = vm.activeWatermelon!;
      final lockedPos = melon.position;
      vm.onPointerDown(lockedPos);
      var guard = 0;
      while (!vm.isLockedOnWatermelon && guard < 260) {
        melon.position = lockedPos;
        vm.onPointerMove(lockedPos);
        vm.tick(0.01);
        guard++;
      }
      expect(vm.isLockedOnWatermelon, isTrue);
      vm.onPointerUp();
      for (var i = 0; i < 80 && !melon.rescued; i++) {
        melon.position = lockedPos;
        vm.tick(0.02);
      }

      expect(melon.rescued, isTrue);
      expect(vm.watermelonRescuedCount, 1);
      expect(vm.lives, livesBefore + 1); // +1 can!
      expect(vm.score, scoreBefore); // Skor sayacına EKLEMEZ!
      expect(vm.servedCount, servedBefore); // Hedef sayacına SAYILMAZ!

      // Maksimum can sınırı (5) aşılmaz & kaçırılan karpuzda ceza yoktur
      final vmMax = PiknikViewModel(
        level: PiknikLevelCatalog.byNumber(7),
        random: Random(77),
        enableHaptics: false,
      );
      vmMax.startLevel();
      for (var i = 0; i < 600 && vmMax.activeWatermelon == null; i++) {
        for (final t in vmMax.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vmMax.tick(0.05);
      }
      expect(vmMax.activeWatermelon, isNotNull);
      final livesBeforeExit = vmMax.lives;
      // Karpuzun ekrandan çıkmasına izin ver -> ceza yok!
      for (var i = 0; i < 300 && vmMax.activeWatermelon != null; i++) {
        for (final t in vmMax.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vmMax.tick(0.05);
      }
      expect(vmMax.activeWatermelon, isNull);
      expect(vmMax.lives, livesBeforeExit);
    });

    test('Kite obstacle covers screen, slows time to 0.5x, and swiping down dismisses without counting as throw', () {
      final vm = PiknikViewModel(
        level: PiknikLevelCatalog.byNumber(7),
        random: Random(701),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1200 && !vm.isKiteCovered; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isKiteCovered, isTrue);
      expect(vm.currentTimeFlowFactor, 0.5);

      final throwsBefore = vm.throwsCount;
      vm.onPointerDown(const Offset(195, 260));
      vm.onPointerMove(const Offset(195, 340));
      vm.onPointerUp();

      expect(vm.isKiteCovered, isFalse);
      expect(vm.kiteSwipedDismissCount, 1);
      expect(vm.throwsCount, throwsBefore); // Atış sayılmaz!
      expect(vm.currentTimeFlowFactor, 1.0);
    });

    test('Piknik persistence, 150-star sum, legacy 80-star Final unlock preservation, daily quest & revive', () async {
      // 1) Eski 80★ ile Final'i açmış oyuncunun kilidi 110★ eşiğine rağmen KORUNUR!
      SharedPreferences.setMockInitialValues({
        'celebrated_unlock_final': true,
        'level_1_stars': 3,
      });
      final legacyRepo = ProgressRepository();
      expect(await legacyRepo.isFinalChapterUnlocked(), isTrue);
      final legacyStatus = await legacyRepo.getFinalAnitkabirUnlockStatus();
      expect(legacyStatus.isUnlocked, isTrue);
      expect(legacyStatus.remainingStars, 0);

      // 2) Piknik ilerleme kaydı, ardışık kilit, 150★ toplamı ve kutlama
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      for (var n = 1; n <= 10; n++) {
        await repo.saveLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveVapurLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePazarLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveHamamLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePiknikLevelResult(levelNumber: n, stars: 3, score: 2500);
      }
      expect(await repo.getPiknikTotalStars(), 30);
      expect(await repo.getPiknikHighestUnlockedLevel(), 10);
      expect(await repo.isPiknikCompleted(), isTrue);
      expect(await repo.getAllChaptersTotalStars(), 150);

      final celebrations = await repo.consumeNewlyUnlockedChapters();
      expect(celebrations.map((c) => c.id), contains('piknik'));
      expect(celebrations.map((c) => c.id), contains('dugun'));

      // 3) Piknik ödüllü ek can (en fazla 1 kez) ve çift sayımsız günlük görev
      SharedPreferences.setMockInitialValues({});
      final qRepo = ProgressRepository();
      final pVm = PiknikViewModel(
        level: PiknikLevelCatalog.byNumber(1),
        progressRepository: qRepo,
        random: Random(19),
        enableHaptics: false,
      );
      pVm.startLevel();
      final target = pVm.targets.first;
      pVm.onPointerDown(target.position);
      var guard = 0;
      while (!identical(pVm.lockedTarget, target) && guard < 200) {
        pVm.tick(0.01);
        guard++;
      }
      pVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        pVm.tick(0.03);
      }
      expect(pVm.servedCount, 1);

      for (var i = 0; i < 120 && pVm.phase == GamePhase.playing; i++) {
        for (final t in pVm.targets) {
          t.patienceLeft = 0.01;
        }
        pVm.tick(0.05);
      }
      expect(pVm.phase, GamePhase.lost);
      expect(pVm.canUseRewardedRevive, isTrue);
      expect(pVm.reviveWithRewardedLife(), isTrue);
      expect(pVm.canUseRewardedRevive, isFalse);
      for (var i = 0; i < 120 && pVm.phase == GamePhase.playing; i++) {
        for (final t in pVm.targets) {
          t.patienceLeft = 0.01;
        }
        pVm.tick(0.05);
      }
      await Future<void>.delayed(Duration.zero);
      expect(await qRepo.getTotalSimitsServed(), 1);

      // 4) PiknikPainter hatasız çizer
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      PiknikPainter(vm: pVm).paint(
        canvas,
        const Size(
          SharedThrowMechanics.worldWidth,
          SharedThrowMechanics.worldHeight,
        ),
      );
      final pic = recorder.endRecording();
      pic.dispose();
    });

    test('Piknik voice lines: coverage, unique filenames, gender match, non-repeating variants & mute safety', () {
      // 1) Her rol ve durum (thanks/miss) için en az 1 replik bulunur
      for (final role in PiknikVoiceRole.values) {
        for (final mood in PiknikVoiceMood.values) {
          final bucket = PiknikVoiceLines.forRoleAndMood(role, mood);
          expect(
            bucket,
            isNotEmpty,
            reason: 'Missing lines for ${role.slug}/${mood.slug}',
          );
          for (final line in bucket) {
            // Çocuklar için 3 varyant (_a, _b, _c), diğerleri için en az 2 varyant (_a, _b)
            final expectedVariants = role == PiknikVoiceRole.cocuk ? 3 : 2;
            expect(line.variants.length, greaterThanOrEqualTo(expectedVariants));
          }
        }
      }

      // 2) Tüm dosya adları benzersiz, yalnızca [a-z0-9_.] içerir ve diskte >512B mevcuttur
      final allPaths = PiknikVoiceLines.allAssetPaths;
      expect(allPaths.length, 84);
      expect(allPaths.toSet().length, allPaths.length);
      final validFileRegex = RegExp(r'^audio/piknik/piknik_[a-z0-9_]+\.mp3$');
      for (final relPath in allPaths) {
        expect(validFileRegex.hasMatch(relPath), isTrue, reason: relPath);
        final file = File('assets/$relPath');
        expect(file.existsSync(), isTrue, reason: 'Missing assets/$relPath');
        expect(file.lengthSync(), greaterThan(512), reason: 'Empty assets/$relPath');
      }

      // 3) Karakter cinsiyeti ile ses rolü uyumu (sofradaki kadın -> sofra_kadin, erkek -> sofra_erkek)
      expect(
        PiknikVoiceLines.roleForTarget(
          PiknikTargetKind.eniste,
          PiknikCharacterProfile.eniste,
        ),
        PiknikVoiceRole.eniste,
      );
      expect(
        PiknikVoiceLines.roleForTarget(
          PiknikTargetKind.teyze,
          PiknikCharacterProfile.teyze,
        ),
        PiknikVoiceRole.sofraKadin,
      );
      for (final guest in PiknikCharacterProfile.blanketGuests) {
        final mapped = PiknikVoiceLines.roleForTarget(
          PiknikTargetKind.blanketGuest,
          guest,
        );
        expect(
          mapped,
          guest.isFemale
              ? PiknikVoiceRole.sofraKadin
              : PiknikVoiceRole.sofraErkek,
        );
      }
      expect(
        PiknikVoiceLines.roleForTarget(
          PiknikTargetKind.hammockUncle,
          PiknikCharacterProfile.hammockUncle,
        ),
        PiknikVoiceRole.hamak,
      );
      expect(
        PiknikVoiceLines.roleForTarget(
          PiknikTargetKind.playingChild,
          PiknikCharacterProfile.kids.first,
        ),
        PiknikVoiceRole.cocuk,
      );

      // 4) Aynı repliğin aynı varyantı art arda seçilmez (2 ve 3 varyantlı replikler)
      final svc = PiknikAudioService(enabled: false, random: Random(42));
      for (final sample in [
        PiknikVoiceLines.forRoleAndMood(PiknikVoiceRole.eniste, PiknikVoiceMood.thanks).first,
        PiknikVoiceLines.forRoleAndMood(PiknikVoiceRole.cocuk, PiknikVoiceMood.thanks).first,
      ]) {
        String? prev;
        for (var i = 0; i < 20; i++) {
          final next = svc.pickVariantAssetPath(sample);
          expect(next, isNot(equals(prev)));
          prev = next;
        }
      }

      // 5) Ses kapalıyken ses çalmaz (null döner), ama oyunda konuşma balonu yine görünür!
      final sampleLine = PiknikVoiceLines.all.first;
      expect(svc.playVoiceLine(sampleLine), isNull);

      final spy = _SpyPiknikAudioPlayer(enabled: false);
      final mutedVm = PiknikViewModel(
        level: PiknikLevelCatalog.byNumber(1),
        audioPlayer: spy,
        initialSoundEnabled: false,
        random: Random(7),
        enableHaptics: false,
      );
      mutedVm.startLevel();
      final t = mutedVm.targets.first;
      mutedVm.onPointerDown(t.position);
      var g = 0;
      while (!identical(mutedVm.lockedTarget, t) && g < 200) {
        mutedVm.tick(0.01);
        g++;
      }
      mutedVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        mutedVm.tick(0.02);
      }
      expect(t.speech, isNotEmpty);
      expect(spy.playedVoiceAssets, isEmpty);

      // 6) Ses açıkken hedef rolüne uygun replik çalar ve balon metni ile birebir eşleşir
      final activeSpy = _SpyPiknikAudioPlayer(enabled: true);
      final loudVm = PiknikViewModel(
        level: PiknikLevelCatalog.byNumber(1),
        audioPlayer: activeSpy,
        initialSoundEnabled: true,
        random: Random(11),
        enableHaptics: false,
      );
      loudVm.startLevel();
      final hitTarget = loudVm.targets.first;
      loudVm.onPointerDown(hitTarget.position);
      g = 0;
      while (!identical(loudVm.lockedTarget, hitTarget) && g < 200) {
        loudVm.tick(0.01);
        g++;
      }
      loudVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        loudVm.tick(0.02);
      }
      expect(activeSpy.playedLines.length, 1);
      expect(activeSpy.playedLines.first.text, hitTarget.speech);
      expect(
        activeSpy.playedLines.first.role,
        PiknikVoiceLines.roleForTarget(hitTarget.kind, hitTarget.profile),
      );
    });
  });

  group('Köy Düğünü (6th chapter) — 10 levels, halay, 4 obstacles & bouquet', () {
    test('Catalog progression, reachability (<=485 px) and ambience asset exist', () {
      expect(DugunLevelCatalog.levels.length, 10);

      final player = SharedThrowMechanics.playerPos;
      for (final pt in [
        DugunLayout.bridePos,
        DugunLayout.groomPos,
        DugunLayout.davulcuPos,
        DugunLayout.zurnaciPos,
        DugunLayout.cookPos,
        ...DugunLayout.chairSeats,
        DugunLayout.halayCenter,
        const Offset(DugunLayout.bouquetMinX, DugunLayout.bouquetY),
        const Offset(DugunLayout.bouquetMaxX, DugunLayout.bouquetY),
      ]) {
        expect(
          (pt - player).distance,
          lessThanOrEqualTo(SharedThrowMechanics.maxThrowDistance),
          reason: 'Point $pt exceeds throw reach!',
        );
      }

      expect(DugunLevelCatalog.byNumber(1).chairGuestCount, 2);
      expect(DugunLevelCatalog.byNumber(1).allowOrchestraAndCookRequests, isFalse);
      expect(DugunLevelCatalog.byNumber(1).halayCount, 0);

      expect(DugunLevelCatalog.byNumber(2).chairGuestCount, 4);
      expect(DugunLevelCatalog.byNumber(2).allowOrchestraAndCookRequests, isTrue);

      expect(DugunLevelCatalog.byNumber(3).chairGuestCount, 6);
      expect(DugunLevelCatalog.byNumber(3).halayCount, 2);
      expect(DugunLevelCatalog.byNumber(3).hasBrideSister, isTrue);
      expect(DugunLevelCatalog.byNumber(3).hasTipsyFriends, isFalse);

      expect(DugunLevelCatalog.byNumber(4).hasTipsyFriends, isTrue);
      expect(DugunLevelCatalog.byNumber(5).hasBouquetBonus, isTrue);
      expect(DugunLevelCatalog.byNumber(6).halayCount, 3);
      expect(DugunLevelCatalog.byNumber(6).hasUncleMoney, isTrue);
      expect(DugunLevelCatalog.byNumber(7).hasRunawayKids, isTrue);
      expect(DugunLevelCatalog.byNumber(9).halayCount, 4);
      expect(DugunLevelCatalog.byNumber(10).halayCount, 4);

      final amb = File('assets/${DugunAudioService.ambienceAsset}');
      expect(amb.existsSync(), isTrue);
      expect(amb.lengthSync(), greaterThan(10000));
    });

    test('All 10 Köy Düğünü levels reach 3 stars with zero overlapping obstacles', () {
      for (final def in DugunLevelCatalog.levels) {
        final vm = DugunViewModel(
          level: def,
          random: Random(200 + def.levelNumber),
          enableHaptics: false,
        );
        vm.startLevel();

        var guard = 0;
        while (vm.phase == GamePhase.playing && guard < 4500) {
          guard++;
          expect(
            vm.activeObstacleCount,
            lessThanOrEqualTo(1),
            reason: 'Overlapping obstacles in Dugun Lv ${def.levelNumber}!',
          );

          if (vm.isMoneyCovered) {
            vm.onPointerDown(const Offset(195, 250));
            vm.onPointerMove(const Offset(195, 340));
            vm.onPointerUp();
            vm.tick(0.05);
            continue;
          }

          bool pathClearFor(Offset aim) {
            bool blocksPoint(Offset obs, double radius) {
              final a = SharedThrowMechanics.playerPos;
              final ab = aim - a;
              final lenSq = ab.dx * ab.dx + ab.dy * ab.dy;
              if (lenSq < 1) return false;
              final t = (((obs.dx - a.dx) * ab.dx + (obs.dy - a.dy) * ab.dy) /
                      lenSq)
                  .clamp(0.0, 1.0);
              final closest = Offset(a.dx + ab.dx * t, a.dy + ab.dy * t);
              return (closest - obs).distance <= radius;
            }

            final sister = vm.activeBrideSister;
            if (sister != null && sister.phase == BrideSisterPhase.crossing) {
              final dir = sister.fromLeft ? 1.0 : -1.0;
              final futurePos = sister.position.translate(dir * sister.speed * 0.45, 0);
              if (blocksPoint(sister.position, sister.hitRadius + 24.0) ||
                  blocksPoint(futurePos, sister.hitRadius + 24.0)) {
                return false;
              }
            }
            final kids = vm.activeRunawayKids;
            if (kids != null &&
                kids.phase == RunawayKidsPhase.roaming &&
                blocksPoint(kids.position, kids.interceptRadius + 24.0)) {
              return false;
            }
            return true;
          }

          final waiting = vm.targets
              .where((t) =>
                  t.status == DugunTargetStatus.waiting &&
                  pathClearFor(t.position))
              .toList()
            ..sort((a, b) => a.patienceLeft.compareTo(b.patienceLeft));

          if (waiting.isNotEmpty && vm.canThrowNow && vm.simits.isEmpty) {
            final target = waiting.first;

            Offset aimPointFor(DugunTargetInstance t) {
              if (!t.isMoving) return t.position;
              final dist =
                  (t.position - SharedThrowMechanics.playerPos).distance;
              final approxCharge =
                  ((dist - SharedThrowMechanics.minThrowDistance) /
                          (SharedThrowMechanics.maxThrowDistance -
                              SharedThrowMechanics.minThrowDistance))
                      .clamp(0.0, 1.0);
              final flightSec =
                  SharedThrowMechanics.flightDurationForCharge(approxCharge);
              return DugunLayout.halayPositionForIndex(
                t.halayIndex,
                def.halayCount,
                vm.halayPhase + def.halaySpeed * flightSec,
              );
            }

            vm.onPointerDown(aimPointFor(target));
            var chargeSteps = 0;
            var locked = false;
            while (vm.isCharging && chargeSteps < 240 && !vm.isMoneyCovered) {
              final aim = aimPointFor(target);
              if (!pathClearFor(aim)) break;
              vm.onPointerMove(aim);
              if ((vm.predictedLandingPoint - aim).distance <= 14.0) {
                locked = true;
                break;
              }
              vm.tick(0.01);
              chargeSteps++;
            }
            if (locked &&
                vm.isCharging &&
                pathClearFor(vm.predictedLandingPoint)) {
              vm.onPointerUp();
            } else {
              vm.onPointerCancel();
            }
          }
          vm.tick(0.05);
        }

        expect(
          vm.phase,
          GamePhase.won,
          reason: 'Dugun Lv ${def.levelNumber} did not finish won (lives=${vm.lives})',
        );
        expect(
          vm.earnedStars,
          3,
          reason:
              'Dugun Lv ${def.levelNumber} got ${vm.earnedStars}★ (score=${vm.score}, need=${def.threeStarScore})',
        );
      }
    });

    test('Bride sister crossing deducts -1 life when hit by a simit and slows patience', () {
      final audio = _SpyDugunAudioPlayer();
      final vm = DugunViewModel(
        level: DugunLevelCatalog.byNumber(3),
        audioPlayer: audio,
        random: Random(303),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 900 && !vm.isSisterCrossing; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isSisterCrossing, isTrue);
      expect(vm.currentPatienceFlowFactor, 0.5);

      final sister = vm.activeBrideSister!;
      sister.position = const Offset(195.0, DugunLayout.sisterLaneY);
      final livesBefore = vm.lives;

      vm.onPointerDown(sister.position);
      for (var i = 0; i < 60 && vm.isCharging; i++) {
        vm.onPointerMove(sister.position);
        if ((vm.predictedLandingPoint - sister.position).distance <= 16.0) {
          break;
        }
        vm.tick(0.01);
      }
      vm.onPointerUp();

      for (var i = 0; i < 60 && vm.sisterHitCount == 0; i++) {
        sister.position = const Offset(195.0, DugunLayout.sisterLaneY);
        vm.tick(0.02);
      }
      expect(vm.sisterHitCount, 1);
      expect(vm.lives, livesBefore - 1);
      expect(audio.sisterHitCalls, 1);
    });

    test('Tipsy friends bump causes aim wobble while still allowing throws', () {
      final audio = _SpyDugunAudioPlayer();
      final vm = DugunViewModel(
        level: DugunLevelCatalog.byNumber(4),
        audioPlayer: audio,
        random: Random(404),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1200 && !vm.isDazed; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isDazed, isTrue);
      expect(audio.tipsyBumpCalls, greaterThanOrEqualTo(1));

      vm.onPointerDown(const Offset(195, 360));
      vm.tick(0.05);
      expect(vm.isCharging, isTrue);
      vm.onPointerUp();
      expect(vm.throwsCount, 1);
    });

    test('Uncle money covers screen with exact notice, slows time 0.5x, and swiping down dismisses without throwing', () {
      final audio = _SpyDugunAudioPlayer();
      final vm = DugunViewModel(
        level: DugunLevelCatalog.byNumber(6),
        audioPlayer: audio,
        random: Random(606),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1500 && !vm.isMoneyCovered; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isMoneyCovered, isTrue);
      expect(vm.currentTimeFlowFactor, 0.5);
      expect(vm.topNotice?.text, contains('Damadın amcası alnına para yapıştırdı'));
      expect(audio.moneySlapCalls, greaterThanOrEqualTo(1));

      final throwsBefore = vm.throwsCount;
      vm.onPointerDown(const Offset(195, 250));
      vm.onPointerMove(const Offset(195, 340));
      vm.onPointerUp();

      expect(vm.isMoneyCovered, isFalse);
      expect(vm.moneySwipedDismissCount, 1);
      expect(vm.throwsCount, throwsBefore);
      expect(vm.currentTimeFlowFactor, 1.0);
    });

    test('Runaway kids snatch flying simits mid-air with exact warning and zero life loss', () {
      final audio = _SpyDugunAudioPlayer();
      final vm = DugunViewModel(
        level: DugunLevelCatalog.byNumber(7),
        audioPlayer: audio,
        random: Random(707),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1800 && !vm.isRunawayKidsActive; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        if (vm.isMoneyCovered) {
          vm.onPointerDown(const Offset(195, 250));
          vm.onPointerMove(const Offset(195, 340));
          vm.onPointerUp();
        }
        vm.tick(0.05);
      }
      expect(vm.isRunawayKidsActive, isTrue);

      final kids = vm.activeRunawayKids!;
      kids.position = const Offset(195.0, DugunLayout.runawayKidsY);
      final livesBefore = vm.lives;

      vm.onPointerDown(const Offset(195.0, 220.0));
      for (var i = 0; i < 70 && vm.isCharging; i++) {
        vm.tick(0.01);
      }
      vm.onPointerUp();

      for (var i = 0; i < 60 && vm.kidsSnatchCount == 0; i++) {
        kids.position = const Offset(195.0, DugunLayout.runawayKidsY);
        vm.tick(0.02);
      }

      expect(vm.kidsSnatchCount, 1);
      expect(vm.lives, livesBefore);
      expect(vm.combo, 0);
      expect(vm.topNotice?.text, 'Pistten alınmayan çocuklar simidi kaptı!');
      expect(audio.kidSnatchCalls, 1);
    });

    test('Bride bouquet grants +1 life up to max 5 without adding score/servedCount', () {
      final audio = _SpyDugunAudioPlayer();
      final vm = DugunViewModel(
        level: DugunLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(505),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 700 && vm.activeBouquet == null; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeBouquet, isNotNull);

      final bouquet = vm.activeBouquet!;
      bouquet.position = const Offset(195.0, DugunLayout.bouquetY);
      final scoreBefore = vm.score;
      final servedBefore = vm.servedCount;
      final livesBefore = vm.lives;

      vm.onPointerDown(bouquet.position);
      var guard = 0;
      while (!vm.isLockedOnBouquet && guard < 220) {
        bouquet.position = const Offset(195.0, DugunLayout.bouquetY);
        vm.onPointerMove(bouquet.position);
        vm.tick(0.01);
        guard++;
      }
      expect(vm.isLockedOnBouquet, isTrue);
      vm.onPointerUp();

      for (var i = 0; i < 60 && !bouquet.caught; i++) {
        bouquet.position = const Offset(195.0, DugunLayout.bouquetY);
        vm.tick(0.02);
      }
      expect(bouquet.caught, isTrue);
      expect(vm.bouquetCaughtCount, 1);
      expect(vm.lives, livesBefore + 1);
      expect(vm.score, scoreBefore);
      expect(vm.servedCount, servedBefore);
      expect(audio.bouquetCalls, 1);
    });

    test('Dugun persistence, 180-star sum, legacy Final unlock preservation, revive & DugunPainter render', () async {
      SharedPreferences.setMockInitialValues({
        'celebrated_unlock_final': true,
        'level_1_stars': 3,
      });
      final legacyRepo = ProgressRepository();
      expect(await legacyRepo.isFinalChapterUnlocked(), isTrue);

      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      for (var n = 1; n <= 10; n++) {
        await repo.saveLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveVapurLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePazarLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveHamamLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePiknikLevelResult(levelNumber: n, stars: 3, score: 2500);
        await repo.saveDugunLevelResult(levelNumber: n, stars: 3, score: 2800);
      }
      expect(await repo.getDugunTotalStars(), 30);
      expect(await repo.getDugunHighestUnlockedLevel(), 10);
      expect(await repo.isDugunCompleted(), isTrue);
      expect(await repo.getAllChaptersTotalStars(), 180);

      final celebrations = await repo.consumeNewlyUnlockedChapters();
      expect(celebrations.map((c) => c.id), contains('dugun'));
      expect(celebrations.map((c) => c.id), contains('bayram'));

      final vm = DugunViewModel(
        level: DugunLevelCatalog.byNumber(10),
        random: Random(99),
        enableHaptics: false,
      );
      vm.startLevel();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      DugunPainter(vm: vm).paint(
        canvas,
        const Size(
          SharedThrowMechanics.worldWidth,
          SharedThrowMechanics.worldHeight,
        ),
      );
      final pic = recorder.endRecording();
      pic.dispose();
    });

    test('Dugun voice lines: separate Davulcu/Zurnaci, gender match, 124 MP3s, non-repeating variants & mute safety', () {
      // 1) Her hedef rolünde thanks + miss, her engel rolünde event replikleri vardır
      const targetRoles = [
        DugunVoiceRole.gelin,
        DugunVoiceRole.damat,
        DugunVoiceRole.davulcu,
        DugunVoiceRole.zurnaci,
        DugunVoiceRole.asci,
        DugunVoiceRole.davetliKadin,
        DugunVoiceRole.davetliErkek,
        DugunVoiceRole.halayKadin,
        DugunVoiceRole.halayErkek,
      ];
      for (final role in targetRoles) {
        for (final mood in [DugunVoiceMood.thanks, DugunVoiceMood.miss]) {
          final bucket = DugunVoiceLines.forRoleAndMood(role, mood);
          expect(bucket, isNotEmpty, reason: 'Missing ${role.slug}/${mood.slug}');
          for (final line in bucket) {
            expect(line.variants.length, greaterThanOrEqualTo(2));
          }
        }
      }
      for (final role in [
        DugunVoiceRole.kizKardes,
        DugunVoiceRole.arkadaslar,
        DugunVoiceRole.amca,
        DugunVoiceRole.cocuklar,
      ]) {
        final bucket = DugunVoiceLines.forRoleAndMood(role, DugunVoiceMood.event);
        expect(bucket, isNotEmpty, reason: 'Missing event lines for ${role.slug}');
        final expectedVars = role == DugunVoiceRole.cocuklar ? 3 : 2;
        for (final line in bucket) {
          expect(line.variants.length, greaterThanOrEqualTo(expectedVars));
        }
      }

      // 2) Tüm 124 MP3 dosya adı benzersiz, [a-z0-9_.] kuralına uygun ve diskte >512B mevcuttur
      final allPaths = DugunVoiceLines.allAssetPaths;
      expect(allPaths.length, 124);
      expect(allPaths.toSet().length, allPaths.length);
      final validRegex = RegExp(r'^audio/dugun/dugun_[a-z0-9_]+\.mp3$');
      for (final relPath in allPaths) {
        expect(validRegex.hasMatch(relPath), isTrue, reason: relPath);
        final file = File('assets/$relPath');
        expect(file.existsSync(), isTrue, reason: 'Missing assets/$relPath');
        expect(file.lengthSync(), greaterThan(512), reason: 'Empty assets/$relPath');
      }

      // 3) Davulcu ve Zurnacı ayrı rollere, davetliler ve halaycılar cinsiyete göre eşleşir
      expect(
        DugunVoiceLines.roleForTarget(DugunTargetKind.davulcu, DugunCharacterProfile.davulcu),
        DugunVoiceRole.davulcu,
      );
      expect(
        DugunVoiceLines.roleForTarget(DugunTargetKind.zurnaci, DugunCharacterProfile.zurnaci),
        DugunVoiceRole.zurnaci,
      );
      expect(
        DugunVoiceLines.roleForTarget(DugunTargetKind.bride, DugunCharacterProfile.bride),
        DugunVoiceRole.gelin,
      );
      expect(
        DugunVoiceLines.roleForTarget(DugunTargetKind.groom, DugunCharacterProfile.groom),
        DugunVoiceRole.damat,
      );
      expect(
        DugunVoiceLines.roleForTarget(DugunTargetKind.cauldronCook, DugunCharacterProfile.cauldronCook),
        DugunVoiceRole.asci,
      );
      for (final g in DugunCharacterProfile.chairGuests) {
        expect(
          DugunVoiceLines.roleForTarget(DugunTargetKind.chairGuest, g),
          g.isFemale ? DugunVoiceRole.davetliKadin : DugunVoiceRole.davetliErkek,
        );
      }
      for (final h in DugunCharacterProfile.halayDancers) {
        expect(
          DugunVoiceLines.roleForTarget(DugunTargetKind.halayDancer, h),
          h.isFemale ? DugunVoiceRole.halayKadin : DugunVoiceRole.halayErkek,
        );
      }

      // 4) Aynı repliğin aynı varyantı art arda seçilmez
      final svc = DugunAudioService(enabled: false, random: Random(42));
      for (final sample in [
        DugunVoiceLines.forRoleAndMood(DugunVoiceRole.davulcu, DugunVoiceMood.thanks).first,
        DugunVoiceLines.forRoleAndMood(DugunVoiceRole.zurnaci, DugunVoiceMood.thanks).first,
        DugunVoiceLines.forRoleAndMood(DugunVoiceRole.cocuklar, DugunVoiceMood.event).first,
      ]) {
        String? prev;
        for (var i = 0; i < 20; i++) {
          final next = svc.pickVariantAssetPath(sample);
          expect(next, isNot(equals(prev)));
          prev = next;
        }
      }

      // 5) Ses kapalıyken ses çalmaz ama balon yine görünür; açıkken rol + metin birebir eşleşir
      expect(svc.playVoiceLine(DugunVoiceLines.all.first), isNull);

      final mutedSpy = _SpyDugunAudioPlayer(enabled: false);
      final mutedVm = DugunViewModel(
        level: DugunLevelCatalog.byNumber(1),
        audioPlayer: mutedSpy,
        initialSoundEnabled: false,
        random: Random(7),
        enableHaptics: false,
      );
      mutedVm.startLevel();
      final t1 = mutedVm.targets.first;
      mutedVm.onPointerDown(t1.position);
      var guard = 0;
      while (!identical(mutedVm.lockedTarget, t1) && guard < 200) {
        mutedVm.tick(0.01);
        guard++;
      }
      mutedVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        mutedVm.tick(0.02);
      }
      expect(t1.speech, isNotEmpty);
      expect(mutedSpy.playedLines, isEmpty);

      final loudSpy = _SpyDugunAudioPlayer(enabled: true);
      final loudVm = DugunViewModel(
        level: DugunLevelCatalog.byNumber(1),
        audioPlayer: loudSpy,
        initialSoundEnabled: true,
        random: Random(11),
        enableHaptics: false,
      );
      loudVm.startLevel();
      final t2 = loudVm.targets.first;
      loudVm.onPointerDown(t2.position);
      guard = 0;
      while (!identical(loudVm.lockedTarget, t2) && guard < 200) {
        loudVm.tick(0.01);
        guard++;
      }
      loudVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        loudVm.tick(0.02);
      }
      expect(loudSpy.playedLines.length, 1);
      expect(loudSpy.playedLines.first.text, t2.speech);
      expect(
        loudSpy.playedLines.first.role,
        DugunVoiceLines.roleForTarget(t2.kind, t2.profile),
      );
    });
  });

  group('Bayram Sabahı (7th chapter) — 10 levels, balconies, congregation, imam, 3 obstacles & baklava', () {
    test('Catalog progression, reachability (<=485 px) and ambience asset exist', () {
      expect(BayramLevelCatalog.levels.length, 10);

      final player = SharedThrowMechanics.playerPos;
      for (final pt in [
        ...BayramLayout.balconyBasketTargets,
        ...BayramLayout.sidewalkSpots,
        const Offset(142.0, BayramLayout.streetMinY),
        const Offset(195.0, BayramLayout.streetMinY),
        const Offset(248.0, BayramLayout.streetMinY),
        const Offset(BayramLayout.baklavaMinX, BayramLayout.baklavaY),
        const Offset(BayramLayout.baklavaMaxX, BayramLayout.baklavaY),
      ]) {
        expect(
          (pt - player).distance,
          lessThanOrEqualTo(SharedThrowMechanics.maxThrowDistance),
          reason: 'Bayram point $pt exceeds max throw reach!',
        );
      }

      // Zorluk ve hedef akışı
      expect(BayramLevelCatalog.byNumber(1).hasHurryingMan, isTrue);
      expect(BayramLevelCatalog.byNumber(1).hasBalconyBaskets, isFalse);
      expect(BayramLevelCatalog.byNumber(1).congregationBatchSize, 0);

      expect(BayramLevelCatalog.byNumber(2).hasBalconyBaskets, isTrue);
      expect(BayramLevelCatalog.byNumber(2).hasBaklavaBonus, isFalse);
      expect(BayramLevelCatalog.byNumber(5).hasBaklavaBonus, isTrue);

      expect(BayramLevelCatalog.byNumber(3).hasTorpilSmoke, isTrue);
      expect(BayramLevelCatalog.byNumber(3).hasEscapedSheep, isFalse);

      expect(BayramLevelCatalog.byNumber(4).congregationBatchSize, 2);
      expect(BayramLevelCatalog.byNumber(4).hasEscapedSheep, isTrue);
      expect(BayramLevelCatalog.byNumber(4).hasAmateurButcher, isFalse);

      expect(BayramLevelCatalog.byNumber(5).hasAmateurButcher, isTrue);
      expect(BayramLevelCatalog.byNumber(6).hasImam, isTrue);
      expect(BayramLevelCatalog.byNumber(7).congregationBatchSize, 3);
      expect(BayramLevelCatalog.byNumber(10).congregationBatchSize, 3);

      final amb = File('assets/${BayramAudioService.ambienceAsset}');
      expect(amb.existsSync(), isTrue);
      expect(amb.lengthSync(), greaterThan(10000));
    });

    test('All 10 Bayram Sabahı levels reach 3 stars with zero overlapping obstacles & congregation/imam spawns', () {
      for (final def in BayramLevelCatalog.levels) {
        final vm = BayramViewModel(
          level: def,
          random: Random(300 + def.levelNumber),
          enableHaptics: false,
        );
        vm.startLevel();

        var guard = 0;
        while (vm.phase == GamePhase.playing && guard < 4500) {
          guard++;
          expect(
            vm.activeObstacleCount,
            lessThanOrEqualTo(1),
            reason: 'Overlapping obstacles in Bayram Lv ${def.levelNumber}!',
          );

          bool pathClearFor(Offset aim) {
            final butcher = vm.activeAmateurButcher;
            if (butcher == null) return true;
            if (aim.dy > BayramLayout.butcherLaneY + 12.0) return true;
            if (butcher.phase == AmateurButcherPhase.warning) {
              return butcher.warningRemaining >= 0.75;
            }
            bool blocksPoint(Offset obs, double radius) {
              final a = SharedThrowMechanics.playerPos;
              final ab = aim - a;
              final lenSq = ab.dx * ab.dx + ab.dy * ab.dy;
              if (lenSq < 1) return false;
              final t = (((obs.dx - a.dx) * ab.dx + (obs.dy - a.dy) * ab.dy) /
                      lenSq)
                  .clamp(0.0, 1.0);
              final closest = Offset(a.dx + ab.dx * t, a.dy + ab.dy * t);
              return (closest - obs).distance <= radius;
            }

            final dir = butcher.fromLeft ? 1.0 : -1.0;
            for (final dtFuture in [0.0, 0.22, 0.45, 0.68, 0.90]) {
              final fp = butcher.position.translate(dir * butcher.speed * dtFuture, 0);
              if (blocksPoint(fp, butcher.hitRadius + 24.0)) return false;
            }
            return true;
          }

          final waiting = vm.targets
              .where((t) =>
                  t.status == BayramTargetStatus.waiting &&
                  pathClearFor(t.position))
              .toList()
            ..sort((a, b) => a.patienceLeft.compareTo(b.patienceLeft));

          if (waiting.isNotEmpty && vm.canThrowNow && vm.simits.isEmpty) {
            final target = waiting.first;

            Offset aimPointFor(BayramTargetInstance t) {
              if (!t.isMoving) return t.position;
              final dist =
                  (t.position - SharedThrowMechanics.playerPos).distance;
              final approxCharge =
                  ((dist - SharedThrowMechanics.minThrowDistance) /
                          (SharedThrowMechanics.maxThrowDistance -
                              SharedThrowMechanics.minThrowDistance))
                      .clamp(0.0, 1.0);
              final flightSec =
                  SharedThrowMechanics.flightDurationForCharge(approxCharge);
              final predY = (t.position.dy + t.moveDirY * t.moveSpeed * flightSec)
                  .clamp(BayramLayout.streetMinY, BayramLayout.streetMaxY);
              final weaveAmp =
                  t.kind == BayramTargetKind.hurryingMan ? 16.0 : 8.0;
              final predX = (t.basePosition.dx +
                      sin(t.swayPhase + 2.2 * flightSec) * weaveAmp)
                  .clamp(124.0, 266.0);
              return Offset(predX, predY);
            }

            Offset compensatedPointerFor(Offset aim) {
              final rawAngle = SharedThrowMechanics.computeAimAngle(aim);
              final drift = (vm.activeEscapedSheep?.aimWobbleRadians ?? 0.0) +
                  (vm.activeTorpilSmoke?.aimDriftRadians ?? 0.0);
              final compAngle = (rawAngle - drift).clamp(-pi * 0.85, -pi * 0.15);
              return Offset(
                SharedThrowMechanics.playerPos.dx + cos(compAngle) * 200.0,
                SharedThrowMechanics.playerPos.dy + sin(compAngle) * 200.0,
              );
            }

            vm.onPointerDown(compensatedPointerFor(aimPointFor(target)));
            var chargeSteps = 0;
            var locked = false;
            while (vm.isCharging && chargeSteps < 240) {
              final aim = aimPointFor(target);
              if (!pathClearFor(aim)) break;
              vm.onPointerMove(compensatedPointerFor(aim));
              if ((vm.predictedLandingPoint - aim).distance <= 14.0) {
                locked = true;
                break;
              }
              vm.tick(0.01);
              chargeSteps++;
            }
            if (locked &&
                vm.isCharging &&
                pathClearFor(vm.predictedLandingPoint)) {
              vm.onPointerUp();
            } else {
              vm.onPointerCancel();
            }
          }
          vm.tick(0.05);
        }

        expect(
          vm.phase,
          GamePhase.won,
          reason: 'Bayram Lv ${def.levelNumber} did not finish won (lives=${vm.lives})',
        );
        expect(
          vm.earnedStars,
          3,
          reason:
              'Bayram Lv ${def.levelNumber} got ${vm.earnedStars}★ (score=${vm.score}, need=${def.threeStarScore})',
        );
        if (def.congregationBatchSize >= 2) {
          expect(vm.congregationWavesSpawned, greaterThanOrEqualTo(1));
        }
        if (def.hasImam) {
          expect(vm.imamSpawnedCount, greaterThanOrEqualTo(1));
        }
      }
    });

    test('Torpil smoke creates dense fog and drifts aim', () {
      final audio = _SpyBayramAudioPlayer();
      final vm = BayramViewModel(
        level: BayramLevelCatalog.byNumber(3),
        audioPlayer: audio,
        random: Random(311),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 900 && !vm.isTorpilSmokeActive; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isTorpilSmokeActive, isTrue);
      expect(vm.activeTorpilSmoke!.density, greaterThan(0.5));
      expect(audio.torpilCalls, greaterThanOrEqualTo(1));
      expect(vm.topNotice?.text, contains('torpil'));
    });

    test('Escaped sheep bumps hero with exact warning and wobbles aim while allowing throws', () {
      final audio = _SpyBayramAudioPlayer();
      final vm = BayramViewModel(
        level: BayramLevelCatalog.byNumber(4),
        audioPlayer: audio,
        random: Random(411),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1400 && !vm.isDazed; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isDazed, isTrue);
      expect(audio.sheepCalls, greaterThanOrEqualTo(1));
      expect(vm.topNotice?.text, contains('Kaçan kurbanlık koyun sana çarptı'));

      vm.onPointerDown(const Offset(195, 340));
      vm.tick(0.05);
      expect(vm.isCharging, isTrue);
      vm.onPointerUp();
      expect(vm.throwsCount, 1);
    });

    test('Amateur butcher slows patience, shows exact warning, and deducts -1 life when hit', () {
      final audio = _SpyBayramAudioPlayer();
      final vm = BayramViewModel(
        level: BayramLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(511),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1600 && !vm.isButcherCrossing; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isButcherCrossing, isTrue);
      expect(vm.currentPatienceFlowFactor, 0.5);
      expect(vm.topNotice?.text, contains('Acemi kasap elini kesti'));

      final butcher = vm.activeAmateurButcher!;
      butcher.position = const Offset(195.0, BayramLayout.butcherLaneY);
      final livesBefore = vm.lives;

      vm.onPointerDown(butcher.position);
      for (var i = 0; i < 60 && vm.isCharging; i++) {
        vm.onPointerMove(butcher.position);
        if ((vm.predictedLandingPoint - butcher.position).distance <= 16.0) {
          break;
        }
        vm.tick(0.01);
      }
      vm.onPointerUp();

      for (var i = 0; i < 60 && vm.butcherHitCount == 0; i++) {
        butcher.position = const Offset(195.0, BayramLayout.butcherLaneY);
        vm.tick(0.02);
      }
      expect(vm.butcherHitCount, 1);
      expect(vm.lives, livesBefore - 1);
      expect(audio.butcherCalls, 1);
    });

    test('Baklava tray grants +1 life up to max 5 without adding score/servedCount', () {
      final audio = _SpyBayramAudioPlayer();
      final vm = BayramViewModel(
        level: BayramLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(211),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 700 && vm.activeBaklava == null; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeBaklava, isNotNull);

      final baklava = vm.activeBaklava!;
      baklava.position = const Offset(195.0, BayramLayout.baklavaY);
      final scoreBefore = vm.score;
      final servedBefore = vm.servedCount;
      final livesBefore = vm.lives;

      vm.onPointerDown(baklava.position);
      var guard = 0;
      while (!vm.isLockedOnBaklava && guard < 220) {
        baklava.position = const Offset(195.0, BayramLayout.baklavaY);
        vm.onPointerMove(baklava.position);
        vm.tick(0.01);
        guard++;
      }
      expect(vm.isLockedOnBaklava, isTrue);
      vm.onPointerUp();

      for (var i = 0; i < 60 && !baklava.caught; i++) {
        baklava.position = const Offset(195.0, BayramLayout.baklavaY);
        vm.tick(0.02);
      }
      expect(baklava.caught, isTrue);
      expect(vm.baklavaCaughtCount, 1);
      expect(vm.lives, livesBefore + 1);
      expect(vm.score, scoreBefore);
      expect(vm.servedCount, servedBefore);
      expect(audio.baklavaCalls, 1);
    });

    test('Bayram persistence, 210-star sum, legacy Final unlock preservation & BayramPainter render', () async {
      SharedPreferences.setMockInitialValues({
        'celebrated_unlock_final': true,
        'level_1_stars': 3,
      });
      final legacyRepo = ProgressRepository();
      expect(await legacyRepo.isFinalChapterUnlocked(), isTrue);

      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      for (var n = 1; n <= 10; n++) {
        await repo.saveLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveVapurLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePazarLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveHamamLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePiknikLevelResult(levelNumber: n, stars: 3, score: 2500);
        await repo.saveDugunLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveBayramLevelResult(levelNumber: n, stars: 3, score: 2800);
      }
      expect(await repo.getBayramTotalStars(), 30);
      expect(await repo.getBayramHighestUnlockedLevel(), 10);
      expect(await repo.isBayramCompleted(), isTrue);
      expect(await repo.getAllChaptersTotalStars(), 210);

      final celebrations = await repo.consumeNewlyUnlockedChapters();
      expect(celebrations.map((c) => c.id), contains('bayram'));
      expect(celebrations.map((c) => c.id), contains('altin_gunu'));

      final vm = BayramViewModel(
        level: BayramLevelCatalog.byNumber(10),
        random: Random(99),
        enableHaptics: false,
      );
      vm.startLevel();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      BayramPainter(vm: vm).paint(
        canvas,
        const Size(
          SharedThrowMechanics.worldWidth,
          SharedThrowMechanics.worldHeight,
        ),
      );
      final pic = recorder.endRecording();
      pic.dispose();
    });

    test('Bayram voice lines: gender separation, 112 MP3s, non-repeating variants, kasap/koyun & mute safety', () {
      // 1) Rol ve durum kapsamı
      for (final role in [
        BayramVoiceRole.mahalleKadin,
        BayramVoiceRole.mahalleErkek,
      ]) {
        expect(BayramVoiceLines.forRoleAndMood(role, BayramVoiceMood.thanks).length, 9);
        expect(BayramVoiceLines.forRoleAndMood(role, BayramVoiceMood.miss).length, 7);
      }
      for (final role in [
        BayramVoiceRole.cemaatKadin,
        BayramVoiceRole.cemaatErkek,
      ]) {
        expect(BayramVoiceLines.forRoleAndMood(role, BayramVoiceMood.thanks).length, 4);
        expect(BayramVoiceLines.forRoleAndMood(role, BayramVoiceMood.miss).length, 4);
      }
      expect(BayramVoiceLines.forRoleAndMood(BayramVoiceRole.imam, BayramVoiceMood.thanks).length, 3);
      expect(BayramVoiceLines.forRoleAndMood(BayramVoiceRole.imam, BayramVoiceMood.miss).length, 3);
      expect(BayramVoiceLines.forRoleAndMood(BayramVoiceRole.kasap, BayramVoiceMood.event).length, 1);
      expect(BayramVoiceLines.forRoleAndMood(BayramVoiceRole.koyun, BayramVoiceMood.event).length, 1);

      for (final line in BayramVoiceLines.all) {
        expect(line.variants.length, greaterThanOrEqualTo(2));
      }

      // 2) Tüm 112 MP3 benzersiz, yalnızca [a-z0-9_.] içerir ve diskte >512B mevcuttur
      final allPaths = BayramVoiceLines.allAssetPaths;
      expect(allPaths.length, 112);
      expect(allPaths.toSet().length, allPaths.length);
      final validFileRegex = RegExp(r'^audio/bayram/bayram_[a-z0-9_]+\.mp3$');
      for (final relPath in allPaths) {
        expect(validFileRegex.hasMatch(relPath), isTrue, reason: relPath);
        final file = File('assets/$relPath');
        expect(file.existsSync(), isTrue, reason: 'Missing assets/$relPath');
        expect(file.lengthSync(), greaterThan(512), reason: 'Empty assets/$relPath');
      }

      // 3) Kadın/erkek ayrımı — balkon, kaldırım, cemaat ve imam birebir eşleşir
      expect(
        BayramCharacterProfile.balconyAunties.any((p) => p.isFemale),
        isTrue,
      );
      expect(
        BayramCharacterProfile.balconyAunties.any((p) => !p.isFemale),
        isTrue,
      );
      for (final p in BayramCharacterProfile.balconyAunties) {
        expect(
          BayramVoiceLines.roleForTarget(BayramTargetKind.balconyBasket, p),
          p.isFemale ? BayramVoiceRole.mahalleKadin : BayramVoiceRole.mahalleErkek,
        );
      }
      for (final p in BayramCharacterProfile.sidewalkNeighbors) {
        expect(
          BayramVoiceLines.roleForTarget(BayramTargetKind.sidewalkNeighbor, p),
          p.isFemale ? BayramVoiceRole.mahalleKadin : BayramVoiceRole.mahalleErkek,
        );
      }
      expect(
        BayramCharacterProfile.congregants.any((p) => p.isFemale),
        isTrue,
      );
      expect(
        BayramCharacterProfile.congregants.any((p) => !p.isFemale),
        isTrue,
      );
      for (final p in BayramCharacterProfile.congregants) {
        expect(
          BayramVoiceLines.roleForTarget(BayramTargetKind.congregant, p),
          p.isFemale ? BayramVoiceRole.cemaatKadin : BayramVoiceRole.cemaatErkek,
        );
      }
      expect(
        BayramVoiceLines.roleForTarget(
          BayramTargetKind.hurryingMan,
          BayramCharacterProfile.hurryingMan,
        ),
        BayramVoiceRole.cemaatErkek,
      );
      expect(
        BayramVoiceLines.roleForTarget(
          BayramTargetKind.imam,
          BayramCharacterProfile.imam,
        ),
        BayramVoiceRole.imam,
      );

      // 4) Aynı repliğin aynı varyantı art arda seçilmez
      final svc = BayramAudioService(enabled: false, random: Random(42));
      for (final sample in [
        BayramVoiceLines.forRoleAndMood(BayramVoiceRole.mahalleKadin, BayramVoiceMood.thanks).first,
        BayramVoiceLines.forRoleAndMood(BayramVoiceRole.imam, BayramVoiceMood.miss).first,
        BayramVoiceLines.forRoleAndMood(BayramVoiceRole.kasap, BayramVoiceMood.event).first,
        BayramVoiceLines.forRoleAndMood(BayramVoiceRole.koyun, BayramVoiceMood.event).first,
      ]) {
        String? prev;
        for (var i = 0; i < 20; i++) {
          final next = svc.pickVariantAssetPath(sample);
          expect(next, isNot(equals(prev)));
          prev = next;
        }
      }

      // 5) Ses kapalıyken ses çalmaz ama balon yine görünür; açıkken rol + metin eşleşir
      expect(svc.playVoiceLine(BayramVoiceLines.all.first), isNull);

      final mutedSpy = _SpyBayramAudioPlayer(enabled: false);
      final mutedVm = BayramViewModel(
        level: BayramLevelCatalog.byNumber(1),
        audioPlayer: mutedSpy,
        initialSoundEnabled: false,
        random: Random(7),
        enableHaptics: false,
      );
      mutedVm.startLevel();
      final staticMutedTarget = mutedVm.targets.firstWhere((t) => !t.isMoving);
      mutedVm.onPointerDown(staticMutedTarget.position);
      var guard = 0;
      while (!identical(mutedVm.lockedTarget, staticMutedTarget) && guard < 200) {
        mutedVm.tick(0.01);
        guard++;
      }
      mutedVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        mutedVm.tick(0.02);
      }
      expect(staticMutedTarget.speech, isNotEmpty);
      expect(mutedSpy.playedLines, isEmpty);

      final loudSpy = _SpyBayramAudioPlayer(enabled: true);
      final loudVm = BayramViewModel(
        level: BayramLevelCatalog.byNumber(1),
        audioPlayer: loudSpy,
        initialSoundEnabled: true,
        random: Random(11),
        enableHaptics: false,
      );
      loudVm.startLevel();
      final staticLoudTarget = loudVm.targets.firstWhere((t) => !t.isMoving);
      loudVm.onPointerDown(staticLoudTarget.position);
      guard = 0;
      while (!identical(loudVm.lockedTarget, staticLoudTarget) && guard < 200) {
        loudVm.tick(0.01);
        guard++;
      }
      loudVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        loudVm.tick(0.02);
      }
      expect(loudSpy.playedLines.length, 1);
      expect(loudSpy.playedLines.first.text, staticLoudTarget.speech);
      expect(
        loudSpy.playedLines.first.role,
        BayramVoiceLines.roleForTarget(staticLoudTarget.kind, staticLoudTarget.profile),
      );

      // 6) Acemi kasap geçerken "Siz bir de hayvanı görün" der
      final butcherSpy = _SpyBayramAudioPlayer(enabled: true);
      final butcherVm = BayramViewModel(
        level: BayramLevelCatalog.byNumber(5),
        audioPlayer: butcherSpy,
        random: Random(511),
        enableHaptics: false,
      );
      butcherVm.startLevel();
      for (var i = 0; i < 1600 && !butcherVm.isButcherCrossing; i++) {
        for (final t in butcherVm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        butcherVm.tick(0.05);
      }
      expect(butcherVm.isButcherCrossing, isTrue);
      expect(
        butcherSpy.playedLines.any(
          (l) =>
              l.role == BayramVoiceRole.kasap &&
              l.text == 'Siz bir de hayvanı görün',
        ),
        isTrue,
      );

      // 7) Kaçan kurbanlık koyun koşarken ve çarparken tekrar ederek "Meee! Meee!" der
      final sheepSpy = _SpyBayramAudioPlayer(enabled: true);
      final sheepVm = BayramViewModel(
        level: BayramLevelCatalog.byNumber(4),
        audioPlayer: sheepSpy,
        random: Random(411),
        enableHaptics: false,
      );
      sheepVm.startLevel();
      for (var i = 0; i < 1400 && !sheepVm.isDazed; i++) {
        for (final t in sheepVm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        sheepVm.tick(0.05);
      }
      expect(sheepVm.isDazed, isTrue);
      final sheepVoices = sheepSpy.playedLines
          .where((l) => l.role == BayramVoiceRole.koyun)
          .toList();
      expect(sheepVoices.length, greaterThanOrEqualTo(2));
      expect(sheepVoices.first.text, 'Meee! Meee!');
    });
  });

  group('Altın Günü (8th chapter) — 10 levels, feast table, dancers, kids, 4 obstacles & quarter gold', () {
    test('Catalog target/obstacle unlock levels, reachability (<=485 px) and ambience asset exist', () {
      expect(AltinGunuLevelCatalog.levels.length, 10);

      final player = SharedThrowMechanics.playerPos;
      for (final pt in [
        AltinGunuLayout.hostPos,
        AltinGunuLayout.motherInLawPos,
        AltinGunuLayout.youngWomanPos,
        ...AltinGunuLayout.teyzeSeats,
        for (final y in AltinGunuLayout.danceLaneYs) Offset(AltinGunuLayout.danceMinX, y),
        for (final y in AltinGunuLayout.danceLaneYs) Offset(AltinGunuLayout.danceMaxX, y),
        const Offset(AltinGunuLayout.quarterGoldMinX, AltinGunuLayout.quarterGoldY),
        const Offset(AltinGunuLayout.quarterGoldMaxX, AltinGunuLayout.quarterGoldY),
      ]) {
        expect(
          (pt - player).distance,
          lessThanOrEqualTo(SharedThrowMechanics.maxThrowDistance),
          reason: 'Altın Günü point $pt exceeds max throw reach!',
        );
      }

      // Seviye 1: ev sahibi + 2 teyze, engelsiz
      final l1 = AltinGunuLevelCatalog.byNumber(1);
      expect(l1.teyzeSeatCount, 2);
      expect(l1.hasYoungWoman, isFalse);
      expect(l1.hasMotherInLaw, isFalse);
      expect(l1.dancingTeyzeCount, 0);
      expect(l1.snatcherKidsCount, 0);
      expect(l1.hasMotherSlipper, isFalse);
      expect(l1.hasTulleCurtain, isFalse);
      expect(l1.hasTeapotSteam, isFalse);
      expect(l1.hasTeaBride, isFalse);
      expect(l1.hasQuarterGoldBonus, isFalse);

      // Seviye 2: 3. teyze, engelsiz
      final l2 = AltinGunuLevelCatalog.byNumber(2);
      expect(l2.teyzeSeatCount, 3);
      expect(l2.hasMotherSlipper, isFalse);
      expect(l2.hasTulleCurtain, isFalse);
      expect(l2.hasTeapotSteam, isFalse);
      expect(l2.hasTeaBride, isFalse);

      // Seviye 3: terlik engeli + genç kadın
      final l3 = AltinGunuLevelCatalog.byNumber(3);
      expect(l3.hasMotherSlipper, isTrue);
      expect(l3.hasYoungWoman, isTrue);
      expect(l3.dancingTeyzeCount, 0);

      // Seviye 4: göbek atan 2 teyze
      expect(AltinGunuLevelCatalog.byNumber(4).dancingTeyzeCount, 2);

      // Seviye 5: tül engeli + kayınvalide
      final l5 = AltinGunuLevelCatalog.byNumber(5);
      expect(l5.hasTulleCurtain, isTrue);
      expect(l5.hasMotherInLaw, isTrue);
      expect(l5.hasTeapotSteam, isFalse);

      // Seviye 6: buhar + çeyrek altın (1 kez)
      final l6 = AltinGunuLevelCatalog.byNumber(6);
      expect(l6.hasTeapotSteam, isTrue);
      expect(l6.hasQuarterGoldBonus, isTrue);
      expect(l6.maxQuarterGoldSpawns, 1);
      expect(l6.hasTeaBride, isFalse);

      // Seviye 7: çay dağıtan gelin + göbek atan 3 teyze
      final l7 = AltinGunuLevelCatalog.byNumber(7);
      expect(l7.hasTeaBride, isTrue);
      expect(l7.dancingTeyzeCount, 3);
      expect(l7.maxQuarterGoldSpawns, 1);

      // Seviye 8: göbek atan 4 teyze, 5+ sabit teyze, 1–2 çeyrek altın
      final l8 = AltinGunuLevelCatalog.byNumber(8);
      expect(l8.dancingTeyzeCount, 4);
      expect(l8.teyzeSeatCount, greaterThanOrEqualTo(5));
      expect(l8.maxQuarterGoldSpawns, 2);
      expect(l8.snatcherKidsCount, 0);

      // Seviye 9–10: çocuklar (2 -> 3), 6 teyze
      expect(AltinGunuLevelCatalog.byNumber(9).snatcherKidsCount, 2);
      expect(AltinGunuLevelCatalog.byNumber(10).snatcherKidsCount, 3);
      expect(AltinGunuLevelCatalog.byNumber(10).teyzeSeatCount, 6);

      final amb = File('assets/${AltinGunuAudioService.ambienceAsset}');
      expect(amb.existsSync(), isTrue);
      expect(amb.lengthSync(), greaterThan(10000));
    });

    test('All 10 Altın Günü levels reach 3 stars with simulated perfect play & zero overlapping obstacles', () {
      for (final def in AltinGunuLevelCatalog.levels) {
        final vm = AltinGunuViewModel(
          level: def,
          random: Random(400 + def.levelNumber),
          enableHaptics: false,
        );
        vm.startLevel();

        var guard = 0;
        while (vm.phase == GamePhase.playing && guard < 4800) {
          guard++;
          expect(
            vm.activeObstacleCount,
            lessThanOrEqualTo(1),
            reason: 'Overlapping obstacles in Altın Günü Lv ${def.levelNumber}!',
          );

          // Tül ekranı kapattıysa hemen aşağı kaydırarak kaldır
          if (vm.isTulleCovered) {
            vm.onPointerDown(const Offset(195, 270));
            vm.onPointerMove(const Offset(195, 350));
            vm.onPointerUp();
          }

          bool blocksPoint(Offset aim, Offset obs, double radius) {
            final a = SharedThrowMechanics.playerPos;
            final ab = aim - a;
            final lenSq = ab.dx * ab.dx + ab.dy * ab.dy;
            if (lenSq < 1) return false;
            final t = (((obs.dx - a.dx) * ab.dx + (obs.dy - a.dy) * ab.dy) /
                    lenSq)
                .clamp(0.0, 1.0);
            final closest = Offset(a.dx + ab.dx * t, a.dy + ab.dy * t);
            return (closest - obs).distance <= radius;
          }

          bool pathClearFor(Offset aim) {
            final bride = vm.activeTeaBride;
            if (bride != null && aim.dy <= AltinGunuLayout.teaBrideLaneY + 38.0) {
              if (bride.phase == TeaBridePhase.warning) {
                if (bride.warningRemaining < 0.78) return false;
              } else {
                final dir = bride.fromLeft ? 1.0 : -1.0;
                for (final dtFuture in [0.0, 0.22, 0.45, 0.68, 0.90]) {
                  final fp = bride.position.translate(dir * bride.speed * dtFuture, 0);
                  if (blocksPoint(aim, fp, bride.hitRadius + 24.0)) return false;
                }
              }
            }
            final dist = (aim - SharedThrowMechanics.playerPos).distance;
            final approxCharge = ((dist - SharedThrowMechanics.minThrowDistance) /
                    (SharedThrowMechanics.maxThrowDistance -
                        SharedThrowMechanics.minThrowDistance))
                .clamp(0.0, 1.0);
            final flightSec =
                SharedThrowMechanics.flightDurationForCharge(approxCharge);
            for (final kid in vm.kids) {
              if (kid.isEscaping) continue;
              final dyTotal = aim.dy - SharedThrowMechanics.playerPos.dy;
              if (dyTotal.abs() < 1) continue;
              final progressAtKid =
                  (kid.position.dy - SharedThrowMechanics.playerPos.dy) / dyTotal;
              if (progressAtKid < 0.28 || progressAtKid > 0.96) continue;
              final tCross = progressAtKid * flightSec;
              final simitX = SharedThrowMechanics.playerPos.dx +
                  (aim.dx - SharedThrowMechanics.playerPos.dx) * progressAtKid;
              final kidX = (kid.position.dx + kid.dirX * kid.speed * tCross)
                  .clamp(AltinGunuLayout.kidsMinX, AltinGunuLayout.kidsMaxX);
              if ((simitX - kidX).abs() <= kid.interceptRadius + 4.0) {
                return false;
              }
            }
            return true;
          }

          final waiting = vm.targets
              .where((t) =>
                  t.status == AltinGunuTargetStatus.waiting &&
                  pathClearFor(t.position))
              .toList()
            ..sort((a, b) => a.patienceLeft.compareTo(b.patienceLeft));

          if (waiting.isNotEmpty && vm.canThrowNow && vm.simits.isEmpty) {
            final target = waiting.first;

            Offset aimPointFor(AltinGunuTargetInstance t) {
              if (!t.isMoving) return t.position;
              final dist =
                  (t.position - SharedThrowMechanics.playerPos).distance;
              final approxCharge =
                  ((dist - SharedThrowMechanics.minThrowDistance) /
                          (SharedThrowMechanics.maxThrowDistance -
                              SharedThrowMechanics.minThrowDistance))
                      .clamp(0.0, 1.0);
              final flightSec =
                  SharedThrowMechanics.flightDurationForCharge(approxCharge);
              final predX = (t.position.dx + t.moveDirX * t.moveSpeed * flightSec)
                  .clamp(AltinGunuLayout.danceMinX, AltinGunuLayout.danceMaxX);
              return Offset(predX, t.basePosition.dy);
            }

            Offset compensatedPointerFor(Offset aim) {
              final rawAngle = SharedThrowMechanics.computeAimAngle(aim);
              final drift = (vm.activeSlipper?.aimWobbleRadians ?? 0.0) +
                  (vm.activeSteam?.aimDriftRadians ?? 0.0);
              final compAngle = (rawAngle - drift).clamp(-pi * 0.85, -pi * 0.15);
              return Offset(
                SharedThrowMechanics.playerPos.dx + cos(compAngle) * 200.0,
                SharedThrowMechanics.playerPos.dy + sin(compAngle) * 200.0,
              );
            }

            vm.onPointerDown(compensatedPointerFor(aimPointFor(target)));
            var chargeSteps = 0;
            var locked = false;
            while (vm.isCharging && chargeSteps < 240) {
              final aim = aimPointFor(target);
              if (!pathClearFor(aim)) break;
              vm.onPointerMove(compensatedPointerFor(aim));
              if ((vm.predictedLandingPoint - aim).distance <= 14.0) {
                locked = true;
                break;
              }
              vm.tick(0.01);
              chargeSteps++;
            }
            if (locked &&
                vm.isCharging &&
                pathClearFor(vm.predictedLandingPoint)) {
              vm.onPointerUp();
            } else {
              vm.onPointerCancel();
            }
          }
          vm.tick(0.05);
        }

        expect(
          vm.phase,
          GamePhase.won,
          reason:
              'Altın Günü Lv ${def.levelNumber} should be winnable (lives=${vm.lives}, brideHits=${vm.teaBrideHitCount}, snatches=${vm.kidsSnatchCount}, served=${vm.servedCount})',
        );
        expect(
          vm.earnedStars,
          3,
          reason:
              'Altın Günü Lv ${def.levelNumber} got ${vm.earnedStars}★ (score=${vm.score}, need=${def.threeStarScore})',
        );
      }
    });

    test('Mother slipper wobbles aim with exact notice then recovers cleanly', () {
      final audio = _SpyAltinGunuAudioPlayer();
      final vm = AltinGunuViewModel(
        level: AltinGunuLevelCatalog.byNumber(3),
        audioPlayer: audio,
        random: Random(303),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1200 && !vm.isSlipperDazed; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isSlipperDazed, isTrue);
      expect(audio.slipperCalls, greaterThanOrEqualTo(1));
      expect(
        vm.topNotice?.text,
        'Ayakkabıyla eve girdiğin için anne terliğini yedin!',
      );
      // Terlik sonrası nişangâh şaşar
      vm.tick(0.15);
      expect(vm.activeSlipper!.aimWobbleRadians.abs(), greaterThan(0.01));

      // Birkaç saniye sonra kendiliğinden düzelir
      for (var i = 0; i < 120 && vm.isSlipperDazed; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isSlipperDazed, isFalse);
      expect(vm.activeSlipper, isNull);
    });

    test('Tulle curtain covers view with exact text, slows time 0.5x, and swiping down dismisses without throwing', () {
      final audio = _SpyAltinGunuAudioPlayer();
      final vm = AltinGunuViewModel(
        level: AltinGunuLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(505),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 1600 && !vm.isTulleCovered; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isTulleCovered, isTrue);
      expect(vm.currentTimeFlowFactor, 0.5);
      expect(vm.topNotice?.text, 'Rüzgâr çıktı, tül yüzüne geldi!');
      expect(audio.tulleCalls, greaterThanOrEqualTo(1));

      final throwsBefore = vm.throwsCount;
      vm.onPointerDown(const Offset(195, 250));
      vm.onPointerMove(const Offset(195, 330));
      vm.onPointerUp();

      expect(vm.isTulleCovered, isFalse);
      expect(vm.tulleSwipedDismissCount, 1);
      expect(vm.throwsCount, throwsBefore); // Atış sayılmaz!
      expect(vm.currentTimeFlowFactor, 1.0);
    });

    test('Teapot steam activates with exact text and clears automatically after its duration', () {
      final audio = _SpyAltinGunuAudioPlayer();
      final vm = AltinGunuViewModel(
        level: AltinGunuLevelCatalog.byNumber(6),
        audioPlayer: audio,
        random: Random(606),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 2000 && !vm.isSteamActive; i++) {
        if (vm.isTulleCovered) {
          vm.onPointerDown(const Offset(195, 250));
          vm.onPointerMove(const Offset(195, 330));
          vm.onPointerUp();
        }
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isSteamActive, isTrue);
      expect(vm.topNotice?.text, 'Buhar odayı kapladı!');
      expect(audio.steamCalls, greaterThanOrEqualTo(1));

      // Birkaç saniye sonra buhar kendiliğinden dağılır
      for (var i = 0; i < 140 && vm.activeSteam != null; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeSteam, isNull);
    });

    test('Tea-serving bride deducts -1 life with exact text when hit, and gives no extra penalty on miss', () {
      final audio = _SpyAltinGunuAudioPlayer();
      final vm = AltinGunuViewModel(
        level: AltinGunuLevelCatalog.byNumber(7),
        audioPlayer: audio,
        random: Random(707),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 2400 && !vm.isTeaBrideCrossing; i++) {
        if (vm.isTulleCovered) {
          vm.onPointerDown(const Offset(195, 250));
          vm.onPointerMove(const Offset(195, 330));
          vm.onPointerUp();
        }
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isTeaBrideCrossing, isTrue);
      expect(vm.currentPatienceFlowFactor, 0.5);

      // Gelin yürürken ıskalanırsa can kaybı olmaz
      final bride = vm.activeTeaBride!;
      bride.position = const Offset(60.0, AltinGunuLayout.teaBrideLaneY);
      final livesBeforeMiss = vm.lives;
      vm.onPointerDown(const Offset(330, 520));
      vm.tick(0.08);
      vm.onPointerUp();
      for (var i = 0; i < 50 && vm.simits.isNotEmpty; i++) {
        bride.position = const Offset(60.0, AltinGunuLayout.teaBrideLaneY);
        vm.tick(0.02);
      }
      expect(vm.lives, livesBeforeMiss);

      // Atış bekleme süresini tamamla ve geline çarp -> -1 can ve "Çaylar döküldü!"
      for (var i = 0; i < 30 && !vm.canThrowNow; i++) {
        bride.position = const Offset(195.0, AltinGunuLayout.teaBrideLaneY);
        vm.tick(0.02);
      }
      bride.position = const Offset(195.0, AltinGunuLayout.teaBrideLaneY);
      vm.onPointerDown(bride.position);
      for (var i = 0; i < 160 && vm.isCharging; i++) {
        bride.position = const Offset(195.0, AltinGunuLayout.teaBrideLaneY);
        vm.onPointerMove(bride.position);
        if ((vm.predictedLandingPoint - bride.position).distance <= 12.0) {
          break;
        }
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 60 && vm.teaBrideHitCount == 0; i++) {
        bride.position = const Offset(195.0, AltinGunuLayout.teaBrideLaneY);
        vm.tick(0.02);
      }
      expect(vm.teaBrideHitCount, 1);
      expect(vm.lives, livesBeforeMiss - 1);
      expect(vm.topNotice?.text, 'Çaylar döküldü!');
      expect(audio.teaSpillCalls, 1);
    });

    test('Quarter gold bonus gives +1 life (max 5) with exact texts, does not add score/served, and dining table miss counts as miss', () {
      final audio = _SpyAltinGunuAudioPlayer();
      final vm = AltinGunuViewModel(
        level: AltinGunuLevelCatalog.byNumber(6),
        audioPlayer: audio,
        random: Random(612),
        enableHaptics: false,
      );
      vm.startLevel();

      // Yemek masasına düşen simit ıska sayılır (can gitmez)
      final tableCenter = AltinGunuLayout.diningTableRect.center;
      final livesAtStart = vm.lives;
      vm.onPointerDown(tableCenter);
      for (var i = 0; i < 200 && vm.isCharging; i++) {
        vm.onPointerMove(tableCenter);
        if ((vm.predictedLandingPoint - tableCenter).distance <= 12.0) break;
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 60 && vm.simits.isNotEmpty; i++) {
        vm.tick(0.02);
      }
      expect(vm.tableMissCount, 1);
      expect(vm.missedCount, greaterThanOrEqualTo(1));
      expect(vm.lives, livesAtStart);

      // Çeyrek altın çıkana kadar ilerlet
      for (var i = 0; i < 1400 && vm.activeQuarterGold == null; i++) {
        if (vm.isTulleCovered) {
          vm.onPointerDown(const Offset(195, 250));
          vm.onPointerMove(const Offset(195, 330));
          vm.onPointerUp();
        }
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeQuarterGold, isNotNull);
      expect(vm.activeObstacleCount, 0);
      expect(vm.topNotice?.text, 'Babannenin çeyrek altınını havada kap!');

      final gold = vm.activeQuarterGold!;
      gold.position = const Offset(195.0, AltinGunuLayout.quarterGoldY);
      final scoreBefore = vm.score;
      final servedBefore = vm.servedCount;
      final livesBefore = vm.lives;

      vm.onPointerDown(gold.position);
      var guard = 0;
      while (vm.isCharging && guard < 220) {
        gold.position = const Offset(195.0, AltinGunuLayout.quarterGoldY);
        vm.onPointerMove(gold.position);
        if ((vm.predictedLandingPoint - gold.position).distance <= 12.0) {
          break;
        }
        vm.tick(0.01);
        guard++;
      }
      expect(vm.isLockedOnQuarterGold, isTrue);
      vm.onPointerUp();
      for (var i = 0; i < 60 && !gold.caught; i++) {
        gold.position = const Offset(195.0, AltinGunuLayout.quarterGoldY);
        vm.tick(0.02);
      }
      expect(gold.caught, isTrue);
      expect(vm.quarterGoldCaughtCount, 1);
      expect(vm.lives, livesBefore + 1);
      expect(vm.lives, lessThanOrEqualTo(SharedThrowMechanics.maxLivesWithBonus));
      expect(vm.score, scoreBefore);
      expect(vm.servedCount, servedBefore);
      expect(vm.topNotice?.text, 'Altın kurtuldu!');
      expect(audio.quarterGoldCalls, 1);
    });

    test('Level 9-10 kids snatch flying simits mid-air as miss (zero life loss) with escape animation and child speech', () {
      final audio = _SpyAltinGunuAudioPlayer();
      final vm = AltinGunuViewModel(
        level: AltinGunuLevelCatalog.byNumber(9),
        audioPlayer: audio,
        random: Random(909),
        enableHaptics: false,
      );
      vm.startLevel();
      expect(vm.kids.length, 2);

      // Birinci çocuğu doğrudan atış hattına yerleştir
      final kid = vm.kids.first;
      kid.position = const Offset(195.0, 440.0);
      final livesBefore = vm.lives;

      // Çocuğun arkasındaki üst hedefe doğru at
      const farPoint = Offset(195.0, 260.0);
      vm.onPointerDown(farPoint);
      for (var i = 0; i < 200 && vm.isCharging; i++) {
        vm.onPointerMove(farPoint);
        if ((vm.predictedLandingPoint - farPoint).distance <= 14.0) break;
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 60 && vm.kidsSnatchCount == 0; i++) {
        kid.position = const Offset(195.0, 440.0);
        vm.tick(0.02);
      }

      expect(vm.kidsSnatchCount, 1);
      expect(vm.lives, livesBefore); // Ek ceza / can kaybı YOK!
      expect(vm.missedCount, greaterThanOrEqualTo(1));
      final snatcher = vm.kids.firstWhere((k) => k.isEscaping);
      expect(snatcher.isEscaping, isTrue);
      expect(AltinGunuVoiceLines.childGrabTexts, contains(snatcher.speech));
      expect(
        audio.playedLines.any((l) => l.role == AltinGunuVoiceRole.cocuk),
        isTrue,
      );
    });

    test('Altın Günü voice lines (168 paths, 3 variants, female/child only, non-repeating, mute safety) & 240-star persistence + painter', () async {
      // 1) 168 benzersiz dosya yolu, 3 varyant, geçerli ad kuralı, sıfır erkek ses
      final allPaths = AltinGunuVoiceLines.allAssetPaths;
      expect(allPaths.length, 168);
      expect(allPaths.toSet().length, allPaths.length);
      final validRegex = RegExp(r'^audio/altin_gunu/altin_[a-z0-9_]+\.mp3$');
      for (final p in allPaths) {
        expect(validRegex.hasMatch(p), isTrue, reason: p);
        final file = File('assets/$p');
        expect(file.existsSync(), isTrue, reason: 'Missing assets/$p');
        expect(file.lengthSync(), greaterThan(512), reason: 'Empty assets/$p');
      }
      for (final line in AltinGunuVoiceLines.all) {
        expect(line.variants.length, 3);
        expect(
          line.gender == AltinGunuVoiceGender.female ||
              line.gender == AltinGunuVoiceGender.child,
          isTrue,
        );
      }

      // 2) Rol eşleme
      expect(
        AltinGunuVoiceLines.roleForTarget(AltinGunuTargetKind.host),
        AltinGunuVoiceRole.evSahibi,
      );
      expect(
        AltinGunuVoiceLines.roleForTarget(AltinGunuTargetKind.motherInLaw),
        AltinGunuVoiceRole.kayinvalide,
      );
      expect(
        AltinGunuVoiceLines.roleForTarget(AltinGunuTargetKind.teyze),
        AltinGunuVoiceRole.teyze,
      );
      expect(
        AltinGunuVoiceLines.roleForTarget(AltinGunuTargetKind.dancingTeyze),
        AltinGunuVoiceRole.teyze,
      );

      // 3) Aynı varyant art arda seçilmez & ses kapalıyken null döner
      final svc = AltinGunuAudioService(enabled: false, random: Random(42));
      expect(svc.playVoiceLine(AltinGunuVoiceLines.all.first), isNull);
      for (final sample in [
        AltinGunuVoiceLines.forRoleAndMood(AltinGunuVoiceRole.evSahibi, AltinGunuVoiceMood.thanks).first,
        AltinGunuVoiceLines.forRoleAndMood(AltinGunuVoiceRole.teyze, AltinGunuVoiceMood.miss).first,
        AltinGunuVoiceLines.forRoleAndMood(AltinGunuVoiceRole.kayinvalide, AltinGunuVoiceMood.thanks).first,
        AltinGunuVoiceLines.forRoleAndMood(AltinGunuVoiceRole.cocuk, AltinGunuVoiceMood.grab).first,
      ]) {
        String? prev;
        for (var i = 0; i < 20; i++) {
          final next = svc.pickVariantAssetPath(sample);
          expect(next, isNot(equals(prev)));
          prev = next;
        }
      }

      // 4) Ses kapalıyken çalmaz ama konuşma balonu çıkar; açıkken rol + metin eşleşir
      final mutedSpy = _SpyAltinGunuAudioPlayer(enabled: false);
      final mutedVm = AltinGunuViewModel(
        level: AltinGunuLevelCatalog.byNumber(1),
        audioPlayer: mutedSpy,
        initialSoundEnabled: false,
        random: Random(7),
        enableHaptics: false,
      );
      mutedVm.startLevel();
      final t1 = mutedVm.targets.first;
      mutedVm.onPointerDown(t1.position);
      var guard = 0;
      while (!identical(mutedVm.lockedTarget, t1) && guard < 200) {
        mutedVm.tick(0.01);
        guard++;
      }
      mutedVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        mutedVm.tick(0.02);
      }
      expect(t1.speech, isNotEmpty);
      expect(mutedSpy.playedLines, isEmpty);

      final loudSpy = _SpyAltinGunuAudioPlayer(enabled: true);
      final loudVm = AltinGunuViewModel(
        level: AltinGunuLevelCatalog.byNumber(1),
        audioPlayer: loudSpy,
        initialSoundEnabled: true,
        random: Random(11),
        enableHaptics: false,
      );
      loudVm.startLevel();
      final t2 = loudVm.targets.first;
      loudVm.onPointerDown(t2.position);
      guard = 0;
      while (!identical(loudVm.lockedTarget, t2) && guard < 200) {
        loudVm.tick(0.01);
        guard++;
      }
      loudVm.onPointerUp();
      for (var i = 0; i < 45; i++) {
        loudVm.tick(0.02);
      }
      expect(loudSpy.playedLines.length, 1);
      expect(loudSpy.playedLines.first.text, t2.speech);
      expect(
        loudSpy.playedLines.first.role,
        AltinGunuVoiceLines.roleForTarget(t2.kind),
      );

      // 5) 240 yıldız ilerleme kaydı, eski Final kilidi korunması ve AltinGunuPainter çizimi
      SharedPreferences.setMockInitialValues({
        'celebrated_unlock_final': true,
        'level_1_stars': 3,
      });
      final legacyRepo = ProgressRepository();
      expect(await legacyRepo.isFinalChapterUnlocked(), isTrue);

      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      for (var n = 1; n <= 10; n++) {
        await repo.saveLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveVapurLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePazarLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveHamamLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePiknikLevelResult(levelNumber: n, stars: 3, score: 2500);
        await repo.saveDugunLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveBayramLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveAltinGunuLevelResult(levelNumber: n, stars: 3, score: 2800);
      }
      expect(await repo.getAltinGunuTotalStars(), 30);
      expect(await repo.getAltinGunuHighestUnlockedLevel(), 10);
      expect(await repo.isAltinGunuCompleted(), isTrue);
      expect(await repo.getAllChaptersTotalStars(), 240);

      final celebrations = await repo.consumeNewlyUnlockedChapters();
      expect(celebrations.map((c) => c.id), contains('altin_gunu'));
      expect(celebrations.map((c) => c.id), contains('mahalle_maci'));

      final paintVm = AltinGunuViewModel(
        level: AltinGunuLevelCatalog.byNumber(10),
        random: Random(99),
        enableHaptics: false,
      );
      paintVm.startLevel();
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      AltinGunuPainter(vm: paintVm).paint(
        canvas,
        const Size(
          SharedThrowMechanics.worldWidth,
          SharedThrowMechanics.worldHeight,
        ),
      );
      final pic = recorder.endRecording();
      pic.dispose();
    });
  });

  group('Mahalle Maçı (9th chapter) — 10 levels, pitch, keepers, 4 obstacles, salçalı ekmek & Abi audio priority', () {
    test('Catalog target/obstacle/bonus unlock levels, reachability (<=485 px) and procedural SFX exist', () {
      expect(MahalleMaciLevelCatalog.levels.length, 10);

      // Seviye 1: 2 oyuncu + 1 seyirci (engelsiz)
      final lv1 = MahalleMaciLevelCatalog.byNumber(1);
      expect(lv1.playingKidsCount, 2);
      expect(lv1.spectatorCount, 1);
      expect(lv1.hasBakkalAmca, isFalse);
      expect(lv1.hasBalconyAuntie, isFalse);
      expect(lv1.goalkeeperCount, 0);
      expect(lv1.hasDustCloud, isFalse);
      expect(lv1.hasBallHitHero, isFalse);
      expect(lv1.hasMahalleAbisi, isFalse);
      expect(lv1.hasMomDinnerCall, isFalse);
      expect(lv1.hasSalcaliEkmekBonus, isFalse);

      // Seviye 2: 3. oyuncu + bakkal amca + top getiren çocuk (engelsiz)
      final lv2 = MahalleMaciLevelCatalog.byNumber(2);
      expect(lv2.playingKidsCount, 3);
      expect(lv2.hasBakkalAmca, isTrue);
      expect(lv2.hasBallRetriever, isTrue);
      expect(lv2.hasDustCloud, isFalse);
      expect(lv2.hasBallHitHero, isFalse);
      expect(lv2.hasMahalleAbisi, isFalse);
      expect(lv2.hasMomDinnerCall, isFalse);

      // Seviye 3: toz bulutu açılır
      final lv3 = MahalleMaciLevelCatalog.byNumber(3);
      expect(lv3.hasDustCloud, isTrue);
      expect(lv3.hasBallHitHero, isFalse);

      // Seviye 4: ilk kaleci + 4 oyuncu
      final lv4 = MahalleMaciLevelCatalog.byNumber(4);
      expect(lv4.goalkeeperCount, 1);
      expect(lv4.playingKidsCount, 4);

      // Seviye 5: balkondaki teyze + salçalı ekmek bonusu (1 kez)
      final lv5 = MahalleMaciLevelCatalog.byNumber(5);
      expect(lv5.hasBalconyAuntie, isTrue);
      expect(lv5.hasSalcaliEkmekBonus, isTrue);
      expect(lv5.maxSalcaliEkmekSpawns, 1);
      expect(lv5.hasBallHitHero, isFalse);

      // Seviye 6: top sana çarptı açılır (salçalı ekmek 1 kez)
      final lv6 = MahalleMaciLevelCatalog.byNumber(6);
      expect(lv6.hasBallHitHero, isTrue);
      expect(lv6.maxSalcaliEkmekSpawns, 1);
      expect(lv6.hasMahalleAbisi, isFalse);

      // Seviye 7: mahalle abisi açılır + 5 oyuncu + salçalı ekmek (1–2 kez)
      final lv7 = MahalleMaciLevelCatalog.byNumber(7);
      expect(lv7.hasMahalleAbisi, isTrue);
      expect(lv7.playingKidsCount, 5);
      expect(lv7.maxSalcaliEkmekSpawns, 2);
      expect(lv7.hasMomDinnerCall, isFalse);

      // Seviye 8: ikinci kaleci + "annesi yemeğe çağırdı" olayı
      final lv8 = MahalleMaciLevelCatalog.byNumber(8);
      expect(lv8.goalkeeperCount, 2);
      expect(lv8.hasMomDinnerCall, isTrue);

      // Seviye 9: 6 oyuncu, hızlı top, olay sıklaşır
      final lv9 = MahalleMaciLevelCatalog.byNumber(9);
      expect(lv9.playingKidsCount, 6);
      expect(lv9.ballSpeed, greaterThan(lv8.ballSpeed));
      expect(lv9.momCallIntervalSeconds, lessThan(lv8.momCallIntervalSeconds));

      // Seviye 10: tüm unsurlar, 7 oyuncu, akşam sokak lambaları
      final lv10 = MahalleMaciLevelCatalog.byNumber(10);
      expect(lv10.playingKidsCount, 7);
      expect(lv10.goalkeeperCount, 2);
      expect(lv10.streetLampsOn, isTrue);
      expect(lv10.sunsetFactor, 1.0);

      // Tüm hedef ve bonus noktaları atış menzili (<=485 px) içinde
      final points = <Offset>[
        MahalleMaciLayout.balconyAuntiePos,
        MahalleMaciLayout.bakkalAmcaPos,
        MahalleMaciLayout.leftGoalCenter,
        MahalleMaciLayout.rightGoalCenter,
        MahalleMaciLayout.ballRetrieverStonePos,
        ...MahalleMaciLayout.spectatorSeats,
        Offset(MahalleMaciLayout.fieldMinX, MahalleMaciLayout.fieldMinY),
        Offset(MahalleMaciLayout.fieldMaxX, MahalleMaciLayout.fieldMinY),
        Offset(MahalleMaciLayout.salcaliMinX, MahalleMaciLayout.salcaliStartY),
        Offset(MahalleMaciLayout.salcaliMaxX, MahalleMaciLayout.salcaliStartY),
      ];
      for (final pt in points) {
        final dist = (pt - SharedThrowMechanics.playerPos).distance;
        expect(
          dist,
          lessThanOrEqualTo(SharedThrowMechanics.maxThrowDistance - 15.0),
          reason: 'Out of throw reach: $pt ($dist px)',
        );
      }

      // Özgün prosedürel ortam ve efekt dosyaları diskte mevcut
      for (final p in const [
        'assets/audio/mahalle_maci/mahalle_ambience.mp3',
        'assets/audio/mahalle_maci/mahalle_ball_kick.mp3',
        'assets/audio/mahalle_maci/mahalle_dust_gust.mp3',
      ]) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: 'Missing $p');
        expect(f.lengthSync(), greaterThan(1000), reason: 'Too small: $p');
      }
    });

    test('All 10 Mahalle Maçı levels reach 3 stars with simulated perfect play & zero overlapping obstacles or bonus', () {
      for (final def in MahalleMaciLevelCatalog.levels) {
        final audio = _SpyMahalleMaciAudioPlayer();
        final vm = MahalleMaciViewModel(
          level: def,
          audioPlayer: audio,
          random: Random(400 + def.levelNumber),
          enableHaptics: false,
        );
        vm.startLevel();

        // Seviye 1'de sahada tam 2 oyuncu + 1 seyirci hazır başlar
        if (def.levelNumber == 1) {
          expect(
            vm.targets.where((t) => t.kind == MahalleTargetKind.playingKid).length,
            2,
          );
          expect(
            vm.targets.where((t) => t.kind == MahalleTargetKind.spectatorKid).length,
            1,
          );
        }

        bool pathClearFor(Offset aim) {
          final abi = vm.activeAbi;
          if (abi != null &&
              abi.phase == MahalleAbisiPhase.crossing &&
              aim.dy <= abi.laneY + 36.0 &&
              (aim.dx - abi.position.dx).abs() < 86.0) {
            return false;
          }
          return true;
        }

        MahalleTargetInstance? chargingFor;
        var maxActiveObstacles = 0;
        var sawObstacleAndBonusOverlap = false;

        for (var step = 0; step < 5000 && vm.phase == GamePhase.playing; step++) {
          if (vm.activeObstacleCount > maxActiveObstacles) {
            maxActiveObstacles = vm.activeObstacleCount;
          }
          if (vm.activeObstacleCount > 0 && vm.activeSalcaliEkmek != null) {
            sawObstacleAndBonusOverlap = true;
          }

          if (!vm.isCharging && vm.canThrowNow && !vm.isBallDazed) {
            final waiting = vm.targets
                .where(
                  (t) =>
                      t.status == MahalleTargetStatus.waiting &&
                      pathClearFor(t.position),
                )
                .toList()
              ..sort((a, b) => a.patienceLeft.compareTo(b.patienceLeft));
            if (waiting.isNotEmpty) {
              chargingFor = waiting.first;
              vm.onPointerDown(chargingFor.position);
            }
          } else if (vm.isCharging) {
            if (chargingFor == null ||
                chargingFor.status != MahalleTargetStatus.waiting ||
                !pathClearFor(chargingFor.position)) {
              vm.onPointerCancel();
              chargingFor = null;
            } else {
              vm.onPointerMove(chargingFor.position);
              if (identical(vm.lockedTarget, chargingFor) &&
                  (vm.predictedLandingPoint - chargingFor.position).distance <=
                      14.0) {
                vm.onPointerUp();
                chargingFor = null;
              }
            }
          }
          vm.tick(0.02);
        }

        expect(
          maxActiveObstacles,
          lessThanOrEqualTo(1),
          reason: 'Level ${def.levelNumber} overlapped two obstacles',
        );
        expect(
          sawObstacleAndBonusOverlap,
          isFalse,
          reason: 'Level ${def.levelNumber} overlapped obstacle and salçalı ekmek',
        );
        expect(
          vm.phase,
          GamePhase.won,
          reason: 'Level ${def.levelNumber} did not win (lives=${vm.lives})',
        );
        expect(
          vm.earnedStars,
          3,
          reason:
              'Level ${def.levelNumber} got ${vm.earnedStars}★ (score=${vm.score}, target=${vm.effectiveThreeStarScore})',
        );
      }
    });

    test('Dust cloud activates with exact text and dissipates automatically without life loss', () {
      final audio = _SpyMahalleMaciAudioPlayer();
      final vm = MahalleMaciViewModel(
        level: MahalleMaciLevelCatalog.byNumber(3),
        audioPlayer: audio,
        random: Random(303),
        enableHaptics: false,
      );
      vm.startLevel();
      final livesBefore = vm.lives;

      for (var i = 0; i < 1600 && !vm.isDustActive; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isDustActive, isTrue);
      expect(vm.topNotice?.text, 'Ortalık toz oldu!');
      expect(audio.dustCalls, greaterThanOrEqualTo(1));

      for (var i = 0; i < 160 && vm.activeDust != null; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeDust, isNull);
      expect(vm.lives, livesBefore);
    });

    test('Ball hitting hero shows exact notice, wobbles aim/charge, then recovers cleanly', () {
      final audio = _SpyMahalleMaciAudioPlayer();
      final vm = MahalleMaciViewModel(
        level: MahalleMaciLevelCatalog.byNumber(6),
        audioPlayer: audio,
        random: Random(606),
        enableHaptics: false,
      );
      vm.startLevel();
      final livesBefore = vm.lives;

      for (var i = 0; i < 2400 && !vm.isBallDazed; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isBallDazed, isTrue);
      expect(vm.topNotice?.text, 'Top sana çarptı!');
      expect(audio.ballBonkCalls, greaterThanOrEqualTo(1));
      expect(vm.activeBallHit!.aimWobbleRadians.abs(), greaterThan(0.0));
      expect(vm.lives, livesBefore);

      // Süresi dolunca nişangâh kendiliğinden düzelir
      for (var i = 0; i < 120 && vm.activeBallHit != null; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeBallHit, isNull);
      expect(vm.effectiveAimAngle, closeTo(vm.aimAngle, 0.25));
    });

    test('Mahalle Abisi is an obstacle (never target), deducts -1 life on hit, zero extra penalty on miss, crossing > speech', () {
      final audio = _SpyMahalleMaciAudioPlayer();
      final vm = MahalleMaciViewModel(
        level: MahalleMaciLevelCatalog.byNumber(7),
        audioPlayer: audio,
        random: Random(707),
        enableHaptics: false,
      );
      vm.startLevel();

      // Hedefler arasında asla Mahalle Abisi yoktur
      expect(MahalleTargetKind.values.map((e) => e.name), isNot(contains('abi')));

      for (var i = 0; i < 2400 && !vm.isAbiCrossing; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isAbiCrossing, isTrue);
      expect(vm.currentPatienceFlowFactor, 0.5);
      final abi = vm.activeAbi!;
      expect(abi.speech, 'At bakayım abinin kıllı göğsüne!');
      expect(abi.estimatedCrossingSeconds, greaterThanOrEqualTo(5.0));
      expect(audio.abiPlayCalls, 1);

      // 1) Abiyi ıskalayarak kenara atış -> can kaybı OLMAZ!
      abi.position = const Offset(60.0, MahalleMaciLayout.abiLaneY);
      final livesBeforeMiss = vm.lives;
      vm.onPointerDown(const Offset(335, 520));
      vm.tick(0.08);
      vm.onPointerUp();
      for (var i = 0; i < 50 && vm.simits.isNotEmpty; i++) {
        abi.position = const Offset(60.0, MahalleMaciLayout.abiLaneY);
        vm.tick(0.02);
      }
      expect(vm.lives, livesBeforeMiss);
      expect(vm.abiHitCount, 0);

      // 2) Abiye simit çarparsa -1 can; AMA abinin sesi KESİLMEZ!
      for (var i = 0; i < 30 && !vm.canThrowNow; i++) {
        abi.position = const Offset(195.0, MahalleMaciLayout.abiLaneY);
        vm.tick(0.02);
      }
      abi.position = const Offset(195.0, MahalleMaciLayout.abiLaneY);
      vm.onPointerDown(abi.position);
      for (var i = 0; i < 160 && vm.isCharging; i++) {
        abi.position = const Offset(195.0, MahalleMaciLayout.abiLaneY);
        vm.onPointerMove(abi.position);
        if ((vm.predictedLandingPoint - abi.position).distance <= 12.0) {
          break;
        }
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 60 && vm.abiHitCount == 0; i++) {
        abi.position = const Offset(195.0, MahalleMaciLayout.abiLaneY);
        vm.tick(0.02);
      }
      expect(vm.abiHitCount, 1);
      expect(vm.lives, livesBeforeMiss - 1);
      expect(audio.abiHitCalls, 1);
      expect(audio.isAbiSpeaking, isTrue);
      expect(audio.abiInterruptedCount, 0);
    });

    test('"Annesi yemeğe çağırdı!" removes 1 player with zero penalty, keeps >=1 player, and level remains winnable', () {
      final audio = _SpyMahalleMaciAudioPlayer();
      final vm = MahalleMaciViewModel(
        level: MahalleMaciLevelCatalog.byNumber(8),
        audioPlayer: audio,
        random: Random(808),
        enableHaptics: false,
      );
      vm.startLevel();

      final livesBefore = vm.lives;
      final baseThreeStar = vm.effectiveThreeStarScore;

      for (var i = 0; i < 3200 && vm.momCalledHomeCount == 0; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.momCalledHomeCount, greaterThanOrEqualTo(1));
      expect(vm.lives, livesBefore); // Ceza YOK!
      expect(vm.activeWaitingPlayingKidsCount, greaterThanOrEqualTo(1)); // En az 1 oyuncu kalır!
      expect(vm.effectiveThreeStarScore, lessThan(baseThreeStar)); // Adil yıldız ayarı!
      expect(vm.topNotice?.text, 'Annesi yemeğe çağırdı!');
    });

    test('Salçalı ekmek bonus grants +1 life up to max 5 with exact texts, no score/served addition, no penalty on miss', () {
      final audio = _SpyMahalleMaciAudioPlayer();
      final vm = MahalleMaciViewModel(
        level: MahalleMaciLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(505),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 2200 && vm.activeSalcaliEkmek == null; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeSalcaliEkmek, isNotNull);
      expect(vm.topNotice?.text, 'Salçalı ekmeği havada yakala!');

      final bonus = vm.activeSalcaliEkmek!;
      final livesBefore = vm.lives;
      final scoreBefore = vm.score;
      final servedBefore = vm.servedCount;
      bonus.position = const Offset(195.0, 290.0);

      vm.onPointerDown(bonus.position);
      for (var i = 0; i < 180 && vm.isCharging; i++) {
        bonus.position = const Offset(195.0, 290.0);
        vm.onPointerMove(bonus.position);
        if ((vm.predictedLandingPoint - bonus.position).distance <= 12.0) {
          break;
        }
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 60 && !bonus.caught; i++) {
        bonus.position = const Offset(195.0, 290.0);
        vm.tick(0.02);
      }
      expect(bonus.caught, isTrue);
      expect(vm.salcaliCaughtCount, 1);
      expect(vm.lives, min(SharedThrowMechanics.maxLivesWithBonus, livesBefore + 1));
      expect(vm.score, scoreBefore);
      expect(vm.servedCount, servedBefore);
      expect(vm.topNotice?.text, 'Salçalı ekmek kurtuldu!');
      expect(audio.salcaliCalls, 1);

      // Salçalı ekmek kaçırılırsa ceza olmadan yere iner ve kaybolur
      final vmMiss = MahalleMaciViewModel(
        level: MahalleMaciLevelCatalog.byNumber(5),
        audioPlayer: _SpyMahalleMaciAudioPlayer(),
        random: Random(515),
        enableHaptics: false,
      );
      vmMiss.startLevel();
      for (var i = 0; i < 2200 && vmMiss.activeSalcaliEkmek == null; i++) {
        for (final t in vmMiss.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vmMiss.tick(0.05);
      }
      expect(vmMiss.activeSalcaliEkmek, isNotNull);
      final livesBeforeMiss = vmMiss.lives;
      for (var i = 0; i < 400 && vmMiss.activeSalcaliEkmek != null; i++) {
        for (final t in vmMiss.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vmMiss.tick(0.05);
      }
      expect(vmMiss.activeSalcaliEkmek, isNull);
      expect(vmMiss.lives, livesBeforeMiss);
    });

    test('Voice lines (123 paths, non-repeating variants, mute safety) & CRITICAL Mahalle Abisi never-interrupted audio rule', () async {
      // 1) 41 replik × 3 varyant = 123 dosya, kesin cinsiyet eşleşmesi, ASCII dosya adları ve disk doğrulaması
      expect(MahalleMaciVoiceLines.all.length, 41);
      expect(MahalleMaciVoiceLines.allAssetPaths.length, 123);
      final asciiPattern = RegExp(r'^audio/mahalle_maci/mahalle_[a-z0-9_]+\.mp3$');
      for (final line in MahalleMaciVoiceLines.all) {
        expect(line.variants, ['a', 'b', 'c']);
        for (final p in line.assetPaths) {
          expect(asciiPattern.hasMatch(p), isTrue, reason: 'Invalid path: $p');
          final file = File('assets/$p');
          expect(file.existsSync(), isTrue, reason: 'Missing voice MP3: assets/$p');
          expect(file.lengthSync(), greaterThan(512), reason: 'Empty voice MP3: assets/$p');
        }
        if (line.role == MahalleMaciVoiceRole.teyze) {
          expect(line.gender, MahalleMaciVoiceGender.female);
        } else if (line.role == MahalleMaciVoiceRole.bakkal ||
            line.role == MahalleMaciVoiceRole.abi) {
          expect(line.gender, MahalleMaciVoiceGender.male);
        } else {
          expect(line.gender, MahalleMaciVoiceGender.child);
        }
      }

      // 2) Gerçek MahalleMaciAudioService (4 ayrı kanal): art arda aynı varyant seçilmez
      final sfxCh = _SpyMahalleAudioChannel();
      final voiceCh = _SpyMahalleAudioChannel();
      final abiCh = _SpyMahalleAudioChannel();
      final ambCh = _SpyMahalleAudioChannel();
      final svc = MahalleMaciAudioService(
        enabled: true,
        sfxChannel: sfxCh,
        voiceChannel: voiceCh,
        abiVoiceChannel: abiCh,
        ambienceChannel: ambCh,
        random: Random(42),
        assetExistsChecker: (_) async => true,
        abiFallbackDuration: const Duration(seconds: 10),
      );
      final sampleLine = MahalleMaciVoiceLines.all.first;
      String? prev;
      final seenVariants = <String>{};
      for (var i = 0; i < 12; i++) {
        final picked = svc.pickVariantAssetPath(sampleLine);
        if (prev != null) {
          expect(picked, isNot(prev));
        }
        prev = picked;
        seenVariants.add(picked);
      }
      expect(seenVariants.length, greaterThanOrEqualTo(2));

      // 3) KRİTİK KURAL: Mahalle Abisi ayrı oynatıcıda çalınır ve ASLA bölünmez!
      final abiPath = svc.playAbiVoiceLine(MahalleMaciVoiceLines.abiObstacleLine);
      expect(abiPath, isNotNull);
      expect(svc.isAbiSpeaking, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(abiCh.playedAssets.length, 1);
      final abiStopsBeforeEvents = abiCh.stopCalls;

      // Atış, isabet, ıska ve hatta abiye çarpma SFX'i ayrı SFX kanalında çalar;
      // _abiVoiceChannel'ı ASLA durdurmaz veya kısmaz!
      svc.playThrow();
      svc.playHit();
      svc.playMiss();
      svc.playAbiHit();
      await Future<void>.delayed(Duration.zero);
      expect(svc.isAbiSpeaking, isTrue);
      expect(abiCh.stopCalls, abiStopsBeforeEvents);
      expect(abiCh.lastVolume, 1.0);
      expect(sfxCh.playedAssets.length, greaterThanOrEqualTo(4));

      // Normal karakter replikleri abi konuşurken abiyi kesmez, kuyruğa alınır!
      final oyuncuLine = MahalleMaciVoiceLines.forRoleAndMood(
        MahalleMaciVoiceRole.oyuncu,
        MahalleMaciVoiceMood.thanks,
      ).first;
      final teyzeLine = MahalleMaciVoiceLines.forRoleAndMood(
        MahalleMaciVoiceRole.teyze,
        MahalleMaciVoiceMood.miss,
      ).first;
      expect(svc.playVoiceLine(oyuncuLine), isNull);
      expect(svc.queuedVoiceLine, oyuncuLine);
      expect(voiceCh.playedAssets, isEmpty);
      expect(svc.isAbiSpeaking, isTrue);
      expect(abiCh.stopCalls, abiStopsBeforeEvents);

      expect(svc.playVoiceLine(teyzeLine), isNull);
      expect(svc.queuedVoiceLine, teyzeLine);
      expect(voiceCh.playedAssets, isEmpty);
      expect(svc.isAbiSpeaking, isTrue);
      expect(abiCh.stopCalls, abiStopsBeforeEvents);

      // Abi konuşmasını bitirince kuyruktaki normal replik otomatik çalınır!
      abiCh.emitComplete();
      await Future<void>.delayed(Duration.zero);
      expect(svc.isAbiSpeaking, isFalse);
      expect(svc.queuedVoiceLine, isNull);
      expect(voiceCh.playedAssets.length, 1);

      // Yalnızca duraklatma/çıkış (stopAmbience) veya sesin kapatılması (enabled=false) abiyi keser!
      svc.playAbiVoiceLine(MahalleMaciVoiceLines.abiObstacleLine);
      await Future<void>.delayed(Duration.zero);
      expect(svc.isAbiSpeaking, isTrue);
      final stopsBeforePause = abiCh.stopCalls;
      svc.stopAmbience();
      expect(svc.isAbiSpeaking, isFalse);
      expect(abiCh.stopCalls, greaterThan(stopsBeforePause));

      svc.playAbiVoiceLine(MahalleMaciVoiceLines.abiObstacleLine);
      await Future<void>.delayed(Duration.zero);
      expect(svc.isAbiSpeaking, isTrue);
      final stopsBeforeMute = abiCh.stopCalls;
      svc.enabled = false;
      expect(svc.isAbiSpeaking, isFalse);
      expect(abiCh.stopCalls, greaterThan(stopsBeforeMute));

      // Ses kapalıyken hiçbir replik çalınmaz!
      expect(svc.playVoiceLine(oyuncuLine), isNull);
      expect(svc.playAbiVoiceLine(MahalleMaciVoiceLines.abiObstacleLine), isNull);

      await svc.dispose();
    });

    test('Mahalle Maçı persistence, 1-star sequential unlock, 270-star total, legacy Final unlock & MahalleMaciPainter render', () async {
      // Eski oyuncuların Final kilidi korunur!
      SharedPreferences.setMockInitialValues({
        'celebrated_unlock_final': true,
        'level_1_stars': 3,
      });
      final legacyRepo = ProgressRepository();
      expect(await legacyRepo.isFinalChapterUnlocked(), isTrue);

      // 9 ana bölüm × 30 ★ = 270 ★ ve ardışık 1★ seviye kilidi
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      expect(await repo.getMahalleMaciHighestUnlockedLevel(), 1);
      await repo.saveMahalleMaciLevelResult(levelNumber: 1, stars: 0, score: 200);
      expect(await repo.getMahalleMaciHighestUnlockedLevel(), 1);
      await repo.saveMahalleMaciLevelResult(levelNumber: 1, stars: 1, score: 500);
      expect(await repo.getMahalleMaciHighestUnlockedLevel(), 2);

      for (var n = 1; n <= 10; n++) {
        await repo.saveLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveVapurLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePazarLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveHamamLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePiknikLevelResult(levelNumber: n, stars: 3, score: 2500);
        await repo.saveDugunLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveBayramLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveAltinGunuLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveMahalleMaciLevelResult(levelNumber: n, stars: 3, score: 2800);
      }
      expect(await repo.getMahalleMaciTotalStars(), 30);
      expect(await repo.getMahalleMaciHighestUnlockedLevel(), 10);
      expect(await repo.isMahalleMaciCompleted(), isTrue);
      expect(await repo.getAllChaptersTotalStars(), 270);
      expect(ProgressRepository.maxMainChaptersTotalStars, 300);

      final celebrations = await repo.consumeNewlyUnlockedChapters();
      expect(celebrations.map((c) => c.id), contains('mahalle_maci'));
      expect(celebrations.map((c) => c.id), contains('asker_ugurlama'));

      // Painter hem ikindi (Sv 1) hem akşam gün batımı + sokak lambaları (Sv 10) çizer!
      for (final levelNum in const [1, 10]) {
        final paintVm = MahalleMaciViewModel(
          level: MahalleMaciLevelCatalog.byNumber(levelNum),
          random: Random(90 + levelNum),
          enableHaptics: false,
        );
        paintVm.startLevel();
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        MahalleMaciPainter(vm: paintVm).paint(
          canvas,
          const Size(
            SharedThrowMechanics.worldWidth,
            SharedThrowMechanics.worldHeight,
          ),
        );
        final pic = recorder.endRecording();
        pic.dispose();
      }
    });
  });

  group('Asker Uğurlaması (10th chapter) — 10 levels, otogar bus, red tulle soldier, 4 obstacles, harçlık & Yenge audio priority', () {
    test('Catalog target/obstacle/bonus unlock levels, soldier red tulle cape, reachability (<=485 px) and procedural SFX exist', () {
      expect(AskerUgurlamaLevelCatalog.levels.length, 10);
      expect(AskerCharacterProfile.soldier.hasRedTulleCape, isTrue);

      // Seviye 1: Asker + Anne + Baba + 1 Akraba + 2 hareketli arkadaş (engelsiz)
      final lv1 = AskerUgurlamaLevelCatalog.byNumber(1);
      expect(lv1.relativeCount, 1);
      expect(lv1.friendsCount, 2);
      expect(lv1.friendsHalayMode, isFalse);
      expect(lv1.soldierTossedInAir, isFalse);
      expect(lv1.hasDavulcu, isFalse);
      expect(lv1.hasZurnaci, isFalse);
      expect(lv1.hasMuavin, isFalse);
      expect(lv1.hasFlareSmoke, isFalse);
      expect(lv1.hasCrescentTulle, isFalse);
      expect(lv1.hasConvoyShake, isFalse);
      expect(lv1.hasHennaYenge, isFalse);
      expect(lv1.hasHarclikBonus, isFalse);

      // Seviye 2: Davulcu + 2 akraba + 3 arkadaş (engelsiz)
      final lv2 = AskerUgurlamaLevelCatalog.byNumber(2);
      expect(lv2.hasDavulcu, isTrue);
      expect(lv2.relativeCount, 2);
      expect(lv2.friendsCount, 3);
      expect(lv2.hasFlareSmoke, isFalse);
      expect(lv2.hasCrescentTulle, isFalse);
      expect(lv2.hasConvoyShake, isFalse);
      expect(lv2.hasHennaYenge, isFalse);

      // Seviye 3: Muavin + Meşale dumanı engeli açılır
      final lv3 = AskerUgurlamaLevelCatalog.byNumber(3);
      expect(lv3.hasMuavin, isTrue);
      expect(lv3.hasFlareSmoke, isTrue);
      expect(lv3.hasCrescentTulle, isFalse);

      // Seviye 4: Zurnacı + Halay çeken arkadaşlar
      final lv4 = AskerUgurlamaLevelCatalog.byNumber(4);
      expect(lv4.hasZurnaci, isTrue);
      expect(lv4.friendsHalayMode, isTrue);
      expect(lv4.soldierTossedInAir, isFalse);

      // Seviye 5: Omuzda havaya atılan asker + Ay-yıldızlı tül + Harçlık (+1 can, 1 kez)
      final lv5 = AskerUgurlamaLevelCatalog.byNumber(5);
      expect(lv5.soldierTossedInAir, isTrue);
      expect(lv5.hasCrescentTulle, isTrue);
      expect(lv5.hasHarclikBonus, isTrue);
      expect(lv5.maxHarclikSpawns, 1);
      expect(lv5.hasConvoyShake, isFalse);

      // Seviye 6: Asker konvoyu engeli açılır
      final lv6 = AskerUgurlamaLevelCatalog.byNumber(6);
      expect(lv6.hasConvoyShake, isTrue);
      expect(lv6.hasHennaYenge, isFalse);

      // Seviye 7: Kına tepsili yenge açılır + Harçlık (2 kez)
      final lv7 = AskerUgurlamaLevelCatalog.byNumber(7);
      expect(lv7.hasHennaYenge, isTrue);
      expect(lv7.maxHarclikSpawns, 2);

      // Seviye 10: 6 halaycı arkadaş, 5 akraba, tam yıldızlı gece
      final lv10 = AskerUgurlamaLevelCatalog.byNumber(10);
      expect(lv10.friendsCount, 6);
      expect(lv10.relativeCount, 5);
      expect(lv10.friendsHalayMode, isTrue);
      expect(lv10.soldierTossedInAir, isTrue);
      expect(lv10.hasMuavin, isTrue);
      expect(lv10.hasDavulcu, isTrue);
      expect(lv10.hasZurnaci, isTrue);
      expect(lv10.nightFactor, 1.0);

      // Tüm hedef ve bonus noktaları atış menzili (<=485 px) içinde
      final points = <Offset>[
        AskerUgurlamaLayout.davulcuPos,
        AskerUgurlamaLayout.zurnaciPos,
        AskerUgurlamaLayout.motherPos,
        AskerUgurlamaLayout.fatherPos,
        AskerUgurlamaLayout.soldierBasePos,
        const Offset(AskerUgurlamaLayout.soldierTossMinX, 326.0),
        const Offset(AskerUgurlamaLayout.soldierTossMaxX, 326.0),
        const Offset(AskerUgurlamaLayout.muavinMinX, AskerUgurlamaLayout.muavinY),
        const Offset(AskerUgurlamaLayout.muavinMaxX, AskerUgurlamaLayout.muavinY),
        ...AskerUgurlamaLayout.relativeSeats,
        const Offset(AskerUgurlamaLayout.friendsMinX, 404.0),
        const Offset(AskerUgurlamaLayout.friendsMaxX, 404.0),
        const Offset(AskerUgurlamaLayout.harclikMinX, AskerUgurlamaLayout.harclikY),
        const Offset(AskerUgurlamaLayout.harclikMaxX, AskerUgurlamaLayout.harclikY),
      ];
      for (final pt in points) {
        final dist = (pt - SharedThrowMechanics.playerPos).distance;
        expect(
          dist,
          lessThanOrEqualTo(SharedThrowMechanics.maxThrowDistance - 15.0),
          reason: 'Out of throw reach: $pt ($dist px)',
        );
      }

      // 3 özgün prosedürel ortam & efekt dosyası diskte mevcut
      for (final p in const [
        'assets/audio/asker_ugurlama/asker_ambience.mp3',
        'assets/audio/asker_ugurlama/asker_convoy_horn.mp3',
        'assets/audio/asker_ugurlama/asker_flare_whoosh.mp3',
      ]) {
        final f = File(p);
        expect(f.existsSync(), isTrue, reason: 'Missing $p');
        expect(f.lengthSync(), greaterThan(1000), reason: 'Too small: $p');
      }
    });

    test('All 10 Asker Uğurlaması levels reach 3 stars with simulated perfect play & zero overlapping obstacles or bonus', () {
      for (final def in AskerUgurlamaLevelCatalog.levels) {
        final audio = _SpyAskerUgurlamaAudioPlayer();
        final vm = AskerUgurlamaViewModel(
          level: def,
          audioPlayer: audio,
          random: Random(900 + def.levelNumber),
          enableHaptics: false,
        );
        vm.startLevel();

        // Seviye 1'de asker adayı (kırmızı tüllü) hazır başlar ve otobüs peronda SABİT durur!
        if (def.levelNumber == 1) {
          final soldier = vm.targets
              .where((t) => t.kind == AskerTargetKind.soldier)
              .firstOrNull;
          expect(soldier, isNotNull);
          expect(soldier!.profile.hasRedTulleCape, isTrue);
          expect(soldier.isTossedInAir, isFalse);
          expect(vm.bus.x, AskerUgurlamaLayout.parkedBusX);
          expect(vm.bus.speed, 0.0);
          expect(vm.bus.isParkedForLuggage, isTrue);
        }

        // Seviye 5+'da asker havaya atılan hareketli hedef!
        if (def.levelNumber >= 5) {
          final soldier = vm.targets
              .where((t) => t.kind == AskerTargetKind.soldier)
              .firstOrNull;
          expect(soldier, isNotNull);
          expect(soldier!.isTossedInAir, isTrue);
          expect(soldier.isMoving, isTrue);
        }

        bool pathClearFor(Offset aim) {
          final yenge = vm.activeYenge;
          if (yenge != null &&
              yenge.phase == HennaYengePhase.crossing &&
              aim.dy <= yenge.laneY + 38.0 &&
              (aim.dx - yenge.position.dx).abs() < 86.0) {
            return false;
          }
          return true;
        }

        AskerTargetInstance? chargingFor;
        var maxActiveObstacles = 0;
        var sawObstacleAndBonusOverlap = false;

        for (var step = 0; step < 5200 && vm.phase == GamePhase.playing; step++) {
          if (vm.activeObstacleCount > maxActiveObstacles) {
            maxActiveObstacles = vm.activeObstacleCount;
          }
          if (vm.activeObstacleCount > 0 && vm.activeHarclik != null) {
            sawObstacleAndBonusOverlap = true;
          }

          // Ay-yıldızlı tül yüzü kaplarsa aşağı kaydırarak hemen temizle!
          if (vm.isTulleCovered) {
            chargingFor = null;
            vm.onPointerDown(const Offset(195, 240));
            vm.onPointerMove(const Offset(195, 340));
            vm.onPointerUp();
            vm.tick(0.02);
            continue;
          }

          if (!vm.isCharging && vm.canThrowNow && !vm.isConvoyShaking) {
            final waiting = vm.targets
                .where(
                  (t) =>
                      t.status == AskerTargetStatus.waiting &&
                      pathClearFor(t.position),
                )
                .toList()
              ..sort((a, b) => a.patienceLeft.compareTo(b.patienceLeft));
            if (waiting.isNotEmpty) {
              chargingFor = waiting.first;
              vm.onPointerDown(chargingFor.position);
            }
          } else if (vm.isCharging) {
            if (chargingFor == null ||
                chargingFor.status != AskerTargetStatus.waiting ||
                !pathClearFor(chargingFor.position)) {
              vm.onPointerCancel();
              chargingFor = null;
            } else {
              vm.onPointerMove(chargingFor.position);
              if (identical(vm.lockedTarget, chargingFor) &&
                  (vm.predictedLandingPoint - chargingFor.position).distance <=
                      14.0) {
                vm.onPointerUp();
                chargingFor = null;
              }
            }
          }
          vm.tick(0.02);
        }

        expect(
          maxActiveObstacles,
          lessThanOrEqualTo(1),
          reason: 'Level ${def.levelNumber} overlapped two obstacles',
        );
        expect(
          sawObstacleAndBonusOverlap,
          isFalse,
          reason: 'Level ${def.levelNumber} overlapped obstacle and harçlık',
        );
        expect(
          vm.bus.x,
          AskerUgurlamaLayout.parkedBusX,
          reason: 'Level ${def.levelNumber} bus must stay stationary at platform',
        );
        expect(
          vm.phase,
          GamePhase.won,
          reason: 'Level ${def.levelNumber} did not win (lives=${vm.lives})',
        );
        expect(
          vm.earnedStars,
          3,
          reason:
              'Level ${def.levelNumber} got ${vm.earnedStars}★ (score=${vm.score}, target=${def.threeStarScore})',
        );
      }
    });

    test('Flare smoke activates with exact text "Arkadaşlar meşale yaktı!" and dissipates cleanly without life loss', () {
      final audio = _SpyAskerUgurlamaAudioPlayer();
      final vm = AskerUgurlamaViewModel(
        level: AskerUgurlamaLevelCatalog.byNumber(3),
        audioPlayer: audio,
        random: Random(303),
        enableHaptics: false,
      );
      vm.startLevel();
      final livesBefore = vm.lives;

      for (var i = 0; i < 1600 && !vm.isFlareActive; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isFlareActive, isTrue);
      expect(vm.topNotice?.text, 'Arkadaşlar meşale yaktı!');
      expect(audio.flareCalls, greaterThanOrEqualTo(1));

      for (var i = 0; i < 160 && vm.activeFlare != null; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeFlare, isNull);
      expect(vm.lives, livesBefore);
    });

    test('Crescent tulle slows timer/patience 0.5x and swipe-down dismisses cleanly without counting as a throw', () {
      final audio = _SpyAskerUgurlamaAudioPlayer();
      final vm = AskerUgurlamaViewModel(
        level: AskerUgurlamaLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(515),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 2400 && !vm.isTulleCovered; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isTulleCovered, isTrue);
      expect(vm.topNotice?.text, 'Askerin ay yıldızlı tülü yüzüne çarptı!');
      expect(audio.tulleCalls, greaterThanOrEqualTo(1));
      expect(vm.currentTimeFlowFactor, 0.5);
      expect(vm.currentPatienceFlowFactor, 0.5);

      // Zaman ve sabır yarı hızda akar
      final timeBefore = vm.shiftTimeRemaining;
      final waiting = vm.targets.firstWhere((t) => t.status == AskerTargetStatus.waiting);
      waiting.patienceLeft = 10.0;
      vm.tick(0.05);
      expect(timeBefore - vm.shiftTimeRemaining, closeTo(0.025, 0.002));
      expect(
        waiting.patienceLeft,
        closeTo(10.0 - 0.025 * SharedThrowMechanics.globalTempoEase, 0.002),
      );

      // Aşağı kaydırma tülü kaldırır ve atış sayılmaz!
      final throwsBefore = vm.throwsCount;
      final trayBefore = vm.traySimits;
      vm.onPointerDown(const Offset(195, 240));
      vm.onPointerMove(const Offset(195, 320));
      vm.onPointerUp();
      expect(vm.isTulleCovered, isFalse);
      expect(vm.tulleSwipedDismissCount, 1);
      expect(vm.throwsCount, throwsBefore);
      expect(vm.traySimits, trayBefore);
      expect(vm.isCharging, isFalse);
    });

    test('Convoy shake shows exact notice "Asker konvoyu ortalığı salladı!", wobbles aim/charge, then recovers cleanly', () {
      final audio = _SpyAskerUgurlamaAudioPlayer();
      final vm = AskerUgurlamaViewModel(
        level: AskerUgurlamaLevelCatalog.byNumber(6),
        audioPlayer: audio,
        random: Random(616),
        enableHaptics: false,
      );
      vm.startLevel();
      final livesBefore = vm.lives;

      for (var i = 0; i < 2600 && !vm.isConvoyShaking; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isConvoyShaking, isTrue);
      expect(vm.topNotice?.text, 'Asker konvoyu ortalığı salladı!');
      expect(audio.convoyHornCalls, greaterThanOrEqualTo(1));
      expect(vm.activeConvoy!.aimWobbleRadians.abs(), greaterThan(0.0));
      expect(vm.lives, livesBefore);

      // Süre bitince nişangâh kendiliğinden düzelir
      for (var i = 0; i < 120 && vm.activeConvoy != null; i++) {
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeConvoy, isNull);
      expect(vm.effectiveAimAngle, closeTo(vm.aimAngle, 0.25));
    });

    test('Henna tray Yenge is an obstacle (never target), deducts -1 life on hit, zero penalty on miss, crossing > speech & never cut off', () {
      final audio = _SpyAskerUgurlamaAudioPlayer();
      final vm = AskerUgurlamaViewModel(
        level: AskerUgurlamaLevelCatalog.byNumber(7),
        audioPlayer: audio,
        random: Random(717),
        enableHaptics: false,
      );
      vm.startLevel();

      // Yenge asla hedef listesinde değildir!
      expect(AskerTargetKind.values.map((e) => e.name), isNot(contains('yenge')));

      for (var i = 0; i < 2800 && !vm.isYengeCrossing; i++) {
        if (vm.isTulleCovered) {
          vm.onPointerDown(const Offset(195, 240));
          vm.onPointerMove(const Offset(195, 340));
          vm.onPointerUp();
        }
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.isYengeCrossing, isTrue);
      expect(vm.currentPatienceFlowFactor, 0.5);
      final yenge = vm.activeYenge!;
      expect(yenge.speech, 'Su gibi git gel yengem.');
      expect(yenge.estimatedCrossingSeconds, greaterThanOrEqualTo(5.0));
      expect(audio.yengePlayCalls, 1);

      // 1) Yengeyi ıskalayarak kenara atış -> can kaybı OLMAZ!
      yenge.position = const Offset(55.0, AskerUgurlamaLayout.yengeLaneY);
      final livesBeforeMiss = vm.lives;
      vm.onPointerDown(const Offset(335, 520));
      vm.tick(0.08);
      vm.onPointerUp();
      for (var i = 0; i < 50 && vm.simits.isNotEmpty; i++) {
        yenge.position = const Offset(55.0, AskerUgurlamaLayout.yengeLaneY);
        vm.tick(0.02);
      }
      expect(vm.lives, livesBeforeMiss);
      expect(vm.yengeHitCount, 0);

      // 2) Yengeye simit çarparsa -1 can; AMA "Su gibi git gel yengem." ASLA kesilmez!
      for (var i = 0; i < 30 && !vm.canThrowNow; i++) {
        yenge.position = const Offset(195.0, AskerUgurlamaLayout.yengeLaneY);
        vm.tick(0.02);
      }
      yenge.position = const Offset(195.0, AskerUgurlamaLayout.yengeLaneY);
      vm.onPointerDown(yenge.position);
      for (var i = 0; i < 160 && vm.isCharging; i++) {
        yenge.position = const Offset(195.0, AskerUgurlamaLayout.yengeLaneY);
        vm.onPointerMove(yenge.position);
        if ((vm.predictedLandingPoint - yenge.position).distance <= 12.0) {
          break;
        }
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 60 && vm.yengeHitCount == 0; i++) {
        yenge.position = const Offset(195.0, AskerUgurlamaLayout.yengeLaneY);
        vm.tick(0.02);
      }
      expect(vm.yengeHitCount, 1);
      expect(vm.lives, livesBeforeMiss - 1);
      expect(audio.yengeHitCalls, 1);
      expect(audio.isYengeSpeaking, isTrue);
      expect(audio.yengeInterruptedCount, 0);
    });

    test('Enişteden Harçlık bonus grants +1 life up to max 5 with exact texts, no score/served addition, zero penalty on miss', () {
      final audio = _SpyAskerUgurlamaAudioPlayer();
      final vm = AskerUgurlamaViewModel(
        level: AskerUgurlamaLevelCatalog.byNumber(5),
        audioPlayer: audio,
        random: Random(505),
        enableHaptics: false,
      );
      vm.startLevel();

      for (var i = 0; i < 2400 && vm.activeHarclik == null; i++) {
        if (vm.isTulleCovered) {
          vm.onPointerDown(const Offset(195, 240));
          vm.onPointerMove(const Offset(195, 340));
          vm.onPointerUp();
        }
        for (final t in vm.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vm.tick(0.05);
      }
      expect(vm.activeHarclik, isNotNull);
      expect(vm.topNotice?.text, 'Enişteden harçlığı kap!');

      final bonus = vm.activeHarclik!;
      final livesBefore = vm.lives;
      final scoreBefore = vm.score;
      final servedBefore = vm.servedCount;
      bonus.position = const Offset(195.0, AskerUgurlamaLayout.harclikY);

      vm.onPointerDown(bonus.position);
      for (var i = 0; i < 180 && vm.isCharging; i++) {
        bonus.position = const Offset(195.0, AskerUgurlamaLayout.harclikY);
        vm.onPointerMove(bonus.position);
        if ((vm.predictedLandingPoint - bonus.position).distance <= 12.0) {
          break;
        }
        vm.tick(0.01);
      }
      vm.onPointerUp();
      for (var i = 0; i < 60 && !bonus.caught; i++) {
        bonus.position = const Offset(195.0, AskerUgurlamaLayout.harclikY);
        vm.tick(0.02);
      }
      expect(bonus.caught, isTrue);
      expect(vm.harclikCaughtCount, 1);
      expect(vm.lives, min(SharedThrowMechanics.maxLivesWithBonus, livesBefore + 1));
      expect(vm.score, scoreBefore);
      expect(vm.servedCount, servedBefore);
      expect(vm.topNotice?.text, 'Harçlığı kaptın!');
      expect(audio.harclikCalls, 1);

      // Kaçırılırsa ceza olmadan kaybolur
      final vmMiss = AskerUgurlamaViewModel(
        level: AskerUgurlamaLevelCatalog.byNumber(5),
        audioPlayer: _SpyAskerUgurlamaAudioPlayer(),
        random: Random(525),
        enableHaptics: false,
      );
      vmMiss.startLevel();
      for (var i = 0; i < 2400 && vmMiss.activeHarclik == null; i++) {
        if (vmMiss.isTulleCovered) {
          vmMiss.onPointerDown(const Offset(195, 240));
          vmMiss.onPointerMove(const Offset(195, 340));
          vmMiss.onPointerUp();
        }
        for (final t in vmMiss.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vmMiss.tick(0.05);
      }
      expect(vmMiss.activeHarclik, isNotNull);
      final livesBeforeMiss = vmMiss.lives;
      for (var i = 0; i < 400 && vmMiss.activeHarclik != null; i++) {
        for (final t in vmMiss.targets) {
          t.patienceLeft = t.patienceMax;
        }
        vmMiss.tick(0.05);
      }
      expect(vmMiss.activeHarclik, isNull);
      expect(vmMiss.lives, livesBeforeMiss);
    });

    test('Voice lines (249 MP3s, strict gender separation, non-repeating variants, mute safety) & CRITICAL Yenge never-interrupted audio rule', () async {
      // 1) 83 replik × 3 varyant = 249 MP3 dosyası, kesin kadın/erkek eşleşmesi ve disk doğrulaması
      expect(AskerUgurlamaVoiceLines.all.length, 83);
      expect(AskerUgurlamaVoiceLines.allAssetPaths.length, 249);
      final asciiPattern = RegExp(r'^audio/asker_ugurlama/asker_[a-z0-9_]+\.mp3$');
      for (final line in AskerUgurlamaVoiceLines.all) {
        expect(line.variants, ['a', 'b', 'c']);
        for (final p in line.assetPaths) {
          expect(asciiPattern.hasMatch(p), isTrue, reason: 'Invalid path: $p');
          final file = File('assets/$p');
          expect(file.existsSync(), isTrue, reason: 'Missing voice MP3: assets/$p');
          expect(file.lengthSync(), greaterThan(512), reason: 'Empty voice MP3: assets/$p');
        }
        if (line.role == AskerVoiceRole.anne ||
            line.role == AskerVoiceRole.akrabaKadin ||
            line.role == AskerVoiceRole.yenge) {
          expect(line.gender, AskerVoiceGender.female);
        } else {
          expect(line.gender, AskerVoiceGender.male);
        }
      }

      // 2) Gerçek AskerUgurlamaAudioService (4 ayrı kanal): art arda aynı varyant seçilmez
      final sfxCh = _SpyMahalleAudioChannel();
      final voiceCh = _SpyMahalleAudioChannel();
      final yengeCh = _SpyMahalleAudioChannel();
      final ambCh = _SpyMahalleAudioChannel();
      final svc = AskerUgurlamaAudioService(
        enabled: true,
        sfxChannel: sfxCh,
        voiceChannel: voiceCh,
        yengeVoiceChannel: yengeCh,
        ambienceChannel: ambCh,
        random: Random(42),
        assetExistsChecker: (_) async => true,
        yengeFallbackDuration: const Duration(seconds: 10),
      );
      final sampleLine = AskerUgurlamaVoiceLines.all.first;
      String? prev;
      final seenVariants = <String>{};
      for (var i = 0; i < 12; i++) {
        final picked = svc.pickVariantAssetPath(sampleLine);
        if (prev != null) {
          expect(picked, isNot(prev));
        }
        prev = picked;
        seenVariants.add(picked);
      }
      expect(seenVariants.length, greaterThanOrEqualTo(2));

      // 3) KRİTİK KURAL: Kına tepsisi taşıyan yengenin sesi ayrı en öncelikli kanalda çalınır ve ASLA bölünmez!
      final yengePath = svc.playYengeVoiceLine(AskerUgurlamaVoiceLines.yengeObstacleLine);
      expect(yengePath, isNotNull);
      expect(svc.isYengeSpeaking, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(yengeCh.playedAssets.length, 1);
      final yengeStopsBeforeEvents = yengeCh.stopCalls;

      // Atış, isabet, ıska ve hatta yengeye çarpma SFX'i ayrı SFX kanalında çalar;
      // _yengeVoiceChannel'ı ASLA durdurmaz veya kısmaz!
      svc.playThrow();
      svc.playHit();
      svc.playMiss();
      svc.playYengeHit();
      await Future<void>.delayed(Duration.zero);
      expect(svc.isYengeSpeaking, isTrue);
      expect(yengeCh.stopCalls, yengeStopsBeforeEvents);
      expect(yengeCh.lastVolume, 1.0);
      expect(sfxCh.playedAssets.length, greaterThanOrEqualTo(4));

      // Normal karakter replikleri yenge konuşurken yengeyi kesmez, kuyruğa alınır!
      final askerLine = AskerUgurlamaVoiceLines.forRoleAndMood(
        AskerVoiceRole.asker,
        AskerVoiceMood.thanks,
      ).first;
      final anneLine = AskerUgurlamaVoiceLines.forRoleAndMood(
        AskerVoiceRole.anne,
        AskerVoiceMood.miss,
      ).first;
      expect(svc.playVoiceLine(askerLine), isNull);
      expect(svc.queuedVoiceLine, askerLine);
      expect(voiceCh.playedAssets, isEmpty);
      expect(svc.isYengeSpeaking, isTrue);
      expect(yengeCh.stopCalls, yengeStopsBeforeEvents);

      expect(svc.playVoiceLine(anneLine), isNull);
      expect(svc.queuedVoiceLine, anneLine);
      expect(voiceCh.playedAssets, isEmpty);
      expect(svc.isYengeSpeaking, isTrue);
      expect(yengeCh.stopCalls, yengeStopsBeforeEvents);

      // Yenge konuşmasını bitirince kuyruktaki normal replik otomatik çalınır!
      yengeCh.emitComplete();
      await Future<void>.delayed(Duration.zero);
      expect(svc.isYengeSpeaking, isFalse);
      expect(svc.queuedVoiceLine, isNull);
      expect(voiceCh.playedAssets.length, 1);

      // Yalnızca duraklatma/çıkış (stopAmbience) veya sesin kapatılması (enabled=false) yengeyi keser!
      svc.playYengeVoiceLine(AskerUgurlamaVoiceLines.yengeObstacleLine);
      await Future<void>.delayed(Duration.zero);
      expect(svc.isYengeSpeaking, isTrue);
      final stopsBeforePause = yengeCh.stopCalls;
      svc.stopAmbience();
      expect(svc.isYengeSpeaking, isFalse);
      expect(yengeCh.stopCalls, greaterThan(stopsBeforePause));

      svc.playYengeVoiceLine(AskerUgurlamaVoiceLines.yengeObstacleLine);
      await Future<void>.delayed(Duration.zero);
      expect(svc.isYengeSpeaking, isTrue);
      final stopsBeforeMute = yengeCh.stopCalls;
      svc.enabled = false;
      expect(svc.isYengeSpeaking, isFalse);
      expect(yengeCh.stopCalls, greaterThan(stopsBeforeMute));

      // Ses kapalıyken hiçbir replik çalınmaz!
      expect(svc.playVoiceLine(askerLine), isNull);
      expect(svc.playYengeVoiceLine(AskerUgurlamaVoiceLines.yengeObstacleLine), isNull);

      await svc.dispose();
    });

    test('Asker Uğurlaması persistence, 1-star sequential unlock, 300-star total, legacy Final unlock & dusk/night Painter render', () async {
      // Eski oyuncuların Final kilidi korunur!
      SharedPreferences.setMockInitialValues({
        'celebrated_unlock_final': true,
        'level_1_stars': 3,
      });
      final legacyRepo = ProgressRepository();
      expect(await legacyRepo.isFinalChapterUnlocked(), isTrue);

      // 10 ana bölüm × 30 ★ = 300 ★ ve ardışık 1★ seviye kilidi
      SharedPreferences.setMockInitialValues({});
      final repo = ProgressRepository();
      expect(await repo.getAskerUgurlamaHighestUnlockedLevel(), 1);
      await repo.saveAskerUgurlamaLevelResult(levelNumber: 1, stars: 0, score: 200);
      expect(await repo.getAskerUgurlamaHighestUnlockedLevel(), 1);
      await repo.saveAskerUgurlamaLevelResult(levelNumber: 1, stars: 1, score: 500);
      expect(await repo.getAskerUgurlamaHighestUnlockedLevel(), 2);

      for (var n = 1; n <= 10; n++) {
        await repo.saveLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveVapurLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePazarLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.saveHamamLevelResult(levelNumber: n, stars: 3, score: 1500);
        await repo.savePiknikLevelResult(levelNumber: n, stars: 3, score: 2500);
        await repo.saveDugunLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveBayramLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveAltinGunuLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveMahalleMaciLevelResult(levelNumber: n, stars: 3, score: 2800);
        await repo.saveAskerUgurlamaLevelResult(levelNumber: n, stars: 3, score: 2900);
      }
      expect(await repo.getAskerUgurlamaTotalStars(), 30);
      expect(await repo.getAskerUgurlamaHighestUnlockedLevel(), 10);
      expect(await repo.isAskerUgurlamaCompleted(), isTrue);
      expect(await repo.getAllChaptersTotalStars(), 300);
      expect(ProgressRepository.maxMainChaptersTotalStars, 300);

      final celebrations = await repo.consumeNewlyUnlockedChapters();
      expect(celebrations.map((c) => c.id), contains('asker_ugurlama'));
      expect(celebrations.map((c) => c.id), contains('final'));

      // Painter hem akşamüstü (Sv 1) hem yıldızlı gece otogarı (Sv 10) çizer!
      for (final levelNum in const [1, 10]) {
        final paintVm = AskerUgurlamaViewModel(
          level: AskerUgurlamaLevelCatalog.byNumber(levelNum),
          random: Random(100 + levelNum),
          enableHaptics: false,
        );
        paintVm.startLevel();
        final recorder = ui.PictureRecorder();
        final canvas = Canvas(recorder);
        AskerUgurlamaPainter(vm: paintVm).paint(
          canvas,
          const Size(
            SharedThrowMechanics.worldWidth,
            SharedThrowMechanics.worldHeight,
          ),
        );
        final pic = recorder.endRecording();
        pic.dispose();
      }
    });
  });
}

class _SpyAskerUgurlamaAudioPlayer implements AskerUgurlamaAudioPlayer {
  _SpyAskerUgurlamaAudioPlayer();

  @override
  bool enabled = true;

  bool _yengeSpeaking = false;
  @override
  bool get isYengeSpeaking => _yengeSpeaking;

  int throwCalls = 0;
  int hitCalls = 0;
  int missCalls = 0;
  int flareCalls = 0;
  int tulleCalls = 0;
  int convoyHornCalls = 0;
  int yengeHitCalls = 0;
  int yengePlayCalls = 0;
  int yengeInterruptedCount = 0;
  int harclikCalls = 0;
  final List<AskerVoiceLine> playedLines = [];
  final List<AskerVoiceLine> queuedWhileYengeSpeaking = [];
  final Map<String, int> _lastVar = {};

  @override
  String? playVoiceLine(AskerVoiceLine line) {
    if (!enabled) return null;
    if (line.role == AskerVoiceRole.yenge) {
      return playYengeVoiceLine(line);
    }
    if (_yengeSpeaking) {
      queuedWhileYengeSpeaking.add(line);
      return null;
    }
    final paths = line.assetPaths;
    final key = '${line.role.slug}_${line.mood.slug}_${line.number}';
    final nextIdx = ((_lastVar[key] ?? -1) + 1) % paths.length;
    _lastVar[key] = nextIdx;
    playedLines.add(line);
    return paths[nextIdx];
  }

  @override
  String? playYengeVoiceLine(AskerVoiceLine line) {
    if (!enabled) return null;
    _yengeSpeaking = true;
    yengePlayCalls++;
    final paths = line.assetPaths;
    final key = '${line.role.slug}_${line.mood.slug}_${line.number}';
    final nextIdx = ((_lastVar[key] ?? -1) + 1) % paths.length;
    _lastVar[key] = nextIdx;
    playedLines.add(line);
    return paths[nextIdx];
  }

  @override
  void playThrow() => throwCalls++;

  @override
  void playHit() => hitCalls++;

  @override
  void playMiss() => missCalls++;

  @override
  void playFlareWhoosh() => flareCalls++;

  @override
  void playTulleWhoosh() => tulleCalls++;

  @override
  void playConvoyHorn() => convoyHornCalls++;

  @override
  void playYengeHit() => yengeHitCalls++;

  @override
  void playHarclikCatch() => harclikCalls++;

  @override
  void startAmbience() {}

  @override
  void stopAmbience() {
    if (_yengeSpeaking) {
      _yengeSpeaking = false;
      yengeInterruptedCount++;
    }
  }

  @override
  Future<void> dispose() async {
    _yengeSpeaking = false;
  }
}

class _SpyMahalleAudioChannel implements MahalleAudioChannel {
  final StreamController<void> _completeCtrl =
      StreamController<void>.broadcast();
  final List<String> playedAssets = [];
  int stopCalls = 0;
  double lastVolume = 1.0;

  void emitComplete() => _completeCtrl.add(null);

  @override
  Stream<void> get onComplete => _completeCtrl.stream;

  @override
  Future<void> setVolume(double volume) async {
    lastVolume = volume;
  }

  @override
  Future<void> setLooping(bool looping) async {}

  @override
  Future<void> playAsset(String assetPath) async {
    playedAssets.add(assetPath);
  }

  @override
  Future<Duration?> getDuration() async => const Duration(milliseconds: 2800);

  @override
  Future<void> stop() async {
    stopCalls++;
  }

  @override
  Future<void> dispose() async {
    await _completeCtrl.close();
  }
}

class _SpyMahalleMaciAudioPlayer implements MahalleMaciAudioPlayer {
  _SpyMahalleMaciAudioPlayer();

  @override
  bool enabled = true;

  bool _abiSpeaking = false;
  @override
  bool get isAbiSpeaking => _abiSpeaking;

  int throwCalls = 0;
  int hitCalls = 0;
  int missCalls = 0;
  int dustCalls = 0;
  int ballBonkCalls = 0;
  int abiHitCalls = 0;
  int abiPlayCalls = 0;
  int abiInterruptedCount = 0;
  int salcaliCalls = 0;
  int momCallCalls = 0;
  final List<MahalleMaciVoiceLine> playedLines = [];
  final List<MahalleMaciVoiceLine> queuedWhileAbiSpeaking = [];
  final Map<String, int> _lastVar = {};

  @override
  String? playVoiceLine(MahalleMaciVoiceLine line) {
    if (!enabled) return null;
    if (line.role == MahalleMaciVoiceRole.abi) {
      return playAbiVoiceLine(line);
    }
    if (_abiSpeaking) {
      queuedWhileAbiSpeaking.add(line);
      return null;
    }
    final paths = line.assetPaths;
    final key = '${line.role.slug}_${line.mood.slug}_${line.number}';
    final nextIdx = ((_lastVar[key] ?? -1) + 1) % paths.length;
    _lastVar[key] = nextIdx;
    playedLines.add(line);
    return paths[nextIdx];
  }

  @override
  String? playAbiVoiceLine(MahalleMaciVoiceLine line) {
    if (!enabled) return null;
    _abiSpeaking = true;
    abiPlayCalls++;
    final paths = line.assetPaths;
    final key = '${line.role.slug}_${line.mood.slug}_${line.number}';
    final nextIdx = ((_lastVar[key] ?? -1) + 1) % paths.length;
    _lastVar[key] = nextIdx;
    playedLines.add(line);
    return paths[nextIdx];
  }

  @override
  void playThrow() => throwCalls++;

  @override
  void playHit() => hitCalls++;

  @override
  void playMiss() => missCalls++;

  @override
  void playDustWhoosh() => dustCalls++;

  @override
  void playBallBonk() => ballBonkCalls++;

  @override
  void playAbiHit() => abiHitCalls++;

  @override
  void playSalcaliEkmekCatch() => salcaliCalls++;

  @override
  void playMomCall() => momCallCalls++;

  @override
  void startAmbience() {}

  @override
  void stopAmbience() {
    if (_abiSpeaking) {
      _abiSpeaking = false;
      abiInterruptedCount++;
    }
  }

  @override
  Future<void> dispose() async {
    _abiSpeaking = false;
  }
}

class _SpyAltinGunuAudioPlayer implements AltinGunuAudioPlayer {
  _SpyAltinGunuAudioPlayer({this.enabled = true});

  @override
  bool enabled;
  int throwCalls = 0;
  int hitCalls = 0;
  int missCalls = 0;
  int slipperCalls = 0;
  int tulleCalls = 0;
  int steamCalls = 0;
  int teaSpillCalls = 0;
  int quarterGoldCalls = 0;
  int kidSnatchCalls = 0;
  final List<AltinGunuVoiceLine> playedLines = [];
  final List<String> playedVoiceAssets = [];
  final Map<String, int> _lastVar = {};

  @override
  String? playVoiceLine(AltinGunuVoiceLine line) {
    if (!enabled) return null;
    final paths = line.assetPaths;
    final key = '${line.role.slug}_${line.mood.slug}_${line.number}';
    final nextIdx = ((_lastVar[key] ?? -1) + 1) % paths.length;
    _lastVar[key] = nextIdx;
    final chosen = paths[nextIdx];
    playedLines.add(line);
    playedVoiceAssets.add(chosen);
    return chosen;
  }

  @override
  void playVoiceAsset(String assetPath) {
    if (!enabled) return;
    playedVoiceAssets.add(assetPath);
  }

  @override
  void playThrow() => throwCalls++;

  @override
  void playHit() => hitCalls++;

  @override
  void playMiss() => missCalls++;

  @override
  void playSlipperBonk() => slipperCalls++;

  @override
  void playTulleWhoosh() => tulleCalls++;

  @override
  void playSteamHiss() => steamCalls++;

  @override
  void playTeaSpill() => teaSpillCalls++;

  @override
  void playQuarterGoldChime() => quarterGoldCalls++;

  @override
  void playKidSnatch() => kidSnatchCalls++;

  @override
  void startAmbience() {}

  @override
  void stopAmbience() {}

  @override
  Future<void> dispose() async {}
}

class _SpyBayramAudioPlayer implements BayramAudioPlayer {
  _SpyBayramAudioPlayer({this.enabled = true});

  @override
  bool enabled;
  int throwCalls = 0;
  int hitCalls = 0;
  int missCalls = 0;
  int torpilCalls = 0;
  int sheepCalls = 0;
  int butcherCalls = 0;
  int baklavaCalls = 0;
  final List<BayramVoiceLine> playedLines = [];
  final List<String> playedVoiceAssets = [];
  final Map<String, int> _lastVar = {};

  @override
  String? playVoiceLine(BayramVoiceLine line) {
    if (!enabled) return null;
    final paths = line.assetPaths;
    final key = '${line.role.slug}_${line.mood.slug}_${line.number}';
    final nextIdx = ((_lastVar[key] ?? -1) + 1) % paths.length;
    _lastVar[key] = nextIdx;
    final chosen = paths[nextIdx];
    playedLines.add(line);
    playedVoiceAssets.add(chosen);
    return chosen;
  }

  @override
  void playVoiceAsset(String assetPath) {
    if (!enabled) return;
    playedVoiceAssets.add(assetPath);
  }

  @override
  void playThrow() => throwCalls++;

  @override
  void playHit() => hitCalls++;

  @override
  void playMiss() => missCalls++;

  @override
  void playTorpilPop() => torpilCalls++;

  @override
  void playSheepBump() => sheepCalls++;

  @override
  void playButcherHit() => butcherCalls++;

  @override
  void playBaklavaCatch() => baklavaCalls++;

  @override
  void startAmbience() {}

  @override
  void stopAmbience() {}

  @override
  Future<void> dispose() async {}
}

class _SpyDugunAudioPlayer implements DugunAudioPlayer {
  _SpyDugunAudioPlayer({this.enabled = true});

  @override
  bool enabled;
  int throwCalls = 0;
  int hitCalls = 0;
  int missCalls = 0;
  int sisterHitCalls = 0;
  int tipsyBumpCalls = 0;
  int moneySlapCalls = 0;
  int kidSnatchCalls = 0;
  int bouquetCalls = 0;
  final List<DugunVoiceLine> playedLines = [];
  final List<String> playedVoiceAssets = [];
  final Map<String, int> _lastVar = {};

  @override
  String? playVoiceLine(DugunVoiceLine line) {
    if (!enabled) return null;
    final paths = line.assetPaths;
    final key = '${line.role.slug}_${line.mood.slug}_${line.number}';
    final nextIdx = ((_lastVar[key] ?? -1) + 1) % paths.length;
    _lastVar[key] = nextIdx;
    final chosen = paths[nextIdx];
    playedLines.add(line);
    playedVoiceAssets.add(chosen);
    return chosen;
  }

  @override
  void playVoiceAsset(String assetPath) {
    if (!enabled) return;
    playedVoiceAssets.add(assetPath);
  }

  @override
  void playThrow() => throwCalls++;

  @override
  void playHit() => hitCalls++;

  @override
  void playMiss() => missCalls++;

  @override
  void playSisterHit() => sisterHitCalls++;

  @override
  void playTipsyBump() => tipsyBumpCalls++;

  @override
  void playMoneySlap() => moneySlapCalls++;

  @override
  void playKidSnatch() => kidSnatchCalls++;

  @override
  void playBouquetCatch() => bouquetCalls++;

  @override
  void startAmbience() {}

  @override
  void stopAmbience() {}

  @override
  Future<void> dispose() async {}
}

class _SpyPiknikAudioPlayer implements PiknikAudioPlayer {
  _SpyPiknikAudioPlayer({this.enabled = true});

  @override
  bool enabled;

  final List<PiknikVoiceLine> playedLines = [];
  final List<String> playedVoiceAssets = [];
  final Map<String, int> _lastVar = {};

  @override
  String? playVoiceLine(PiknikVoiceLine line) {
    if (!enabled) return null;
    final paths = line.assetPaths;
    final key = '${line.role.slug}_${line.mood.slug}_${line.number}';
    final nextIdx = ((_lastVar[key] ?? -1) + 1) % paths.length;
    _lastVar[key] = nextIdx;
    final chosen = paths[nextIdx];
    playedLines.add(line);
    playedVoiceAssets.add(chosen);
    return chosen;
  }

  @override
  void playVoiceAsset(String assetPath) {
    if (!enabled) return;
    playedVoiceAssets.add(assetPath);
  }

  @override
  void playThrow() {}

  @override
  void playHit() {}

  @override
  void playMiss() {}

  @override
  void playSmokeWhoosh() {}

  @override
  void playBallBonk() {}

  @override
  void playKiteSlap() {}

  @override
  void playWatermelonSplash() {}

  @override
  void startAmbience() {}

  @override
  void stopAmbience() {}

  @override
  Future<void> dispose() async {}
}
