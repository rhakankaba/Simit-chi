import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simit_chi/data/services/store_review_service.dart';
import 'package:simit_chi/ui/core/next_chapter_router.dart';
import 'package:simit_chi/ui/features/game/views/tutorial_hand_overlay.dart';

void main() {
  group('NextChapterRouter', () {
    test('chains all 10 chapters in official progression order', () {
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.kiraathane),
        SimitChapterId.vapur,
      );
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.vapur),
        SimitChapterId.pazar,
      );
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.pazar),
        SimitChapterId.hamam,
      );
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.hamam),
        SimitChapterId.piknik,
      );
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.piknik),
        SimitChapterId.dugun,
      );
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.dugun),
        SimitChapterId.bayram,
      );
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.bayram),
        SimitChapterId.altinGunu,
      );
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.altinGunu),
        SimitChapterId.mahalleMaci,
      );
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.mahalleMaci),
        SimitChapterId.askerUgurlama,
      );
      expect(
        NextChapterRouter.nextChapterAfter(SimitChapterId.askerUgurlama),
        isNull,
      );
    });
  });

  group('StoreReviewService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      StoreReviewService.enabledInTests = true;
    });

    tearDown(() {
      StoreReviewService.enabledInTests = false;
    });

    test('triggers on happy moment (Lv 3+) and respects 14-day cooldown', () async {
      final prefs = await SharedPreferences.getInstance();

      // Level 1-2 should never prompt yet
      final lv1 = await StoreReviewService.instance.maybeRequestReviewOnVictory(
        levelNumber: 1,
        earnedStars: 3,
        prefsOverride: prefs,
      );
      expect(lv1, isFalse);

      // Level 3 victory triggers review once
      final lv3 = await StoreReviewService.instance.maybeRequestReviewOnVictory(
        levelNumber: 3,
        earnedStars: 3,
        prefsOverride: prefs,
      );
      expect(lv3, isTrue);

      // Immediate Level 4 3-star victory is throttled by 14-day cooldown
      final lv4 = await StoreReviewService.instance.maybeRequestReviewOnVictory(
        levelNumber: 4,
        earnedStars: 3,
        prefsOverride: prefs,
      );
      expect(lv4, isFalse);
    });
  });

  testWidgets('TutorialHandOverlay shows swipe hint and dismisses on tap', (
    tester,
  ) async {
    var dismissed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TutorialHandOverlay(onDismiss: () => dismissed = true),
        ),
      ),
    );

    expect(find.text('Nasıl Oynanır?'), findsOneWidget);
    expect(find.text('İlk atışında otomatik kapanır'), findsOneWidget);

    await tester.tap(find.text('Anladım'));
    await tester.pump();
    expect(dismissed, isTrue);
  });
}
