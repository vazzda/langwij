/// A named run of vocabulary decks, as segments.json lists it: the general
/// segments under `segments`, the Specialized one apart under
/// `specializedSegment`. The main vocabulary screen shows the decks of the
/// general segments, segment by segment.
class VocabularyDeckSegment {
  const VocabularyDeckSegment({required this.id, required this.deckIds});

  final String id;
  final List<String> deckIds;

  factory VocabularyDeckSegment.fromJson(Map<String, dynamic> json) {
    return VocabularyDeckSegment(
      id: json['id'] as String,
      deckIds: (json['decks'] as List<dynamic>).cast<String>(),
    );
  }
}
