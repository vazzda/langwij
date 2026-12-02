import 'package:langwij/entities/dictionary/dictionary.dart';
import 'package:langwij/entities/group/group.dart';

import 'word_form_line.dart';

sealed class VocabCard implements CardModel {
  const VocabCard({
    required this.termId,
    required this.nativeText,
    required this.pos,
    this.nativeNote,
    this.targetNote,
    this.coca,
  });

  final String termId;

  /// The type of the word; absent when the dictionary holds no term for the
  /// card.
  final PartOfSpeech? pos;
  final int? coca;

  @override
  final String nativeText;

  final String? nativeNote;
  final String? targetNote;

  String get wordId => termId;

  String get speechText => targetText;

  /// The lines of forms the term card shows under the word, top to bottom:
  /// one for a single word, one for each verb of a pair. A word with
  /// nothing to show has none.
  List<WordFormLine> get shownFormLines;
}

class SimpleVocabCard extends VocabCard {
  const SimpleVocabCard({
    required super.termId,
    required super.nativeText,
    required super.pos,
    required this.targetText,
    super.nativeNote,
    super.targetNote,
    super.coca,
    this.gender,
    this.article,
    this.aspect,
    this.formLine,
  });

  @override
  final String targetText;
  final GrammaticalGender? gender;
  final String? article;
  final VerbAspect? aspect;

  /// The forms of the word: its gender forms when it is stored with them,
  /// the forms of its set otherwise; null for a word that holds none.
  final WordFormLine? formLine;

  @override
  String get targetAnswer => targetText;

  /// Every form of the word that is taken as a right typed answer.
  Set<String> get acceptedForms => formLine?.acceptedForms ?? const {};

  @override
  List<WordFormLine> get shownFormLines => [
        if (formLine case final line? when line.isShown) line,
      ];
}

class PairVocabCard extends VocabCard {
  const PairVocabCard({
    required super.termId,
    required super.nativeText,
    required super.pos,
    required this.imperfectiveText,
    required this.perfectiveText,
    super.nativeNote,
    super.targetNote,
    super.coca,
    this.imperfectiveFormLine,
    this.perfectiveFormLine,
  });

  final String imperfectiveText;
  final String perfectiveText;

  /// The forms of the imperfective verb; null when it holds none.
  final WordFormLine? imperfectiveFormLine;

  /// The forms of the perfective verb; null when it holds none.
  final WordFormLine? perfectiveFormLine;

  /// Every form of the imperfective verb taken as a right typed answer.
  Set<String> get imperfectiveAcceptedForms =>
      imperfectiveFormLine?.acceptedForms ?? const {};

  /// Every form of the perfective verb taken as a right typed answer.
  Set<String> get perfectiveAcceptedForms =>
      perfectiveFormLine?.acceptedForms ?? const {};

  @override
  List<WordFormLine> get shownFormLines => [
        if (imperfectiveFormLine case final line? when line.isShown) line,
        if (perfectiveFormLine case final line? when line.isShown) line,
      ];

  @override
  String get targetText => '$imperfectiveText / $perfectiveText';

  @override
  String get targetAnswer => '$imperfectiveText / $perfectiveText';

  @override
  String get speechText => '$imperfectiveText, $perfectiveText';
}
