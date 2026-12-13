/// Günlük görev türleri.
enum DailyQuestType { serveSimits, hitCayci, reachCombo, completeShift }

/// Tarih bazlı belirlenen günlük kıraathane görevi ve ilerlemesi.
class DailyQuest {
  const DailyQuest({
    required this.dateKey,
    required this.type,
    required this.title,
    required this.target,
    required this.progress,
  });

  final String dateKey;
  final DailyQuestType type;
  final String title;
  final int target;
  final int progress;

  bool get isCompleted => progress >= target;

  double get ratio => target > 0 ? (progress / target).clamp(0.0, 1.0) : 1.0;

  DailyQuest copyWith({int? progress}) {
    return DailyQuest(
      dateKey: dateKey,
      type: type,
      title: title,
      target: target,
      progress: progress ?? this.progress,
    );
  }

  /// Verilen tarihe göre deterministik günlük görev üretir.
  static DailyQuest forDate(DateTime date, {int progress = 0}) {
    final key =
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final daySeed = date.year * 372 + date.month * 31 + date.day;
    final idx = daySeed % 4;
    return switch (idx) {
      0 => DailyQuest(
        dateKey: key,
        type: DailyQuestType.serveSimits,
        title: 'Bugün 15 simit yetiştir',
        target: 15,
        progress: progress,
      ),
      1 => DailyQuest(
        dateKey: key,
        type: DailyQuestType.hitCayci,
        title: 'Hareketli Çaycı\'ya 2 kez simit at',
        target: 2,
        progress: progress,
      ),
      2 => DailyQuest(
        dateKey: key,
        type: DailyQuestType.reachCombo,
        title: 'Tek seferde 5x çıtır seri yap',
        target: 5,
        progress: progress,
      ),
      _ => DailyQuest(
        dateKey: key,
        type: DailyQuestType.completeShift,
        title: '1 kıraathane vardiyasını tamamla',
        target: 1,
        progress: progress,
      ),
    };
  }
}
