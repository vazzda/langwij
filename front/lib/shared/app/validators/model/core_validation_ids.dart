class CoreValidationIds {
  const CoreValidationIds({
    required this.termIds,
    required this.posByTermId,
    required this.deckIds,
    required this.segmentIds,
  });

  final Set<String> termIds;

  /// The type of word of every term, as dictionary.json names it.
  final Map<String, String> posByTermId;
  final Set<String> deckIds;

  /// The ids of every segment of segments.json, the Specialized one among
  /// them.
  final Set<String> segmentIds;
}
