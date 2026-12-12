import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/l10n/app_localizations_ext.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_scaffold.dart';
import 'package:langwij/features/quiz/ui/mode_selection_sheet.dart';
import 'package:langwij/widgets/vocab/level_accordion/ui/vocab_level_accordion.dart';
import 'package:langwij/widgets/vocab/refresh_choice/service/vocab_refresh_deck_picker_service.dart';
import 'package:langwij/widgets/vocab/refresh_choice/ui/vocab_refresh_choice.dart';
import 'package:langwij/widgets/vocab/segment_section/ui/vocab_segment_section.dart';
import 'package:langwij/widgets/vocab/training_summary/ui/vocab_mix_summary.dart';
import 'package:langwij/widgets/vocab/training_summary/ui/vocab_training_summary.dart';
import 'package:langwij/widgets/vocab/vocab.dart';

import '../service/vocab_page_service.dart';

class VocabDeckListPage extends ConsumerStatefulWidget {
  const VocabDeckListPage({super.key});

  @override
  ConsumerState<VocabDeckListPage> createState() =>
      _VocabDeckListPageState();
}

class _VocabDeckListPageState extends ConsumerState<VocabDeckListPage> {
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
    final asyncFullyStudiedTermCounts = ref.watch(
      ProgressService.fullyStudiedTermCountByDeckId,
    );
    final asyncFoldState = ref.watch(VocabPageService.foldState);
    final levelTiers = ref.watch(DictionaryService.levelTiers).valueOrNull ?? {};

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
    final foldState = asyncFoldState.valueOrNull;

    if (dictionary == null ||
        targetPack == null ||
        nativePack == null ||
        foldState == null) {
      return _buildLoadingScaffold(
        l10n,
        hasError: asyncDict.hasError ||
            asyncTarget.hasError ||
            asyncNative.hasError ||
            asyncFoldState.hasError,
      );
    }

