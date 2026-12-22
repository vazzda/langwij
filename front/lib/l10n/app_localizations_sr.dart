// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get appTitle => 'Langwij';

  @override
  String get round_skipCorrectCards => 'Preskači tačne';

  @override
  String get round_askPerfectiveToo => 'Pitaj i svršeni vid';

  @override
  String numberWithSign(int number) {
    return 'br. $number';
  }

  @override
  String get parentAgreement => 'Slaganje u rodu';

  @override
  String get groupWords => 'Osnovni glagoli';

  @override
  String wordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reči',
      few: '$count reči',
      one: '$count reč',
    );
    return '$_temp0';
  }

  @override
  String vocab_termsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count termina',
      few: '$count termina',
      one: '$count termin',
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
  String get groupIrregular => 'Nepravilni';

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
  String get chooseQuestionsCount => 'Koliko termina?';

  @override
  String get questions5 => '5';

  @override
  String get questions10 => '10';

  @override
  String get questions20 => '20';

  @override
  String get cancel => 'Otkaži';

  @override
  String get next => 'Dalje';

  @override
  String get submit => 'Odgovori';

  @override
  String get yourAnswer => 'Tvoj odgovor';

  @override
  String get correct => 'Tačno';

  @override
  String get wrong => 'Netačno';

  @override
  String get resultTitle => 'Rezultat runde';

  @override
  String correctCount(int count) {
    return 'Tačno: $count';
  }

  @override
  String wrongCount(int count) {
    return 'Netačno: $count';
  }

  @override
  String get reviewWrongTitle => 'Promašene kartice';

  @override
  String get again => 'Ponovo';

  @override
  String get back => 'Nazad';

  @override
  String get pageInfoTooltip => 'O ovoj stranici';

  @override
  String get termCard_showMoreForms => 'više';

  @override
  String get termCard_viewFormsTable => 'tabela';

  @override
  String get forms_groupPlural => 'Množina';

  @override
  String get forms_groupPast => 'Prošlo vreme';

  @override
  String get forms_groupParticiple => 'Prošli particip';

  @override
  String get forms_groupObject => 'Oblik objekta';

  @override
  String get forms_groupCases => 'Padeži';

  @override
  String get forms_groupCasesSingular => 'Padeži, jednina';

  @override
  String get forms_groupPresent => 'Sadašnje vreme';

  @override
  String get forms_groupShort => 'Kratki oblici';

  @override
  String get forms_groupVariant => 'Drugi oblik';

  @override
  String get forms_groupStressed => 'Posle predloga';

  @override
  String get forms_caseNominative => 'Nominativ';

  @override
  String get forms_caseGenitive => 'Genitiv';

  @override
  String get forms_caseDative => 'Dativ';

  @override
  String get forms_caseAccusative => 'Akuzativ';

  @override
  String get forms_caseVocative => 'Vokativ';

  @override
  String get forms_caseInstrumental => 'Instrumental';

  @override
  String get forms_caseLocative => 'Lokativ';

  @override
  String get forms_casePrepositional => 'Predloški padež';

  @override
  String get forms_personI => 'ja';

  @override
  String get forms_personYou => 'ti';

  @override
  String get forms_personHe => 'on / ona';

  @override
  String get forms_personWe => 'mi';

  @override
  String get forms_personYouPlural => 'vi';

  @override
  String get forms_personThey => 'oni';

  @override
  String get pageNotFound => 'Stranica nije pronađena';

  @override
  String get loadError => 'Učitavanje grupa nije uspelo. Pokušaj ponovo.';

  @override
  String get correctAnswerLabel => 'Tačan odgovor:';

  @override
  String get youWrote => 'Tvoj unos:';

  @override
  String get youPicked => 'Tvoj izbor:';

  @override
  String get emptyAnswer => '(prazno)';

  @override
  String get pronounYouInformal => 'ti (neformalno, jednina)';

  @override
  String get pronounYouFormal => 'vi (formalno, množina)';

  @override
  String questionsLeft(int count) {
    return 'Preostalo: $count';
  }

  @override
  String get exitRound => 'Izađi iz runde';

  @override
  String get exitRoundConfirm => 'Izaći iz runde? Napredak će biti izgubljen.';

  @override
  String get exit => 'Izađi';

  @override
  String get dailyActivityTitle => 'Danas';

  @override
  String get dailyActivityEmpty => 'Danas nema aktivnosti';

  @override
  String get mode_guessingHeader => 'Kartice';

  @override
  String get mode_writingHeader => 'Kucanje';

  @override
  String mode_langCards(String language) {
    return 'Kartice: $language';
  }

  @override
  String get mode_training => 'Trening';

  @override
  String get mode_test => 'Test';

  @override
  String get relativeDateToday => 'danas';

  @override
  String get relativeDateYesterday => 'juče';

  @override
  String relativeDateDays(int count) {
    return 'pre $count d';
  }

  @override
  String relativeDateMonths(int count) {
    return 'pre $count mes.';
  }

  @override
  String relativeDateYears(int count) {
    return 'pre $count god.';
  }

  @override
  String questionsAll(int count) {
    return 'SVE ($count)';
  }

  @override
  String questionsLeftToStudy(int count) {
    return 'OSTALO ($count)';
  }

  @override
  String get settingsTitle => 'Podešavanja';

  @override
  String get navLanguage => 'Jezik';

  @override
  String get navProgress => 'Napredak';

  @override
  String get navVocabulary => 'Rečnik';

  @override
  String get navSpecialized => 'Specijalizovano';

  @override
  String get navTools => 'Alati';

  @override
  String get navSettings => 'Podešavanja';

  @override
  String get navLabelVocabulary => 'Top1000';

  @override
  String get navLabelSpecialized => 'Posebno';

  @override
  String get navLabelTools => 'Alati';

  @override
  String get navLabelLanguage => 'Jezik';

  @override
  String get lang_english => 'Engleski';

  @override
  String get lang_serbian => 'Srpski';

  @override
  String get lang_russian => 'Ruski';

  @override
  String get lang_italian => 'Italijanski';

  @override
  String get lang_french => 'Francuski';

  @override
  String get lang_spanish => 'Španski';

  @override
  String get lang_portuguese => 'Portugalski';

  @override
  String get lang_german => 'Nemački';

  @override
  String get language_iSpeak => 'Govorim';

  @override
  String get language_iLearn => 'Učim';

  @override
  String language_iSpeakLanguage(String language) {
    return 'Govorim $language';
  }

  @override
  String language_iLearnLanguage(String language) {
    return 'Učim $language';
  }

  @override
  String get language_progression => 'Napredovanje';

  @override
  String get language_incompleteDictionaries => 'Nepotpuni rečnici';

  @override
  String language_termsCount(int done, int total) {
    return '$done/$total termina';
  }

  @override
  String get tools_conjugations => 'Konjugacije';

  @override
  String get tools_agreement => 'Slaganje u rodu';

  @override
  String get tools_emptyState => 'Za ovaj jezik nema alata';

  @override
  String tools_requiredSegment(String segmentName) {
    return 'Potrebno: $segmentName';
  }

  @override
  String tools_requiredSegmentNote(String segmentName) {
    return 'Ovde ćeš sresti reči iz špilova do $segmentName. Preporučujemo da ih naučiš pre nego što počneš.';
  }

  @override
  String get settingsHide => 'Sakrij';

  @override
  String get settingsDeveloper => 'Programer';

  @override
  String get dev_enterPassword => 'Zdravo';

  @override
  String get dev_unlock => 'Otključaj';

  @override
  String get dev_wrongPassword => 'Jok!';

  @override
  String get quiz_aspectImperfective => 'Nesvršeni vid:';

  @override
  String get quiz_aspectPerfective => 'Svršeni vid:';

  @override
  String get quiz_aspectPairPrompt => 'Unesi oba vidska oblika';

  @override
  String get vocab_train => 'Vežbaj';

  @override
  String get vocab_studied => 'Naučeno';

  @override
  String get vocab_trained => 'Uvežbano';

  @override
  String get vocab_inProgress => 'U toku';

  @override
  String get vocab_available => 'Dostupno';

  @override
  String get vocab_myDecks => 'Moji špilovi';

  @override
  String get vocab_lastTrained => 'poslednji trening:';

  @override
  String get vocab_termsLabel => 'termina:';

  @override
  String get vocab_segmentStart => 'Počni';

  @override
  String get vocab_segmentContinue => 'Nastavi';

  @override
  String get vocab_segmentRefresh => 'Osveži';

  @override
  String get vocab_refreshOr => 'ili';

  @override
  String get vocab_mixName => 'Miks';

  @override
  String get vocab_mixDecksTitle => 'Špilovi';

  @override
  String vocab_decksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count špilova',
      few: '$count špila',
      one: '$count špil',
    );
    return '$_temp0';
  }

  @override
  String vocab_segmentTermsDone(int done, int total) {
    return 'Termini $done/$total';
  }

  @override
  String vocab_segmentDecksDone(int done, int total) {
    return 'Špilovi $done/$total';
  }

  @override
  String get vocab_studiedLabel => 'Naučeno:';

  @override
  String get vocab_masteryLabel => 'Savladanost:';

  @override
  String vocab_nextStarIn(int percent) {
    return 'sledeća zvezda za $percent%';
  }

  @override
  String get vocab_termList => 'Spisak';

  @override
  String percentValue(int percent) {
    return '$percent%';
  }

  @override
  String get result_techWork => 'Tehnički rad — ne računa se u napredak';

  @override
  String get result_testNotPassed =>
      'Test nije položen. Napredak je ostao isti.';

  @override
  String get language_progressionEmpty =>
      'Još nema napretka. Vreme je da počneš da učiš jezike!';

  @override
  String get language_resetConfirmTitle => 'Resetuj napredak';

  @override
  String language_resetConfirmBody(String language) {
    return 'Resetovati sav napredak za jezik: $language? Ovo se ne može poništiti.';
  }

  @override
  String get language_resetButton => 'Resetuj';

  @override
  String get result_correctTitle => 'Tačni odgovori';

  @override
  String get result_cardsLimitNote =>
      'Kartice više ne mogu da pomere ovaj špil. Da ideš dalje, od sada koristi kucanje.';

  @override
  String result_deckProgressGain(int percent) {
    return '+$percent%';
  }

  @override
  String get bugReport_title => 'Prijavi problem';

  @override
  String get bugReport_messagePlaceholder => 'Opiši problem...';

  @override
  String get bugReport_submit => 'Pošalji';

  @override
  String get bugReport_sent => 'Prijava je poslata';

  @override
  String get bugReport_sendFailed =>
      'Prijava nije poslata. Proveri vezu i pokušaj ponovo.';

  @override
  String get settings_validateConfigs => 'Proveri sve konfiguracije';

  @override
  String get settings_validateSuccess => 'Sve konfiguracije su ispravne';

  @override
  String settings_validateError(String message) {
    return 'Provera nije uspela: $message';
  }

  @override
  String get settings_seeds => 'Probni podaci';

  @override
  String get settings_seedFull => 'Pun';

  @override
  String get settings_deleteContent => 'Obriši sadržaj';

  @override
  String settings_seedError(String message) {
    return 'Učitavanje podataka nije uspelo: $message';
  }

  @override
  String get settings_contentDeleted => 'Sadržaj je obrisan';

  @override
  String get language_aiWarningTitle => 'AI upozorenje';

  @override
  String get language_aiDictionaryWarning =>
      'Rečnik je napravila veštačka inteligencija. Moguće su greške. Provera od strane ljudi je u toku — koristiš na sopstvenu odgovornost.';

  @override
  String get language_aiGeneratedTitle => 'Napravio AI';

  @override
  String get language_aiGeneratedNote =>
      'Špilove ovih jezika napravio je AI, a stručnjaci su ih proverili samo delimično. Možeš da ih koristiš: uglavnom su dobri, ali greške su i dalje moguće.';

  @override
  String get language_inDevelopmentTitle => 'U razvoju';

  @override
  String get savedTerms_title => 'Sačuvani termini';

  @override
  String get savedTerms_save => 'Sačuvaj termin';

  @override
  String get savedTerms_remove => 'Ukloni iz sačuvanih';

  @override
  String get savedTerms_emptyInfo =>
      'Lični špil. Termini sačuvani tokom učenja skupljaju se ovde i mogu se vežbati nezavisno od špilova i nivoa.';

  @override
  String get termCard_example => 'Primer:';

  @override
  String get termCard_variants => 'Varijante:';

  @override
  String get termCard_typePhrase => 'fraza';

  @override
  String get termCard_typeInterrogative => 'upitna reč';

  @override
  String get termCard_typePronoun => 'zamenica';

  @override
  String get termCard_typePreposition => 'predlog';

  @override
  String get termCard_typeConjunction => 'veznik';

  @override
  String get termCard_typeNumeral => 'broj';

  @override
  String get termCard_typeVerb => 'glagol';

  @override
  String get termCard_typeAdverb => 'prilog';

  @override
  String get termCard_typeAdjective => 'pridev';

  @override
  String get termCard_typeNoun => 'imenica';

  @override
  String get termCard_genderMasculine => 'muški';

  @override
  String get termCard_genderFeminine => 'ženski';

  @override
  String get termCard_genderNeuter => 'srednji';

  @override
  String get termCard_aspectImperfective => 'nesvršeni';

  @override
  String get termCard_aspectPerfective => 'svršeni';

  @override
  String get termCard_soundSemantics => 'Izgovori';

  @override
  String get termCard_soundFailed => 'Izgovor nije dostupan';
}
