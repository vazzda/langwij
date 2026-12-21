import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/progress/progress.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/widgets/drill/drill.dart';

/// The tools screen's fold state and display data: which tools stand
/// unfolded, and the levels of the tools with their groups.
class ToolsPageService {
  ToolsPageService(this._ref);
  final Ref _ref;

  static final instance = Provider((ref) => ToolsPageService(ref));

  /// The ids the fold state of each tool's level is stored under.
  static const String _foldStateIdOfConjugations = 'tool_conjugations';
  static const String _foldStateIdOfAgreement = 'tool_agreement';

  /// A tool whose fold state was never stored stands folded.
  static const bool _isToolUnfoldedWithoutStoredFoldState = false;

  /// The tools that stand unfolded in the language being learned: those
  /// the learner left unfolded. None until the stored fold states are read.
  static final unfoldedToolKinds = Provider<Set<DrillToolKind>>((ref) {
    final isUnfoldedByFoldStateId =
        ref.watch(ConfigService.levelFoldOverrides).valueOrNull ?? const {};
    return {
      for (final toolKind in DrillToolKind.values)
        if (isUnfoldedByFoldStateId[_foldStateIdOfToolKind(toolKind)] ??
            _isToolUnfoldedWithoutStoredFoldState)
          toolKind,
    };
  });

  /// Folds the tool [toolKind] when it stands unfolded, and unfolds it
  /// otherwise; the new fold state is stored.
  Future<void> toggleFoldOfTool(DrillToolKind toolKind) async {
    await _ref.read(ConfigService.instance).toggleLevelFold(
          _foldStateIdOfToolKind(toolKind),
          currentlyExpanded: _ref.read(unfoldedToolKinds).contains(toolKind),
        );
  }

  /// The id the fold state of the level of the tool [toolKind] is stored
  /// under.
  static String _foldStateIdOfToolKind(DrillToolKind toolKind) {
    return switch (toolKind) {
      DrillToolKind.conjugations => _foldStateIdOfConjugations,
      DrillToolKind.agreement => _foldStateIdOfAgreement,
    };
  }

  /// The levels of the tools the drills of the language hold, in the order
  /// of the tools; a tool the drills hold no group for has no level.
  ///
  /// The names are localized copy, so the screen gives them: the name of a
  /// tool through [nameOfToolKind], the name of a group through
  /// [nameOfGroup].
  static List<DrillLevelData> buildDrillLevels({
    required LanguageDrillCatalog drillCatalog,
    required Map<String, DeckProgress> deckProgressByDeckId,
    required Set<String> idsOfLeadingFullyStudiedSegments,
    required LanguagePack nativePack,
    required String Function(DrillToolKind toolKind) nameOfToolKind,
    required String Function(GroupModel group) nameOfGroup,
  }) {
    final levels = <DrillLevelData>[];
    for (final toolKind in DrillToolKind.values) {
      final groups = drillCatalog.groupsOfToolKind(toolKind);
      if (groups.isEmpty) continue;

      levels.add(
        DrillLevelData(
          toolKind: toolKind,
          name: nameOfToolKind(toolKind),
          groups: [
            for (final group in groups)
              _buildGroupCardData(
                toolKind: toolKind,
                group: group,
                deckProgressByDeckId: deckProgressByDeckId,
                nameOfGroup: nameOfGroup,
              ),
          ],
          nameOfRequiredSegmentNotStudied:
              _resolveNameOfRequiredSegmentNotStudied(
            toolKind: toolKind,
            drillCatalog: drillCatalog,
            idsOfLeadingFullyStudiedSegments: idsOfLeadingFullyStudiedSegments,
            nativePack: nativePack,
          ),
        ),
      );
    }
    return levels;
  }

  /// What the row of the group [group] of the tool [toolKind] shows.
  static DrillGroupCardData _buildGroupCardData({
    required DrillToolKind toolKind,
    required GroupModel group,
    required Map<String, DeckProgress> deckProgressByDeckId,
    required String Function(GroupModel group) nameOfGroup,
  }) {
    final preview = GroupService.groupPreviewText(group);

    return DrillGroupCardData(
      group: group,
      name: nameOfGroup(group),
      cardCount: wordCount(group),
      words: preview.isNotEmpty ? [preview] : <String>[],
      progress: deckProgressByDeckId[
          _progressIdOfGroup(toolKind: toolKind, group: group)],
    );
  }

  /// The id the record of the rounds of the group [group] is stored under,
  /// which depends on the tool the group belongs to.
  static String _progressIdOfGroup({
    required DrillToolKind toolKind,
    required GroupModel group,
  }) {
    return switch (toolKind) {
      DrillToolKind.conjugations => group.id,
      DrillToolKind.agreement =>
        AgreementRound.progressIdOfAdjectiveGroup(group.id),
    };
  }

  /// The name of the vocabulary segment the drills of the language require
  /// for the tool [toolKind], while the learner has not studied the
  /// vocabulary through it. Null for a tool that requires no segment and
  /// for one whose segment is studied.
  static String? _resolveNameOfRequiredSegmentNotStudied({
    required DrillToolKind toolKind,
    required LanguageDrillCatalog drillCatalog,
    required Set<String> idsOfLeadingFullyStudiedSegments,
    required LanguagePack nativePack,
  }) {
    final requiredSegmentId =
        drillCatalog.requiredSegmentIdByToolKind[toolKind];
    if (requiredSegmentId == null) return null;
    if (idsOfLeadingFullyStudiedSegments.contains(requiredSegmentId)) {
      return null;
    }
    return nativePack.nameOfVocabularyDeckSegment(requiredSegmentId);
  }
}
