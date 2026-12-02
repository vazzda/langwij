import 'package:langwij/shared/app/config/config.dart';

import '../model/config_validation_error.dart';
import '../model/core_validation_ids.dart';

class ConfigValidationService {
  static const _allowedPos = {'verb', 'noun', 'adjective', 'adverb', 'pronoun', 'conjunction', 'preposition', 'numeral', 'phrase', 'interrogative'};

  static const String _levelsMetaBlockKey = 'levels';
  static const String _decksMetaBlockKey = 'decks';
  static const String _segmentsMetaBlockKey = 'segments';

  static CoreValidationIds validateCore({
    required Map<String, dynamic> planData,
    required Map<String, dynamic> dictionaryData,
    required Map<String, dynamic> levelsData,
  }) {
    final coreIds = _validateDictionaryAndLevels(dictionaryData, levelsData);
    _validatePlanStructure(planData, coreIds.levelIds, coreIds.termIds);
    return coreIds;
  }

  /// [formSchemesData] is the content of form_schemes.json; the forms of
  /// the entries are checked against it.
  static void validateTranslation(
    String langCode,
    Map<String, dynamic> data,
    CoreValidationIds coreIds,
    Map<String, dynamic> formSchemesData,
  ) {
    final formTypesByLanguage = _validateFormSchemes(formSchemesData);
    _validateTranslation(
      langCode,
      data,
      coreIds,
      LangGrammarProfiles.of(langCode),
      _formTypesOfLanguage(formTypesByLanguage, langCode),
    );
  }

  static void validateAll({
    required Map<String, dynamic> planData,
    required Map<String, dynamic> dictionaryData,
    required Map<String, dynamic> levelsData,
    required Map<String, dynamic> formSchemesData,
    required Map<String, Map<String, dynamic>> translationsByCode,
  }) {
    final coreIds = _validateDictionaryAndLevels(dictionaryData, levelsData);
    _validatePlanFull(
      planData,
      coreIds.levelIds,
      coreIds.termIds,
      translationsByCode.keys.toSet(),
    );
    final formTypesByLanguage = _validateFormSchemes(formSchemesData);
    for (final entry in translationsByCode.entries) {
      _validateTranslation(
        entry.key,
        entry.value,
        coreIds,
        LangGrammarProfiles.of(entry.key),
        _formTypesOfLanguage(formTypesByLanguage, entry.key),
      );
    }
  }

  static CoreValidationIds _validateDictionaryAndLevels(
    Map<String, dynamic> dictionaryData,
    Map<String, dynamic> levelsData,
  ) {
    final posByTermId = _validateDictionary(dictionaryData);
    final termIds = posByTermId.keys.toSet();
    final deckIds = _validateDecks(levelsData, termIds);
    final levelIds = _validateLevelsList(levelsData, deckIds);
    final segmentIds = _validateSegmentsList(levelsData, levelIds);
    return CoreValidationIds(
      termIds: termIds,
      posByTermId: posByTermId,
      deckIds: deckIds,
      levelIds: levelIds,
      segmentIds: segmentIds,
    );
  }

  /// Checks the terms of dictionary.json and gives the type of word of each
  /// by its id.
  static Map<String, String> _validateDictionary(Map<String, dynamic> data) {
    final termsRaw = data['terms'];
    if (termsRaw == null) {
      throw const ConfigValidationError(
        'dictionary.json: missing required key "terms"',
      );
    }
    if (termsRaw is! Map<String, dynamic>) {
      throw ConfigValidationError(
        'dictionary.json: "terms" must be an object, got ${termsRaw.runtimeType}',
      );
    }

    final posByTermId = <String, String>{};
    for (final entry in termsRaw.entries) {
      final id = entry.key;
      final value = entry.value;
      if (value is! Map<String, dynamic>) {
        throw ConfigValidationError(
          'dictionary.json: term "$id" must be an object',
        );
      }
      final pos = value['pos'];
      if (pos == null) {
        throw ConfigValidationError(
          'dictionary.json: term "$id" missing required field "pos"',
        );
      }
      if (pos is! String || !_allowedPos.contains(pos)) {
        throw ConfigValidationError(
          'dictionary.json: term "$id" has invalid pos "$pos". '
          'Allowed: ${_allowedPos.join(", ")}',
        );
      }
      posByTermId[id] = pos;
    }
    return posByTermId;
  }

