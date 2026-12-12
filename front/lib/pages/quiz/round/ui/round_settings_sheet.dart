import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/app/config/config.dart';

/// Opens the sheet with the settings a learner can change within a round,
/// as toggles under the title of settings. A change acts at once.
///
/// The round tells which settings it offers: skipping the card of a correct
/// answer, where it shows answer cards at all, and asking the perfective
/// verb of a pair too, where its answers are typed.
void showRoundSettingsSheet(
  BuildContext context, {
  required bool offersSkippingCorrectAnswerCard,
  required bool offersAskingPerfectiveVerbOfPair,
}) {
  final l10n = AppLocalizations.of(context)!;

  showFlesselBottomSheet<void>(
    context: context,
    title: l10n.settingsTitle,
    builder: (_) => _RoundSettingToggles(
      offersSkippingCorrectAnswerCard: offersSkippingCorrectAnswerCard,
      offersAskingPerfectiveVerbOfPair: offersAskingPerfectiveVerbOfPair,
    ),
  );
}

/// The toggles of the settings a round offers, one under the other. Each
/// takes the whole width, its label at the start and its switch at the end,
/// so the switches stand in one column. They read the stored settings
/// themselves, so a change shows at once.
class _RoundSettingToggles extends ConsumerWidget {
  const _RoundSettingToggles({
    required this.offersSkippingCorrectAnswerCard,
    required this.offersAskingPerfectiveVerbOfPair,
  });

  final bool offersSkippingCorrectAnswerCard;
  final bool offersAskingPerfectiveVerbOfPair;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // Every setting stands at its default while the settings are being read.
    final appSettings =
        ref.watch(ConfigService.appSettings).valueOrNull ?? const AppSettings();
    final configService = ref.read(ConfigService.instance);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (offersSkippingCorrectAnswerCard)
          FlesselSwitchLabeled(
            value: appSettings.skipsCorrectAnswerCard,
            label: l10n.round_skipCorrectCards,
            fullWidth: true,
            onChanged: configService.setSkipsCorrectAnswerCard,
          ),
        if (offersAskingPerfectiveVerbOfPair)
          FlesselSwitchLabeled(
            value: appSettings.asksPerfectiveVerbOfPair,
            label: l10n.round_askPerfectiveToo,
            fullWidth: true,
            onChanged: configService.setAsksPerfectiveVerbOfPair,
          ),
      ],
    );
  }
}
