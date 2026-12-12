import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/group/group.dart';

import 'term_bug_report_sheet.dart';
import 'term_picker_sheet.dart';

/// The button that reports a fault in a term, in two forms.
///
/// For a screen of several terms there is one button for all of them: a tap
/// opens a modal with the list of the terms, and a tap on a term there
/// closes the list and opens the report sheet for that term. With no terms
/// to list the button is disabled.
///
/// For one term, a tap opens the report sheet for that term at once.
class LangwijTermBugReportButton extends StatelessWidget {
  /// The button of a screen that lists [cards]: the learner picks the term
  /// to report among them, in the order given.
  const LangwijTermBugReportButton({
    super.key,
    required List<CardModel> cards,
    this.size = FlesselSize.m,
  })  : _cardsToPickFrom = cards,
        _cardReportedAtOnce = null;

  /// The button of the one term of [card]: a tap reports that term.
  const LangwijTermBugReportButton.ofTerm({
    super.key,
    required CardModel card,
    this.size = FlesselSize.m,
  })  : _cardsToPickFrom = const [],
        _cardReportedAtOnce = card;

  /// The terms the modal lists, in the order shown; none for the button of
  /// one term.
  final List<CardModel> _cardsToPickFrom;

  /// The term a tap reports with no list to pick from; null for the button
  /// of several terms.
  final CardModel? _cardReportedAtOnce;

  /// The size of the button.
  final FlesselSize size;

  @override
  Widget build(BuildContext context) {
    return FlesselButton(
      variant: FlesselVariant.danger,
      icon: PhosphorIconsBold.bug,
      size: size,
      onPressed: _findActionOfTapOrNull(context),
    );
  }

  /// What a tap does: it reports the one term, or lets the learner pick
  /// among the listed terms. Null, which disables the button, where there
  /// is no term to list.
  VoidCallback? _findActionOfTapOrNull(BuildContext context) {
    final cardReportedAtOnce = _cardReportedAtOnce;
    if (cardReportedAtOnce != null) {
      return () => showLangwijTermBugReportSheet(
            context,
            card: cardReportedAtOnce,
          );
    }
    if (_cardsToPickFrom.isEmpty) return null;
    return () => _pickTermAndReportIt(context);
  }

  /// Lets the learner pick one of the listed terms in the modal, then opens
  /// the report sheet for the picked one. A modal closed without a pick
  /// opens nothing.
  Future<void> _pickTermAndReportIt(BuildContext context) async {
    final pickedCard = await showLangwijTermPickerSheet(
      context,
      title: AppLocalizations.of(context)!.bugReport_title,
      cards: _cardsToPickFrom,
    );
    if (pickedCard == null || !context.mounted) return;

    await showLangwijTermBugReportSheet(context, card: pickedCard);
  }
}
