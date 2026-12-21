import 'package:flutter/foundation.dart';
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_config.dart';
import '../services/menu_music_service.dart';
import '../../domain/models/cosmetics.dart';
import '../../domain/models/daily_quest.dart';
import '../../domain/models/level_progress.dart';
import '../../domain/models/vapur_models.dart';
import '../../domain/models/vapur_rewards.dart';
import '../level_catalog.dart';

/// Bölüm yıldızları, sonsuz mod rekoru, kozmetikler, günlük görev ve ayarları saklar.
class ProgressRepository {
  ProgressRepository({this._prefs});

  SharedPreferences? _prefs;

  static const _keyUnlockedLevel = 'unlocked_level';
  static const _keyAimAssist = 'aim_assist';
  static const _keySoundEnabled = 'sound_enabled';
  static const _keyMenuMusicEnabled = 'menu_music_enabled';
  static const _keyTutorialSeen = 'tutorial_seen';
  static const _keyIntroSeen = 'intro_seen';
  static const _keyPlayerUsername = 'player_username';
  static const _keyEndlessBest = 'endless_best_score';
  static const _keyOutfitId = 'equipped_outfit_id';
  static const _keyTrayId = 'equipped_tray_id';
  static const _keyDecorId = 'equipped_decor_id';
  static const _keyQuestDate = 'daily_quest_date';
  static const _keyQuestProgress = 'daily_quest_progress';

  // Kadıköy-Beşiktaş (2. Ana Bölüm) — eşikler tek merkez olan ChapterUnlockThresholds'tan gelir.
  static const int vapurUnlockRequiredStars = ChapterUnlockThresholds.vapur;
  static const _keyVapurUnlockedLevel = 'vapur_unlocked_level';
  static const _keyVapurCoupleTutorialSeen = 'vapur_couple_tutorial_seen';
  static const _keyVapurRodTutorialSeen = 'vapur_rod_tutorial_seen';

  // Semt Pazarı (3. Ana Bölüm) — 35 toplam yıldızla açılır!
  static const int pazarUnlockRequiredStars = ChapterUnlockThresholds.pazar;
  static const _keyPazarUnlockedLevel = 'pazar_unlocked_level';

  // Türk Hamamı (4. Ana Bölüm) — 60 toplam yıldızla açılır!
  static const int hamamUnlockRequiredStars = ChapterUnlockThresholds.hamam;
  static const _keyHamamUnlockedLevel = 'hamam_unlocked_level';

  // Göl Kenarı Pikniği (5. Ana Bölüm) — 80 toplam yıldızla açılır!
  static const int piknikUnlockRequiredStars = ChapterUnlockThresholds.piknik;
  static const _keyPiknikUnlockedLevel = 'piknik_unlocked_level';

  // Köy Düğünü (6. Ana Bölüm) — 105 toplam yıldızla açılır!
  static const int dugunUnlockRequiredStars = ChapterUnlockThresholds.dugun;
  static const _keyDugunUnlockedLevel = 'dugun_unlocked_level';

  // Bayram Sabahı (7. Ana Bölüm) — 130 toplam yıldızla açılır!
  static const int bayramUnlockRequiredStars = ChapterUnlockThresholds.bayram;
  static const _keyBayramUnlockedLevel = 'bayram_unlocked_level';

  // Altın Günü (8. Ana Bölüm) — 160 toplam yıldızla açılır (Bayram + 30)!
  static const int altinGunuUnlockRequiredStars =
      ChapterUnlockThresholds.altinGunu;
  static const _keyAltinGunuUnlockedLevel = 'altin_gunu_unlocked_level';

  // Mahalle Maçı (9. Ana Bölüm) — 190 toplam yıldızla açılır (Altın Günü + 30)!
  static const int mahalleMaciUnlockRequiredStars =
      ChapterUnlockThresholds.mahalleMaci;
  static const _keyMahalleMaciUnlockedLevel = 'mahalle_maci_unlocked_level';

  // Asker Uğurlaması (10. ve Son Ana Bölüm) — 220 toplam yıldızla açılır (Mahalle Maçı + 30)!
  static const int askerUgurlamaUnlockRequiredStars =
      ChapterUnlockThresholds.askerUgurlama;
  static const _keyAskerUgurlamaUnlockedLevel = 'asker_ugurlama_unlocked_level';

  // Final (Özel Son Bölüm) — 250 toplam yıldızla açılır (Asker Uğurlaması + 30;
  // daha önce açmış/tamamlamış eski oyuncuların kilidi korunur)!
  static const int finalUnlockRequiredStars =
      ChapterUnlockThresholds.finalChapter;
  static const int maxMainChaptersTotalStars =
      ChapterUnlockThresholds.maxTotalStars;

  // Final tamamlanma & tüm oyun boyunca dağıtılan toplam simit sayacı
  static const _keyAnitkabirCompleted = 'bonus_anitkabir_completed';
  static const _keyTotalSimitsServed = 'total_simits_served';

  // Yeni açılan bölümler için tek seferlik kutlama bildirimi bayrakları
  static const _keyCelebratedVapur = 'celebrated_unlock_vapur';
  static const _keyCelebratedPazar = 'celebrated_unlock_pazar';
  static const _keyCelebratedHamam = 'celebrated_unlock_hamam';
  static const _keyCelebratedPiknik = 'celebrated_unlock_piknik';
  static const _keyCelebratedDugun = 'celebrated_unlock_dugun';
  static const _keyCelebratedBayram = 'celebrated_unlock_bayram';
  static const _keyCelebratedAltinGunu = 'celebrated_unlock_altin_gunu';
  static const _keyCelebratedMahalleMaci = 'celebrated_unlock_mahalle_maci';
  static const _keyCelebratedAskerUgurlama = 'celebrated_unlock_asker_ugurlama';
  static const _keyCelebratedFinal = 'celebrated_unlock_final';

  Future<SharedPreferences> _ensurePrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  /// Bir sonraki bölümün açılması için bir önceki bölümde gereken minimum yıldız ve seviye.
  static const int requiredStarsPerChapter =
      ChapterUnlockThresholds.starsPerChapterToUnlockNext;
  static const int requiredLevelsPerChapter =
      ChapterUnlockThresholds.levelsPerChapter;

