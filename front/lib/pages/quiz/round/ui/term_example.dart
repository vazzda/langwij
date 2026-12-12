import 'package:flutter/material.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';

import 'term_labelled_line.dart';

/// The example sentence of a term behind its label, in italic; the term's
/// own word, the marked run, stands upright in the accent weight.
class TermExample extends StatelessWidget {
  const TermExample({super.key, required this.example});

  /// The example as it stands in the translation files, marks included.
  final String example;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return TermLabelledLine(
      label: l10n.termCard_example,
      runs: [
        for (final segment in TermNoteSegment.splitNoteIntoSegments(example))
          (text: segment.text, isAccented: segment.isMarked),
      ],
    );
  }
}
