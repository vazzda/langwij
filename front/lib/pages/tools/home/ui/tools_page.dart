import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/l10n/app_localizations_ext.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/entities/saved_term/saved_term.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/features/quiz/ui/mode_selection_sheet.dart';
import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_scaffold.dart';
import 'package:langwij/widgets/drill/group_card/model/drill_group_card_data.dart';
import 'package:langwij/widgets/drill/group_card/model/drill_level_data.dart';
import 'package:langwij/widgets/drill/level_card/ui/drill_level_card.dart';
import 'package:langwij/widgets/vocab/deck_card/ui/vocab_deck_card.dart';
import 'package:langwij/widgets/vocab/training_summary/ui/vocab_saved_terms_summary.dart';
import 'package:langwij/widgets/vocab/vocab.dart';

const _conjugationsLevelId = 'tool_conjugations';
const _agreementLevelId = 'tool_agreement';

class ToolsPage extends ConsumerStatefulWidget {
  const ToolsPage({super.key});

  @override
  ConsumerState<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends ConsumerState<ToolsPage> {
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
    final t = FlesselThemes.of(context);
    final asyncGroups = ref.watch(GroupService.groups);
    final asyncProgress = ref.watch(ProgressService.allDeckProgress);
    final asyncLangSettings = ref.watch(ConfigService.languageSettings);
    final langSettings = asyncLangSettings.valueOrNull;
    final foldOverrides =
        ref.watch(ConfigService.levelFoldOverrides).valueOrNull ?? {};
    final dictionary = ref.watch(DictionaryService.dictionary).valueOrNull;
    final targetPack = ref.watch(DictionaryService.targetPack).valueOrNull;
    final nativePack = ref.watch(DictionaryService.nativePack).valueOrNull;
    final savedDeck = ref.watch(SavedTermService.savedDeck).valueOrNull;

    if (langSettings == null) {
      return LangwijScaffold(
        title: l10n.navTools,
        child: const Center(child: FlesselSpinner()),
      );
    }

    if (asyncGroups.hasValue &&
        _pendingScrollOffset != null &&
        !_scrollRestored) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _restoreScrollPosition();
      });
    }

    final allProgress = asyncProgress.valueOrNull ?? {};

    return LangwijScaffold(
      title: l10n.navTools,
      child: asyncGroups.when(
        data: (groups) {
          final levels = _buildLevels(
            groups: groups,
            allProgress: allProgress,
            l10n: l10n,
          );

          // The deck of the learner's saved terms stands first, above the
          // drill levels, once what it is built from is loaded.
          final itemsAboveLevels = <Widget>[
            if (dictionary != null &&
                targetPack != null &&
                nativePack != null &&
                savedDeck != null)
              _buildSavedDeckCard(
                context,
                dictionary: dictionary,
                targetPack: targetPack,
                nativePack: nativePack,
                savedDeck: savedDeck,
                l10n: l10n,
              ),
          ];

          if (levels.isEmpty && itemsAboveLevels.isEmpty) {
            return Center(
              child: Text(
                l10n.tools_emptyState,
                style: FlesselFonts.contentM.copyWith(color: t.fgSecondary),
              ),
            );
          }

          return ListView.separated(
            controller: _scrollController,
            padding: FlesselLayout.screenPaddingInsets(context).copyWith(
              bottom: FlesselLayout.screenPaddingInsets(context).bottom +
                  LangwijScaffold.navbarSpacer(context),
            ),
            itemCount: itemsAboveLevels.length + levels.length,
            separatorBuilder: (_, _) => const FlesselGap.m(),
            itemBuilder: (context, index) {
              if (index < itemsAboveLevels.length) {
                return itemsAboveLevels[index];
              }

              final level = levels[index - itemsAboveLevels.length];
              final isExpanded = foldOverrides[level.id] ?? false;
              return LangwijDrillLevelCard(
                item: level,
                l10n: l10n,
                isExpanded: isExpanded,
                onToggle: () =>
                    ref.read(ConfigService.instance).toggleLevelFold(
                          level.id,
                          currentlyExpanded: isExpanded,
                        ),
                onGroupTap: (groupData) => _onGroupTap(
                  context,
                  groupData,
                  groups,
                  level.id,
                  l10n,
                ),
              );
            },
          );
        },
        loading: () => const Center(child: FlesselSpinner()),
        error: (e, st) => Center(child: Text(l10n.loadError)),
      ),
    );
  }

  List<DrillLevelData> _buildLevels({
    required List<GroupModel> groups,
    required Map<String, DeckProgress> allProgress,
    required AppLocalizations l10n,
  }) {
    final levels = <DrillLevelData>[];

    final conjugationGroups =
        groups.where((g) => g.type == GroupType.endings).toList();
    if (conjugationGroups.isNotEmpty) {
      levels.add(_buildLevel(
        id: _conjugationsLevelId,
        name: l10n.tools_conjugations,
        groups: conjugationGroups,
        allProgress: allProgress,
        isAgreement: false,
        l10n: l10n,
      ));
    }

    final adjectiveGroups = GroupService.adjectiveGroups(groups);
    if (adjectiveGroups.isNotEmpty) {
      levels.add(_buildLevel(
        id: _agreementLevelId,
        name: l10n.tools_agreement,
        groups: adjectiveGroups,
        allProgress: allProgress,
        isAgreement: true,
        l10n: l10n,
      ));
    }

    return levels;
  }

  DrillLevelData _buildLevel({
    required String id,
    required String name,
    required List<GroupModel> groups,
    required Map<String, DeckProgress> allProgress,
    required bool isAgreement,
    required AppLocalizations l10n,
  }) {
    final groupCards = <DrillGroupCardData>[];

    for (final group in groups) {
      final progressId = isAgreement
          ? AgreementRound.progressIdOfAdjectiveGroup(group.id)
          : group.id;
      final progress = allProgress[progressId];
      final count = wordCount(group);
      final preview = GroupService.groupPreviewText(group);
      final words = preview.isNotEmpty ? [preview] : <String>[];
      final coverage = progress != null && progress.totalProgress > 0
          ? progress.totalProgress.round()
          : null;

      groupCards.add(DrillGroupCardData(
        group: group,
        name: l10n.groupLabel(group.labelKey),
        cardCount: count,
        words: words,
        coverage: coverage,
        progress: progress,
      ));
    }

    return DrillLevelData(
      id: id,
      name: name,
      groups: groupCards,
    );
  }

  /// The display data of the deck of the learner's saved terms.
  static VocabDeckCardData _buildSavedDeckCardData(
    VocabDeckModel savedDeck, {
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required AppLocalizations l10n,
  }) {
    return VocabDeckCardDataBuilderService.buildVocabDeckCardDataOfSavedTerms(
      deck: savedDeck,
      name: l10n.savedTerms_title,
      targetPack: targetPack,
      nativePack: nativePack,
    );
  }

  /// The card of the deck of the learner's saved terms, as a deck of the
  /// Specialized page looks: its icon, its title, the count of its terms
  /// with their names, and no progress. A deck with no terms shows, in
  /// place of them, what the deck is; it takes a tap all the same.
  Widget _buildSavedDeckCard(
    BuildContext context, {
    required Dictionary dictionary,
    required LanguagePack targetPack,
    required LanguagePack nativePack,
    required VocabDeckModel savedDeck,
    required AppLocalizations l10n,
  }) {
    final savedDeckCard = _buildSavedDeckCardData(
      savedDeck,
      targetPack: targetPack,
      nativePack: nativePack,
      l10n: l10n,
    );

    return LangwijVocabDeckCard(
      item: savedDeckCard,
      l10n: l10n,
      transparent: false,
      infoInPlaceOfNames:
          savedDeckCard.cardCount > 0 ? null : l10n.savedTerms_emptyInfo,
      onTap: () => _onSavedDeckTap(
        context,
        dictionary: dictionary,
        targetPack: targetPack,
        nativePack: nativePack,
        l10n: l10n,
      ),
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
          originRoute: AppRoutes.tools,
          originScrollOffset: scrollOffset,
          terms: dictionary.terms,
        );
    if (context.mounted) context.go(AppRoutes.round);
  }

  Future<void> _onGroupTap(
    BuildContext context,
    DrillGroupCardData groupData,
    List<GroupModel> allGroups,
    String levelId,
    AppLocalizations l10n,
  ) async {
    final group = groupData.group;
    final totalCards = group.cards.length;
    if (totalCards <= 0) return;

    final selectedCount = await showLangwijQuestionCountSheet(
      context,
      l10n,
      totalCount: totalCards,
    );
    if (selectedCount == null || !context.mounted) return;

    final scrollOffset = _scrollController.hasClients
        ? _scrollController.offset
        : 0.0;

    if (levelId == _agreementLevelId) {
      ref.read(QuizService.round.notifier).startAgreement(
            adjectiveGroup: group,
            allGroups: allGroups,
            mode: QuizMode.write,
            questionCount: selectedCount,
            roundName: l10n.parentAgreement,
            originRoute: AppRoutes.tools,
            originScrollOffset: scrollOffset,
          );
    } else {
      ref.read(QuizService.instance).selectGroup(group);
      ref.read(QuizService.round.notifier).startConjugation(
            group: group,
            mode: QuizMode.write,
            questionCount: selectedCount,
            roundName: groupData.name,
            originRoute: AppRoutes.tools,
            originScrollOffset: scrollOffset,
          );
    }
    if (context.mounted) context.go(AppRoutes.round);
  }
}