  /// Belirtilen bölümdeki `1..totalLevels` tüm seviyelerden en az 1★ alınan
  /// seviye sayısını ve o bölümün toplam yıldızını hesaplar.
  ({int completedLevels, int totalStars}) _chapterCompletionStats(
    SharedPreferences prefs, {
    required String Function(int levelNumber) starsKey,
    int totalLevels = ChapterUnlockThresholds.levelsPerChapter,
  }) {
    var completed = 0;
    var stars = 0;
    for (var n = 1; n <= totalLevels; n++) {
      final earned = prefs.getInt(starsKey(n)) ?? 0;
      if (earned >= 1) completed++;
      stars += earned;
    }
    return (completedLevels: completed, totalStars: stars);
  }

  /// Bir önceki bölümde 10/10 seviye en az 1★ ile tamamlandı VE >= 15★ toplandı mı?
  /// Daha önce açılmış bölümler (`celebratedKey`) eski oyuncular için korunur.
  bool _isChapterUnlockedByPrevious(
    SharedPreferences prefs, {
    required String Function(int levelNumber) prevStarsKey,
    required String celebratedKey,
  }) {
    if (prefs.getBool(celebratedKey) ?? false) return true;
    final stats = _chapterCompletionStats(prefs, starsKey: prevStarsKey);
    return stats.completedLevels >= requiredLevelsPerChapter &&
        stats.totalStars >= requiredStarsPerChapter;
  }

  /// Ardışık bölüm kilidi: 1. bölüm açıktır; sonraki her bölüm yalnızca
  /// bir önceki bölümde en az 1 yıldız kazanıldığında açılır.
  int _computeSequentialHighestUnlocked(
    SharedPreferences prefs, {
    required String Function(int levelNumber) starsKey,
    required int totalLevels,
  }) {
    var highest = 1;
    for (var n = 1; n < totalLevels; n++) {
      final earned = prefs.getInt(starsKey(n)) ?? 0;
      if (earned >= 1) {
        highest = n + 1;
      } else {
        break;
      }
    }
    return highest;
  }

