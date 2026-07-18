# Notification Reliability Test Matrix

To ensure that My Nudge reliably delivers reminders to users across various states and conditions, this matrix defines the core reliability scenarios that must be manually validated before major releases.

## Core Delivery Matrix

| Scenario | Expected Behavior | Status |
| :--- | :--- | :--- |
| **App Open (Foreground)** | Notification fires and appears as a heads-up banner. | ⬜ Untested |
| **App Backgrounded** | Notification fires, appears in notification shade. | ⬜ Untested |
| **App Killed (Swiped away)** | Notification fires via background alarm manager (Android) or APNs/local notifications (iOS). | ⬜ Untested |
| **Phone Rebooted** | Notifications are automatically rescheduled on boot (requires `RECEIVE_BOOT_COMPLETED` permission on Android). | ⬜ Untested |

## Edge Cases & Time Transitions

| Scenario | Expected Behavior | Status |
| :--- | :--- | :--- |
| **Timezone Change** | Next instance of the reminder adjusts to fire at the correct local time in the new timezone. | ⬜ Untested |
| **Daylight Saving Time (DST)** | Recurring reminders correctly shift backwards/forwards so they remain at the expected local wall-clock time. | ⬜ Untested |
| **Battery Optimization (Doze)** | Notification fires accurately. (If delayed, prompt user to disable battery optimization in Developer Options / Onboarding). | ⬜ Untested |
| **Exact Alarms Denied** | App gracefully falls back to inexact alarms and continues to function without crashing. | ⬜ Untested |

## Testing Methodology
1. Use the **Developer Options** screen (Local Telemetry) to quickly schedule test notifications (e.g., "Schedule in 30 Seconds").
2. Validate the scenario.
3. Mark status in this matrix for the current release candidate.

*Note: While automated unit tests verify the **logic** of the scheduling code, this manual matrix verifies the **OS-level execution**.*
