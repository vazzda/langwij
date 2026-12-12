import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';

import '../model/missed_entry.dart';
import '../model/round_kind.dart';
import '../model/round_state.dart';
import '../model/vocab_card.dart';
import 'agreement_round_builder_service.dart';
import 'card_generation_service.dart';

/// The owner of the round in progress. Each starter describes one kind of
/// round and draws its cards; the answers of every kind are then taken by
/// the same two methods, which go by the rules of the round's kind.
class QuizRoundStateNotifierService extends Notifier<RoundState?> {
  /// A conjugation group holds this many cards for each verb, one for each
  /// person; the cards of one verb are counted as one word of the day.
  static const int _endingCardCountOfVerb = 6;

  @override
  RoundState? build() => null;

  /// Starts training on [deck] with [questionCount] of its terms: the least
  /// studied ones while the deck is being studied, terms drawn by chance
  /// once it is fully studied. [deckName] is the name the deck is shown
  /// under where the round's result tells how far it moved forward.
  Future<void> startDeckTraining({
    required VocabDeckModel deck,
    required String deckName,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required QuizMode mode,
    required int questionCount,
    required String originRoute,
    required Map<String, Term> terms,
    double originScrollOffset = 0.0,
  }) async {
    final cardsOfDeck = CardGenerationService().buildCards(
      deck: deck,
      targetPack: targetPack,
      nativePack: nativePack,
      terms: terms,
    );
    if (cardsOfDeck.isEmpty) return;

    final queue = await _drawCardsOfDeckTraining(
      cardsOfDeck: cardsOfDeck,
      count: questionCount,
      deckId: deck.id,
    );
    state = RoundState(
      kind: DeckTrainingRound(
        deckId: deck.id,
        deckName: deckName,
        termCountOfDeck: deck.termIds.length,
      ),
      title: _findNameOfDeck(deck, nativePack),
      mode: mode,
      requestedCount: questionCount,
      originRoute: originRoute,
      originScrollOffset: originScrollOffset,
      queue: queue,
      allCards: cardsOfDeck,
      roundWordIds: _collectWordIdsOfVocabCards(queue),
    );
  }

  /// Starts the test of [deck]: every term of the deck is asked once, in an
  /// order of chance, and the answers are typed.
  void startDeckTest({
    required VocabDeckModel deck,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required String originRoute,
    required Map<String, Term> terms,
    double originScrollOffset = 0.0,
  }) {
    final cardsOfDeck = CardGenerationService().buildCards(
      deck: deck,
      targetPack: targetPack,
      nativePack: nativePack,
      terms: terms,
    );
    if (cardsOfDeck.isEmpty) return;

    final queue = _drawCardsByChance(cardsOfDeck, cardsOfDeck.length);
    state = RoundState(
      kind: DeckTestRound(
        deckId: deck.id,
        termCountOfDeck: deck.termIds.length,
      ),
      title: _findNameOfDeck(deck, nativePack),
      mode: QuizMode.write,
      requestedCount: cardsOfDeck.length,
      originRoute: originRoute,
      originScrollOffset: originScrollOffset,
      queue: queue,
      allCards: cardsOfDeck,
      roundWordIds: _collectWordIdsOfVocabCards(queue),
    );
  }

  /// Starts a training round over several decks: [questionCount] terms are
  /// drawn by chance from all the terms of [decks]. The round is titled
  /// with [roundName]. [deckNameByDeckId] holds the name each deck is shown
  /// under where the round's result tells how far it moved forward.
  void startTrainingOverDecks({
    required List<VocabDeckModel> decks,
    required Map<String, String> deckNameByDeckId,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required QuizMode mode,
    required int questionCount,
    required String roundName,
    required String originRoute,
    required Map<String, Term> terms,
    double originScrollOffset = 0.0,
  }) {
    if (decks.isEmpty) return;

    final cardGenerationService = CardGenerationService();
    final cardsOfAllDecks = <VocabCard>[];
    final deckIdByTermId = <String, String>{};
    final termCountByDeckId = <String, int>{};
    for (final deck in decks) {
      final cardsOfDeck = cardGenerationService.buildCards(
        deck: deck,
        targetPack: targetPack,
        nativePack: nativePack,
        terms: terms,
      );
      cardsOfAllDecks.addAll(cardsOfDeck);
      termCountByDeckId[deck.id] = deck.termIds.length;
      // Every term of the decks is mapped, not only the drawn ones, so a
      // round started again from the same cards still knows their decks.
      for (final card in cardsOfDeck) {
        deckIdByTermId[card.termId] = deck.id;
      }
    }

    final queue = _drawCardsByChance(cardsOfAllDecks, questionCount);
    if (queue.isEmpty) return;

    state = RoundState(
      kind: TrainingOverDecksRound(
        deckIdByTermId: deckIdByTermId,
        termCountByDeckId: termCountByDeckId,
        deckNameByDeckId: deckNameByDeckId,
      ),
      title: roundName,
      mode: mode,
      requestedCount: questionCount,
      originRoute: originRoute,
      originScrollOffset: originScrollOffset,
      queue: queue,
      allCards: cardsOfAllDecks,
      roundWordIds: _collectWordIdsOfVocabCards(queue),
    );
  }