  static Set<String> _validateDecks(
    Map<String, dynamic> data,
    Set<String> termIds,
  ) {
    final decksRaw = data['decks'];
    if (decksRaw == null) {
      throw const ConfigValidationError('levels.json: missing required key "decks"');
    }
    if (decksRaw is! List<dynamic>) {
      throw const ConfigValidationError('levels.json: "decks" must be an array');
    }

    final deckIds = <String>{};
    for (int i = 0; i < decksRaw.length; i++) {
      final deck = decksRaw[i];
      if (deck is! Map<String, dynamic>) {
        throw ConfigValidationError('levels.json: decks[$i] must be an object');
      }
      final id = deck['id'];
      if (id == null) {
        throw ConfigValidationError('levels.json: decks[$i] missing required field "id"');
      }
      if (id is! String) {
        throw ConfigValidationError('levels.json: decks[$i].id must be a string');
      }
      if (deckIds.contains(id)) {
        throw ConfigValidationError('levels.json: duplicate deck id "$id"');
      }
      final terms = deck['terms'];
      if (terms == null) {
        throw ConfigValidationError(
          'levels.json: deck "$id" missing required field "terms"',
        );
      }
      if (terms is! List<dynamic>) {
        throw ConfigValidationError(
          'levels.json: deck "$id".terms must be an array',
        );
      }
      for (int j = 0; j < terms.length; j++) {
        final termId = terms[j];
        if (termId is! String) {
          throw ConfigValidationError(
            'levels.json: deck "$id".terms[$j] must be a string',
          );
        }
        if (!termIds.contains(termId)) {
          throw ConfigValidationError(
            'levels.json: deck "$id".terms[$j] = "$termId" does not exist in dictionary.json',
          );
        }
      }
      deckIds.add(id);
    }
    return deckIds;
  }

  static Set<String> _validateLevelsList(
    Map<String, dynamic> data,
    Set<String> deckIds,
  ) {
    final levelsRaw = data['levels'];
    if (levelsRaw == null) {
      throw const ConfigValidationError('levels.json: missing required key "levels"');
    }
    if (levelsRaw is! List<dynamic>) {
      throw const ConfigValidationError('levels.json: "levels" must be an array');
    }

    final levelIds = <String>{};
    for (int i = 0; i < levelsRaw.length; i++) {
      final level = levelsRaw[i];
      if (level is! Map<String, dynamic>) {
        throw ConfigValidationError('levels.json: levels[$i] must be an object');
      }
      final id = level['id'];
      if (id == null) {
        throw ConfigValidationError('levels.json: levels[$i] missing required field "id"');
      }
      if (id is! String) {
        throw ConfigValidationError('levels.json: levels[$i].id must be a string');
      }
      if (levelIds.contains(id)) {
        throw ConfigValidationError('levels.json: duplicate level id "$id"');
      }
      final decks = level['decks'];
      if (decks == null) {
        throw ConfigValidationError(
          'levels.json: level "$id" missing required field "decks"',
        );
      }
      if (decks is! List<dynamic>) {
        throw ConfigValidationError('levels.json: level "$id".decks must be an array');
      }
      for (int j = 0; j < decks.length; j++) {
        final deckId = decks[j];
        if (deckId is! String) {
          throw ConfigValidationError(
            'levels.json: level "$id".decks[$j] must be a string',
          );
        }
        if (!deckIds.contains(deckId)) {
          throw ConfigValidationError(
            'levels.json: level "$id".decks[$j] = "$deckId" does not exist in decks',
          );
        }
      }
      levelIds.add(id);
    }
    return levelIds;
  }

