import 'package:flessel/flessel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/entities/group/group.dart';
import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/bug_report/ui/bug_report_form.dart';
import 'package:langwij/shared/bug_report/ui/bug_report_sheet.dart';

import '../service/term_bug_report_subject_builder_service.dart';

/// Opens the report sheet for the term of [card]. Whatever reports a fault
/// in a term opens the sheet through here, so a term reads in the report
/// the same way wherever it is reported from.
Future<void> showLangwijTermBugReportSheet(
  BuildContext context, {
  required CardModel card,
}) {
  return showLangwijBugReportSheet(
    context,
    reportFormBuilder: (_) => _TermBugReportForm(card: card),
  );
}

/// The report form of the term of [card]. A report names the pair of
/// languages the term is learned in, so the form shows once that pair is
/// read; a spinner stands in its place until then.
class _TermBugReportForm extends ConsumerWidget {
  const _TermBugReportForm({required this.card});

  final CardModel card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageSettings =
        ref.watch(ConfigService.languageSettings).valueOrNull;
    if (languageSettings == null) {
      return const Center(child: FlesselSpinner());
    }

    return LangwijBugReportForm(
      subject: TermBugReportSubjectBuilderService.buildSubjectOfCard(
        card: card,
        languageSettings: languageSettings,
      ),
    );
  }
}
