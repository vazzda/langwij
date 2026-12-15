import 'package:flessel/flessel.dart';
import 'package:flutter/material.dart';

import 'package:langwij/l10n/app_localizations.dart';

/// Opens the report sheet, whose content is the report form that
/// [reportFormBuilder] builds: a `LangwijBugReportForm` with the subject of
/// the report. The opener that knows what is reported builds the form, since
/// the subject may have to wait for what the opener reads.
///
/// After a report was sent the sheet is closed and a message says so. A
/// sheet closed with nothing sent shows no message.
Future<void> showLangwijBugReportSheet(
  BuildContext context, {
  required WidgetBuilder reportFormBuilder,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final isReportSent = await showFlesselBottomSheet<bool>(
    context: context,
    title: l10n.bugReport_title,
    builder: reportFormBuilder,
  );
  if (isReportSent != true || !context.mounted) return;

  FlesselSnackBar.show(context, l10n.bugReport_sent);
}
