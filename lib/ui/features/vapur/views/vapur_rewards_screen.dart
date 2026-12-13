import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../data/repositories/progress_repository.dart';
import '../../../../domain/models/vapur_models.dart';
import '../../../../domain/models/vapur_rewards.dart';
import '../../../core/theme.dart';

/// Aşama 4: Martı Albümü, İsimli Dost Martı durumu ve 3★ İstanbul Vapur Kartpostalları.
class VapurRewardsScreen extends StatefulWidget {
  const VapurRewardsScreen({
    super.key,
    required this.progressRepository,
    this.initialTab = 0,
  });

  final ProgressRepository progressRepository;
  final int initialTab;

  @override
  State<VapurRewardsScreen> createState() => _VapurRewardsScreenState();
}

class _VapurRewardsScreenState extends State<VapurRewardsScreen> {
  SeagullAlbumProgress _album = const SeagullAlbumProgress(fedCounts: {});
  Set<int> _unlockedPostcards = const {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final album = await widget.progressRepository.loadSeagullAlbum();
    final postcards = await widget.progressRepository
        .getUnlockedPostcardLevels();
    if (!mounted) return;
    setState(() {
      _album = album;
      _unlockedPostcards = postcards;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Scaffold(
        backgroundColor: const Color(0xFF0C192C),
        appBar: AppBar(
          backgroundColor: const Color(0xFF0F2540),
          title: const Text(
            'Vapur Koleksiyonu',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          bottom: TabBar(
            indicatorColor: const Color(0xFFFACC15),
            labelColor: const Color(0xFFFEF08A),
            unselectedLabelColor: const Color(0xFF93C5FD),
            tabs: [
              Tab(
                icon: const Icon(Icons.collections_bookmark_rounded, size: 18),
                text: 'Martı Albümü (${_album.discoveredCount}/5)',
              ),
              Tab(
                icon: const Icon(Icons.photo_library_rounded, size: 18),
                text: 'Kartpostallar (${_unlockedPostcards.length}/10)',
              ),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [_buildSeagullAlbumTab(), _buildPostcardsTab()],
              ),
      ),
    );
  }

  Widget _buildSeagullAlbumTab() {
    final compName = _album.companionName;
    final needed =
        (SeagullAlbumProgress.companionUnlockFedThreshold - _album.totalFed)
            .clamp(0, SeagullAlbumProgress.companionUnlockFedThreshold);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // İsimli Dost Martı Kartı
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF132D4F),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: compName != null
                  ? const Color(0xFFFACC15)
                  : const Color(0xFF334155),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: compName != null
                    ? const Color(0xFF0284C7)
                    : const Color(0xFF1E293B),
                child: Icon(
                  compName != null
                      ? Icons.workspace_premium_rounded
                      : Icons.favorite_border_rounded,
                  color: compName != null
                      ? const Color(0xFFFEF08A)
                      : Colors.white54,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      compName != null
                          ? 'İsimli Dost Martın: $compName'
                          : 'İsimli Dost Martı (Kilitli)',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: KiraathaneTheme.creamText,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      compName != null
                          ? 'Seni vapurda takip eder; bölüm başına 1 kez oltadan kurtarır ya da +150 bonus getirir!'
                          : 'En az 5 martı besleyince sık beslediğin martı seni takip eder ($needed besleme kaldı).',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFFBAE6FD),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // 5 Martı Türü Koleksiyon Kartları
        ...SeagullCatalog.all.map((g) {
          final count = _album.countOf(g.type);
          final unlocked = count > 0;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFF132D4F),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: unlocked ? const Color(0xFF38BDF8) : Colors.white12,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: unlocked
                      ? g.wingTint
                      : const Color(0xFF1E293B),
                  child: Icon(
                    unlocked
                        ? (g.type == SeagullType.reis
                              ? Icons.workspace_premium_rounded
                              : Icons.flutter_dash_rounded)
                        : Icons.help_outline_rounded,
                    color: unlocked ? Colors.white : Colors.white38,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        unlocked ? g.name : '??? (Henüz beslenmedi)',
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: unlocked
                              ? KiraathaneTheme.creamText
                              : Colors.white54,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        unlocked
                            ? g.description
                            : 'Bu martı türüne simit atarak albüme ekle.',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFFBAE6FD),
                        ),
                      ),
                    ],
                  ),
                ),
                if (unlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C192C),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFF38BDF8)),
                    ),
                    child: Text(
                      '$count kez',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFEF08A),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPostcardsTab() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: VapurPostcardCatalog.all.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final card = VapurPostcardCatalog.all[index];
        final unlocked = _unlockedPostcards.contains(card.levelNumber);

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF132D4F),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: unlocked ? const Color(0xFFFACC15) : Colors.white12,
              width: 1.5,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 3 / 2,
                child: unlocked
                    ? _PostcardImage(card: card)
                    : Container(
                        color: const Color(0xFF0B192C),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              size: 32,
                              color: Colors.white38,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              card.locationNote,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Colors.white54,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unlocked
                                ? card.title
                                : 'Kilitli İstanbul Kartpostalı',
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              color: KiraathaneTheme.creamText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            unlocked
                                ? 'Kadıköy–Beşiktaş · Bölüm ${card.levelNumber} (3★ Hatırası)'
                                : card.locationNote,
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: Color(0xFFBAE6FD),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      unlocked
                          ? Icons.verified_rounded
                          : Icons.star_outline_rounded,
                      color: unlocked
                          ? const Color(0xFFFACC15)
                          : Colors.white24,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Kullanıcı `assets/images/postcards/postcard_XX_*.png` dosyalarını ekleyene kadar
/// gösterilen renkli İstanbul kartpostal illüstrasyonu.
class _PostcardFallbackArtwork extends StatelessWidget {
  const _PostcardFallbackArtwork({required this.card});

  final VapurPostcardDefinition card;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [card.skyTop, card.skyBottom],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Deniz tabanı
          Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              heightFactor: 0.36,
              widthFactor: 1.0,
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFF0369A1), Color(0xFF082F49)],
                  ),
                ),
              ),
            ),
          ),
          // Kartpostal pulu & başlığı
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF92400E), width: 1.4),
              ),
              child: Text(
                'İSTANBUL · B${card.levelNumber}',
                style: const TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF78350F),
                ),
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.directions_boat_filled_rounded,
                  size: 40,
                  color: card.accentColor,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xAA0F172A),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    card.title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFEF08A),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Görsel pakette yoksa ağ isteği (404) atmadan doğrudan yedek çizimi gösterir.
class _PostcardImage extends StatelessWidget {
  const _PostcardImage({required this.card});

  final VapurPostcardDefinition card;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AssetManifest>(
      future: AssetManifest.loadFromAssetBundle(rootBundle),
      builder: (context, snap) {
        final manifest = snap.data;
        if (manifest != null &&
            manifest.listAssets().contains(card.assetPath)) {
          return Image.asset(
            card.assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _PostcardFallbackArtwork(card: card),
          );
        }
        return _PostcardFallbackArtwork(card: card);
      },
    );
  }
}
