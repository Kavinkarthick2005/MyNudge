import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_nudge/models/reminder_repeat.dart';
import 'package:my_nudge/services/notification_service.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// ──────────────────────────────────────────────────────────────────────────────
// Testable helpers mirroring private logic in NotificationService
// so we can unit-test scheduling logic without platform channels.
// ──────────────────────────────────────────────────────────────────────────────

/// Mirrors NotificationService._getDateTimeComponents for all RepeatModes.
DateTimeComponents? getDateTimeComponents(ReminderRepeat repeat) {
  switch (repeat) {
    case ReminderRepeat.daily:
      return DateTimeComponents.time;
    case ReminderRepeat.weekly:
      return DateTimeComponents.dayOfWeekAndTime;
    case ReminderRepeat.monthly:
      return DateTimeComponents.dayOfMonthAndTime;
    case ReminderRepeat.yearly:
      return DateTimeComponents.dateAndTime;
    default:
      return null;
  }
}

/// Mirrors NotificationService._nextInstanceOfTime scheduling logic.
/// Returns (scheduledDate, wasAdvanced) — wasAdvanced=true if date was pushed
/// forward because it was in the past.
(DateTime, bool) nextInstanceOfTime(
  DateTime date, int hour, int minute, ReminderRepeat repeat,
  {required DateTime now}
) {
  var scheduled = DateTime(date.year, date.month, date.day, hour, minute);

  if (scheduled.isBefore(now)) {
    if (repeat == ReminderRepeat.daily) {
      scheduled = scheduled.add(const Duration(days: 1));
      return (scheduled, true);
    } else if (repeat == ReminderRepeat.weekly) {
      scheduled = scheduled.add(const Duration(days: 7));
      return (scheduled, true);
    } else if (repeat == ReminderRepeat.monthly) {
      scheduled = DateTime(
          scheduled.year, scheduled.month + 1, scheduled.day, hour, minute);
      return (scheduled, true);
    }
    // none / yearly → stay in the past (caller filters it out)
    return (scheduled, false);
  }
  return (scheduled, false);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Silence platform channel calls made by notification plugin during init.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    (call) async => null,
  );

  // ── Singleton ──────────────────────────────────────────────────────────────
  group('NotificationService — singleton', () {
    test('factory always returns the same instance', () {
      final s1 = NotificationService();
      final s2 = NotificationService();
      expect(identical(s1, s2), isTrue);
    });
  });

  // ── DateTimeComponents mapping ─────────────────────────────────────────────
  group('getDateTimeComponents', () {
    test('daily → time', () {
      expect(getDateTimeComponents(ReminderRepeat.daily),
          DateTimeComponents.time);
    });

    test('weekly → dayOfWeekAndTime', () {
      expect(getDateTimeComponents(ReminderRepeat.weekly),
          DateTimeComponents.dayOfWeekAndTime);
    });

    test('monthly → dayOfMonthAndTime', () {
      expect(getDateTimeComponents(ReminderRepeat.monthly),
          DateTimeComponents.dayOfMonthAndTime);
    });

    test('yearly → dateAndTime', () {
      expect(getDateTimeComponents(ReminderRepeat.yearly),
          DateTimeComponents.dateAndTime);
    });

    test('none → null (no recurrence component)', () {
      expect(getDateTimeComponents(ReminderRepeat.none), isNull);
    });
  });

  // ── nextInstanceOfTime scheduling logic ────────────────────────────────────
  group('nextInstanceOfTime', () {
    final baseDate = DateTime(2024, 6, 15); // Saturday

    test('future time is returned as-is', () {
      // Schedule 10:00 on baseDate; "now" is 08:00 on baseDate
      final now = DateTime(2024, 6, 15, 8, 0);
      final (result, advanced) = nextInstanceOfTime(
          baseDate, 10, 0, ReminderRepeat.none, now: now);
      expect(result, equals(DateTime(2024, 6, 15, 10, 0)));
      expect(advanced, isFalse);
    });

    test('past time with none repeat is NOT advanced', () {
      final now = DateTime(2024, 6, 15, 12, 0);
      final (result, advanced) = nextInstanceOfTime(
          baseDate, 9, 0, ReminderRepeat.none, now: now);
      // Stays in the past — caller skips scheduling
      expect(result.isBefore(now), isTrue);
      expect(advanced, isFalse);
    });

    test('past time with daily repeat is advanced by 1 day', () {
      final now = DateTime(2024, 6, 15, 12, 0);
      final (result, advanced) = nextInstanceOfTime(
          baseDate, 9, 0, ReminderRepeat.daily, now: now);
      expect(result, equals(DateTime(2024, 6, 16, 9, 0)));
      expect(advanced, isTrue);
    });

    test('past time with weekly repeat is advanced by 7 days', () {
      final now = DateTime(2024, 6, 15, 12, 0);
      final (result, advanced) = nextInstanceOfTime(
          baseDate, 9, 0, ReminderRepeat.weekly, now: now);
      expect(result, equals(DateTime(2024, 6, 22, 9, 0)));
      expect(advanced, isTrue);
    });

    test('past time with monthly repeat is advanced to next month', () {
      final now = DateTime(2024, 6, 15, 12, 0);
      final (result, advanced) = nextInstanceOfTime(
          baseDate, 9, 0, ReminderRepeat.monthly, now: now);
      expect(result, equals(DateTime(2024, 7, 15, 9, 0)));
      expect(advanced, isTrue);
    });

    test('past time with yearly repeat is NOT advanced (no yearly logic)', () {
      final now = DateTime(2024, 6, 15, 12, 0);
      final (result, advanced) = nextInstanceOfTime(
          baseDate, 9, 0, ReminderRepeat.yearly, now: now);
      expect(result.isBefore(now), isTrue);
      expect(advanced, isFalse);
    });

    test('future time with daily repeat is NOT unnecessarily advanced', () {
      final now = DateTime(2024, 6, 14, 8, 0);
      final (result, advanced) = nextInstanceOfTime(
          baseDate, 10, 0, ReminderRepeat.daily, now: now);
      expect(result, equals(DateTime(2024, 6, 15, 10, 0)));
      expect(advanced, isFalse);
    });
  });
}
