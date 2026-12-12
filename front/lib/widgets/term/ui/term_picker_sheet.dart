import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/entities/group/group.dart';

import 'term_row.dart';

/// Shows a modal with a list of terms to pick one from, under [title]: a
/// row for each of [cards], in their order, with no studied share. A tap
/// on a row closes the modal and gives the row's card; a modal closed any
/// other way gives none. The list scrolls where it is taller than the
/// modal.
Future<CardModel?> showLangwijTermPickerSheet(
  BuildContext context, {
  required String title,
  required List<CardModel> cards,
}) {
  return showFlesselDraggableBottomSheet<CardModel>(
    context: context,
    title: title,
    builder: (sheetContext, scrollController) => ListView(
      controller: scrollController,
      // The sheet pads its content itself.
      padding: EdgeInsets.zero,
      children: [
        // Every row but the last has the gap between rows under it.
        for (final (cardIndex, card) in cards.indexed)
          LangwijTermRow.forPicking(
            card: card,
            hasMarginUnder: cardIndex < cards.length - 1,
            onPick: () => Navigator.of(sheetContext).pop(card),
          ),
      ],
    ),
  );
}
