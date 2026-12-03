import 'dart:math';

import 'package:flutter/material.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/features/quiz/ui/answer_grid.dart';
import 'package:langwij/features/quiz/ui/display_english.dart';

import 'answer_feedback_card.dart';

/// The answer area of a round whose answers are picked: the grid of offered
/// answers for the card being asked. A tap on an answer is judged here, and
/// the outcome is handed to [onAnswered].
///
/// The answers are picked once for a question and kept until the round has
/// taken another answer, so a redraw for any other reason shows the same
/// answers in the same order.
class RoundPickAnswerArea extends StatefulWidget {
  const RoundPickAnswerArea({
    super.key,
    required this.card,
    required this.mode,
    required this.allCards,
    required this.answersTakenBefore,
    required this.onAnswered,
  });

  /// The card being asked.
  final CardModel card;

  /// Which of the two pick modes the round runs in: the learned word shown
  /// and the learner's own words offered, or the other way round.
  final QuizMode mode;

  /// Every card the round draws from; the wrong answers are taken from
  /// them.
  final List<CardModel> allCards;

  /// How many answers the round has taken so far. It tells a question apart
  /// from the same card asked again later in the round.
  final int answersTakenBefore;

  /// Told the outcome of the picked answer.
  final ValueChanged<AnswerFeedback> onAnswered;

  @override
  State<RoundPickAnswerArea> createState() => _RoundPickAnswerAreaState();
}

class _RoundPickAnswerAreaState extends State<RoundPickAnswerArea> {
  final _random = Random();

  /// The answers picked for the question on screen; none before the first
  /// question is shown.
  _OfferedAnswers? _offeredAnswers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final offeredAnswers = _findOrPickOfferedAnswers();

    if (widget.mode == QuizMode.targetShown) {
      final optionCards = offeredAnswers.optionCards;
      return LangwijAnswerGrid(
        labels: [
          for (final optionCard in optionCards)
            displayNativeForCard(optionCard, l10n),
        ],
        onAnswerSelected: (index) =>
            widget.onAnswered(_judgePickedCard(optionCards[index], l10n)),
      );
    }

    final optionTexts = offeredAnswers.optionTexts;
    return LangwijAnswerGrid(
      labels: optionTexts,
      onAnswerSelected: (index) =>
          widget.onAnswered(_judgePickedText(optionTexts[index])),
    );
  }

  /// The answers offered for the question on screen: those picked earlier
  /// for this very question, or a fresh pick when the question is new.
  _OfferedAnswers _findOrPickOfferedAnswers() {
    final question = widget.card;
    final answersTakenBefore = widget.answersTakenBefore;
    final keptAnswers = _offeredAnswers;
    if (keptAnswers != null &&
        keptAnswers.isFor(question, answersTakenBefore)) {
      return keptAnswers;
    }

    final pickedAnswers = widget.mode == QuizMode.targetShown
        ? _OfferedAnswers(
            question: question,
            answersTakenBefore: answersTakenBefore,
            optionCards: buildMultipleChoiceOptionCards(
              correctCard: question,
              allCards: widget.allCards,
              random: _random,
            ),
          )
        : _OfferedAnswers(
            question: question,
            answersTakenBefore: answersTakenBefore,
            optionTexts: buildMultipleChoiceOptions(
              mode: widget.mode,
              correctAnswer: question.targetAnswer,
              allCards: widget.allCards,
              random: _random,
            ),
          );
    _offeredAnswers = pickedAnswers;
    return pickedAnswers;
  }

  /// The outcome of picking [pickedCard] where the learned word is shown
  /// and the learner's own words are offered.
  AnswerFeedback _judgePickedCard(
    CardModel pickedCard,
    AppLocalizations l10n,
  ) {
    final askedCard = widget.card;
    final rightAnswers = validAnswersForPrompt(
      currentCard: askedCard,
      mode: QuizMode.targetShown,
      allCards: widget.allCards,
    );

    return AnswerFeedback(
      isCorrect: rightAnswers.contains(pickedCard.nativeText),
      correctAnswer: askedCard.nativeText,
      correctAnswerDisplay: displayNativeForCard(askedCard, l10n),
      userAnswerDisplay: displayNativeForCard(pickedCard, l10n),
    );
  }

  /// The outcome of picking [pickedText] where the learner's own word is
  /// shown and the learned words are offered.
  AnswerFeedback _judgePickedText(String pickedText) {
    final askedCard = widget.card;
    final rightAnswers = validAnswersForPrompt(
      currentCard: askedCard,
      mode: QuizMode.nativeShown,
      allCards: widget.allCards,
    );

    return AnswerFeedback(
      isCorrect: rightAnswers.contains(pickedText),
      correctAnswer: askedCard.targetAnswer,
      correctAnswerDisplay: askedCard.targetAnswer,
      userAnswerDisplay: pickedText,
    );
  }
}

/// The answers offered for one question, picked once when the question is
/// first shown.
class _OfferedAnswers {
  const _OfferedAnswers({
    required this.question,
    required this.answersTakenBefore,
    this.optionCards = const [],
    this.optionTexts = const [],
  });

  /// The card the answers were picked for.
  final CardModel question;

  /// How many answers the round had taken when they were picked.
  final int answersTakenBefore;

  /// The offered cards, when the question shows the word being learned.
  final List<CardModel> optionCards;

  /// The offered texts, when the question shows the learner's own word.
  final List<String> optionTexts;

  bool isFor(CardModel question, int answersTakenBefore) =>
      identical(this.question, question) &&
      this.answersTakenBefore == answersTakenBefore;
}
