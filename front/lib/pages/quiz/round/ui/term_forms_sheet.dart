import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/features/quiz/model/vocab_card.dart';
import 'package:langwij/features/quiz/model/word_form_line.dart';
import 'package:langwij/shared/text_case/model/text_case.dart';

/// Opens the sheet with every form of the word of [card], group by group in
/// tables, each form beside the name of what it is. The sheet is titled with
/// the word.
void showTermFormsSheet(BuildContext context, VocabCard card) {
  showFlesselBottomSheet<void>(
    context: context,
    title: LangwijTextCase.capitalizeFirstLetter(card.targetText),
    builder: (_) => _TermFormsTables(card: card),
  );
}

/// The forms of one word of a card, with the word itself as their title
/// where a card holds several words.
class _WordWithForms {
  const _WordWithForms({required this.title, required this.formLine});

  /// The word the forms belong to; null where the sheet's own title names
  /// it already.
  final String? title;
  final WordFormLine formLine;
}

/// The tables of the forms of a card's word, each table in a card of its
/// own. A pair of verbs has the tables of each verb under that verb.
class _TermFormsTables extends StatelessWidget {
  const _TermFormsTables({required this.card});

  final VocabCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final wordsWithForms = _findWordsWithForms();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (wordIndex, word) in wordsWithForms.indexed) ...[
          if (wordIndex > 0) const FlesselGap.l(),
          ..._buildTablesOfWord(context, word, l10n),
        ],
      ],
    );
  }

  /// The words of the card that have forms to show in tables.
  List<_WordWithForms> _findWordsWithForms() {
    final List<({String? title, WordFormLine? formLine})> candidates =
        switch (card) {
      SimpleVocabCard(:final formLine) => [(title: null, formLine: formLine)],
      PairVocabCard(
        :final imperfectiveText,
        :final perfectiveText,
        :final imperfectiveFormLine,
        :final perfectiveFormLine,
      ) =>
        [
          (title: imperfectiveText, formLine: imperfectiveFormLine),
          (title: perfectiveText, formLine: perfectiveFormLine),
        ],
    };

    return [
      for (final candidate in candidates)
        if (candidate.formLine case final formLine?
            when formLine.groups.isNotEmpty)
          _WordWithForms(title: candidate.title, formLine: formLine),
    ];
  }

  List<Widget> _buildTablesOfWord(
    BuildContext context,
    _WordWithForms word,
    AppLocalizations l10n,
  ) {
    final t = FlesselThemes.of(context);
    final title = word.title;

    return [
      if (title != null) ...[
        Text(title, style: FlesselFonts.contentTitle.copyWith(color: t.fg)),
        const FlesselGap.s(),
      ],
      for (final (groupIndex, group) in word.formLine.groups.indexed) ...[
        if (groupIndex > 0) const FlesselGap.s(),
        // Each table stands in a card of its own; the gaps between the
        // cards are set here, so a card has no margin.
        FlesselCard(
          margin: FlesselSize.none,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _buildTableOfGroup(context, group, l10n),
          ),
        ),
      ],
    ];
  }

  /// A group of one form is one labelled line; a row of forms is the name
  /// of the group and, under it, a line for each slot; gender forms are a
  /// line for each gender.
  List<Widget> _buildTableOfGroup(
    BuildContext context,
    ShownFormGroup group,
    AppLocalizations l10n,
  ) {
    final t = FlesselThemes.of(context);

    return switch (group) {
      ShownSingleForm(:final groupName, :final text) => [
          _buildLabelledForms(context, [
            (label: _labelOfGroup(groupName, l10n), form: text),
          ]),
        ],
      ShownFormRow(:final groupName, :final textsBySlot) => [
          Text(
            _labelOfGroup(groupName, l10n),
            style: FlesselFonts.contentSAccent.copyWith(color: t.fgSecondary),
          ),
          const FlesselGap.xxs(),
          _buildLabelledForms(context, [
            for (final slotEntry in textsBySlot.entries)
              (label: _labelOfSlot(slotEntry.key, l10n), form: slotEntry.value),
          ]),
        ],
      ShownGenderForms(:final textsByGender) => [
          _buildLabelledForms(context, [
            for (final genderEntry in textsByGender.entries)
              (
                label: _labelOfGender(genderEntry.key, l10n),
                form: genderEntry.value,
              ),
          ]),
        ],
    };
  }

  /// Lines of a label and a form, the labels in a column as wide as the
  /// longest of them, the forms in bold beside them.
  Widget _buildLabelledForms(
    BuildContext context,
    List<({String label, String form})> labelledForms,
  ) {
    final t = FlesselThemes.of(context);
    final labelStyle = FlesselFonts.contentBody.copyWith(color: t.fgSecondary);
    final formStyle = FlesselFonts.contentBodyAccent.copyWith(color: t.fg);

    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
      },
      children: [
        for (final labelledForm in labelledForms)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: FlesselLayout.gapL,
                ),
                child: Text(labelledForm.label, style: labelStyle),
              ),
              Text(labelledForm.form, style: formStyle),
            ],
          ),
      ],
    );
  }

  /// The name of a group in the language of the interface. The cases of a
  /// noun are those of its singular, and are named so.
  String _labelOfGroup(FormGroupName groupName, AppLocalizations l10n) {
    return switch (groupName) {
      FormGroupName.plural => l10n.forms_groupPlural,
      FormGroupName.past => l10n.forms_groupPast,
      FormGroupName.participle => l10n.forms_groupParticiple,
      FormGroupName.object => l10n.forms_groupObject,
      FormGroupName.cases => card.pos == PartOfSpeech.noun
          ? l10n.forms_groupCasesSingular
          : l10n.forms_groupCases,
      FormGroupName.present => l10n.forms_groupPresent,
      FormGroupName.short => l10n.forms_groupShort,
      FormGroupName.variant => l10n.forms_groupVariant,
      FormGroupName.genitive => l10n.forms_caseGenitive,
      FormGroupName.stressed => l10n.forms_groupStressed,
    };
  }

  /// The name of a gender, with a capital as the other labels have; the
  /// language files hold it small, for use after a comma.
  String _labelOfGender(GrammaticalGender gender, AppLocalizations l10n) {
    return LangwijTextCase.capitalizeFirstLetter(
      switch (gender) {
        GrammaticalGender.masculine => l10n.termCard_genderMasculine,
        GrammaticalGender.feminine => l10n.termCard_genderFeminine,
        GrammaticalGender.neuter => l10n.termCard_genderNeuter,
      },
    );
  }

  String _labelOfSlot(FormSlotName slotName, AppLocalizations l10n) {
    return switch (slotName) {
      FormSlotName.nom => l10n.forms_caseNominative,
      FormSlotName.gen => l10n.forms_caseGenitive,
      FormSlotName.dat => l10n.forms_caseDative,
      FormSlotName.acc => l10n.forms_caseAccusative,
      FormSlotName.voc => l10n.forms_caseVocative,
      FormSlotName.ins => l10n.forms_caseInstrumental,
      FormSlotName.loc => l10n.forms_caseLocative,
      FormSlotName.prep => l10n.forms_casePrepositional,
      FormSlotName.sg1 => l10n.forms_personI,
      FormSlotName.sg2 => l10n.forms_personYou,
      FormSlotName.sg3 => l10n.forms_personHe,
      FormSlotName.pl1 => l10n.forms_personWe,
      FormSlotName.pl2 => l10n.forms_personYouPlural,
      FormSlotName.pl3 => l10n.forms_personThey,
    };
  }
}
