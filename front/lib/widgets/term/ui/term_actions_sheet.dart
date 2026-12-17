import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/entities/saved_term/saved_term.dart';
import 'package:langwij/features/quiz/quiz.dart';

import 'term_bug_report_sheet.dart';

/// Opens the sheet with what can be done with the term of [card], titled
/// with its learned word: the button that saves the term to the learner's
/// own deck, or removes it from there where it is saved already, and the
/// button that reports a fault in the term. A card that is no term of the
/// dictionary, as that of a drill of the tools, has the report alone.
///
/// Saving and removing close the sheet. The report closes it and opens
/// the report sheet for the term.
Future<void> showLangwijTermActionsSheet(
  BuildContext context, {
  required CardModel card,
}) async {
  final isReportWanted = await showFlesselBottomSheet<bool>(
    context: context,
    title: card.targetAnswer,
    builder: (_) => _TermActions(card: card),
  );
  if (isReportWanted != true || !context.mounted) return;

  await showLangwijTermBugReportSheet(context, card: card);
}

/// The buttons of the sheet, one under the other from the start side, each
/// as wide as its icon and label. The sheet closes with true where the
/// report is wanted, with false after a save or a removal.
class _TermActions extends ConsumerWidget {
  const _TermActions({required this.card});

  final CardModel card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final card = this.card;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (card is VocabCard) ...[
          _buildSaveOrRemoveButton(context, ref, l10n, termId: card.termId),
          const FlesselGap.m(),
        ],
        FlesselButton(
          variant: FlesselVariant.danger,
          icon: PhosphorIconsBold.bug,
          label: l10n.bugReport_title,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }

  /// The button that saves the term, or removes it where it is saved
  /// already. It is disabled until the saved terms are read.
  Widget _buildSaveOrRemoveButton(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    required String termId,
  }) {
    final savedTermIds =
        ref.watch(SavedTermService.savedDeck).valueOrNull?.termIds;
    final isSaved = savedTermIds?.contains(termId) ?? false;

    return FlesselButton(
      variant: FlesselVariant.accent,
      icon: isSaved
          ? PhosphorIconsFill.bookmarkSimple
          : PhosphorIconsBold.bookmarkSimple,
      label: isSaved ? l10n.savedTerms_remove : l10n.savedTerms_save,
      onPressed: savedTermIds == null
          ? null
          : () async {
              final navigator = Navigator.of(context);
              final savedTermService = ref.read(SavedTermService.instance);
              if (isSaved) {
                await savedTermService.removeTerm(termId);
              } else {
                await savedTermService.saveTerm(termId);
              }
              navigator.pop(false);
            },
    );
  }
}
