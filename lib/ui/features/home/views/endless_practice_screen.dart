import 'package:flutter/material.dart';

import '../../../../data/altin_gunu_level_catalog.dart';
import '../../../../data/asker_ugurlama_level_catalog.dart';
import '../../../../data/bayram_level_catalog.dart';
import '../../../../data/dugun_level_catalog.dart';
import '../../../../data/hamam_level_catalog.dart';
import '../../../../data/level_catalog.dart';
import '../../../../data/mahalle_maci_level_catalog.dart';
import '../../../../data/pazar_level_catalog.dart';
import '../../../../data/piknik_level_catalog.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/vapur_level_catalog.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/daily_quest.dart';
import '../../../../domain/models/vapur_models.dart';
import '../../../../domain/models/vapur_rewards.dart';
import '../../../core/theme.dart';
import '../../altin_gunu/views/altin_gunu_game_screen.dart';
import '../../asker_ugurlama/views/asker_ugurlama_game_screen.dart';
import '../../bayram/views/bayram_game_screen.dart';
import '../../dugun/views/dugun_game_screen.dart';
import '../../game/views/game_screen.dart';
import '../../hamam/views/hamam_game_screen.dart';
import '../../mahalle_maci/views/mahalle_maci_game_screen.dart';
import '../../pazar/views/pazar_game_screen.dart';
import '../../piknik/views/piknik_game_screen.dart';
import '../../vapur/views/vapur_game_screen.dart';

/// Antrenman (Sonsuz) Modu için kayıt yapmayan koruyucu depo:
/// Oyuncu yıldız/ilerleme/görev/rekor kaybı veya kazancı yaşamadan dilediği gibi çalışır.
class PracticeProgressRepository extends ProgressRepository {
  PracticeProgressRepository({super.prefs});

  @override
  Future<void> saveLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
  }) async {}

  @override
  Future<bool> saveEndlessBestScore(int score) async => false;

  @override
  Future<DailyQuest> recordDailyQuestProgress({
    int servedDelta = 0,
    int cayciHitsDelta = 0,
    int bestCombo = 0,
    bool completedShift = false,
    DateTime? now,
  }) async => loadDailyQuest(now);

  @override
  Future<void> saveVapurLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalVapurLevels = 10,
  }) async {}

  @override
  Future<SeagullAlbumProgress> recordSeagullFed(SeagullType type) async =>
      loadSeagullAlbum();

  @override
  Future<void> savePazarLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalPazarLevels = 10,
  }) async {}

  @override
  Future<void> saveHamamLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalHamamLevels = 10,
  }) async {}

  @override
  Future<void> savePiknikLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalPiknikLevels = 10,
  }) async {}

  @override
  Future<void> saveDugunLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalDugunLevels = 10,
  }) async {}

  @override
  Future<void> saveBayramLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalBayramLevels = 10,
  }) async {}

  @override
  Future<void> saveAltinGunuLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalAltinGunuLevels = 10,
  }) async {}

  @override
  Future<void> saveMahalleMaciLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalMahalleMaciLevels = 10,
  }) async {}

  @override
  Future<void> saveAskerUgurlamaLevelResult({
    required int levelNumber,
    required int stars,
    required int score,
    int totalAskerLevels = 10,
  }) async {}

  @override
  Future<void> markAnitkabirCompleted() async {}

  @override
  Future<void> recordServedSimits(int count) async {}
}

class _PracticeChapterSpec {
  const _PracticeChapterSpec({
    required this.id,
    required this.title,
    required this.accentColor,
    required this.icon,
  });

  final String id;
  final String title;
  final Color accentColor;
  final IconData icon;
}

/// Sonsuz Mod & Antrenman Seçim Ekranı:
/// Oyuncu klasik Kıraathane Sonsuz Moduna girebilir veya normal modda
/// oynayıp geçtiği (en az 1★ aldığı) tüm bölüm/kısımlarda kayıpsız-kazançsız
/// antrenman yapabilir.
class EndlessPracticeScreen extends StatefulWidget {
  const EndlessPracticeScreen({
    super.key,
    required this.progressRepository,
    required this.initialAimAssist,
    required this.initialSoundEnabled,
    required this.cosmetics,
    required this.endlessBest,
  });

