import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';

/// The note the report form shows when a report could not be sent: the
/// report was not sent and can be sent again. It stands on the promo
/// surface in its danger mood. The form sets the gaps around it, so it has
/// no margin.
class LangwijBugReportSendFailureNote extends StatelessWidget {
  const LangwijBugReportSendFailureNote({super.key});

  static const FlesselSurface _surface = FlesselSurface.s21;
  static const FlesselVariant _variant = FlesselVariant.danger;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final t = FlesselThemes.of(context);
    final textColor = t.surfaceOf(_surface).resolve(_variant).fg;

    return FlesselCard(
      surface: _surface,
      colorVariant: _variant,
      margin: FlesselSize.none,
      child: Text(
        l10n.bugReport_sendFailed,
        style: FlesselFonts.contentBody.copyWith(color: textColor),
      ),
    );
  }
}
