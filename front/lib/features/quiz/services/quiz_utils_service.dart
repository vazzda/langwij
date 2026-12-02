import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';

import '../model/vocab_card.dart';

String normalizeForComparison(String s) {
  final t = s.trim().toLowerCase();
  return t
      .replaceAll('ž', 'z')
      .replaceAll('č', 'c')
      .replaceAll('ć', 'c')
      .replaceAll('š', 's')
      .replaceAll('đ', 'd');
}

Set<String> validAnswersForPrompt({
  required CardModel currentCard,
  required QuizMode mode,
  required List<CardModel> allCards,
}) {
  final prompt = mode == QuizMode.targetShown
      ? currentCard.targetText
      : currentCard.nativeText;
  return allCards
      .where((c) => mode == QuizMode.targetShown
          ? c.targetText == prompt
          : c.nativeText == prompt)
      .map((c) => mode == QuizMode.targetShown
          ? c.nativeText
          : c.targetAnswer)
      .toSet();
}

/// The answers taken as right when the learner types the answer: those of
/// [validAnswersForPrompt] and, where the learned word is the one typed,
/// every form of the words that answer the same prompt. A picked answer is
/// judged by [validAnswersForPrompt] alone, since a form of one word can be
/// another word of the deck.
Set<String> validTypedAnswersForPrompt({
  required CardModel currentCard,
  required QuizMode mode,
  required List<CardModel> allCards,
}) {
  final validAnswers = validAnswersForPrompt(
    currentCard: currentCard,
    mode: mode,
    allCards: allCards,
  );
  if (mode == QuizMode.targetShown) return validAnswers;

  return {
    ...validAnswers,
    for (final card in allCards)
      if (card is SimpleVocabCard && card.nativeText == currentCard.nativeText)
        ...card.acceptedForms,
  };
}

/// Whether [typedAnswer] is one of [rightAnswers], compared as typed answers
/// are compared.
bool isTypedAnswerOneOf(String typedAnswer, Iterable<String> rightAnswers) {
  final normalizedTypedAnswer = normalizeForComparison(typedAnswer);
  return rightAnswers.any(
    (rightAnswer) => normalizeForComparison(rightAnswer) == normalizedTypedAnswer,
  );
}
