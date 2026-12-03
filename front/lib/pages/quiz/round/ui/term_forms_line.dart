import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/features/quiz/model/vocab_card.dart';
import 'package:langwij/features/quiz/model/word_form_line.dart';

import 'term_forms_sheet.dart';

/// The forms of the word of a card as a short line in bold: the first forms
/// of the word, with commas between them. The line stays one line long and
/// is cut with an ellipsis beyond that. A pair of verbs has a line for each
/// verb, one under the other.
///
/// At the end side of the row, beside the lines, stands a link that opens
/// the sheet with the tables of the forms; a tap on a line opens it too.
/// The link reads "more" where a line leaves out forms the word holds, and
/// then that line ends with an ellipsis; it reads "table" where the lines
/// show every form. A card whose word has nothing to show draws nothing.
class TermFormsLine extends StatelessWidget {
  const TermFormsLine({super.key, required this.card});

  static const String _formSeparator = ', ';
  static const String _markOfCutLine = ' …';
  static const int _maxLinesOfOneWord = 1;

  final VocabCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final formLines = card.shownFormLines;
    final hasTables = formLines.any((formLine) => formLine.groups.isNotEmpty);
    final isAnyLineCut = formLines.any((formLine) => formLine.isCut);
    void openSheet() => showTermFormsSheet(context, card);

    final lines = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final formLine in formLines)
          _buildLine(context, formLine, onTap: hasTables ? openSheet : null),
      ],
    );
    if (!hasTables) return lines;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: lines),
        const FlesselGap.s(),
        _buildSheetLink(
          context,
          label: isAnyLineCut
              ? l10n.termCard_showMoreForms
              : l10n.termCard_viewFormsTable,
          onTap: openSheet,
        ),
        // Keeps the link a little off the end side of the card.
        const FlesselGap.xs(),
      ],
    );
  }

  /// One word's forms as one line of text; with [onTap] the line acts on a
  /// tap.
  Widget _buildLine(
    BuildContext context,
    WordFormLine formLine, {
    required VoidCallback? onTap,
  }) {
    final t = FlesselThemes.of(context);
    final formsText = formLine.lineTexts.join(_formSeparator);
    final lineText = Text(
      formLine.isCut ? '$formsText$_markOfCutLine' : formsText,
      maxLines: _maxLinesOfOneWord,
      overflow: TextOverflow.ellipsis,
      style: FlesselFonts.contentBodyAccent.copyWith(color: t.fg),
    );
    if (onTap == null) return lineText;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: lineText,
    );
  }

  /// The link to the sheet of forms: text in the colour of the lines beside
  /// it, italic and underlined, with no padding, so it is as low as a line
  /// of forms.
  ///
  /// The underline is added to the font style here. The library holds no
  /// underlined style, and by its rule only the colour of a style is set in
  /// place; this one addition is an accepted exception.
  Widget _buildSheetLink(
    BuildContext context, {
    required String label,
    required VoidCallback onTap,
  }) {
    final t = FlesselThemes.of(context);
    final linkColor = t.fg;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Text(
        label,
        style: FlesselFonts.contentBodyAccentItalic.copyWith(
          color: linkColor,
          decoration: TextDecoration.underline,
          decorationColor: linkColor,
        ),
      ),
    );
  }
}
