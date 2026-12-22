import 'deck_meta.dart';
import 'form_scheme.dart';
import 'lang_entry.dart';
import 'part_of_speech.dart';
import 'vocabulary_deck_segment_meta.dart';

class LanguagePack {
  const LanguagePack({
    required this.code,
    required this.labelKey,
    required this.translations,
    required this.totalTerms,
    this.formSchemesByPos = const {},
    this.deckMeta = const {},
    this.vocabularyDeckSegmentMeta = const {},
    required this.humanVerified,
  });

  final String code;
  final String labelKey;
  final Map<String, LangEntry> translations;

  /// The forms each type of word holds in this language, and how they read
  /// as a line. A type that holds no forms is absent.
  final Map<PartOfSpeech, WordFormScheme> formSchemesByPos;
  final int totalTerms;
  final Map<String, DeckMeta> deckMeta;

  /// The name and the intro of every vocabulary deck segment, the
  /// Specialized one among them, by the segment's id.
  final Map<String, VocabularyDeckSegmentMeta> vocabularyDeckSegmentMeta;
  final int humanVerified;

  /// The name of the vocabulary deck segment [segmentId] in this language;
  /// the segment's id where the language gives the segment no name.
  String nameOfVocabularyDeckSegment(String segmentId) =>
      vocabularyDeckSegmentMeta[segmentId]?.name ?? segmentId;

  int get translatedCount => translations.length;
  int get missingCount => totalTerms - translatedCount;
  bool get isComplete => translatedCount >= totalTerms;

  List<String> missingTerms(Set<String> allTermIds) {
    return allTermIds
        .where((id) => !translations.containsKey(id))
        .toList();
  }
}
