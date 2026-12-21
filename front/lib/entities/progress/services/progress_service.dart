import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/entities/dictionary/@x/progress.dart';
import 'package:langwij/shared/app/config/config.dart';
import '../model/card_result.dart';
import '../model/quiz_mode.dart';
import '../model/deck_progress.dart';
import '../model/progress_calculator.dart';
import 'progress_internal_service.dart';

class ProgressService {
  ProgressService(this._ref);
  final Ref _ref;

  static const double _fullPercent = 100.0;

  /// The studied share of a deck that has no entry among the progress of
  /// the decks: nothing of it is studied.
  static const double _studiedPercentOfDeckWithoutProgress = 0.0;

  static final instance = Provider((ref) => ProgressService(ref));

  /// The progress of every deck in the language being learned, by deck id.
  ///
  /// The studied share of a vocabulary deck is not stored: it is worked out
  /// here, and only here, from the studied values of the deck's terms.
  /// Practice, finished practices and dates come from the deck's stored
  /// record. A record that belongs to no vocabulary deck, that of a drill
  /// of the tools, keeps the share stored with it. A vocabulary deck with
  /// no record and no studied term has no entry.
  static final allDeckProgress = FutureProvider<Map<String, DeckProgress>>((ref) async {
    ref.watch(ProgressInternalService.revision);
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    final repo = await ref.watch(ProgressInternalService.deckProgressRepository.future);
    final dictionary = await ref.watch(DictionaryService.dictionary.future);

    final storedProgressByDeckId =
        await repo.getAllProgress(langSettings.targetLang);
    final studiedValueByTermIdByDeckId =
        await repo.getTermCoveragesByDeck(langSettings.targetLang);

    final progressByDeckId = {...storedProgressByDeckId};
    for (final deck in dictionary.decks) {
      final studiedPercent = ProgressCalculator.calculateStudiedPercentOfDeck(
        termIdsOfDeck: deck.termIds,
        studiedValueByTermId:
            studiedValueByTermIdByDeckId[deck.id] ?? const {},
      );
      final storedProgress = storedProgressByDeckId[deck.id];
      if (storedProgress == null && studiedPercent <= 0) continue;

      progressByDeckId[deck.id] =
          (storedProgress ?? DeckProgress(deckId: deck.id))
              .copyWith(progress: studiedPercent);
    }
    return progressByDeckId;
  });

  /// The ids of the general vocabulary segments studied without a gap from
  /// the first, in the language being learned: going through the segments
  /// in their order, every segment each deck of which is fully studied, up
  /// to the first segment that holds a deck not fully studied. That segment
  /// and every segment after it are not among them, however far they are
  /// studied.
  static final idsOfLeadingFullyStudiedVocabularySegments =
      FutureProvider<Set<String>>((ref) async {
    final dictionary = await ref.watch(DictionaryService.dictionary.future);
    final progressByDeckId = await ref.watch(allDeckProgress.future);
    return _collectIdsOfLeadingFullyStudiedSegments(
      dictionary: dictionary,
      progressByDeckId: progressByDeckId,
    );
  });

  static Set<String> _collectIdsOfLeadingFullyStudiedSegments({
    required Dictionary dictionary,
    required Map<String, DeckProgress> progressByDeckId,
  }) {
    final idsOfLeadingFullyStudiedSegments = <String>{};
    for (final segment in dictionary.vocabularyDeckSegments) {
      final isSegmentFullyStudied = segment.deckIds.every(
        (deckId) => ProgressCalculator.isDeckFullyStudied(
          studiedPercentOfDeck: progressByDeckId[deckId]?.progress ??
              _studiedPercentOfDeckWithoutProgress,
        ),
      );
      if (!isSegmentFullyStudied) break;
      idsOfLeadingFullyStudiedSegments.add(segment.id);
    }
    return idsOfLeadingFullyStudiedSegments;
  }

  /// How many terms of each deck are studied to the full in the language
  /// being learned, by deck id. A deck without such a term has no entry.
  static final fullyStudiedTermCountByDeckId =
      FutureProvider<Map<String, int>>((ref) async {
    ref.watch(ProgressInternalService.revision);
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    final repo = await ref.watch(ProgressInternalService.deckProgressRepository.future);
    return repo.getFullyStudiedTermCountsByDeck(langSettings.targetLang);
  });

  /// The studied value of each term of one deck that has one, 0 to 100, in
  /// the language being learned, by term id; the deck is given by its id.
  /// A term no round has asked yet has no entry.
  static final studiedValueByTermIdOfDeck =
      FutureProvider.family<Map<String, double>, String>((ref, deckId) async {
    ref.watch(ProgressInternalService.revision);
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    final repo = await ref.watch(ProgressInternalService.deckProgressRepository.future);
    return repo.getTermCoverages(langSettings.targetLang, deckId);
  });

  /// The studied value of every term that has one, 0 to 100, in the
  /// language being learned, by term id, whatever deck the term stands in.
  /// A term that stands in several decks has the highest of its values. A
  /// term no round has asked yet has no entry.
  static final studiedValueByTermId =
      FutureProvider<Map<String, double>>((ref) async {
    ref.watch(ProgressInternalService.revision);
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    final repo = await ref.watch(ProgressInternalService.deckProgressRepository.future);
    final studiedValueByTermIdByDeckId =
        await repo.getTermCoveragesByDeck(langSettings.targetLang);

    final highestStudiedValueByTermId = <String, double>{};
    for (final studiedValueByTermIdOfOneDeck
        in studiedValueByTermIdByDeckId.values) {
      for (final MapEntry(key: termId, value: studiedValue)
          in studiedValueByTermIdOfOneDeck.entries) {
        final highestSoFar = highestStudiedValueByTermId[termId];
        if (highestSoFar == null || studiedValue > highestSoFar) {
          highestStudiedValueByTermId[termId] = studiedValue;
        }
      }
    }
    return highestStudiedValueByTermId;
  });

