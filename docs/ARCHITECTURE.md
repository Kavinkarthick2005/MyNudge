# Architecture

This document explains the structural decisions behind My Nudge, ensuring maintainability and scalability as the codebase grows.

## High-Level Architecture

```
Flutter UI (Presentation)
       ↓
Riverpod (State Management)
       ↓
ReminderRepository (Facade / Persistence)
       ↓
Hive (Local Database)  ←→  Notification Service (Local Alarms)
                       ←→  Home Widget Service (Native Widgets)
```

## Core Decisions

### 1. Riverpod for State Management
We use Riverpod (specifically `NotifierProvider`) over `Provider` or `Bloc` because:
- **Compile-time safety:** It prevents `ProviderNotFoundException`.
- **Reactivity:** It handles derived state beautifully (e.g., filtering and sorting logic relies on the same base `reminderListProvider`).
- **Simplicity:** It avoids the boilerplate of Bloc while being more robust than raw `ChangeNotifier`.

### 2. Repository Pattern
The `ReminderRepository` acts as the single source of truth.
The UI **never** talks to Hive, the Notification Service, or the Home Widget Service directly.
When a reminder is added or updated, the Repository automatically coordinates:
1. Saving to the local database.
2. Scheduling or cancelling OS-level notifications.
3. Pushing updated state to the Android Home Widget.

This ensures all side-effects are completely synchronized and atomic.

### 3. Hive for Offline-First Storage
My Nudge is completely offline by design. We use Hive because:
- **Speed:** It is incredibly fast, performing read/write operations synchronously from memory.
- **Simplicity:** It stores pure Dart objects without the need for complex SQL migrations.
- **Privacy:** Data stays on the user's device. 
(Note: Our custom `DatabaseMigration` layer wraps Hive to simulate versioned, safe schema migrations).

### 4. Material 3 Design
The UI heavily leverages Material 3's dynamic color schemes (`colorScheme.primaryContainer`, `surfaceVariant`, etc.). 
This allows the app to automatically adapt to the user's system wallpaper (Dynamic Color) on Android 12+, delivering a native, deeply integrated aesthetic without requiring massive custom CSS-like styling.

### 5. Dependency Injection
Providers inject the Repository into the UI. This makes testing incredibly easy — during tests, we can override `reminderRepositoryProvider` with a mock repository, entirely isolating the UI from Hive or system permissions.
