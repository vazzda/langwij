import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';

import 'answer_feedback_card.dart';

/// The answer area of a round whose answers are typed: one field for a
/// word, and the button that submits it. A pair of verbs has two fields,
/// the imperfective and the perfective, where the learner asked for both,
/// and the imperfective field alone where not. The typed answer is judged
/// here, and the outcome is handed to [onAnswered].
///
/// One widget serves a single word and a pair of verbs alike, with the
/// first field at the same place in each case. So the field, its focus and
/// the keyboard stay through a round that goes from a word to a pair and
/// back.
///
/// The area also stays while the card of an answer is shown: the page keeps
/// it in the tree, out of sight, and a field of it keeps the focus, so the
/// keyboard does not leave. While the card is shown, the keyboard's action
/// key asks for the next question. When the card goes, the fields hold
/// again what they held when it came: nothing after an answer, and what was
/// typed so far where the learner stepped back to an earlier answer. What
/// is typed under the card is dropped.
class RoundTypedAnswerArea extends StatefulWidget {
  const RoundTypedAnswerArea({
    super.key,
    required this.card,
    required this.allCards,
    required this.asksPerfectiveVerbOfPair,
    required this.isAnswerCardShown,
    required this.onAnswered,
    required this.onNextRequested,
  });

  /// The card being asked.
  final CardModel card;

  /// Every card the round draws from; another card with the same question
  /// makes its own answer right too.
  final List<CardModel> allCards;

  /// Whether a pair of verbs is asked with its perfective verb too, in a
  /// field of its own; the imperfective verb alone is asked otherwise.
  final bool asksPerfectiveVerbOfPair;

  /// Whether the card of an answer is on screen in place of this area: the
  /// answer just given, or an earlier one the learner stepped back to. No
  /// answer is awaited then.
  final bool isAnswerCardShown;

  /// Told the outcome of the typed answer.
  final ValueChanged<AnswerFeedback> onAnswered;

  /// Called when the keyboard's action key is pressed while the card of an
  /// answer is shown: the learner asks for the next question.
  final VoidCallback onNextRequested;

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

  /// What the two fields held when the card of an answer came on screen
  /// over this area. They hold it again when the card goes.
  String _firstFieldTextBeforeAnswerCard = '';
  String _secondFieldTextBeforeAnswerCard = '';

  @override
  void initState() {
    super.initState();
    _requestFocusOnFirstField();
  }

  @override
  void didUpdateWidget(RoundTypedAnswerArea oldWidget) {
    super.didUpdateWidget(oldWidget);
    final hasAnswerCardCome =
        !oldWidget.isAnswerCardShown && widget.isAnswerCardShown;
    final hasAnswerCardGone =
        oldWidget.isAnswerCardShown && !widget.isAnswerCardShown;
    if (hasAnswerCardCome) {
      _firstFieldTextBeforeAnswerCard = _firstFieldController.text;
      _secondFieldTextBeforeAnswerCard = _secondFieldController.text;
    }
    if (hasAnswerCardGone) {
      // The fields held the focus under the card; what was typed there
      // meanwhile belongs to no question, so each field takes back what it
      // held before the card.
      _putTextInField(_firstFieldController, _firstFieldTextBeforeAnswerCard);
      _putTextInField(
        _secondFieldController,
        _secondFieldTextBeforeAnswerCard,
      );
      _requestFocusOnFirstField();
    }
  }

  /// Sets [text] as what the field of [controller] holds, with the cursor
  /// after its last letter.
  static void _putTextInField(TextEditingController controller, String text) {
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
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

    final asksBothVerbsOfPair =
        widget.card is PairVocabCard && widget.asksPerfectiveVerbOfPair;
    return asksBothVerbsOfPair
        ? _buildFieldsOfVerbPair(l10n, t)
        : _buildOneField(l10n, t);
  }

  /// One field, submitted from the keyboard or by the button: the field of
  /// a single word, or of the imperfective verb of a pair asked alone. Both
  /// carry the same label.
  Widget _buildOneField(AppLocalizations l10n, FlesselThemeData t) {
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
          onSubmitted: (_) => _handleActionKeyOfLastField(),
          onEditingComplete: _keepFocusOnActionKey,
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
        // The action key of this field moves the focus on to the second
        // field, as the field does by itself. Under the card of an answer
        // it asks for the next question as well.
        FlesselTextInput(
          controller: _firstFieldController,
          focusNode: _firstFieldFocusNode,
          onSubmitted: (_) => _askForNextWhenAnswerCardIsShown(),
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
          onSubmitted: (_) => _handleActionKeyOfLastField(),
          onEditingComplete: _keepFocusOnActionKey,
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

  /// Given to a field as its end of editing, it does nothing, and that is
  /// its use: the field then leaves the focus where it is when the
  /// keyboard's action key is pressed, so the keyboard stays open.
  void _keepFocusOnActionKey() {}

  /// The keyboard's action key on the last field: it submits the answer,
  /// or asks for the next question while the card of an answer is shown.
  void _handleActionKeyOfLastField() {
    if (widget.isAnswerCardShown) {
      widget.onNextRequested();
      return;
    }
    _submitAnswer();
  }

  void _askForNextWhenAnswerCardIsShown() {
    if (widget.isAnswerCardShown) widget.onNextRequested();
  }

  /// Judges what is typed, empties the fields for the next card and hands
  /// the outcome on. The first field asks for the focus again, so the
  /// keyboard stays with it whether the next question or the card of this
  /// answer follows.
  void _submitAnswer() {
    final card = widget.card;
    final AnswerFeedback answer;
    if (card is! PairVocabCard) {
      answer = _judgeTypedWord(card);
    } else if (widget.asksPerfectiveVerbOfPair) {
      answer = _judgeTypedVerbPair(card);
    } else {
      answer = _judgeTypedImperfectiveVerb(card);
    }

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
    final isImperfectiveRight =
        _isImperfectiveVerbTypedRight(card, typedImperfective);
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

  /// The outcome of the imperfective verb of a pair typed alone, the
  /// perfective verb not being asked: the answer is that verb, and the
  /// right answer shown for a wrong one is that verb too.
  AnswerFeedback _judgeTypedImperfectiveVerb(PairVocabCard card) {
    final typedImperfective = _firstFieldController.text.trim();

    return AnswerFeedback(
      isCorrect: _isImperfectiveVerbTypedRight(card, typedImperfective),
      correctAnswer: card.imperfectiveText,
      correctAnswerDisplay: card.imperfectiveText,
      userTypedAnswer: typedImperfective,
      userAnswerDisplay: typedImperfective,
    );
  }

  /// Whether [typedImperfective] is the imperfective verb of the pair, or a
  /// form of it.
  bool _isImperfectiveVerbTypedRight(
    PairVocabCard card,
    String typedImperfective,
  ) {
    return isTypedAnswerOneOf(typedImperfective, [
      card.imperfectiveText,
      ...card.imperfectiveAcceptedForms,
    ]);
  }

  void _requestFocusOnFirstField() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _firstFieldFocusNode.requestFocus();
    });
  }
}
