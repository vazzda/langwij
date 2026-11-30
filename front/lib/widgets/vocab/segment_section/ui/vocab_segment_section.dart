import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/shared/app/layout/layout.dart';
import 'package:langwij/shared/keep_in_view/ui/keep_unfolded_in_view.dart';
import '../../deck_card/model/vocab_deck_card_data.dart';
import '../model/vocab_segment_section_data.dart';

/// A vocabulary segment: a header card with the segment name and the studied
/// share of its levels as a percent and, while expanded, the segment's intro
/// in the card and the content of the segment (its levels) under it.
class LangwijVocabSegmentSection extends StatelessWidget {
  const LangwijVocabSegmentSection({
    super.key,
    required this.item,
    required this.isExpanded,
    required this.onHeaderTap,
    required this.onStudyTap,
    required this.onRefreshTap,
    required this.expandedContent,
  });

  final VocabSegmentSectionData item;
  final bool isExpanded;
  final VoidCallback onHeaderTap;

  /// Called with the segment's next deck to study when the study button is
  /// tapped.
  final void Function(VocabDeckCardData deckCard) onStudyTap;

  /// Called when the refresh button is tapped.
  final VoidCallback onRefreshTap;

  /// Shown under the header while the segment is expanded.
  final Widget expandedContent;

