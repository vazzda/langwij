import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/l10n/app_localizations_ext.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/entities/saved_term/saved_term.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_scaffold.dart';
import 'package:langwij/shared/promo_headed_card/ui/promo_headed_card.dart';
import 'package:langwij/features/quiz/ui/mode_selection_sheet.dart';
import 'package:langwij/widgets/vocab/deck_card/ui/vocab_deck_list.dart';
import 'package:langwij/widgets/vocab/training_summary/ui/vocab_saved_terms_summary.dart';
import 'package:langwij/widgets/vocab/training_summary/ui/vocab_training_summary.dart';
import 'package:langwij/widgets/vocab/vocab.dart';

/// The special page: groups of decks, each a card of two grounds with the
/// name of the group on the promo ground and its decks on the card ground.
/// The learner's own decks stand first, then the Specialized decks that are
/// begun, then those still to begin.
class SpecializedVocabPage extends ConsumerStatefulWidget {
  const SpecializedVocabPage({super.key});

  @override
  ConsumerState<SpecializedVocabPage> createState() =>
      _SpecializedVocabPageState();
}

class _SpecializedVocabPageState extends ConsumerState<SpecializedVocabPage> {
  final _scrollController = ScrollController();
  double? _pendingScrollOffset;
  bool _scrollRestored = false;

