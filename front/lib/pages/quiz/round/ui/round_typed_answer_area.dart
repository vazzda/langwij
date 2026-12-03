import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';

import 'answer_feedback_card.dart';

/// The answer area of a round whose answers are typed: one field for a
/// word, two fields for a pair of verbs, and the button that submits them.
/// The typed answer is judged here, and the outcome is handed to
/// [onAnswered].
///
/// One widget serves a single word and a pair of verbs alike, with the
/// first field at the same place in both. So the field, its focus and the
/// keyboard stay through a round that goes from a word to a pair and back.
class RoundTypedAnswerArea extends StatefulWidget {
  const RoundTypedAnswerArea({
    super.key,
    required this.card,
    required this.allCards,
    required this.onAnswered,
  });

  /// The card being asked.
  final CardModel card;

  /// Every card the round draws from; another card with the same question
  /// makes its own answer right too.
  final List<CardModel> allCards;

  /// Told the outcome of the typed answer.
  final ValueChanged<AnswerFeedback> onAnswered;

  @override
  State<RoundTypedAnswerArea> createState() => _RoundTypedAnswerAreaState();
}

class _RoundTypedAnswerAreaState extends State<RoundTypedAnswerArea> {
  /// What stands between the two verbs of a pair where they are written as
  /// one answer.
  static const String _separatorOfPairVerbs = ' / ';

  final _firstFieldController = TextEditingController();
  final _secondFieldController = TextEditingController();
  final _firstFieldFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _requestFocusOnFirstField();
  }

  @override
  void dispose() {
    _firstFieldController.dispose();
    _secondFieldController.dispose();
    _firstFieldFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = FlesselThemes.of(context);

    return widget.card is PairVocabCard
        ? _buildFieldsOfVerbPair(l10n, t)
        : _buildFieldOfOneWord(l10n, t);
  }

  Widget _buildFieldOfOneWord(AppLocalizations l10n, FlesselThemeData t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.yourAnswer,
          style: FlesselFonts.contentL.copyWith(color: t.fg),
        ),
        const FlesselGap.s(),
        FlesselTextInput(
          controller: _firstFieldController,
          focusNode: _firstFieldFocusNode,
          onSubmitted: (_) => _submitAnswer(),
          autofocus: true,
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
        ),
        const FlesselGap.l(),
        FlesselButton(
          variant: FlesselVariant.accent,
          label: l10n.submit,
          onPressed: _submitAnswer,
        ),
      ],
    );
  }

  Widget _buildFieldsOfVerbPair(AppLocalizations l10n, FlesselThemeData t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.quiz_aspectImperfective,
          style: FlesselFonts.contentL.copyWith(color: t.fg),
        ),
        const FlesselGap.s(),
        FlesselTextInput(
          controller: _firstFieldController,
          focusNode: _firstFieldFocusNode,
          autofocus: true,
          textInputAction: TextInputAction.next,
          autocorrect: false,
          enableSuggestions: false,
        ),
        const FlesselGap.m(),
        Text(
          l10n.quiz_aspectPerfective,
          style: FlesselFonts.contentL.copyWith(color: t.fg),
        ),
        const FlesselGap.s(),
        FlesselTextInput(
          controller: _secondFieldController,
          onSubmitted: (_) => _submitAnswer(),
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
        ),
        const FlesselGap.l(),
        FlesselButton(
          variant: FlesselVariant.accent,
          label: l10n.submit,
          onPressed: _submitAnswer,
        ),
      ],
    );
  }

  /// Judges what is typed, empties the fields for the next card and hands
  /// the outcome on. The first field asks for the focus again, which it
  /// gets where the area stays on screen for the next card.
  void _submitAnswer() {
    final card = widget.card;
    final answer = card is PairVocabCard
        ? _judgeTypedVerbPair(card)
        : _judgeTypedWord(card);

    _firstFieldController.clear();
    _secondFieldController.clear();
    widget.onAnswered(answer);
    _requestFocusOnFirstField();
  }

  /// The outcome of the one typed answer: right when it is the learned word
  /// of any card with the same question, or a form of such a word.
  AnswerFeedback _judgeTypedWord(CardModel card) {
    final typedAnswer = _firstFieldController.text.trim();
    final rightAnswers = validTypedAnswersForPrompt(
      currentCard: card,
      mode: QuizMode.write,
      allCards: widget.allCards,
    );

    return AnswerFeedback(
      isCorrect: isTypedAnswerOneOf(typedAnswer, rightAnswers),
      correctAnswer: card.targetAnswer,
      correctAnswerDisplay: card.targetAnswer,
      userTypedAnswer: typedAnswer,
      userAnswerDisplay: typedAnswer,
    );
  }

  /// The outcome of the two typed verbs of a pair. Each field takes its own
  /// verb, or any form of that verb; the pair is right when both are.
  AnswerFeedback _judgeTypedVerbPair(PairVocabCard card) {
    final typedImperfective = _firstFieldController.text.trim();
    final typedPerfective = _secondFieldController.text.trim();
    final isImperfectiveRight = isTypedAnswerOneOf(typedImperfective, [
      card.imperfectiveText,
      ...card.imperfectiveAcceptedForms,
    ]);
    final isPerfectiveRight = isTypedAnswerOneOf(typedPerfective, [
      card.perfectiveText,
      ...card.perfectiveAcceptedForms,
    ]);
    final isCorrect = isImperfectiveRight && isPerfectiveRight;
    final typedPair =
        '$typedImperfective$_separatorOfPairVerbs$typedPerfective';

    return AnswerFeedback(
      isCorrect: isCorrect,
      correctAnswer: card.targetAnswer,
      userTypedAnswer: typedPair,
      userAnswerDisplay: typedPair,
      pairImperfective: isCorrect
          ? null
          : (
              typed: typedImperfective,
              correct: card.imperfectiveText,
              ok: isImperfectiveRight,
            ),
      pairPerfective: isCorrect
          ? null
          : (
              typed: typedPerfective,
              correct: card.perfectiveText,
              ok: isPerfectiveRight,
            ),
    );
  }

  void _requestFocusOnFirstField() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _firstFieldFocusNode.requestFocus();
    });
  }
}
