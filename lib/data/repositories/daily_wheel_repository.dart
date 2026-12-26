import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/daily_wheel_models.dart';

/// Aktif günlük çark güçlendirmesini çalışma zamanında tüm 10 bölüme anlık
/// olarak yansıtan hafif merkezi yönetici.
class ActiveWheelPerkManager {
  ActiveWheelPerkManager._();

  static final ActiveWheelPerkManager instance = ActiveWheelPerkManager._();

  ActiveWheelPerk? _current;
  bool _shieldAvailableInRun = false;

  ActiveWheelPerk? get current => _current;

  void syncFromStorage(ActiveWheelPerk? perk) {
    _current = (perk != null && perk.isActive) ? perk : null;
  }

  double get hitRadiusMultiplier => _current?.hitRadiusMultiplier ?? 1.0;
  double get tempoEaseMultiplier => _current?.tempoEaseMultiplier ?? 1.0;
  double get trayRefillSpeedMultiplier =>
      _current?.trayRefillSpeedMultiplier ?? 1.0;
  int get bonusStartingLives => _current?.bonusStartingLives ?? 0;

  /// Bir bölüm başladığında çağrılır; engel kalkanını bu koşu için hazırlar.
  void onLevelStarted() {
    _shieldAvailableInRun = _current?.hasObstacleShield ?? false;
  }

  /// İlk `-1 Can` engelinde kalkan varsa tüketir ve `true` döner (can gitmez!).
  bool tryConsumeObstacleShield() {
    if (!_shieldAvailableInRun) return false;
    _shieldAvailableInRun = false;
    return true;
  }

  /// Testlerde temiz sıfırlama için.
  void resetForTest() {
    _current = null;
    _shieldAvailableInRun = false;
  }
}

/// 30 görevli Günlük Görev Çarkı + 10 dilimli Hediye Çarkı kalıcılık servisi.
class DailyWheelRepository {
  DailyWheelRepository({this._prefs});

  SharedPreferences? _prefs;

