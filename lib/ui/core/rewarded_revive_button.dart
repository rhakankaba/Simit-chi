import 'package:flutter/material.dart';

import '../../data/services/rewarded_ad_service.dart';

/// Kıraathane, Vapur, Semt Pazarı ve Türk Hamamı yenilgi ekranlarında kullanılan
/// ortak "Reklam İzle · +1 Hak" butonu (bölüm başına en fazla 1 kez).
/// Final (Anıtkabir) bölümünde kesinlikle kullanılmaz.
class RewardedReviveButton extends StatefulWidget {
  const RewardedReviveButton({
    super.key,
    required this.adController,
    required this.onReviveGranted,
    this.label = 'Reklam İzle · +1 Hak',
  });

  final RewardedAdController adController;
  final VoidCallback onReviveGranted;
  final String label;

  @override
  State<RewardedReviveButton> createState() => _RewardedReviveButtonState();
}

class _RewardedReviveButtonState extends State<RewardedReviveButton> {
  bool _loading = false;

  Future<void> _handlePressed() async {
    if (_loading) return;
    setState(() => _loading = true);
    var earned = false;
    try {
      earned = await widget.adController.showRewardedExtraLifeAd();
    } catch (_) {
      earned = false;
    }
    if (!mounted) return;
    setState(() => _loading = false);
    if (earned) {
      widget.onReviveGranted();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reklam şu an yüklenemedi, birazdan tekrar dene.'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        key: const Key('rewarded_revive_button'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF15803D),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: _loading ? null : _handlePressed,
        icon: _loading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.ondemand_video_rounded, size: 18),
        label: Text(
          _loading ? 'Reklam yükleniyor...' : widget.label,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
