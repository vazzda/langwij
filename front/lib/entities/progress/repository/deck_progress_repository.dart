import 'dart:math' as math;

import 'package:sqflite/sqflite.dart';

import 'package:langwij/shared/app/database/database.dart';
import '../model/card_result.dart';
import '../model/deck_progress.dart';
import '../model/progress_calculator.dart';
import '../model/progress_constants.dart';
import '../model/quiz_mode.dart';

/// The stored progress: the record of each deck (its practice, its finished
/// practices, its dates) and the studied value of each term.
///
/// The studied share of a vocabulary deck is not stored. It follows from
/// the studied values of the deck's terms and is worked out by the progress
/// service. The share stored with a record is that of a drill of the tools,
/// which has no terms.
class DeckProgressRepository {
  DeckProgressRepository({required Database db}) : _db = db;

  final Database _db;

  Future<DeckProgress> getProgress(String targetLang, String deckId) async {
    final rows = await _db.query(
      DbSchema.tableDeckProgress,
      where: '${DbSchema.colTargetLang} = ? AND ${DbSchema.colDeckId} = ?',
      whereArgs: [targetLang, deckId],
    );

    if (rows.isEmpty) return DeckProgress(deckId: deckId);

    return _progressFromRow(rows.first, deckId);
  }

  /// The stored record of every deck of the language, by deck id, with the
  /// share stored with it.
  Future<Map<String, DeckProgress>> getAllProgress(String targetLang) async {
    final rows = await _db.query(
      DbSchema.tableDeckProgress,
      where: '${DbSchema.colTargetLang} = ?',
      whereArgs: [targetLang],
    );
    final results = <String, DeckProgress>{};

    for (final row in rows) {
      final deckId = row[DbSchema.colDeckId] as String;
      results[deckId] = _progressFromRow(row, deckId);
    }
    return results;
  }

  DeckProgress _progressFromRow(
    Map<String, Object?> row,
    String deckId,
  ) {
    final practice = (row[DbSchema.colPractice] as num).toDouble();
    final mastery = (row[DbSchema.colMastery] as num).toInt();
    final lastPracticeDateStr = row[DbSchema.colLastPracticeDate] as String?;
    final lastPracticeDate =
        lastPracticeDateStr != null ? DateTime.parse(lastPracticeDateStr) : null;

    final decayedPractice = ProgressCalculator.applyPracticeDecay(
      practice: practice,
      lastPracticeDate: lastPracticeDate,
    );

    return DeckProgress(
      deckId: deckId,
      progress: (row[DbSchema.colProgress] as num).toDouble(),
      lastRoundDate: row[DbSchema.colLastRoundDate] != null
          ? DateTime.parse(row[DbSchema.colLastRoundDate] as String)
          : null,
      practice: decayedPractice,
      mastery: mastery,
      lastPracticeDate: lastPracticeDate,
    );
  }

  /// Records what one deck took part in of a vocabulary round.
  ///
  /// [cardResults] are the terms of this deck that the round asked. While
  /// the deck is being studied, the round lifts the studied values of those
  /// terms. For a deck that was fully studied before the round, which
  /// [isDeckFullyStudied] tells, the round raises the deck's practice
  /// instead, measured against [termCountOfDeck]. So the round that
  /// completes the study adds nothing to practice.
  Future<void> recordVocabRound({
    required String targetLang,
    required String deckId,
    required QuizMode mode,
    required List<CardResult> cardResults,
    required int termCountOfDeck,
    required bool isDeckFullyStudied,
  }) async {
    final now = DateTime.now();

    await _db.transaction((txn) async {
      if (!isDeckFullyStudied) {
        for (final result in cardResults) {
          await _updateTermCoverage(
            txn: txn,
            targetLang: targetLang,
            deckId: deckId,
            termId: result.termId,
            mode: mode,
            hadWrongAttempt: result.hadWrongAttempt,
          );
        }
      }

      final storedPractice = await _readStoredPractice(txn, targetLang, deckId);
      double newPractice = storedPractice.practice;
      int newMastery = storedPractice.mastery;
      String? lastPracticeDateStr = storedPractice.lastPracticeDateStr;

      if (isDeckFullyStudied) {
        final practiceGain = ProgressCalculator.calculateRoundPracticeGain(
          mode: mode,
          cardResultsOfDeck: cardResults,
          termCountOfDeck: termCountOfDeck,
        );
        newPractice = math.min(
          newPractice + practiceGain,
          ProgressConstants.practiceMax.toDouble(),
        );
        if (newPractice >= ProgressConstants.practiceMax) {
          newMastery += 1;
          newPractice = 0;
        }
        lastPracticeDateStr = now.toIso8601String();
      }

      await _writeRecordOfVocabDeck(
        txn: txn,
        targetLang: targetLang,
        deckId: deckId,
        lastRoundDate: now,
        practice: newPractice,
        mastery: newMastery,
        lastPracticeDateStr: lastPracticeDateStr,
      );
    });
  }