  Future<int> getHighestUnlockedLevel() async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'level_${n}_stars',
      totalLevels: LevelCatalog.levels.length,
    );
  }

  Future<bool> getAimAssist() async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(_keyAimAssist) ?? true;
  }

  Future<void> setAimAssist(bool enabled) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_keyAimAssist, enabled);
  }

  Future<bool> getSoundEnabled() async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(_keySoundEnabled) ?? true;
  }

  Future<void> setSoundEnabled(bool enabled) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_keySoundEnabled, enabled);
  }

  Future<bool> getMenuMusicEnabled() async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(_keyMenuMusicEnabled) ?? true;
  }

  Future<void> setMenuMusicEnabled(bool enabled) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_keyMenuMusicEnabled, enabled);
    unawaited(MenuMusicService.instance.setEnabled(enabled));
  }

  Future<bool> getTutorialSeen() async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(_keyTutorialSeen) ?? false;
  }

  Future<void> setTutorialSeen(bool seen) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_keyTutorialSeen, seen);
  }

  Future<bool> getIntroSeen() async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(_keyIntroSeen) ?? false;
  }

  Future<void> setIntroSeen(bool seen) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_keyIntroSeen, seen);
  }

  Future<String> getPlayerUsername() async {
    final prefs = await _ensurePrefs();
    return (prefs.getString(_keyPlayerUsername) ?? '').trim();
  }

  /// Kullanıcı adını yalnızca ilk kez oluşturulduğunda kaydeder; sonradan değiştirilemez.
  Future<void> setPlayerUsername(String username) async {
    final prefs = await _ensurePrefs();
    final existing = (prefs.getString(_keyPlayerUsername) ?? '').trim();
    if (existing.isNotEmpty) return;
    final cleaned = username.trim();
    if (cleaned.isEmpty) return;
    await prefs.setString(_keyPlayerUsername, cleaned);
  }

  Future<bool> hasPlayerUsername() async {
    return (await getPlayerUsername()).isNotEmpty;
  }

  Future<List<LevelProgress>> loadAllProgress() async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'level_${n}_stars',
      totalLevels: LevelCatalog.levels.length,
    );

    return LevelCatalog.levels.map((level) {
      final n = level.levelNumber;
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('level_${n}_best') ?? 0,
        unlocked: n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> saveLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars = prefs.getInt('level_${levelNumber}_stars') ?? 0;
    final prevBest = prefs.getInt('level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('level_${levelNumber}_best', score);
    }

    // Minimum 1 yıldız kazanılmadan sonraki bölüm açılmaz!
    if (stars >= 1) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'level_${n}_stars',
        totalLevels: LevelCatalog.levels.length,
      );
      await prefs.setInt(_keyUnlockedLevel, unlockedMax);
    }
  }

  Future<int> getTotalStars() async {
    final all = await loadAllProgress();
    return all.fold<int>(0, (sum, p) => sum + p.stars);
  }

  Future<int> getEndlessBestScore() async {
    final prefs = await _ensurePrefs();
    return prefs.getInt(_keyEndlessBest) ?? 0;
  }

  Future<bool> saveEndlessBestScore(int score) async {
    final prefs = await _ensurePrefs();
    final prev = prefs.getInt(_keyEndlessBest) ?? 0;
    if (score > prev) {
      await prefs.setInt(_keyEndlessBest, score);
      return true;
    }
    return false;
  }

  Future<CosmeticLoadout> loadCosmeticLoadout() async {
    final prefs = await _ensurePrefs();
    final outfit = CosmeticsCatalog.outfitById(
      prefs.getString(_keyOutfitId) ?? CosmeticsCatalog.classicBurgundy.id,
    );
    final tray = CosmeticsCatalog.trayById(
      prefs.getString(_keyTrayId) ?? CosmeticsCatalog.woodTray.id,
    );
    final decor = CosmeticsCatalog.decorById(
      prefs.getString(_keyDecorId) ?? CosmeticsCatalog.classicDecor.id,
    );
    return CosmeticLoadout(outfit: outfit, tray: tray, decor: decor);
  }

  Future<void> saveCosmeticLoadout(CosmeticLoadout loadout) async {
    final prefs = await _ensurePrefs();
    await prefs.setString(_keyOutfitId, loadout.outfit.id);
    await prefs.setString(_keyTrayId, loadout.tray.id);
    await prefs.setString(_keyDecorId, loadout.decor.id);
  }

  Future<DailyQuest> loadDailyQuest([DateTime? now]) async {
    final prefs = await _ensurePrefs();
    final today = DailyQuest.forDate(now ?? DateTime.now());
    final savedDate = prefs.getString(_keyQuestDate);
    if (savedDate != today.dateKey) {
      await prefs.setString(_keyQuestDate, today.dateKey);
      await prefs.setInt(_keyQuestProgress, 0);
      return today;
    }
    final progress = prefs.getInt(_keyQuestProgress) ?? 0;
    return today.copyWith(progress: progress);
  }

  Future<DailyQuest> recordDailyQuestProgress({
    int servedDelta = 0,
    int cayciHitsDelta = 0,
    int bestCombo = 0,
    bool completedShift = false,
    DateTime? now,
  }) async {
    final prefs = await _ensurePrefs();
    final quest = await loadDailyQuest(now);
    var nextProgress = quest.progress;
    switch (quest.type) {
      case DailyQuestType.serveSimits:
        nextProgress += servedDelta;
      case DailyQuestType.hitCayci:
        nextProgress += cayciHitsDelta;
      case DailyQuestType.reachCombo:
        if (bestCombo > nextProgress) nextProgress = bestCombo;
      case DailyQuestType.completeShift:
        if (completedShift) nextProgress += 1;
    }
    if (nextProgress > quest.target) nextProgress = quest.target;
    await prefs.setInt(_keyQuestProgress, nextProgress);
    return quest.copyWith(progress: nextProgress);
  }

  // ======================== KADIKÖY–BEŞİKTAŞ (VAPUR) ========================

  /// Toplam 15 yıldız toplanınca 2. bölüm (Kadıköy–Beşiktaş Vapuru) açılır.
  Future<bool> isVapurChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'level_${n}_stars',
      celebratedKey: _keyCelebratedVapur,
    );
  }

  Future<int> getVapurHighestUnlockedLevel({int totalVapurLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'vapur_level_${n}_stars',
      totalLevels: totalVapurLevels,
    );
  }

  Future<int> getVapurTotalStars({int totalVapurLevels = 10}) async {
    final prefs = await _ensurePrefs();
    var sum = 0;
    for (var n = 1; n <= totalVapurLevels; n++) {
      sum += prefs.getInt('vapur_level_${n}_stars') ?? 0;
    }
    return sum;
  }

  Future<List<LevelProgress>> loadVapurProgress(
    List<int> levelNumbers, {
    int totalVapurLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'vapur_level_${n}_stars',
      totalLevels: totalVapurLevels,
    );
    return levelNumbers.map((n) {
      final isSpecialOptional = n > totalVapurLevels;
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('vapur_level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('vapur_level_${n}_best') ?? 0,
        unlocked: isSpecialOptional || n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> saveVapurLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalVapurLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars = prefs.getInt('vapur_level_${levelNumber}_stars') ?? 0;
    final prevBest = prefs.getInt('vapur_level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('vapur_level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('vapur_level_${levelNumber}_best', score);
    }

    // Yalnızca 1..10 ana bölümler en az 1 yıldız kazanılınca sıradaki bölümü açar.
    if (stars >= 1 && levelNumber >= 1 && levelNumber <= totalVapurLevels) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'vapur_level_${n}_stars',
        totalLevels: totalVapurLevels,
      );
      await prefs.setInt(_keyVapurUnlockedLevel, unlockedMax);
    }
  }

  /// Aşama 4: Beslenen her martı türünü Martı Albümüne kalıcı olarak ekler.
  Future<SeagullAlbumProgress> recordSeagullFed(SeagullType type) async {
    final prefs = await _ensurePrefs();
    final key = 'vapur_album_fed_${type.name}';
    final prev = prefs.getInt(key) ?? 0;
    await prefs.setInt(key, prev + 1);
    return loadSeagullAlbum();
  }

  /// Aşama 4: Martı Albümü ilerlemesini ve isimli dost martı durumunu yükler.
  Future<SeagullAlbumProgress> loadSeagullAlbum() async {
    final prefs = await _ensurePrefs();
    final counts = <SeagullType, int>{};
    for (final t in SeagullType.values) {
      counts[t] = prefs.getInt('vapur_album_fed_${t.name}') ?? 0;
    }
    return SeagullAlbumProgress(fedCounts: counts);
  }

  /// Aşama 4: 3 yıldız alınan ana bölümlerin açtığı İstanbul kartpostalı numaralarını döndürür.
  Future<Set<int>> getUnlockedPostcardLevels({
    int totalVapurLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlocked = <int>{};
    for (var n = 1; n <= totalVapurLevels; n++) {
      if ((prefs.getInt('vapur_level_${n}_stars') ?? 0) >= 3) {
        unlocked.add(n);
      }
    }
    return unlocked;
  }

  Future<bool> getVapurCoupleTutorialSeen() async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(_keyVapurCoupleTutorialSeen) ?? false;
  }

  Future<void> setVapurCoupleTutorialSeen(bool seen) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_keyVapurCoupleTutorialSeen, seen);
  }

  Future<bool> getVapurRodTutorialSeen() async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(_keyVapurRodTutorialSeen) ?? false;
  }

  Future<void> setVapurRodTutorialSeen(bool seen) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_keyVapurRodTutorialSeen, seen);
  }

  // ======================== SEMT PAZARI (3. ANA BÖLÜM) ========================

  /// Toplam 35 yıldız toplanınca 3. bölüm (Semt Pazarı) açılır.
  Future<bool> isPazarChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'vapur_level_${n}_stars',
      celebratedKey: _keyCelebratedPazar,
    );
  }

  Future<int> getPazarHighestUnlockedLevel({int totalPazarLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'pazar_level_${n}_stars',
      totalLevels: totalPazarLevels,
    );
  }

  Future<int> getPazarTotalStars({int totalPazarLevels = 10}) async {
    final prefs = await _ensurePrefs();
    var sum = 0;
    for (var n = 1; n <= totalPazarLevels; n++) {
      sum += prefs.getInt('pazar_level_${n}_stars') ?? 0;
    }
    return sum;
  }

  Future<List<LevelProgress>> loadPazarProgress(
    List<int> levelNumbers, {
    int totalPazarLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'pazar_level_${n}_stars',
      totalLevels: totalPazarLevels,
    );
    return levelNumbers.map((n) {
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('pazar_level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('pazar_level_${n}_best') ?? 0,
        unlocked: n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> savePazarLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalPazarLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars = prefs.getInt('pazar_level_${levelNumber}_stars') ?? 0;
    final prevBest = prefs.getInt('pazar_level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('pazar_level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('pazar_level_${levelNumber}_best', score);
    }

    if (stars >= 1 && levelNumber >= 1 && levelNumber <= totalPazarLevels) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'pazar_level_${n}_stars',
        totalLevels: totalPazarLevels,
      );
      await prefs.setInt(_keyPazarUnlockedLevel, unlockedMax);
    }
  }

  // ======================== TÜRK HAMAMI (4. ANA BÖLÜM) ========================

  /// Toplam 60 yıldız toplanınca 4. bölüm (Türk Hamamı) açılır.
  Future<bool> isHamamChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'pazar_level_${n}_stars',
      celebratedKey: _keyCelebratedHamam,
    );
  }

  Future<int> getHamamHighestUnlockedLevel({int totalHamamLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'hamam_level_${n}_stars',
      totalLevels: totalHamamLevels,
    );
  }

  Future<int> getHamamTotalStars({int totalHamamLevels = 10}) async {
    final prefs = await _ensurePrefs();
    var sum = 0;
    for (var n = 1; n <= totalHamamLevels; n++) {
      sum += prefs.getInt('hamam_level_${n}_stars') ?? 0;
    }
    return sum;
  }

  Future<List<LevelProgress>> loadHamamProgress(
    List<int> levelNumbers, {
    int totalHamamLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'hamam_level_${n}_stars',
      totalLevels: totalHamamLevels,
    );
    return levelNumbers.map((n) {
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('hamam_level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('hamam_level_${n}_best') ?? 0,
        unlocked: n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> saveHamamLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalHamamLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars = prefs.getInt('hamam_level_${levelNumber}_stars') ?? 0;
    final prevBest = prefs.getInt('hamam_level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('hamam_level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('hamam_level_${levelNumber}_best', score);
    }

    if (stars >= 1 && levelNumber >= 1 && levelNumber <= totalHamamLevels) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'hamam_level_${n}_stars',
        totalLevels: totalHamamLevels,
      );
      await prefs.setInt(_keyHamamUnlockedLevel, unlockedMax);
    }
  }

  // ======================== GÖL KENARI PİKNİĞİ (5. BÖLÜM) ========================

  /// Toplam 80 yıldız toplanınca 5. bölüm (Göl Kenarı Pikniği) açılır.
  Future<bool> isPiknikChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'hamam_level_${n}_stars',
      celebratedKey: _keyCelebratedPiknik,
    );
  }

  Future<int> getPiknikHighestUnlockedLevel({
    int totalPiknikLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'piknik_level_${n}_stars',
      totalLevels: totalPiknikLevels,
    );
  }

  Future<int> getPiknikTotalStars({int totalPiknikLevels = 10}) async {
    final prefs = await _ensurePrefs();
    var sum = 0;
    for (var n = 1; n <= totalPiknikLevels; n++) {
      sum += prefs.getInt('piknik_level_${n}_stars') ?? 0;
    }
    return sum;
  }

  Future<bool> isPiknikCompleted({int totalPiknikLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return (prefs.getInt('piknik_level_${totalPiknikLevels}_stars') ?? 0) >= 1;
  }

  Future<List<LevelProgress>> loadPiknikProgress(
    List<int> levelNumbers, {
    int totalPiknikLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'piknik_level_${n}_stars',
      totalLevels: totalPiknikLevels,
    );
    return levelNumbers.map((n) {
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('piknik_level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('piknik_level_${n}_best') ?? 0,
        unlocked: n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> savePiknikLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalPiknikLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars = prefs.getInt('piknik_level_${levelNumber}_stars') ?? 0;
    final prevBest = prefs.getInt('piknik_level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('piknik_level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('piknik_level_${levelNumber}_best', score);
    }

    if (stars >= 1 && levelNumber >= 1 && levelNumber <= totalPiknikLevels) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'piknik_level_${n}_stars',
        totalLevels: totalPiknikLevels,
      );
      await prefs.setInt(_keyPiknikUnlockedLevel, unlockedMax);
    }
  }

  Future<bool> hasSeenPiknikTip(String tipId) async {
    final prefs = await _ensurePrefs();
    return prefs.getBool('piknik_tip_seen_$tipId') ?? false;
  }

  Future<void> markPiknikTipSeen(String tipId) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool('piknik_tip_seen_$tipId', true);
  }

  // ======================== KÖY DÜĞÜNÜ (6. BÖLÜM) ========================

  /// Toplam 105 yıldız toplanınca 6. bölüm (Köy Düğünü) açılır.
  Future<bool> isDugunChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'piknik_level_${n}_stars',
      celebratedKey: _keyCelebratedDugun,
    );
  }

  Future<int> getDugunHighestUnlockedLevel({int totalDugunLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'dugun_level_${n}_stars',
      totalLevels: totalDugunLevels,
    );
  }

  Future<int> getDugunTotalStars({int totalDugunLevels = 10}) async {
    final prefs = await _ensurePrefs();
    var sum = 0;
    for (var n = 1; n <= totalDugunLevels; n++) {
      sum += prefs.getInt('dugun_level_${n}_stars') ?? 0;
    }
    return sum;
  }

  Future<bool> isDugunCompleted({int totalDugunLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return (prefs.getInt('dugun_level_${totalDugunLevels}_stars') ?? 0) >= 1;
  }

  Future<List<LevelProgress>> loadDugunProgress(
    List<int> levelNumbers, {
    int totalDugunLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'dugun_level_${n}_stars',
      totalLevels: totalDugunLevels,
    );
    return levelNumbers.map((n) {
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('dugun_level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('dugun_level_${n}_best') ?? 0,
        unlocked: n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> saveDugunLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalDugunLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars = prefs.getInt('dugun_level_${levelNumber}_stars') ?? 0;
    final prevBest = prefs.getInt('dugun_level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('dugun_level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('dugun_level_${levelNumber}_best', score);
    }

    if (stars >= 1 && levelNumber >= 1 && levelNumber <= totalDugunLevels) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'dugun_level_${n}_stars',
        totalLevels: totalDugunLevels,
      );
      await prefs.setInt(_keyDugunUnlockedLevel, unlockedMax);
    }
  }

  Future<bool> hasSeenDugunTip(String tipId) async {
    final prefs = await _ensurePrefs();
    return prefs.getBool('dugun_tip_seen_$tipId') ?? false;
  }

  Future<void> markDugunTipSeen(String tipId) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool('dugun_tip_seen_$tipId', true);
  }

  // ======================== BAYRAM SABAHI (7. ANA BÖLÜM) ========================

  /// Toplam 130 yıldız toplanınca 7. bölüm (Bayram Sabahı) açılır.
  Future<bool> isBayramChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'dugun_level_${n}_stars',
      celebratedKey: _keyCelebratedBayram,
    );
  }

  Future<int> getBayramHighestUnlockedLevel({
    int totalBayramLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'bayram_level_${n}_stars',
      totalLevels: totalBayramLevels,
    );
  }

  Future<int> getBayramTotalStars({int totalBayramLevels = 10}) async {
    final prefs = await _ensurePrefs();
    var sum = 0;
    for (var n = 1; n <= totalBayramLevels; n++) {
      sum += prefs.getInt('bayram_level_${n}_stars') ?? 0;
    }
    return sum;
  }

  Future<bool> isBayramCompleted({int totalBayramLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return (prefs.getInt('bayram_level_${totalBayramLevels}_stars') ?? 0) >= 1;
  }

  Future<List<LevelProgress>> loadBayramProgress(
    List<int> levelNumbers, {
    int totalBayramLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'bayram_level_${n}_stars',
      totalLevels: totalBayramLevels,
    );
    return levelNumbers.map((n) {
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('bayram_level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('bayram_level_${n}_best') ?? 0,
        unlocked: n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> saveBayramLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalBayramLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars = prefs.getInt('bayram_level_${levelNumber}_stars') ?? 0;
    final prevBest = prefs.getInt('bayram_level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('bayram_level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('bayram_level_${levelNumber}_best', score);
    }

    if (stars >= 1 && levelNumber >= 1 && levelNumber <= totalBayramLevels) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'bayram_level_${n}_stars',
        totalLevels: totalBayramLevels,
      );
      await prefs.setInt(_keyBayramUnlockedLevel, unlockedMax);
    }
  }

  Future<bool> hasSeenBayramTip(String tipId) async {
    final prefs = await _ensurePrefs();
    return prefs.getBool('bayram_tip_seen_$tipId') ?? false;
  }

  Future<void> markBayramTipSeen(String tipId) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool('bayram_tip_seen_$tipId', true);
  }

  // ======================== ALTIN GÜNÜ (8. ANA BÖLÜM) ========================

  /// Toplam 160 yıldız toplanınca 8. bölüm (Altın Günü) açılır.
  Future<bool> isAltinGunuChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'bayram_level_${n}_stars',
      celebratedKey: _keyCelebratedAltinGunu,
    );
  }

  Future<int> getAltinGunuHighestUnlockedLevel({
    int totalAltinGunuLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'altin_gunu_level_${n}_stars',
      totalLevels: totalAltinGunuLevels,
    );
  }

  Future<int> getAltinGunuTotalStars({int totalAltinGunuLevels = 10}) async {
    final prefs = await _ensurePrefs();
    var sum = 0;
    for (var n = 1; n <= totalAltinGunuLevels; n++) {
      sum += prefs.getInt('altin_gunu_level_${n}_stars') ?? 0;
    }
    return sum;
  }

  Future<bool> isAltinGunuCompleted({int totalAltinGunuLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return (prefs.getInt('altin_gunu_level_${totalAltinGunuLevels}_stars') ??
            0) >=
        1;
  }

  Future<List<LevelProgress>> loadAltinGunuProgress(
    List<int> levelNumbers, {
    int totalAltinGunuLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'altin_gunu_level_${n}_stars',
      totalLevels: totalAltinGunuLevels,
    );
    return levelNumbers.map((n) {
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('altin_gunu_level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('altin_gunu_level_${n}_best') ?? 0,
        unlocked: n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> saveAltinGunuLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalAltinGunuLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars =
        prefs.getInt('altin_gunu_level_${levelNumber}_stars') ?? 0;
    final prevBest = prefs.getInt('altin_gunu_level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('altin_gunu_level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('altin_gunu_level_${levelNumber}_best', score);
    }

    if (stars >= 1 && levelNumber >= 1 && levelNumber <= totalAltinGunuLevels) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'altin_gunu_level_${n}_stars',
        totalLevels: totalAltinGunuLevels,
      );
      await prefs.setInt(_keyAltinGunuUnlockedLevel, unlockedMax);
    }
  }

  Future<bool> hasSeenAltinGunuTip(String tipId) async {
    final prefs = await _ensurePrefs();
    return prefs.getBool('altin_gunu_tip_seen_$tipId') ?? false;
  }

  Future<void> markAltinGunuTipSeen(String tipId) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool('altin_gunu_tip_seen_$tipId', true);
  }

  // ======================== MAHALLE MAÇI (9. ANA BÖLÜM) ========================

  /// Toplam 190 yıldız toplanınca 9. bölüm (Mahalle Maçı) açılır.
  Future<bool> isMahalleMaciChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'altin_gunu_level_${n}_stars',
      celebratedKey: _keyCelebratedMahalleMaci,
    );
  }

  Future<int> getMahalleMaciHighestUnlockedLevel({
    int totalMahalleMaciLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'mahalle_maci_level_${n}_stars',
      totalLevels: totalMahalleMaciLevels,
    );
  }

  Future<int> getMahalleMaciTotalStars({
    int totalMahalleMaciLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    var sum = 0;
    for (var n = 1; n <= totalMahalleMaciLevels; n++) {
      sum += prefs.getInt('mahalle_maci_level_${n}_stars') ?? 0;
    }
    return sum;
  }

  Future<bool> isMahalleMaciCompleted({int totalMahalleMaciLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return (prefs.getInt(
              'mahalle_maci_level_${totalMahalleMaciLevels}_stars',
            ) ??
            0) >=
        1;
  }

  Future<List<LevelProgress>> loadMahalleMaciProgress(
    List<int> levelNumbers, {
    int totalMahalleMaciLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'mahalle_maci_level_${n}_stars',
      totalLevels: totalMahalleMaciLevels,
    );
    return levelNumbers.map((n) {
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('mahalle_maci_level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('mahalle_maci_level_${n}_best') ?? 0,
        unlocked: n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> saveMahalleMaciLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalMahalleMaciLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars =
        prefs.getInt('mahalle_maci_level_${levelNumber}_stars') ?? 0;
    final prevBest =
        prefs.getInt('mahalle_maci_level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('mahalle_maci_level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('mahalle_maci_level_${levelNumber}_best', score);
    }

    if (stars >= 1 &&
        levelNumber >= 1 &&
        levelNumber <= totalMahalleMaciLevels) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'mahalle_maci_level_${n}_stars',
        totalLevels: totalMahalleMaciLevels,
      );
      await prefs.setInt(_keyMahalleMaciUnlockedLevel, unlockedMax);
    }
  }

  Future<bool> hasSeenMahalleMaciTip(String tipId) async {
    final prefs = await _ensurePrefs();
    return prefs.getBool('mahalle_maci_tip_seen_$tipId') ?? false;
  }

  Future<void> markMahalleMaciTipSeen(String tipId) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool('mahalle_maci_tip_seen_$tipId', true);
  }

  // ======================== ASKER UĞURLAMASI (10. ANA BÖLÜM) ========================

  /// Toplam 220 yıldız toplanınca 10. ve son ana bölüm (Asker Uğurlaması) açılır.
  Future<bool> isAskerUgurlamaChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'mahalle_maci_level_${n}_stars',
      celebratedKey: _keyCelebratedAskerUgurlama,
    );
  }

  Future<int> getAskerUgurlamaHighestUnlockedLevel({
    int totalAskerLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    return _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'asker_ugurlama_level_${n}_stars',
      totalLevels: totalAskerLevels,
    );
  }

  Future<int> getAskerUgurlamaTotalStars({int totalAskerLevels = 10}) async {
    final prefs = await _ensurePrefs();
    var sum = 0;
    for (var n = 1; n <= totalAskerLevels; n++) {
      sum += prefs.getInt('asker_ugurlama_level_${n}_stars') ?? 0;
    }
    return sum;
  }

  Future<bool> isAskerUgurlamaCompleted({int totalAskerLevels = 10}) async {
    final prefs = await _ensurePrefs();
    return (prefs.getInt('asker_ugurlama_level_${totalAskerLevels}_stars') ??
            0) >=
        1;
  }

  Future<List<LevelProgress>> loadAskerUgurlamaProgress(
    List<int> levelNumbers, {
    int totalAskerLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final unlockedMax = _computeSequentialHighestUnlocked(
      prefs,
      starsKey: (n) => 'asker_ugurlama_level_${n}_stars',
      totalLevels: totalAskerLevels,
    );
    return levelNumbers.map((n) {
      return LevelProgress(
        levelNumber: n,
        stars: prefs.getInt('asker_ugurlama_level_${n}_stars') ?? 0,
        bestScore: prefs.getInt('asker_ugurlama_level_${n}_best') ?? 0,
        unlocked: n <= unlockedMax,
      );
    }).toList();
  }

  Future<void> saveAskerUgurlamaLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalAskerLevels = 10,
  }) async {
    final prefs = await _ensurePrefs();
    final prevStars =
        prefs.getInt('asker_ugurlama_level_${levelNumber}_stars') ?? 0;
    final prevBest =
        prefs.getInt('asker_ugurlama_level_${levelNumber}_best') ?? 0;

    if (stars > prevStars) {
      await prefs.setInt('asker_ugurlama_level_${levelNumber}_stars', stars);
    }
    if (score > prevBest) {
      await prefs.setInt('asker_ugurlama_level_${levelNumber}_best', score);
    }

    if (stars >= 1 && levelNumber >= 1 && levelNumber <= totalAskerLevels) {
      final unlockedMax = _computeSequentialHighestUnlocked(
        prefs,
        starsKey: (n) => 'asker_ugurlama_level_${n}_stars',
        totalLevels: totalAskerLevels,
      );
      await prefs.setInt(_keyAskerUgurlamaUnlockedLevel, unlockedMax);
    }
  }

  Future<bool> hasSeenAskerUgurlamaTip(String tipId) async {
    final prefs = await _ensurePrefs();
    return prefs.getBool('asker_ugurlama_tip_seen_$tipId') ?? false;
  }

  Future<void> markAskerUgurlamaTipSeen(String tipId) async {
    final prefs = await _ensurePrefs();
    await prefs.setBool('asker_ugurlama_tip_seen_$tipId', true);
  }

  // ======================== FİNAL BÖLÜMÜ (250 YILDIZ KİLİDİ) ========================

  /// Daha önce eski eşiklerle (80★..220★) Final'i açmış/tamamlamış
  /// eski oyuncuların açık kilidini kalıcı olarak korur.
  bool _hasLegacyFinalUnlock(SharedPreferences prefs) {
    return (prefs.getBool(_keyCelebratedFinal) ?? false) ||
        (prefs.getBool(_keyAnitkabirCompleted) ?? false);
  }

  /// Asker Uğurlaması'nda 10/10 seviye en az 1★ ile tamamlanıp >= 15★ toplanınca Final açılır;
  /// daha önce açmış oyuncular kilidi kaybetmez.
  Future<bool> isFinalChapterUnlocked() async {
    final prefs = await _ensurePrefs();
    if (_hasLegacyFinalUnlock(prefs)) return true;
    return _isChapterUnlockedByPrevious(
      prefs,
      prevStarsKey: (n) => 'asker_ugurlama_level_${n}_stars',
      celebratedKey: _keyCelebratedFinal,
    );
  }

  /// Final açılış durumunu (Asker Uğurlaması 10/10 + 15★ şartı + eski kayıt koruması) döndürür.
  Future<FinalAnitkabirUnlockStatus> getFinalAnitkabirUnlockStatus({
    bool debugOverride = false,
  }) async {
    final prefs = await _ensurePrefs();
    final totalStars = await getAllChaptersTotalStars();
    final askerStats = _chapterCompletionStats(
      prefs,
      starsKey: (n) => 'asker_ugurlama_level_${n}_stars',
    );
    return FinalAnitkabirUnlockStatus(
      totalStars: totalStars,
      requiredStars: requiredStarsPerChapter,
      prevCompletedLevels: askerStats.completedLevels,
      prevChapterStars: askerStats.totalStars,
      legacyUnlocked: _hasLegacyFinalUnlock(prefs),
      debugUnlocked: kDebugMode && debugOverride,
    );
  }

  /// Ana ekrandaki tüm kilitli/açık bölümlerin bir önceki bölüme göre ilerleme durumunu döndürür.
  Future<Map<String, ChapterUnlockState>> loadChapterUnlockStates() async {
    final prefs = await _ensurePrefs();
    final specs = <(String, String Function(int), String)>[
      ('vapur', (n) => 'level_${n}_stars', _keyCelebratedVapur),
      ('pazar', (n) => 'vapur_level_${n}_stars', _keyCelebratedPazar),
      ('hamam', (n) => 'pazar_level_${n}_stars', _keyCelebratedHamam),
      ('piknik', (n) => 'hamam_level_${n}_stars', _keyCelebratedPiknik),
      ('dugun', (n) => 'piknik_level_${n}_stars', _keyCelebratedDugun),
      ('bayram', (n) => 'dugun_level_${n}_stars', _keyCelebratedBayram),
      ('altin_gunu', (n) => 'bayram_level_${n}_stars', _keyCelebratedAltinGunu),
      (
        'mahalle_maci',
        (n) => 'altin_gunu_level_${n}_stars',
        _keyCelebratedMahalleMaci,
      ),
      (
        'asker_ugurlama',
        (n) => 'mahalle_maci_level_${n}_stars',
        _keyCelebratedAskerUgurlama,
      ),
      ('final', (n) => 'asker_ugurlama_level_${n}_stars', _keyCelebratedFinal),
    ];

    final map = <String, ChapterUnlockState>{};
    for (final (id, prevKey, celebratedKey) in specs) {
      final stats = _chapterCompletionStats(prefs, starsKey: prevKey);
      final legacy = id == 'final'
          ? _hasLegacyFinalUnlock(prefs)
          : (prefs.getBool(celebratedKey) ?? false);
      map[id] = ChapterUnlockState(
        prevCompletedLevels: stats.completedLevels,
        prevStars: stats.totalStars,
        legacyUnlocked: legacy,
      );
    }
    return map;
  }

  /// Sonsuz / Antrenman Modu için her bölümde oyuncunun oynayıp geçtiği (en az 1★ aldığı)
  /// seviye numaralarını döndürür (`chapterId -> {1, 2, ...}`).
  Future<Map<String, Set<int>>> loadCompletedLevelsByChapter() async {
    final prefs = await _ensurePrefs();
    final specs = <(String, String Function(int))>[
      ('kiraathane', (n) => 'level_${n}_stars'),
      ('vapur', (n) => 'vapur_level_${n}_stars'),
      ('pazar', (n) => 'pazar_level_${n}_stars'),
      ('hamam', (n) => 'hamam_level_${n}_stars'),
      ('piknik', (n) => 'piknik_level_${n}_stars'),
      ('dugun', (n) => 'dugun_level_${n}_stars'),
      ('bayram', (n) => 'bayram_level_${n}_stars'),
      ('altin_gunu', (n) => 'altin_gunu_level_${n}_stars'),
      ('mahalle_maci', (n) => 'mahalle_maci_level_${n}_stars'),
      ('asker_ugurlama', (n) => 'asker_ugurlama_level_${n}_stars'),
    ];
    final result = <String, Set<int>>{};
    for (final (id, keyFn) in specs) {
      final passed = <int>{};
      for (var lv = 1; lv <= 10; lv++) {
        if ((prefs.getInt(keyFn(lv)) ?? 0) > 0) {
          passed.add(lv);
        }
      }
      result[id] = passed;
    }
    return result;
  }

  Future<bool> isAnitkabirCompleted() async {
    final prefs = await _ensurePrefs();
    return prefs.getBool(_keyAnitkabirCompleted) ?? false;
  }

  Future<void> markAnitkabirCompleted() async {
    final prefs = await _ensurePrefs();
    await prefs.setBool(_keyAnitkabirCompleted, true);
  }

  /// 10 ana bölümde gerçekten kazanılan toplam yıldız (en fazla 300 ★).
  Future<int> getAllChaptersTotalStars() async {
    final k = await getTotalStars();
    final v = await getVapurTotalStars();
    final p = await getPazarTotalStars();
    final h = await getHamamTotalStars();
    final pk = await getPiknikTotalStars();
    final dg = await getDugunTotalStars();
    final by = await getBayramTotalStars();
    final ag = await getAltinGunuTotalStars();
    final mm = await getMahalleMaciTotalStars();
    final au = await getAskerUgurlamaTotalStars();
    return k + v + p + h + pk + dg + by + ag + mm + au;
  }

  Future<int> getTotalSimitsServed() async {
    final prefs = await _ensurePrefs();
    return prefs.getInt(_keyTotalSimitsServed) ?? 0;
  }

  Future<void> recordServedSimits(int count) async {
    if (count <= 0) return;
    final prefs = await _ensurePrefs();
    final prev = prefs.getInt(_keyTotalSimitsServed) ?? 0;
    await prefs.setInt(_keyTotalSimitsServed, prev + count);
  }

  /// Yeni açılan ana bölümleri ve Final'i yalnızca İLK KEZ döndürür ve
  /// kutlandı olarak kaydeder (tekrar tekrar bildirim göstermez).
  Future<List<ChapterUnlockCelebration>> consumeNewlyUnlockedChapters() async {
    final prefs = await _ensurePrefs();
    final states = await loadChapterUnlockStates();
    final unlockedNow = <ChapterUnlockCelebration>[];

    final candidates = <(String, String, String, String)>[
      (
        'vapur',
        _keyCelebratedVapur,
        'Kadıköy–Beşiktaş Vapuru',
        'Boğaz martılarına sıcacık simit atma zamanı!',
      ),
      (
        'pazar',
        _keyCelebratedPazar,
        'Semt Pazarı',
        'Renkli tezgâhlar, teyzeler ve pazarcılar seni bekliyor!',
      ),
      (
        'hamam',
        _keyCelebratedHamam,
        'Türk Hamamı',
        'Mermer kurnalar, havuz yüzücüleri ve Hamam Ağası açıldı!',
      ),
      (
        'piknik',
        _keyCelebratedPiknik,
        'Göl Kenarı Pikniği',
        'Mangal, örtüdeki sofra, hamak ve gölde karpuz seni bekliyor!',
      ),
      (
        'dugun',
        _keyCelebratedDugun,
        'Köy Düğünü',
        'Davul-zurna, halay pisti, gelin-damat ve düğün sürprizleri açıldı!',
      ),
      (
        'bayram',
        _keyCelebratedBayram,
        'Bayram Sabahı',
        'Mahalle sokağı, balkondan sarkan sepetler, cemaat ve baklava tepsisi açıldı!',
      ),
      (
        'altin_gunu',
        _keyCelebratedAltinGunu,
        'Altın Günü',
        'Kısır, börek, göbek atan teyzeler ve çeyrek altın bonusu seni bekliyor!',
      ),
      (
        'mahalle_maci',
        _keyCelebratedMahalleMaci,
        'Mahalle Maçı',
        'Taş kaleler, toprak arsa, panter kaleciler ve salçalı ekmek bonusu seni bekliyor!',
      ),
      (
        'asker_ugurlama',
        _keyCelebratedAskerUgurlama,
        'Asker Uğurlaması',
        'Otogar peronu, davul-zurna, halay, kırmızı tüllü asker ve enişteden harçlık açıldı!',
      ),
      (
        'final',
        _keyCelebratedFinal,
        'Final',
        'Tüm 10 bölümü tamamladın! Özel final bölümü artık seni bekliyor.',
      ),
    ];

    for (final (id, key, title, subtitle) in candidates) {
      final st = states[id];
      if (st != null && st.isUnlocked && !(prefs.getBool(key) ?? false)) {
        await prefs.setBool(key, true);
        unlockedNow.add(
          ChapterUnlockCelebration(
            id: id,
            title: title,
            subtitle: subtitle,
            requiredStars: requiredStarsPerChapter,
          ),
        );
      }
    }
    return unlockedNow;
  }
}