  final ProgressRepository progressRepository;
  final bool initialAimAssist;
  final bool initialSoundEnabled;
  final CosmeticLoadout cosmetics;
  final int endlessBest;

  @override
  State<EndlessPracticeScreen> createState() => _EndlessPracticeScreenState();
}

class _EndlessPracticeScreenState extends State<EndlessPracticeScreen> {
  static const List<_PracticeChapterSpec> _chapters = [
    _PracticeChapterSpec(
      id: 'kiraathane',
      title: '1. Kıraathane',
      accentColor: Color(0xFFD97706),
      icon: Icons.coffee_rounded,
    ),
    _PracticeChapterSpec(
      id: 'vapur',
      title: '2. Kadıköy–Beşiktaş Vapuru',
      accentColor: Color(0xFF0284C7),
      icon: Icons.directions_boat_rounded,
    ),
    _PracticeChapterSpec(
      id: 'pazar',
      title: '3. Semt Pazarı',
      accentColor: Color(0xFF16A34A),
      icon: Icons.storefront_rounded,
    ),
    _PracticeChapterSpec(
      id: 'hamam',
      title: '4. Türk Hamamı',
      accentColor: Color(0xFF0D9488),
      icon: Icons.hot_tub_rounded,
    ),
    _PracticeChapterSpec(
      id: 'piknik',
      title: '5. Göl Kenarı Pikniği',
      accentColor: Color(0xFF15803D),
      icon: Icons.park_rounded,
    ),
    _PracticeChapterSpec(
      id: 'dugun',
      title: '6. Köy Düğünü',
      accentColor: Color(0xFFBE123C),
      icon: Icons.celebration_rounded,
    ),
    _PracticeChapterSpec(
      id: 'bayram',
      title: '7. Bayram Sabahı',
      accentColor: Color(0xFF0F766E),
      icon: Icons.mosque_rounded,
    ),
    _PracticeChapterSpec(
      id: 'altin_gunu',
      title: '8. Altın Günü',
      accentColor: Color(0xFFCA8A04),
      icon: Icons.monetization_on_rounded,
    ),
    _PracticeChapterSpec(
      id: 'mahalle_maci',
      title: '9. Mahalle Maçı',
      accentColor: Color(0xFFEA580C),
      icon: Icons.sports_soccer_rounded,
    ),
    _PracticeChapterSpec(
      id: 'asker_ugurlama',
      title: '10. Asker Uğurlaması',
      accentColor: Color(0xFFDC2626),
      icon: Icons.directions_bus_rounded,
    ),
  ];