  static Set<String> _validateSegmentsList(
    Map<String, dynamic> data,
    Set<String> levelIds,
  ) {
    final segmentsRaw = data['segments'];
    if (segmentsRaw == null) {
      throw const ConfigValidationError('levels.json: missing required key "segments"');
    }
    if (segmentsRaw is! List<dynamic>) {
      throw const ConfigValidationError('levels.json: "segments" must be an array');
    }

    final segmentIds = <String>{};
    final segmentIdByLevelId = <String, String>{};
    for (int i = 0; i < segmentsRaw.length; i++) {
      final segment = segmentsRaw[i];
      if (segment is! Map<String, dynamic>) {
        throw ConfigValidationError('levels.json: segments[$i] must be an object');
      }
      final id = segment['id'];
      if (id == null) {
        throw ConfigValidationError('levels.json: segments[$i] missing required field "id"');
      }
      if (id is! String) {
        throw ConfigValidationError('levels.json: segments[$i].id must be a string');
      }
      if (segmentIds.contains(id)) {
        throw ConfigValidationError('levels.json: duplicate segment id "$id"');
      }
      final levels = segment['levels'];
      if (levels == null) {
        throw ConfigValidationError(
          'levels.json: segment "$id" missing required field "levels"',
        );
      }
      if (levels is! List<dynamic>) {
        throw ConfigValidationError('levels.json: segment "$id".levels must be an array');
      }
      for (int j = 0; j < levels.length; j++) {
        final levelId = levels[j];
        if (levelId is! String) {
          throw ConfigValidationError(
            'levels.json: segment "$id".levels[$j] must be a string',
          );
        }
        if (!levelIds.contains(levelId)) {
          throw ConfigValidationError(
            'levels.json: segment "$id".levels[$j] = "$levelId" does not exist in levels',
          );
        }
        final segmentIdAlreadyListingLevel = segmentIdByLevelId[levelId];
        if (segmentIdAlreadyListingLevel != null) {
          throw ConfigValidationError(
            'levels.json: segment "$id".levels[$j] = "$levelId" is already listed '
            'in segment "$segmentIdAlreadyListingLevel"',
          );
        }
        segmentIdByLevelId[levelId] = id;
      }
      segmentIds.add(id);
    }
    return segmentIds;
  }

  static void _validatePlanStructure(
    Map<String, dynamic> data,
    Set<String> levelIds,
    Set<String> termIds,
  ) {
    final declaredCodes = _validatePlanLanguageEntries(data);
    _validatePlanPublicLanguages(data, declaredCodes);
    _validatePlanLanguageCardTerms(data, termIds);
    _validatePlanCourses(data, levelIds);
  }

  static void _validatePlanFull(
    Map<String, dynamic> data,
    Set<String> levelIds,
    Set<String> termIds,
    Set<String> loadedCodes,
  ) {
    final declaredCodes = _validatePlanLanguageEntries(data);
    for (final code in declaredCodes) {
      if (!loadedCodes.contains(code)) {
        throw ConfigValidationError(
          'plan.json: language "$code" declared but '
          'no translation file found at assets/data/translations/$code.json',
        );
      }
    }
    _validatePlanPublicLanguages(data, declaredCodes);
    _validatePlanLanguageCardTerms(data, termIds);
    _validatePlanCourses(data, levelIds);
  }

  static Set<String> _validatePlanLanguageEntries(Map<String, dynamic> data) {
    final langsRaw = data['languages'];
    if (langsRaw == null) {
      throw const ConfigValidationError('plan.json: missing required key "languages"');
    }
    if (langsRaw is! List<dynamic>) {
      throw const ConfigValidationError('plan.json: "languages" must be an array');
    }

    final declaredCodes = <String>{};
    for (int i = 0; i < langsRaw.length; i++) {
      final lang = langsRaw[i];
      if (lang is! Map<String, dynamic>) {
        throw ConfigValidationError('plan.json: languages[$i] must be an object');
      }
      final code = lang['code'];
      if (code == null) {
        throw ConfigValidationError(
          'plan.json: languages[$i] missing required field "code"',
        );
      }
      if (code is! String) {
        throw ConfigValidationError('plan.json: languages[$i].code must be a string');
      }
      final labelKey = lang['labelKey'];
      if (labelKey == null) {
        throw ConfigValidationError(
          'plan.json: languages[$i] (code="$code") missing required field "labelKey"',
        );
      }
      if (labelKey is! String) {
        throw ConfigValidationError(
          'plan.json: languages[$i].labelKey must be a string',
        );
      }
      final nativeNote = lang['nativeNote'];
      if (nativeNote != null && nativeNote is! String) {
        throw ConfigValidationError(
          'plan.json: languages[$i].nativeNote must be a string',
        );
      }
      final nativeNoteTitle = lang['nativeNoteTitle'];
      if (nativeNoteTitle != null && nativeNoteTitle is! String) {
        throw ConfigValidationError(
          'plan.json: languages[$i].nativeNoteTitle must be a string',
        );
      }
      if ((nativeNote == null) != (nativeNoteTitle == null)) {
        throw ConfigValidationError(
          'plan.json: languages[$i] must state "nativeNote" and '
          '"nativeNoteTitle" together',
        );
      }
      final aiGenerated = lang['aiGenerated'];
      if (aiGenerated != null && aiGenerated is! bool) {
        throw ConfigValidationError(
          'plan.json: languages[$i].aiGenerated must be a boolean',
        );
      }
      final humanVerified = lang['humanVerified'];
      if (humanVerified == null) {
        throw ConfigValidationError(
          'plan.json: languages[$i] (code="$code") missing required field "humanVerified"',
        );
      }
      if (humanVerified is! int) {
        throw ConfigValidationError(
          'plan.json: languages[$i].humanVerified must be an integer',
        );
      }
      if (humanVerified < 0 || humanVerified > 100) {
        throw ConfigValidationError(
          'plan.json: languages[$i].humanVerified must be 0–100, got $humanVerified',
        );
      }
      if (declaredCodes.contains(code)) {
        throw ConfigValidationError('plan.json: duplicate language code "$code"');
      }
      declaredCodes.add(code);
    }
    return declaredCodes;
  }

