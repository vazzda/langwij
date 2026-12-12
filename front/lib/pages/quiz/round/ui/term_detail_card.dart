import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/features/pronunciation/pronunciation.dart';
import 'package:langwij/features/quiz/model/vocab_card.dart';

import 'term_example.dart';
import 'term_forms_line.dart';
import 'term_info_section.dart';
import 'term_labelled_line.dart';
import 'term_title.dart';

/// What the dictionary holds about the word of a card, row under row. First
/// a row of two columns: on the left the info section, standing in the room
/// of the card's top padding, and under it the word; on the right the sound
/// button, centred on the row's height. Then, each across the whole card
/// and behind its label: the perfective verb of an aspect pair, the example,
/// and last the forms of the word where it has any. A pair of verbs is
/// titled with its imperfective verb and shows the forms of that verb.
class TermDetailCard extends ConsumerWidget {
  const TermDetailCard({super.key, required this.card});

  /// The distance of the content from the card's border, the one a card
  /// gives by default. The word starts at this distance from the top.
  static const FlesselSize _paddingAroundContent = FlesselSize.m;

  /// The distance of the info section from the card's top border. The
  /// section stands in the room between this padding and the word.
  static const FlesselSize _paddingAboveInfo = FlesselSize.xxs;

  /// How far the info section is drawn below its place in that room. It
  /// comes that much closer to the word, and nothing else moves.
  static const double _infoShiftDown = FlesselLayout.gapXs;

  final VocabCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final card = this.card;
    final example = card.targetNote;
    final contentPadding = FlesselLayout.cardPadding(_paddingAroundContent);
    final paddingAboveInfo = FlesselLayout.cardPadding(_paddingAboveInfo);

    // The card's own padding is taken off and given here, so that the info
    // section can stand inside the top padding while the word keeps the
    // place the default padding gives it.
    return FlesselCard(
      margin: FlesselSize.none,
      padding: FlesselSize.none,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          contentPadding,
          paddingAboveInfo,
          contentPadding,
          contentPadding,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: _buildInfoAboveWord(
                    infoRoomHeight: contentPadding - paddingAboveInfo,
                  ),
                ),
                const FlesselGap.s(),
                _buildSoundButton(context, ref, l10n),
              ],
            ),
            if (card is PairVocabCard) ...[
              const FlesselGap.xxs(),
              TermLabelledLine(
                label: l10n.quiz_aspectPerfective,
                runs: [(text: card.perfectiveText, isAccented: true)],
              ),
            ],
            if (example != null) ...[
              const FlesselGap.s(),
              TermExample(example: example),
            ],
            if (card.shownFormLine != null) ...[
              // Under the example the forms stand as far from it as it
              // stands from what is above; with no example they stay close
              // to the word.
              if (example != null)
                const FlesselGap.s()
              else
                const FlesselGap.xxs(),
              TermFormsLine(card: card),
            ],
          ],
        ),
      ),
    );
  }

  /// The room of the info section, [infoRoomHeight] high, with the section
  /// at its bottom and drawn a little lower still; directly under the room,
  /// the word.
  Widget _buildInfoAboveWord({required double infoRoomHeight}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: infoRoomHeight,
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            child: Transform.translate(
              offset: const Offset(0.0, _infoShiftDown),
              child: TermInfoSection(card: card),
            ),
          ),
        ),
        TermTitle(text: _titleText),
      ],
    );
  }

  /// The word the card is titled with: of a pair of verbs, the imperfective
  /// one.
  String get _titleText => switch (card) {
        SimpleVocabCard(:final targetText) => targetText,
        PairVocabCard(:final imperfectiveText) => imperfectiveText,
      };

  Widget _buildSoundButton(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) {
    return Semantics(
      label: l10n.termCard_soundSemantics,
      button: true,
      child: FlesselButton(
        icon: PhosphorIcons.speakerHigh(),
        size: FlesselSize.m,
        surface: FlesselSurface.s21,
        onPressed: () => _pronounce(context, ref, l10n),
      ),
    );
  }

  Future<void> _pronounce(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final ok = await ref
        .read(PronunciationService.instance)
        .pronounce(card.speechText);
    if (!ok && context.mounted) {
      FlesselSnackBar.show(context, l10n.termCard_soundFailed);
    }
  }
}
