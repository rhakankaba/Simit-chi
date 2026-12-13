import 'package:flutter/material.dart';

import '../../../../data/level_catalog.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/level_progress.dart';
import '../../../core/theme.dart';
import '../../game/views/game_screen.dart';

/// 10 bölümlük kıraathane ilerleyiş ve bölüm seçim ekranı.
class LevelSelectScreen extends StatefulWidget {
  const LevelSelectScreen({super.key, required this.progressRepository});

  final ProgressRepository progressRepository;

  @override
  State<LevelSelectScreen> createState() => _LevelSelectScreenState();
}

class _LevelSelectScreenState extends State<LevelSelectScreen> {
  List<LevelProgress> _progress = const [];
  CosmeticLoadout _loadout = CosmeticLoadout.defaultLoadout;
  bool _aimAssist = true;
  bool _soundEnabled = true;
  bool _tutorialSeen = false;
  bool _loading = true;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final progress = await widget.progressRepository.loadAllProgress();
    final aimAssist = await widget.progressRepository.getAimAssist();
    final soundEnabled = await widget.progressRepository.getSoundEnabled();
    final tutorialSeen = await widget.progressRepository.getTutorialSeen();
    final loadout = await widget.progressRepository.loadCosmeticLoadout();
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _aimAssist = aimAssist;
      _soundEnabled = soundEnabled;
      _tutorialSeen = tutorialSeen;
      _loadout = loadout;
      _loading = false;
    });
  }

  Future<void> _openLevel(int levelNumber) async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;
    try {
      final def = LevelCatalog.byNumber(levelNumber);
      await Navigator.of(context).push(
        MaterialPageRoute<bool>(
          builder: (_) => GameScreen(
            level: def,
            progressRepository: widget.progressRepository,
            initialAimAssist: _aimAssist,
            initialSoundEnabled: _soundEnabled,
            showTutorialOnStart: !_tutorialSeen && levelNumber == 1,
            cosmetics: _loadout,
          ),
        ),
      );
    } finally {
      _isNavigating = false;
    }
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final totalStars = _progress.fold<int>(0, (sum, p) => sum + p.stars);
    final maxStars = LevelCatalog.levels.length * 3;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bölüm Seçimi',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: Color(0xFFFBBF24),
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  '$totalStars / $maxStars',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: KiraathaneTheme.creamText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: LevelCatalog.levels.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final level = LevelCatalog.levels[index];
                final prog = _progress[index];
                final peopleBadgeColor = switch (level.maxPeoplePerTable) {
                  1 => const Color(0xFF1F6F46),
                  2 => const Color(0xFF1D4ED8),
                  3 => const Color(0xFFB45309),
                  _ => const Color(0xFFB91C1C),
                };

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: prog.unlocked
                      ? () => _openLevel(level.levelNumber)
                      : null,
                  child: Opacity(
                    opacity: prog.unlocked ? 1.0 : 0.48,
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: KiraathaneTheme.cardDark,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: prog.unlocked
                              ? KiraathaneTheme.cardBorder
                              : Colors.white12,
                          width: 1.4,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Bölüm numarası rozeti
                          Container(
                            width: 46,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: prog.unlocked
                                  ? KiraathaneTheme.amberGold
                                  : const Color(0xFF3A2D25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: prog.unlocked
                                ? Text(
                                    '${level.levelNumber}',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(
                                    Icons.lock_rounded,
                                    color: Colors.white54,
                                    size: 20,
                                  ),
                          ),
                          const SizedBox(width: 12),
                          // Bölüm bilgileri
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        level.name,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: KiraathaneTheme.creamText,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: peopleBadgeColor,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        '${level.maxPeoplePerTable} Kişi/Masa',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  level.subtitle,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: KiraathaneTheme.warmSubtext,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        prog.bestScore > 0
                                            ? '${level.shiftDurationSeconds.round()} sn · ${level.tables.length} masa · Rekor: ${prog.bestScore}'
                                            : '${level.shiftDurationSeconds.round()} sn · ${level.tables.length} masa',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: prog.bestScore > 0
                                              ? FontWeight.w700
                                              : FontWeight.normal,
                                          color: prog.bestScore > 0
                                              ? const Color(0xFF86EFAC)
                                              : Colors.white60,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: List.generate(3, (s) {
                                        final on = s < prog.stars;
                                        return Icon(
                                          on
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          size: 18,
                                          color: on
                                              ? const Color(0xFFFBBF24)
                                              : Colors.white24,
                                        );
                                      }),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
