import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/features/quiz/ui/display_english.dart';

import 'term_example.dart';
import 'term_title.dart';

/// The card with the question of a round: the word the learner is asked
/// about, the note of that word under it, and, where a pair of verbs is to
/// be typed, the hint that both verbs are wanted.
class RoundQuestionCard extends StatelessWidget {
  const RoundQuestionCard({
    super.key,
    required this.card,
    required this.mode,
    required this.asksPerfectiveVerbOfPair,
  });

  /// The card being asked.
  final CardModel card;

  /// How the answers of the round are given; it decides which of the card's
  /// two words is the question.
  final QuizMode mode;

  /// Whether a typed pair of verbs is asked with its perfective verb too;
  /// the hint that both verbs are wanted shows only then.
  final bool asksPerfectiveVerbOfPair;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final noteOfQuestionWord = _findNoteOfQuestionWord();

    return FlesselCard(
      margin: FlesselSize.none,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TermTitle(text: _buildQuestionText(l10n)),
          if (noteOfQuestionWord != null) ...[
            const FlesselGap.s(),
            TermExample(example: noteOfQuestionWord),
          ],
          if (card is PairVocabCard &&
              mode == QuizMode.write &&
              asksPerfectiveVerbOfPair) ...[
            const FlesselGap.s(),
            FlesselNote(text: l10n.quiz_aspectPairPrompt),
          ],
        ],
      ),
    );
  }

  /// The word shown as the question: the learned word where the round shows
  /// it, the learner's own word otherwise. A verb ending is shown with its
  /// pronoun.
  String _buildQuestionText(AppLocalizations l10n) {
    final card = this.card;
    if (card is EndingCard) {
      return mode == QuizMode.targetShown
          ? '${card.pronoun} ${card.targetText}'
          : displayNativeForCard(card, l10n);
    }
    return mode == QuizMode.targetShown ? card.targetText : card.nativeText;
  }

  /// The note of the word shown as the question, in that word's own
  /// language; null when the card has none.
  String? _findNoteOfQuestionWord() {
    final card = this.card;
    if (card is! VocabCard) return null;
    return mode == QuizMode.targetShown ? card.targetNote : card.nativeNote;
  }
}
