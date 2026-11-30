import '../../deck_card/model/vocab_deck_card_data.dart';
import '../model/vocab_refresh_deck_order.dart';

/// Picks the decks offered when a segment is refreshed.
class VocabRefreshDeckPickerService {
  VocabRefreshDeckPickerService._();

  /// The first [count] of the [decks] once they are sorted by the [order] in
  /// the [direction]. The given list is left as it is.
  static List<VocabDeckCardData> pickDecksToRefresh({
    required List<VocabDeckCardData> decks,
    required VocabRefreshDeckOrder order,
    required VocabRefreshSortDirection direction,
    required int count,
  }) {
    final sortedDecks = [...decks]..sort((firstDeck, secondDeck) {
        final ascendingComparison = switch (order) {
          VocabRefreshDeckOrder.byLevel =>
            _compareByLevel(firstDeck, secondDeck),
          VocabRefreshDeckOrder.byDate =>
            _compareByLastRoundDate(firstDeck, secondDeck),
        };
        return switch (direction) {
          VocabRefreshSortDirection.ascending => ascendingComparison,
          VocabRefreshSortDirection.descending => -ascendingComparison,
        };
      });
    return sortedDecks.take(count).toList();
  }

  /// The less trained deck first: by mastery, and by practice among decks of
  /// one mastery.
  static int _compareByLevel(
    VocabDeckCardData firstDeck,
    VocabDeckCardData secondDeck,
  ) {
    final masteryComparison = firstDeck.mastery.compareTo(secondDeck.mastery);
    if (masteryComparison != 0) return masteryComparison;
    return firstDeck.practice.compareTo(secondDeck.practice);
  }

  /// The longer untouched deck first. A deck with no round on record counts
  /// as the longest untouched.
  static int _compareByLastRoundDate(
    VocabDeckCardData firstDeck,
    VocabDeckCardData secondDeck,
  ) {
    final firstLastRoundDate = firstDeck.progress?.lastRoundDate;
    final secondLastRoundDate = secondDeck.progress?.lastRoundDate;
    if (firstLastRoundDate == null && secondLastRoundDate == null) return 0;
    if (firstLastRoundDate == null) return -1;
    if (secondLastRoundDate == null) return 1;
    return firstLastRoundDate.compareTo(secondLastRoundDate);
  }
}
