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
import 'package:langwij/widgets/vocab/deck_card/ui/vocab_deck_card.dart';
import 'package:langwij/widgets/vocab/deck_card/ui/vocab_deck_list.dart';
import 'package:langwij/widgets/vocab/training_summary/ui/vocab_training_summary.dart';
import 'package:langwij/widgets/vocab/vocab.dart';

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

    final specializedLevel = _findSpecializedLevel(dictionary);
    if (specializedLevel == null) {
      return LangwijScaffold(
        title: l10n.navSpecialized,
        child: Center(child: Text(l10n.loadError)),
      );
    }

    final levelData = VocabLevelDataBuilderService.buildVocabLevelData(
      level: specializedLevel,
      decksByDeckId: dictionary.decksById,
      targetPack: targetPack,
      nativePack: nativePack,
      deckProgressByDeckId: allProgress,
      deckNumberByDeckId: const {},
      levelTier: levelTiers[specializedLevel.id] ?? LevelTier.premium,
    );

    final title = nativePack.levelMeta[specializedLevel.id]?.name
        ?? l10n.navSpecialized;

    final decks = levelData.decks;
    final studiedDecks = [
      for (final deck in decks)
        if (deck.studyPhase != VocabDeckStudyPhase.notStarted) deck,
    ];
    final notStudiedDecks = [
      for (final deck in decks)
        if (deck.studyPhase == VocabDeckStudyPhase.notStarted) deck,
    ];
    final showsGroupHeadings =
        studiedDecks.isNotEmpty && notStudiedDecks.isNotEmpty;
    final t = FlesselThemes.of(context);

    return LangwijScaffold(
      title: title,
      child: ListView(
        controller: _scrollController,
        padding: FlesselLayout.screenPaddingInsets(context).copyWith(
          bottom: FlesselLayout.screenPaddingInsets(context).bottom + LangwijScaffold.navbarSpacer(context),
        ),
        children: [
          if (showsGroupHeadings) ...[
            _buildGroupHeading(l10n.vocab_inProgress, t),
            const FlesselGap.s(),
          ],
          if (studiedDecks.isNotEmpty)
            FlesselCard(
              margin: FlesselSize.none,
              child: LangwijVocabDeckList(
                decks: studiedDecks,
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
            ),
          if (showsGroupHeadings) ...[
            const FlesselGap.xl(),
            _buildGroupHeading(l10n.vocab_notStudied, t),
            const FlesselGap.s(),
          ],
          ..._buildDeckCards(
            context,
            decks: notStudiedDecks,
            dictionary: dictionary,
            targetPack: targetPack,
            nativePack: nativePack,
            l10n: l10n,
          ),
        ],
      ),
    );
  }

  /// The heading of a group of decks, in capitals. Both headings are built
  /// here, so that their look cannot drift apart.
  static Widget _buildGroupHeading(String title, FlesselThemeData t) {
    return Text(
      title.toUpperCase(),
      style: FlesselFonts.contentTitle.copyWith(color: t.fg),
    );
  }

  /// The cards of one group of decks, in the group's order, with a gap
  /// between each two.
  List<Widget> _buildDeckCards(
    BuildContext context, {
    required List<VocabDeckCardData> decks,
    required Dictionary dictionary,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required AppLocalizations l10n,
  }) {
    return [
      for (final (deckIndex, deck) in decks.indexed) ...[
        if (deckIndex > 0) const FlesselGap.m(),
        LangwijVocabDeckCard(
          item: deck,
          l10n: l10n,
          transparent: false,
          onTap: () => _onDeckTap(
            context,
            deck,
            dictionary,
            targetPack,
            nativePack,
            l10n,
          ),
        ),
      ],
    ];
  }

  Level? _findSpecializedLevel(Dictionary dictionary) {
    for (final level in dictionary.levels) {
      if (level.id == Level.specializedLevelId) return level;
    }
    return null;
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
            originRoute: AppRoutes.specialized,
            originScrollOffset: scrollOffset,
            terms: dictionary.terms,
          );
    }
    if (context.mounted) context.go(AppRoutes.round);
  }
}
