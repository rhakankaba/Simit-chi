import 'package:flutter/material.dart';

import '../../../../data/asker_ugurlama_level_catalog.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/level_progress.dart';
import '../../../core/theme.dart';
import 'asker_ugurlama_game_screen.dart';

/// "Asker Uğurlaması" (10. ve Son Ana Bölüm) — 10 seviye seçim ekranı.
class AskerUgurlamaLevelSelectScreen extends StatefulWidget {
  const AskerUgurlamaLevelSelectScreen({
    super.key,
    required this.progressRepository,
  });

  final ProgressRepository progressRepository;

  @override
  State<AskerUgurlamaLevelSelectScreen> createState() =>
      _AskerUgurlamaLevelSelectScreenState();
}

class _AskerUgurlamaLevelSelectScreenState
    extends State<AskerUgurlamaLevelSelectScreen> {
  List<LevelProgress> _progress = const [];
  CosmeticLoadout _loadout = CosmeticLoadout.defaultLoadout;
  bool _aimAssist = true;
  bool _soundEnabled = true;
  bool _loading = true;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final numbers = AskerUgurlamaLevelCatalog.levels
        .map((l) => l.levelNumber)
        .toList();
    final progress = await widget.progressRepository.loadAskerUgurlamaProgress(
      numbers,
    );
    final aimAssist = await widget.progressRepository.getAimAssist();
    final soundEnabled = await widget.progressRepository.getSoundEnabled();
    final loadout = await widget.progressRepository.loadCosmeticLoadout();
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _aimAssist = aimAssist;
      _soundEnabled = soundEnabled;
      _loadout = loadout;
      _loading = false;
    });
  }

  Future<void> _openLevel(AskerUgurlamaLevelDefinition def) async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<bool>(
          builder: (_) => AskerUgurlamaGameScreen(
            level: def,
            progressRepository: widget.progressRepository,
            initialAimAssist: _aimAssist,
            initialSoundEnabled: _soundEnabled,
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
    final totalStars = _progress.fold<int>(0, (s, p) => s + p.stars);

    return Scaffold(
      backgroundColor: const Color(0xFF1A0B0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFFB91C1C),
        foregroundColor: KiraathaneTheme.creamText,
        title: const Text(
          'Asker Uğurlaması (10 Bölüm)',
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Center(
              child: Text(
                '$totalStars / 30 ★',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFACC15),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              itemCount: AskerUgurlamaLevelCatalog.levels.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final def = AskerUgurlamaLevelCatalog.levels[index];
                final prog = _progress.firstWhere(
                  (p) => p.levelNumber == def.levelNumber,
                  orElse: () => LevelProgress(
                    levelNumber: def.levelNumber,
                    stars: 0,
                    bestScore: 0,
                    unlocked: def.levelNumber == 1,
                  ),
                );
                final unlocked = prog.unlocked;

                return InkWell(
                  onTap: unlocked ? () => _openLevel(def) : null,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: unlocked
                          ? const Color(0xFF2D1218)
                          : const Color(0xFF1A1214),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: unlocked
                            ? const Color(0xFFEF4444)
                            : Colors.white12,
                        width: unlocked ? 1.5 : 1.0,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: unlocked
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF262626),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: unlocked
                              ? Text(
                                  '${def.levelNumber}',
                                  style: const TextStyle(
                                    fontSize: 18,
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
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                def.name,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: unlocked
                                      ? KiraathaneTheme.creamText
                                      : Colors.white54,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                unlocked ? def.subtitle : 'Önceki bölümden en az 1 ★ alınca açılır.',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: unlocked
                                      ? const Color(0xFFFEE2E2)
                                      : Colors.white38,
                                ),
                              ),
                              if (prog.bestScore > 0) ...[
                                const SizedBox(height: 4),
                                Text(
                                  'En İyi Skor: ${prog.bestScore} p',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFFDE68A),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: List.generate(
                            3,
                            (s) => Icon(
                              s < prog.stars
                                  ? Icons.star_rounded
                                  : Icons.star_border_rounded,
                              size: 18,
                              color: s < prog.stars
                                  ? const Color(0xFFFACC15)
                                  : Colors.white24,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
