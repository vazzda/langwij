import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/dev_section/dev_section.dart';
import '../model/dictionary.dart';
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
    final publicCodes = await ref.watch(DictionaryInternalService.publicLanguageCodes.future);
    final languages = await ref.watch(DictionaryInternalService.planLanguages.future);
    final entry = languages.firstWhere(
      (l) => l.code == languageCode,
      orElse: () => throw StateError(
        '$languageRoleName language "$languageCode" not found in plan.json',
      ),
    );
    return repo.loadLanguagePack(
      entry,
      isPublic: publicCodes.contains(entry.code),
    );
  }

  static final allPacks = FutureProvider<List<LanguagePack>>((ref) async {
    final repo = ref.watch(DictionaryInternalService.dictionaryRepository);
    final isDevMode = ref.watch(DevSectionService.enabled);
    final publicCodes = await ref.watch(DictionaryInternalService.publicLanguageCodes.future);
    final languages = await ref.watch(DictionaryInternalService.planLanguages.future);
    final entriesToLoad = isDevMode
        ? languages
        : languages.where((l) => publicCodes.contains(l.code)).toList();
    return repo.loadPacks(entriesToLoad, publicCodes);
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