  @override
  Widget build(BuildContext context) {
    return LangwijKeepUnfoldedInView(
      isUnfolded: isExpanded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          if (isExpanded) expandedContent,
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;
    final cardPadding = FlesselLayout.cardPadding(FlesselSize.m);

    // The card's own padding is taken off and given here instead, so that
    // the unfolded card can end close under its last row, with only the
    // smallest padding beneath it; the folded card keeps the same padding on
    // all four sides.
    return GestureDetector(
      onTap: onHeaderTap,
      behavior: HitTestBehavior.opaque,
      child: FlesselCard(
        surface: FlesselSurface.s21,
        padding: FlesselSize.none,
        margin: FlesselSize.xs,
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: cardPadding,
            top: cardPadding,
            end: cardPadding,
            bottom: isExpanded
                ? FlesselLayout.cardPadding(FlesselSize.xxs)
                : cardPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.name.toUpperCase(),
                      style: FlesselFonts.displayL.copyWith(color: t.fg),
                    ),
                  ),
                  Text(
                    '${item.studiedPercent.round()}%',
                    style: FlesselFonts.displayL.copyWith(color: t.fg),
                  ),
                ],
              ),
              if (isExpanded) ...[
                ..._buildIntro(t),
                ..._buildActionButtons(l10n),
                ..._buildFinishedCounts(t, l10n),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// The quote icon turned by this many quarter turns, a half turn, serves
  /// as the closing mark; the icon set has no closing one of its own.
  static const int _quarterTurnsOfClosingQuote = 2;

  /// The points of the card's background gradient the two quote icons take
  /// their colours from: where the gradient starts and where it ends.
  static const double _startOfCardGradient = 0.0;
  static const double _endOfCardGradient = 1.0;

  /// How much of a quote icon's colour is seen over the card.
  static const double _quoteIconOpacity = 0.5;

  /// The intro of the segment under a gap: the phrase centred between two
  /// empty boxes, and the two quote icons drawn as decoration under it.
  /// Nothing when the language the learner speaks gives no intro.
  ///
  /// The boxes set the intro's least height and the space beside the
  /// phrase; the icons take no part in the layout. The opening icon hangs
  /// from the intro's top-start corner and the closing one from its
  /// bottom-end corner, each moved outward by its own shift. The opening
  /// icon takes the colour the card's gradient ends with, the closing one
  /// the colour it starts with.
  List<Widget> _buildIntro(FlesselThemeData t) {
    final intro = item.intro;
    if (intro == null) return const [];

    final cardFill = t.surface21.regular.bg;
    const quoteBox = SizedBox(
      width: LangwijLayout.vocabSegmentQuoteBoxWidth,
      height: LangwijLayout.vocabSegmentQuoteBoxHeight,
    );
    return [
      const FlesselGap.m(),
      Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            start: -LangwijLayout.vocabSegmentOpeningQuoteShiftHorizontal,
            top: -LangwijLayout.vocabSegmentOpeningQuoteShiftVertical,
            child: _buildQuoteIcon(cardFill.colorAt(_endOfCardGradient)),
          ),
          PositionedDirectional(
            end: -LangwijLayout.vocabSegmentClosingQuoteShiftHorizontal,
            bottom: -LangwijLayout.vocabSegmentClosingQuoteShiftVertical,
            child: RotatedBox(
              quarterTurns: _quarterTurnsOfClosingQuote,
              child: _buildQuoteIcon(cardFill.colorAt(_startOfCardGradient)),
            ),
          ),
          Row(
            children: [
              quoteBox,
              Expanded(
                child: Text(
                  intro,
                  textAlign: TextAlign.center,
                  style: FlesselFonts.displayLAccentItalic.copyWith(
                    color: t.fg,
                  ),
                ),
              ),
              quoteBox,
            ],
          ),
        ],
      ),
    ];
  }

  /// One quote icon of the intro, in the given colour, half seen through.
  /// Both icons are built here, so that they cannot drift apart in size,
  /// weight or opacity.
  static Widget _buildQuoteIcon(Color color) {
    return Opacity(
      opacity: _quoteIconOpacity,
      child: Icon(
        PhosphorIconsRegular.quotes,
        size: LangwijLayout.vocabSegmentQuoteIconSize,
        color: color,
      ),
    );
  }

  /// The buttons of the unfolded card, at its end side: one to study on,
  /// shown while the segment has a next deck to study, and one to refresh,
  /// shown once a deck is fully studied. Nothing when neither shows.
  ///
  /// The study button reads "Start" while no deck is begun and "Continue"
  /// from then on; under either name it opens the next deck to study. The
  /// refresh button opens the choice of what to train.
  List<Widget> _buildActionButtons(AppLocalizations l10n) {
    final nextDeckToStudy = item.nextDeckToStudy;
    final hasFullyStudiedDeck = item.fullyStudiedDeckCount > 0;
    if (nextDeckToStudy == null && !hasFullyStudiedDeck) return const [];

    return [
      const FlesselGap.m(),
      Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (nextDeckToStudy != null)
            FlesselButton(
              label: item.isAnyDeckStarted
                  ? l10n.vocab_segmentContinue
                  : l10n.vocab_segmentStart,
              variant: FlesselVariant.accent,
              size: FlesselSize.m,
              onPressed: () => onStudyTap(nextDeckToStudy),
            ),
          if (nextDeckToStudy != null && hasFullyStudiedDeck)
            const FlesselGap.s(),
          if (hasFullyStudiedDeck)
            FlesselButton(
              label: l10n.vocab_segmentRefresh,
              variant: FlesselVariant.accent,
              size: FlesselSize.m,
              onPressed: onRefreshTap,
            ),
        ],
      ),
    ];
  }

  /// What the learner has finished of the segment, each count beside the
  /// size it is measured against: the terms studied to the full, the decks
  /// fully studied, and the levels whose every deck is fully studied.
  List<Widget> _buildFinishedCounts(
    FlesselThemeData t,
    AppLocalizations l10n,
  ) {
    final countStyle = FlesselFonts.controlS.copyWith(color: t.fg);

    return [
      const FlesselGap.s(),
      Row(
        children: [
          Expanded(
            child: Text(
              l10n.vocab_segmentTermsDone(
                item.fullyStudiedTermCount,
                item.termCount,
              ),
              style: countStyle,
              textAlign: TextAlign.start,
            ),
          ),
          Expanded(
            child: Text(
              l10n.vocab_segmentDecksDone(
                item.fullyStudiedDeckCount,
                item.deckCount,
              ),
              style: countStyle,
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              l10n.vocab_segmentLevelsDone(
                item.fullyStudiedLevelCount,
                item.levelCount,
              ),
              style: countStyle,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    ];
  }
}
