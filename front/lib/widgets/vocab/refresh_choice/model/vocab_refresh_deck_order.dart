/// What the decks offered for refreshing are sorted by.
enum VocabRefreshDeckOrder {
  /// By how far a deck is trained: its mastery, then its practice.
  byLevel,

  /// By the date of the deck's last round.
  byDate,
}

/// The direction the decks offered for refreshing are sorted in.
enum VocabRefreshSortDirection {
  /// The least trained deck, or the longest untouched one, comes first.
  ascending,

  /// The most trained deck, or the latest touched one, comes first.
  descending,
}
