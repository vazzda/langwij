import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/l10n/app_localizations.dart';
import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/features/quiz/model/vocab_card.dart';
import 'package:langwij/shared/text_case/model/text_case.dart';

/// What the dictionary knows about the word of a card, as one line: its
/// frequency rank, its type and what is particular to the word within that
/// type, with commas between them: "#198, noun, masculine". The line begins
/// with a capital and is cut with an ellipsis where it is too long for its
/// room. The two verbs of an aspect pair and the forms of the word have
/// their own places on the card, not here.
class TermInfoSection extends StatelessWidget {
  const TermInfoSection({super.key, required this.card});

  static const String _partSeparator = ', ';

  final VocabCard card;

  @override
  Widget build(BuildContext context) {
    final t = FlesselThemes.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Text(
      LangwijTextCase.capitalizeFirstLetter(
        _partsOfInfo(l10n).join(_partSeparator),
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: FlesselFonts.contentCaption.copyWith(color: t.fg),
    );
  }

  /// Every part of the line, in order: the frequency rank with its number
  /// sign, the type of the word, then what is particular to the word within
  /// its type.
  List<String> _partsOfInfo(AppLocalizations l10n) {
    final frequencyRank = card.coca;
    final pos = card.pos;

    return [
      if (frequencyRank != null) l10n.numberWithSign(frequencyRank),
      if (pos != null) _nameOfPartOfSpeech(pos, l10n),
      ..._detailsOfType(l10n),
    ];
  }

  /// What is particular to the word within its type: the gender and the
  /// article of a noun, the aspect of a verb that stands alone. An aspect
  /// pair has none.
  List<String> _detailsOfType(AppLocalizations l10n) => switch (card) {
        SimpleVocabCard simple => _detailsOfSimpleCard(simple, l10n),
        PairVocabCard() => const [],
      };

  List<String> _detailsOfSimpleCard(
    SimpleVocabCard simple,
    AppLocalizations l10n,
  ) {
    final gender = simple.gender;
    final article = simple.article;
    final aspect = simple.aspect;

    return [
      if (gender != null) _nameOfGender(gender, l10n),
      if (article != null) article,
      if (aspect != null) _nameOfAspect(aspect, l10n),
    ];
  }

  String _nameOfPartOfSpeech(PartOfSpeech pos, AppLocalizations l10n) =>
      switch (pos) {
        PartOfSpeech.phrase => l10n.termCard_typePhrase,
        PartOfSpeech.interrogative => l10n.termCard_typeInterrogative,
        PartOfSpeech.pronoun => l10n.termCard_typePronoun,
        PartOfSpeech.preposition => l10n.termCard_typePreposition,
        PartOfSpeech.conjunction => l10n.termCard_typeConjunction,
        PartOfSpeech.numeral => l10n.termCard_typeNumeral,
        PartOfSpeech.verb => l10n.termCard_typeVerb,
        PartOfSpeech.adverb => l10n.termCard_typeAdverb,
        PartOfSpeech.adjective => l10n.termCard_typeAdjective,
        PartOfSpeech.noun => l10n.termCard_typeNoun,
      };

  String _nameOfGender(GrammaticalGender gender, AppLocalizations l10n) =>
      switch (gender) {
        GrammaticalGender.masculine => l10n.termCard_genderMasculine,
        GrammaticalGender.feminine => l10n.termCard_genderFeminine,
        GrammaticalGender.neuter => l10n.termCard_genderNeuter,
      };

  String _nameOfAspect(VerbAspect aspect, AppLocalizations l10n) =>
      switch (aspect) {
        VerbAspect.imperfective => l10n.termCard_aspectImperfective,
        VerbAspect.perfective => l10n.termCard_aspectPerfective,
      };
}
