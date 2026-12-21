import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/l10n/app_localizations_ext.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/features/quiz/ui/mode_selection_sheet.dart';
import 'package:langwij/shared/app/routing/routing.dart';
import 'package:langwij/shared/danger_note/ui/danger_note.dart';
import 'package:langwij/shared/nav_bar/ui/langwij_scaffold.dart';
import 'package:langwij/widgets/drill/drill.dart';
import 'package:langwij/widgets/drill/level_card/ui/drill_level_card.dart';

import '../service/tools_page_service.dart';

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
    final asyncDrillCatalog = ref.watch(GroupService.drillCatalog);
    final asyncProgress = ref.watch(ProgressService.allDeckProgress);
    final asyncIdsOfLeadingFullyStudiedSegments = ref.watch(
      ProgressService.idsOfLeadingFullyStudiedVocabularySegments,
    );
    final asyncNativePack = ref.watch(DictionaryService.nativePack);
    final unfoldedToolKinds = ref.watch(ToolsPageService.unfoldedToolKinds);

    final drillCatalog = asyncDrillCatalog.valueOrNull;
    final idsOfLeadingFullyStudiedSegments =
        asyncIdsOfLeadingFullyStudiedSegments.valueOrNull;
    final nativePack = asyncNativePack.valueOrNull;

    // Whether a tool shows the notice of its required segment is known only
    // once the studied segments and the names of the segments are read.
    if (drillCatalog == null ||
        idsOfLeadingFullyStudiedSegments == null ||
        nativePack == null) {
      return _buildLoadingScaffold(
        l10n,
        hasError: asyncDrillCatalog.hasError ||
            asyncIdsOfLeadingFullyStudiedSegments.hasError ||
            asyncNativePack.hasError,
      );
    }

    if (asyncDrillCatalog.hasValue &&
        _pendingScrollOffset != null &&
        !_scrollRestored) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _restoreScrollPosition();
      });
    }

    return LangwijScaffold(
      title: l10n.navTools,
      child: _buildLevelList(
        l10n: l10n,
        drillCatalog: drillCatalog,
        deckProgressByDeckId: asyncProgress.valueOrNull ?? {},
        idsOfLeadingFullyStudiedSegments: idsOfLeadingFullyStudiedSegments,
        nativePack: nativePack,
        unfoldedToolKinds: unfoldedToolKinds,
      ),
    );
  }

  Widget _buildLoadingScaffold(
    AppLocalizations l10n, {
    required bool hasError,
  }) {
    return LangwijScaffold(
      title: l10n.navTools,
      child: Center(
        child: hasError ? Text(l10n.loadError) : const FlesselSpinner(),
      ),
    );
  }

  /// The levels of the tools as a list; for a language that has no tools,
  /// the note that says so.
  Widget _buildLevelList({
    required AppLocalizations l10n,
    required LanguageDrillCatalog drillCatalog,
    required Map<String, DeckProgress> deckProgressByDeckId,
    required Set<String> idsOfLeadingFullyStudiedSegments,
    required LanguagePack nativePack,
    required Set<DrillToolKind> unfoldedToolKinds,
  }) {
    final levels = ToolsPageService.buildDrillLevels(
      drillCatalog: drillCatalog,
      deckProgressByDeckId: deckProgressByDeckId,
      idsOfLeadingFullyStudiedSegments: idsOfLeadingFullyStudiedSegments,
      nativePack: nativePack,
      nameOfToolKind: (toolKind) => _nameOfToolKind(l10n, toolKind),
      nameOfGroup: (group) => l10n.groupLabel(group.labelKey),
    );
    final listPadding = _listPaddingClearOfNavigationBar();

    if (levels.isEmpty) {
      return ListView(
        padding: listPadding,
        children: [LangwijDangerNote(text: l10n.tools_emptyState)],
      );
    }

    // Every level brings the gap under it as its own margin.
    return ListView.builder(
      controller: _scrollController,
      padding: listPadding,
      itemCount: levels.length,
      itemBuilder: (context, index) {
        final level = levels[index];
        return LangwijDrillLevelCard(
          item: level,
          l10n: l10n,
          isExpanded: unfoldedToolKinds.contains(level.toolKind),
          onToggle: () => ref
              .read(ToolsPageService.instance)
              .toggleFoldOfTool(level.toolKind),
          onGroupTap: (groupData) => _onGroupTap(
            context,
            groupData,
            drillCatalog.groups,
            level.toolKind,
            l10n,
          ),
        );
      },
    );
  }

  EdgeInsets _listPaddingClearOfNavigationBar() {
    final screenPadding = FlesselLayout.screenPaddingInsets(context);
    return screenPadding.copyWith(
      bottom: screenPadding.bottom + LangwijScaffold.navbarSpacer(context),
    );
  }

  /// The name the level of the tool [toolKind] shows.
  static String _nameOfToolKind(
    AppLocalizations l10n,
    DrillToolKind toolKind,
  ) {
    return switch (toolKind) {
      DrillToolKind.conjugations => l10n.tools_conjugations,
      DrillToolKind.agreement => l10n.tools_agreement,
    };
  }

  Future<void> _onGroupTap(
    BuildContext context,
    DrillGroupCardData groupData,
    List<GroupModel> allGroups,
    DrillToolKind toolKind,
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

    switch (toolKind) {
      case DrillToolKind.agreement:
        ref.read(QuizService.round.notifier).startAgreement(
              adjectiveGroup: group,
              allGroups: allGroups,
              mode: QuizMode.write,
              questionCount: selectedCount,
              roundName: l10n.parentAgreement,
              originRoute: AppRoutes.tools,
              originScrollOffset: scrollOffset,
            );
      case DrillToolKind.conjugations:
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
