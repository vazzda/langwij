import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

/// One run of the text of a labelled line: an accented run stands upright
/// in the accent weight, any other in italic as the label does.
typedef TermLineRun = ({String text, bool isAccented});

/// A line of the term card behind its label, "Example:" and its like: the
/// label in italic, then the text the label names, run by run. With
/// [maxLines] the line is cut with an ellipsis beyond that many rows.
class TermLabelledLine extends StatelessWidget {
  const TermLabelledLine({
    super.key,
    required this.label,
    required this.runs,
    this.maxLines,
  });

  static const String _labelValueSeparator = ' ';

  /// The label as the language files hold it, its colon included.
  final String label;

  /// The text after the label.
  final List<TermLineRun> runs;

  /// How many rows the line takes at most; null for a line of any length.
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final italicStyle =
        FlesselFonts.contentBodyAccentItalic.copyWith(color: t.fg);
    final accentedStyle = FlesselFonts.contentBodyAccent.copyWith(color: t.fg);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$label$_labelValueSeparator', style: italicStyle),
          for (final run in runs)
            TextSpan(
              text: run.text,
              style: run.isAccented ? accentedStyle : italicStyle,
            ),
        ],
      ),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
