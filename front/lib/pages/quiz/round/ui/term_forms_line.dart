import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/features/quiz/model/vocab_card.dart';
import 'package:langwij/features/quiz/model/word_form_line.dart';

import 'term_forms_sheet.dart';
import 'term_labelled_line.dart';

/// The forms of the word of a card behind their label, in bold: the first
/// forms of the word, with commas between them. The line takes two rows at
/// most and is cut with an ellipsis beyond that. A pair of verbs shows the
/// forms of its imperfective verb.
///
/// At the end side of the row, beside the line, stands an icon button that
/// opens the sheet with the tables of the forms; a tap on the line opens it
/// too. A line that leaves out forms the word holds ends with an ellipsis.
/// A word with no tables has the line alone, and a card whose word has
/// nothing to show draws nothing.
class TermFormsLine extends StatelessWidget {
  const TermFormsLine({super.key, required this.card});

  static const String _formSeparator = ', ';
  static const String _markOfCutLine = ' …';
  static const int _maxRowsOfLine = 2;

  final VocabCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final formLine = card.shownFormLine;
    if (formLine == null) return const SizedBox.shrink();

    final hasTables = formLine.groups.isNotEmpty;
    void openSheet() => showTermFormsSheet(context, card);

    final line = _buildLine(
      l10n,
      formLine,
      onTap: hasTables ? openSheet : null,
    );
    if (!hasTables) return line;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: line),
        const FlesselGap.s(),
        _buildSheetButton(
          label: formLine.isCut
              ? l10n.termCard_showMoreForms
              : l10n.termCard_viewFormsTable,
          onPressed: openSheet,
        ),
      ],
    );
  }

  /// The forms as one line of text behind their label; with [onTap] the
  /// line acts on a tap.
  Widget _buildLine(
    AppLocalizations l10n,
    WordFormLine formLine, {
    required VoidCallback? onTap,
  }) {
    final formsText = formLine.lineTexts.join(_formSeparator);
    final line = TermLabelledLine(
      label: l10n.termCard_variants,
      runs: [
        (
          text: formLine.isCut ? '$formsText$_markOfCutLine' : formsText,
          isAccented: true,
        ),
      ],
      maxLines: _maxRowsOfLine,
    );
    if (onTap == null) return line;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: line,
    );
  }

  /// The button that opens the sheet of forms: an accented icon button of
  /// the size of the card's sound button. [label] is what a screen reader
  /// calls it: "more" where the line is cut, "table" where it shows every
  /// form.
  Widget _buildSheetButton({
    required String label,
    required VoidCallback onPressed,
  }) {
    return Semantics(
      label: label,
      button: true,
      child: FlesselButton(
        variant: FlesselVariant.accent,
        icon: PhosphorIcons.table(),
        size: FlesselSize.m,
        onPressed: onPressed,
      ),
    );
  }
}
