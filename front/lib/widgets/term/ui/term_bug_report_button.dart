import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';
import 'package:langwij/shared/bug_report/ui/bug_report_sheet.dart';

import 'term_picker_sheet.dart';

/// The button that reports a fault in a term: one button for a whole
/// screen of terms. A tap opens a modal with the list of [cards]; a tap on
/// a term there closes the list and opens the report sheet for that term.
/// With no cards to list the button is disabled.
class LangwijTermBugReportButton extends StatelessWidget {
  const LangwijTermBugReportButton({
    super.key,
    required this.cards,
    this.size = FlesselSize.m,
  });

  /// The terms the modal lists, in the order shown.
  final List<CardModel> cards;

  /// The size of the button.
  final FlesselSize size;

  @override
  Widget build(BuildContext context) {
    return FlesselButton(
      variant: FlesselVariant.danger,
      icon: PhosphorIconsBold.bug,
      size: size,
      onPressed: cards.isEmpty ? null : () => _pickTermAndReportIt(context),
    );
  }

  /// Lets the learner pick one of [cards] in the modal, then opens the
  /// report sheet for the picked one. A modal closed without a pick opens
  /// nothing.
  Future<void> _pickTermAndReportIt(BuildContext context) async {
    final pickedCard = await showLangwijTermPickerSheet(
      context,
      title: AppLocalizations.of(context)!.bugReport_title,
      cards: cards,
    );
    if (pickedCard == null || !context.mounted) return;

    await showLangwijBugReportSheet(
      context,
      targetText: pickedCard.targetAnswer,
      nativeText: pickedCard.nativeText,
    );
  }
}
