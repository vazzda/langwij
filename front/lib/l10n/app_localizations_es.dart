// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Langwij';

  @override
  String get round_skipCorrectCards => 'Saltar las correctas';

  @override
  String get round_askPerfectiveToo => 'Preguntar también el perfectivo';

  @override
  String numberWithSign(int number) {
    return 'n.º $number';
  }

  @override
  String get parentAgreement => 'Concordancia de género';

  @override
  String get groupWords => 'Verbos básicos';

  @override
  String wordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palabras',
      one: '$count palabra',
    );
    return '$_temp0';
  }

  @override
  String vocab_termsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count términos',
      one: '$count término',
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
  String get groupIrregular => 'Irregulares';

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
  String get chooseQuestionsCount => '¿Cuántos términos?';

  @override
  String get questions5 => '5';

  @override
  String get questions10 => '10';

  @override
  String get questions20 => '20';

  @override
  String get cancel => 'Cancelar';

  @override
  String get next => 'Siguiente';

  @override
  String get submit => 'Responder';

  @override
  String get yourAnswer => 'Tu respuesta';

  @override
  String get correct => 'Correcto';

  @override
  String get wrong => 'Incorrecto';

  @override
  String get resultTitle => 'Resultado de la ronda';

  @override
  String correctCount(int count) {
    return 'Correctas: $count';
  }

  @override
  String wrongCount(int count) {
    return 'Incorrectas: $count';
  }

  @override
  String get reviewWrongTitle => 'Tarjetas falladas';

  @override
  String get again => 'Otra vez';

  @override
  String get back => 'Atrás';

  @override
  String get pageInfoTooltip => 'Sobre esta página';

  @override
  String get termCard_showMoreForms => 'más';

  @override
  String get termCard_viewFormsTable => 'tabla';

  @override
  String get forms_groupPlural => 'Plural';

  @override
  String get forms_groupPast => 'Pasado';

  @override
  String get forms_groupParticiple => 'Participio';

  @override
  String get forms_groupObject => 'Forma de objeto';

  @override
  String get forms_groupCases => 'Casos';

  @override
  String get forms_groupCasesSingular => 'Casos, singular';

  @override
  String get forms_groupPresent => 'Presente';

  @override
  String get forms_groupShort => 'Formas cortas';

  @override
  String get forms_groupVariant => 'Otra forma';

  @override
  String get forms_groupStressed => 'Tras una preposición';

  @override
  String get forms_caseNominative => 'Nominativo';

  @override
  String get forms_caseGenitive => 'Genitivo';

  @override
  String get forms_caseDative => 'Dativo';

  @override
  String get forms_caseAccusative => 'Acusativo';

  @override
  String get forms_caseVocative => 'Vocativo';

  @override
  String get forms_caseInstrumental => 'Instrumental';

  @override
  String get forms_caseLocative => 'Locativo';

  @override
  String get forms_casePrepositional => 'Preposicional';

  @override
  String get forms_personI => 'yo';

  @override
  String get forms_personYou => 'tú';

  @override
  String get forms_personHe => 'él / ella';

  @override
  String get forms_personWe => 'nosotros';

  @override
  String get forms_personYouPlural => 'vosotros';

  @override
  String get forms_personThey => 'ellos';

  @override
  String get pageNotFound => 'Página no encontrada';

  @override
  String get loadError =>
      'No se pudieron cargar los grupos. Inténtalo de nuevo.';

  @override
  String get correctAnswerLabel => 'Respuesta correcta:';

  @override
  String get youWrote => 'Escribiste:';

  @override
  String get youPicked => 'Elegiste:';

  @override
  String get emptyAnswer => '(vacío)';

  @override
  String get pronounYouInformal => 'tú (informal, singular)';

  @override
  String get pronounYouFormal => 'vosotros/usted (formal, plural)';

  @override
  String questionsLeft(int count) {
    return 'Quedan: $count';
  }

  @override
  String get exitRound => 'Salir de la ronda';

  @override
  String get exitRoundConfirm => '¿Salir de la ronda? Perderás tu progreso.';

  @override
  String get exit => 'Salir';

  @override
  String get dailyActivityTitle => 'Hoy';

  @override
  String get dailyActivityEmpty => 'Sin actividad hoy';

  @override
  String get mode_guessingHeader => 'Tarjetas';

  @override
  String get mode_writingHeader => 'Escritura';

  @override
  String mode_langCards(String language) {
    return 'Tarjetas: $language';
  }

  @override
  String get mode_training => 'Entrenamiento';

  @override
  String get mode_test => 'Prueba';

  @override
  String get relativeDateToday => 'hoy';

  @override
  String get relativeDateYesterday => 'ayer';

  @override
  String relativeDateDays(int count) {
    return 'hace $count d';
  }

  @override
  String relativeDateMonths(int count) {
    return 'hace $count m';
  }

  @override
  String relativeDateYears(int count) {
    return 'hace $count a';
  }

  @override
  String questionsAll(int count) {
    return 'TODO ($count)';
  }

  @override
  String questionsLeftToStudy(int count) {
    return 'RESTO ($count)';
  }

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get navLanguage => 'Idioma';

  @override
  String get navProgress => 'Progreso';

  @override
  String get navVocabulary => 'Vocabulario';

  @override
  String get navSpecialized => 'Especializado';

  @override
  String get navTools => 'Herramientas';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get navLabelVocabulary => 'Top1000';

  @override
  String get navLabelSpecialized => 'Especial';

  @override
  String get navLabelTools => 'Herramientas';

  @override
  String get navLabelLanguage => 'Idioma';

  @override
  String get lang_english => 'Inglés';

  @override
  String get lang_serbian => 'Serbio';

  @override
  String get lang_russian => 'Ruso';

  @override
  String get lang_italian => 'Italiano';

  @override
  String get lang_french => 'Francés';

  @override
  String get lang_spanish => 'Español';

  @override
  String get lang_portuguese => 'Portugués';

  @override
  String get lang_german => 'Alemán';

  @override
  String get language_iSpeak => 'Hablo';

  @override
  String get language_iLearn => 'Aprendo';

  @override
  String language_iSpeakLanguage(String language) {
    return 'Hablo $language';
  }

  @override
  String language_iLearnLanguage(String language) {
    return 'Aprendo $language';
  }

  @override
  String get language_progression => 'Progresión';

  @override
  String get language_incompleteDictionaries => 'Diccionarios incompletos';

  @override
  String language_termsCount(int done, int total) {
    return '$done/$total términos';
  }

  @override
  String get tools_conjugations => 'Conjugaciones';

  @override
  String get tools_agreement => 'Concordancia de género';

  @override
  String get tools_emptyState => 'No hay herramientas para este idioma';

  @override
  String tools_requiredSegment(String segmentName) {
    return 'Se requiere: $segmentName';
  }

  @override
  String tools_requiredSegmentNote(String segmentName) {
    return 'Aquí encontrarás palabras de los mazos hasta $segmentName. Te recomendamos aprenderlas antes de empezar.';
  }

  @override
  String get settingsHide => 'Ocultar';

  @override
  String get settingsDeveloper => 'Desarrollador';

  @override
  String get dev_enterPassword => 'Hola';

  @override
  String get dev_unlock => 'Desbloquear';

  @override
  String get dev_wrongPassword => '¡Qué va!';

  @override
  String get quiz_aspectImperfective => 'Imperfectivo:';

  @override
  String get quiz_aspectPerfective => 'Perfectivo:';

  @override
  String get quiz_aspectPairPrompt => 'Escribe ambas formas de aspecto';

  @override
  String get vocab_train => 'Entrenar';

  @override
  String get vocab_studied => 'Estudiado';

  @override
  String get vocab_trained => 'Entrenado';

  @override
  String get vocab_inProgress => 'En curso';

  @override
  String get vocab_available => 'Disponible';

  @override
  String get vocab_myDecks => 'Mis mazos';

  @override
  String get vocab_lastTrained => 'último entrenamiento:';

  @override
  String get vocab_termsLabel => 'términos:';

  @override
  String get vocab_segmentStart => 'Empezar';

  @override
  String get vocab_segmentContinue => 'Continuar';

  @override
  String get vocab_segmentRefresh => 'Refrescar';

  @override
  String get vocab_refreshOr => 'o';

  @override
  String get vocab_mixName => 'Mezcla';

  @override
  String get vocab_mixDecksTitle => 'Mazos';

  @override
  String vocab_decksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mazos',
      one: '$count mazo',
    );
    return '$_temp0';
  }

  @override
  String vocab_segmentTermsDone(int done, int total) {
    return 'Términos $done/$total';
  }

  @override
  String vocab_segmentDecksDone(int done, int total) {
    return 'Mazos $done/$total';
  }

  @override
  String get vocab_studiedLabel => 'Estudiado:';

  @override
  String get vocab_masteryLabel => 'Dominio:';

  @override
  String vocab_nextStarIn(int percent) {
    return 'siguiente estrella en $percent%';
  }

  @override
  String get vocab_termList => 'Lista';

  @override
  String percentValue(int percent) {
    return '$percent%';
  }

  @override
  String get result_techWork => 'Trabajo técnico: no cuenta para el progreso';

  @override
  String get result_testNotPassed =>
      'Prueba no superada. El progreso no cambia.';

  @override
  String get language_progressionEmpty =>
      'Aún no hay progreso. ¡Hora de empezar a aprender idiomas!';

  @override
  String get language_resetConfirmTitle => 'Restablecer progreso';

  @override
  String language_resetConfirmBody(String language) {
    return '¿Restablecer todo el progreso de $language? Esto no se puede deshacer.';
  }

  @override
  String get language_resetButton => 'Restablecer';

  @override
  String get result_correctTitle => 'Respuestas correctas';

  @override
  String get result_cardsLimitNote =>
      'Las tarjetas ya no pueden hacer avanzar este mazo. Para seguir, usa la escritura a partir de ahora.';

  @override
  String result_deckProgressGain(int percent) {
    return '+$percent%';
  }

  @override
  String get bugReport_title => 'Informar de un problema';

  @override
  String get bugReport_messagePlaceholder => 'Describe el problema...';

  @override
  String get bugReport_submit => 'Enviar';

  @override
  String get bugReport_sent => 'Informe enviado';

  @override
  String get bugReport_sendFailed =>
      'El informe no se ha enviado. Comprueba la conexión e inténtalo de nuevo.';

  @override
  String get settings_validateConfigs => 'Validar todas las configuraciones';

  @override
  String get settings_validateSuccess =>
      'Todas las configuraciones son válidas';

  @override
  String settings_validateError(String message) {
    return 'Error de validación: $message';
  }

  @override
  String get settings_seeds => 'Datos de prueba';

  @override
  String get settings_seedFull => 'Completo';

  @override
  String get settings_deleteContent => 'Eliminar contenido';

  @override
  String settings_seedError(String message) {
    return 'Error en los datos de prueba: $message';
  }

  @override
  String get settings_contentDeleted => 'Contenido eliminado';

  @override
  String get language_aiWarningTitle => 'Aviso de IA';

  @override
  String get language_aiDictionaryWarning =>
      'Diccionario generado por IA. Puede contener errores. Revisión humana en curso: úsalo bajo tu propia responsabilidad.';

  @override
  String get language_aiGeneratedTitle => 'Generado por IA';

  @override
  String get language_aiGeneratedNote =>
      'Los mazos de estos idiomas fueron generados por IA y solo en parte revisados por expertos. Puedes usarlos: en su mayoría son buenos, pero aún puede haber errores.';

  @override
  String get language_inDevelopmentTitle => 'En desarrollo';

  @override
  String get savedTerms_title => 'Términos guardados';

  @override
  String get savedTerms_save => 'Guardar término';

  @override
  String get savedTerms_remove => 'Quitar de guardados';

  @override
  String get savedTerms_emptyInfo =>
      'Un mazo personal. Los términos guardados durante el aprendizaje se reúnen aquí y pueden practicarse aparte de los mazos y niveles.';

  @override
  String get termCard_example => 'Ejemplo:';

  @override
  String get termCard_variants => 'Variantes:';

  @override
  String get termCard_typePhrase => 'frase';

  @override
  String get termCard_typeInterrogative => 'interrogativo';

  @override
  String get termCard_typePronoun => 'pronombre';

  @override
  String get termCard_typePreposition => 'preposición';

  @override
  String get termCard_typeConjunction => 'conjunción';

  @override
  String get termCard_typeNumeral => 'numeral';

  @override
  String get termCard_typeVerb => 'verbo';

  @override
  String get termCard_typeAdverb => 'adverbio';

  @override
  String get termCard_typeAdjective => 'adjetivo';

  @override
  String get termCard_typeNoun => 'sustantivo';

  @override
  String get termCard_genderMasculine => 'masculino';

  @override
  String get termCard_genderFeminine => 'femenino';

  @override
  String get termCard_genderNeuter => 'neutro';

  @override
  String get termCard_aspectImperfective => 'imperfectivo';

  @override
  String get termCard_aspectPerfective => 'perfectivo';

  @override
  String get termCard_soundSemantics => 'Pronunciar';

  @override
  String get termCard_soundFailed => 'Pronunciación no disponible';
}
