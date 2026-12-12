import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'package:langwij/shared/app/config/config.dart';
import 'package:langwij/shared/app/database/database.dart';

const _databaseName = 'langwij.db';
const _databaseVersion = 9;

/// The last version whose database has no table of saved terms and holds
/// every other table as it is wanted now.
const _lastVersionWithoutSavedTerms = 8;

class DatabaseService {
  DatabaseService._();

  static Database? _preloaded;

  static void preload(Database db) => _preloaded = db;

  static final database = FutureProvider<Database>((ref) async {
    if (_preloaded != null) return _preloaded!;
    return _initDatabase();
  });

  static Future<Database> openEagerly() async {
    if (_preloaded != null) return _preloaded!;
    final db = await _initDatabase();
    _preloaded = db;
    return db;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbSchema.tableDailyActivity} (
        ${DbSchema.colDate} TEXT NOT NULL,
        ${DbSchema.colTargetLang} TEXT NOT NULL,
        ${DbSchema.colCorrect} INTEGER NOT NULL DEFAULT 0,
        ${DbSchema.colWrong} INTEGER NOT NULL DEFAULT 0,
        ${DbSchema.colWordIds} TEXT NOT NULL DEFAULT '[]',
        PRIMARY KEY (${DbSchema.colDate}, ${DbSchema.colTargetLang})
      )
    ''');
    await db.execute('''
      CREATE TABLE ${DbSchema.tableDeckProgress} (
        ${DbSchema.colTargetLang} TEXT NOT NULL,
        ${DbSchema.colDeckId} TEXT NOT NULL,
        ${DbSchema.colProgress} REAL NOT NULL DEFAULT 0,
        ${DbSchema.colLastRoundDate} TEXT,
        ${DbSchema.colPractice} REAL NOT NULL DEFAULT 0,
        ${DbSchema.colMastery} INTEGER NOT NULL DEFAULT 0,
        ${DbSchema.colLastPracticeDate} TEXT,
        PRIMARY KEY (${DbSchema.colTargetLang}, ${DbSchema.colDeckId})
      )
    ''');
    await db.execute('''
      CREATE TABLE ${DbSchema.tableTermCoverage} (
        ${DbSchema.colTargetLang} TEXT NOT NULL,
        ${DbSchema.colDeckId} TEXT NOT NULL,
        ${DbSchema.colTermId} TEXT NOT NULL,
        ${DbSchema.colCoverage} INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (${DbSchema.colTargetLang}, ${DbSchema.colDeckId}, ${DbSchema.colTermId})
      )
    ''');
    await db.execute('''
      CREATE TABLE ${DbSchema.tableLanguageStats} (
        ${DbSchema.colTargetLang} TEXT PRIMARY KEY,
        ${DbSchema.colTermsTouchedIds} TEXT NOT NULL DEFAULT '[]'
      )
    ''');
    await db.execute('''
      CREATE TABLE ${DbSchema.tableAppSettings} (
        ${DbSchema.colKey} TEXT PRIMARY KEY,
        ${DbSchema.colValue} TEXT NOT NULL
      )
    ''');
    await db.insert(DbSchema.tableAppSettings, {
      DbSchema.colKey: DbSchema.colTargetLang,
      DbSchema.colValue: LangCodes.serbian,
    });
    await db.insert(DbSchema.tableAppSettings, {
      DbSchema.colKey: DbSchema.colNativeLang,
      DbSchema.colValue: LangCodes.english,
    });
    await _createSavedTermTable(db);
  }

  /// Creates the table of the terms a learner saved to the deck of their
  /// own, for each learned language apart, with the time each was saved at.
  /// A table that is there already is left as it is: an older build run
  /// over this database sets its version back and keeps the table.
  static Future<void> _createSavedTermTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ${DbSchema.tableSavedTerm} (
        ${DbSchema.colTargetLang} TEXT NOT NULL,
        ${DbSchema.colTermId} TEXT NOT NULL,
        ${DbSchema.colSavedAt} INTEGER NOT NULL,
        PRIMARY KEY (${DbSchema.colTargetLang}, ${DbSchema.colTermId})
      )
    ''');
  }

  /// Brings an older database up to this version. One of the last version
  /// without saved terms gets that one table added, and nothing stored in
  /// it is touched. An older one is dropped whole and made anew.
  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion == _lastVersionWithoutSavedTerms) {
      await _createSavedTermTable(db);
      return;
    }

    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' "
      "AND name NOT LIKE 'sqlite_%' AND name != 'android_metadata'",
    );
    for (final table in tables) {
      await db.execute('DROP TABLE IF EXISTS ${table['name']}');
    }
    await _onCreate(db, newVersion);
  }

  static Future<void> close() async {
    await _preloaded?.close();
    _preloaded = null;
  }

  static Future<void> deleteAllData() async {
    await close();
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _databaseName);
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
