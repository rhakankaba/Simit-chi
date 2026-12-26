import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../data/repositories/daily_wheel_repository.dart';
import '../../data/services/rewarded_ad_service.dart';
import '../../domain/models/daily_wheel_models.dart';

/// Tek bir çark dilimi (etiket + renk).
class WheelSlice {
  const WheelSlice({required this.label, required this.color});
  final String label;
  final Color color;
}

/// Vektörel, yumuşatmalı, altın çerçeveli dönen çark widget'ı.
class SpinningWheelWidget extends StatelessWidget {
  const SpinningWheelWidget({
    super.key,
    required this.slices,
    required this.rotationRadians,
    required this.hubLabel,
    this.size = 246,
  });

  final List<WheelSlice> slices;
  final double rotationRadians;
  final String hubLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size + 16,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 12,
            child: Transform.rotate(
              angle: rotationRadians,
              child: CustomPaint(
                size: Size.square(size),
                painter: _WheelPainter(slices: slices, hubLabel: hubLabel),
              ),
            ),
          ),
          // Üstteki sabit kırmızı-altın ibre (kazanan dilimi gösterir)
          Positioned(
            top: 0,
            child: CustomPaint(
              size: const Size(30, 30),
              painter: _PointerPainter(),
            ),
          ),
        ],
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter({required this.slices, required this.hubLabel});

  final List<WheelSlice> slices;
  final String hubLabel;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final center = Offset(cx, cy);
    final outerR = size.width / 2;
    final wheelR = outerR - 11;

    // Dış gölge ve altın çerçeve
    canvas.drawCircle(center, outerR, Paint()..color = const Color(0xFFD97706));
    canvas.drawCircle(
      center,
      outerR - 1.5,
      Paint()
        ..color = const Color(0xFFFEF08A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(
      center,
      wheelR + 2,
      Paint()..color = const Color(0xFF2C180A),
    );

    final n = slices.length;
    final sweep = (2 * pi) / n;
    final startOffset = -pi / 2 - sweep / 2;
    final rect = Rect.fromCircle(center: center, radius: wheelR);

    for (var i = 0; i < n; i++) {
      final a0 = startOffset + i * sweep;
      canvas.drawArc(rect, a0, sweep, true, Paint()..color = slices[i].color);
      canvas.drawArc(
        rect,
        a0,
        sweep,
        true,
        Paint()
          ..color = const Color(0xE8FFF8DC)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }

    // Çerçeve ışıkları
    final bulbCount = n * 2;
    for (var i = 0; i < bulbCount; i++) {
      final ang = (2 * pi / bulbCount) * i;
      final bx = cx + cos(ang) * (outerR - 5.5);
      final by = cy + sin(ang) * (outerR - 5.5);
      canvas.drawCircle(
        Offset(bx, by),
        2.6,
        Paint()
          ..color = i.isEven
              ? const Color(0xFFFEF08A)
              : const Color(0xF0FFFFFF),
      );
    }

    // Dilim etiketleri (30 dilimli numaralı çark için dış kenara hizalanır!)
    final fontSize = n >= 20 ? 8.2 : (n >= 8 ? 9.5 : 11.5);
    final labelDistFactor = n >= 20 ? 0.79 : 0.62;
    for (var i = 0; i < n; i++) {
      final mid = startOffset + (i + 0.5) * sweep;
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(mid);
      final tp = TextPainter(
        text: TextSpan(
          text: slices[i].label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            height: 1.05,
            shadows: const [
              Shadow(
                color: Colors.black87,
                blurRadius: 3,
                offset: Offset(0, 1),
              ),
            ],
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: wheelR * 0.56);
      final dist = wheelR * labelDistFactor;
      tp.paint(canvas, Offset(dist - tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // Merkez susam göbeği
    final hubR = outerR * 0.22;
    canvas.drawCircle(
      center,
      hubR + 3,
      Paint()..color = const Color(0xFF78350F),
    );
    canvas.drawCircle(center, hubR, Paint()..color = const Color(0xFFF59E0B));
    canvas.drawCircle(
      center,
      hubR,
      Paint()
        ..color = const Color(0xFFFEF3C7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    final hubTp = TextPainter(
      text: TextSpan(
        text: hubLabel,
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w900,
          color: Color(0xFF2C1204),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    hubTp.paint(
      canvas,
      Offset(cx - hubTp.width / 2, cy - hubTp.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _WheelPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.hubLabel != hubLabel;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(2, 2)
      ..lineTo(size.width - 2, 2)
      ..close();
    canvas.drawPath(path, Paint()..color = const Color(0xFFEF4444));
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFFEF08A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawCircle(
      Offset(size.width / 2, 9),
      3.5,
      Paint()..color = const Color(0xFFFEF08A),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Açık mekân bilgisi (Görev Çarkı dilimleri için).
class UnlockedChapterEntry {
  const UnlockedChapterEntry({
    required this.slug,
    required this.name,
    required this.wheelLabel,
    required this.color,
  });

  final String slug;
  final String name;
  final String wheelLabel;
  final Color color;
}

/// 1. ÇARK: 30 Görevli (1..30 Numaralı) Günün Görev Çarkı (Ücretsiz).
/// Tamamlanan her görev ertesi gün çarktan çıkar; 30/30 tamamlanınca yeni ay başlar!
class DailyQuestWheelDialog extends StatefulWidget {
  const DailyQuestWheelDialog({
    super.key,
    required this.unlockedChapters,
    required this.repository,
    this.completedQuestIds = const <int>{},
  });

  final List<UnlockedChapterEntry> unlockedChapters;
  final DailyWheelRepository repository;
  final Set<int> completedQuestIds;

  @override
  State<DailyQuestWheelDialog> createState() => _DailyQuestWheelDialogState();
}

class _DailyQuestWheelDialogState extends State<DailyQuestWheelDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final List<DailyWheelQuestTemplate> _availableQuests;
  late final List<WheelSlice> _slices;

  final Random _rng = Random();
  double _targetRotation = 0.0;
  bool _spinning = false;
  bool _spun = false;
  UnlockedChapterEntry? _wonChapter;
  DailyWheelQuestTemplate? _wonQuest;

  static const _wheelPalette = [
    Color(0xFFD97706),
    Color(0xFF0D9488),
    Color(0xFF0284C7),
    Color(0xFF16A34A),
    Color(0xFFE11D48),
    Color(0xFF7C3AED),
    Color(0xFFEA580C),
    Color(0xFF0891B2),
    Color(0xFF65A30D),
    Color(0xFFCA8A04),
  ];

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    final rem = DailyWheelCatalog.quests
        .where((q) => !widget.completedQuestIds.contains(q.id))
        .toList();
    _availableQuests = rem.isEmpty ? DailyWheelCatalog.quests : rem;
    // Çarkta kalan tüm görevler 1..30 numaralı renkli dilimler halinde döner!
    _slices = [
      for (var i = 0; i < _availableQuests.length; i++)
        WheelSlice(
          label: '${_availableQuests[i].id + 1}',
          color: _wheelPalette[i % _wheelPalette.length],
        ),
    ];
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _spin() async {
    if (_spinning || _spun) return;
    final winIndex = _rng.nextInt(_slices.length);
    final sweep = (2 * pi) / _slices.length;
    _targetRotation = 5 * 2 * pi - winIndex * sweep;

    setState(() => _spinning = true);
    _anim.reset();
    await _anim.forward();
    if (!mounted) return;

    final quest = _availableQuests[winIndex];
    final chapter = quest.kind == DailyWheelQuestKind.endlessScore
        ? widget.unlockedChapters.first
        : widget.unlockedChapters[_rng.nextInt(widget.unlockedChapters.length)];

    _wonQuest = quest;
    _wonChapter = chapter;

    setState(() {
      _spinning = false;
      _spun = true;
    });
  }

  Future<void> _acceptQuest() async {
    final chapter = _wonChapter;
    final quest = _wonQuest;
    if (chapter == null || quest == null) return;
    final state = await widget.repository.startDailyQuest(
      chapterSlug: chapter.slug,
      chapterName: chapter.name,
      questId: quest.id,
    );
    if (!mounted) return;
    Navigator.of(context).pop(state);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1E120A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFFF59E0B), width: 2.0),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '1. ÇARK · GÜNÜN GÖREV ÇARKI',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF241004),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Günün Görevini Çevir!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFFFBEB),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Kalan Görev: ${_availableQuests.length} / 30 · Bitirdiğin görev ertesi gün çarktan çıkar!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.2, color: Color(0xFFFDE68A)),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0x33F59E0B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0x99FBBF24)),
              ),
              child: const Text(
                '🏆 30/30 Büyük Ödül: Efsane Rozeti + 3 Gün VIP + 5B Altın Vardiya',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10.8,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFFEF08A),
                ),
              ),
            ),
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: _anim,
              builder: (_, _) {
                final curved = Curves.easeOutCubic.transform(_anim.value);
                return SpinningWheelWidget(
                  slices: _slices,
                  rotationRadians: _targetRotation * curved,
                  hubLabel: 'ÇEVİR',
                );
              },
            ),
            const SizedBox(height: 14),
            if (!_spun) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('spin_daily_quest_wheel_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: const Color(0xFF241004),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _spinning ? null : _spin,
                  icon: const Icon(Icons.casino_rounded),
                  label: Text(
                    _spinning ? 'Çark Dönüyor...' : 'Çarkı Çevir!',
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _spinning ? null : () => Navigator.of(context).pop(),
                child: const Text(
                  'Daha Sonra',
                  style: TextStyle(color: Color(0xFFD6C3AA)),
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF142426),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF2DD4BF),
                    width: 1.8,
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D9488),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _wonQuest!.kind == DailyWheelQuestKind.endlessScore
                            ? 'GÖREV #${_wonQuest!.id + 1} · SONSUZ MOD'
                            : 'GÖREV #${_wonQuest!.id + 1} · ${_wonChapter!.name.toUpperCase()}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _wonQuest!.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFFFFBEB),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _wonQuest!.kind == DailyWheelQuestKind.endlessScore
                          ? 'Kıraathane Sonsuz Mod\'da: ${_wonQuest!.description}'
                          : '${_wonChapter!.name} içindeki herhangi bir kısımda: ${_wonQuest!.description}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFFCCFBF1),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x38F59E0B),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xBBF59E0B)),
                      ),
                      child: const Text(
                        'Ödül: 10 Dilimli Hediye Çarkı Hakkı + Günlük Seri',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFFEF08A),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('accept_daily_quest_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _acceptQuest,
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text(
                    'Tamam, Göreve Başla!',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 2. ÇARK: 10 Dilimli Hediye Çarkı (Ödüllü Reklam izleyince döner ve hediyeyi verir).
class DailyGiftWheelDialog extends StatefulWidget {
  const DailyGiftWheelDialog({
    super.key,
    required this.repository,
    required this.adController,
  });

  final DailyWheelRepository repository;
  final RewardedAdController adController;

  @override
  State<DailyGiftWheelDialog> createState() => _DailyGiftWheelDialogState();
}

class _DailyGiftWheelDialogState extends State<DailyGiftWheelDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final List<WheelSlice> _slices;
  final Random _rng = Random();

  double _targetRotation = 0.0;
  bool _loadingAd = false;
  bool _spinning = false;
  DailyWheelGiftDefinition? _wonGift;
  DailyWheelState? _updatedState;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    );
    _slices = [
      for (final g in DailyWheelCatalog.gifts)
        WheelSlice(label: g.wheelLabel, color: g.color),
    ];
    unawaited(widget.adController.preload());
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Future<void> _watchAdAndSpin() async {
    if (_loadingAd || _spinning || _wonGift != null) return;
    setState(() => _loadingAd = true);

    var earned = false;
    try {
      if (widget.adController.isSupported) {
        earned = await widget.adController.showRewardedExtraLifeAd();
      } else {
        // Masaüstü / test ortamında (AdMob desteklenmiyorsa) güvenli test akışı.
        earned = true;
      }
    } catch (_) {
      earned = false;
    }

    if (!mounted) return;
    setState(() => _loadingAd = false);

    if (!earned) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Ödül için reklamı sonuna kadar izlemen gerekiyor, tekrar dene!',
          ),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Reklam tamamlandı — şimdi 10 dilimli Hediye Çarkı döner!
    final winIndex = _rng.nextInt(DailyWheelCatalog.gifts.length);
    final sweep = (2 * pi) / _slices.length;
    _targetRotation = 5 * 2 * pi - winIndex * sweep;

    setState(() => _spinning = true);
    _anim.reset();
    await _anim.forward();
    if (!mounted) return;

    final gift = DailyWheelCatalog.gifts[winIndex];
    final nextState = await widget.repository.claimGiftReward(
      giftType: gift.type,
    );
    if (!mounted) return;
    setState(() {
      _spinning = false;
      _wonGift = gift;
      _updatedState = nextState;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF0F172A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: Color(0xFF10B981), width: 2.0),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '2. ÇARK · 10 DİLİMLİ HEDİYE ÇARKI',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _wonGift == null ? 'Görev Tamamlandı!' : 'Tebrikler!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFEF08A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _wonGift == null
                  ? '10 gerçek güçlendirmeden biri seni bekliyor!'
                  : 'Güçlendirmen bir sonraki bölümünde otomatik aktif olacak!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12.5, color: Color(0xFFD1FAE5)),
            ),
            const SizedBox(height: 12),
            AnimatedBuilder(
              animation: _anim,
              builder: (_, _) {
                final curved = Curves.easeOutCubic.transform(_anim.value);
                return SpinningWheelWidget(
                  slices: _slices,
                  rotationRadians: _targetRotation * curved,
                  hubLabel: 'HEDİYE',
                );
              },
            ),
            const SizedBox(height: 14),
            if (_wonGift == null) ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  key: const Key('watch_ad_spin_gift_wheel_button'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF16A34A),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: (_loadingAd || _spinning) ? null : _watchAdAndSpin,
                  icon: (_loadingAd || _spinning)
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.ondemand_video_rounded),
                  label: Text(
                    _loadingAd
                        ? 'Reklam Yükleniyor...'
                        : (_spinning
                              ? 'Hediye Çarkı Dönüyor...'
                              : 'Reklam İzle · Hediye Çarkını Çevir!'),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: (_loadingAd || _spinning)
                    ? null
                    : () => Navigator.of(context).pop(),
                child: const Text(
                  'Şimdi Değil',
                  style: TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF064E3B),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF34D399),
                    width: 1.8,
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'KAZANDIĞIN HEDİYE',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        color: Color(0xFF6EE7B7),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _wonGift!.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _wonGift!.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFFECFDF5),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: const Color(0xFF241004),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(_updatedState),
                  child: const Text(
                    'Harika, Devam Et!',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Ana Menüdeki 4 durumlu kompakt Günlük Çark Kartı.
class DailyWheelHomeCard extends StatelessWidget {
  const DailyWheelHomeCard({
    super.key,
    required this.state,
    required this.onSpinQuestWheel,
    required this.onOpenGiftWheel,
    required this.onJumpToChapter,
  });

  final DailyWheelState state;
  final VoidCallback onSpinQuestWheel;
  final VoidCallback onOpenGiftWheel;
  final ValueChanged<String> onJumpToChapter;

  @override
  Widget build(BuildContext context) {
    final card = switch (state.phase) {
      DailyWheelPhase.notSpun => _buildNotSpunCard(),
      DailyWheelPhase.active => _buildActiveCard(),
      DailyWheelPhase.completedAwaitingGift => _buildGiftReadyCard(),
      DailyWheelPhase.claimed => _buildClaimedCard(),
    };
    if (!state.hasLegendBadge && !state.isVipAdFree) {
      return card;
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildLegendVipBadges(),
        const SizedBox(height: 6),
        card,
      ],
    );
  }

  Widget _buildLegendVipBadges() {
    final vipHours = state.vipRemainingHoursAt();
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        if (state.hasLegendBadge)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD97706), Color(0xFFFACC15)],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFFEF9C3), width: 1.2),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.workspace_premium_rounded,
                  size: 13,
                  color: Color(0xFF241004),
                ),
                SizedBox(width: 4),
                Text(
                  '30 Gün Efsanesi',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF241004),
                  ),
                ),
              ],
            ),
          ),
        if (state.isVipAdFree && vipHours > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF5EEAD4), width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.bolt_rounded,
                  size: 13,
                  color: Color(0xFFFEF08A),
                ),
                const SizedBox(width: 3),
                Text(
                  'VIP Reklamsız ($vipHours sa)',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildNotSpunCard() {
    return InkWell(
      key: const Key('daily_wheel_home_card'),
      onTap: onSpinQuestWheel,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF38220C),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFBBF24), width: 1.8),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFF59E0B),
                border: Border.all(color: const Color(0xFFFEF08A), width: 2),
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.casino_rounded,
                color: Color(0xFF2C1204),
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Günün Görev Çarkı Hazır!',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFEF08A),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Çevir, bugünün mekânı ve görevi gelsin',
                    style: TextStyle(fontSize: 11.2, color: Color(0xFFFEF3C7)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Çevir →',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF241004),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveCard() {
    final q = state.quest;
    return Container(
      key: const Key('daily_wheel_home_card'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF162226),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF2DD4BF), width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  q.kind == DailyWheelQuestKind.endlessScore
                      ? 'SONSUZ MOD · GÜNÜN GÖREVİ'
                      : '${state.chapterName.toUpperCase()} · GÜNÜN GÖREVİ',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                    color: Color(0xFF5EEAD4),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  q.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFFF8FAFC),
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: state.ratio,
                    minHeight: 8,
                    backgroundColor: const Color(0xFF0F172A),
                    valueColor: const AlwaysStoppedAnimation(Color(0xFF2DD4BF)),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'İlerleme: ${state.progress} / ${q.target}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFCCFBF1),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0D9488),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => onJumpToChapter(state.chapterSlug),
            child: const Text(
              'Oyna →',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGiftReadyCard() {
    return InkWell(
      key: const Key('daily_wheel_home_card'),
      onTap: onOpenGiftWheel,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: const Color(0xFF08402E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF4ADE80), width: 1.8),
        ),
        child: Row(
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'GÖREV TAMAMLANDI!',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF86EFAC),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Hediye Çarkın Açıldı!',
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFFFFFBEB),
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '10 gerçek güçlendirmeden birini kap',
                    style: TextStyle(fontSize: 11, color: Color(0xFFD1FAE5)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Hediye Çarkı →',
                style: TextStyle(
                  fontSize: 11.8,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClaimedCard() {
    final perk = state.activePerk;
    final perkText = perk != null && perk.isActive
        ? '${DailyWheelCatalog.giftByType(perk.type).title} (${perk.remainingLevels}B)'
        : 'Yarın yeni çark hazır!';
    return Container(
      key: const Key('daily_wheel_home_card'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1812),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x8894A3B8), width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: Color(0xFF4ADE80),
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Bugünün Görevi Tamam  ·  ${state.streakDays} Gün Seri',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF86EFAC),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'Aktif Güç: $perkText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.2,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFFEF08A),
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
