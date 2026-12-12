import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_header.dart';
import 'package:langwij/widgets/term/ui/term_bug_report_button.dart';

import 'answer_feedback_card.dart';
import 'round_pick_answer_area.dart';
import 'round_question_card.dart';
import 'round_settings_sheet.dart';
import 'round_typed_answer_area.dart';
import 'term_detail_card.dart';

/// The screen of a round in progress: the question, the area where it is
/// answered and, after an answer, the card with its outcome.
///
/// Every answer, picked or typed, goes one way: the answer area judges it
/// and hands it to the page, which shows its card or records it at once, by
/// the rules of the round's kind and the learner's choice to skip the cards
/// of correct answers.
///
/// The page keeps the answers it has recorded, each with its card. The back
/// button under the question steps through them, one answer at a time, and
/// shows each as it was shown, or would have been had its card not been
/// skipped. Stepping records nothing.
class RoundPage extends ConsumerStatefulWidget {
  const RoundPage({super.key});

  @override
  ConsumerState<RoundPage> createState() => _RoundPageState();
}

class _RoundPageState extends ConsumerState<RoundPage> {
  /// The size of the padding a card gives its content by default. The strip
  /// of counts and the row of small buttons are padded at their sides by
  /// it, so they stand in line with the content of the cards.
  static const FlesselSize _paddingOfCardContent = FlesselSize.m;

  /// The size of the padding above and below the row of small buttons,
  /// inside the card that holds it.
  static const FlesselSize _paddingAboveAndBelowSmallButtons = FlesselSize.xs;

  bool _hasFinalized = false;

  /// The answer just given whose card is on screen, before it is recorded;
  /// none while a question is asked.
  AnswerFeedback? _answerFeedback;

  /// The answers the round has recorded so far, in the order they were
  /// given, each with its card. The back button steps through them.
  final List<({CardModel card, AnswerFeedback feedback})> _recordedAnswers =
      [];

  /// The place in [_recordedAnswers] of the earlier answer the learner
  /// stepped back to, whose card is on screen. None while the present
  /// screen is shown: the question being asked, or the card of the answer
  /// just given.
  int? _indexOfEarlierAnswerOnScreen;

  final _answerFeedbackPopupNotifier =
      ValueNotifier<({int seq, int col, bool isCorrect})>((
    seq: 0,
    col: -1,
    isCorrect: true,
  ));

