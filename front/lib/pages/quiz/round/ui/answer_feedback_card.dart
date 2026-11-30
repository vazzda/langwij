import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/shared/promo_icon_card/ui/promo_icon_card.dart';

class AnswerFeedback {
  const AnswerFeedback({
    required this.isCorrect,
    required this.correctAnswer,
    this.correctAnswerDisplay,
    this.userTypedAnswer,
    this.userAnswerDisplay,
    this.pairImperfective,
    this.pairPerfective,
  });

  final bool isCorrect;
  final String correctAnswer;
  final String? correctAnswerDisplay;
  final String? userTypedAnswer;
  final String? userAnswerDisplay;
  final ({String typed, String correct, bool ok})? pairImperfective;
  final ({String typed, String correct, bool ok})? pairPerfective;
}

/// The card shown after an answer: a promo card with a mark behind its start
/// side, the outcome on the left and the button to the next term on the
/// right. A correct answer shows its title alone, on the regular ground with
/// a check mark. A wrong answer shows what was answered and what was right,
/// on the danger ground with an x mark.
class AnswerFeedbackCard extends StatelessWidget {
  const AnswerFeedbackCard({
    super.key,
    required this.feedback,
    required this.mode,
    required this.onNext,
  });

  static const String _labelValueSeparator = ' ';

  /// The mark behind the card of a correct answer, with all that sets its
  /// look. Its colour is the one the regular promo ground ends with, so it
  /// shows on the side where that ground begins. Each value is set by hand
  /// and nothing scales it.
  PromoCardBackgroundIcon _buildCorrectMark(FlesselThemeData t) {
    return PromoCardBackgroundIcon(
      iconData: PhosphorIconsBold.check,
      size: 200.0,
      opacity: 0.5,
      color: t.surface21.regular.bg.colorAt(0.0),
      anchor: PromoCardIconAnchor.center,
      shiftPastSideEdge: 40.0,
      shiftVertical: -5.0,
      contentClearance: 0.0,
    );
  }

  /// The mark behind the card of a wrong answer, set in the same way. Its
  /// colour is the one the danger promo ground ends with.
  PromoCardBackgroundIcon _buildWrongMark(FlesselThemeData t) {
    return PromoCardBackgroundIcon(
      iconData: PhosphorIconsBold.x,
      size: 200.0,
      opacity: 0.20,
      color: t.surface21.danger.bg.colorAt(0.0),
      anchor: PromoCardIconAnchor.center,
      shiftPastSideEdge: 50.0,
      shiftVertical: 0.0,
      contentClearance: 0.0,
    );
  }

  final AnswerFeedback feedback;
  final QuizMode mode;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final variant =
        feedback.isCorrect ? FlesselVariant.regular : FlesselVariant.danger;
    final textColor = t.surface21.resolve(variant).fg;

    return LangwijPromoIconCard(
      variant: variant,
      margin: FlesselSize.none,
      endIcon:
          feedback.isCorrect ? _buildCorrectMark(t) : _buildWrongMark(t),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: _buildOutcomeLines(l10n, textColor),
            ),
          ),
          const FlesselGap.m(),
          FlesselButton(
            variant: FlesselVariant.accent,
            label: l10n.next,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }

  /// The title of the outcome and, for a wrong answer, what was answered and
  /// what was right. A wrong aspect pair shows each of its two verbs apart.
  List<Widget> _buildOutcomeLines(AppLocalizations l10n, Color textColor) {
    final imperfective = feedback.pairImperfective;
    final perfective = feedback.pairPerfective;
    if (imperfective != null && perfective != null) {
      return [
        ..._buildLinesOfPairVerb(
          l10n.quiz_aspectImperfective,
          imperfective,
          l10n,
          textColor,
        ),
        const FlesselGap.l(),
        ..._buildLinesOfPairVerb(
          l10n.quiz_aspectPerfective,
          perfective,
          l10n,
          textColor,
        ),
      ];
    }

    final answerLabel = mode == QuizMode.write ? l10n.youWrote : l10n.youPicked;
    final givenAnswer = feedback.userAnswerDisplay ?? '';
    return [
      _buildTitle(feedback.isCorrect ? l10n.correct : l10n.wrong, textColor),
      if (!feedback.isCorrect) ...[
        _buildLine(
          answerLabel,
          givenAnswer.isEmpty ? l10n.emptyAnswer : givenAnswer,
          textColor,
        ),
        _buildLine(
          l10n.correctAnswerLabel,
          feedback.correctAnswerDisplay ?? feedback.correctAnswer,
          textColor,
        ),
      ],
    ];
  }

  /// The outcome of one verb of an aspect pair: its title, what was typed
  /// and, when that was wrong, the right verb.
  List<Widget> _buildLinesOfPairVerb(
    String aspectLabel,
    ({String typed, String correct, bool ok}) verb,
    AppLocalizations l10n,
    Color textColor,
  ) {
    return [
      _buildTitle(verb.ok ? l10n.correct : l10n.wrong, textColor),
      const FlesselGap.s(),
      _buildLine(
        aspectLabel,
        verb.typed.isEmpty ? l10n.emptyAnswer : verb.typed,
        textColor,
      ),
      if (!verb.ok) ...[
        const FlesselGap.xs(),
        _buildLine(l10n.correctAnswerLabel, verb.correct, textColor),
      ],
    ];
  }

  Widget _buildTitle(String title, Color textColor) {
    return Text(
      title,
      style: FlesselFonts.contentXxlAccent.copyWith(color: textColor),
    );
  }

  Widget _buildLine(String label, String value, Color textColor) {
    return Text(
      '$label$_labelValueSeparator$value',
      style: FlesselFonts.contentL.copyWith(color: textColor),
    );
  }
}