  @override
  void initState() {
    super.initState();
    _pendingScrollOffset = ref.read(QuizService.scrollOffsetToRestore);
    if (_pendingScrollOffset != null) {
      Future(() {
        if (mounted) {
          ref.read(QuizService.instance).clearScrollOffset();
        }
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _restoreScrollPosition() {
    if (_pendingScrollOffset == null || _scrollRestored) return;
    _scrollRestored = true;
    final offset = _pendingScrollOffset!;
    _pendingScrollOffset = null;
    if (_scrollController.hasClients) {
      final maxScroll = _scrollController.position.maxScrollExtent;
      _scrollController.jumpTo(offset.clamp(0.0, maxScroll));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final asyncDict = ref.watch(DictionaryService.dictionary);
    final asyncTarget = ref.watch(DictionaryService.targetPack);
    final asyncNative = ref.watch(DictionaryService.nativePack);
    final asyncProgress = ref.watch(ProgressService.allDeckProgress);
    final savedDeck = ref.watch(SavedTermService.savedDeck).valueOrNull;

    if (asyncDict.hasValue &&
        _pendingScrollOffset != null &&
        !_scrollRestored) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _restoreScrollPosition();
      });
    }

    final dictionary = asyncDict.valueOrNull;
    final targetPack = asyncTarget.valueOrNull;
    final nativePack = asyncNative.valueOrNull;
    final allProgress = asyncProgress.valueOrNull ?? {};

    if (dictionary == null || targetPack == null || nativePack == null) {
      final hasError =
          asyncDict.hasError || asyncTarget.hasError || asyncNative.hasError;
      return LangwijScaffold(
        title: l10n.navSpecialized,
        child: Center(
          child: hasError
              ? Text(l10n.loadError)
              : const FlesselSpinner(),
        ),
      );
    }

    final specializedSegment = dictionary.specializedDeckSegment;
    final title =
        nativePack.vocabularyDeckSegmentMeta[specializedSegment.id]?.name ??
            l10n.navSpecialized;

    final decks =
        VocabDeckCardDataBuilderService.buildVocabDeckCardDataOfSegment(
      segment: specializedSegment,
      decksByDeckId: dictionary.decksById,
      targetPack: targetPack,
      nativePack: nativePack,
      deckProgressByDeckId: allProgress,
      deckNumberByDeckId: const {},
    );
    final decksInProgress = [
      for (final deck in decks)
        if (deck.studyPhase != VocabDeckStudyPhase.notStarted) deck,
    ];
    final availableDecks = [
      for (final deck in decks)
        if (deck.studyPhase == VocabDeckStudyPhase.notStarted) deck,
    ];

    return LangwijScaffold(
      title: title,
      child: ListView(
        controller: _scrollController,
        padding: FlesselLayout.screenPaddingInsets(context).copyWith(
          bottom: FlesselLayout.screenPaddingInsets(context).bottom + LangwijScaffold.navbarSpacer(context),
        ),
        children: [
          // The learner's own decks stand first, once the deck of saved
          // terms is read.
          if (savedDeck != null)
            _buildDeckSection(
              context,
              title: l10n.vocab_myDecks,
              decks: [
                _buildSavedDeckCardData(
                  savedDeck,
                  targetPack: targetPack,
                  nativePack: nativePack,
                  l10n: l10n,
                ),
              ],
              l10n: l10n,
              onDeckTap: (_) => _onSavedDeckTap(
                context,
                dictionary: dictionary,
                targetPack: targetPack,
                nativePack: nativePack,
                l10n: l10n,
              ),
            ),
          if (decksInProgress.isNotEmpty)
            _buildDeckSection(
              context,
              title: l10n.vocab_inProgress,
              decks: decksInProgress,
              l10n: l10n,
              onDeckTap: (deck) => _onDeckTap(
                context,
                deck,
                dictionary,
                targetPack,
                nativePack,
                l10n,
              ),
            ),
          if (availableDecks.isNotEmpty)
            _buildDeckSection(
              context,
              title: l10n.vocab_available,
              decks: availableDecks,
              l10n: l10n,
              onDeckTap: (deck) => _onDeckTap(
                context,
                deck,
                dictionary,
                targetPack,
                nativePack,
                l10n,
              ),
            ),
        ],
      ),
    );
  }

  /// One group of decks as a card of two grounds: the name of the group in
  /// capitals on the promo ground, and its decks as one list on the card
  /// ground. Every group is built here, so that their look cannot drift
  /// apart.
  static Widget _buildDeckSection(
    BuildContext context, {
    required String title,
    required List<VocabDeckCardData> decks,
    required AppLocalizations l10n,
    required void Function(VocabDeckCardData deckCard) onDeckTap,
  }) {
    final t = FlesselThemes.of(context);

    return LangwijPromoHeadedCard(
      contentOnPromoGround: Text(
        title.toUpperCase(),
        style: FlesselFonts.displayL.copyWith(color: t.fg),
      ),
      contentOnCardGround: LangwijVocabDeckList(
        decks: decks,
        l10n: l10n,
        onDeckTap: onDeckTap,
      ),
    );
  }

  /// The display data of the deck of the learner's saved terms: its title,
  /// the count of its terms with their names, and no progress. While the
  /// deck holds no term it shows, in place of them, what the deck is.
  static VocabDeckCardData _buildSavedDeckCardData(
    VocabDeckModel savedDeck, {
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required AppLocalizations l10n,
  }) {
    return VocabDeckCardDataBuilderService.buildVocabDeckCardDataOfSavedTerms(
      deck: savedDeck,
      name: l10n.savedTerms_title,
      infoOfEmptyDeck: l10n.savedTerms_emptyInfo,
      targetPack: targetPack,
      nativePack: nativePack,
    );
  }

  /// A tap on the deck of saved terms. A deck with no terms opens a sheet
  /// that says what the deck is. A deck with terms goes the way of a usual
  /// deck: the mode sheet, the question count, the round. No test is
  /// offered, since no progress is stored for the deck.
  ///
  /// The saved terms are read anew after the mode sheet: the list it opens
  /// can remove terms, and the round asks those that are left.
  Future<void> _onSavedDeckTap(
    BuildContext context, {
    required Dictionary dictionary,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required AppLocalizations l10n,
  }) async {
    VocabDeckCardData buildCardDataOf(VocabDeckModel savedDeck) =>
        _buildSavedDeckCardData(
          savedDeck,
          targetPack: targetPack,
          nativePack: nativePack,
          l10n: l10n,
        );

    final savedDeckOnTap = await ref.read(SavedTermService.savedDeck.future);
    if (!context.mounted) return;

    if (buildCardDataOf(savedDeckOnTap).cardCount <= 0) {
      await showFlesselBottomSheet<void>(
        context: context,
        title: l10n.savedTerms_title,
        builder: (sheetContext) => Text(
          l10n.savedTerms_emptyInfo,
          style: FlesselFonts.contentM.copyWith(
            color: FlesselThemes.of(sheetContext).fg,
          ),
        ),
      );
      return;
    }

    final selection = await showLangwijModeSelectionSheet(
      context,
      l10n,
      enableTest: false,
      targetLangCode: targetPack.code,
      nativeLangCode: nativePack.code,
      nativeLangName: l10n.langLabel(nativePack.labelKey),
      targetLangName: l10n.langLabel(targetPack.labelKey),
      onTermListRequested: () => context.push<void>(
        AppRoutes.deckTerms,
        extra: const SavedDeckTermsRouteArgs(),
      ),
      // The summary reads the saved terms itself, so it shows them as they
      // are once the learner comes back from their list.
      summaryBuilder: (_, onTermListTap) => Consumer(
        builder: (_, summaryRef, _) => LangwijVocabSavedTermsSummary(
          l10n: l10n,
          deck: buildCardDataOf(
            summaryRef.watch(SavedTermService.savedDeck).valueOrNull ??
                savedDeckOnTap,
          ),
          onListTap: onTermListTap,
        ),
      ),
    );
    if (selection == null || !context.mounted) return;

    final savedDeck = await ref.read(SavedTermService.savedDeck.future);
    if (!context.mounted) return;

    final termCount = buildCardDataOf(savedDeck).cardCount;
    if (termCount <= 0) return;

    final questionCount = await showLangwijQuestionCountSheet(
      context,
      l10n,
      totalCount: termCount,
    );
    if (questionCount == null || !context.mounted) return;

    final scrollOffset = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;

    ref.read(QuizService.round.notifier).startSavedTermsTraining(
          deck: savedDeck,
          targetPack: targetPack,
          nativePack: nativePack,
          mode: selection.mode,
          questionCount: questionCount,
          roundName: l10n.savedTerms_title,
          originRoute: AppRoutes.specialized,
          originScrollOffset: scrollOffset,
          terms: dictionary.terms,
        );
    if (context.mounted) context.go(AppRoutes.round);
  }

  Future<void> _onDeckTap(
    BuildContext context,
    VocabDeckCardData deckCard,
    Dictionary dictionary,
    LanguagePack targetPack,
    LanguagePack nativePack,
    AppLocalizations l10n,
  ) async {
    final deck = deckCard.deck;
    final cardCount = deckCard.cardCount;
    if (cardCount <= 0) return;

    final allProgress = ref.read(ProgressService.allDeckProgress).valueOrNull ?? {};
    final deckCoverage = allProgress[deck.id]?.progress ?? 0.0;

    final selection = await showLangwijModeSelectionSheet(
      context,
      l10n,
      enableTest: deckCoverage < ProgressConstants.coverageMax,
      targetLangCode: targetPack.code,
      nativeLangCode: nativePack.code,
      nativeLangName: l10n.langLabel(nativePack.labelKey),
      targetLangName: l10n.langLabel(targetPack.labelKey),
      onTermListRequested: () => context.push<void>(
        AppRoutes.deckTerms,
        extra: DictionaryDeckTermsRouteArgs(
          deckId: deck.id,
          deckTitle: deckCard.numberedName,
        ),
      ),
      summaryBuilder: (onTestTap, onTermListTap) =>
          LangwijVocabTrainingSummary.ofDeck(
        l10n: l10n,
        deck: deckCard,
        onTestTap: onTestTap,
        onListTap: onTermListTap,
      ),
    );
    if (selection == null || !context.mounted) return;

    final scrollOffset = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;

    if (selection.isTest) {
      ref.read(QuizService.round.notifier).startDeckTest(
            deck: deck,
            targetPack: targetPack,
            nativePack: nativePack,
            originRoute: AppRoutes.specialized,
            originScrollOffset: scrollOffset,
            terms: dictionary.terms,
          );
    } else {
      final notFullyStudiedTermCount = await ref
          .read(QuizService.instance)
          .countTermsOfDeckNotFullyStudied(
            deck: deck,
            targetPack: targetPack,
            nativePack: nativePack,
            terms: dictionary.terms,
          );
      if (!context.mounted) return;

      final questionCount = await showLangwijQuestionCountSheet(
        context,
        l10n,
        totalCount: cardCount,
        notFullyStudiedTermCount: notFullyStudiedTermCount,
      );
      if (questionCount == null || !context.mounted) return;

      await ref.read(QuizService.round.notifier).startDeckTraining(
            deck: deck,
            deckName: deckCard.numberedName,
            targetPack: targetPack,
            nativePack: nativePack,
            mode: selection.mode,
            questionCount: questionCount,
            originRoute: AppRoutes.specialized,
            originScrollOffset: scrollOffset,
            terms: dictionary.terms,
          );
    }
    if (context.mounted) context.go(AppRoutes.round);
  }
}