  static void _validatePlanPublicLanguages(
    Map<String, dynamic> data,
    Set<String> declaredCodes,
  ) {
    final publicLangs = data['public_languages'];
    if (publicLangs == null) {
      throw const ConfigValidationError(
        'plan.json: missing required key "public_languages"',
      );
    }
    if (publicLangs is! List<dynamic>) {
      throw const ConfigValidationError(
        'plan.json: "public_languages" must be an array',
      );
    }
    for (int i = 0; i < publicLangs.length; i++) {
      final code = publicLangs[i];
      if (code is! String) {
        throw ConfigValidationError('plan.json: public_languages[$i] must be a string');
      }
      if (!declaredCodes.contains(code)) {
        throw ConfigValidationError(
          'plan.json: public_languages[$i] = "$code" is not declared in "languages"',
        );
      }
    }
  }

  /// The terms whose words the card of a chosen language shows: each must be
  /// a term of dictionary.json, listed once.
  static void _validatePlanLanguageCardTerms(
    Map<String, dynamic> data,
    Set<String> termIds,
  ) {
    final cardTerms = data['language_card_terms'];
    if (cardTerms == null) {
      throw const ConfigValidationError(
        'plan.json: missing required key "language_card_terms"',
      );
    }
    if (cardTerms is! List<dynamic>) {
      throw const ConfigValidationError(
        'plan.json: "language_card_terms" must be an array',
      );
    }
    final listedTermIds = <String>{};
    for (int i = 0; i < cardTerms.length; i++) {
      final termId = cardTerms[i];
      if (termId is! String) {
        throw ConfigValidationError(
          'plan.json: language_card_terms[$i] must be a string',
        );
      }
      if (!termIds.contains(termId)) {
        throw ConfigValidationError(
          'plan.json: language_card_terms[$i] = "$termId" does not exist in dictionary.json',
        );
      }
      if (!listedTermIds.add(termId)) {
        throw ConfigValidationError(
          'plan.json: language_card_terms lists "$termId" twice',
        );
      }
    }
  }

  static void _validatePlanCourses(
    Map<String, dynamic> data,
    Set<String> levelIds,
  ) {
    final coursesRaw = data['courses'];
    if (coursesRaw == null) {
      throw const ConfigValidationError('plan.json: missing required key "courses"');
    }
    if (coursesRaw is! Map<String, dynamic>) {
      throw const ConfigValidationError('plan.json: "courses" must be an object');
    }
    for (final courseEntry in coursesRaw.entries) {
      final courseId = courseEntry.key;
      final course = courseEntry.value;
      if (course is! Map<String, dynamic>) {
        throw ConfigValidationError('plan.json: course "$courseId" must be an object');
      }
      final note = course['note'];
      if (note != null && note is! String) {
        throw ConfigValidationError(
          'plan.json: course "$courseId".note must be a string',
        );
      }
      final noteTitle = course['noteTitle'];
      if (noteTitle != null && noteTitle is! String) {
        throw ConfigValidationError(
          'plan.json: course "$courseId".noteTitle must be a string',
        );
      }
      if ((note == null) != (noteTitle == null)) {
        throw ConfigValidationError(
          'plan.json: course "$courseId" must state "note" and "noteTitle" '
          'together',
        );
      }
      final free = course['free'];
      if (free == null) {
        throw ConfigValidationError(
          'plan.json: course "$courseId" missing required key "free"',
        );
      }
      if (free is! List<dynamic>) {
        throw ConfigValidationError(
          'plan.json: course "$courseId".free must be an array',
        );
      }
      for (int i = 0; i < free.length; i++) {
        final levelId = free[i];
        if (levelId is! String) {
          throw ConfigValidationError(
            'plan.json: course "$courseId".free[$i] must be a string',
          );
        }
        if (!levelIds.contains(levelId)) {
          throw ConfigValidationError(
            'plan.json: course "$courseId".free[$i] = "$levelId" does not exist in levels.json',
          );
        }
      }
    }
  }

