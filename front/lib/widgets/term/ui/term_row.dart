import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/features/quiz/ui/display_english.dart';

import 'term_actions_sheet.dart';

/// One term in a list of terms, the same row on every screen that lists
/// terms: the learned word and its meaning, or, where a typed answer is
/// given, what was typed and the right answer; under them, where it is
/// given, how far the term is studied, as a percent with the thin bar of
/// the studied share at its end side. The row has no ground of its own:
/// the list's card gives it. The gap between the rows of a list is the
/// row's own margin, under it, which the list turns on.
///
/// The row has two forms. The row of a list of terms shows three dots at
/// its end side, an icon whose tap opens the sheet of what can be done
/// with the term; the row opens it itself, so every list of terms has it.
/// The row of a list a term is picked from has no dots, and a tap anywhere
/// on it picks its term.
class LangwijTermRow extends StatelessWidget {
  /// The row of a list of terms, with the three dots.
  const LangwijTermRow({
    super.key,
    required this.card,
    this.typedAnswer,
    this.studiedPercent,
    this.hasMarginUnder = false,
  }) : _onPick = null;

  /// The row of a list a term is picked from: a tap anywhere on it calls
  /// [onPick].
  const LangwijTermRow.forPicking({
    super.key,
    required this.card,
    this.hasMarginUnder = false,
    required VoidCallback onPick,
  })  : typedAnswer = null,
        studiedPercent = null,
        _onPick = onPick;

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

  /// The card of the term: its learned word and its meaning.
  final CardModel card;

  /// What the learner typed for the term. Given, the row shows it with the
  /// right answer, in place of the line of word and meaning.
  final String? typedAnswer;

  /// How far the term is studied, 0 to 100. Given, the row shows the
  /// percent and the bar under its texts.
  final double? studiedPercent;

  /// Whether the row has the gap between rows under it, as its margin. A
  /// list turns it on for every row but its last.
  final bool hasMarginUnder;

  /// Called on a tap anywhere on the row of a list a term is picked from;
  /// null for the row of a list of terms.
  final VoidCallback? _onPick;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final typedAnswer = this.typedAnswer;
    final studiedPercent = this.studiedPercent;
    final onPick = _onPick;

    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (typedAnswer != null)
          _buildTypedAnswerWithRightAnswer(l10n, t, typedAnswer)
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
    // adds nothing to its height. The row a term is picked by has none.
    final Widget textsOfForm = onPick != null
        ? texts
        : Stack(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: _widthOfMoreArea,
                ),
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
    final Widget row = hasMarginUnder
        ? Padding(
            padding: EdgeInsets.only(
              bottom: FlesselLayout.gapValue(_marginUnder),
            ),
            child: textsOfForm,
          )
        : textsOfForm;
    if (onPick == null) return row;

    // The margin under the row takes the tap too, so a list of rows has no
    // strip between them that takes none.
    return GestureDetector(
      onTap: onPick,
      behavior: HitTestBehavior.opaque,
      child: row,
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

  /// What the learner typed, and under it the right answer with its
  /// meaning.
  Widget _buildTypedAnswerWithRightAnswer(
    AppLocalizations l10n,
    FlesselThemeData t,
    String typedAnswer,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${l10n.youWrote} ${typedAnswer.isEmpty ? l10n.emptyAnswer : typedAnswer}',
          style: FlesselFonts.contentL.copyWith(color: t.fg),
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
