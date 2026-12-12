/// What the route of a deck's terms is opened with: the deck whose terms
/// are listed, and the name the screen shows for it.
class DeckTermsRouteArgs {
  const DeckTermsRouteArgs({required this.deckId, required this.deckTitle});

  final String deckId;

  /// The name of the deck, as the list of decks shows it.
  final String deckTitle;
}
