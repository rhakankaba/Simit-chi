import 'package:flutter/material.dart';

import '../../../../data/pazar_level_catalog.dart';
import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/level_progress.dart';
import '../../../core/theme.dart';
import 'pazar_game_screen.dart';

/// Semt Pazarı 10 bölümlük seçim ekranı.
/// İlk aşamada 1, 5 ve 7. bölümler pilot olarak doğrudan oynanabilir;
/// kalan bölümler onay sonrası açılacak şekilde işaretlenir.
class PazarLevelSelectScreen extends StatefulWidget {
  const PazarLevelSelectScreen({super.key, required this.progressRepository});

  final ProgressRepository progressRepository;

  @override
  State<PazarLevelSelectScreen> createState() => _PazarLevelSelectScreenState();
}

class _PazarLevelSelectScreenState extends State<PazarLevelSelectScreen> {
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
    final numbers = PazarLevelCatalog.levels.map((l) => l.levelNumber).toList();
    final progress = await widget.progressRepository.loadPazarProgress(numbers);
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

  Future<void> _openLevel(PazarLevelDefinition def) async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;
    try {
      await Navigator.of(context).push(
        MaterialPageRoute<bool>(
          builder: (_) => PazarGameScreen(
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
      backgroundColor: const Color(0xFF1A140E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF14532D),
        foregroundColor: KiraathaneTheme.creamText,
        title: const Text(
          'Semt Pazarı (10 Bölüm)',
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
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF14532D).withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF4ADE80)),
                  ),
                  child: const Text(
                    'Her bölüm bir önceki bölümde en az 1 yıldız kazanınca açılır. 6. bölümden itibaren pazarcılar da acıkıp simit ister.',
                    style: TextStyle(
                      fontSize: 12.2,
                      color: Color(0xFFDCFCE7),
                      height: 1.35,
                    ),
                  ),
                ),
                ...List.generate(PazarLevelCatalog.levels.length, (i) {
                  final def = PazarLevelCatalog.levels[i];
                  final prog = i < _progress.length
                      ? _progress[i]
                      : LevelProgress(
                          levelNumber: def.levelNumber,
                          stars: 0,
                          bestScore: 0,
                          unlocked: false,
                        );
                  final playable = prog.unlocked;
                  return Opacity(
                    opacity: playable ? 1.0 : 0.52,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: playable
                            ? const Color(0xFF231910)
                            : const Color(0xFF1E1712).withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: playable
                              ? const Color(0xFF4ADE80)
                              : Colors.white12,
                          width: playable ? 1.5 : 1.0,
                        ),
                      ),
                      child: ListTile(
                        onTap: playable ? () => _openLevel(def) : null,
                        leading: CircleAvatar(
                          backgroundColor: playable
                              ? const Color(0xFF15803D)
                              : Colors.white12,
                          child: playable
                              ? Text(
                                  '${def.levelNumber}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.lock_rounded,
                                  size: 18,
                                  color: Colors.white54,
                                ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                def.name,
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: playable
                                      ? KiraathaneTheme.creamText
                                      : Colors.white54,
                                ),
                              ),
                            ),
                            if (!playable)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white10,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'KİLİTLİ',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white54,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 3),
                            Text(
                              playable
                                  ? def.subtitle
                                  : 'Önceki bölümde en az 1 ★ alınca açılır.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: playable
                                    ? KiraathaneTheme.warmSubtext
                                    : Colors.white38,
                              ),
                            ),
                            if (prog.stars > 0 || prog.bestScore > 0) ...[
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  ...List.generate(
                                    3,
                                    (s) => Icon(
                                      s < prog.stars
                                          ? Icons.star_rounded
                                          : Icons.star_border_rounded,
                                      size: 14,
                                      color: const Color(0xFFFACC15),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'En iyi: ${prog.bestScore}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFFFDE68A),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                        trailing: Icon(
                          playable
                              ? Icons.play_circle_fill_rounded
                              : Icons.lock_rounded,
                          color: playable
                              ? const Color(0xFF4ADE80)
                              : Colors.white24,
                          size: 28,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
    );
  }
}