  /// Starts training on the terms the learner saved, the deck [deck]:
  /// [questionCount] of them are drawn by chance. The round is titled with
  /// [roundName].
  void startSavedTermsTraining({
    required VocabDeckModel deck,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required QuizMode mode,
    required int questionCount,
    required String roundName,
    required String originRoute,
    required Map<String, Term> terms,
    double originScrollOffset = 0.0,
  }) {
    final cardsOfDeck = CardGenerationService().buildCards(
      deck: deck,
      targetPack: targetPack,
      nativePack: nativePack,
      terms: terms,
    );
    if (cardsOfDeck.isEmpty) return;

    final queue = _drawCardsByChance(cardsOfDeck, questionCount);
    state = RoundState(
      kind: const SavedTermsRound(),
      title: roundName,
      mode: mode,
      requestedCount: questionCount,
      originRoute: originRoute,
      originScrollOffset: originScrollOffset,
      queue: queue,
      allCards: cardsOfDeck,
      roundWordIds: _collectWordIdsOfVocabCards(queue),
    );
  }

  /// Starts a drill of the verb endings of [group], a group of endings:
  /// [questionCount] of its cards are drawn by chance. The round is titled
  /// with [roundName].
  void startConjugation({
    required GroupModel group,
    required QuizMode mode,
    required int questionCount,
    required String roundName,
    required String originRoute,
    double originScrollOffset = 0.0,
  }) {
    if (group.cards.isEmpty) return;

    final queue = _drawCardsByChance(group.cards, questionCount);
    state = RoundState(
      kind: ConjugationRound(groupId: group.id),
      title: roundName,
      mode: mode,
      requestedCount: questionCount,
      originRoute: originRoute,
      originScrollOffset: originScrollOffset,
      queue: queue,
      allCards: group.cards,
      roundWordIds: {
        for (final card in queue)
          '${group.id}:${group.cards.indexOf(card) ~/ _endingCardCountOfVerb}',
      },
    );
  }

  /// Starts a drill of the agreement of the adjectives of [adjectiveGroup]
  /// with the nouns of [allGroups]. The round is titled with [roundName].
  void startAgreement({
    required GroupModel adjectiveGroup,
    required List<GroupModel> allGroups,
    required QuizMode mode,
    required int questionCount,
    required String roundName,
    required String originRoute,
    double originScrollOffset = 0.0,
  }) {
    final nounGroups = allGroups
        .where((g) => g.category == GroupCategory.noun)
        .toList();
    final result = AgreementRoundBuilderService.buildAgreementQueue(
      adjectiveGroup: adjectiveGroup,
      nounGroups: nounGroups,
      count: questionCount,
      random: Random(),
    );
    state = RoundState(
      kind: AgreementRound(adjectiveGroupId: adjectiveGroup.id),
      title: roundName,
      mode: mode,
      requestedCount: questionCount,
      originRoute: originRoute,
      originScrollOffset: originScrollOffset,
      queue: result.queue,
      allCards: result.queue,
      roundWordIds: result.wordIds,
    );
  }

  void answerCorrect() {
    if (state == null || state!.queue.isEmpty) return;
    final card = state!.queue.first;
    final cardId = card is VocabCard ? card.wordId : card.targetAnswer;
    final isFirstAttempt = !state!.attemptedCardIds.contains(cardId);
    final rest = state!.queue.skip(1).toList();
    state = state!.copyWith(
      queue: rest,
      correctCount: state!.correctCount + 1,
      firstPassCorrect:
          isFirstAttempt ? state!.firstPassCorrect + 1 : state!.firstPassCorrect,
      attemptedCardIds: {...state!.attemptedCardIds, cardId},
      correctEntries: isFirstAttempt
          ? [...state!.correctEntries, card]
          : null,
    );
  }

  void answerWrong({String? userTypedAnswer}) {
    if (state == null || state!.queue.isEmpty) return;
    final card = state!.queue.first;
    final cardId = card is VocabCard ? card.wordId : card.targetAnswer;
    final rest = state!.queue.skip(1).toList();
    final entry = MissedEntry(card: card, userTypedAnswer: userTypedAnswer);
    state = state!.copyWith(
      queue: state!.kind.asksWrongCardAgain ? [...rest, card] : rest,
      wrongCount: state!.wrongCount + 1,
      attemptedCardIds: {...state!.attemptedCardIds, cardId},
      missedEntries: [...state!.missedEntries, entry],
    );
  }

  /// Starts the round again from the cards it draws from: as many cards as
  /// were asked for are drawn anew, in the way of the round's kind, and the
  /// round keeps its kind, its title and its mode.
  Future<void> restartFromAllCards() async {
    final finishedRound = state;
    if (finishedRound == null) return;

    final queue = await _drawCardsOfRoundStartedAgain(finishedRound);
    state = RoundState(
      kind: finishedRound.kind,
      title: finishedRound.title,
      mode: finishedRound.mode,
      requestedCount: finishedRound.requestedCount,
      originRoute: finishedRound.originRoute,
      originScrollOffset: finishedRound.originScrollOffset,
      queue: queue,
      allCards: finishedRound.allCards,
      roundWordIds: _collectWordIdsOfCardsAskedAgain(queue, finishedRound.kind),
    );
  }

