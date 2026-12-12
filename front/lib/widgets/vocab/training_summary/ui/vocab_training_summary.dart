import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import '../../deck_card/model/vocab_deck_card_data.dart';
import '../../deck_card/model/vocab_deck_study_phase.dart';
import '../../elements/ui/vocab_counted_name_list.dart';
import '../../elements/ui/vocab_deck_title_with_mastery_stars.dart';
import '../../elements/ui/vocab_mastery_star.dart';

/// The deck that is about to be trained, shown in the mode sheet above the
/// modes, in a card of its own: its title, its term count with its words,
/// its studied share and, once it is fully studied, its mastery: the
/// practice box beside the title, the count of finished practices, what is
/// left to the next one and the practice share. Under the studied share
/// stand the button that opens the list of the deck's terms, where that
/// list is offered, and, while the deck is not fully studied and a test is
/// offered, the test button.
class LangwijVocabTrainingSummary extends StatelessWidget {
  /// The summary of one deck: its words are listed.
  LangwijVocabTrainingSummary.ofDeck({
    super.key,
    required this.l10n,
    required VocabDeckCardData deck,
    this.onTestTap,
    this.onListTap,
  })  : title = deck.numberedName,
        listedNames = deck.words,
        termCount = deck.cardCount,
        studiedPercent = (deck.coverage ?? 0).toDouble(),
        isFullyStudied = deck.studyPhase == VocabDeckStudyPhase.training,
        practicePercent = deck.practice,
        mastery = deck.mastery;

  static const double _fullPercent = 100.0;
  static const FlesselSize _paddingOfContent = FlesselSize.m;
  static const FlesselSize _bottomPaddingWithoutMastery = FlesselSize.xs;

  final AppLocalizations l10n;

  /// The name of the deck.
  final String title;

  final List<String> listedNames;
  final int termCount;

  /// The studied share, 0 to 100.
  final double studiedPercent;

  /// True once the deck is fully studied; the practice box and the mastery
  /// section show from then on.
  final bool isFullyStudied;

  /// The practice share, 0 to 100.
  final double practicePercent;

  /// How many times the practice was finished.
  final int mastery;

  /// Starts a test of the deck; null when no test is offered.
  final VoidCallback? onTestTap;

  /// Opens the list of the deck's terms; null when no list is offered.
  final VoidCallback? onListTap;

  /// What is left of the practice until it is finished once more, 0 to 100.
  int get _percentLeftToNextStar =>
      (_fullPercent - practicePercent).clamp(0.0, _fullPercent).round();

  /// The test button shows while a test is offered and the deck is not
  /// fully studied, so it never stands beside the mastery section.
  bool get _showsTestButton => onTestTap != null && !isFullyStudied;

  /// The list button shows on every deck whose list is offered, fully
  /// studied or not.
  bool get _showsListButton => onListTap != null;

  /// The content stands off the card's border by the card's regular
  /// padding. Without the mastery section the bottom padding is smaller.
  EdgeInsets get _contentPadding {
    final regularPadding = FlesselLayout.cardPadding(_paddingOfContent);
    final bottomPadding = isFullyStudied
        ? regularPadding
        : FlesselLayout.cardPadding(_bottomPaddingWithoutMastery);

    return EdgeInsets.fromLTRB(
      regularPadding,
      regularPadding,
      regularPadding,
      bottomPadding,
    );
  }

  @override
  Widget build(BuildContext context) {
    // The sheet sets the space under the summary, so the card has no
    // margin of its own. The summary pads its content itself, so the card
    // has no padding of its own either.
    return FlesselCard(
      margin: FlesselSize.none,
      padding: FlesselSize.none,
      child: Padding(
        padding: _contentPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // The practice box stands beside the title once the deck is
            // fully studied.
            LangwijVocabDeckTitleWithMasteryStars(
              title: title,
              finishedPracticeCount: isFullyStudied ? mastery : null,
            ),
            const FlesselGap.m(),
            LangwijVocabCountedNameList(
              l10n: l10n,
              termCount: termCount,
              names: listedNames,
              length: VocabCountedNameListLength.full,
            ),
            const FlesselGap.l(),
            _buildStudiedSection(context),
            if (isFullyStudied) ...[
              const FlesselGap.l(),
              _buildMasterySection(context),
            ],
          ],
        ),
      ),
    );
  }

  /// The studied label with the studied share as a percent, as one text:
  /// "Studied: 45%". Directly under it, the bar of the studied share and
  /// the buttons that show.
  Widget _buildStudiedSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${l10n.vocab_studiedLabel} ${studiedPercent.round()}%',
          style: _labelStyleIn(context),
        ),
        _buildProgressBar(
          progressPercent: studiedPercent,
          barVariant: FlesselProgressBarVariant.accent,
        ),
        if (_showsListButton || _showsTestButton) ...[
          const FlesselGap.s(),
          _buildButtonsUnderStudiedBar(),
        ],
      ],
    );
  }

  /// The buttons under the studied bar, each as wide as its label, at the
  /// end of their line: the list button first, then the test button. One
  /// of them stands there alone where the other does not show.
  Widget _buildButtonsUnderStudiedBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (_showsListButton)
          FlesselButton(
            label: l10n.vocab_termList,
            size: FlesselSize.s,
            onPressed: onListTap,
          ),
        if (_showsListButton && _showsTestButton) const FlesselGap.s(),
        if (_showsTestButton)
          FlesselButton(
            label: l10n.mode_test,
            size: FlesselSize.s,
            onPressed: onTestTap,
          ),
      ],
    );
  }

  /// One line with the mastery label, the count of finished practices and
  /// a star at its start, and what is left to the next star at its end:
  /// "Mastery: 7 ★ ... next star in 28%". Directly under it the bar of the
  /// practice share.
  Widget _buildMasterySection(BuildContext context) {
    final labelStyle = _labelStyleIn(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Text('${l10n.vocab_masteryLabel} $mastery', style: labelStyle),
            const FlesselGap.xxs(),
            const LangwijVocabMasteryStar(kind: VocabMasteryStarKind.inText),
            const FlesselGap.s(),
            Expanded(
              child: Text(
                l10n.vocab_nextStarIn(_percentLeftToNextStar),
                textAlign: TextAlign.end,
                style: labelStyle,
              ),
            ),
          ],
        ),
        _buildProgressBar(
          progressPercent: practicePercent,
          barVariant: FlesselProgressBarVariant.regular,
        ),
      ],
    );
  }

  /// The font of a section's label: that of the counted list's count.
  TextStyle _labelStyleIn(BuildContext context) {
    return FlesselFonts.contentSAccent
        .copyWith(color: FlesselThemes.of(context).fg);
  }

  Widget _buildProgressBar({
    required double progressPercent,
    required FlesselProgressBarVariant barVariant,
  }) {
    return FlesselProgressBar(
      value: (progressPercent / _fullPercent).clamp(0.0, 1.0),
      mode: FlesselProgressBarMode.detailed,
      variant: barVariant,
    );
  }
}
