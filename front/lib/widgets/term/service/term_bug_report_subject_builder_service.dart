import 'package:langwij/entities/group/group.dart';
import 'package:langwij/features/quiz/quiz.dart';
import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/bug_report/bug_report.dart';

/// Builds what a report says about the term of a card, from the card and
/// the pair of languages it is learned in.
///
/// A term of the dictionary is filed under its id and the pair of
/// languages, and its report carries the word, the meaning, the examples in
/// both languages and the id. A card that is no term of the dictionary, as
/// that of a drill of the tools, has no id: it is filed under its word and
/// meaning, and its report carries those two alone.
///
/// The labels are English, since the makers of the app read them where the
/// reports are filed, not in the app.
class TermBugReportSubjectBuilderService {
  TermBugReportSubjectBuilderService._();

  static const String _titlePartSeparator = ' · ';
  static const String _directionArrow = ' → ';
  static const String _wordLabel = 'Word';
  static const String _meaningLabel = 'Meaning';
  static const String _exampleLabel = 'Example';
  static const String _termIdLabel = 'Term id';

  static BugReportSubject buildSubjectOfCard({
    required CardModel card,
    required LanguageSettings languageSettings,
  }) {
    return BugReportSubject(
      bugReportTitle: _buildReportTitle(card, languageSettings),
      headingShownInForm: _buildWordWithMeaning(card),
      bugReportDetails: [
        BugReportDetail(
          reportDetailLabel: _wordLabel,
          reportDetailText: card.targetAnswer,
        ),
        BugReportDetail(
          reportDetailLabel: _meaningLabel,
          reportDetailText: card.nativeText,
        ),
        if (card is VocabCard)
          ..._buildDetailsOfDictionaryTerm(card, languageSettings),
      ],
    );
  }

  /// The title of the report: what is reported, then the language learned
  /// and the language spoken, as "to_happen · de → en".
  static String _buildReportTitle(
    CardModel card,
    LanguageSettings languageSettings,
  ) {
    final reportedTerm =
        card is VocabCard ? card.termId : _buildWordWithMeaning(card);
    final languageDirection = '${languageSettings.targetLang}'
        '$_directionArrow'
        '${languageSettings.nativeLang}';
    return '$reportedTerm$_titlePartSeparator$languageDirection';
  }

  /// The word with its meaning, as "geschehen → to happen".
  static String _buildWordWithMeaning(CardModel card) =>
      '${card.targetAnswer}$_directionArrow${card.nativeText}';

  /// The lines only a term of the dictionary has: its examples in the
  /// language learned and in the language spoken, each where the term holds
  /// one, and its id.
  static List<BugReportDetail> _buildDetailsOfDictionaryTerm(
    VocabCard card,
    LanguageSettings languageSettings,
  ) {
    final exampleByLanguageCode = {
      languageSettings.targetLang: card.targetNote,
      languageSettings.nativeLang: card.nativeNote,
    };
    return [
      for (final MapEntry(key: languageCode, value: example)
          in exampleByLanguageCode.entries)
        if (example != null && example.isNotEmpty)
          BugReportDetail(
            reportDetailLabel: '$_exampleLabel ($languageCode)',
            reportDetailText: example,
          ),
      BugReportDetail(
        reportDetailLabel: _termIdLabel,
        reportDetailText: card.termId,
        isTextShownVerbatim: true,
      ),
    ];
  }
}
