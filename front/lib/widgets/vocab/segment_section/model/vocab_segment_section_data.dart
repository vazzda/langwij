import '../../deck_card/model/vocab_deck_card_data.dart';
import '../../deck_card/model/vocab_deck_study_phase.dart';

/// Display data of one vocabulary segment: its name, its intro, its decks
/// and how much of it the learner has finished.
class VocabSegmentSectionData {
  const VocabSegmentSectionData({
    required this.segmentId,
    required this.name,
    required this.intro,
    required this.decks,
    required this.fullyStudiedTermCount,
  });

  final String segmentId;
  final String name;

  /// A short sample of the speech the words of the segment allow, in the
  /// language the learner speaks; null when that language gives none.
  final String? intro;

  /// The decks of the segment, in the order the segment lists them.
  final List<VocabDeckCardData> decks;

  /// How many terms of the segment are studied to the full, over all its
  /// decks.
  final int fullyStudiedTermCount;

  /// The studied share of the segment, 0 to 100: the mean of the studied
  /// shares of its decks, each deck counting equally. 0 for a segment
  /// without decks.
  double get studiedPercent {
    if (decks.isEmpty) return 0.0;
    final studiedPercentSum = decks.fold(
      0.0,
      (sum, deck) => sum + (deck.progress?.totalProgress ?? 0.0),
    );
    return studiedPercentSum / decks.length;
  }

  /// How many terms the segment holds, over all its decks: the terms that
  /// both chosen languages translate.
  int get termCount => decks.fold(0, (sum, deck) => sum + deck.cardCount);

  int get deckCount => decks.length;

  /// The fully studied decks of the segment, in the order the segment lists
  /// them.
  List<VocabDeckCardData> get fullyStudiedDecks => [
        for (final deck in decks)
          if (deck.studyPhase == VocabDeckStudyPhase.training) deck,
      ];

  /// How many decks of the segment are fully studied.
  int get fullyStudiedDeckCount => fullyStudiedDecks.length;

  /// Whether any deck of the segment is begun: studied in part or in full.
  bool get isAnyDeckStarted => decks.any(
        (deck) => deck.studyPhase != VocabDeckStudyPhase.notStarted,
      );

  /// The deck the learner studies next: going through the decks in their
  /// order, the first deck that is not fully studied. A deck without terms
  /// is passed over, since it cannot be studied. Null when no such deck is
  /// left.
  VocabDeckCardData? get nextDeckToStudy {
    for (final deck in decks) {
      final isFullyStudied = deck.studyPhase == VocabDeckStudyPhase.training;
      if (!isFullyStudied && deck.cardCount > 0) return deck;
    }
    return null;
  }
}
