# My Nudge 🎯

Small reminders. Big consistency. 

My Nudge is a privacy-first, offline-capable reminder application built with Flutter. It focuses on helping you build habits and stay on top of what matters without the overwhelm of complex project management tools.

> **Status:** v1.0.0 (Stable Release)

---

## 🌟 Features

*   **Offline-First & Private:** Your data never leaves your device. Powered locally by Hive.
*   **Exact Alarm Notifications:** Reliable, precise local notifications that wake the device when needed.
*   **Native Home Widgets:** Interactive Android widgets that update seamlessly with your app state.
*   **Smart Sections:** Reminders are automatically sorted into intuitive sections (Pinned, Today, Tomorrow, Upcoming, Overdue).
*   **Accessibility (a11y) First:** Fully semantic UI, minimum 48dp touch targets, and screen-reader optimized.
*   **Beautiful Material 3 UI:** Fluid micro-animations and dynamic theming.
*   **Crash-Safe Migrations:** Built-in schema versioning and automatic database backups.

---

## 📸 Screenshots & Previews

*(Add screenshots here once deployed)*
*   **Home Dashboard:** `[placeholder_home.png]`
*   **Quick Add Flow:** `[placeholder_add.png]`
*   **Android Widget (Large):** `[placeholder_widget_large.png]`
*   **Android Widget (Small):** `[placeholder_widget_small.png]`

---

## 🛠️ Tech Stack

*   **Framework:** Flutter (Material 3)
*   **State Management:** Riverpod (`flutter_riverpod`)
*   **Persistence:** Hive (`hive_flutter`)
*   **Notifications:** `flutter_local_notifications`
*   **Native Widgets:** `home_widget`
*   **Routing:** `go_router`
*   **Animations:** `flutter_animate`

---

## 🏗️ Architecture

My Nudge utilizes a unidirectional data flow governed by Riverpod, with a single Repository acting as the facade for all side-effects.

```mermaid
graph TD
    UI[Flutter UI] -->|Reads State| R(Riverpod Providers)
    UI -->|Actions| REPO[ReminderRepository]
    REPO -->|Saves Data| HIVE[(Hive Database)]
    REPO -->|Schedules/Cancels| NOTIF[Notification Service]
    REPO -->|Pushes State| WIDGET[Home Widget Service]
    HIVE -->|Hydrates| R
```

*(For more details, see [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md))*

---

## 📂 Folder Structure

```
MyNudge/
├── android/            # Native Android code (Kotlin widgets)
├── ios/                # Native iOS code
├── docs/               # Architecture, Roadmaps, and Test Matrices
├── lib/
│   ├── core/           # Database migration, routing, theme, utils
│   ├── features/       # Feature-driven UI modules (Home, Onboarding, Settings)
│   ├── models/         # Hive data models and enums
│   ├── services/       # Repository, Notifications, Widgets, Telemetry
│   └── shared/         # Shared/reusable UI widgets
└── test/               # Comprehensive unit and integration tests
```

---

## 🚀 Installation & Build Instructions

### Prerequisites
*   Flutter SDK `^3.11.5`
*   Dart SDK `^3.0.0`
*   Android Studio / Xcode

### Setup
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/my_nudge.git
   cd my_nudge
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run code generation (if modifying Hive models):
   ```bash
   flutter pub run build_runner build --delete-conflicting-outputs
   ```

### Running Locally
To launch the app in debug mode on an attached device or emulator:
```bash
flutter run
```

### Building for Production (Android)
To build the signed release APK/AAB:
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

---

## 🗺️ Future Roadmap

We are currently freezing feature scope for v1.0 to ensure maximum stability. Our next major milestones include Calendar Views and Habit Tracking. 

See the full plan in [docs/ROADMAP.md](docs/ROADMAP.md).

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