  Map<String, Set<int>> _completedByChapter = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final map = await widget.progressRepository.loadCompletedLevelsByChapter();
    if (!mounted) return;
    setState(() {
      _completedByChapter = map;
      _loading = false;
    });
  }

  Future<void> _launchClassicEndless() async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => GameScreen(
          level: LevelCatalog.endlessLevel,
          progressRepository: widget.progressRepository,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          showTutorialOnStart: false,
          cosmetics: widget.cosmetics,
        ),
      ),
    );
  }

  Future<void> _launchPractice(String chapterId, int levelNumber) async {
    final practiceRepo = PracticeProgressRepository();
    final Widget screen = switch (chapterId) {
      'kiraathane' => GameScreen(
          level: LevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          showTutorialOnStart: false,
          cosmetics: widget.cosmetics,
        ),
      'vapur' => VapurGameScreen(
          level: VapurLevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          cosmetics: widget.cosmetics,
        ),
      'pazar' => PazarGameScreen(
          level: PazarLevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          cosmetics: widget.cosmetics,
        ),
      'hamam' => HamamGameScreen(
          level: HamamLevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          cosmetics: widget.cosmetics,
        ),
      'piknik' => PiknikGameScreen(
          level: PiknikLevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          cosmetics: widget.cosmetics,
        ),
      'dugun' => DugunGameScreen(
          level: DugunLevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          cosmetics: widget.cosmetics,
        ),
      'bayram' => BayramGameScreen(
          level: BayramLevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          cosmetics: widget.cosmetics,
        ),
      'altin_gunu' => AltinGunuGameScreen(
          level: AltinGunuLevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          cosmetics: widget.cosmetics,
        ),
      'mahalle_maci' => MahalleMaciGameScreen(
          level: MahalleMaciLevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          cosmetics: widget.cosmetics,
        ),
      _ => AskerUgurlamaGameScreen(
          level: AskerUgurlamaLevelCatalog.byNumber(levelNumber),
          progressRepository: practiceRepo,
          initialAimAssist: widget.initialAimAssist,
          initialSoundEnabled: widget.initialSoundEnabled,
          cosmetics: widget.cosmetics,
        ),
    };

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Stack(
          children: [
            screen,
            Positioned(
              left: 0,
              right: 0,
              bottom: 6,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xCC064E3B),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFF34D399),
                        width: 1,
                      ),
                    ),
                    child: const Text(
                      'ANTRENMAN MODU · Kayıp / Kazanç Yok',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFD1FAE5),
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KiraathaneTheme.bgDark,
      appBar: AppBar(
        backgroundColor: const Color(0xFF28180E),
        foregroundColor: KiraathaneTheme.creamText,
        title: const Text(
          'Sonsuz Mod & Antrenman',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
              children: [
                // Klasik Sonsuz Mod Kartı
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF451A03), Color(0xFF78350F)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFF59E0B),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.all_inclusive_rounded,
                        size: 32,
                        color: Color(0xFFFDE047),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Klasik Sonsuz Mod',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFFFEF3C7),
                              ),
                            ),
                            Text(
                              widget.endlessBest > 0
                                  ? 'Kıraathane · Süresiz · Rekor: ${widget.endlessBest} p'
                                  : 'Kıraathane · Süresiz artan zorluk',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFFFDE68A),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD97706),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                        onPressed: _launchClassicEndless,
                        child: const Text(
                          'Oyna',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Antrenman Bilgilendirme Bandı
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF064E3B).withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFF34D399).withValues(alpha: 0.75),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.fitness_center_rounded,
                        color: Color(0xFF4ADE80),
                        size: 20,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Antrenman Modu: Yalnızca normal modda oynayıp geçtiğin kısımları seçebilirsin. Yıldız veya ilerleme kaybı/kazancı yaşanmaz.',
                          style: TextStyle(
                            fontSize: 11.8,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFD1FAE5),
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                for (final ch in _chapters) _buildChapterCard(ch),
              ],
            ),
    );
  }

  Widget _buildChapterCard(_PracticeChapterSpec ch) {
    final passed = _completedByChapter[ch.id] ?? const <int>{};
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF28180E),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: passed.isNotEmpty
              ? ch.accentColor.withValues(alpha: 0.85)
              : Colors.white12,
          width: 1.3,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                ch.icon,
                color: passed.isNotEmpty ? ch.accentColor : Colors.white38,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ch.title,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                    color: passed.isNotEmpty
                        ? KiraathaneTheme.creamText
                        : Colors.white54,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: passed.isNotEmpty
                      ? ch.accentColor.withValues(alpha: 0.25)
                      : Colors.white10,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Açık: ${passed.length}/10',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: passed.isNotEmpty
                        ? const Color(0xFFFEF3C7)
                        : Colors.white38,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 7,
            runSpacing: 7,
            children: List.generate(10, (idx) {
              final lv = idx + 1;
              final unlocked = passed.contains(lv);
              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  if (unlocked) {
                    _launchPractice(ch.id, lv);
                  } else {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            '${ch.title} · Kısım $lv henüz geçilmedi — önce normal modda geç!',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                  }
                },
                child: Container(
                  width: 48,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: unlocked
                        ? ch.accentColor.withValues(alpha: 0.85)
                        : const Color(0xFF1A100A),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: unlocked
                          ? const Color(0xFFFEF3C7).withValues(alpha: 0.7)
                          : Colors.white12,
                    ),
                  ),
                  child: unlocked
                      ? Text(
                          '$lv',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.lock_rounded,
                          size: 15,
                          color: Colors.white24,
                        ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
