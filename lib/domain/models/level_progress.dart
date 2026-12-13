/// Tek bir bölüm için kaydedilen oyuncu ilerlemesi.
class LevelProgress {
  const LevelProgress({
    required this.levelNumber,
    required this.stars,
    required this.bestScore,
    required this.unlocked,
  });

  final int levelNumber;
  final int stars; // 0..3
  final int bestScore;
  final bool unlocked;

  LevelProgress copyWith({int? stars, int? bestScore, bool? unlocked}) {
    return LevelProgress(
      levelNumber: levelNumber,
      stars: stars ?? this.stars,
      bestScore: bestScore ?? this.bestScore,
      unlocked: unlocked ?? this.unlocked,
    );
  }
}
