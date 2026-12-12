import 'package:sqflite/sqflite.dart';

import 'package:langwij/shared/app/database/database.dart';

/// The saved_term table: the terms a learner saved to the deck of their
/// own, for each learned language apart, with the time each was saved at.
class SavedTermRepository {
  SavedTermRepository({required Database db}) : _db = db;

  final Database _db;

  /// The ids of the terms saved in [targetLang], the last saved first.
  Future<List<String>> readTermIds(String targetLang) async {
    final rows = await _db.query(
      DbSchema.tableSavedTerm,
      columns: [DbSchema.colTermId],
      where: '${DbSchema.colTargetLang} = ?',
      whereArgs: [targetLang],
      orderBy: '${DbSchema.colSavedAt} DESC, ${DbSchema.colTermId} ASC',
    );
    return [for (final row in rows) row[DbSchema.colTermId] as String];
  }

  /// Saves the term [termId] in [targetLang]. A term saved already stays as
  /// it is, with the time it was first saved at.
  Future<void> save({
    required String targetLang,
    required String termId,
    required DateTime savedAt,
  }) async {
    await _db.insert(
      DbSchema.tableSavedTerm,
      {
        DbSchema.colTargetLang: targetLang,
        DbSchema.colTermId: termId,
        DbSchema.colSavedAt: savedAt.millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  /// Removes the term [termId] from those saved in [targetLang].
  Future<void> remove({
    required String targetLang,
    required String termId,
  }) async {
    await _db.delete(
      DbSchema.tableSavedTerm,
      where: '${DbSchema.colTargetLang} = ? AND ${DbSchema.colTermId} = ?',
      whereArgs: [targetLang, termId],
    );
  }
}
