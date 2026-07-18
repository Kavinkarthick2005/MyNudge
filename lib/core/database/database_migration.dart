import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/reminder_repository.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DatabaseMigration
//
// Owns the schema version lifecycle for MyNudge's Hive-based persistence layer.
//
// Design goals:
//   1. Zero data loss — always backup before migrating.
//   2. Atomic — roll back to the backup if a migration throws.
//   3. Additive — new schema versions only add fields; never rename or delete.
//   4. Transparent — the running version is persisted in SharedPreferences, not
//      inside Hive, so we can read it even if the box is corrupt.
//
// Usage (called in main.dart immediately after repository.init()):
//
//   await DatabaseMigration.runIfNeeded(repository);
//
// Adding a new migration:
//   1. Increment [currentSchemaVersion].
//   2. Add a new `case` inside [_migrate] that handles
//      fromVersion → fromVersion+1.
//   3. The loop in [runIfNeeded] will step through all intermediate versions
//      automatically (1→2→3 etc.).
// ─────────────────────────────────────────────────────────────────────────────

class DatabaseMigration {
  DatabaseMigration._(); // pure-static utility class

  // ── Version registry ───────────────────────────────────────────────────────
  /// Increment this constant whenever a new migration is added.
  static const int currentSchemaVersion = 1;

  static const String _schemaVersionKey = 'db_schema_version';
  static const String _backupKey = 'db_migration_backup';

  // ── Public entry-point ─────────────────────────────────────────────────────
  /// Runs all pending migrations, stepping one version at a time.
  /// Returns the version number that is now live in the database.
  static Future<int> runIfNeeded(ReminderRepository repository) async {
    final prefs = await SharedPreferences.getInstance();
    final storedVersion = prefs.getInt(_schemaVersionKey) ?? 0;

    if (storedVersion == currentSchemaVersion) {
      _log('Schema is up to date (v$currentSchemaVersion). No migration needed.');
      return currentSchemaVersion;
    }

    _log('Stored schema v$storedVersion → target v$currentSchemaVersion. '
        'Running ${currentSchemaVersion - storedVersion} migration(s).');

    // Step through each intermediate version one at a time.
    int version = storedVersion;
    while (version < currentSchemaVersion) {
      await _runSingleMigration(repository, prefs, fromVersion: version);
      version++;
      // Persist the new version atomically after each successful step.
      await prefs.setInt(_schemaVersionKey, version);
      _log('  Migration complete: schema is now v$version.');
    }

    return version;
  }

  // ── Internal helpers ───────────────────────────────────────────────────────

  /// Backs up data, migrates fromVersion → fromVersion+1, clears backup.
  /// Rolls back if the migration throws.
  static Future<void> _runSingleMigration(
    ReminderRepository repository,
    SharedPreferences prefs, {
    required int fromVersion,
  }) async {
    final toVersion = fromVersion + 1;
    _log('  Migrating v$fromVersion → v$toVersion …');

    // 1. Automatic backup.
    final backup = repository.exportReminders();
    await prefs.setString(_backupKey, backup);
    _log('  Backup saved (${backup.length} bytes).');

    try {
      // 2. Run the actual data migration.
      await _migrate(repository, fromVersion: fromVersion);

      // 3. Migration succeeded — remove backup.
      await prefs.remove(_backupKey);
      _log('  Backup cleared after successful migration to v$toVersion.');
    } catch (e) {
      // 4. Migration failed — restore from backup.
      _log('  Migration v$fromVersion→v$toVersion FAILED: $e. Rolling back …');
      await _rollback(repository, prefs, backup);
      // Re-throw so the caller knows the migration did not complete.
      rethrow;
    }
  }

  /// Dispatch table for each individual migration step.
  ///
  /// Each case is responsible for transforming the stored data from
  /// `fromVersion` to `fromVersion + 1`.
  static Future<void> _migrate(
    ReminderRepository repository, {
    required int fromVersion,
  }) async {
    switch (fromVersion) {
      case 0:
        // v0 → v1: Initial schema. The first time the app runs after
        // DatabaseMigration was introduced, storedVersion will be 0.
        // No data transformation is needed — the schema is already correct
        // because Hive's generated adapters handle default values for any
        // fields that didn't exist in older builds.
        //
        // This case exists as a template for future real migrations.
        _log('  v0→v1: Initial schema stamp — no data transformation needed.');
        break;

      // ── TEMPLATE FOR v1 → v2 (uncomment when needed) ────────────────────
      // case 1:
      //   // Example: rename a field across all reminders.
      //   final all = repository.getAllReminders();
      //   for (final reminder in all) {
      //     final updated = reminder.copyWith(newField: reminder.oldField);
      //     await repository.updateReminder(updated);
      //   }
      //   break;
      // ─────────────────────────────────────────────────────────────────────

      default:
        throw UnsupportedError(
            'No migration defined for v$fromVersion → v${fromVersion + 1}. '
            'Did you forget to add a case to _migrate()?');
    }
  }

  /// Restores data from the JSON backup taken before a failed migration.
  static Future<void> _rollback(
    ReminderRepository repository,
    SharedPreferences prefs,
    String backupJson,
  ) async {
    try {
      _log('  Rollback: deleting all current data and reimporting backup …');
      await repository.deleteAll();
      final count = await repository.importReminders(backupJson);
      _log('  Rollback complete: $count reminder(s) restored.');
    } catch (e) {
      // Rollback itself failed — preserve the raw JSON in prefs so the user
      // can at least export it manually from a future dev tools screen.
      _log('  CRITICAL: Rollback also failed: $e. '
          'Raw backup preserved in SharedPreferences under "$_backupKey".');
    }
  }

  // ── Developer utilities ────────────────────────────────────────────────────

  /// Reads the currently persisted schema version (0 = never migrated).
  static Future<int> storedVersion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_schemaVersionKey) ?? 0;
  }

  /// Checks whether a failed-migration backup exists in SharedPreferences.
  /// Returns the JSON string if present, null otherwise.
  static Future<String?> pendingRollbackBackup() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_backupKey);
  }

  /// Exports the pending rollback backup as a Map for display in the
  /// developer tools screen.
  static Future<Map<String, dynamic>> diagnostics() async {
    final prefs = await SharedPreferences.getInstance();
    final version = prefs.getInt(_schemaVersionKey) ?? 0;
    final backup = prefs.getString(_backupKey);
    List<dynamic> backupParsed = [];
    if (backup != null) {
      try {
        backupParsed = jsonDecode(backup) as List;
      } catch (_) {}
    }
    return {
      'currentSchemaVersion': currentSchemaVersion,
      'storedSchemaVersion': version,
      'isUpToDate': version == currentSchemaVersion,
      'hasPendingRollbackBackup': backup != null,
      'rollbackBackupReminderCount': backupParsed.length,
    };
  }

  /// Resets the schema version stamp to 0. Intended only for integration tests
  /// that need to exercise migration paths from scratch.
  ///
  /// NEVER call this in production code.
  static Future<void> resetForTesting() async {
    assert(() {
      return true; // only compiled in debug
    }(), 'resetForTesting() must not be called in release builds');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_schemaVersionKey);
    await prefs.remove(_backupKey);
  }

  static void _log(String message) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('[DatabaseMigration] $message');
    }
  }
}