  /// Records a passed test of a deck: every term in [termIds] is studied to
  /// the full from now on. The deck's practice and finished practices stay
  /// as they are.
  Future<void> recordTestPassed({
    required String targetLang,
    required String deckId,
    required Set<String> termIds,
  }) async {
    final now = DateTime.now();

    await _db.transaction((txn) async {
      for (final termId in termIds) {
        await _writeTermCoverage(
          txn: txn,
          targetLang: targetLang,
          deckId: deckId,
          termId: termId,
          coverage: ProgressConstants.coverageMax.toDouble(),
        );
      }

      final storedPractice = await _readStoredPractice(txn, targetLang, deckId);
      await _writeRecordOfVocabDeck(
        txn: txn,
        targetLang: targetLang,
        deckId: deckId,
        lastRoundDate: now,
        practice: storedPractice.practice,
        mastery: storedPractice.mastery,
        lastPracticeDateStr: storedPractice.lastPracticeDateStr,
      );
    });
  }

  /// The studied value of each term of the deck that has one, 0 to 100, by
  /// term id. A term no round has asked yet has no entry.
  Future<Map<String, double>> getTermCoverages(
    String targetLang,
    String deckId,
  ) async {
    final rows = await _db.query(
      DbSchema.tableTermCoverage,
      where: '${DbSchema.colTargetLang} = ? AND ${DbSchema.colDeckId} = ?',
      whereArgs: [targetLang, deckId],
    );
    return {
      for (final row in rows)
        row[DbSchema.colTermId] as String:
            (row[DbSchema.colCoverage] as num).toDouble(),
    };
  }

  /// The studied value of every term that has one in the language, 0 to
  /// 100, by term id, under the id of the term's deck.
  Future<Map<String, Map<String, double>>> getTermCoveragesByDeck(
    String targetLang,
  ) async {
    final rows = await _db.query(
      DbSchema.tableTermCoverage,
      where: '${DbSchema.colTargetLang} = ?',
      whereArgs: [targetLang],
    );
    return _groupTermCoveragesByDeck(rows);
  }

  /// The studied value of every term that has one, as
  /// [getTermCoveragesByDeck] gives them, for every language that has any,
  /// by the language's code.
  Future<Map<String, Map<String, Map<String, double>>>>
      getTermCoveragesByDeckOfAllLanguages() async {
    final rows = await _db.query(DbSchema.tableTermCoverage);

    final rowsByTargetLang = <String, List<Map<String, Object?>>>{};
    for (final row in rows) {
      final targetLang = row[DbSchema.colTargetLang] as String;
      rowsByTargetLang.putIfAbsent(targetLang, () => []).add(row);
    }
    return {
      for (final rowsOfTargetLang in rowsByTargetLang.entries)
        rowsOfTargetLang.key: _groupTermCoveragesByDeck(rowsOfTargetLang.value),
    };
  }

  /// How many terms of each deck are studied to the full in the language,
  /// by deck id. A deck without such a term has no entry.
  Future<Map<String, int>> getFullyStudiedTermCountsByDeck(
    String targetLang,
  ) async {
    const fullyStudiedTermCountColumn = 'fully_studied_term_count';
    final rows = await _db.rawQuery(
      'SELECT ${DbSchema.colDeckId}, COUNT(*) AS $fullyStudiedTermCountColumn '
      'FROM ${DbSchema.tableTermCoverage} '
      'WHERE ${DbSchema.colTargetLang} = ? AND ${DbSchema.colCoverage} >= ? '
      'GROUP BY ${DbSchema.colDeckId}',
      [targetLang, ProgressConstants.coverageMax],
    );
    return {
      for (final row in rows)
        row[DbSchema.colDeckId] as String:
            (row[fullyStudiedTermCountColumn] as num).toInt(),
    };
  }

  Future<bool> recordRound({
    required String targetLang,
    required String deckId,
    required double score,
    required QuizMode mode,
    required double modeCap,
    required double coverage,
    required double accuracy,
  }) async {
    final current = await getProgress(targetLang, deckId);
    final now = DateTime.now();

    if (current.progress >= modeCap) {
      await _upsertProgress(targetLang, deckId, current.progress, now);
      return false;
    }

    final contribution =
        coverage * accuracy * ProgressConstants.baseContribution;
    final newProgress =
        (current.progress + contribution).clamp(0.0, modeCap);

    await _upsertProgress(targetLang, deckId, newProgress, now);
    return true;
  }

