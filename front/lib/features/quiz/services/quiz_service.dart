import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/entities/activity/activity.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/shared/app/routing/routing.dart';

import '../model/deck_progress_gain.dart';
import '../model/round_kind.dart';
import '../model/round_state.dart';
import '../model/vocab_card.dart';
import 'card_generation_service.dart';
import 'deck_progress_gain_builder_service.dart';
import 'quiz_round_state_notifier_service.dart';

class QuizService {
  QuizService(this._ref);
  final Ref _ref;

  /// The share of its group that a drill round is counted to have covered.
  ///
  /// A drill round has never been told how many terms its group holds, so
  /// the share has always been counted as none. With it the round adds
  /// nothing to the progress of the group, and only the date of the group's
  /// last round is stored. This is the conduct found in the code; it is
  /// kept as found.
  static const double _coveredShareOfDrillGroup = 0.0;

  static const double _fullScorePercent = 100.0;

  static final instance = Provider((ref) => QuizService(ref));

  static final round = NotifierProvider<QuizRoundStateNotifierService, RoundState?>(
    QuizRoundStateNotifierService.new,
  );

  static final lastRoundContributed = StateProvider<bool>((ref) => true);

  /// Whether the last finished round was a test that was not passed. Such a
  /// round stores nothing at all, and the result of the round says so.
  static final lastRoundTestNotPassed = StateProvider<bool>((ref) => false);

  /// How far each deck of the last stored round moved forward in it, in
  /// the order of the round's decks. Only the decks whose share rose are
  /// here; a round of a kind that shows no such gains leaves none.
  static final lastRoundDeckProgressGains =
      StateProvider<List<DeckProgressGain>>((ref) => const []);

  /// The studied value of each term of the present round's decks that has
  /// one, 0 to 100, by term id, as it is stored now: once the round is
  /// stored, the value the round left. A term no round has asked yet has
  /// no entry. A round of the saved terms, which belong to no deck of
  /// their own, has the value of every term of the language being learned.
  /// Empty when there is no round and for a drill of the tools, whose cards
  /// are no terms of a deck.
  static final studiedValueByTermIdOfRound =
      FutureProvider<Map<String, double>>((ref) async {
    final roundKind = ref.watch(round.select((roundState) => roundState?.kind));
    switch (roundKind) {
      case DeckTrainingRound(:final deckId) || DeckTestRound(:final deckId):
        return ref.watch(
          ProgressService.studiedValueByTermIdOfDeck(deckId).future,
        );
      case TrainingOverDecksRound(:final deckIdByTermId):
        final studiedValueByTermIdByDeckId = {
          for (final deckId in deckIdByTermId.values.toSet())
            deckId: await ref.watch(
              ProgressService.studiedValueByTermIdOfDeck(deckId).future,
            ),
        };
        return {
          for (final MapEntry(key: termId, value: deckId)
              in deckIdByTermId.entries)
            if (studiedValueByTermIdByDeckId[deckId]?[termId]
                case final studiedValue?)
              termId: studiedValue,
        };
      case SavedTermsRound():
        return ref.watch(ProgressService.studiedValueByTermId.future);
      case ConjugationRound() || AgreementRound() || null:
        return const {};
    }
  });

  static final selectedGroup = StateProvider<GroupModel?>((ref) => null);

  static final scrollOffsetToRestore = StateProvider<double?>((ref) => null);

  void selectGroup(GroupModel group) {
    _ref.read(selectedGroup.notifier).state = group;
  }

  void clearSelectedGroup() {
    _ref.read(selectedGroup.notifier).state = null;
  }

  void setScrollOffset(double offset) {
    _ref.read(scrollOffsetToRestore.notifier).state = offset;
  }

  void clearScrollOffset() {
    _ref.read(scrollOffsetToRestore.notifier).state = null;
  }

  /// How many of the terms a training on [deck] can ask are not studied to
  /// the full yet. A training on a deck that is being studied asks its
  /// least studied terms first, so a round of this many terms asks exactly
  /// these.
  Future<int> countTermsOfDeckNotFullyStudied({
    required VocabDeckModel deck,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required Map<String, Term> terms,
  }) async {
    final cardsOfDeck = CardGenerationService().buildCards(
      deck: deck,
      targetPack: targetPack,
      nativePack: nativePack,
      terms: terms,
    );
    final studiedValueByTermId = await _ref
        .read(ProgressService.instance)
        .readStudiedValueByTermIdOfDeck(deck.id);

    return ProgressCalculator.countTermsNotFullyStudied(
      termIds: cardsOfDeck.map((card) => card.termId),
      studiedValueByTermId: studiedValueByTermId,
    );
  }

