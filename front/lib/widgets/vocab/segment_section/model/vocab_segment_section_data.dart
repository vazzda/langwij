import '../../deck_card/model/vocab_deck_card_data.dart';
import '../../deck_card/model/vocab_deck_study_phase.dart';
import '../../deck_card/model/vocab_level_data.dart';

/// Display data of one vocabulary segment: its name, its intro, its levels
/// and how much of it the learner has finished.
class VocabSegmentSectionData {
  const VocabSegmentSectionData({
    required this.segmentId,
    required this.name,
    required this.intro,
    required this.levels,
    required this.fullyStudiedTermCount,
  });

  final String segmentId;
  final String name;

  /// A short sample of the speech the words of the segment allow, in the
  /// language the learner speaks; null when that language gives none.
  final String? intro;
  final List<VocabLevelData> levels;

  /// How many terms of the segment are studied to the full, over all its
  /// decks.
  final int fullyStudiedTermCount;

  /// The studied share of the segment, 0 to 100: the mean of the studied
  /// shares of its levels, each level counting equally. 0 for a segment
  /// without levels.
  double get studiedPercent {
    if (levels.isEmpty) return 0.0;
    final studiedPercentSum = levels.fold(
      0.0,
      (sum, level) => sum + level.levelProgress,
    );
    return studiedPercentSum / levels.length;
  }

  /// How many terms the segment holds, over all its decks: the terms that
  /// both chosen languages translate.
  int get termCount =>
      levels.fold(0, (sum, level) => sum + level.totalCardCount);

  int get deckCount => levels.fold(0, (sum, level) => sum + level.decks.length);

  /// The fully studied decks of the segment, in the order the segment lists
  /// them.
  List<VocabDeckCardData> get fullyStudiedDecks => [
        for (final level in levels)
          for (final deck in level.decks)
            if (deck.studyPhase == VocabDeckStudyPhase.training) deck,
      ];

  /// How many decks of the segment are fully studied.
  int get fullyStudiedDeckCount => fullyStudiedDecks.length;

  /// Whether any deck of the segment is begun: studied in part or in full.
  bool get isAnyDeckStarted => levels.any(
        (level) => level.decks.any(
          (deck) => deck.studyPhase != VocabDeckStudyPhase.notStarted,
        ),
      );

  /// The deck the learner studies next: going through the levels in their
  /// order and through each level's decks in theirs, the first deck that is
  /// not fully studied. A deck without terms is passed over, since it cannot
  /// be studied. Null when no such deck is left.
  VocabDeckCardData? get nextDeckToStudy {
    for (final level in levels) {
      for (final deck in level.decks) {
        final isFullyStudied = deck.studyPhase == VocabDeckStudyPhase.training;
        if (!isFullyStudied && deck.cardCount > 0) return deck;
      }
    }
    return null;
  }

  int get levelCount => levels.length;

  /// How many levels of the segment have every deck fully studied.
  int get fullyStudiedLevelCount =>
      levels.where((level) => level.isEveryDeckFullyStudied).length;
}
