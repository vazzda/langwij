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

import 'answer_feedback_card.dart';
import 'round_pick_answer_area.dart';
import 'round_question_card.dart';
import 'round_typed_answer_area.dart';
import 'term_detail_card.dart';

/// The screen of a round in progress: the question, the area where it is
/// answered and, after an answer, the card with its outcome.
///
/// Every answer, picked or typed, goes one way: the answer area judges it
/// and hands it to the page, which shows its card or records it at once, by
/// the rules of the round's kind and the learner's choice to skip the cards
/// of correct answers.
class RoundPage extends ConsumerStatefulWidget {
  const RoundPage({super.key});

  @override
  ConsumerState<RoundPage> createState() => _RoundPageState();
}

class _RoundPageState extends ConsumerState<RoundPage> {
  bool _hasFinalized = false;

  /// The answer whose card is on screen; none while a question is asked.
  AnswerFeedback? _answerFeedback;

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
    final skipsCorrectAnswerCard = _skipsCorrectAnswerCardIn(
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
    final shownAnswer = _answerFeedback;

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
                  horizontal: FlesselLayout.cardPadding(FlesselSize.m),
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
            shownAnswer != null && shownAnswer.isCorrect && card is VocabCard
                ? TermDetailCard(card: card)
                : RoundQuestionCard(card: card, mode: round.mode),
            // A round that shows no answer cards offers no choice about
            // skipping one.
            if (round.kind.showsAnswerCards)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: FlesselSwitchLabeled(
                  value: skipsCorrectAnswerCard,
                  label: l10n.round_skipCorrectCards,
                  onChanged: (isOn) => ref
                      .read(ConfigService.instance)
                      .setSkipsCorrectAnswerCard(isOn),
                ),
              ),
            const Spacer(),
            Stack(
              clipBehavior: Clip.none,
              children: [
                _AnswerFeedbackPopup(notifier: _answerFeedbackPopupNotifier),
                _buildAnswerSection(round, card),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// The card of the answer just given, or the area where the question on
  /// screen is answered: typing fields or a grid of offered answers, by the
  /// mode of the round.
  Widget _buildAnswerSection(RoundState round, CardModel card) {
    final shownAnswer = _answerFeedback;
    if (shownAnswer != null) {
      return AnswerFeedbackCard(
        feedback: shownAnswer,
        mode: round.mode,
        onNext: () => _recordAnswerShownOnCard(shownAnswer),
      );
    }

    return switch (round.mode) {
      QuizMode.write => RoundTypedAnswerArea(
          card: card,
          allCards: round.allCards,
          onAnswered: _takeAnswer,
        ),
      QuizMode.targetShown || QuizMode.nativeShown => RoundPickAnswerArea(
          card: card,
          mode: round.mode,
          allCards: round.allCards,
          answersTakenBefore: round.correctCount + round.wrongCount,
          onAnswered: _takeAnswer,
        ),
    };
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

    final skipsCorrectAnswerCard = _skipsCorrectAnswerCardIn(
      ref.read(ConfigService.appSettings),
    );
    return !(answer.isCorrect && skipsCorrectAnswerCard);
  }

  /// Records the answer whose card is on screen and takes the card away,
  /// which brings the next question.
  void _recordAnswerShownOnCard(AnswerFeedback answer) {
    _recordAnswer(answer);
    setState(() {
      _answerFeedback = null;
    });
  }

  void _recordAnswer(AnswerFeedback answer) {
    final roundNotifier = ref.read(QuizService.round.notifier);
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

  /// Whether the stored settings ask rounds to skip the card of a correct
  /// answer; the setting's default while the settings are still being read.
  bool _skipsCorrectAnswerCardIn(AsyncValue<AppSettings> appSettings) =>
      (appSettings.valueOrNull ?? const AppSettings()).skipsCorrectAnswerCard;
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
