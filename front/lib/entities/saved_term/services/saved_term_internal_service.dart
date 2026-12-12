import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:langwij/shared/app/database/database.dart';
import '../repository/saved_term_repository.dart';

class SavedTermInternalService {
  static final savedTermRepository =
      FutureProvider<SavedTermRepository>((ref) async {
    final db = await ref.watch(DatabaseService.database.future);
    return SavedTermRepository(db: db);
  });

  static final revision = StateProvider<int>((_) => 0);
}
