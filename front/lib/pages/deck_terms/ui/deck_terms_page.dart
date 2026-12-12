import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_scaffold.dart';
import 'package:langwij/widgets/term/ui/term_bug_report_button.dart';
import 'package:langwij/widgets/term/ui/term_row.dart';

/// The terms of one deck, each with how far it is studied: the screen the
/// "List" button of a deck's sheet opens. The terms are those a round of
/// the deck can ask, in the deck's own order, and all of them stand in one
/// card. Over the card stands a title: the name of the deck, the count of
/// the terms and the button that reports a fault in one of them.
class DeckTermsPage extends ConsumerWidget {
  const DeckTermsPage({super.key, required this.args});

  final DeckTermsRouteArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final asyncDictionary = ref.watch(DictionaryService.dictionary);
    final asyncTargetPack = ref.watch(DictionaryService.targetPack);
    final asyncNativePack = ref.watch(DictionaryService.nativePack);
    final asyncStudiedValueByTermId =
        ref.watch(ProgressService.studiedValueByTermIdOfDeck(args.deckId));

    final dictionary = asyncDictionary.valueOrNull;
    final targetPack = asyncTargetPack.valueOrNull;
    final nativePack = asyncNativePack.valueOrNull;
    final studiedValueByTermId = asyncStudiedValueByTermId.valueOrNull;

    return LangwijScaffold(
      title: l10n.vocab_termList,
      onBackPressed: () => context.pop(),
      child: _buildBody(
        context,
        l10n: l10n,
        dictionary: dictionary,
        targetPack: targetPack,
        nativePack: nativePack,
        studiedValueByTermId: studiedValueByTermId,
        hasLoadError: asyncDictionary.hasError ||
            asyncTargetPack.hasError ||
            asyncNativePack.hasError ||
            asyncStudiedValueByTermId.hasError,
      ),
    );
  }

  /// The list of terms once everything it is built from is loaded; a
  /// spinner until then, and the load error text where loading failed or
  /// the dictionary holds no deck of the given id.
  Widget _buildBody(
    BuildContext context, {
    required AppLocalizations l10n,
    required Dictionary? dictionary,
    required LanguagePack? targetPack,
    required LanguagePack? nativePack,
    required Map<String, double>? studiedValueByTermId,
    required bool hasLoadError,
  }) {
    if (dictionary == null ||
        targetPack == null ||
        nativePack == null ||
        studiedValueByTermId == null) {
      return Center(
        child: hasLoadError ? Text(l10n.loadError) : const FlesselSpinner(),
      );
    }

    final deck = dictionary.decksById[args.deckId];
    if (deck == null) return Center(child: Text(l10n.loadError));

    // The cards a round of the deck asks: a term reads here as it does in
    // a round and in the lists of the result page.
    final cardsOfDeck = CardGenerationService().buildCards(
      deck: deck,
      targetPack: targetPack,
      nativePack: nativePack,
      terms: dictionary.terms,
    );
    final screenPadding = FlesselLayout.screenPaddingInsets(context);

    return ListView(
      padding: screenPadding.copyWith(
        bottom: screenPadding.bottom + LangwijScaffold.navbarSpacer(context),
      ),
      children: [
        _buildTitleWithBugReportButton(
          context,
          l10n: l10n,
          cardsOfDeck: cardsOfDeck,
        ),
        const FlesselGap.m(),
        FlesselCard(
          margin: FlesselSize.none,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                args.deckTitle,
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
}
