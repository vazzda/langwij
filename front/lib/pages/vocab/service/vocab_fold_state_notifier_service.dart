import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/shared/app/config/config.dart';

import '../model/vocab_fold_state.dart';

/// Holds the fold state of the main vocabulary screen for one app run.
///
/// The state starts from the training history: the segment of the deck
/// trained last, or the first segment while nothing was trained. It is
/// worked out once and then changes only by the learner's taps, so a
/// finished round does not rearrange the screen.
class VocabFoldStateNotifierService extends AsyncNotifier<VocabFoldState> {
  @override
  Future<VocabFoldState> build() async {
    _startOverWhenTargetLanguageChanges();
    return _foldStateFromTrainingHistory(
      dictionary: await ref.read(DictionaryService.dictionary.future),
      deckProgressByDeckId:
          await ref.read(ProgressService.allDeckProgress.future),
    );
  }

  /// Every target language has its own training history.
  void _startOverWhenTargetLanguageChanges() {
    ref.watch(
      ConfigService.languageSettings.select(
        (languageSettings) => languageSettings.valueOrNull?.targetLang,
      ),
    );
  }

  /// Folds the tapped segment when it is the unfolded one. Otherwise unfolds
  /// it, which folds the segment unfolded before, so at most one is unfolded.
  Future<void> toggleSegmentFold(String tappedSegmentId) async {
    final currentFoldState = await future;
    final isTappedSegmentUnfolded =
        tappedSegmentId == currentFoldState.unfoldedSegmentId;
    state = AsyncData(
      VocabFoldState(
        unfoldedSegmentId: isTappedSegmentUnfolded ? null : tappedSegmentId,
      ),
    );
  }

  /// The segment holding the deck trained last. While no deck of any segment
  /// was trained: the first segment.
  static VocabFoldState _foldStateFromTrainingHistory({
    required Dictionary dictionary,
    required Map<String, DeckProgress> deckProgressByDeckId,
  }) {
    final segments = dictionary.vocabularyDeckSegments;

    String? lastTrainedSegmentId;
    DateTime? lastRoundDateOfLastTrainedSegment;
    for (final segment in segments) {
      final lastRoundDateOfSegment = _lastRoundDateOfSegment(
        segment: segment,
        deckProgressByDeckId: deckProgressByDeckId,
      );
      if (lastRoundDateOfSegment == null) continue;
      if (lastRoundDateOfLastTrainedSegment == null ||
          lastRoundDateOfSegment.isAfter(lastRoundDateOfLastTrainedSegment)) {
        lastRoundDateOfLastTrainedSegment = lastRoundDateOfSegment;
        lastTrainedSegmentId = segment.id;
      }
    }

    return VocabFoldState(
      unfoldedSegmentId: lastTrainedSegmentId ?? segments.firstOrNull?.id,
    );
  }

  /// The date of the most recent round over the decks of the segment; null
  /// while no deck of the segment has had a round.
  static DateTime? _lastRoundDateOfSegment({
    required VocabularyDeckSegment segment,
    required Map<String, DeckProgress> deckProgressByDeckId,
  }) {
    DateTime? latestRoundDate;
    for (final deckId in segment.deckIds) {
      final lastRoundDate = deckProgressByDeckId[deckId]?.lastRoundDate;
      if (lastRoundDate == null) continue;
      if (latestRoundDate == null || lastRoundDate.isAfter(latestRoundDate)) {
        latestRoundDate = lastRoundDate;
      }
    }
    return latestRoundDate;
  }
}
