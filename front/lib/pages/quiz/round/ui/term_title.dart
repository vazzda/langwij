import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/shared/text_case/model/text_case.dart';

/// The word of a card as the card's title: its first letter a capital, in
/// the title font.
class TermTitle extends StatelessWidget {
  const TermTitle({super.key, required this.text});

  /// The word as the card holds it; the capital letter is given here.
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);

    return Text(
      LangwijTextCase.capitalizeFirstLetter(text),
      style: FlesselFonts.contentXxxlAccent.copyWith(color: t.fg),
    );
  }
}
