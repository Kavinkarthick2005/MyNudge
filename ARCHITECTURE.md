# Architecture

My Nudge is built with a focus on simplicity, performance, and local-first data ownership.

## Key Technologies

- **Flutter**: The core UI framework.
- **Riverpod**: State management. We use `NotifierProvider` and `StateProvider` extensively to manage the reminder list and active filters.
- **Hive**: Local NoSQL database for ultra-fast, synchronous reads and writes.
- **GoRouter**: Declarative routing system for robust navigation and deep-linking support.

## Data Flow

1. **Local Database (Hive)**: All reminders are stored locally in a single Hive Box.
2. **Repository Layer (`ReminderRepository`)**: Abstracts the database operations and handles side effects (scheduling notifications, updating homescreen widgets).
3. **State Management (`ReminderProvider`)**: Reads from the repository and provides a reactive `List<Reminder>` to the UI.
4. **UI Layer**: Consumes the state using `ref.watch()`. The UI never mutates the database directly; it always calls methods on the `ReminderListNotifier`.

## Notifications & Background Execution

- We use `flutter_local_notifications` for both exact alarms and repeating nudges.
- Android's `Full-Screen Intents` are used to wake the device and launch a specialized `VoiceAlarmScreen` when a voice reminder triggers.
