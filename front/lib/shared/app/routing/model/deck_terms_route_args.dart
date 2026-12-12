/// What the route of a deck's terms is opened with: the deck whose terms
/// are listed.
sealed class DeckTermsRouteArgs {
  const DeckTermsRouteArgs();
}

/// A deck of the dictionary, and the name the screen shows for it.
final class DictionaryDeckTermsRouteArgs extends DeckTermsRouteArgs {
  const DictionaryDeckTermsRouteArgs({
    required this.deckId,
    required this.deckTitle,
  });

  final String deckId;

  /// The name of the deck, as the list of decks shows it.
  final String deckTitle;
}

/// The deck of the terms the learner saved. The screen names it itself.
final class SavedDeckTermsRouteArgs extends DeckTermsRouteArgs {
  const SavedDeckTermsRouteArgs();
}
