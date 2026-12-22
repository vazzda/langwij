import 'dart:convert';

import 'package:flutter/services.dart';

import '../model/dictionary.dart';
import '../model/form_scheme.dart';
import '../model/lang_entry.dart';
import '../model/language_entry.dart';
import '../model/language_pack.dart';
import '../model/deck_meta.dart';
import '../model/part_of_speech.dart';
import '../model/vocabulary_deck_segment_meta.dart';

class DictionaryRepository {
  static const String _dictionaryPath = 'assets/data/dictionary.json';
  static const String _segmentsPath   = 'assets/data/segments.json';
  static const String _formSchemesPath = 'assets/data/form_schemes.json';
  static const String _translationsDir = 'assets/data/translations';

  static const String _metaJsonKey = 'meta';
  static const String _deckMetaJsonKey = 'decks';
  static const String _vocabularyDeckSegmentMetaJsonKey = 'segments';
  static const String _formSchemeLanguagesJsonKey = 'languages';

  /// The loads of this repository, each kept from the moment it begins.
  /// Callers that ask for the same thing while it is still being read share
  /// the one load, so every file is read and decoded once.
  Future<Dictionary>? _dictionaryLoad;
  Future<Map<String, dynamic>>? _formSchemeLanguagesJsonLoad;
  final Map<String, Future<LanguagePack>> _languagePackLoadByLangCode = {};

  Future<Dictionary> loadDictionary() {
    return _dictionaryLoad ??= _readDictionary();
  }

  Future<Dictionary> _readDictionary() async {
    return Dictionary.fromDictionaryAndSegmentsJson(
      dictionaryJson: await _loadJsonAsset(_dictionaryPath),
      segmentsJson: await _loadJsonAsset(_segmentsPath),
    );
  }

  /// Loads the pack of one language of plan.json: its translations, its
  /// names and its sets of forms.
  Future<LanguagePack> loadLanguagePack(LanguageEntry languageEntry) {
    return _languagePackLoadByLangCode[languageEntry.code] ??=
        _readLanguagePack(languageEntry);
  }

  Future<LanguagePack> _readLanguagePack(LanguageEntry languageEntry) async {
    final langCode = languageEntry.code;
    final dictionary = await loadDictionary();
    final translationDocument =
        await _loadJsonAsset('$_translationsDir/$langCode.json');
    final metaJson =
        translationDocument[_metaJsonKey] as Map<String, dynamic>? ?? const {};

    return LanguagePack(
      code: langCode,
      labelKey: languageEntry.labelKey,
      translations: _parseTranslationsByTermId(translationDocument),
      totalTerms: dictionary.terms.length,
      formSchemesByPos: await _loadFormSchemesByPos(langCode),
      deckMeta: _parseMetaEntriesById(
        metaJson,
        _deckMetaJsonKey,
        DeckMeta.fromJson,
      ),
      vocabularyDeckSegmentMeta: _parseMetaEntriesById(
        metaJson,
        _vocabularyDeckSegmentMetaJsonKey,
        VocabularyDeckSegmentMeta.fromJson,
      ),
      humanVerified: languageEntry.humanVerified,
    );
  }

  Future<List<LanguagePack>> loadPacks(Iterable<LanguageEntry> entries) async {
    final packs = <LanguagePack>[];
    for (final entry in entries) {
      packs.add(await loadLanguagePack(entry));
    }
    return packs;
  }

  /// The forms each type of word holds in one language, from the file of
  /// sets; none for a language the file does not name.
  Future<Map<PartOfSpeech, WordFormScheme>> _loadFormSchemesByPos(
    String langCode,
  ) async {
    final languagesJson = await (_formSchemeLanguagesJsonLoad ??=
        _readFormSchemeLanguagesJson());
    final languageJson = languagesJson[langCode] as Map<String, dynamic>?;
    if (languageJson == null) return const {};

    return WordFormScheme.schemesByPosFromJson(languageJson);
  }

  Future<Map<String, dynamic>> _readFormSchemeLanguagesJson() async {
    final formSchemesDocument = await _loadJsonAsset(_formSchemesPath);
    return formSchemesDocument[_formSchemeLanguagesJsonKey]
        as Map<String, dynamic>;
  }

  /// Reads and decodes one data file. The bundle does not keep the text of
  /// the file: what is built from it is kept by the loads of this
  /// repository.
  static Future<Map<String, dynamic>> _loadJsonAsset(String assetPath) async {
    final assetText = await rootBundle.loadString(assetPath, cache: false);
    return jsonDecode(assetText) as Map<String, dynamic>;
  }

  /// Every top-level entry of a translation file is a term translation,
  /// except the `meta` block.
  static Map<String, LangEntry> _parseTranslationsByTermId(
    Map<String, dynamic> translationDocument,
  ) {
    return {
      for (final documentEntry in translationDocument.entries)
        if (documentEntry.key != _metaJsonKey)
          documentEntry.key: LangEntry.fromJson(
            documentEntry.value as Map<String, dynamic>,
          ),
    };
  }

  /// Parses one block of the `meta` object (decks or segments) into
  /// entries keyed by the id they describe. A missing block gives no entries.
  static Map<String, MetaEntry> _parseMetaEntriesById<MetaEntry>(
    Map<String, dynamic> metaJson,
    String metaBlockJsonKey,
    MetaEntry Function(Map<String, dynamic> metaEntryJson) parseMetaEntry,
  ) {
    final metaBlockJson =
        metaJson[metaBlockJsonKey] as Map<String, dynamic>? ?? const {};
    return {
      for (final metaBlockEntry in metaBlockJson.entries)
        metaBlockEntry.key: parseMetaEntry(
          metaBlockEntry.value as Map<String, dynamic>,
        ),
    };
  }
}
