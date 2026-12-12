import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/entities/saved_term/saved_term.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_scaffold.dart';
import 'package:langwij/widgets/term/ui/term_bug_report_button.dart';
import 'package:langwij/widgets/term/ui/term_row.dart';

/// The terms of one deck, each with how far it is studied: the screen the
/// "List" button of a deck's sheet opens, the same for a deck of the
/// dictionary and for the deck of the terms the learner saved. The terms
/// are those a round of the deck can ask, in the deck's own order, and all
/// of them stand in one card. Over the card stands a title: the name of
/// the deck, the count of the terms and the button that reports a fault in
/// one of them. The deck of saved terms, where it holds none, shows in the
/// card what the deck is.
class DeckTermsPage extends ConsumerWidget {
  const DeckTermsPage({super.key, required this.args});

  final DeckTermsRouteArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncDictionary = ref.watch(DictionaryService.dictionary);
    final asyncTargetPack = ref.watch(DictionaryService.targetPack);
    final asyncNativePack = ref.watch(DictionaryService.nativePack);
    final listedDeck = _watchListedDeck(
      ref,
      l10n: l10n,
      asyncDictionary: asyncDictionary,
    );

    return LangwijScaffold(
      title: l10n.vocab_termList,
      onBackPressed: () => context.pop(),
      child: _buildBody(
        context,
        l10n: l10n,
        dictionary: asyncDictionary.valueOrNull,
        targetPack: asyncTargetPack.valueOrNull,
        nativePack: asyncNativePack.valueOrNull,
        listedDeck: listedDeck,
        hasLoadError: asyncDictionary.hasError ||
            asyncTargetPack.hasError ||
            asyncNativePack.hasError ||
            listedDeck.asyncDeck.hasError ||
            listedDeck.asyncStudiedValueByTermId.hasError,
      ),
    );
  }

  /// What the screen lists, read for the kind of deck it was opened with.
  /// This is the one place that asks which kind that is.
  _ListedDeck _watchListedDeck(
    WidgetRef ref, {
    required AppLocalizations l10n,
    required AsyncValue<Dictionary> asyncDictionary,
  }) {
    return switch (args) {
      DictionaryDeckTermsRouteArgs(:final deckId, :final deckTitle) =>
        _ListedDeck(
          title: deckTitle,
          asyncDeck: asyncDictionary.whenData(
            (dictionary) => dictionary.decksById[deckId],
          ),
          asyncStudiedValueByTermId: ref.watch(
            ProgressService.studiedValueByTermIdOfDeck(deckId),
          ),
        ),
      SavedDeckTermsRouteArgs() => _ListedDeck(
          title: l10n.savedTerms_title,
          asyncDeck: ref.watch(SavedTermService.savedDeck),
          asyncStudiedValueByTermId: ref.watch(
            ProgressService.studiedValueByTermId,
          ),
          infoOfEmptyDeck: l10n.savedTerms_emptyInfo,
        ),
    };
  }

  /// The list of terms once everything it is built from is loaded; a
  /// spinner until then, and the load error text where loading failed or
  /// there is no deck to list.
  Widget _buildBody(
    BuildContext context, {
    required AppLocalizations l10n,
    required Dictionary? dictionary,
    required LanguagePack? targetPack,
    required LanguagePack? nativePack,
    required _ListedDeck listedDeck,
    required bool hasLoadError,
  }) {
    final studiedValueByTermId =
        listedDeck.asyncStudiedValueByTermId.valueOrNull;
    if (dictionary == null ||
        targetPack == null ||
        nativePack == null ||
        studiedValueByTermId == null ||
        !listedDeck.asyncDeck.hasValue) {
      return Center(
        child: hasLoadError ? Text(l10n.loadError) : const FlesselSpinner(),
      );
    }

    final deck = listedDeck.asyncDeck.valueOrNull;
    if (deck == null) return Center(child: Text(l10n.loadError));

    // The cards a round of the deck asks: a term reads here as it does in
    // a round and in the lists of the result page.
    final cardsOfDeck = CardGenerationService().buildCards(
      deck: deck,
      targetPack: targetPack,
      nativePack: nativePack,
      terms: dictionary.terms,
    );
    final infoOfEmptyDeck = listedDeck.infoOfEmptyDeck;
    final screenPadding = FlesselLayout.screenPaddingInsets(context);

    return ListView(
      padding: screenPadding.copyWith(
        bottom: screenPadding.bottom + LangwijScaffold.navbarSpacer(context),
      ),
      children: [
        _buildTitleWithBugReportButton(
          context,
          title: listedDeck.title,
          l10n: l10n,
          cardsOfDeck: cardsOfDeck,
        ),
        const FlesselGap.m(),
        FlesselCard(
          margin: FlesselSize.none,
          child: cardsOfDeck.isEmpty && infoOfEmptyDeck != null
              ? _buildInfoOfEmptyDeck(context, infoOfEmptyDeck)
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Every row but the last has the gap between rows
                    // under it.
                    for (final (cardIndex, card) in cardsOfDeck.indexed)
                      LangwijTermRow(
                        card: card,
                        studiedPercent: studiedValueByTermId[card.termId] ??
                            ProgressConstants.studiedValueOfTermNeverAsked,
                        hasMarginUnder: cardIndex < cardsOfDeck.length - 1,
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  /// The title over the list: the name of the deck and, under it, the
  /// count of the listed terms; at the end side, the button that reports a
  /// fault in one of those terms.
  Widget _buildTitleWithBugReportButton(
    BuildContext context, {
    required String title,
    required AppLocalizations l10n,
    required List<VocabCard> cardsOfDeck,
  }) {
    final t = FlesselThemes.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: FlesselFonts.contentXxxlAccent.copyWith(color: t.fg),
              ),
              Text(
                l10n.vocab_termsCount(cardsOfDeck.length),
                style: FlesselFonts.contentSAccent.copyWith(color: t.fg),
              ),
            ],
          ),
        ),
        LangwijTermBugReportButton(
          cards: cardsOfDeck,
          size: FlesselSize.s,
        ),
      ],
    );
  }

  /// What the deck is, shown where its terms would stand.
  Widget _buildInfoOfEmptyDeck(BuildContext context, String infoOfEmptyDeck) {
    final t = FlesselThemes.of(context);

    return Text(
      infoOfEmptyDeck,
      style: FlesselFonts.contentM.copyWith(color: t.fg),
    );
  }
}

/// What the screen lists: the deck, the name it is shown under and the
/// studied values its rows show, each as far as it is read.
class _ListedDeck {
  const _ListedDeck({
    required this.title,
    required this.asyncDeck,
    required this.asyncStudiedValueByTermId,
    this.infoOfEmptyDeck,
  });

  /// The name of the deck, as the title shows it.
  final String title;

  /// The deck whose terms are listed. Read with no deck in it where the
  /// dictionary holds none of the id the screen was opened with.
  final AsyncValue<VocabDeckModel?> asyncDeck;

  /// The studied value of each term of the deck that has one, 0 to 100, by
  /// term id.
  final AsyncValue<Map<String, double>> asyncStudiedValueByTermId;

  /// What the card shows in place of the rows where the deck holds no
  /// terms; null for a deck that shows nothing there.
  final String? infoOfEmptyDeck;
}