/// Bir bölümün önceki bölüm bazlı kilit durumu (10/10 seviye >= 1★ ve >= 15★).
class ChapterUnlockState {
  const ChapterUnlockState({
    required this.prevCompletedLevels,
    required this.prevStars,
    this.requiredLevels = ProgressRepository.requiredLevelsPerChapter,
    this.requiredStars = ProgressRepository.requiredStarsPerChapter,
    this.legacyUnlocked = false,
  });

  final int prevCompletedLevels;
  final int prevStars;
  final int requiredLevels;
  final int requiredStars;
  final bool legacyUnlocked;

  bool get isUnlocked =>
      legacyUnlocked ||
      (prevCompletedLevels >= requiredLevels && prevStars >= requiredStars);

  int get remainingLevels =>
      isUnlocked ? 0 : (requiredLevels - prevCompletedLevels).clamp(0, requiredLevels);

  int get remainingStars =>
      isUnlocked ? 0 : (requiredStars - prevStars).clamp(0, requiredStars);

  double get progress {
    if (isUnlocked) return 1.0;
    final lvlPart = (prevCompletedLevels / requiredLevels).clamp(0.0, 1.0);
    final starPart = (prevStars / requiredStars).clamp(0.0, 1.0);
    return (lvlPart * 0.5 + starPart * 0.5).clamp(0.0, 1.0);
  }

