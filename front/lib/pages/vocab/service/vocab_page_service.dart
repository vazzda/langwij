import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/widgets/vocab/vocab.dart';

import '../model/vocab_fold_state.dart';
import 'vocab_fold_state_notifier_service.dart';

/// The main vocabulary screen's state and display data: which segment is
/// unfolded, and the segment sections with their decks.
class VocabPageService {
  VocabPageService._();

  /// Which segment is unfolded, for this app run. Changed through its
  /// notifier: `toggleSegmentFold`.
  static final foldState =
      AsyncNotifierProvider<VocabFoldStateNotifierService, VocabFoldState>(
    VocabFoldStateNotifierService.new,
  );

  static List<VocabSegmentSectionData> buildVocabSegmentSections({
    required Dictionary dictionary,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required Map<String, DeckProgress> deckProgressByDeckId,
    required Map<String, int> fullyStudiedTermCountByDeckId,
  }) {
    final decksByDeckId = dictionary.decksById;
    final segments = dictionary.vocabularyDeckSegments;
    final deckNumberByDeckId = _numberDecksInScreenOrder(segments);

    final segmentSections = <VocabSegmentSectionData>[];
    for (final segment in segments) {
      final segmentMeta = nativePack.vocabularyDeckSegmentMeta[segment.id];
      final decks =
          VocabDeckCardDataBuilderService.buildVocabDeckCardDataOfSegment(
        segment: segment,
        decksByDeckId: decksByDeckId,
        targetPack: targetPack,
        nativePack: nativePack,
        deckProgressByDeckId: deckProgressByDeckId,
        deckNumberByDeckId: deckNumberByDeckId,
      );
      segmentSections.add(
        VocabSegmentSectionData(
          segmentId: segment.id,
          name: segmentMeta?.name ?? segment.id,
          intro: segmentMeta?.intro,
          decks: decks,
          fullyStudiedTermCount: _countFullyStudiedTermsOfDecks(
            decks: decks,
            fullyStudiedTermCountByDeckId: fullyStudiedTermCountByDeckId,
          ),
        ),
      );
    }
    return segmentSections;
  }

  /// The terms studied to the full over all the decks. A deck never counts
  /// more of them than the terms it holds, so a term that has left the
  /// dictionary since it was studied cannot push the count past the deck's
  /// size.
  static int _countFullyStudiedTermsOfDecks({
    required List<VocabDeckCardData> decks,
    required Map<String, int> fullyStudiedTermCountByDeckId,
  }) {
    var fullyStudiedTermCount = 0;
    for (final deckCard in decks) {
      final storedCount = fullyStudiedTermCountByDeckId[deckCard.deck.id] ?? 0;
      fullyStudiedTermCount += math.min(storedCount, deckCard.cardCount);
    }
    return fullyStudiedTermCount;
  }

  /// Numbers the decks from 1 in the order the screen lists them: segment by
  /// segment, deck by deck.
  static Map<String, int> _numberDecksInScreenOrder(
    List<VocabularyDeckSegment> segments,
  ) {
    final deckNumberByDeckId = <String, int>{};
    for (final segment in segments) {
      for (final deckId in segment.deckIds) {
        deckNumberByDeckId[deckId] = deckNumberByDeckId.length + 1;
      }
    }
    return deckNumberByDeckId;
  }
}
