import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/promo_icon_card/ui/promo_icon_card.dart';
import '../../deck_card/model/vocab_deck_card_data.dart';
import '../../deck_card/ui/vocab_deck_list.dart';
import '../model/vocab_refresh_deck_order.dart';
import '../service/vocab_refresh_deck_picker_service.dart';

/// What the learner can pick to train when refreshing a segment: a card
/// with a mix of terms from finished decks and, under it, a card with a few
/// of the segment's fully studied decks, joined as the decks of a level are
/// joined on the main page. A row at the top of that card chooses what the
/// decks are sorted by and in which direction; the first few in that order
/// are shown, and a tap on one is reported.
///
/// PLACEHOLDER in part. The mix has no action yet, and the mix row, the word
/// between the cards and the sorting row carry English sample texts, outside
/// the translation files. They are to get their real content.
class LangwijVocabRefreshChoice extends StatefulWidget {
  const LangwijVocabRefreshChoice({
    super.key,
    required this.fullyStudiedDecks,
    required this.l10n,
    required this.onDeckTap,
  });

  /// The fully studied decks of the segment, of which a few are offered.
  final List<VocabDeckCardData> fullyStudiedDecks;

  final AppLocalizations l10n;

  /// Called with the deck the learner tapped.
  final void Function(VocabDeckCardData deckCard) onDeckTap;

  @override
  State<LangwijVocabRefreshChoice> createState() =>
      _LangwijVocabRefreshChoiceState();
}

class _LangwijVocabRefreshChoiceState
    extends State<LangwijVocabRefreshChoice> {
  static const String _mockMixName = 'Mix';
  static const String _mockMixDescription =
      '20 random terms from the decks you have finished';
  static const String _mockOrTitle = 'or';
  static const String _mockByLevelName = 'By level';
  static const String _mockByDateName = 'By date';

  /// How many decks are offered under the sorting row.
  static const int _offeredDeckCount = 3;

  VocabRefreshDeckOrder _deckOrder = VocabRefreshDeckOrder.byLevel;
  VocabRefreshSortDirection _sortDirection = VocabRefreshSortDirection.ascending;

  @override
  Widget build(BuildContext context) {
    final offeredDecks = VocabRefreshDeckPickerService.pickDecksToRefresh(
      decks: widget.fullyStudiedDecks,
      order: _deckOrder,
      direction: _sortDirection,
      count: _offeredDeckCount,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildMockOfMixRow(context),
        const FlesselGap.s(),
        _buildMockOfOrTitle(context),
        const FlesselGap.s(),
        FlesselCard(
          margin: FlesselSize.none,
          padding: FlesselSize.none,
          // The card control pads all four sides alike, so its padding is
          // taken off and given here instead: the smaller one above and
          // below, the card's usual one at the sides.
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: FlesselLayout.cardPadding(FlesselSize.m),
              vertical: FlesselLayout.cardPadding(FlesselSize.xs),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSortingRow(),
                if (offeredDecks.isNotEmpty) ...[
                  const FlesselGap.l(),
                  LangwijVocabDeckList(
                    decks: offeredDecks,
                    l10n: widget.l10n,
                    onDeckTap: widget.onDeckTap,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The word between the two cards, as a title of its own: it tells that
  /// the mix and the decks are two separate choices.
  Widget _buildMockOfOrTitle(BuildContext context) {
    final t = FlesselThemes.of(context);

    return Text(
      _mockOrTitle,
      textAlign: TextAlign.center,
      style: FlesselFonts.contentTitle.copyWith(color: t.fg),
    );
  }

  /// The row at the top of the card of decks: the group that chooses what
  /// the decks are sorted by and, at the far end, the group that chooses the
  /// direction. In each group one button is always chosen.
  Widget _buildSortingRow() {
    return Row(
      children: [
        FlesselButtonGroup(
          size: FlesselSize.s,
          items: [
            for (final deckOrder in VocabRefreshDeckOrder.values)
              FlesselButtonGroupItem(label: _mockNameOf(deckOrder)),
          ],
          selectedIndices: {_deckOrder.index},
          onChanged: (chosenIndices) {
            final chosenIndex = _newlyChosenIndexIn(chosenIndices);
            if (chosenIndex == null) return;
            setState(() {
              _deckOrder = VocabRefreshDeckOrder.values[chosenIndex];
            });
          },
        ),
        const Spacer(),
        FlesselButtonGroup(
          size: FlesselSize.s,
          items: [
            for (final sortDirection in VocabRefreshSortDirection.values)
              FlesselButtonGroupItem(icon: _iconOf(sortDirection)),
          ],
          selectedIndices: {_sortDirection.index},
          onChanged: (chosenIndices) {
            final chosenIndex = _newlyChosenIndexIn(chosenIndices);
            if (chosenIndex == null) return;
            setState(() {
              _sortDirection = VocabRefreshSortDirection.values[chosenIndex];
            });
          },
        ),
      ],
    );
  }

  /// The place of the button a group reports as newly chosen. A tap on the
  /// button already chosen hands back an empty choice; null is given for it,
  /// so that the caller keeps that button chosen.
  int? _newlyChosenIndexIn(Set<int> chosenIndices) =>
      chosenIndices.isEmpty ? null : chosenIndices.single;

  String _mockNameOf(VocabRefreshDeckOrder deckOrder) => switch (deckOrder) {
        VocabRefreshDeckOrder.byLevel => _mockByLevelName,
        VocabRefreshDeckOrder.byDate => _mockByDateName,
      };

  IconData _iconOf(VocabRefreshSortDirection sortDirection) =>
      switch (sortDirection) {
        VocabRefreshSortDirection.ascending => PhosphorIconsRegular.arrowUp,
        VocabRefreshSortDirection.descending => PhosphorIconsRegular.arrowDown,
      };

  /// The icon of the mix, on its button and behind its card.
  static const IconData _mixIcon = PhosphorIconsRegular.shuffle;

  /// The icon drawn behind the end side of the mix card, with all that sets
  /// its look. It takes the colour the card's ground begins with, as the
  /// icons of the notes do. Each value is set by hand and nothing scales it.
  static const PromoCardBackgroundIcon _mixBackgroundIcon =
      PromoCardBackgroundIcon(
    iconData: _mixIcon,
    size: 120.0,
    opacity: 0.4,
    anchor: PromoCardIconAnchor.bottom,
    shiftPastSideEdge: 10.0,
    shiftVertical: 28.0,
  );

  /// The mix on a promo card: a name with a line under it and, at the end
  /// side, a large accent button with the mix icon; the same icon lies
  /// behind the card's end side.
  Widget _buildMockOfMixRow(BuildContext context) {
    final t = FlesselThemes.of(context);
    final textColor = t.surface21.regular.fg;

    return LangwijPromoIconCard(
      margin: FlesselSize.none,
      endIcon: _mixBackgroundIcon,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _mockMixName,
                  style: FlesselFonts.displayL.copyWith(color: textColor),
                ),
                const FlesselGap.xs(),
                Text(
                  _mockMixDescription,
                  style: FlesselFonts.contentSAccent.copyWith(
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          const FlesselGap.s(),
          FlesselButton(
            icon: _mixIcon,
            variant: FlesselVariant.accent,
            size: FlesselSize.l,
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
