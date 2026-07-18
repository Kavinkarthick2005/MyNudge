# Known Limitations

While My Nudge v1.0 aims to provide a robust and polished experience, there are a few intentional limitations and platform-specific behaviors to be aware of:

## Background Execution & Exact Alarms

- **Android OEM Restrictions**: Certain Android manufacturers (e.g., Xiaomi, Samsung, OnePlus) aggressively kill background processes. If you find your nudges aren't triggering exactly on time, you may need to exclude My Nudge from battery optimization in your system settings.
- **Exact Alarms (Android 12+)**: My Nudge requests the `SCHEDULE_EXACT_ALARM` permission. If a user manually revokes this permission, nudges will fall back to "inexact" scheduling, meaning they might be delayed by the OS depending on the device's sleep state.

## Voice Reminders

- **iOS Limitations**: Due to strict background execution limits on iOS, the continuous repeating voice reminder loop operates differently than on Android. On iOS, the voice reminder will likely only trigger when the app is brought to the foreground by tapping the notification. 
- **TTS Quality**: The quality and pronunciation of voice reminders rely entirely on your device's system Text-to-Speech (TTS) engine and the installed language packs. My Nudge does not use a cloud-based AI voice generator.

## Widgets

- **Launcher Inconsistencies**: The appearance and update latency of Android Homescreen Widgets can vary slightly across different custom launchers (e.g., Nova Launcher, Samsung One UI Home). 

## Features Not Included in v1.0

The following features were intentionally excluded from the v1.0 release to maintain a focused, minimal experience, but may be considered for future updates:
- Cloud Sync / Multi-device Support
- Shared Reminders
- Calendar View integration
- Custom tagging systems (beyond categories)
- Wear OS Companion App
