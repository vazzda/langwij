import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';

import 'missed_entry.dart';
import 'round_kind.dart';

/// A round in progress: what kind of round it is, the cards still to be
/// asked and what has been answered so far.
class RoundState {
  const RoundState({
    required this.kind,
    required this.title,
    required this.mode,
    required this.requestedCount,
    required this.originRoute,
    required this.allCards,
    this.originScrollOffset = 0.0,
    this.queue = const [],
    this.correctCount = 0,
    this.wrongCount = 0,
    this.firstPassCorrect = 0,
    this.attemptedCardIds = const {},
    this.missedEntries = const [],
    this.correctEntries = const [],
    this.roundWordIds = const {},
  });

  /// What the round is; it holds the rules the round goes by.
  final RoundKind kind;

  /// The name the round is shown under.
  final String title;

  /// How the answers are given: picked among offered ones, or typed.
  final QuizMode mode;

  final int requestedCount;
  final String originRoute;
  final double originScrollOffset;
  final List<CardModel> queue;

  /// Every card the round draws from: its queue was drawn from them, and
  /// the offered wrong answers are taken from them.
  final List<CardModel> allCards;

  final int correctCount;
  final int wrongCount;
  final int firstPassCorrect;
  final Set<String> attemptedCardIds;
  final List<MissedEntry> missedEntries;
  final List<CardModel> correctEntries;
  final Set<String> roundWordIds;

  CardModel? get currentCard => queue.isNotEmpty ? queue.first : null;
  bool get isFinished => queue.isEmpty;
  int get roundTermCount => roundWordIds.length;

  /// The cards answered so far in the round, each once: those answered
  /// wrong at least once first, then those answered right at the first
  /// try, the order the result of the round lists them in.
  List<CardModel> get answeredCards => <CardModel>{
        for (final entry in missedEntries) entry.card,
        ...correctEntries,
      }.toList();

  /// Every card of the round, each once: the one being asked first, then
  /// [answeredCards], then the cards still to come.
  List<CardModel> get cardsOfRound => <CardModel>{
        if (currentCard case final cardBeingAsked?) cardBeingAsked,
        ...answeredCards,
        ...queue,
      }.toList();

  RoundState copyWith({
    List<CardModel>? queue,
    int? correctCount,
    int? wrongCount,
    int? firstPassCorrect,
    Set<String>? attemptedCardIds,
    List<MissedEntry>? missedEntries,
    List<CardModel>? correctEntries,
    Set<String>? roundWordIds,
  }) {
    return RoundState(
      kind: kind,
      title: title,
      mode: mode,
      requestedCount: requestedCount,
      originRoute: originRoute,
      allCards: allCards,
      originScrollOffset: originScrollOffset,
      queue: queue ?? this.queue,
      correctCount: correctCount ?? this.correctCount,
      wrongCount: wrongCount ?? this.wrongCount,
      firstPassCorrect: firstPassCorrect ?? this.firstPassCorrect,
      attemptedCardIds: attemptedCardIds ?? this.attemptedCardIds,
      missedEntries: missedEntries ?? this.missedEntries,
      correctEntries: correctEntries ?? this.correctEntries,
      roundWordIds: roundWordIds ?? this.roundWordIds,
    );
  }
}
