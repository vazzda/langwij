// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Langwij';

  @override
  String get round_skipCorrectCards => 'Saltar as corretas';

  @override
  String get round_askPerfectiveToo => 'Perguntar também o perfetivo';

  @override
  String numberWithSign(int number) {
    return 'n.º $number';
  }

  @override
  String get parentAgreement => 'Concordância de género';

  @override
  String get groupWords => 'Verbos básicos';

  @override
  String wordsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras',
      one: '$count palavra',
    );
    return '$_temp0';
  }

  @override
  String vocab_termsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count termos',
      one: '$count termo',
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
  String get chooseQuestionsCount => 'Quantos termos?';

  @override
  String get questions5 => '5';

  @override
  String get questions10 => '10';

  @override
  String get questions20 => '20';

  @override
  String get cancel => 'Cancelar';

  @override
  String get next => 'Seguinte';

  @override
  String get submit => 'Responder';

  @override
  String get yourAnswer => 'A tua resposta';

  @override
  String get correct => 'Certo';

  @override
  String get wrong => 'Errado';

  @override
  String get resultTitle => 'Resultado da ronda';

  @override
  String correctCount(int count) {
    return 'Certas: $count';
  }

  @override
  String wrongCount(int count) {
    return 'Erradas: $count';
  }

  @override
  String get reviewWrongTitle => 'Cartões falhados';

  @override
  String get again => 'Outra vez';

  @override
  String get back => 'Voltar';

  @override
  String get pageInfoTooltip => 'Sobre esta página';

  @override
  String get termCard_showMoreForms => 'mais';

  @override
  String get termCard_viewFormsTable => 'tabela';

  @override
  String get forms_groupPlural => 'Plural';

  @override
  String get forms_groupPast => 'Passado';

  @override
  String get forms_groupParticiple => 'Particípio';

  @override
  String get forms_groupObject => 'Forma de objeto';

  @override
  String get forms_groupCases => 'Casos';

  @override
  String get forms_groupCasesSingular => 'Casos, singular';

  @override
  String get forms_groupPresent => 'Presente';

  @override
  String get forms_groupShort => 'Formas curtas';

  @override
  String get forms_groupVariant => 'Outra forma';

  @override
  String get forms_groupStressed => 'Após uma preposição';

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
  String get forms_personI => 'eu';

  @override
  String get forms_personYou => 'tu';

  @override
  String get forms_personHe => 'ele / ela';

  @override
  String get forms_personWe => 'nós';

  @override
  String get forms_personYouPlural => 'vós';

  @override
  String get forms_personThey => 'eles';

  @override
  String get pageNotFound => 'Página não encontrada';

  @override
  String get loadError =>
      'Não foi possível carregar os grupos. Tenta outra vez.';

  @override
  String get correctAnswerLabel => 'Resposta certa:';

  @override
  String get youWrote => 'Escreveste:';

  @override
  String get youPicked => 'Escolheste:';

  @override
  String get emptyAnswer => '(vazio)';

  @override
  String get pronounYouInformal => 'tu (informal, singular)';

  @override
  String get pronounYouFormal => 'vós/você (formal, plural)';

  @override
  String questionsLeft(int count) {
    return 'Restam: $count';
  }

  @override
  String get exitRound => 'Sair da ronda';

  @override
  String get exitRoundConfirm => 'Sair da ronda? O teu progresso será perdido.';

  @override
  String get exit => 'Sair';

  @override
  String get dailyActivityTitle => 'Hoje';

  @override
  String get dailyActivityEmpty => 'Sem atividade hoje';

  @override
  String get mode_guessingHeader => 'Cartões';

  @override
  String get mode_writingHeader => 'Digitação';

  @override
  String mode_langCards(String language) {
    return 'Cartões: $language';
  }

  @override
  String get mode_training => 'Treino';

  @override
  String get mode_test => 'Teste';

  @override
  String get relativeDateToday => 'hoje';

  @override
  String get relativeDateYesterday => 'ontem';

  @override
  String relativeDateDays(int count) {
    return 'há $count d';
  }

  @override
  String relativeDateMonths(int count) {
    return 'há $count m';
  }

  @override
  String relativeDateYears(int count) {
    return 'há $count a';
  }

  @override
  String questionsAll(int count) {
    return 'TUDO ($count)';
  }

  @override
  String questionsLeftToStudy(int count) {
    return 'RESTO ($count)';
  }

  @override
  String get settingsTitle => 'Definições';

  @override
  String get navLanguage => 'Idioma';

  @override
  String get navProgress => 'Progresso';

  @override
  String get navVocabulary => 'Vocabulário';

  @override
  String get navSpecialized => 'Especializado';

  @override
  String get navTools => 'Ferramentas';

  @override
  String get navSettings => 'Definições';

  @override
  String get navLabelVocabulary => 'Top1000';

  @override
  String get navLabelSpecialized => 'Especial';

  @override
  String get navLabelTools => 'Ferramentas';

  @override
  String get navLabelLanguage => 'Idioma';

  @override
  String get lang_english => 'Inglês';

  @override
  String get lang_serbian => 'Sérvio';

  @override
  String get lang_russian => 'Russo';

  @override
  String get lang_italian => 'Italiano';

  @override
  String get lang_french => 'Francês';

  @override
  String get lang_spanish => 'Espanhol';

  @override
  String get lang_portuguese => 'Português';

  @override
  String get lang_german => 'Alemão';

  @override
  String get language_iSpeak => 'Falo';

  @override
  String get language_iLearn => 'Aprendo';

  @override
  String language_iSpeakLanguage(String language) {
    return 'Falo $language';
  }

  @override
  String language_iLearnLanguage(String language) {
    return 'Aprendo $language';
  }

  @override
  String get language_progression => 'Progressão';

  @override
  String get language_incompleteDictionaries => 'Dicionários incompletos';

  @override
  String language_termsCount(int done, int total) {
    return '$done/$total termos';
  }

  @override
  String get tools_conjugations => 'Conjugações';

  @override
  String get tools_agreement => 'Concordância de género';

  @override
  String get tools_emptyState => 'Não há ferramentas para este idioma';

  @override
  String tools_requiredSegment(String segmentName) {
    return 'Necessário: $segmentName';
  }

  @override
  String tools_requiredSegmentNote(String segmentName) {
    return 'Aqui vais encontrar palavras dos baralhos até $segmentName. Recomendamos que as aprendas antes de começar.';
  }

  @override
  String get settingsHide => 'Ocultar';

  @override
  String get settingsDeveloper => 'Programador';

  @override
  String get dev_enterPassword => 'Olá';

  @override
  String get dev_unlock => 'Desbloquear';

  @override
  String get dev_wrongPassword => 'Nada disso!';

  @override
  String get quiz_aspectImperfective => 'Imperfetivo:';

  @override
  String get quiz_aspectPerfective => 'Perfetivo:';

  @override
  String get quiz_aspectPairPrompt => 'Escreve ambas as formas de aspeto';

  @override
  String get vocab_train => 'Treinar';

  @override
  String get vocab_studied => 'Estudado';

  @override
  String get vocab_trained => 'Treinado';

  @override
  String get vocab_inProgress => 'Em curso';

  @override
  String get vocab_available => 'Disponível';

  @override
  String get vocab_myDecks => 'Os meus baralhos';

  @override
  String get vocab_lastTrained => 'último treino:';

  @override
  String get vocab_termsLabel => 'termos:';

  @override
  String get vocab_segmentStart => 'Começar';

  @override
  String get vocab_segmentContinue => 'Continuar';

  @override
  String get vocab_segmentRefresh => 'Refrescar';

  @override
  String get vocab_refreshOr => 'ou';

  @override
  String get vocab_mixName => 'Mistura';

  @override
  String get vocab_mixDecksTitle => 'Baralhos';

  @override
  String vocab_decksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baralhos',
      one: '$count baralho',
    );
    return '$_temp0';
  }

  @override
  String vocab_segmentTermsDone(int done, int total) {
    return 'Termos $done/$total';
  }

  @override
  String vocab_segmentDecksDone(int done, int total) {
    return 'Baralhos $done/$total';
  }

  @override
  String get vocab_studiedLabel => 'Estudado:';

  @override
  String get vocab_masteryLabel => 'Domínio:';

  @override
  String vocab_nextStarIn(int percent) {
    return 'próxima estrela em $percent%';
  }

  @override
  String get vocab_termList => 'Lista';

  @override
  String percentValue(int percent) {
    return '$percent%';
  }

  @override
  String get result_techWork => 'Trabalho técnico — não conta para o progresso';

  @override
  String get result_testNotPassed =>
      'Teste não superado. O progresso não se altera.';

  @override
  String get language_progressionEmpty =>
      'Ainda não há progresso. Está na hora de começar a aprender línguas!';

  @override
  String get language_resetConfirmTitle => 'Repor progresso';

  @override
  String language_resetConfirmBody(String language) {
    return 'Repor todo o progresso de $language? Isto não pode ser desfeito.';
  }

  @override
  String get language_resetButton => 'Repor';

  @override
  String get result_correctTitle => 'Respostas certas';

  @override
  String get result_cardsLimitNote =>
      'Os cartões já não fazem avançar este baralho. Para continuar, usa a digitação a partir de agora.';

  @override
  String result_deckProgressGain(int percent) {
    return '+$percent%';
  }

  @override
  String get bugReport_title => 'Comunicar problema';

  @override
  String get bugReport_messagePlaceholder => 'Descreve o problema...';

  @override
  String get bugReport_submit => 'Enviar';

  @override
  String get bugReport_sent => 'Relatório enviado';

  @override
  String get bugReport_sendFailed =>
      'O relatório não foi enviado. Verifica a ligação e tenta novamente.';

  @override
  String get settings_validateConfigs => 'Validar todas as configurações';

  @override
  String get settings_validateSuccess => 'Todas as configurações são válidas';

  @override
  String settings_validateError(String message) {
    return 'Falha na validação: $message';
  }

  @override
  String get settings_seeds => 'Dados de teste';

  @override
  String get settings_seedFull => 'Completo';

  @override
  String get settings_deleteContent => 'Eliminar conteúdo';

  @override
  String settings_seedError(String message) {
    return 'Falha nos dados de teste: $message';
  }

  @override
  String get settings_contentDeleted => 'Conteúdo eliminado';

  @override
  String get language_aiWarningTitle => 'Aviso de IA';

  @override
  String get language_aiDictionaryWarning =>
      'Dicionário gerado por IA. Pode conter erros. Revisão humana em curso — usa por tua conta e risco.';

  @override
  String get language_aiGeneratedTitle => 'Gerado por IA';

  @override
  String get language_aiGeneratedNote =>
      'Os baralhos destes idiomas foram gerados por IA e apenas em parte verificados por especialistas. Podes usá-los: são bons na sua maioria, mas ainda podem existir erros.';

  @override
  String get language_inDevelopmentTitle => 'Em desenvolvimento';

  @override
  String get savedTerms_title => 'Termos guardados';

  @override
  String get savedTerms_save => 'Guardar termo';

  @override
  String get savedTerms_remove => 'Remover dos guardados';

  @override
  String get savedTerms_emptyInfo =>
      'Um baralho pessoal. Os termos guardados durante a aprendizagem reúnem-se aqui e podem ser praticados à parte dos baralhos e níveis.';

  @override
  String get termCard_example => 'Exemplo:';

  @override
  String get termCard_variants => 'Variantes:';

  @override
  String get termCard_typePhrase => 'frase';

  @override
  String get termCard_typeInterrogative => 'interrogativo';

  @override
  String get termCard_typePronoun => 'pronome';

  @override
  String get termCard_typePreposition => 'preposição';

  @override
  String get termCard_typeConjunction => 'conjunção';

  @override
  String get termCard_typeNumeral => 'numeral';

  @override
  String get termCard_typeVerb => 'verbo';

  @override
  String get termCard_typeAdverb => 'advérbio';

  @override
  String get termCard_typeAdjective => 'adjetivo';

  @override
  String get termCard_typeNoun => 'substantivo';

  @override
  String get termCard_genderMasculine => 'masculino';

  @override
  String get termCard_genderFeminine => 'feminino';

  @override
  String get termCard_genderNeuter => 'neutro';

  @override
  String get termCard_aspectImperfective => 'imperfetivo';

  @override
  String get termCard_aspectPerfective => 'perfetivo';

  @override
  String get termCard_soundSemantics => 'Pronunciar';

  @override
  String get termCard_soundFailed => 'Pronúncia indisponível';
}