  /// Stores the finished round in the way of its kind: its answers in the
  /// day's activity and its result in the progress. A round of the saved
  /// terms stores its answers in the day's activity and nothing in the
  /// progress. A test that was not passed is the one round that stores
  /// nothing.
  Future<void> persistRound() async {
    try {
      final roundState = _ref.read(round);
      if (roundState == null) {
        debugPrint('QuizService.persistRound: round is null');
        return;
      }
      _ref.read(lastRoundDeckProgressGains.notifier).state = const [];
      _ref.read(lastRoundTestNotPassed.notifier).state = false;

      switch (roundState.kind) {
        case final DeckTrainingRound deckTraining:
          await _addRoundToDayActivity(roundState);
          await _persistAndPublishDeckProgressGains(
            deckNameByDeckId: {deckTraining.deckId: deckTraining.deckName},
            mode: roundState.mode,
            persist: () => _persistDeckTraining(roundState, deckTraining),
          );
          await _addMetTermsOfRound(roundState);
        case final DeckTestRound deckTest:
          await _persistDeckTest(roundState, deckTest);
        case final TrainingOverDecksRound trainingOverDecks:
          await _addRoundToDayActivity(roundState);
          await _persistAndPublishDeckProgressGains(
            deckNameByDeckId: trainingOverDecks.deckNameByDeckId,
            mode: roundState.mode,
            persist: () =>
                _persistTrainingOverDecks(roundState, trainingOverDecks),
          );
          await _addMetTermsOfRound(roundState);
        case SavedTermsRound():
          await _addRoundToDayActivity(roundState);
          _ref.read(lastRoundContributed.notifier).state = true;
        case ConjugationRound(:final progressId) ||
              AgreementRound(:final progressId):
          await _addRoundToDayActivity(roundState);
          await _persistDrillRound(roundState, progressId);
      }
    } catch (e, st) {
      debugPrint('QuizService.persistRound error: $e\n$st');
    }
  }

  /// Adds the answers of the round and the words it asked to the day's
  /// activity.
  Future<void> _addRoundToDayActivity(RoundState roundState) async {
    await _ref.read(ActivityService.instance).addRound(
      correct: roundState.correctCount,
      wrong: roundState.wrongCount,
      wordIds: roundState.roundWordIds,
    );
  }

  /// Runs [persist], which stores a round answered in [mode], and publishes
  /// how far each deck named in [deckNameByDeckId] moved forward by it: the
  /// progress of the decks is read before the storing and after it.
  Future<void> _persistAndPublishDeckProgressGains({
    required Map<String, String> deckNameByDeckId,
    required QuizMode mode,
    required Future<void> Function() persist,
  }) async {
    final progressBeforeByDeckId =
        await _ref.read(ProgressService.allDeckProgress.future);
    await persist();
    final progressAfterByDeckId =
        await _ref.read(ProgressService.allDeckProgress.future);

    _ref.read(lastRoundDeckProgressGains.notifier).state = [
      for (final MapEntry(key: deckId, value: deckName)
          in deckNameByDeckId.entries)
        if (DeckProgressGainBuilderService.buildGainOrNull(
              deckName: deckName,
              before: progressBeforeByDeckId[deckId] ??
                  DeckProgress(deckId: deckId),
              after: progressAfterByDeckId[deckId] ??
                  DeckProgress(deckId: deckId),
              mode: mode,
            )
            case final gain?)
          gain,
    ];
  }

  Future<void> _persistDeckTraining(
    RoundState roundState,
    DeckTrainingRound deckTraining,
  ) async {
    final missedTermIds = _findMissedTermIds(roundState);
    final cardResults = [
      for (final termId in roundState.roundWordIds)
        CardResult(
          termId: termId,
          hadWrongAttempt: missedTermIds.contains(termId),
        ),
    ];

    await _ref.read(ProgressService.instance).recordVocabRound(
      deckId: deckTraining.deckId,
      mode: roundState.mode,
      cardResults: cardResults,
      termCountOfDeck: deckTraining.termCountOfDeck,
    );

    _ref.read(lastRoundContributed.notifier).state = true;
  }

