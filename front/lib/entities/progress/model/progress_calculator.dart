import 'progress_constants.dart';

class ProgressCalculator {
  const ProgressCalculator._();

  static double applyPracticeDecay({
    required double practice,
    required DateTime? lastPracticeDate,
  }) {
    if (lastPracticeDate == null || practice <= 0) return practice;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastDay = DateTime(
      lastPracticeDate.year,
      lastPracticeDate.month,
      lastPracticeDate.day,
    );
    final staleDays = today.difference(lastDay).inDays;

    if (staleDays <= 0) return practice;

    final decay = staleDays * ProgressConstants.practiceDecayPerDay;
    return (practice - decay).clamp(
      ProgressConstants.practiceDecayFloor,
      ProgressConstants.practiceMax.toDouble(),
    );
  }

  /// How much a round raises the practice of one deck: the deck's share of
  /// the round's full raise, by the terms of the deck answered right at the
  /// first try out of all the terms of the round. The decks of one round
  /// thus share one full raise between them, and a round on a single deck
  /// gives that deck the whole of what it earned.
  static double calculateRoundPracticeGain({
    required int correctTermCountOfDeck,
    required int termCountOfRound,
  }) {
    if (termCountOfRound <= 0) return 0.0;
    return ProgressConstants.practiceGainPerRound *
        correctTermCountOfDeck /
        termCountOfRound;
  }
}
