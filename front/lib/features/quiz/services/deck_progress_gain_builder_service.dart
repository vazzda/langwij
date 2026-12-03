import 'package:langwij/entities/progress/progress.dart';

import '../model/deck_progress_gain.dart';

/// Tells how far a deck moved forward in a round from its progress before
/// the round and after it.
class DeckProgressGainBuilderService {
  const DeckProgressGainBuilderService._();

  /// The fewest whole points a share must rise by to count as a gain.
  static const int _smallestGainedPercent = 1;

  /// The gain of the deck named [deckName] between its progress [before] a
  /// round answered in [mode] and [after] it; null when there is nothing to
  /// show for the deck.
  ///
  /// The share is the one the deck stood at before the round: the studied
  /// share of a deck that was being studied, the practice share of a fully
  /// studied one. A share that did not rise by a whole point gives no gain,
  /// with one exception: a deck studied by picking whose share did not
  /// move at all is told apart, as held at the limit of picking.
  static DeckProgressGain? buildGainOrNull({
    required String deckName,
    required DeckProgress before,
    required DeckProgress after,
    required QuizMode mode,
  }) {
    final wasFullyStudied = before.progress >= ProgressConstants.coverageMax;
    if (wasFullyStudied) {
      return _buildPracticeShareGainOrNull(deckName, before, after);
    }
    if (_isStudiedShareHeldAtPickLimit(before, after, mode)) {
      return StudiedShareHeldAtPickLimit(
        deckName: deckName,
        endPercent: after.progress,
      );
    }
    return _buildStudiedShareGainOrNull(deckName, before, after);
  }

  /// A round of picking lifts every term that stands below the limit of
  /// picking. So a studied share that such a round did not move tells that
  /// every term the round asked stood at that limit already.
  static bool _isStudiedShareHeldAtPickLimit(
    DeckProgress before,
    DeckProgress after,
    QuizMode mode,
  ) {
    final isAnsweredByPicking = switch (mode) {
      QuizMode.targetShown || QuizMode.nativeShown => true,
      QuizMode.write => false,
    };
    return isAnsweredByPicking && after.progress == before.progress;
  }

  static StudiedShareGain? _buildStudiedShareGainOrNull(
    String deckName,
    DeckProgress before,
    DeckProgress after,
  ) {
    final gainedPercent = (after.progress - before.progress).round();
    if (gainedPercent < _smallestGainedPercent) return null;

    return StudiedShareGain(
      deckName: deckName,
      endPercent: after.progress,
      gainedPercent: gainedPercent,
    );
  }

  /// A round that finishes the practice stores the share as empty again and
  /// one more finished practice. The gain then ends at the full share, and
  /// what was missing to it is what the round added.
  static PracticeShareGain? _buildPracticeShareGainOrNull(
    String deckName,
    DeckProgress before,
    DeckProgress after,
  ) {
    final hasFinishedPractice = after.mastery > before.mastery;
    final endPercent = hasFinishedPractice
        ? ProgressConstants.practiceMax.toDouble()
        : after.practice;
    final gainedPercent = (endPercent - before.practice).round();
    if (gainedPercent < _smallestGainedPercent) return null;

    return PracticeShareGain(
      deckName: deckName,
      endPercent: endPercent,
      gainedPercent: gainedPercent,
      finishedPracticeCount: after.mastery,
    );
  }
}
