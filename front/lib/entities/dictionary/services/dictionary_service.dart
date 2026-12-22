import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/dev_section/dev_section.dart';
import '../model/dictionary.dart';
import '../model/language_entry.dart';
import '../model/language_pack.dart';
import '../model/plan_note.dart';
import '../model/vocabulary_deck_segment_tier.dart';
import 'dictionary_internal_service.dart';

class DictionaryService {
  static final dictionary = FutureProvider<Dictionary>((ref) async {
    final repo = ref.watch(DictionaryInternalService.dictionaryRepository);
    return repo.loadDictionary();
  });

  static const String _targetLanguageRoleName = 'Target';
  static const String _nativeLanguageRoleName = 'Native';

  static final targetPack = FutureProvider<LanguagePack>((ref) async {
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    return _loadLanguagePackForLanguageCode(
      ref,
      langSettings.targetLang,
      languageRoleName: _targetLanguageRoleName,
    );
  });

  static final nativePack = FutureProvider<LanguagePack>((ref) async {
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    return _loadLanguagePackForLanguageCode(
      ref,
      langSettings.nativeLang,
      languageRoleName: _nativeLanguageRoleName,
    );
  });

  static Future<LanguagePack> _loadLanguagePackForLanguageCode(
    Ref ref,
    String languageCode, {
    required String languageRoleName,
  }) async {
    final repo = ref.watch(DictionaryInternalService.dictionaryRepository);
    final languages = await ref.watch(DictionaryInternalService.planLanguages.future);
    final entry = languages.firstWhere(
      (l) => l.code == languageCode,
      orElse: () => throw StateError(
        '$languageRoleName language "$languageCode" not found in plan.json',
      ),
    );
    return repo.loadLanguagePack(entry);
  }

  /// The languages of plan.json that the app lists: the public ones, and
  /// every language while developer mode is on. They carry what the plan
  /// states about each language and need no language file to be read.
  static final listedLanguageEntries =
      FutureProvider<List<LanguageEntry>>((ref) async {
    final isDevMode = ref.watch(DevSectionService.enabled);
    final languages = await ref.watch(DictionaryInternalService.planLanguages.future);
    return isDevMode
        ? languages
        : languages.where((language) => language.isPublic).toList();
  });

  /// The packs of the languages of plan.json that are not public yet. The
  /// developer section reads them; nothing else has a use for the whole
  /// pack of a language that is not one of the two chosen.
  static final languagePacksInDevelopment =
      FutureProvider<List<LanguagePack>>((ref) async {
    final repo = ref.watch(DictionaryInternalService.dictionaryRepository);
    final languages = await ref.watch(DictionaryInternalService.planLanguages.future);
    return repo.loadPacks(languages.where((language) => !language.isPublic));
  });

  /// The tier of every vocabulary deck segment, the Specialized one among
  /// them, in the course of the chosen languages, by the segment's id.
  static final vocabularyDeckSegmentTiers =
      FutureProvider<Map<String, VocabularyDeckSegmentTier>>((ref) async {
    final repo = ref.watch(DictionaryInternalService.planRepository);
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    final dict = await ref.watch(dictionary.future);
    final courseId = '${langSettings.targetLang}→${langSettings.nativeLang}';
    final segmentIds = [
      for (final segment in dict.vocabularyDeckSegments) segment.id,
      dict.specializedDeckSegment.id,
    ];
    return repo.getTiers(courseId, segmentIds);
  });

  /// The name of the Specialized deck segment in the language the learner
  /// speaks; none where that language gives the segment no name.
  static final nameOfSpecializedDeckSegment =
      FutureProvider<String?>((ref) async {
    final dict = await ref.watch(dictionary.future);
    final nativeLanguagePack = await ref.watch(nativePack.future);
    return nativeLanguagePack
        .vocabularyDeckSegmentMeta[dict.specializedDeckSegment.id]
        ?.name;
  });

  /// The ids of the terms whose words the card of a chosen language shows,
  /// in the order they are shown.
  static final languageCardTermIds = FutureProvider<List<String>>((ref) async {
    final repo = ref.watch(DictionaryInternalService.planRepository);
    return repo.getLanguageCardTermIds();
  });

  static final courseNote = FutureProvider<PlanNote?>((ref) async {
    final repo = ref.watch(DictionaryInternalService.planRepository);
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    final courseId = '${langSettings.targetLang}→${langSettings.nativeLang}';
    return repo.getCourseNote(courseId);
  });
}