    return LangwijScaffold(
      title: l10n.navVocabulary,
      child: _buildSegmentSectionList(
        l10n: l10n,
        dictionary: dictionary,
        targetPack: targetPack,
        nativePack: nativePack,
        deckProgressByDeckId: asyncProgress.valueOrNull ?? {},
        fullyStudiedTermCountByDeckId:
            asyncFullyStudiedTermCounts.valueOrNull ?? {},
        levelTierByLevelId: levelTiers,
        unfoldedSegmentId: foldState.unfoldedSegmentId,
        unfoldedLevelId: foldState.unfoldedLevelId,
      ),
    );
  }

  Widget _buildLoadingScaffold(
    AppLocalizations l10n, {
    required bool hasError,
  }) {
    return LangwijScaffold(
      title: l10n.navVocabulary,
      child: Center(
        child: hasError ? Text(l10n.loadError) : const FlesselSpinner(),
      ),
    );
  }

  Widget _buildSegmentSectionList({
    required AppLocalizations l10n,
    required Dictionary dictionary,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required Map<String, DeckProgress> deckProgressByDeckId,
    required Map<String, int> fullyStudiedTermCountByDeckId,
    required Map<String, LevelTier> levelTierByLevelId,
    required String? unfoldedSegmentId,
    required String? unfoldedLevelId,
  }) {
    final segmentSections = VocabPageService.buildVocabSegmentSections(
      dictionary: dictionary,
      targetPack: targetPack,
      nativePack: nativePack,
      deckProgressByDeckId: deckProgressByDeckId,
      fullyStudiedTermCountByDeckId: fullyStudiedTermCountByDeckId,
      levelTierByLevelId: levelTierByLevelId,
    );

    return ListView.separated(
      controller: _scrollController,
      padding: _listPaddingClearOfNavigationBar(),
      itemCount: segmentSections.length,
      separatorBuilder: (_, _) => const FlesselGap.m(),
      itemBuilder: (context, index) {
        final segmentSection = segmentSections[index];
        final segmentId = segmentSection.segmentId;
        return LangwijVocabSegmentSection(
          item: segmentSection,
          isExpanded: segmentId == unfoldedSegmentId,
          onHeaderTap: () => ref
              .read(VocabPageService.foldState.notifier)
              .toggleSegmentFold(segmentId),
          // The study button opens what a tap on that deck in the list
          // opens; the page's own context is given, as a deck tap gives it.
          onStudyTap: (deckCard) => _onDeckTap(
            this.context,
            deckCard,
            dictionary,
            targetPack,
            nativePack,
            l10n,
          ),
          onRefreshTap: () => _showRefreshChoice(
            segmentSection,
            dictionary,
            targetPack,
            nativePack,
            l10n,
          ),
          expandedContent: _buildLevelAccordion(
            levels: segmentSection.levels,
            unfoldedLevelId: unfoldedLevelId,
            l10n: l10n,
            dictionary: dictionary,
            targetPack: targetPack,
            nativePack: nativePack,
          ),
        );
      },
    );
  }

  /// Opens the choice of what to train when a segment is refreshed: a mix
  /// and a few of its fully studied decks are offered. A tap on the mix
  /// closes the choice and starts a mix of the segment. A tap on a deck
  /// closes the choice and opens what a tap on that deck in the list opens.
  /// Cancel only closes it.
  void _showRefreshChoice(
    VocabSegmentSectionData segmentSection,
    Dictionary dictionary,
    LanguagePack targetPack,
    LanguagePack nativePack,
    AppLocalizations l10n,
  ) {
    showFlesselBottomSheet<void>(
      context: context,
      builder: (sheetContext) => LangwijVocabRefreshChoice(
        fullyStudiedDecks: segmentSection.fullyStudiedDecks,
        l10n: l10n,
        onMixTap: () {
          Navigator.of(sheetContext).pop();
          _onMixTap(
            context,
            segmentSection,
            dictionary,
            targetPack,
            nativePack,
            l10n,
          );
        },
        onDeckTap: (deckCard) {
          Navigator.of(sheetContext).pop();
          _onDeckTap(
            context,
            deckCard,
            dictionary,
            targetPack,
            nativePack,
            l10n,
          );
        },
        onCancelTap: () => Navigator.of(sheetContext).pop(),
      ),
    );
  }

  EdgeInsets _listPaddingClearOfNavigationBar() {
    final screenPadding = FlesselLayout.screenPaddingInsets(context);
    return screenPadding.copyWith(
      bottom: screenPadding.bottom + LangwijScaffold.navbarSpacer(context),
    );
  }

  Widget _buildLevelAccordion({
    required List<VocabLevelData> levels,
    required String? unfoldedLevelId,
    required AppLocalizations l10n,
    required Dictionary dictionary,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
  }) {
    return LangwijVocabLevelAccordion(
      levels: levels,
      unfoldedLevelId: unfoldedLevelId,
      l10n: l10n,
      onLevelHeaderTap: (level) => ref
          .read(VocabPageService.foldState.notifier)
          .toggleLevelFold(level.level.id),
      onDeckTap: (deckCard) => _onDeckTap(
        context,
        deckCard,
        dictionary,
        targetPack,
        nativePack,
        l10n,
      ),
    );
  }

  /// How many decks one mix draws its terms from.
  static const int _deckCountOfMix = 4;

  /// How many terms the [decks] hold together.
  static int _countTermsOfDecks(List<VocabDeckCardData> decks) =>
      decks.fold(0, (sum, deckCard) => sum + deckCard.cardCount);

  /// Starts a mix of the segment: a few of its fully studied decks are drawn
  /// by chance, and the mode sheet names them above the modes. Its shuffle
  /// button draws them anew, as often as the learner asks. Then the count
  /// of terms is chosen, and a training round begins over the decks the
  /// sheet showed when the mode was picked.
  Future<void> _onMixTap(
    BuildContext context,
    VocabSegmentSectionData segmentSection,
    Dictionary dictionary,
    LanguagePack targetPack,
    LanguagePack nativePack,
    AppLocalizations l10n,
  ) async {
    List<VocabDeckCardData> drawDecksOfMix() =>
        VocabRefreshDeckPickerService.drawDecksOfMix(
          decks: segmentSection.fullyStudiedDecks,
          count: _deckCountOfMix,
        );

    final decksDrawnFirst = drawDecksOfMix();
    if (_countTermsOfDecks(decksDrawnFirst) <= 0) return;

    // The decks of the mix as the sheet shows them; the sheet's summary
    // listens to them, and its shuffle button puts a new draw here.
    final decksOnScreen = ValueNotifier(decksDrawnFirst);
    final selection = await showLangwijModeSelectionSheet(
      context,
      l10n,
      enableTest: false,
      targetLangCode: targetPack.code,
      nativeLangCode: nativePack.code,
      nativeLangName: l10n.langLabel(nativePack.labelKey),
      targetLangName: l10n.langLabel(targetPack.labelKey),
      summaryBuilder: (_, _) => ValueListenableBuilder(
        valueListenable: decksOnScreen,
        builder: (_, shownDecks, _) => LangwijVocabMixSummary(
          l10n: l10n,
          decks: shownDecks,
          onShuffleTap: () => decksOnScreen.value = drawDecksOfMix(),
        ),
      ),
    );
    final decksOfMix = decksOnScreen.value;
    decksOnScreen.dispose();
    if (selection == null || !context.mounted) return;

    final termCountOfMix = _countTermsOfDecks(decksOfMix);
    if (termCountOfMix <= 0) return;

    final questionCount = await showLangwijQuestionCountSheet(
      context,
      l10n,
      totalCount: termCountOfMix,
      showAll: false,
    );
    if (questionCount == null || !context.mounted) return;

    final scrollOffset = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;

    ref.read(QuizService.round.notifier).startTrainingOverDecks(
      decks: [for (final deckCard in decksOfMix) deckCard.deck],
      deckNameByDeckId: {
        for (final deckCard in decksOfMix)
          deckCard.deck.id: deckCard.numberedName,
      },
      targetPack: targetPack,
      nativePack: nativePack,
      mode: selection.mode,
      questionCount: questionCount,
      roundName: l10n.vocab_mixName,
      originRoute: AppRoutes.home,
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
            originRoute: AppRoutes.home,
            originScrollOffset: scrollOffset,
            terms: dictionary.terms,
          );
    } else {
      final questionCount = await showLangwijQuestionCountSheet(
        context,
        l10n,
        totalCount: cardCount,
      );
      if (questionCount == null || !context.mounted) return;

      await ref.read(QuizService.round.notifier).startDeckTraining(
            deck: deck,
            deckName: deckCard.numberedName,
            targetPack: targetPack,
            nativePack: nativePack,
            mode: selection.mode,
            questionCount: questionCount,
            originRoute: AppRoutes.home,
            originScrollOffset: scrollOffset,
            terms: dictionary.terms,
          );
    }
    if (context.mounted) context.go(AppRoutes.round);
  }
}
