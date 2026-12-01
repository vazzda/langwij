import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';

/// How much of the list is shown.
enum VocabCountedNameListLength {
  /// Always two lines tall: a shorter list leaves the rest empty, a longer
  /// one is cut with an ellipsis.
  preview,

  /// The whole list.
  full,
}

/// What the count of a counted name list counts.
enum _CountedThing { terms, decks }

/// A count followed by the names it covers, as one text:
/// "20 terms: one, two, three" or "4 decks: one, two, three, four".
class LangwijVocabCountedNameList extends StatelessWidget {
  /// A count of terms with the names it covers. The count is given apart,
  /// since the names may be fewer than the terms.
  const LangwijVocabCountedNameList({
    super.key,
    required this.l10n,
    required int termCount,
    required this.names,
    required this.length,
  })  : _count = termCount,
        _countedThing = _CountedThing.terms;

  /// A count of decks with their names. The count is that of the names.
  const LangwijVocabCountedNameList.ofDecks({
    super.key,
    required this.l10n,
    required List<String> deckNames,
    required this.length,
  })  : names = deckNames,
        _count = deckNames.length,
        _countedThing = _CountedThing.decks;

  static const int _previewLineCount = 2;
  static const String _separatorOfCountAndNames = ': ';
  static const String _separatorOfNames = ', ';

  final AppLocalizations l10n;
  final int _count;
  final _CountedThing _countedThing;
  final List<String> names;
  final VocabCountedNameListLength length;

  /// The count with the word for what it counts: "20 terms", "4 decks".
  String get _countLabel => switch (_countedThing) {
        _CountedThing.terms => l10n.vocab_termsCount(_count),
        _CountedThing.decks => l10n.vocab_decksCount(_count),
      };

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final namesStyle = FlesselFonts.contentCaption.copyWith(color: t.fg);
    final countWithNames = TextSpan(
      children: [
        TextSpan(
          text: _countLabel + _separatorOfCountAndNames,
          style: FlesselFonts.contentSAccent.copyWith(color: t.fg),
        ),
        TextSpan(text: names.join(_separatorOfNames), style: namesStyle),
      ],
    );

    return switch (length) {
      VocabCountedNameListLength.full => Text.rich(countWithNames),
      VocabCountedNameListLength.preview => Stack(
          children: [
            _buildHeightReservedForPreviewLines(namesStyle),
            Text.rich(
              countWithNames,
              maxLines: _previewLineCount,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
    };
  }

  /// An invisible text of exactly [_previewLineCount] empty lines; it gives
  /// the preview its fixed height.
  Widget _buildHeightReservedForPreviewLines(TextStyle namesStyle) {
    const lineBreak = '\n';

    return ExcludeSemantics(
      child: Text(
        lineBreak * (_previewLineCount - 1),
        maxLines: _previewLineCount,
        style: namesStyle,
      ),
    );
  }
}
