// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Langwij';

  @override
  String get round_skipCorrectCards => 'Richtige überspringen';

  @override
  String get round_askPerfectiveToo => 'Auch Perfektiv abfragen';

  @override
  String numberWithSign(int number) {
    return 'Nr. $number';
  }

  @override
  String get parentAgreement => 'Genus-Kongruenz';

  @override
  String get groupWords => 'Grundverben';

  @override
  String wordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter',
      one: '$count Wort',
    );
    return '$_temp0';
  }

  @override
  String vocab_termsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Begriffe',
      one: '$count Begriff',
    );
    return '$_temp0';
  }

  @override
  String get groupEndingsImEAti => '-ATI (IM|E)';

  @override
  String get groupEndingsImEEti => '-ETI (IM|E)';

  @override
  String get groupEndingsImEIti => '-ITI (IM|E)';

  @override
  String get groupEndingsAmAju => '-ATI (AM|AJU)';

  @override
  String get groupEndingsEmUGati => '-GATI (EM|U)';

  @override
  String get groupEndingsEmUHati => '-HATI (EM|U)';

  @override
  String get groupEndingsEmUKati => '-KATI (EM|U)';

  @override
  String get groupEndingsEmUAvati => '-AVATI (EM|U)';

  @override
  String get groupEndingsEmUIvati => '-IVATI (EM|U)';

  @override
  String get groupEndingsEmUOvati => '-OVATI (EM|U)';

  @override
  String get groupEndingsEmUCi => '-ĆI (EM|U)';

  @override
  String get groupEndingsEmEju => '-ETI (EM|EJU)';

  @override
  String get groupIrregular => 'Unregelmäßig';

  @override
  String get groupAdjectivesConsonantAO => 'CRVEN (CRVENA|CRVENO)';

  @override
  String get groupAdjectivesFleetingA => 'DOBAR (DOBRA|DOBRO)';

  @override
  String get groupAdjectivesOLaLo => 'BEO (BELA|BELO)';

  @override
  String get groupAdjectivesConsonantAE => 'LOŠ (LOŠA|LOŠE)';

  @override
  String get groupAdjectivesIAO => 'VELIKI (VELIKA|VELIKO)';

  @override
  String get groupAdjectivesIAE => 'BOLJI (BOLJA|BOLJE)';

  @override
  String get groupAdjectivesUnchanging => 'BRAON (BRAON|BRAON)';

  @override
  String get chooseQuestionsCount => 'Wie viele Begriffe?';

  @override
  String get questions5 => '5';

  @override
  String get questions10 => '10';

  @override
  String get questions20 => '20';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get next => 'Weiter';

  @override
  String get submit => 'Antworten';

  @override
  String get yourAnswer => 'Deine Antwort';

  @override
  String get correct => 'Richtig';

  @override
  String get wrong => 'Falsch';

  @override
  String get resultTitle => 'Rundenergebnis';

  @override
  String correctCount(int count) {
    return 'Richtig: $count';
  }

  @override
  String wrongCount(int count) {
    return 'Falsch: $count';
  }

  @override
  String get reviewWrongTitle => 'Verpasste Karten';

  @override
  String get again => 'Nochmal';

  @override
  String get back => 'Zurück';

  @override
  String get pageInfoTooltip => 'Über diese Seite';

  @override
  String get termCard_showMoreForms => 'mehr';

  @override
  String get termCard_viewFormsTable => 'Tabelle';

  @override
  String get forms_groupPlural => 'Plural';

  @override
  String get forms_groupPast => 'Präteritum';

  @override
  String get forms_groupParticiple => 'Partizip II';

  @override
  String get forms_groupObject => 'Objektform';

  @override
  String get forms_groupCases => 'Fälle';

  @override
  String get forms_groupCasesSingular => 'Fälle, Singular';

  @override
  String get forms_groupPresent => 'Präsens';

  @override
  String get forms_groupShort => 'Kurzformen';

  @override
  String get forms_groupVariant => 'Andere Form';

  @override
  String get forms_groupStressed => 'Nach einer Präposition';

  @override
  String get forms_caseNominative => 'Nominativ';

  @override
  String get forms_caseGenitive => 'Genitiv';

  @override
  String get forms_caseDative => 'Dativ';

  @override
  String get forms_caseAccusative => 'Akkusativ';

  @override
  String get forms_caseVocative => 'Vokativ';

  @override
  String get forms_caseInstrumental => 'Instrumental';

  @override
  String get forms_caseLocative => 'Lokativ';

  @override
  String get forms_casePrepositional => 'Präpositiv';

  @override
  String get forms_personI => 'ich';

  @override
  String get forms_personYou => 'du';

  @override
  String get forms_personHe => 'er / sie';

  @override
  String get forms_personWe => 'wir';

  @override
  String get forms_personYouPlural => 'ihr';

  @override
  String get forms_personThey => 'sie';

  @override
  String get pageNotFound => 'Seite nicht gefunden';

  @override
  String get loadError =>
      'Gruppen konnten nicht geladen werden. Versuch es noch einmal.';

  @override
  String get correctAnswerLabel => 'Richtige Antwort:';

  @override
  String get youWrote => 'Du hast geschrieben:';

  @override
  String get youPicked => 'Du hast gewählt:';

  @override
  String get emptyAnswer => '(leer)';

  @override
  String get pronounYouInformal => 'du (informell, Singular)';

  @override
  String get pronounYouFormal => 'ihr/Sie (formell, Plural)';

  @override
  String questionsLeft(int count) {
    return 'Übrig: $count';
  }

  @override
  String get exitRound => 'Runde verlassen';

  @override
  String get exitRoundConfirm =>
      'Runde verlassen? Dein Fortschritt geht verloren.';

  @override
  String get exit => 'Verlassen';

  @override
  String get dailyActivityTitle => 'Heute';

  @override
  String get dailyActivityEmpty => 'Heute keine Aktivität';

  @override
  String get mode_guessingHeader => 'Karten';

  @override
  String get mode_writingHeader => 'Tippen';

  @override
  String mode_langCards(String language) {
    return 'Karten: $language';
  }

  @override
  String get mode_training => 'Training';

  @override
  String get mode_test => 'Test';

  @override
  String get relativeDateToday => 'heute';

  @override
  String get relativeDateYesterday => 'gestern';

  @override
  String relativeDateDays(int count) {
    return 'vor $count T.';
  }

  @override
  String relativeDateMonths(int count) {
    return 'vor $count Mon.';
  }

  @override
  String relativeDateYears(int count) {
    return 'vor $count J.';
  }

  @override
  String questionsAll(int count) {
    return 'ALLE ($count)';
  }

  @override
  String questionsLeftToStudy(int count) {
    return 'REST ($count)';
  }

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get navLanguage => 'Sprache';

  @override
  String get navProgress => 'Fortschritt';

  @override
  String get navVocabulary => 'Wortschatz';

  @override
  String get navSpecialized => 'Spezialisiert';

  @override
  String get navTools => 'Werkzeuge';

  @override
  String get navSettings => 'Einstellungen';

  @override
  String get navLabelVocabulary => 'Top1000';

  @override
  String get navLabelSpecialized => 'Spezial';

  @override
  String get navLabelTools => 'Werkzeuge';

  @override
  String get navLabelLanguage => 'Sprache';

  @override
  String get lang_english => 'Englisch';

  @override
  String get lang_serbian => 'Serbisch';

  @override
  String get lang_russian => 'Russisch';

  @override
  String get lang_italian => 'Italienisch';

  @override
  String get lang_french => 'Französisch';

  @override
  String get lang_spanish => 'Spanisch';

  @override
  String get lang_portuguese => 'Portugiesisch';

  @override
  String get lang_german => 'Deutsch';

  @override
  String get language_iSpeak => 'Ich spreche';

  @override
  String get language_iLearn => 'Ich lerne';

  @override
  String language_iSpeakLanguage(String language) {
    return 'Ich spreche $language';
  }

  @override
  String language_iLearnLanguage(String language) {
    return 'Ich lerne $language';
  }

  @override
  String get language_progression => 'Verlauf';

  @override
  String get language_incompleteDictionaries => 'Unvollständige Wörterbücher';

  @override
  String language_termsCount(int done, int total) {
    return '$done/$total Begriffe';
  }

  @override
  String get tools_conjugations => 'Konjugationen';

  @override
  String get tools_agreement => 'Genus-Kongruenz';

  @override
  String get tools_emptyState => 'Für diese Sprache gibt es keine Werkzeuge';

  @override
  String tools_requiredSegment(String segmentName) {
    return 'Erforderlich: $segmentName';
  }

  @override
  String tools_requiredSegmentNote(String segmentName) {
    return 'Hier begegnen dir Wörter aus den Stapeln bis $segmentName. Wir empfehlen, sie zu lernen, bevor du anfängst.';
  }

  @override
  String get settingsHide => 'Ausblenden';

  @override
  String get settingsDeveloper => 'Entwickler';

  @override
  String get dev_enterPassword => 'Hallo';

  @override
  String get dev_unlock => 'Entsperren';

  @override
  String get dev_wrongPassword => 'Nö!';

  @override
  String get quiz_aspectImperfective => 'Imperfektiv:';

  @override
  String get quiz_aspectPerfective => 'Perfektiv:';

  @override
  String get quiz_aspectPairPrompt => 'Gib beide Aspektformen ein';

  @override
  String get vocab_train => 'Trainieren';

  @override
  String get vocab_studied => 'Gelernt';

  @override
  String get vocab_trained => 'Trainiert';

  @override
  String get vocab_inProgress => 'In Arbeit';

  @override
  String get vocab_available => 'Verfügbar';

  @override
  String get vocab_myDecks => 'Meine Stapel';

  @override
  String get vocab_lastTrained => 'zuletzt trainiert:';

  @override
  String get vocab_termsLabel => 'Begriffe:';

  @override
  String get vocab_segmentStart => 'Starten';

  @override
  String get vocab_segmentContinue => 'Fortsetzen';

  @override
  String get vocab_segmentRefresh => 'Auffrischen';

  @override
  String get vocab_refreshOr => 'oder';

  @override
  String get vocab_mixName => 'Mix';

  @override
  String get vocab_mixDecksTitle => 'Stapel';

  @override
  String vocab_decksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stapel',
      one: '$count Stapel',
    );
    return '$_temp0';
  }

  @override
  String vocab_segmentTermsDone(int done, int total) {
    return 'Begriffe $done/$total';
  }

  @override
  String vocab_segmentDecksDone(int done, int total) {
    return 'Stapel $done/$total';
  }

  @override
  String get vocab_studiedLabel => 'Gelernt:';

  @override
  String get vocab_masteryLabel => 'Beherrschung:';

  @override
  String vocab_nextStarIn(int percent) {
    return 'nächster Stern in $percent%';
  }

  @override
  String get vocab_termList => 'Liste';

  @override
  String percentValue(int percent) {
    return '$percent%';
  }

  @override
  String get result_techWork =>
      'Technische Runde — zählt nicht zum Fortschritt';

  @override
  String get result_testNotPassed =>
      'Test nicht bestanden. Der Fortschritt bleibt unverändert.';

  @override
  String get language_progressionEmpty =>
      'Noch kein Fortschritt. Zeit, Sprachen zu lernen!';

  @override
  String get language_resetConfirmTitle => 'Fortschritt zurücksetzen';

  @override
  String language_resetConfirmBody(String language) {
    return 'Gesamten Fortschritt für $language zurücksetzen? Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get language_resetButton => 'Zurücksetzen';

  @override
  String get result_correctTitle => 'Richtige Antworten';

  @override
  String get result_cardsLimitNote =>
      'Mit Karten kommt dieser Stapel nicht weiter. Um voranzukommen, nutze ab jetzt das Tippen.';

  @override
  String result_deckProgressGain(int percent) {
    return '+$percent%';
  }

  @override
  String get bugReport_title => 'Problem melden';

  @override
  String get bugReport_messagePlaceholder => 'Beschreibe das Problem...';

  @override
  String get bugReport_submit => 'Senden';

  @override
  String get bugReport_sent => 'Meldung gesendet';

  @override
  String get bugReport_sendFailed =>
      'Die Meldung wurde nicht gesendet. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get settings_validateConfigs => 'Alle Konfigurationen prüfen';

  @override
  String get settings_validateSuccess => 'Alle Konfigurationen gültig';

  @override
  String settings_validateError(String message) {
    return 'Prüfung fehlgeschlagen: $message';
  }

  @override
  String get settings_seeds => 'Testdaten';

  @override
  String get settings_seedFull => 'Voll';

  @override
  String get settings_deleteContent => 'Inhalte löschen';

  @override
  String settings_seedError(String message) {
    return 'Testdaten fehlgeschlagen: $message';
  }

  @override
  String get settings_contentDeleted => 'Inhalte gelöscht';

  @override
  String get language_aiWarningTitle => 'KI-Warnung';

  @override
  String get language_aiDictionaryWarning =>
      'KI-generiertes Wörterbuch. Kann Fehler enthalten. Die Prüfung durch Menschen läuft — Nutzung auf eigene Gefahr.';

  @override
  String get language_aiGeneratedTitle => 'KI-generiert';

  @override
  String get language_aiGeneratedNote =>
      'Die Stapel dieser Sprachen wurden von KI erstellt und nur teilweise von Fachleuten geprüft. Du kannst sie verwenden: Sie sind größtenteils gut, aber Fehler sind weiterhin möglich.';

  @override
  String get language_inDevelopmentTitle => 'In Entwicklung';

  @override
  String get savedTerms_title => 'Gespeicherte Begriffe';

  @override
  String get savedTerms_save => 'Begriff speichern';

  @override
  String get savedTerms_remove => 'Aus Gespeicherten entfernen';

  @override
  String get savedTerms_emptyInfo =>
      'Ein persönlicher Stapel. Beim Lernen gespeicherte Begriffe sammeln sich hier und können unabhängig von Stapeln und Stufen geübt werden.';

  @override
  String get termCard_example => 'Beispiel:';

  @override
  String get termCard_variants => 'Varianten:';

  @override
  String get termCard_typePhrase => 'Phrase';

  @override
  String get termCard_typeInterrogative => 'Fragewort';

  @override
  String get termCard_typePronoun => 'Pronomen';

  @override
  String get termCard_typePreposition => 'Präposition';

  @override
  String get termCard_typeConjunction => 'Konjunktion';

  @override
  String get termCard_typeNumeral => 'Zahlwort';

  @override
  String get termCard_typeVerb => 'Verb';

  @override
  String get termCard_typeAdverb => 'Adverb';

  @override
  String get termCard_typeAdjective => 'Adjektiv';

  @override
  String get termCard_typeNoun => 'Substantiv';

  @override
  String get termCard_genderMasculine => 'männlich';

  @override
  String get termCard_genderFeminine => 'weiblich';

  @override
  String get termCard_genderNeuter => 'sächlich';

  @override
  String get termCard_aspectImperfective => 'imperfektiv';

  @override
  String get termCard_aspectPerfective => 'perfektiv';

  @override
  String get termCard_soundSemantics => 'Aussprechen';

  @override
  String get termCard_soundFailed => 'Aussprache nicht verfügbar';
}