  /// How far each language with any studied term is studied, from 0.0 to
  /// 1.0, by the language's code: the mean studied share of the vocabulary
  /// decks, each share worked out from the deck's terms.
  static final allLanguagesProgress = FutureProvider<Map<String, double>>((ref) async {
    ref.watch(ProgressInternalService.revision);
    final repo = await ref.watch(ProgressInternalService.deckProgressRepository.future);
    final dict = ref.watch(DictionaryService.dictionary).valueOrNull;
    final decks = dict?.decks ?? const [];
    if (decks.isEmpty) return {};

    final studiedValueByTermIdByDeckIdByLang =
        await repo.getTermCoveragesByDeckOfAllLanguages();
    return {
      for (final MapEntry(
            key: targetLang,
            value: studiedValueByTermIdByDeckId,
          ) in studiedValueByTermIdByDeckIdByLang.entries)
        targetLang: (decks.fold(
                  0.0,
                  (studiedPercentSum, deck) =>
                      studiedPercentSum +
                      ProgressCalculator.calculateStudiedPercentOfDeck(
                        termIdsOfDeck: deck.termIds,
                        studiedValueByTermId:
                            studiedValueByTermIdByDeckId[deck.id] ?? const {},
                      ),
                ) /
                (decks.length * _fullPercent))
            .clamp(0.0, 1.0),
    };
  });

  static final termsTouched = FutureProvider<Set<String>>((ref) async {
    ref.watch(ProgressInternalService.revision);
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    final repo = await ref.watch(ProgressInternalService.languageStatsRepository.future);
    return repo.getTermsTouched(langSettings.targetLang);
  });

  /// Records what one deck took part in of a vocabulary round: the round
  /// lifts the terms of a deck that is being studied, and raises the
  /// practice of a deck that was fully studied before it.
  Future<void> recordVocabRound({
    required String deckId,
    required QuizMode mode,
    required List<CardResult> cardResults,
    required int termCountOfDeck,
  }) async {
    final langSettings = await _ref.read(ConfigService.languageSettings.future);
    final repo = await _ref.read(ProgressInternalService.deckProgressRepository.future);
    final progressByDeckId = await _ref.read(allDeckProgress.future);
    final studiedPercentOfDeck = progressByDeckId[deckId]?.progress ??
        _studiedPercentOfDeckWithoutProgress;

    await repo.recordVocabRound(
      targetLang: langSettings.targetLang,
      deckId: deckId,
      mode: mode,
      cardResults: cardResults,
      termCountOfDeck: termCountOfDeck,
      isDeckFullyStudied: ProgressCalculator.isDeckFullyStudied(
        studiedPercentOfDeck: studiedPercentOfDeck,
      ),
    );
    _ref.read(ProgressInternalService.revision.notifier).state++;
  }

  /// The studied value of each term of the deck that has one, 0 to 100, in
  /// the language being learned, by term id. A term no round has asked yet
  /// has no entry.
  Future<Map<String, double>> readStudiedValueByTermIdOfDeck(
    String deckId,
  ) async {
    final langSettings = await _ref.read(ConfigService.languageSettings.future);
    final repo = await _ref.read(ProgressInternalService.deckProgressRepository.future);
    return repo.getTermCoverages(langSettings.targetLang, deckId);
  }

  Future<bool> recordRound({
    required String deckId,
    required double score,
    required QuizMode mode,
    required double modeCap,
    required double coverage,
    required double accuracy,
  }) async {
    final langSettings = await _ref.read(ConfigService.languageSettings.future);
    final repo = await _ref.read(ProgressInternalService.deckProgressRepository.future);
    final result = await repo.recordRound(
      targetLang: langSettings.targetLang,
      deckId: deckId,
      score: score,
      mode: mode,
      modeCap: modeCap,
      coverage: coverage,
      accuracy: accuracy,
    );
    _ref.read(ProgressInternalService.revision.notifier).state++;
    return result;
  }

  /// Records a passed test of a deck: every term in [termIds] is studied to
  /// the full from now on, and with them the deck.
  Future<void> recordTestPassed({
    required String deckId,
    required Set<String> termIds,
  }) async {
    final langSettings = await _ref.read(ConfigService.languageSettings.future);
    final repo = await _ref.read(ProgressInternalService.deckProgressRepository.future);
    await repo.recordTestPassed(
      targetLang: langSettings.targetLang,
      deckId: deckId,
      termIds: termIds,
    );
    _ref.read(ProgressInternalService.revision.notifier).state++;
  }

  Future<int> addTermsTouched(Set<String> termIds) async {
    final langSettings = await _ref.read(ConfigService.languageSettings.future);
    final repo = await _ref.read(ProgressInternalService.languageStatsRepository.future);
    final count = await repo.addTermsTouched(langSettings.targetLang, termIds);
    _ref.read(ProgressInternalService.revision.notifier).state++;
    return count;
  }

  Future<void> deleteForLanguage(String targetLang) async {
    final deckRepo = await _ref.read(ProgressInternalService.deckProgressRepository.future);
    final statsRepo = await _ref.read(ProgressInternalService.languageStatsRepository.future);
    await deckRepo.deleteForLanguage(targetLang);
    await statsRepo.deleteForLanguage(targetLang);
    _ref.read(ProgressInternalService.revision.notifier).state++;
  }
}
