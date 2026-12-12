import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'package:langwij/shared/app/database/database.dart';
import '../model/app_settings.dart';

class AppSettingsRepository {
  AppSettingsRepository({required Database db}) : _db = db;

  final Database _db;

  /// The stored settings; a setting never stored keeps its default.
  Future<AppSettings> getSettings() async {
    const defaultSettings = AppSettings();
    return AppSettings(
      skipsCorrectAnswerCard: await _readStoredBoolForKey(
            DbSchema.appSettingsKeySkipsCorrectAnswerCard,
          ) ??
          defaultSettings.skipsCorrectAnswerCard,
      asksPerfectiveVerbOfPair: await _readStoredBoolForKey(
            DbSchema.appSettingsKeyAsksPerfectiveVerbOfPair,
          ) ??
          defaultSettings.asksPerfectiveVerbOfPair,
    );
  }

  /// Each setting is saved alone, under its own key, so saving one leaves
  /// the others as they are stored.
  Future<void> saveSkipsCorrectAnswerCard(bool skipsCorrectAnswerCard) async {
    await _writeStoredValueForKey(
      DbSchema.appSettingsKeySkipsCorrectAnswerCard,
      jsonEncode(skipsCorrectAnswerCard),
    );
  }

  Future<void> saveAsksPerfectiveVerbOfPair(
    bool asksPerfectiveVerbOfPair,
  ) async {
    await _writeStoredValueForKey(
      DbSchema.appSettingsKeyAsksPerfectiveVerbOfPair,
      jsonEncode(asksPerfectiveVerbOfPair),
    );
  }

  Future<Map<String, bool>> getLevelFoldOverrides(String targetLang) async {
    final storedValue = await _readStoredValueForKey(
      _levelFoldOverridesKeyForTargetLanguage(targetLang),
    );
    if (storedValue == null) return {};
    final decoded = jsonDecode(storedValue) as Map<String, dynamic>;
    return decoded.map(
      (levelId, isExpanded) => MapEntry(levelId, isExpanded as bool),
    );
  }

  Future<void> setLevelFoldOverride(
    String targetLang,
    String levelId,
    bool isExpanded,
  ) async {
    final current = await getLevelFoldOverrides(targetLang);
    current[levelId] = isExpanded;
    await _writeStoredValueForKey(
      _levelFoldOverridesKeyForTargetLanguage(targetLang),
      jsonEncode(current),
    );
  }

  static String _levelFoldOverridesKeyForTargetLanguage(String targetLang) =>
      DbSchema.appSettingsKeyLevelFoldOverridesPrefix + targetLang;

  /// The yes or no stored under [key]; null when nothing is stored there.
  Future<bool?> _readStoredBoolForKey(String key) async {
    final storedValue = await _readStoredValueForKey(key);
    return storedValue == null ? null : jsonDecode(storedValue) as bool;
  }

  Future<String?> _readStoredValueForKey(String key) async {
    final rows = await _db.query(
      DbSchema.tableAppSettings,
      where: '${DbSchema.colKey} = ?',
      whereArgs: [key],
    );
    if (rows.isEmpty) return null;
    return rows.first[DbSchema.colValue] as String;
  }

  Future<void> _writeStoredValueForKey(String key, String value) async {
    await _db.insert(
      DbSchema.tableAppSettings,
      {DbSchema.colKey: key, DbSchema.colValue: value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
