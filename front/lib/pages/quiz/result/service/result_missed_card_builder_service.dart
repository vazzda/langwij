import 'package:langwij/entities/group/group.dart';
import 'package:langwij/features/quiz/quiz.dart';

import '../model/result_missed_card.dart';

/// Gathers the wrong answers of a round by the card they were given for.
class ResultMissedCardBuilderService {
  const ResultMissedCardBuilderService._();

  /// The cards missed in the round, each of them once, in the order of
  /// their first wrong answer, each with every answer typed wrong for it.
  /// A card answered wrong comes back in the round as the same card, so
  /// its wrong answers are gathered by the card itself.
  static List<ResultMissedCard> buildMissedCardsOfRound(
    List<MissedEntry> missedEntries,
  ) {
    final typedAnswersByCard = <CardModel, List<String>>{};
    for (final missedEntry in missedEntries) {
      final typedAnswersOfCard =
          typedAnswersByCard.putIfAbsent(missedEntry.card, () => []);
      final typedAnswer = missedEntry.userTypedAnswer;
      if (typedAnswer != null) typedAnswersOfCard.add(typedAnswer);
    }

    return [
      for (final MapEntry(key: card, value: typedAnswers)
          in typedAnswersByCard.entries)
        ResultMissedCard(card: card, typedAnswers: typedAnswers),
    ];
  }
}
