import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/features/quiz/ui/display_english.dart';

import 'term_actions_sheet.dart';

/// One term in a list of terms, the same row on every screen that lists
/// terms: the learned word and its meaning, or, where typed answers are
/// given, what was typed, on one line, and the right answer; under them,
/// where it is
/// given, how far the term is studied, as a percent with the thin bar of
/// the studied share at its end side. The row has no ground of its own:
/// the list's card gives it. The gap between the rows of a list is the
/// row's own margin, under it, which the list turns on.
///
/// The row shows three dots at its end side, an icon whose tap opens the
/// sheet of what can be done with the term; the row opens it itself, so
/// every list of terms has it.
class LangwijTermRow extends StatelessWidget {
  const LangwijTermRow({
    super.key,
    required this.card,
    this.typedAnswers = const [],
    this.studiedPercent,
    this.hasMarginUnder = false,
  });

  static const double _fullPercent = 100.0;

  /// The size of the three dots.
  static const double _moreIconSize = FlesselLayout.iconM;

  /// The width of the strip at the end side of the row that holds the
  /// three dots and takes their tap: the icon and the room between it and
  /// the texts.
  static const double _widthOfMoreArea = _moreIconSize + FlesselLayout.gapL;

  /// The size of the margin under a row that has one.
  static const FlesselSize _marginUnder = FlesselSize.m;

  /// What stands between the learned word and its meaning.
  static const String _separatorOfWordAndMeaning = ': ';

  /// What stands between the right answer and its meaning in the row of a
  /// typed answer.
  static const String _separatorOfRightAnswerAndMeaning = ' → ';

  /// What stands between two typed answers on their line.
  static const String _separatorOfTypedAnswers = ', ';

  /// How many lines the typed answers take at most; what does not fit is
  /// cut with three dots.
  static const int _lineCountOfTypedAnswers = 1;

  /// The card of the term: its learned word and its meaning.
  final CardModel card;

  /// Every answer the learner typed wrong for the term, in the order typed.
  /// Given, the row shows them on one line with the right answer under it,
  /// in place of the line of word and meaning.
  final List<String> typedAnswers;

  /// How far the term is studied, 0 to 100. Given, the row shows the
  /// percent and the bar under its texts.
  final double? studiedPercent;

  /// Whether the row has the gap between rows under it, as its margin. A
  /// list turns it on for every row but its last.
  final bool hasMarginUnder;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final studiedPercent = this.studiedPercent;

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (typedAnswers.isNotEmpty)
          _buildTypedAnswersWithRightAnswer(l10n, t)
        else
          _buildWordWithMeaning(l10n, t),
        if (studiedPercent != null) ...[
          const FlesselGap.xs(),
          _buildStudiedPercentWithBar(l10n, t, studiedPercent),
        ],
      ],
    );
    // The three dots stand in a strip at the end side, as high as the
    // texts, which they leave room for. The strip lies over the row and
    // adds nothing to its height.
    final textsWithMoreIcon = Stack(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: _widthOfMoreArea),
          child: texts,
        ),
        PositionedDirectional(
          top: 0,
          bottom: 0,
          end: 0,
          width: _widthOfMoreArea,
          child: _buildMoreIcon(context, t),
        ),
      ],
    );
    if (!hasMarginUnder) return textsWithMoreIcon;

    return Padding(
      padding: EdgeInsets.only(bottom: FlesselLayout.gapValue(_marginUnder)),
      child: textsWithMoreIcon,
    );
  }

  /// The three dots, at the end edge of their strip and at the middle of
  /// its height: an icon, not a button. The whole strip takes the tap,
  /// which opens the sheet of what can be done with the term.
  Widget _buildMoreIcon(BuildContext context, FlesselThemeData t) {
    return GestureDetector(
      onTap: () => showLangwijTermActionsSheet(context, card: card),
      behavior: HitTestBehavior.opaque,
      child: Align(
        alignment: AlignmentDirectional.centerEnd,
        child: Icon(
          PhosphorIconsBold.dotsThreeVertical,
          size: _moreIconSize,
          color: t.fg,
        ),
      ),
    );
  }

  /// The learned word, the separator and the meaning as one running text:
  /// a long one goes on to further lines from the row's start edge.
  Widget _buildWordWithMeaning(AppLocalizations l10n, FlesselThemeData t) {
    final meaningStyle = FlesselFonts.contentL.copyWith(color: t.fg);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: card.targetAnswer,
            style: FlesselFonts.contentLAccent.copyWith(color: t.fg),
          ),
          TextSpan(text: _separatorOfWordAndMeaning, style: meaningStyle),
          TextSpan(
            text: displayNativeForCard(card, l10n),
            style: meaningStyle,
          ),
        ],
      ),
    );
  }

  /// What the learner typed, on one line, and under it the right answer
  /// with its meaning.
  Widget _buildTypedAnswersWithRightAnswer(
    AppLocalizations l10n,
    FlesselThemeData t,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${l10n.youWrote} ${_joinTypedAnswers(l10n)}',
          style: FlesselFonts.contentL.copyWith(color: t.fg),
          maxLines: _lineCountOfTypedAnswers,
          overflow: TextOverflow.ellipsis,
        ),
        const FlesselGap.xs(),
        Text(
          '${l10n.correctAnswerLabel} ${card.targetAnswer}'
          '$_separatorOfRightAnswerAndMeaning'
          '${displayNativeForCard(card, l10n)}',
          style: FlesselFonts.contentLAccent.copyWith(color: t.fg),
        ),
      ],
    );
  }

  /// The typed answers one after another, with the separator between them;
  /// an answer typed as nothing reads as the empty answer.
  String _joinTypedAnswers(AppLocalizations l10n) {
    return typedAnswers
        .map(
          (typedAnswer) =>
              typedAnswer.isEmpty ? l10n.emptyAnswer : typedAnswer,
        )
        .join(_separatorOfTypedAnswers);
  }

  /// The percent of the studied value and, at its end side, the thin bar
  /// of the studied share, the one the card of a deck shows.
  Widget _buildStudiedPercentWithBar(
    AppLocalizations l10n,
    FlesselThemeData t,
    double studiedPercent,
  ) {
    return Row(
      children: [
        _buildPercentLabel(l10n, t, studiedPercent),
        const FlesselGap.s(),
        Expanded(
          child: FlesselProgressBar(
            value: (studiedPercent / _fullPercent).clamp(0.0, 1.0),
            mode: FlesselProgressBarMode.compact,
            variant: FlesselProgressBarVariant.accent,
          ),
        ),
      ],
    );
  }

  /// The percent, at the end side of a box as wide as the widest percent
  /// there is. The widest percent is laid out unseen to give the box its
  /// width, so the bars of all rows start on one line whatever the font
  /// size.
  Widget _buildPercentLabel(
    AppLocalizations l10n,
    FlesselThemeData t,
    double studiedPercent,
  ) {
    // The font of the labels in the sheet of a deck.
    final labelStyle = FlesselFonts.contentSAccent.copyWith(color: t.fg);

    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Text(
            l10n.percentValue(_fullPercent.round()),
            style: labelStyle,
          ),
        ),
        Text(
          l10n.percentValue(studiedPercent.round()),
          style: labelStyle,
        ),
      ],
    );
  }
}
