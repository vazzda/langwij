/// What a round is: how it treats an answer and where its result belongs.
/// It is decided once, when the round starts. The round's shared code reads
/// the rules below by name and never asks which kind it runs.
sealed class RoundKind {
  const RoundKind();

  /// Whether a card answered wrong comes back at the end of the queue.
  bool get asksWrongCardAgain;

  /// Whether a card with the outcome is shown after an answer. A round that
  /// shows none moves straight on to its next card.
  bool get showsAnswerCards;
}

/// Training on the terms of one vocabulary deck.
final class DeckTrainingRound extends RoundKind {
  const DeckTrainingRound({
    required this.deckId,
    required this.deckName,
    required this.termCountOfDeck,
  });

  final String deckId;

  /// The name the deck is shown under where the round's result tells how
  /// far it moved forward.
  final String deckName;

  /// How many terms the deck holds, asked in the round or not.
  final int termCountOfDeck;

  @override
  bool get asksWrongCardAgain => true;

  @override
  bool get showsAnswerCards => true;
}

/// The test of one vocabulary deck: every term of the deck is asked once,
/// and no answer is shown.
final class DeckTestRound extends RoundKind {
  const DeckTestRound({
    required this.deckId,
    required this.termCountOfDeck,
  });

  final String deckId;

  /// How many terms the deck holds.
  final int termCountOfDeck;

  @override
  bool get asksWrongCardAgain => false;

  @override
  bool get showsAnswerCards => false;
}

/// Training on terms drawn from several vocabulary decks.
final class TrainingOverDecksRound extends RoundKind {
  const TrainingOverDecksRound({
    required this.deckIdByTermId,
    required this.termCountByDeckId,
    required this.deckNameByDeckId,
  });

  /// The deck each term of the round's decks belongs to.
  final Map<String, String> deckIdByTermId;

  /// The name each of the round's decks is shown under where the round's
  /// result tells how far it moved forward, in the order of the decks.
  final Map<String, String> deckNameByDeckId;

  /// How many terms each of the round's decks holds.
  final Map<String, int> termCountByDeckId;

  @override
  bool get asksWrongCardAgain => true;

  @override
  bool get showsAnswerCards => true;
}

/// Training on the terms the learner saved to the deck of their own. The
/// round moves no term's study and no deck's practice.
final class SavedTermsRound extends RoundKind {
  const SavedTermsRound();

  @override
  bool get asksWrongCardAgain => true;

  @override
  bool get showsAnswerCards => true;
}

/// A drill of the verb endings of one conjugation group.
final class ConjugationRound extends RoundKind {
  const ConjugationRound({required this.groupId});

  final String groupId;

  /// The id the progress of the group's drill is stored under.
  String get progressId => groupId;

  @override
  bool get asksWrongCardAgain => true;

  @override
  bool get showsAnswerCards => true;
}

/// A drill of the agreement of the adjectives of one group with nouns.
final class AgreementRound extends RoundKind {
  const AgreementRound({required this.adjectiveGroupId});

  static const String _progressIdPrefix = 'agreement:';

  /// The id the progress of the agreement drill of an adjective group is
  /// stored under.
  static String progressIdOfAdjectiveGroup(String adjectiveGroupId) =>
      '$_progressIdPrefix$adjectiveGroupId';

  final String adjectiveGroupId;

  /// The id the progress of this drill is stored under.
  String get progressId => progressIdOfAdjectiveGroup(adjectiveGroupId);

  @override
  bool get asksWrongCardAgain => true;

  @override
  bool get showsAnswerCards => true;
}