  static void _validateTranslation(
    String langCode,
    Map<String, dynamic> data,
    CoreValidationIds coreIds,
    LanguageGrammarProfile profile,
    Map<String, dynamic> formTypesByPos,
  ) {
    for (final entry in data.entries) {
      if (entry.key == 'meta') continue;
      final termId = entry.key;
      if (!coreIds.termIds.contains(termId)) {
        throw ConfigValidationError(
          'translations/$langCode.json: key "$termId" does not exist in dictionary.json',
        );
      }
      final value = entry.value;
      if (value is! Map<String, dynamic>) {
        throw ConfigValidationError(
          'translations/$langCode.json: entry "$termId" must be an object',
        );
      }
      _validateLangEntry(langCode, termId, value, profile);
      _validateFormsOfEntry(
        langCode,
        termId,
        value,
        formTypesByPos[coreIds.posByTermId[termId]] as Map<String, dynamic>?,
      );
    }

    final meta = data['meta'];
    if (meta == null) return;
    if (meta is! Map<String, dynamic>) {
      throw ConfigValidationError(
        'translations/$langCode.json: "meta" must be an object',
      );
    }
    _validateTranslationMeta(langCode, meta, coreIds);
  }

  static void _validateTranslationMeta(
    String langCode,
    Map<String, dynamic> meta,
    CoreValidationIds coreIds,
  ) {
    _validateTranslationMetaBlock(
      langCode,
      meta,
      metaBlockKey: _levelsMetaBlockKey,
      idsDeclaredInLevelsFile: coreIds.levelIds,
    );
    _validateTranslationMetaBlock(
      langCode,
      meta,
      metaBlockKey: _decksMetaBlockKey,
      idsDeclaredInLevelsFile: coreIds.deckIds,
    );
    _validateTranslationMetaBlock(
      langCode,
      meta,
      metaBlockKey: _segmentsMetaBlockKey,
      idsDeclaredInLevelsFile: coreIds.segmentIds,
    );
  }

  /// Checks one optional block of `meta` (levels, decks or segments): every
  /// key is an id declared in levels.json, every entry carries a name, and
  /// an entry's intro, where it has one, is a text.
  static void _validateTranslationMetaBlock(
    String langCode,
    Map<String, dynamic> meta, {
    required String metaBlockKey,
    required Set<String> idsDeclaredInLevelsFile,
  }) {
    final metaBlockRaw = meta[metaBlockKey];
    if (metaBlockRaw == null) return;
    if (metaBlockRaw is! Map<String, dynamic>) {
      throw ConfigValidationError(
        'translations/$langCode.json: meta.$metaBlockKey must be an object',
      );
    }
    for (final metaBlockEntry in metaBlockRaw.entries) {
      final describedId = metaBlockEntry.key;
      if (!idsDeclaredInLevelsFile.contains(describedId)) {
        throw ConfigValidationError(
          'translations/$langCode.json: meta.$metaBlockKey["$describedId"] does not exist in levels.json',
        );
      }
      final metaEntry = metaBlockEntry.value;
      if (metaEntry is! Map<String, dynamic>) {
        throw ConfigValidationError(
          'translations/$langCode.json: meta.$metaBlockKey["$describedId"] must be an object',
        );
      }
      if (metaEntry['name'] == null) {
        throw ConfigValidationError(
          'translations/$langCode.json: meta.$metaBlockKey["$describedId"] missing required field "name"',
        );
      }
      final intro = metaEntry['intro'];
      if (intro != null && intro is! String) {
        throw ConfigValidationError(
          'translations/$langCode.json: meta.$metaBlockKey["$describedId"].intro must be a string',
        );
      }
    }
  }

  /// The fields that hold the gender forms of an entry; the `default` field
  /// of such an entry names one of them.
  static const List<String> _genderFormKeys = ['m', 'f', 'n'];

