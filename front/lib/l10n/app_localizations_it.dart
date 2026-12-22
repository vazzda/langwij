// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Langwij';

  @override
  String get round_skipCorrectCards => 'Salta le corrette';

  @override
  String get round_askPerfectiveToo => 'Chiedi anche il perfettivo';

  @override
  String numberWithSign(int number) {
    return 'n. $number';
  }

  @override
  String get parentAgreement => 'Accordi di genere';

  @override
  String get groupWords => 'Verbi di base';

  @override
  String wordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count parole',
      one: '$count parola',
    );
    return '$_temp0';
  }

  @override
  String vocab_termsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count termini',
      one: '$count termine',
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
  String get groupIrregular => 'Irregolari';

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
  String get chooseQuestionsCount => 'Quanti termini?';

  @override
  String get questions5 => '5';

  @override
  String get questions10 => '10';

  @override
  String get questions20 => '20';

  @override
  String get cancel => 'Annulla';

  @override
  String get next => 'Avanti';

  @override
  String get submit => 'Rispondi';

  @override
  String get yourAnswer => 'La tua risposta';

  @override
  String get correct => 'Corretto';

  @override
  String get wrong => 'Sbagliato';

  @override
  String get resultTitle => 'Risultato del round';

  @override
  String correctCount(int count) {
    return 'Corrette: $count';
  }

  @override
  String wrongCount(int count) {
    return 'Sbagliate: $count';
  }

  @override
  String get reviewWrongTitle => 'Carte sbagliate';

  @override
  String get again => 'Ancora';

  @override
  String get back => 'Indietro';

  @override
  String get pageInfoTooltip => 'Informazioni su questa pagina';

  @override
  String get termCard_showMoreForms => 'altro';

  @override
  String get termCard_viewFormsTable => 'tabella';

  @override
  String get forms_groupPlural => 'Plurale';

  @override
  String get forms_groupPast => 'Passato';

  @override
  String get forms_groupParticiple => 'Participio passato';

  @override
  String get forms_groupObject => 'Forma oggetto';

  @override
  String get forms_groupCases => 'Casi';

  @override
  String get forms_groupCasesSingular => 'Casi, singolare';

  @override
  String get forms_groupPresent => 'Presente';

  @override
  String get forms_groupShort => 'Forme brevi';

  @override
  String get forms_groupVariant => 'Altra forma';

  @override
  String get forms_groupStressed => 'Dopo una preposizione';

  @override
  String get forms_caseNominative => 'Nominativo';

  @override
  String get forms_caseGenitive => 'Genitivo';

  @override
  String get forms_caseDative => 'Dativo';

  @override
  String get forms_caseAccusative => 'Accusativo';

  @override
  String get forms_caseVocative => 'Vocativo';

  @override
  String get forms_caseInstrumental => 'Strumentale';

  @override
  String get forms_caseLocative => 'Locativo';

  @override
  String get forms_casePrepositional => 'Prepositivo';

  @override
  String get forms_personI => 'io';

  @override
  String get forms_personYou => 'tu';

  @override
  String get forms_personHe => 'lui / lei';

  @override
  String get forms_personWe => 'noi';

  @override
  String get forms_personYouPlural => 'voi';

  @override
  String get forms_personThey => 'loro';

  @override
  String get pageNotFound => 'Pagina non trovata';

  @override
  String get loadError => 'Impossibile caricare i gruppi. Riprova.';

  @override
  String get correctAnswerLabel => 'Risposta corretta:';

  @override
  String get youWrote => 'Hai scritto:';

  @override
  String get youPicked => 'Hai scelto:';

  @override
  String get emptyAnswer => '(vuoto)';

  @override
  String get pronounYouInformal => 'tu (informale, singolare)';

  @override
  String get pronounYouFormal => 'voi/Lei (formale, plurale)';

  @override
  String questionsLeft(int count) {
    return 'Rimaste: $count';
  }

  @override
  String get exitRound => 'Esci dal round';

  @override
  String get exitRoundConfirm =>
      'Uscire dal round? I tuoi progressi andranno persi.';

  @override
  String get exit => 'Esci';

  @override
  String get dailyActivityTitle => 'Oggi';

  @override
  String get dailyActivityEmpty => 'Nessuna attività oggi';

  @override
  String get mode_guessingHeader => 'Carte';

  @override
  String get mode_writingHeader => 'Scrittura';

  @override
  String mode_langCards(String language) {
    return 'Carte: $language';
  }

  @override
  String get mode_training => 'Allenamento';

  @override
  String get mode_test => 'Test';

  @override
  String get relativeDateToday => 'oggi';

  @override
  String get relativeDateYesterday => 'ieri';

  @override
  String relativeDateDays(int count) {
    return '$count g fa';
  }

  @override
  String relativeDateMonths(int count) {
    return '$count m fa';
  }

  @override
  String relativeDateYears(int count) {
    return '$count a fa';
  }

  @override
  String questionsAll(int count) {
    return 'TUTTI ($count)';
  }

  @override
  String questionsLeftToStudy(int count) {
    return 'RESTO ($count)';
  }

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get navLanguage => 'Lingua';

  @override
  String get navProgress => 'Progressi';

  @override
  String get navVocabulary => 'Vocabolario';

  @override
  String get navSpecialized => 'Specializzato';

  @override
  String get navTools => 'Strumenti';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get navLabelVocabulary => 'Top1000';

  @override
  String get navLabelSpecialized => 'Speciale';

  @override
  String get navLabelTools => 'Strumenti';

  @override
  String get navLabelLanguage => 'Lingua';

  @override
  String get lang_english => 'Inglese';

  @override
  String get lang_serbian => 'Serbo';

  @override
  String get lang_russian => 'Russo';

  @override
  String get lang_italian => 'Italiano';

  @override
  String get lang_french => 'Francese';

  @override
  String get lang_spanish => 'Spagnolo';

  @override
  String get lang_portuguese => 'Portoghese';

  @override
  String get lang_german => 'Tedesco';

  @override
  String get language_iSpeak => 'Parlo';

  @override
  String get language_iLearn => 'Imparo';

  @override
  String language_iSpeakLanguage(String language) {
    return 'Parlo $language';
  }

  @override
  String language_iLearnLanguage(String language) {
    return 'Imparo $language';
  }

  @override
  String get language_progression => 'Progressione';

  @override
  String get language_incompleteDictionaries => 'Dizionari incompleti';

  @override
  String language_termsCount(int done, int total) {
    return '$done/$total termini';
  }

  @override
  String get tools_conjugations => 'Coniugazioni';

  @override
  String get tools_agreement => 'Accordo di genere';

  @override
  String get tools_emptyState =>
      'Nessuno strumento disponibile per questa lingua';

  @override
  String tools_requiredSegment(String segmentName) {
    return 'Richiesto: $segmentName';
  }

  @override
  String tools_requiredSegmentNote(String segmentName) {
    return 'Qui incontrerai parole dei mazzi fino a $segmentName. Ti consigliamo di impararle prima di iniziare.';
  }

  @override
  String get settingsHide => 'Nascondi';

  @override
  String get settingsDeveloper => 'Sviluppatore';

  @override
  String get dev_enterPassword => 'Ciao';

  @override
  String get dev_unlock => 'Sblocca';

  @override
  String get dev_wrongPassword => 'Macché!';

  @override
  String get quiz_aspectImperfective => 'Imperfettivo:';

  @override
  String get quiz_aspectPerfective => 'Perfettivo:';

  @override
  String get quiz_aspectPairPrompt => 'Scrivi entrambe le forme di aspetto';

  @override
  String get vocab_train => 'Allenati';

  @override
  String get vocab_studied => 'Studiato';

  @override
  String get vocab_trained => 'Allenato';

  @override
  String get vocab_inProgress => 'In corso';

  @override
  String get vocab_available => 'Disponibile';

  @override
  String get vocab_myDecks => 'I miei mazzi';

  @override
  String get vocab_lastTrained => 'ultimo allenamento:';

  @override
  String get vocab_termsLabel => 'termini:';

  @override
  String get vocab_segmentStart => 'Inizia';

  @override
  String get vocab_segmentContinue => 'Continua';

  @override
  String get vocab_segmentRefresh => 'Rinfresca';

  @override
  String get vocab_refreshOr => 'o';

  @override
  String get vocab_mixName => 'Mix';

  @override
  String get vocab_mixDecksTitle => 'Mazzi';

  @override
  String vocab_decksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mazzi',
      one: '$count mazzo',
    );
    return '$_temp0';
  }

  @override
  String vocab_segmentTermsDone(int done, int total) {
    return 'Termini $done/$total';
  }

  @override
  String vocab_segmentDecksDone(int done, int total) {
    return 'Mazzi $done/$total';
  }

  @override
  String get vocab_studiedLabel => 'Studiato:';

  @override
  String get vocab_masteryLabel => 'Padronanza:';

  @override
  String vocab_nextStarIn(int percent) {
    return 'prossima stella tra $percent%';
  }

  @override
  String get vocab_termList => 'Elenco';

  @override
  String percentValue(int percent) {
    return '$percent%';
  }

  @override
  String get result_techWork => 'Lavoro tecnico — non conta per i progressi';

  @override
  String get result_testNotPassed =>
      'Test non superato. I progressi restano invariati.';

  @override
  String get language_progressionEmpty =>
      'Ancora nessun progresso. È ora di iniziare a imparare le lingue!';

  @override
  String get language_resetConfirmTitle => 'Azzera i progressi';

  @override
  String language_resetConfirmBody(String language) {
    return 'Azzerare tutti i progressi per $language? L\'operazione non può essere annullata.';
  }

  @override
  String get language_resetButton => 'Azzera';

  @override
  String get result_correctTitle => 'Risposte corrette';

  @override
  String get result_cardsLimitNote =>
      'Le carte non possono più far avanzare questo mazzo. Per andare avanti, usa la scrittura d\'ora in poi.';

  @override
  String result_deckProgressGain(int percent) {
    return '+$percent%';
  }

  @override
  String get bugReport_title => 'Segnala un problema';

  @override
  String get bugReport_messagePlaceholder => 'Descrivi il problema...';

  @override
  String get bugReport_submit => 'Invia';

  @override
  String get bugReport_sent => 'Segnalazione inviata';

  @override
  String get bugReport_sendFailed =>
      'La segnalazione non è stata inviata. Controlla la connessione e riprova.';

  @override
  String get settings_validateConfigs => 'Convalida tutte le configurazioni';

  @override
  String get settings_validateSuccess => 'Tutte le configurazioni sono valide';

  @override
  String settings_validateError(String message) {
    return 'Convalida non riuscita: $message';
  }

  @override
  String get settings_seeds => 'Dati di prova';

  @override
  String get settings_seedFull => 'Completo';

  @override
  String get settings_deleteContent => 'Elimina contenuti';

  @override
  String settings_seedError(String message) {
    return 'Dati di prova non riusciti: $message';
  }

  @override
  String get settings_contentDeleted => 'Contenuti eliminati';

  @override
  String get language_aiWarningTitle => 'Avviso IA';

  @override
  String get language_aiDictionaryWarning =>
      'Dizionario generato dall\'IA. Può contenere errori. Revisione umana in corso — usalo a tuo rischio.';

  @override
  String get language_aiGeneratedTitle => 'Generato dall\'IA';

  @override
  String get language_aiGeneratedNote =>
      'I mazzi di queste lingue sono stati generati dall\'IA e controllati solo in parte da esperti. Puoi usarli: sono per lo più buoni, ma possono ancora esserci errori.';

  @override
  String get language_inDevelopmentTitle => 'In sviluppo';

  @override
  String get savedTerms_title => 'Termini salvati';

  @override
  String get savedTerms_save => 'Salva termine';

  @override
  String get savedTerms_remove => 'Rimuovi dai salvati';

  @override
  String get savedTerms_emptyInfo =>
      'Un mazzo personale. I termini salvati durante lo studio si raccolgono qui e si possono esercitare al di fuori di mazzi e livelli.';

  @override
  String get termCard_example => 'Esempio:';

  @override
  String get termCard_variants => 'Varianti:';

  @override
  String get termCard_typePhrase => 'frase';

  @override
  String get termCard_typeInterrogative => 'interrogativo';

  @override
  String get termCard_typePronoun => 'pronome';

  @override
  String get termCard_typePreposition => 'preposizione';

  @override
  String get termCard_typeConjunction => 'congiunzione';

  @override
  String get termCard_typeNumeral => 'numerale';

  @override
  String get termCard_typeVerb => 'verbo';

  @override
  String get termCard_typeAdverb => 'avverbio';

  @override
  String get termCard_typeAdjective => 'aggettivo';

  @override
  String get termCard_typeNoun => 'sostantivo';

  @override
  String get termCard_genderMasculine => 'maschile';

  @override
  String get termCard_genderFeminine => 'femminile';

  @override
  String get termCard_genderNeuter => 'neutro';

  @override
  String get termCard_aspectImperfective => 'imperfettivo';

  @override
  String get termCard_aspectPerfective => 'perfettivo';

  @override
  String get termCard_soundSemantics => 'Pronuncia';

  @override
  String get termCard_soundFailed => 'Pronuncia non disponibile';
}
