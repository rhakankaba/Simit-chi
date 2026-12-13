import 'package:flutter/material.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/cosmetics.dart';
import '../../../core/theme.dart';

/// Toplanan yıldızlarla açılan simitçi kıyafeti, tepsi ve kıraathane dekoru ekranı.
class CosmeticsScreen extends StatefulWidget {
  const CosmeticsScreen({super.key, required this.progressRepository});

  final ProgressRepository progressRepository;

  @override
  State<CosmeticsScreen> createState() => _CosmeticsScreenState();
}

class _CosmeticsScreenState extends State<CosmeticsScreen> {
  int _totalStars = 0;
  CosmeticLoadout _loadout = CosmeticLoadout.defaultLoadout;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final stars = await widget.progressRepository.getAllChaptersTotalStars();
    final loadout = await widget.progressRepository.loadCosmeticLoadout();
    if (!mounted) return;
    setState(() {
      _totalStars = stars;
      _loadout = loadout;
      _loading = false;
    });
  }

  Future<void> _saveLoadout(CosmeticLoadout next) async {
    setState(() => _loadout = next);
    await widget.progressRepository.saveCosmeticLoadout(next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Kozmetik & Dekor',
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
                  '$_totalStars ★',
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
                _SectionTitle(
                  title: 'Simitçi Kıyafeti',
                  subtitle: 'Bölümlerden yıldız toplayarak yeni yelekler aç',
                ),
                const SizedBox(height: 8),
                ...CosmeticsCatalog.outfits.map((outfit) {
                  final unlocked = _totalStars >= outfit.requiredStars;
                  final selected = _loadout.outfit.id == outfit.id;
                  return _CosmeticTile(
                    title: outfit.name,
                    requiredStars: outfit.requiredStars,
                    swatchColor: outfit.vestColor,
                    unlocked: unlocked,
                    selected: selected,
                    onTap: unlocked
                        ? () => _saveLoadout(
                            CosmeticLoadout(
                              outfit: outfit,
                              tray: _loadout.tray,
                              decor: _loadout.decor,
                            ),
                          )
                        : null,
                  );
                }),
                const SizedBox(height: 18),
                _SectionTitle(
                  title: 'Simit Tepsisi',
                  subtitle: 'Ahşaptan altın tepsiye ustalık yolculuğu',
                ),
                const SizedBox(height: 8),
                ...CosmeticsCatalog.trays.map((tray) {
                  final unlocked = _totalStars >= tray.requiredStars;
                  final selected = _loadout.tray.id == tray.id;
                  return _CosmeticTile(
                    title: tray.name,
                    requiredStars: tray.requiredStars,
                    swatchColor: tray.rimColor,
                    unlocked: unlocked,
                    selected: selected,
                    onTap: unlocked
                        ? () => _saveLoadout(
                            CosmeticLoadout(
                              outfit: _loadout.outfit,
                              tray: tray,
                              decor: _loadout.decor,
                            ),
                          )
                        : null,
                  );
                }),
                const SizedBox(height: 18),
                _SectionTitle(
                  title: 'Kıraathane Dekoru',
                  subtitle:
                      'Kış sobası, yeni tabelalar ve şampiyonluk flamaları',
                ),
                const SizedBox(height: 8),
                ...CosmeticsCatalog.decors.map((decor) {
                  final unlocked = _totalStars >= decor.requiredStars;
                  final selected = _loadout.decor.id == decor.id;
                  return _CosmeticTile(
                    title: decor.name,
                    requiredStars: decor.requiredStars,
                    swatchColor: decor.wallColor,
                    unlocked: unlocked,
                    selected: selected,
                    onTap: unlocked
                        ? () => _saveLoadout(
                            CosmeticLoadout(
                              outfit: _loadout.outfit,
                              tray: _loadout.tray,
                              decor: decor,
                            ),
                          )
                        : null,
                  );
                }),
              ],
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: KiraathaneTheme.creamText,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 12,
            color: KiraathaneTheme.warmSubtext,
          ),
        ),
      ],
    );
  }
}

class _CosmeticTile extends StatelessWidget {
  const _CosmeticTile({
    required this.title,
    required this.requiredStars,
    required this.swatchColor,
    required this.unlocked,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final int requiredStars;
  final Color swatchColor;
  final bool unlocked;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Opacity(
          opacity: unlocked ? 1.0 : 0.55,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: KiraathaneTheme.cardDark,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected
                    ? const Color(0xFF4ADE80)
                    : KiraathaneTheme.cardBorder,
                width: selected ? 2.0 : 1.2,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: swatchColor,
                  child: unlocked
                      ? null
                      : const Icon(
                          Icons.lock_rounded,
                          size: 16,
                          color: Colors.black54,
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: KiraathaneTheme.creamText,
                        ),
                      ),
                      Text(
                        unlocked
                            ? (selected ? 'Seçili' : 'Kullanmak için dokun')
                            : '$requiredStars yıldızla açılır',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: selected
                              ? const Color(0xFF86EFAC)
                              : KiraathaneTheme.warmSubtext,
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF4ADE80),
                  )
                else if (!unlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A2416),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$requiredStars ★',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFBBF24),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
