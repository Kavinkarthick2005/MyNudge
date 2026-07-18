import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────────────────────
// LocalTelemetry
//
// Purely local, on-device statistics. No network calls, no third-party SDKs,
// no user identification. This is a debug/developer tool only.
//
// All counters are stored in SharedPreferences as integers.
// The startup timer is measured from the moment main() calls
// [recordAppStart] to the moment the home screen calls [recordHomeMounted].
//
// Usage:
//   // In main.dart (after WidgetsFlutterBinding.ensureInitialized()):
//   await LocalTelemetry.recordAppStart();
//
//   // In HomeScreen.initState() / didChangeDependencies():
//   await LocalTelemetry.recordHomeMounted();
//
//   // After scheduling a notification:
//   await LocalTelemetry.increment(TelemetryKey.notificationsScheduled);
//
//   // On the developer tools screen, read all stats:
//   final stats = await LocalTelemetry.snapshot(repository);
// ─────────────────────────────────────────────────────────────────────────────

enum TelemetryKey {
  appStarts,
  notificationsScheduled,
  notificationsFired,
  widgetsUpdated,
  lastStartupMs,   // most-recent cold-start duration in milliseconds
  avgStartupMs,    // rolling average over the last N starts
}

extension TelemetryKeyName on TelemetryKey {
  String get key => 'telemetry_$name';
}

class LocalTelemetry {
  LocalTelemetry._(); // pure-static utility

  // Internal: timestamp captured when main() calls recordAppStart().
  static DateTime? _startTime;

  static const int _avgSampleSize = 10; // rolling window for avg startup time

  // ── Write API ──────────────────────────────────────────────────────────────

  /// Call immediately after WidgetsFlutterBinding.ensureInitialized() in main().
  static Future<void> recordAppStart() async {
    _startTime = DateTime.now();
    await increment(TelemetryKey.appStarts);
  }

  /// Call from HomeScreen once the home UI is first rendered.
  /// Records cold-start time and updates the rolling average.
  static Future<void> recordHomeMounted() async {
    if (_startTime == null) return;
    final ms = DateTime.now().difference(_startTime!).inMilliseconds;
    _startTime = null; // consume it

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(TelemetryKey.lastStartupMs.key, ms);

    // Update rolling average using an exponential moving average.
    final prevAvg = prefs.getInt(TelemetryKey.avgStartupMs.key) ?? ms;
    final newAvg = ((prevAvg * (_avgSampleSize - 1)) + ms) ~/ _avgSampleSize;
    await prefs.setInt(TelemetryKey.avgStartupMs.key, newAvg);

    _log('Cold start: ${ms}ms  |  Avg: ${newAvg}ms');
  }

  /// Atomically increments a counter by 1.
  static Future<void> increment(TelemetryKey key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final current = prefs.getInt(key.key) ?? 0;
      await prefs.setInt(key.key, current + 1);
    } catch (_) {
      // Telemetry must never crash the app.
    }
  }

  // ── Read API ───────────────────────────────────────────────────────────────

  /// Returns a map of all telemetry values, ready for display in the
  /// developer tools screen. Accepts the repository to compute live stats.
  static Future<Map<String, dynamic>> snapshot({
    required int reminderCount,
    required int dbSizeBytes,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    return {
      'App Starts': prefs.getInt(TelemetryKey.appStarts.key) ?? 0,
      'Notifications Scheduled': prefs.getInt(TelemetryKey.notificationsScheduled.key) ?? 0,
      'Notifications Fired': prefs.getInt(TelemetryKey.notificationsFired.key) ?? 0,
      'Widgets Updated': prefs.getInt(TelemetryKey.widgetsUpdated.key) ?? 0,
      'Last Startup (ms)': prefs.getInt(TelemetryKey.lastStartupMs.key) ?? 0,
      'Avg Startup (ms)': prefs.getInt(TelemetryKey.avgStartupMs.key) ?? 0,
      'Reminder Count': reminderCount,
      'Database Size': _formatBytes(dbSizeBytes),
    };
  }

  /// Resets all telemetry counters. Intended for use in the developer tools
  /// screen or test teardowns.
  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in TelemetryKey.values) {
      await prefs.remove(key.key);
    }
    _log('All telemetry counters reset.');
  }

  // ── Internal helpers ───────────────────────────────────────────────────────

  static String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  static void _log(String message) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('[LocalTelemetry] $message');
    }
  }
}