  @override
  void dispose() {
    _answerFeedbackPopupNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = FlesselThemes.of(context);
    final round = ref.watch(QuizService.round);
    final appSettings = _readAppSettingsIn(
      ref.watch(ConfigService.appSettings),
    );

    ref.listen<RoundState?>(QuizService.round, (prev, next) {
      if (next != null && next.isFinished && !_hasFinalized) {
        _hasFinalized = true;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await ref.read(QuizService.instance).persistRound();
          if (!context.mounted) return;
          context.go(AppRoutes.result);
        });
      }
    });

    if (round == null) {
      return const Scaffold(body: Center(child: FlesselSpinner()));
    }

    if (round.isFinished) {
      return const Scaffold(body: Center(child: FlesselSpinner()));
    }

    final card = round.currentCard!;
    // What is on screen: the earlier answer the learner stepped back to,
    // with its card, or the card being asked, with the answer just given
    // where its card is shown.
    final earlierAnswer = _earlierAnswerOnScreen;
    final cardOnScreen = earlierAnswer?.card ?? card;
    final answerOnScreen = earlierAnswer?.feedback ?? _answerFeedback;

    return FlesselScaffold(
      topBar: LangwijHeader.withExitButton(
        title: round.title,
        exitTooltip: l10n.exitRound,
        onExitPressed: () => _showExitConfirm(context, ref, l10n),
      ),
      child: Padding(
        padding: FlesselLayout.screenPaddingInsets(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FlesselCard(
              variant: FlesselCardVariant.transparent,
              padding: FlesselSize.none,
              margin: FlesselSize.none,
              // The card control pads all four sides alike, so the padding of
              // the left and right sides alone is given here, by the card's
              // own value.
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: FlesselLayout.cardPadding(_paddingOfCardContent),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.correctCount(round.correctCount),
                      style: FlesselFonts.controlS.copyWith(
                        color: t.accentColor,
                      ),
                    ),
                    Text(
                      l10n.questionsLeft(round.queue.length),
                      style: FlesselFonts.controlS.copyWith(color: t.fg),
                    ),
                  ],
                ),
              ),
            ),
            // The question, or the term card of a right answer, with the
            // row of small buttons under it, takes the room left above the
            // answer section. Where that room is short, as with the keyboard
            // open under the card of an answer, it scrolls and is not cut
            // off.
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    answerOnScreen != null &&
                            answerOnScreen.isCorrect &&
                            cardOnScreen is VocabCard
                        ? TermDetailCard(card: cardOnScreen)
                        : RoundQuestionCard(
                            card: cardOnScreen,
                            mode: round.mode,
                            asksPerfectiveVerbOfPair:
                                appSettings.asksPerfectiveVerbOfPair,
                          ),
                    const FlesselGap.xs(),
                    _buildButtonsUnderQuestion(
                      round,
                      cardOfAnswerOnScreen:
                          answerOnScreen == null ? null : cardOnScreen,
                    ),
                  ],
                ),
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                _AnswerFeedbackPopup(notifier: _answerFeedbackPopupNotifier),
                _buildAnswerSection(round, card, appSettings),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The small buttons under the question. At the start side, in a round
  /// that shows answer cards, the back button: an accented arrow that steps
  /// back to the answer given before the one on screen, and is disabled
  /// where there is none. At the end side, while the card of an answer is
  /// on screen, the button that reports a fault in the term of that answer,
  /// [cardOfAnswerOnScreen]: a tap reports that term at once. While a
  /// question is being answered that card is null, and the button is not
  /// there. Then, at the very end, the button that opens the settings a
  /// learner can change within the round: an accented gear. Whether the
  /// card of a correct answer is skipped is offered in a round that shows
  /// answer cards; a round that shows none has nothing to skip. Whether the
  /// perfective verb of a pair is asked too is offered in a round whose
  /// answers are typed.
  ///
  /// The row stands in a card of its own, with a card's ground and border.
  /// The card has no padding or margin of its own; the paddings are given
  /// inside it: at the left and right sides the one a card gives its
  /// content by default, above and below a smaller one.
  Widget _buildButtonsUnderQuestion(
    RoundState round, {
    required CardModel? cardOfAnswerOnScreen,
  }) {
    return FlesselCard(
      padding: FlesselSize.none,
      margin: FlesselSize.none,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: FlesselLayout.cardPadding(_paddingOfCardContent),
          vertical: FlesselLayout.cardPadding(
            _paddingAboveAndBelowSmallButtons,
          ),
        ),
        child: Row(
          children: [
            if (round.kind.showsAnswerCards)
              FlesselButton(
                variant: FlesselVariant.accent,
                icon: PhosphorIconsBold.arrowLeft,
                size: FlesselSize.s,
                onPressed: _canStepBack ? _stepBackToEarlierAnswer : null,
              ),
            const Spacer(),
            if (cardOfAnswerOnScreen != null) ...[
              LangwijTermBugReportButton.ofTerm(
                card: cardOfAnswerOnScreen,
                size: FlesselSize.s,
              ),
              const FlesselGap.s(),
            ],
            FlesselButton(
              variant: FlesselVariant.accent,
              icon: PhosphorIconsBold.gear,
              size: FlesselSize.s,
              onPressed: () => showRoundSettingsSheet(
                context,
                offersSkippingCorrectAnswerCard: round.kind.showsAnswerCards,
                offersAskingPerfectiveVerbOfPair: round.mode == QuizMode.write,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The card of the answer on screen, or the area where the question being
  /// asked is answered: typing fields or a grid of offered answers, by the
  /// mode of the round.
  ///
  /// The area stays in the tree while a card is shown, off stage under it.
  /// So the field of a typing round keeps the focus, and the keyboard does
  /// not leave and come back at every answer; and the grid of a picking
  /// round keeps the answers it offers, so a step back to an earlier answer
  /// and forth again finds the same ones.
  Widget _buildAnswerSection(
    RoundState round,
    CardModel card,
    AppSettings appSettings,
  ) {
    final answerOnScreen = _earlierAnswerOnScreen?.feedback ?? _answerFeedback;
    final isAnswerCardShown = answerOnScreen != null;
    final Widget answerArea = switch (round.mode) {
      QuizMode.write => RoundTypedAnswerArea(
          card: card,
          allCards: round.allCards,
          asksPerfectiveVerbOfPair: appSettings.asksPerfectiveVerbOfPair,
          isAnswerCardShown: isAnswerCardShown,
          onAnswered: _takeAnswer,
          onNextRequested: _goOnFromAnswerOnScreen,
        ),
      QuizMode.targetShown || QuizMode.nativeShown => RoundPickAnswerArea(
          card: card,
          mode: round.mode,
          allCards: round.allCards,
          answersTakenBefore: round.correctCount + round.wrongCount,
          onAnswered: _takeAnswer,
        ),
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Offstage(offstage: isAnswerCardShown, child: answerArea),
        if (answerOnScreen != null)
          AnswerFeedbackCard(
            feedback: answerOnScreen,
            mode: round.mode,
            onNext: _goOnFromAnswerOnScreen,
          ),
      ],
    );
  }

  /// Takes the answer the learner gave, whichever way it was given. Its
  /// card is shown where the round shows answer cards and the learner did
  /// not choose to skip it; otherwise the answer is recorded at once, with
  /// only the brief floating label of the outcome.
  void _takeAnswer(AnswerFeedback answer) {
    final round = ref.read(QuizService.round);
    if (round == null) return;

    if (_showsCardOfAnswer(answer, round.kind)) {
      setState(() {
        _answerFeedback = answer;
      });
      return;
    }

    _fireAnswerFeedbackPopup(isCorrect: answer.isCorrect);
    _recordAnswer(answer);
  }

  /// Whether [answer] gets its card: never in a round of a kind that shows
  /// none, and not for a correct answer when the learner chose to skip the
  /// cards of those.
  bool _showsCardOfAnswer(AnswerFeedback answer, RoundKind kind) {
    if (!kind.showsAnswerCards) return false;

    final appSettings = _readAppSettingsIn(
      ref.read(ConfigService.appSettings),
    );
    return !(answer.isCorrect && appSettings.skipsCorrectAnswerCard);
  }

  /// Records the answer whose card is on screen and takes the card away,
  /// which brings the next question.
  void _recordAnswerShownOnCard(AnswerFeedback answer) {
    _recordAnswer(answer);
    setState(() {
      _answerFeedback = null;
    });
  }

  /// What the button of the answer card on screen does, and with it the
  /// keyboard's action key while a card is shown. From an earlier answer it
  /// steps forward. From the answer just given it records that answer,
  /// which brings the next question.
  void _goOnFromAnswerOnScreen() {
    if (_indexOfEarlierAnswerOnScreen != null) {
      _stepForwardFromEarlierAnswer();
      return;
    }

    final answerJustGiven = _answerFeedback;
    if (answerJustGiven == null) return;
    _recordAnswerShownOnCard(answerJustGiven);
  }

  /// The earlier answer the learner stepped back to, with its card; none
  /// while the present screen is shown.
  ({CardModel card, AnswerFeedback feedback})? get _earlierAnswerOnScreen {
    final index = _indexOfEarlierAnswerOnScreen;
    return index == null ? null : _recordedAnswers[index];
  }

  /// Whether an answer was given before the one on screen: any recorded
  /// answer, while the present screen is shown.
  bool get _canStepBack {
    final index = _indexOfEarlierAnswerOnScreen;
    return index == null ? _recordedAnswers.isNotEmpty : index > 0;
  }

  /// Shows the card of the answer given before the one on screen.
  void _stepBackToEarlierAnswer() {
    if (!_canStepBack) return;
    setState(() {
      _indexOfEarlierAnswerOnScreen =
          (_indexOfEarlierAnswerOnScreen ?? _recordedAnswers.length) - 1;
    });
  }

  /// Shows the card of the answer given after the earlier one on screen;
  /// after the last recorded answer, the present screen again.
  void _stepForwardFromEarlierAnswer() {
    final index = _indexOfEarlierAnswerOnScreen;
    if (index == null) return;

    final indexOfNextAnswer = index + 1;
    setState(() {
      _indexOfEarlierAnswerOnScreen =
          indexOfNextAnswer < _recordedAnswers.length
              ? indexOfNextAnswer
              : null;
    });
  }

  /// Hands the answer to the round and keeps it, with its card, among the
  /// recorded answers the back button steps through.
  void _recordAnswer(AnswerFeedback answer) {
    final roundNotifier = ref.read(QuizService.round.notifier);
    final answeredCard = ref.read(QuizService.round)?.currentCard;
    if (answeredCard != null) {
      _recordedAnswers.add((card: answeredCard, feedback: answer));
    }
    if (answer.isCorrect) {
      roundNotifier.answerCorrect();
    } else {
      roundNotifier.answerWrong(userTypedAnswer: answer.userTypedAnswer);
    }
  }

  void _fireAnswerFeedbackPopup({required bool isCorrect, int col = -1}) {
    _answerFeedbackPopupNotifier.value = (
      seq: _answerFeedbackPopupNotifier.value.seq + 1,
      col: col,
      isCorrect: isCorrect,
    );
  }

  void _showExitConfirm(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    final roundContext = context;
    final t = FlesselThemes.of(context);
    showFlesselBottomSheet<void>(
      context: context,
      title: l10n.exitRound,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.exitRoundConfirm,
            style: FlesselFonts.contentM.copyWith(color: t.fg),
          ),
          const FlesselGap.xl(),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              FlesselTextButton(
                label: l10n.cancel,
                onPressed: () => Navigator.of(sheetContext).pop(),
              ),
              const FlesselGap.s(),
              FlesselTextButton(
                variant: FlesselVariant.danger,
                label: l10n.exit,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  final originRoute = ref.read(QuizService.instance).endRound();
                  if (roundContext.mounted) {
                    roundContext.go(originRoute);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// The stored settings; every setting at its default while they are still
  /// being read.
  AppSettings _readAppSettingsIn(AsyncValue<AppSettings> appSettings) =>
      appSettings.valueOrNull ?? const AppSettings();
}

const _answerFeedbackPopupEnterMs = 100;
const _answerFeedbackPopupHoldMs = 250;
const _answerFeedbackPopupExitMs = 100;
const _answerFeedbackPopupDuration = Duration(
  milliseconds:
      _answerFeedbackPopupEnterMs +
      _answerFeedbackPopupHoldMs +
      _answerFeedbackPopupExitMs,
);

class _AnswerFeedbackPopup extends StatefulWidget {
  const _AnswerFeedbackPopup({required this.notifier});

  final ValueNotifier<({int seq, int col, bool isCorrect})> notifier;

  @override
  State<_AnswerFeedbackPopup> createState() => _AnswerFeedbackPopupState();
}

class _AnswerFeedbackPopupState extends State<_AnswerFeedbackPopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  int _col = -1;
  bool _isCorrect = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _answerFeedbackPopupDuration,
    );
    widget.notifier.addListener(_onEvent);
  }

  void _onEvent() {
    _col = widget.notifier.value.col;
    _isCorrect = widget.notifier.value.isCorrect;
    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    widget.notifier.removeListener(_onEvent);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            if (!_controller.isAnimating && _controller.value == 0.0) {
              return const SizedBox.shrink();
            }

            const totalMs =
                _answerFeedbackPopupEnterMs +
                _answerFeedbackPopupHoldMs +
                _answerFeedbackPopupExitMs;
            const enterEnd = _answerFeedbackPopupEnterMs / totalMs;
            const holdEnd =
                (_answerFeedbackPopupEnterMs + _answerFeedbackPopupHoldMs) /
                totalMs;

            final v = _controller.value;
            final double opacity;
            final double offsetY;

            if (v <= enterEnd) {
              final p = v / enterEnd;
              opacity = p;
              offsetY = -10.0 * p;
            } else if (v <= holdEnd) {
              opacity = 1.0;
              offsetY = -10.0;
            } else {
              final p = (v - holdEnd) / (1.0 - holdEnd);
              opacity = 1.0 - p;
              offsetY = -10.0 - (40.0 * p);
            }

            final labelText = _isCorrect ? l10n.correct : l10n.wrong;
            final labelColor = _isCorrect ? t.accentColor : t.dangerColor;
            final label = Text(
              labelText.toUpperCase(),
              style: FlesselFonts.contentXxxlAccent.copyWith(
                color: labelColor,
              ),
            );

            final Widget positioned;
            if (_col < 0) {
              positioned = Center(child: label);
            } else {
              positioned = Row(
                children: [
                  Expanded(
                    child: _col == 0
                        ? Center(child: label)
                        : const SizedBox.shrink(),
                  ),
                  const FlesselGap.s(),
                  Expanded(
                    child: _col == 1
                        ? Center(child: label)
                        : const SizedBox.shrink(),
                  ),
                ],
              );
            }

            return FractionalTranslation(
              translation: const Offset(0, -1),
              child: Transform.translate(
                offset: Offset(0, offsetY),
                child: Opacity(opacity: opacity, child: positioned),
              ),
            );
          },
        ),
      ),
    );
  }
}
