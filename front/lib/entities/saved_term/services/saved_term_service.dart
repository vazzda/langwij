import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/entities/dictionary/@x/saved_term.dart';
import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/deck_icons/deck_icons.dart';
import 'saved_term_internal_service.dart';

/// The terms a learner saved to the deck of their own: a deck with no
/// limit of size, kept for each learned language apart. It holds terms
/// only; no progress is stored for it.
class SavedTermService {
  SavedTermService(this._ref);
  final Ref _ref;

  /// The id of the deck of saved terms. The dictionary holds no deck of
  /// this id, and nothing is stored under it.
  static const String _savedDeckId = 'saved_terms';

  static final instance = Provider((ref) => SavedTermService(ref));

  /// The terms saved in the language being learned, as a deck: the last
  /// saved first.
  static final savedDeck = FutureProvider<VocabDeckModel>((ref) async {
    ref.watch(SavedTermInternalService.revision);
    final langSettings = await ref.watch(ConfigService.languageSettings.future);
    final repo =
        await ref.watch(SavedTermInternalService.savedTermRepository.future);
    return VocabDeckModel(
      id: _savedDeckId,
      termIds: await repo.readTermIds(langSettings.targetLang),
      icon: DeckIcons.savedTermsIconName,
    );
  });

  /// Saves the term [termId] in the language being learned.
  Future<void> saveTerm(String termId) async {
    final langSettings = await _ref.read(ConfigService.languageSettings.future);
    final repo =
        await _ref.read(SavedTermInternalService.savedTermRepository.future);
    await repo.save(
      targetLang: langSettings.targetLang,
      termId: termId,
      savedAt: DateTime.now(),
    );
    _ref.read(SavedTermInternalService.revision.notifier).state++;
  }

  /// Removes the term [termId] from those saved in the language being
  /// learned.
  Future<void> removeTerm(String termId) async {
    final langSettings = await _ref.read(ConfigService.languageSettings.future);
    final repo =
        await _ref.read(SavedTermInternalService.savedTermRepository.future);
    await repo.remove(targetLang: langSettings.targetLang, termId: termId);
    _ref.read(SavedTermInternalService.revision.notifier).state++;
  }
}
