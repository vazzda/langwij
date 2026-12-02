import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/features/quiz/model/vocab_card.dart';
import 'package:langwij/features/quiz/model/word_form_line.dart';

import 'term_forms_sheet.dart';

/// The key forms of the word of a card as a short line in bold: the word
/// and, after commas, up to two of its forms. Where the word holds more
/// forms than the line shows, an ellipsis and a "show more" button follow;
/// a tap on the line or on the button opens the sheet with all the forms.
/// A pair of verbs has a line for each verb, one under the other. A card
/// whose word has nothing to show draws nothing.
class TermFormsLine extends StatelessWidget {
  const TermFormsLine({super.key, required this.card});

  static const String _formSeparator = ', ';
  static const String _markOfMoreForms = ' …';

  final VocabCard card;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final formLine in card.shownFormLines)
          _buildLine(context, formLine),
      ],
    );
  }

  Widget _buildLine(BuildContext context, WordFormLine formLine) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final lineStyle = FlesselFonts.contentBodyAccent.copyWith(color: t.fg);
    final keyFormsText = formLine.keyTexts.join(_formSeparator);

    if (!formLine.hasMoreThanKeyTexts) {
      return Text(keyFormsText, style: lineStyle);
    }

    void openSheet() => showTermFormsSheet(context, card);

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: FlesselLayout.gapXs,
      children: [
        GestureDetector(
          onTap: openSheet,
          behavior: HitTestBehavior.opaque,
          child: Text('$keyFormsText$_markOfMoreForms', style: lineStyle),
        ),
        FlesselTextButton(
          label: l10n.termCard_showMoreForms,
          size: FlesselSize.s,
          condensed: true,
          variant: FlesselVariant.accent,
          onPressed: openSheet,
        ),
      ],
    );
  }
}