  static const _keyDate = 'dw_date_key';
  static const _keyPhase = 'dw_phase';
  static const _keyChapterSlug = 'dw_chapter_slug';
  static const _keyChapterName = 'dw_chapter_name';
  static const _keyQuestId = 'dw_quest_id';
  static const _keyProgress = 'dw_progress';
  static const _keyClaimedGift = 'dw_claimed_gift';
  static const _keyStreakDays = 'dw_streak_days';
  static const _keyLastClaimDate = 'dw_last_claim_date';
  static const _keyPerkType = 'dw_perk_type';
  static const _keyPerkRemaining = 'dw_perk_remaining';
  static const _keyCompletedQuestIds = 'dw_completed_quest_ids';

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  static String dateKeyFor(DateTime dt) {
    return '${dt.year.toString().padLeft(4, '0')}-'
        '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }

  Future<DailyWheelState> loadState({DateTime? now}) async {
    final prefs = await _ensurePrefs();
    final today = dateKeyFor(now ?? DateTime.now());
    final savedDate = prefs.getString(_keyDate);
    final streak = prefs.getInt(_keyStreakDays) ?? 0;
    final completedIds = _readCompletedQuestIds(prefs);
    final perk = _readPerk(prefs);
    ActiveWheelPerkManager.instance.syncFromStorage(perk);

    if (savedDate != today) {
      return DailyWheelState(
        dateKey: today,
        phase: DailyWheelPhase.notSpun,
        chapterSlug: 'kiraathane',
        chapterName: 'Kıraathane',
        questId: 0,
        progress: 0,
        streakDays: streak,
        completedQuestIds: completedIds,
        claimedGift: null,
        activePerk: perk,
      );
    }

    final phaseIdx = (prefs.getInt(_keyPhase) ?? 0).clamp(
      0,
      DailyWheelPhase.values.length - 1,
    );
    final giftIdx = prefs.getInt(_keyClaimedGift);
    final claimedGift =
        (giftIdx != null &&
            giftIdx >= 0 &&
            giftIdx < DailyWheelGiftType.values.length)
        ? DailyWheelGiftType.values[giftIdx]
        : null;

    return DailyWheelState(
      dateKey: today,
      phase: DailyWheelPhase.values[phaseIdx],
      chapterSlug: prefs.getString(_keyChapterSlug) ?? 'kiraathane',
      chapterName: prefs.getString(_keyChapterName) ?? 'Kıraathane',
      questId: prefs.getInt(_keyQuestId) ?? 0,
      progress: prefs.getInt(_keyProgress) ?? 0,
      streakDays: streak,
      completedQuestIds: completedIds,
      claimedGift: claimedGift,
      activePerk: perk,
    );
  }

  /// 1. Çark döndükten sonra kullanıcı "Tamam" dediğinde o günün görevini başlatır.
  Future<DailyWheelState> startDailyQuest({
    required String chapterSlug,
    required String chapterName,
    required int questId,
    DateTime? now,
  }) async {
    final prefs = await _ensurePrefs();
    final today = dateKeyFor(now ?? DateTime.now());
    await prefs.setString(_keyDate, today);
    await prefs.setInt(_keyPhase, DailyWheelPhase.active.index);
    await prefs.setString(_keyChapterSlug, chapterSlug);
    await prefs.setString(_keyChapterName, chapterName);
    await prefs.setInt(_keyQuestId, questId);
    await prefs.setInt(_keyProgress, 0);
    await prefs.remove(_keyClaimedGift);
    return loadState(now: now);
  }

  /// Arka planda her bölüm zaferinde (veya sonsuz mod bitişinde) ilerlemeyi günceller.
  /// Görev bu çağrıda `%100` tamamlandıysa `true` döner!
  Future<bool> recordGameplayResult({
    required String chapterSlug,
    required int servedSimits,
    required int earnedStars,
    required int bestCombo,
    required int score,
    required bool won,
    required bool lostAnyLife,
    bool isEndless = false,
    DateTime? now,
  }) async {
    final state = await loadState(now: now);
    if (state.phase != DailyWheelPhase.active) return false;

    // Sonsuz mod görevi her zaman Kıraathane sonsuz modda sayılır; diğerleri
    // seçilen mekânla eşleştiğinde (veya herhangi bir mekânda, eğer sonsuz mod değilse) ilerler.
    final quest = state.quest;
    if (quest.kind == DailyWheelQuestKind.endlessScore) {
      if (!isEndless) return false;
    } else if (state.chapterSlug.isNotEmpty &&
        state.chapterSlug != 'any' &&
        state.chapterSlug != chapterSlug) {
      return false;
    }

    var nextProgress = state.progress;
    switch (quest.kind) {
      case DailyWheelQuestKind.serveSimits:
        nextProgress += max(0, servedSimits);
      case DailyWheelQuestKind.completeLevels:
        if (won) nextProgress += 1;
      case DailyWheelQuestKind.winWithMinTwoStars:
        if (won && earnedStars >= 2) nextProgress += 1;
      case DailyWheelQuestKind.winWithThreeStars:
        if (won && earnedStars >= 3) nextProgress += 1;
      case DailyWheelQuestKind.winNoLifeLoss:
        if (won && !lostAnyLife) nextProgress += 1;
      case DailyWheelQuestKind.collectStars:
        if (won) nextProgress += max(0, earnedStars);
      case DailyWheelQuestKind.reachCombo:
        nextProgress = max(nextProgress, bestCombo);
      case DailyWheelQuestKind.reachComboInLevels:
        if (bestCombo >= quest.comboThreshold) nextProgress += 1;
      case DailyWheelQuestKind.singleLevelScore:
        nextProgress = max(nextProgress, score);
      case DailyWheelQuestKind.totalScore:
        nextProgress += max(0, score);
      case DailyWheelQuestKind.endlessScore:
        if (isEndless) nextProgress = max(nextProgress, score);
    }

    final prefs = await _ensurePrefs();
    final clamped = min(nextProgress, quest.target);
    await prefs.setInt(_keyProgress, clamped);
    if (clamped >= quest.target) {
      await prefs.setInt(_keyPhase, DailyWheelPhase.completedAwaitingGift.index);
      // Tamamlanan görevi 30 günlük çark havuzundan çıkar (30/30 olunca yeni ay başlar!).
      final updatedCompleted = {...state.completedQuestIds, quest.id};
      if (updatedCompleted.length >= DailyWheelCatalog.quests.length) {
        await prefs.remove(_keyCompletedQuestIds);
      } else {
        await prefs.setStringList(
          _keyCompletedQuestIds,
          updatedCompleted.map((e) => e.toString()).toList(),
        );
      }
      return true;
    }
    return false;
  }

  /// 2. Çark (Hediye Çarkı) ödüllü reklam sonrası döndüğünde ödülü kaydeder ve aktifleştirir.
  Future<DailyWheelState> claimGiftReward({
    required DailyWheelGiftType giftType,
    DateTime? now,
  }) async {
    final prefs = await _ensurePrefs();
    final currentNow = now ?? DateTime.now();
    final today = dateKeyFor(currentNow);
    final yesterday = dateKeyFor(currentNow.subtract(const Duration(days: 1)));

    final lastClaim = prefs.getString(_keyLastClaimDate);
    var streak = prefs.getInt(_keyStreakDays) ?? 0;
    if (lastClaim == yesterday) {
      streak += 1;
    } else if (lastClaim != today) {
      streak = 1;
    }

    await prefs.setInt(_keyPhase, DailyWheelPhase.claimed.index);
    await prefs.setInt(_keyClaimedGift, giftType.index);
    await prefs.setInt(_keyStreakDays, streak);
    await prefs.setString(_keyLastClaimDate, today);

    // Sürpriz Kostüm şimdilik tüm kozmetikler açıksa Süper 5 Can olarak aktif edilir.
    final effectiveType = giftType == DailyWheelGiftType.mysteryCosmetic
        ? DailyWheelGiftType.superLives5
        : giftType;
    final def = DailyWheelCatalog.giftByType(effectiveType);
    await prefs.setInt(_keyPerkType, effectiveType.index);
    await prefs.setInt(_keyPerkRemaining, def.durationLevels);

    ActiveWheelPerkManager.instance.syncFromStorage(
      ActiveWheelPerk(type: effectiveType, remainingLevels: def.durationLevels),
    );
    return loadState(now: now);
  }

  /// Bir bölüm tamamlandığında aktif güçlendirmenin kalan bölüm hakkını 1 azaltır.
  Future<void> consumeOnePerkLevel() async {
    final prefs = await _ensurePrefs();
    final perk = _readPerk(prefs);
    if (perk == null || !perk.isActive) return;
    final nextRem = perk.remainingLevels - 1;
    if (nextRem <= 0) {
      await prefs.remove(_keyPerkType);
      await prefs.remove(_keyPerkRemaining);
      ActiveWheelPerkManager.instance.syncFromStorage(null);
    } else {
      await prefs.setInt(_keyPerkRemaining, nextRem);
      ActiveWheelPerkManager.instance.syncFromStorage(
        ActiveWheelPerk(type: perk.type, remainingLevels: nextRem),
      );
    }
  }

  Set<int> _readCompletedQuestIds(SharedPreferences prefs) {
    final raw = prefs.getStringList(_keyCompletedQuestIds);
    if (raw == null || raw.isEmpty) return const <int>{};
    return raw.map(int.tryParse).whereType<int>().toSet();
  }

  ActiveWheelPerk? _readPerk(SharedPreferences prefs) {
    final typeIdx = prefs.getInt(_keyPerkType);
    final rem = prefs.getInt(_keyPerkRemaining) ?? 0;
    if (typeIdx == null ||
        rem <= 0 ||
        typeIdx < 0 ||
        typeIdx >= DailyWheelGiftType.values.length) {
      return null;
    }
    return ActiveWheelPerk(
      type: DailyWheelGiftType.values[typeIdx],
      remainingLevels: rem,
    );
  }
}