  void endRound() {
    state = null;
  }

  /// The cards of a round started again: those of a training on one deck
  /// are drawn as that training draws them, those of every other kind by
  /// chance.
  Future<List<CardModel>> _drawCardsOfRoundStartedAgain(
    RoundState finishedRound,
  ) async {
    switch (finishedRound.kind) {
      case DeckTrainingRound(:final deckId):
        return _drawCardsOfDeckTraining(
          cardsOfDeck: finishedRound.allCards.whereType<VocabCard>().toList(),
          count: finishedRound.requestedCount,
          deckId: deckId,
        );
      case DeckTestRound() ||
            TrainingOverDecksRound() ||
            SavedTermsRound() ||
            ConjugationRound() ||
            AgreementRound():
        return _drawCardsByChance(
          finishedRound.allCards,
          finishedRound.requestedCount,
        );
    }
  }

  /// Draws [count] of [cardsOfDeck] for a training on the deck [deckId].
  /// While the deck is being studied, the least studied terms are taken.
  /// Once it is fully studied, its terms no longer differ in that, and the
  /// cards are drawn by chance.
  Future<List<VocabCard>> _drawCardsOfDeckTraining({
    required List<VocabCard> cardsOfDeck,
    required int count,
    required String deckId,
  }) async {
    final progressByDeckId =
        await ref.read(ProgressService.allDeckProgress.future);
    final studiedPercentOfDeck = progressByDeckId[deckId]?.progress ?? 0.0;
    if (studiedPercentOfDeck >= ProgressConstants.coverageMax) {
      return _drawCardsByChance(cardsOfDeck, count);
    }

    final studiedValueByTermId = await ref
        .read(ProgressService.instance)
        .readStudiedValueByTermIdOfDeck(deckId);
    return _drawLeastStudiedCards(cardsOfDeck, count, studiedValueByTermId);
  }

  /// Draws [count] of [cards] by chance: at least one, and never more than
  /// there are. No cards give none.
  static List<CardType> _drawCardsByChance<CardType extends CardModel>(
    List<CardType> cards,
    int count,
  ) {
    if (cards.isEmpty) return <CardType>[];

    final shuffledCards = [...cards]..shuffle(Random());
    return shuffledCards.take(count.clamp(1, shuffledCards.length)).toList();
  }

  /// Draws the [count] least studied of [cards], at least one and never
  /// more than there are, by the studied value of each card's term; a term
  /// without a value counts as not studied at all. Cards studied alike are
  /// taken in an order of chance, and the drawn cards are handed over in an
  /// order of chance too, so the round does not ask them from the least
  /// studied up.
  static List<VocabCard> _drawLeastStudiedCards(
    List<VocabCard> cards,
    int count,
    Map<String, double> studiedValueByTermId,
  ) {
    if (cards.isEmpty) return <VocabCard>[];

    final random = Random();
    final placeByChanceOfCard = {
      for (final card in cards) card: random.nextDouble(),
    };
    double studiedValueOf(VocabCard card) =>
        studiedValueByTermId[card.termId] ?? 0.0;

    final cardsLeastStudiedFirst = [...cards]..sort((card, otherCard) {
        final orderByStudiedValue =
            studiedValueOf(card).compareTo(studiedValueOf(otherCard));
        if (orderByStudiedValue != 0) return orderByStudiedValue;
        return placeByChanceOfCard[card]!
            .compareTo(placeByChanceOfCard[otherCard]!);
      });

    return cardsLeastStudiedFirst
        .take(count.clamp(1, cardsLeastStudiedFirst.length))
        .toList()
      ..shuffle(random);
  }

  /// The name of [deck] in the learner's own language; its id where the
  /// language pack names it not.
  static String _findNameOfDeck(VocabDeckModel deck, LanguagePack nativePack) {
    return nativePack.deckMeta[deck.id]?.name ?? deck.id;
  }

  /// The ids the vocabulary [cards] are counted under in the day's
  /// activity.
  static Set<String> _collectWordIdsOfVocabCards(Iterable<VocabCard> cards) {
    return {for (final card in cards) card.wordId};
  }

  /// The ids the [cards] of a round started again are counted under in the
  /// day's activity: a vocabulary card under its own id, a card of a drill
  /// under the drill's progress id and its text.
  static Set<String> _collectWordIdsOfCardsAskedAgain(
    List<CardModel> cards,
    RoundKind kind,
  ) {
    return switch (kind) {
      DeckTrainingRound() ||
      DeckTestRound() ||
      TrainingOverDecksRound() ||
      SavedTermsRound() =>
        _collectWordIdsOfVocabCards(cards.whereType<VocabCard>()),
      ConjugationRound(:final progressId) ||
      AgreementRound(:final progressId) =>
        {for (final card in cards) '$progressId:${card.targetText}'},
    };
  }
}
