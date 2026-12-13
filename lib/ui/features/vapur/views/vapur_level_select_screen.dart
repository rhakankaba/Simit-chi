import 'package:flutter/material.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../data/vapur_level_catalog.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../../domain/models/level_progress.dart';
import '../../../../domain/models/vapur_models.dart';
import '../../../core/theme.dart';
import 'vapur_game_screen.dart';
import 'vapur_rewards_screen.dart';

/// Kadıköy–Beşiktaş vapur hattının 10 bölümlük seçim ekranı.
class VapurLevelSelectScreen extends StatefulWidget {
  const VapurLevelSelectScreen({super.key, required this.progressRepository});

  final ProgressRepository progressRepository;

  @override
  State<VapurLevelSelectScreen> createState() => _VapurLevelSelectScreenState();
}

class _VapurLevelSelectScreenState extends State<VapurLevelSelectScreen> {
  List<LevelProgress> _progress = const [];
  List<LevelProgress> _specialProgress = const [];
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
    final numbers = VapurLevelCatalog.levels.map((l) => l.levelNumber).toList();
    final specialNums = VapurLevelCatalog.specialWeatherLevels
        .map((l) => l.levelNumber)
        .toList();
    final progress = await widget.progressRepository.loadVapurProgress(numbers);
    final specialProg = await widget.progressRepository.loadVapurProgress(
      specialNums,
    );
    final aimAssist = await widget.progressRepository.getAimAssist();
    final soundEnabled = await widget.progressRepository.getSoundEnabled();
    final loadout = await widget.progressRepository.loadCosmeticLoadout();
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _specialProgress = specialProg;
      _aimAssist = aimAssist;
      _soundEnabled = soundEnabled;
      _loadout = loadout;
      _loading = false;
    });
  }

  Future<void> _openLevel(int levelNumber) async {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;
    try {
      final def = VapurLevelCatalog.byNumber(levelNumber);
      await Navigator.of(context).push(
        MaterialPageRoute<bool>(
          builder: (_) => VapurGameScreen(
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

  void _showSeagullGuide() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F2540),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Boğaz Martıları Rehberi',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: KiraathaneTheme.creamText,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Her martının hızı, sabrı ve puanı farklıdır. Hedef gölgesini takip et!',
                  style: TextStyle(fontSize: 12.5, color: Color(0xFFBAE6FD)),
                ),
                const SizedBox(height: 12),
                ...SeagullCatalog.all.map((g) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF132D4F),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF1E4976)),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: g.wingTint,
                          child: Icon(
                            g.type == SeagullType.reis
                                ? Icons.workspace_premium_rounded
                                : Icons.flutter_dash_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                g.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: KiraathaneTheme.creamText,
                                ),
                              ),
                              Text(
                                g.description,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFFBAE6FD),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '+${g.basePoints} p',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFFBBF24),
                              ),
                            ),
                            Text(
                              g.simitsRequired > 1
                                  ? '${g.simitsRequired} simit'
                                  : '~${g.patienceSeconds.toStringAsFixed(0)} sn',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  List<String> _levelTags(VapurLevelDefinition level) {
    final tags = <String>[];
    if (level.hasRivalCouple) tags.add('Rakip Çift');
    if (level.hasFishingRod) tags.add('Olta');
    if (level.hasVisibilityHazard) tags.add('Sis/Köprü');
    if (level.hasPassingFerry) tags.add('Karşı Vapur');
    if (level.windStrength > 0) tags.add('Poyraz');
    if (level.boatSwayStrength > 0) tags.add('Sallantı');
    if (level.isSunset) tags.add('Gün Batımı');
    if (level.allowedSeagulls.any((g) => g.type == SeagullType.reis)) {
      tags.add('Reis Finali');
    }
    return tags;
  }

  @override
  Widget build(BuildContext context) {
    final totalStars = _progress.fold<int>(0, (sum, p) => sum + p.stars);

    return Scaffold(
      backgroundColor: const Color(0xFF0C192C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F2540),
        title: const Text(
          'Kadıköy–Beşiktaş Vapuru',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Albüm & Kartpostallar',
            icon: const Icon(
              Icons.photo_library_rounded,
              color: Color(0xFFFDE047),
            ),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => VapurRewardsScreen(
                    progressRepository: widget.progressRepository,
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Martı Rehberi',
            icon: const Icon(
              Icons.help_outline_rounded,
              color: Color(0xFFBAE6FD),
            ),
            onPressed: _showSeagullGuide,
          ),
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
                  '$totalStars / 30',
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
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (
                  var index = 0;
                  index < VapurLevelCatalog.levels.length;
                  index++
                ) ...[
                  _buildLevelTile(
                    level: VapurLevelCatalog.levels[index],
                    prog: _progress[index],
                    playable: _progress[index].unlocked,
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                const Row(
                  children: [
                    Icon(
                      Icons.cloud_rounded,
                      color: Color(0xFF93C5FD),
                      size: 18,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Özel Hava Bölümleri (İsteğe Bağlı)',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFBAE6FD),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                for (
                  var i = 0;
                  i < VapurLevelCatalog.specialWeatherLevels.length;
                  i++
                ) ...[
                  _buildLevelTile(
                    level: VapurLevelCatalog.specialWeatherLevels[i],
                    prog: _specialProgress[i],
                    playable: true,
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
    );
  }

  Widget _buildLevelTile({
    required VapurLevelDefinition level,
    required LevelProgress prog,
    required bool playable,
  }) {
    final tags = _levelTags(level);
    final isRain = level.weather == VapurWeather.rain;
    final isSnow = level.weather == VapurWeather.snow;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: playable ? () => _openLevel(level.levelNumber) : null,
      child: Opacity(
        opacity: playable ? 1.0 : 0.48,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: level.isSpecialOptional
                ? const Color(0xFF172554)
                : const Color(0xFF132D4F),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: playable
                  ? (isSnow
                        ? const Color(0xFFE0F2FE)
                        : (isRain
                              ? const Color(0xFF60A5FA)
                              : (level.isSunset
                                    ? const Color(0xFFFB923C)
                                    : const Color(0xFF38BDF8))))
                  : Colors.white12,
              width: 1.4,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: playable
                      ? (isSnow
                            ? const Color(0xFF38BDF8)
                            : (isRain
                                  ? const Color(0xFF2563EB)
                                  : (level.isSunset
                                        ? const Color(0xFFEA580C)
                                        : const Color(0xFF0284C7))))
                      : const Color(0xFF1E3A5F),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: !playable
                    ? const Icon(
                        Icons.lock_rounded,
                        color: Colors.white54,
                        size: 20,
                      )
                    : (isRain
                          ? const Icon(
                              Icons.water_drop_rounded,
                              color: Colors.white,
                              size: 22,
                            )
                          : (isSnow
                                ? const Icon(
                                    Icons.ac_unit_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  )
                                : Text(
                                    '${level.levelNumber}',
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ))),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      level.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: KiraathaneTheme.creamText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      level.subtitle,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFBAE6FD),
                      ),
                    ),
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 5,
                        runSpacing: 4,
                        children: tags.map((t) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0C192C),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFF38BDF8)
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              t,
                              style: const TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFFFEF08A),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            prog.bestScore > 0
                                ? '${level.shiftDurationSeconds.round()} sn · Rekor: ${prog.bestScore}'
                                : '${level.shiftDurationSeconds.round()} sn',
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
  }
}
