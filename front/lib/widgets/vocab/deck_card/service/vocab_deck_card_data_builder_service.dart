import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/progress/progress.dart';

import '../model/vocab_deck_card_data.dart';
import '../model/vocab_deck_study_phase.dart';

/// Builds the display data of vocabulary decks from the dictionary, the two
/// language packs and the stored deck progress.
class VocabDeckCardDataBuilderService {
  VocabDeckCardDataBuilderService._();

  /// The display data of the decks of one segment, in the order the segment
  /// lists them. A deck the dictionary does not hold is passed over. A deck
  /// [deckNumberByDeckId] gives no number shows none.
  static List<VocabDeckCardData> buildVocabDeckCardDataOfSegment({
    required VocabularyDeckSegment segment,
    required Map<String, VocabDeckModel> decksByDeckId,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required Map<String, DeckProgress> deckProgressByDeckId,
    required Map<String, int> deckNumberByDeckId,
  }) {
    final deckCards = <VocabDeckCardData>[];
    for (final deckId in segment.deckIds) {
      final deck = decksByDeckId[deckId];
      if (deck == null) continue;
      deckCards.add(
        _buildVocabDeckCardData(
          deck: deck,
          name: nativePack.deckMeta[deck.id]?.name ?? deck.id,
          targetPack: targetPack,
          nativePack: nativePack,
          deckProgress: deckProgressByDeckId[deckId],
          deckNumber: deckNumberByDeckId[deckId],
        ),
      );
    }
    return deckCards;
  }

  /// The display data of the deck of the learner's saved terms, [deck],
  /// shown under [name]. No progress is stored for that deck: it shows as
  /// a deck not started, with no studied share, no practice and no last
  /// round.
  static VocabDeckCardData buildVocabDeckCardDataOfSavedTerms({
    required VocabDeckModel deck,
    required String name,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
  }) {
    return _buildVocabDeckCardData(
      deck: deck,
      name: name,
      targetPack: targetPack,
      nativePack: nativePack,
      deckProgress: null,
      deckNumber: null,
    );
  }

  /// A term makes a card only when both language packs translate it.
  static int countTermsTranslatedInBothLanguagePacks({
    required VocabDeckModel deck,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
  }) {
    return deck.termIds
        .where(
          (termId) =>
              targetPack.translations.containsKey(termId) &&
              nativePack.translations.containsKey(termId),
        )
        .length;
  }

  static VocabDeckCardData _buildVocabDeckCardData({
    required VocabDeckModel deck,
    required String name,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required DeckProgress? deckProgress,
    required int? deckNumber,
  }) {
    final studiedPercent = _studiedPercentOrNullWhenNotStarted(deckProgress);
    final practicePercent = deckProgress?.practice ?? 0.0;
    final mastery = deckProgress?.mastery ?? 0;
    return VocabDeckCardData(
      deck: deck,
      name: name,
      deckNumber: deckNumber,
      icon: deck.icon,
      cardCount: countTermsTranslatedInBothLanguagePacks(
        deck: deck,
        targetPack: targetPack,
        nativePack: nativePack,
      ),
      words: _collectPreviewWordsOfDeck(deck, targetPack),
      coverage: studiedPercent,
      progress: deckProgress,
      practice: practicePercent,
      mastery: mastery,
      studyPhase: _resolveStudyPhase(studiedPercent),
    );
  }

  static VocabDeckStudyPhase _resolveStudyPhase(int? studiedPercent) {
    if (studiedPercent == null || studiedPercent <= 0) {
      return VocabDeckStudyPhase.notStarted;
    }
    if (studiedPercent < ProgressConstants.coverageMax) {
      return VocabDeckStudyPhase.studying;
    }
    return VocabDeckStudyPhase.training;
  }

  static int? _studiedPercentOrNullWhenNotStarted(DeckProgress? deckProgress) {
    if (deckProgress == null || deckProgress.totalProgress <= 0) return null;
    return deckProgress.totalProgress.round();
  }

  static List<String> _collectPreviewWordsOfDeck(
    VocabDeckModel deck,
    LanguagePack targetPack,
  ) {
    final previewWords = <String>[];
    for (final termId in deck.termIds) {
      final targetEntry = targetPack.translations[termId];
      if (targetEntry == null) continue;
      previewWords.add(targetEntry.headword);
    }
    return previewWords;
  }
}
