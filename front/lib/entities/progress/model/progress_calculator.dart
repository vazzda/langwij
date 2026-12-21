import 'dart:math' as math;

import 'card_result.dart';
import 'progress_constants.dart';
import 'quiz_mode.dart';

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

  /// The points one term adds in a round: more when its answers are typed
  /// than when they are picked, and only a share of them when the term was
  /// answered wrong at least once in the round. Study counts by these
  /// points as they are, practice by a multiple of them.
  static double calculatePointsOfTerm({
    required QuizMode mode,
    required bool hadWrongAttempt,
  }) {
    final pointsOfRightAnswer = switch (mode) {
      QuizMode.write => ProgressConstants.termWriteIncrement,
      QuizMode.targetShown ||
      QuizMode.nativeShown =>
        ProgressConstants.termPickIncrement,
    }
        .toDouble();

    return hadWrongAttempt
        ? pointsOfRightAnswer * ProgressConstants.wrongAnswerShareOfTermPoints
        : pointsOfRightAnswer;
  }

  /// The studied value of a term, 0 to 100, after a round that asked it.
  ///
  /// The term's points are added up to the limit of the round's mode:
  /// picking lifts a term only part of the way, typing all the way. A term
  /// never falls. A term is studied to the full only by an answer right at
  /// the first try: where the points of a term answered wrong would bring
  /// it to the full, they are not added.
  static double calculateStudiedValueOfTermAfterRound({
    required double valueBeforeRound,
    required QuizMode mode,
    required bool hadWrongAttempt,
  }) {
    final limitOfMode = switch (mode) {
      QuizMode.write => ProgressConstants.coverageMax,
      QuizMode.targetShown ||
      QuizMode.nativeShown =>
        ProgressConstants.coveragePickCap,
    }
        .toDouble();
    if (valueBeforeRound >= limitOfMode) return valueBeforeRound;

    final raisedValue = valueBeforeRound +
        calculatePointsOfTerm(mode: mode, hadWrongAttempt: hadWrongAttempt);
    if (hadWrongAttempt && raisedValue >= ProgressConstants.coverageMax) {
      return valueBeforeRound;
    }
    return math.min(raisedValue, limitOfMode);
  }

  /// The studied share of a deck, 0 to 100: the mean of the studied values
  /// of its terms. A term without a value counts as not studied at all, and
  /// a value of a term the deck does not hold is not counted. The share is
  /// never stored; it is always worked out here from the terms.
  static double calculateStudiedPercentOfDeck({
    required List<String> termIdsOfDeck,
    required Map<String, double> studiedValueByTermId,
  }) {
    if (termIdsOfDeck.isEmpty) return 0.0;

    final studiedValueSum = termIdsOfDeck.fold(
      0.0,
      (sum, termId) => sum + (studiedValueByTermId[termId] ?? 0.0),
    );
    return studiedValueSum / termIdsOfDeck.length;
  }

  /// Whether a deck with the studied share [studiedPercentOfDeck] is fully
  /// studied: each of its terms stands at the full value.
  static bool isDeckFullyStudied({required double studiedPercentOfDeck}) {
    return studiedPercentOfDeck >= ProgressConstants.coverageMax;
  }

  /// How many of the terms [termIds] are not studied to the full yet: each
  /// term whose studied value stands below the full one. A term without a
  /// value counts as not studied at all.
  static int countTermsNotFullyStudied({
    required Iterable<String> termIds,
    required Map<String, double> studiedValueByTermId,
  }) {
    return termIds.where((termId) {
      final studiedValue = studiedValueByTermId[termId] ??
          ProgressConstants.studiedValueOfTermNeverAsked;
      return studiedValue < ProgressConstants.coverageMax;
    }).length;
  }

  /// How much a round raises the practice of a fully studied deck: the
  /// points of every term of the deck that the round asked, each counted
  /// [ProgressConstants.practiceGainPerTermPoint] times, over the number of
  /// terms the deck holds. So a round on a few terms raises practice by
  /// less than a round on the whole deck.
  static double calculateRoundPracticeGain({
    required QuizMode mode,
    required List<CardResult> cardResultsOfDeck,
    required int termCountOfDeck,
  }) {
    if (termCountOfDeck <= 0) return 0.0;

    final pointsOfAskedTerms = cardResultsOfDeck.fold(
      0.0,
      (sum, cardResult) =>
          sum +
          calculatePointsOfTerm(
            mode: mode,
            hadWrongAttempt: cardResult.hadWrongAttempt,
          ),
    );
    return pointsOfAskedTerms *
        ProgressConstants.practiceGainPerTermPoint /
        termCountOfDeck;
  }
}
