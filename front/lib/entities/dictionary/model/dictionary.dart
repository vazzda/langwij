import 'term.dart';
import 'vocab_deck_model.dart';
import 'vocabulary_deck_segment.dart';

class Dictionary {
  const Dictionary({
    required this.terms,
    required this.decks,
    required this.vocabularyDeckSegments,
    required this.specializedDeckSegment,
  });

  static const String _termsJsonKey = 'terms';
  static const String _decksJsonKey = 'decks';
  static const String _vocabularyDeckSegmentsJsonKey = 'segments';
  static const String _specializedDeckSegmentJsonKey = 'specializedSegment';

  final Map<String, Term> terms;
  final List<VocabDeckModel> decks;

  /// The segments of the general vocabulary, in the order the learner meets
  /// them.
  final List<VocabularyDeckSegment> vocabularyDeckSegments;

  /// The segment of the Specialized decks, which stands apart from the
  /// general ones.
  final VocabularyDeckSegment specializedDeckSegment;

  Set<String> get termIds => terms.keys.toSet();

  Map<String, VocabDeckModel> get decksById =>
      {for (final deck in decks) deck.id: deck};

  /// Builds the dictionary from its two bundled documents: dictionary.json
  /// (terms) and segments.json (decks and segments).
  factory Dictionary.fromDictionaryAndSegmentsJson({
    required Map<String, dynamic> dictionaryJson,
    required Map<String, dynamic> segmentsJson,
  }) {
    return Dictionary(
      terms: _parseTermsByTermId(dictionaryJson),
      decks: _parseDecks(segmentsJson),
      vocabularyDeckSegments: _parseVocabularyDeckSegments(segmentsJson),
      specializedDeckSegment: VocabularyDeckSegment.fromJson(
        segmentsJson[_specializedDeckSegmentJsonKey] as Map<String, dynamic>,
      ),
    );
  }

  static Map<String, Term> _parseTermsByTermId(
    Map<String, dynamic> dictionaryJson,
  ) {
    final termsJson = dictionaryJson[_termsJsonKey] as Map<String, dynamic>;
    return termsJson.map(
      (termId, termJson) => MapEntry(
        termId,
        Term.fromJson(termId, termJson as Map<String, dynamic>),
      ),
    );
  }

  static List<VocabDeckModel> _parseDecks(Map<String, dynamic> segmentsJson) {
    final decksJson = segmentsJson[_decksJsonKey] as List<dynamic>;
    return decksJson
        .map(
          (deckJson) =>
              VocabDeckModel.fromJson(deckJson as Map<String, dynamic>),
        )
        .toList();
  }

  static List<VocabularyDeckSegment> _parseVocabularyDeckSegments(
    Map<String, dynamic> segmentsJson,
  ) {
    final segmentListJson =
        segmentsJson[_vocabularyDeckSegmentsJsonKey] as List<dynamic>;
    return segmentListJson
        .map(
          (segmentJson) => VocabularyDeckSegment.fromJson(
            segmentJson as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}