  static void _validateLangEntry(
    String langCode,
    String termId,
    Map<String, dynamic> entry,
    LanguageGrammarProfile profile,
  ) {
    if (entry.containsKey('imperfective') || entry.containsKey('perfective')) {
      if (!entry.containsKey('imperfective')) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId" has "perfective" but missing "imperfective"',
        );
      }
      if (!entry.containsKey('perfective')) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId" has "imperfective" but missing "perfective"',
        );
      }
      if (entry['imperfective'] is! String) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId".imperfective must be a string',
        );
      }
      if (entry['perfective'] is! String) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId".perfective must be a string',
        );
      }
    } else if (entry.containsKey('m') || entry.containsKey('f') || entry.containsKey('n')) {
      if (!entry.containsKey('m')) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId" (gender forms) missing required field "m"',
        );
      }
      if (!entry.containsKey('f')) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId" (gender forms) missing required field "f"',
        );
      }
      if (profile.hasNeuter && !entry.containsKey('n')) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId" (gender forms) missing required field "n"',
        );
      }
      if (entry['m'] is! String) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId".m must be a string',
        );
      }
      if (entry['f'] is! String) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId".f must be a string',
        );
      }
      if (entry.containsKey('n') && entry['n'] is! String) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId".n must be a string',
        );
      }
      final defaultFormKey = entry['default'];
      final isDefaultOneOfTheEntryForms = defaultFormKey is String &&
          _genderFormKeys.contains(defaultFormKey) &&
          entry.containsKey(defaultFormKey);
      if (defaultFormKey != null && !isDefaultOneOfTheEntryForms) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId".default must name one of the forms the entry has',
        );
      }
    } else {
      if (!entry.containsKey('text')) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId" (simple) missing required field "text"',
        );
      }
      if (entry['text'] is! String) {
        throw ConfigValidationError(
          'translations/$langCode.json: "$termId".text must be a string',
        );
      }
    }
  }

  // ---------------------------------------------------------------------
  // The forms of words. form_schemes.json names, for each language and each
  // type of word, the groups of forms a word holds; an entry holds them
  // under its "forms" field. The same rules are kept by the tool that writes
  // the forms, tools/top1000/write-word-forms.js.

  static const String _formSchemesFileName = 'form_schemes.json';
  static const String _formsKey = 'forms';
  static const String _schemeLanguagesKey = 'languages';
  static const String _schemeKeyFormsKey = 'keyForms';
  static const String _schemeWordPrefixLeftOutKey = 'wordPrefixLeftOut';
  static const String _schemeGroupsKey = 'groups';
  static const String _schemeGroupNameKey = 'group';
  static const String _schemeSlotsKey = 'slots';
  static const String _schemeSlotOfWordKey = 'slotOfWord';
  static const String _schemeGroupSlotSeparator = '.';
  static const List<String> _aspectPairKeys = ['imperfective', 'perfective'];
  static const int _minShapesOfOneForm = 2;

  /// The short line is the word and its key forms, three texts at most.
  static const int _maxKeyFormCount = 2;

  /// The names a group of forms may bear; the app's FormGroupName holds the
  /// same.
  static const _allowedFormGroupNames = {
    'plural',
    'past',
    'participle',
    'object',
    'cases',
    'present',
    'short',
    'variant',
    'genitive',
    'stressed',
  };

  /// The names a slot of a row may bear; the app's FormSlotName holds the
  /// same.
  static const _allowedFormSlotNames = {
    'nom',
    'gen',
    'dat',
    'acc',
    'voc',
    'ins',
    'loc',
    'prep',
    'sg1',
    'sg2',
    'sg3',
    'pl1',
    'pl2',
    'pl3',
  };

  /// Checks the layout of form_schemes.json and gives its languages: for
  /// each language code, the types of word that hold forms.
  static Map<String, dynamic> _validateFormSchemes(Map<String, dynamic> data) {
    final languages = data[_schemeLanguagesKey];
    if (languages is! Map<String, dynamic>) {
      throw const ConfigValidationError(
        '$_formSchemesFileName: missing required object "$_schemeLanguagesKey"',
      );
    }
    for (final languageEntry in languages.entries) {
      final types = languageEntry.value;
      if (types is! Map<String, dynamic>) {
        throw ConfigValidationError(
          '$_formSchemesFileName: "${languageEntry.key}" must be an object',
        );
      }
      for (final typeEntry in types.entries) {
        _validateFormType(
          '$_formSchemesFileName: ${languageEntry.key} ${typeEntry.key}',
          typeEntry.key,
          typeEntry.value,
        );
      }
    }
    return languages;
  }

  static void _validateFormType(String place, String pos, Object? type) {
    if (!_allowedPos.contains(pos)) {
      throw ConfigValidationError('$place: "$pos" is not a type of word');
    }
    if (type is! Map<String, dynamic>) {
      throw ConfigValidationError('$place must be an object');
    }
    final wordPrefixLeftOut = type[_schemeWordPrefixLeftOutKey];
    if (wordPrefixLeftOut != null && wordPrefixLeftOut is! String) {
      throw ConfigValidationError(
        '$place: "$_schemeWordPrefixLeftOutKey" must be a text',
      );
    }
    final groups = type[_schemeGroupsKey];
    if (groups is! List<dynamic> || groups.isEmpty) {
      throw ConfigValidationError('$place lists no groups');
    }

    final slotsByGroupName = <String, List<dynamic>?>{};
    for (final group in groups) {
      if (group is! Map<String, dynamic>) {
        throw ConfigValidationError('$place: a group must be an object');
      }
      final groupName = group[_schemeGroupNameKey];
      if (groupName is! String || !_allowedFormGroupNames.contains(groupName)) {
        throw ConfigValidationError(
          '$place holds a group with an unknown name "$groupName". '
          'Allowed: ${_allowedFormGroupNames.join(", ")}',
        );
      }
      final slots = group[_schemeSlotsKey];
      final areSlotsNames = slots is List<dynamic> &&
          slots.isNotEmpty &&
          slots.every(_allowedFormSlotNames.contains);
      if (slots != null && !areSlotsNames) {
        throw ConfigValidationError(
          '$place $groupName: the slots are not a list of known names. '
          'Allowed: ${_allowedFormSlotNames.join(", ")}',
        );
      }
      final slotOfWord = group[_schemeSlotOfWordKey];
      if (slotOfWord != null && !(slots as List<dynamic>? ?? const []).contains(slotOfWord)) {
        throw ConfigValidationError(
          '$place $groupName: "$slotOfWord" is not one of its slots',
        );
      }
      slotsByGroupName[groupName] = slots as List<dynamic>?;
    }

    _validateKeyForms(place, type[_schemeKeyFormsKey], slotsByGroupName);
  }

  /// The key forms of a type: a list of at most [_maxKeyFormCount] forms of
  /// the type's own groups, each named by its group, or by group and slot
  /// for a form of a row.
  static void _validateKeyForms(
    String place,
    Object? keyForms,
    Map<String, List<dynamic>?> slotsByGroupName,
  ) {
    if (keyForms is! List<dynamic> || keyForms.length > _maxKeyFormCount) {
      throw ConfigValidationError(
        '$place: "$_schemeKeyFormsKey" must be a list of '
        'at most $_maxKeyFormCount forms',
      );
    }
    for (final keyForm in keyForms) {
      if (keyForm is! String) {
        throw ConfigValidationError(
          '$place: a key form must be a text',
        );
      }
      final nameParts = keyForm.split(_schemeGroupSlotSeparator);
      final groupName = nameParts.first;
      final slotName = nameParts.length > 1 ? nameParts[1] : null;
      final slots = slotsByGroupName[groupName];
      final namesFormOfGroup = nameParts.length <= 2 &&
          slotsByGroupName.containsKey(groupName) &&
          (slots == null ? slotName == null : slots.contains(slotName));
      if (!namesFormOfGroup) {
        throw ConfigValidationError(
          '$place: the key form "$keyForm" names no form of the type',
        );
      }
    }
  }

  /// The types of word of one language that hold forms; none for a language
  /// the file of sets does not name.
  static Map<String, dynamic> _formTypesOfLanguage(
    Map<String, dynamic> formTypesByLanguage,
    String langCode,
  ) {
    return formTypesByLanguage[langCode] as Map<String, dynamic>? ?? const {};
  }

  /// Checks the forms an entry holds against the set of its type. An entry
  /// without the field is not collected yet and passes; null says the word
  /// has no forms.
  static void _validateFormsOfEntry(
    String langCode,
    String termId,
    Map<String, dynamic> entry,
    Map<String, dynamic>? formType,
  ) {
    if (!entry.containsKey(_formsKey)) return;
    final place = 'translations/$langCode.json: "$termId".$_formsKey';
    if (_genderFormKeys.any(entry.containsKey)) {
      throw ConfigValidationError(
        '$place: a word stored with its gender forms holds no others',
      );
    }
    if (formType == null) {
      throw ConfigValidationError(
        '$place: words of this type hold no forms in this language',
      );
    }
    final forms = entry[_formsKey];
    if (forms == null) return;
    final groups =
        (formType[_schemeGroupsKey] as List<dynamic>).cast<Map<String, dynamic>>();

    final isAspectPair = _aspectPairKeys.any(entry.containsKey);
    if (!isAspectPair) {
      _validateFormGroups(place, forms, groups, entry['text'] as String);
      return;
    }
    if (forms is! Map<String, dynamic>) {
      throw ConfigValidationError(
        '$place must hold the two verbs of the pair',
      );
    }
    _validateExactKeys(place, forms, _aspectPairKeys);
    if (_aspectPairKeys.every((verbKey) => forms[verbKey] == null)) {
      throw ConfigValidationError(
        '$place holds no form at all; it must be null',
      );
    }
    for (final verbKey in _aspectPairKeys) {
      if (forms[verbKey] == null) continue;
      _validateFormGroups(
        '$place.$verbKey',
        forms[verbKey],
        groups,
        entry[verbKey] as String,
      );
    }
  }

  /// Checks the forms of one word against the groups of its set: every group
  /// stands there, a group with slots as an object of all its slots or as
  /// null, and at least one form is filled.
  static void _validateFormGroups(
    String place,
    Object? forms,
    List<Map<String, dynamic>> groups,
    String word,
  ) {
    if (forms is! Map<String, dynamic>) {
      throw ConfigValidationError('$place must be an object of groups');
    }
    _validateExactKeys(
      place,
      forms,
      [for (final group in groups) group[_schemeGroupNameKey] as String],
    );

    var filledFormCount = 0;
    for (final group in groups) {
      final groupName = group[_schemeGroupNameKey] as String;
      final groupPlace = '$place.$groupName';
      final slots = (group[_schemeSlotsKey] as List<dynamic>?)?.cast<String>();
      final held = forms[groupName];
      if (slots == null) {
        _validateForm(groupPlace, held);
        if (held != null) filledFormCount += 1;
        continue;
      }
      if (held == null) continue;
      if (held is! Map<String, dynamic>) {
        throw ConfigValidationError(
          '$groupPlace must be an object of its slots or null',
        );
      }
      _validateExactKeys(groupPlace, held, slots);
      for (final slot in slots) {
        _validateForm('$groupPlace.$slot', held[slot]);
        if (held[slot] != null) filledFormCount += 1;
      }
      if (slots.every((slot) => held[slot] == null)) {
        throw ConfigValidationError(
          '$groupPlace holds nothing; it must be null',
        );
      }
      final slotOfWord = group[_schemeSlotOfWordKey] as String?;
      if (slotOfWord != null && !_holdsFormText(held[slotOfWord], word)) {
        throw ConfigValidationError(
          '$groupPlace.$slotOfWord must repeat the word itself, "$word"',
        );
      }
    }
    if (filledFormCount == 0) {
      throw ConfigValidationError(
        '$place holds no form at all; it must be null',
      );
    }
  }

  /// A form is a text, a list of two or more different texts, or null.
  static void _validateForm(String place, Object? form) {
    if (form == null) return;
    if (form is String) {
      if (form.trim().isEmpty) {
        throw ConfigValidationError('$place must not be an empty text');
      }
      return;
    }
    final isListOfShapes = form is List<dynamic> &&
        form.length >= _minShapesOfOneForm &&
        form.every((shape) => shape is String && shape.trim().isNotEmpty) &&
        form.toSet().length == form.length;
    if (!isListOfShapes) {
      throw ConfigValidationError(
        '$place must be a text, a list of two or more different texts, or null',
      );
    }
  }

  static bool _holdsFormText(Object? form, String text) {
    return form is List<dynamic> ? form.contains(text) : form == text;
  }

  static void _validateExactKeys(
    String place,
    Map<String, dynamic> holder,
    List<String> expectedKeys,
  ) {
    final unknownKeys =
        holder.keys.where((key) => !expectedKeys.contains(key)).toList();
    if (unknownKeys.isNotEmpty) {
      throw ConfigValidationError(
        '$place holds the unknown ${unknownKeys.join(", ")}',
      );
    }
    final lackingKeys =
        expectedKeys.where((key) => !holder.containsKey(key)).toList();
    if (lackingKeys.isNotEmpty) {
      throw ConfigValidationError('$place lacks ${lackingKeys.join(", ")}');
    }
  }
}
