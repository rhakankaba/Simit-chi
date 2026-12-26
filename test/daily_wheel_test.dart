import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simit_chi/data/repositories/daily_wheel_repository.dart';
import 'package:simit_chi/data/services/interstitial_ad_service.dart';
import 'package:simit_chi/data/services/rewarded_ad_service.dart';
import 'package:simit_chi/domain/mechanics/throw_mechanics.dart';
import 'package:simit_chi/domain/models/daily_wheel_models.dart';
import 'package:simit_chi/ui/core/daily_wheel_dialog.dart';

class _FakeRewardedAdController implements RewardedAdController {
  _FakeRewardedAdController({required this.shouldEarn});
  final bool shouldEarn;
  int showCalls = 0;

  @override
  bool get isSupported => true;

  @override
  Future<void> preload() async {}

  @override
  Future<bool> showRewardedExtraLifeAd() async {
    showCalls++;
    return shouldEarn;
  }

  @override
  void dispose() {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    ActiveWheelPerkManager.instance.resetForTest();
  });

  tearDown(() {
    ActiveWheelPerkManager.instance.resetForTest();
  });

  test('DailyWheelCatalog has 30 unique quests and 10 unique gifts', () {
    expect(DailyWheelCatalog.quests.length, 30);
    expect(DailyWheelCatalog.quests.map((q) => q.id).toSet().length, 30);
    for (final q in DailyWheelCatalog.quests) {
      expect(q.target, greaterThan(0));
      expect(q.title, isNotEmpty);
    }

    expect(DailyWheelCatalog.gifts.length, 10);
    expect(DailyWheelCatalog.gifts.map((g) => g.type).toSet().length, 10);
  });

  test('DailyWheelRepository full quest -> gift -> perk lifecycle', () async {
    final repo = DailyWheelRepository();
    final day = DateTime(2026, 12, 26, 10, 0);

    final initial = await repo.loadState(now: day);
    expect(initial.phase, DailyWheelPhase.notSpun);
    expect(SharedThrowMechanics.startingLives, 3);

    // Start quest #2: "Bugün 20 sıcak simit servis et" in Türk Hamamı
    final active = await repo.startDailyQuest(
      chapterSlug: 'hamam',
      chapterName: 'Türk Hamamı',
      questId: 2,
      now: day,
    );
    expect(active.phase, DailyWheelPhase.active);
    expect(active.progress, 0);

    // Playing a different chapter (vapur) does NOT advance a hamam quest
    final wrongChapterDone = await repo.recordGameplayResult(
      chapterSlug: 'vapur',
      servedSimits: 25,
      earnedStars: 3,
      bestCombo: 5,
      score: 1200,
      won: true,
      lostAnyLife: false,
      now: day,
    );
    expect(wrongChapterDone, isFalse);

    // Playing hamam advances progress and completes at 20
    final completed = await repo.recordGameplayResult(
      chapterSlug: 'hamam',
      servedSimits: 20,
      earnedStars: 3,
      bestCombo: 5,
      score: 1200,
      won: true,
      lostAnyLife: false,
      now: day,
    );
    expect(completed, isTrue);

    final awaiting = await repo.loadState(now: day);
    expect(awaiting.phase, DailyWheelPhase.completedAwaitingGift);
    // Completed quest #2 is removed from the 30-day wheel pool!
    expect(awaiting.completedQuestIds, contains(2));
    expect(awaiting.remainingQuests.length, 29);
    expect(awaiting.remainingQuests.any((q) => q.id == 2), isFalse);

    // Claiming Golden Shift activates 5 starting lives + magnet + calm shift
    final claimed = await repo.claimGiftReward(
      giftType: DailyWheelGiftType.goldenShift,
      now: day,
    );
    expect(claimed.phase, DailyWheelPhase.claimed);
    expect(claimed.streakDays, 1);
    expect(SharedThrowMechanics.startingLives, 5);
    expect(SharedThrowMechanics.globalHitRadiusMultiplier, greaterThan(1.4));
    expect(SharedThrowMechanics.globalTempoEase, lessThan(0.7));

    // Consuming 1 level clears the 1-level Golden Shift cleanly
    await repo.consumeOnePerkLevel();
    expect(SharedThrowMechanics.startingLives, 3);
  });

  testWidgets('DailyGiftWheelDialog requires rewarded ad completion to spin', (
    tester,
  ) async {
    final repo = DailyWheelRepository();
    await repo.startDailyQuest(
      chapterSlug: 'kiraathane',
      chapterName: 'Kıraathane',
      questId: 0,
    );
    await repo.recordGameplayResult(
      chapterSlug: 'kiraathane',
      servedSimits: 15,
      earnedStars: 3,
      bestCombo: 5,
      score: 1000,
      won: true,
      lostAnyLife: false,
    );

    // 1) Ad NOT earned -> must NOT claim reward
    final deniedAd = _FakeRewardedAdController(shouldEarn: false);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DailyGiftWheelDialog(repository: repo, adController: deniedAd),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('watch_ad_spin_gift_wheel_button')));
    await tester.pumpAndSettle();
    expect(deniedAd.showCalls, 1);
    expect((await repo.loadState()).phase, DailyWheelPhase.completedAwaitingGift);

    // 2) Ad earned -> spins wheel and claims reward!
    final earnedAd = _FakeRewardedAdController(shouldEarn: true);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DailyGiftWheelDialog(repository: repo, adController: earnedAd),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('watch_ad_spin_gift_wheel_button')));
    await tester.pumpAndSettle();
    expect(earnedAd.showCalls, 1);
    expect((await repo.loadState()).phase, DailyWheelPhase.claimed);
    expect(find.text('Harika, Devam Et!'), findsOneWidget);
  });

  test(
    'Completing 30/30 quests unlocks Legend Badge + 3-day VIP + 5x Golden Shift',
    () async {
      // Pre-seed 29 completed quests (0..28) so completing #29 finishes 30/30!
      SharedPreferences.setMockInitialValues({
        'dw_completed_quest_ids': [for (var i = 0; i < 29; i++) '$i'],
      });
      final repo = DailyWheelRepository();
      final now = DateTime.now();

      final before = await repo.loadState(now: now);
      expect(before.remainingQuests.length, 1);
      expect(before.remainingQuests.single.id, 29);
      expect(before.hasLegendBadge, isFalse);
      expect(before.isVipAdFreeAt(now), isFalse);

      // Start quest #29 (Sonsuz Mod 500 puan) and complete it!
      await repo.startDailyQuest(
        chapterSlug: 'kiraathane',
        chapterName: 'Kıraathane',
        questId: 29,
        now: now,
      );
      final done = await repo.recordGameplayResult(
        chapterSlug: 'kiraathane',
        servedSimits: 10,
        earnedStars: 0,
        bestCombo: 4,
        score: 600,
        won: false,
        lostAnyLife: true,
        isEndless: true,
        now: now,
      );
      expect(done, isTrue);

      final after = await repo.loadState(now: now);
      expect(after.hasLegendBadge, isTrue);
      expect(after.isVipAdFreeAt(now), isTrue);
      expect(after.vipRemainingHoursAt(now), greaterThanOrEqualTo(71));
      expect(after.grandRewardJustUnlocked, isTrue);
      expect(after.activePerk?.type, DailyWheelGiftType.goldenShift);
      expect(after.activePerk?.remainingLevels, 5);
      expect(SharedThrowMechanics.startingLives, 5);
      // Pool resets to all 30 quests for the next 30-day cycle!
      expect(after.completedQuestIds, isEmpty);
      expect(after.remainingQuests.length, 30);

      // InterstitialAdGate skips counting/showing while 3-day VIP is active!
      final gate = InterstitialAdGate.forTest(now: () => now);
      await gate.onLevelCompleted();
      expect(gate.winsSinceAd, 0);

      // Claiming the day-30 Gift Wheel adds +1 to Golden Shift instead of downgrading it!
      final claimed = await repo.claimGiftReward(
        giftType: DailyWheelGiftType.extraLife1,
        now: now,
      );
      expect(claimed.activePerk?.type, DailyWheelGiftType.goldenShift);
      expect(claimed.activePerk?.remainingLevels, 6);

      // Consuming banner clears the one-shot flag while keeping Legend Badge
      await repo.consumeGrandRewardBanner();
      final cleared = await repo.loadState(now: now);
      expect(cleared.grandRewardJustUnlocked, isFalse);
      expect(cleared.hasLegendBadge, isTrue);
    },
  );

  test(
    'Every single one of the 30 quests is completable and all 10 gifts have real gameplay effects',
    () async {
      final now = DateTime(2026, 12, 27, 12, 0);
      for (final q in DailyWheelCatalog.quests) {
        SharedPreferences.setMockInitialValues({});
        ActiveWheelPerkManager.instance.resetForTest();
        final repo = DailyWheelRepository();
        await repo.startDailyQuest(
          chapterSlug: 'kiraathane',
          chapterName: 'Kıraathane',
          questId: q.id,
          now: now,
        );
        final isEndless = q.kind == DailyWheelQuestKind.endlessScore;
        // Simulate up to 3 runs so multi-level quests (e.g. 3 levels, 2x 3x combo) finish cleanly
        var done = false;
        for (var run = 0; run < 3 && !done; run++) {
          done = await repo.recordGameplayResult(
            chapterSlug: 'kiraathane',
            servedSimits: 40,
            earnedStars: 3,
            bestCombo: 8,
            score: 3500,
            won: !isEndless,
            lostAnyLife: isEndless,
            isEndless: isEndless,
            now: now,
          );
        }
        expect(done, isTrue, reason: 'Quest #${q.id + 1} (${q.title}) failed');
      }

      // Every single one of the 10 gifts must grant a tangible gameplay modifier!
      for (final g in DailyWheelCatalog.gifts) {
        SharedPreferences.setMockInitialValues({});
        ActiveWheelPerkManager.instance.resetForTest();
        final repo = DailyWheelRepository();
        await repo.claimGiftReward(giftType: g.type, now: now);
        final mgr = ActiveWheelPerkManager.instance;
        final hasEffect =
            mgr.bonusStartingLives > 0 ||
            mgr.hitRadiusMultiplier > 1.0 ||
            mgr.tempoEaseMultiplier < 1.0 ||
            mgr.trayRefillSpeedMultiplier > 1.0;
        expect(
          hasEffect,
          isTrue,
          reason: 'Gift ${g.type} (${g.title}) had no active gameplay effect',
        );
      }
    },
  );
}
