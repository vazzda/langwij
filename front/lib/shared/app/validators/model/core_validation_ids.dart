class CoreValidationIds {
  const CoreValidationIds({
    required this.termIds,
    required this.posByTermId,
    required this.deckIds,
    required this.levelIds,
    required this.segmentIds,
  });

  final Set<String> termIds;

  /// The type of word of every term, as dictionary.json names it.
  final Map<String, String> posByTermId;
  final Set<String> deckIds;
  final Set<String> levelIds;
  final Set<String> segmentIds;
}
