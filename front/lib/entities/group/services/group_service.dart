import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/shared/app/config/config.dart';
import '../model/group_model.dart';
import '../model/language_drill_catalog.dart';
import '../model/test_result.dart';
import 'group_internal_service.dart';

class GroupService {
  GroupService(this._ref);
  final Ref _ref;

  static final instance = Provider((ref) => GroupService(ref));

  /// The drills of the language being learned: its drill groups and the
  /// segments its tools require; the empty catalog for a language that has
  /// no drills. They are read anew when the learned language changes, and
  /// at no other change of the settings.
  static final drillCatalog = FutureProvider<LanguageDrillCatalog>((ref) async {
    final targetLang = await ref.watch(
      ConfigService.languageSettings.selectAsync(
        (languageSettings) => languageSettings.targetLang,
      ),
    );
    final repo = ref.watch(GroupInternalService.groupRepository);
    return repo.loadDrillCatalog(targetLang);
  });

  static final testResults = FutureProvider<Map<String, TestResult>>((ref) async {
    ref.watch(GroupInternalService.revision);
    final repo = await ref.watch(GroupInternalService.testResultRepository.future);
    return repo.getAllResults();
  });

  Future<void> saveTestResult(String groupId, int percentage) async {
    final repo = await _ref.read(GroupInternalService.testResultRepository.future);
    await repo.saveResult(groupId, percentage);
    _ref.read(GroupInternalService.revision.notifier).state++;
  }

  static List<GroupModel> nounGroups(List<GroupModel> all) =>
      all.where((g) => g.category == GroupCategory.noun).toList();

  static List<GroupModel> adjectiveGroups(List<GroupModel> all) =>
      all.where((g) => g.category == GroupCategory.adjective).toList();

  static String groupPreviewText(GroupModel group) {
    const maxPreview = 5;
    if (group.type == GroupType.words) {
      final n = group.cards.length.clamp(0, maxPreview);
      if (n == 0) return '';
      final words = group.cards
          .take(n)
          .map((c) => c.targetText)
          .toList();
      final joined = words.join(', ');
      return group.cards.length > maxPreview ? '$joined …' : joined;
    } else {
      final verbCount = wordCount(group);
      final n = verbCount.clamp(0, maxPreview);
      if (n == 0) return '';
      final words = <String>[];
      for (var i = 0; i < n; i++) {
        final idx = i * 6;
        if (idx < group.cards.length) {
          words.add(group.cards[idx].targetText);
        }
      }
      final joined = words.join(', ');
      return verbCount > maxPreview ? '$joined …' : joined;
    }
  }
}