  String get badgeText => '$prevCompletedLevels/$requiredLevels · $prevStars/$requiredStars ★';

  String remainingHint(String prevChapterName) {
    if (remainingLevels > 0 && remainingStars > 0) {
      return '$prevChapterName: $remainingLevels bölüm ve $remainingStars ★ daha gerekiyor';
    }
    if (remainingLevels > 0) {
      return '$prevChapterName: $remainingLevels bölüm daha en az 1 ★ ile bitir';
    }
    return '$prevChapterName: $remainingStars ★ daha topla';
  }
}

/// Yeni açılan bir bölüm için tek seferlik kutlama bildirimi modeli.
class ChapterUnlockCelebration {
  const ChapterUnlockCelebration({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.requiredStars,
  });

  final String id;
  final String title;
  final String subtitle;
  final int requiredStars;
}

/// Final bölümü açılış durumu (Asker Uğurlaması 10/10 + 15★ + eski kayıt koruması).
class FinalAnitkabirUnlockStatus {
  const FinalAnitkabirUnlockStatus({
    required this.totalStars,
    this.requiredStars = ProgressRepository.requiredStarsPerChapter,
    this.prevCompletedLevels = 0,
    this.requiredLevels = ProgressRepository.requiredLevelsPerChapter,
    this.prevChapterStars = 0,
    this.legacyUnlocked = false,
    this.debugUnlocked = false,
  });

  final int totalStars;
  final int requiredStars;
  final int prevCompletedLevels;
  final int requiredLevels;
  final int prevChapterStars;
  final bool legacyUnlocked;
  final bool debugUnlocked;

  int get remainingStars =>
      allRequirementsMet ? 0 : (requiredStars - prevChapterStars).clamp(0, requiredStars);

  int get remainingLevels =>
      allRequirementsMet ? 0 : (requiredLevels - prevCompletedLevels).clamp(0, requiredLevels);

  bool get allRequirementsMet =>
      legacyUnlocked ||
      (prevCompletedLevels >= requiredLevels && prevChapterStars >= requiredStars);

  bool get isUnlocked => allRequirementsMet || (kDebugMode && debugUnlocked);
}
