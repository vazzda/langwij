import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_header.dart';
import 'package:langwij/widgets/term/ui/term_bug_report_button.dart';
import 'package:langwij/widgets/term/ui/term_row.dart';

import 'result_cards_limit_note.dart';
import 'result_score_card.dart';
import 'result_term_list.dart';

class ResultPage extends ConsumerWidget {
  const ResultPage({super.key});

  /// How far the term of [card] is studied, as its row shows it. A term no
  /// round has asked yet has no stored value, and neither has a card of a
  /// drill of the tools, which is no term of a deck: both show as not
  /// studied at all. Null where the stored values could not be read: the
  /// row then shows no percent and no bar.
  static double? _findStudiedPercentOf(
    CardModel card,
    Map<String, double>? studiedValueByTermId,
  ) {
    if (studiedValueByTermId == null) return null;

    final storedValue =
        card is VocabCard ? studiedValueByTermId[card.termId] : null;
    return storedValue ?? ProgressConstants.studiedValueOfTermNeverAsked;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final round = ref.watch(QuizService.round);
    final deckProgressGains = ref.watch(QuizService.lastRoundDeckProgressGains);
    final asyncStudiedValueByTermId =
        ref.watch(QuizService.studiedValueByTermIdOfRound);
    // The lists of the round's terms wait until the studied values are
    // read, so their rows do not change once shown. Values that could not
    // be read are not shown at all.
    final areStudiedValuesBeingRead = asyncStudiedValueByTermId.isLoading;
    final studiedValueByTermId = asyncStudiedValueByTermId.hasError
        ? null
        : asyncStudiedValueByTermId.valueOrNull;

    if (round == null) {
      return const Scaffold(body: Center(child: FlesselSpinner()));
    }

    return FlesselScaffold(
      topBar: LangwijHeader.withTitleAlone(title: l10n.resultTitle),
      child: SingleChildScrollView(
        padding: FlesselLayout.screenPaddingInsets(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The counts of the round and, in the same card, how far each
            // of its decks moved forward.
            ResultScoreCard(
              correctCount: round.correctCount,
              wrongCount: round.wrongCount,
              deckProgressGains: deckProgressGains,
            ),
            // Under a deck that a round of cards could not move: why it
            // stands still and what moves it on.
            if (deckProgressGains.any(
              (gain) => gain is StudiedShareHeldAtPickLimit,
            ))
              const ResultCardsLimitNote(),
            const FlesselGap.xl(),
            Row(
              children: [
                // Reports a fault in a term of the round: it lists the
                // terms of the two lists below, each once.
                LangwijTermBugReportButton(cards: round.answeredCards),
                const Spacer(),
                FlesselButton(
                  label: l10n.back,
                  onPressed: () {
                    final originRoute = ref.read(QuizService.instance).endRound();
                    if (context.mounted) {
                      context.go(originRoute);
                    }
                  },
                ),
                const FlesselGap.m(),
                FlesselButton(
                  variant: FlesselVariant.accent,
                  label: l10n.again,
                  onPressed: () async {
                    if (ref.read(QuizService.round) == null) return;

                    await ref
                        .read(QuizService.round.notifier)
                        .restartFromAllCards();
                    if (context.mounted) {
                      context.go(AppRoutes.round);
                    }
                  },
                ),
              ],
            ),
            // A test that was not passed stored nothing, and says so; any
            // other round that did not count shows the technical note.
            if (ref.watch(QuizService.lastRoundTestNotPassed)) ...[
              const FlesselGap.l(),
              FlesselNote(text: l10n.result_testNotPassed),
            ] else if (!ref.watch(QuizService.lastRoundContributed)) ...[
              const FlesselGap.l(),
              FlesselNote(text: l10n.result_techWork),
            ],
            if (!areStudiedValuesBeingRead &&
                round.missedEntries.isNotEmpty) ...[
              const FlesselGap.xl(),
              ResultTermList(
                title: l10n.reviewWrongTitle,
                // What was typed shows for a round of typed answers only.
                // Every row but the last has the gap between rows under it.
                termRows: [
                  for (final (entryIndex, entry)
                      in round.missedEntries.indexed)
                    LangwijTermRow(
                      card: entry.card,
                      typedAnswer: round.mode == QuizMode.write
                          ? entry.userTypedAnswer
                          : null,
                      studiedPercent: _findStudiedPercentOf(
                        entry.card,
                        studiedValueByTermId,
                      ),
                      hasMarginUnder:
                          entryIndex < round.missedEntries.length - 1,
                    ),
                ],
              ),
            ],
            if (!areStudiedValuesBeingRead &&
                round.correctEntries.isNotEmpty) ...[
              const FlesselGap.xl(),
              ResultTermList(
                title: l10n.result_correctTitle,
                // Every row but the last has the gap between rows under it.
                termRows: [
                  for (final (cardIndex, card) in round.correctEntries.indexed)
                    LangwijTermRow(
                      card: card,
                      studiedPercent: _findStudiedPercentOf(
                        card,
                        studiedValueByTermId,
                      ),
                      hasMarginUnder:
                          cardIndex < round.correctEntries.length - 1,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
