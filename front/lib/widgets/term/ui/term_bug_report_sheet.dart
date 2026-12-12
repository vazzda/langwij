import 'package:flutter/material.dart';

import 'package:langwij/entities/group/group.dart';
import 'package:langwij/shared/bug_report/ui/bug_report_sheet.dart';

/// Opens the report sheet for the term of [card]. Whatever reports a fault
/// in a term opens the sheet through here, so a term reads in the report
/// the same way wherever it is reported from.
Future<void> showLangwijTermBugReportSheet(
  BuildContext context, {
  required CardModel card,
}) {
  return showLangwijBugReportSheet(
    context,
    targetText: card.targetAnswer,
    nativeText: card.nativeText,
  );
}