  /// Stores the test of a deck. A test with no wrong answer is passed:
  /// every term the test asked is studied to the full from now on, and the
  /// round counts in the day's activity and for the met terms like any
  /// other. A test with a wrong answer is not passed and stores nothing at
  /// all.
  Future<void> _persistDeckTest(
    RoundState roundState,
    DeckTestRound deckTest,
  ) async {
    final isTestPassed = roundState.wrongCount == 0;
    if (!isTestPassed) {
      _ref.read(lastRoundTestNotPassed.notifier).state = true;
      _ref.read(lastRoundContributed.notifier).state = false;
      return;
    }

    await _addRoundToDayActivity(roundState);
    await _ref.read(ProgressService.instance).recordTestPassed(
      deckId: deckTest.deckId,
      termIds: roundState.roundWordIds,
    );
    await _addMetTermsOfRound(roundState);

    _ref.read(lastRoundContributed.notifier).state = true;
  }

  Future<void> _persistTrainingOverDecks(
    RoundState roundState,
    TrainingOverDecksRound trainingOverDecks,
  ) async {
    final missedTermIds = _findMissedTermIds(roundState);
    final resultsByDeck = <String, List<CardResult>>{};
    for (final termId in roundState.roundWordIds) {
      final deckId = trainingOverDecks.deckIdByTermId[termId];
      if (deckId == null) continue;
      resultsByDeck.putIfAbsent(deckId, () => []).add(
        CardResult(
          termId: termId,
          hadWrongAttempt: missedTermIds.contains(termId),
        ),
      );
    }

    for (final entry in resultsByDeck.entries) {
      final deckId = entry.key;
      final cardResults = entry.value;
      await _ref.read(ProgressService.instance).recordVocabRound(
        deckId: deckId,
        mode: roundState.mode,
        cardResults: cardResults,
        termCountOfDeck: trainingOverDecks.termCountByDeckId[deckId] ?? 0,
      );
    }

    _ref.read(lastRoundContributed.notifier).state = true;
  }

  /// Stores a drill round of the tools, a conjugation or an agreement one,
  /// under [progressId].
  Future<void> _persistDrillRound(
    RoundState roundState,
    String progressId,
  ) async {
    final answerCount = roundState.correctCount + roundState.wrongCount;
    final score = answerCount > 0
        ? roundState.correctCount * _fullScorePercent / answerCount
        : 0.0;
    final accuracy =
        answerCount > 0 ? roundState.correctCount / answerCount : 0.0;

    _ref.read(lastRoundContributed.notifier).state =
        await _ref.read(ProgressService.instance).recordRound(
              deckId: progressId,
              score: score,
              mode: roundState.mode,
              modeCap: _modeCap(roundState.mode),
              coverage: _coveredShareOfDrillGroup,
              accuracy: accuracy,
            );
  }

  /// Adds the terms of a vocabulary round to the terms the learner has met.
  Future<void> _addMetTermsOfRound(RoundState roundState) async {
    final termIds = roundState.roundWordIds
        .map((wordId) => wordId.split(':').first)
        .toSet();
    await _ref.read(ProgressService.instance).addTermsTouched(termIds);
  }

  /// The ids of the terms that were answered wrong at least once in the
  /// round.
  static Set<String> _findMissedTermIds(RoundState roundState) {
    return {
      for (final entry in roundState.missedEntries)
        if (entry.card case final VocabCard missedCard) missedCard.wordId,
    };
  }

  static double _modeCap(QuizMode mode) {
    return switch (mode) {
      QuizMode.nativeShown => ProgressConstants.capNativeShown,
      QuizMode.targetShown => ProgressConstants.capTargetShown,
      QuizMode.write => ProgressConstants.capWrite,
    };
  }

  String endRound() {
    final roundState = _ref.read(round);
    final originRoute = roundState?.originRoute ?? AppRoutes.home;
    final scrollOffset = roundState?.originScrollOffset ?? 0.0;
    setScrollOffset(scrollOffset);
    _ref.read(round.notifier).endRound();
    clearSelectedGroup();
    return originRoute;
  }
}