  Future<void> deleteForLanguage(String targetLang) async {
    await _db.delete(
      DbSchema.tableDeckProgress,
      where: '${DbSchema.colTargetLang} = ?',
      whereArgs: [targetLang],
    );
    await _db.delete(
      DbSchema.tableTermCoverage,
      where: '${DbSchema.colTargetLang} = ?',
      whereArgs: [targetLang],
    );
  }

  static Map<String, Map<String, double>> _groupTermCoveragesByDeck(
    List<Map<String, Object?>> rows,
  ) {
    final coverageByTermIdByDeckId = <String, Map<String, double>>{};
    for (final row in rows) {
      final deckId = row[DbSchema.colDeckId] as String;
      final termId = row[DbSchema.colTermId] as String;
      coverageByTermIdByDeckId.putIfAbsent(deckId, () => {})[termId] =
          (row[DbSchema.colCoverage] as num).toDouble();
    }
    return coverageByTermIdByDeckId;
  }

  /// The practice stored with a deck, lowered by the days gone since its
  /// last practice, its finished practices and the date of that practice;
  /// none of them for a deck that has no record yet.
  Future<({double practice, int mastery, String? lastPracticeDateStr})>
      _readStoredPractice(
    Transaction txn,
    String targetLang,
    String deckId,
  ) async {
    final rows = await txn.query(
      DbSchema.tableDeckProgress,
      where: '${DbSchema.colTargetLang} = ? AND ${DbSchema.colDeckId} = ?',
      whereArgs: [targetLang, deckId],
    );
    if (rows.isEmpty) {
      return (practice: 0.0, mastery: 0, lastPracticeDateStr: null);
    }

    final stored = rows.first;
    final lastPracticeDateStr = stored[DbSchema.colLastPracticeDate] as String?;
    return (
      practice: ProgressCalculator.applyPracticeDecay(
        practice: (stored[DbSchema.colPractice] as num).toDouble(),
        lastPracticeDate: lastPracticeDateStr != null
            ? DateTime.parse(lastPracticeDateStr)
            : null,
      ),
      mastery: (stored[DbSchema.colMastery] as num).toInt(),
      lastPracticeDateStr: lastPracticeDateStr,
    );
  }

  /// Writes the record of a vocabulary deck. Its studied share is left out:
  /// it is never stored, it follows from the deck's terms.
  Future<void> _writeRecordOfVocabDeck({
    required Transaction txn,
    required String targetLang,
    required String deckId,
    required DateTime lastRoundDate,
    required double practice,
    required int mastery,
    required String? lastPracticeDateStr,
  }) async {
    await txn.insert(
      DbSchema.tableDeckProgress,
      {
        DbSchema.colTargetLang: targetLang,
        DbSchema.colDeckId: deckId,
        DbSchema.colLastRoundDate: lastRoundDate.toIso8601String(),
        DbSchema.colPractice: practice,
        DbSchema.colMastery: mastery,
        DbSchema.colLastPracticeDate: lastPracticeDateStr,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _updateTermCoverage({
    required Transaction txn,
    required String targetLang,
    required String deckId,
    required String termId,
    required QuizMode mode,
    required bool hadWrongAttempt,
  }) async {
    final rows = await txn.query(
      DbSchema.tableTermCoverage,
      where:
          '${DbSchema.colTargetLang} = ? AND ${DbSchema.colDeckId} = ? AND ${DbSchema.colTermId} = ?',
      whereArgs: [targetLang, deckId, termId],
    );
    final coverageBeforeRound = rows.isEmpty
        ? 0.0
        : (rows.first[DbSchema.colCoverage] as num).toDouble();

    await _writeTermCoverage(
      txn: txn,
      targetLang: targetLang,
      deckId: deckId,
      termId: termId,
      coverage: ProgressCalculator.calculateStudiedValueOfTermAfterRound(
        valueBeforeRound: coverageBeforeRound,
        mode: mode,
        hadWrongAttempt: hadWrongAttempt,
      ),
    );
  }

  /// Writes the studied value of one term. A value may hold half points.
  /// The column is declared for whole numbers; the database keeps a value
  /// with a fraction in it as it is.
  Future<void> _writeTermCoverage({
    required Transaction txn,
    required String targetLang,
    required String deckId,
    required String termId,
    required double coverage,
  }) async {
    await txn.insert(
      DbSchema.tableTermCoverage,
      {
        DbSchema.colTargetLang: targetLang,
        DbSchema.colDeckId: deckId,
        DbSchema.colTermId: termId,
        DbSchema.colCoverage: coverage,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _upsertProgress(String targetLang, String deckId,
      double progress, DateTime now) async {
    await _db.insert(
      DbSchema.tableDeckProgress,
      {
        DbSchema.colTargetLang: targetLang,
        DbSchema.colDeckId: deckId,
        DbSchema.colProgress: progress,
        DbSchema.colLastRoundDate: now.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
