import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../models/reminder_priority.dart';
import 'providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final settings = ref.watch(settingsProvider);
    final settingsNotifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        physics: const BouncingScrollPhysics(),
        children: [
          // Theme Section
          Text(
            'Appearance',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Dark Mode'),
            value: themeMode == ThemeMode.dark,
            onChanged: (val) {
              ref.read(themeModeProvider.notifier).updateTheme(val ? ThemeMode.dark : ThemeMode.light);
            },
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            secondary: const Icon(Icons.dark_mode_rounded),
          ),
          
          const SizedBox(height: 32),
          
          // Notifications Section
          Text(
            'Notifications',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Global Notifications'),
            subtitle: const Text('Enable or disable all notifications'),
            value: settings.globalNotifications,
            onChanged: (val) {
              settingsNotifier.updateGlobalNotifications(val);
            },
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            secondary: const Icon(Icons.notifications_active_rounded),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Vibration'),
            value: settings.vibration,
            onChanged: settings.globalNotifications ? (val) {
              settingsNotifier.updateVibration(val);
            } : null,
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            secondary: const Icon(Icons.vibration_rounded),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Global Voice Announcements'),
            subtitle: Text(_formatVoiceAnnouncement(settings.globalVoiceAnnouncements)),
            enabled: settings.globalNotifications,
            trailing: const Icon(Icons.chevron_right),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            leading: const Icon(Icons.record_voice_over_rounded),
            onTap: () => _showVoicePicker(context, settings, settingsNotifier),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Default Sound'),
            subtitle: const Text('System Default'),
            enabled: settings.globalNotifications,
            trailing: const Icon(Icons.chevron_right),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            leading: const Icon(Icons.music_note_rounded),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            onTap: () {}, // Future custom sounds
          ),

          const SizedBox(height: 32),

          // Preferences Section
          Text(
            'Preferences',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          ListTile(
            title: const Text('Time Format'),
            subtitle: Text(_formatTimeOption(settings.timeFormat)),
            trailing: const Icon(Icons.chevron_right),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            leading: const Icon(Icons.access_time_rounded),
            onTap: () => _showTimeFormatPicker(context, settings, settingsNotifier),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Default Snooze Duration'),
            subtitle: Text('${settings.defaultSnooze} minutes'),
            trailing: const Icon(Icons.chevron_right),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            leading: const Icon(Icons.snooze_rounded),
            onTap: () => _showSnoozePicker(context, settings, settingsNotifier),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Default Priority'),
            subtitle: Text(_formatPriority(settings.defaultPriority)),
            trailing: const Icon(Icons.chevron_right),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            leading: const Icon(Icons.flag_rounded),
            onTap: () => _showPriorityPicker(context, settings, settingsNotifier),
          ),

          if (kDebugMode) ...[
            const SizedBox(height: 32),
            Text(
              'Developer',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Notification Debugger'),
              subtitle: const Text('Test exact alarms and permissions'),
              trailing: const Icon(Icons.bug_report_rounded, color: Colors.orange),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              tileColor: Colors.orange.withValues(alpha: 0.1),
              onTap: () => context.push('/notification_debug'),
            ),
          ],
        ],
      ),
    );
  }

  String _formatVoiceAnnouncement(String value) {
    if (value == 'HighPriority') return 'Only High Priority';
    if (value == 'All') return 'All Voice Reminders';
    return 'Off';
  }

  String _formatTimeOption(String value) {
    if (value == '12h') return '12-hour';
    if (value == '24h') return '24-hour';
    return 'System Default';
  }

  String _formatPriority(ReminderPriority priority) {
    return priority.name[0].toUpperCase() + priority.name.substring(1);
  }

  void _showVoicePicker(BuildContext context, AppSettings settings, SettingsNotifier notifier) {
    _showOptionsSheet(context, 'Global Voice Announcements', [
      _Option('Off', 'Off'),
      _Option('Only High Priority', 'HighPriority'),
      _Option('All Voice Reminders', 'All'),
    ], settings.globalVoiceAnnouncements, (val) {
      notifier.updateGlobalVoiceAnnouncements(val);
    });
  }

  void _showTimeFormatPicker(BuildContext context, AppSettings settings, SettingsNotifier notifier) {
    _showOptionsSheet(context, 'Time Format', [
      _Option('12-hour', '12h'),
      _Option('24-hour', '24h'),
      _Option('System Default', 'system'),
    ], settings.timeFormat, (val) {
      notifier.updateTimeFormat(val);
    });
  }

  void _showSnoozePicker(BuildContext context, AppSettings settings, SettingsNotifier notifier) {
    _showOptionsSheet(context, 'Default Snooze Duration', [
      _Option('5 minutes', 5),
      _Option('10 minutes', 10),
      _Option('15 minutes', 15),
      _Option('30 minutes', 30),
    ], settings.defaultSnooze, (val) {
      notifier.updateDefaultSnooze(val);
    });
  }

  void _showPriorityPicker(BuildContext context, AppSettings settings, SettingsNotifier notifier) {
    _showOptionsSheet(context, 'Default Priority', [
      _Option('Low', ReminderPriority.low),
      _Option('Medium', ReminderPriority.medium),
      _Option('High', ReminderPriority.high),
      _Option('Critical', ReminderPriority.critical),
    ], settings.defaultPriority, (val) {
      notifier.updateDefaultPriority(val);
    });
  }

  void _showOptionsSheet<T>(BuildContext context, String title, List<_Option<T>> options, T currentValue, ValueChanged<T> onSelected) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...options.map((option) => ListTile(
                  title: Text(option.label),
                  trailing: option.value == currentValue ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
                  onTap: () {
                    onSelected(option.value);
                    Navigator.pop(context);
                  },
                )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _Option<T> {
  final String label;
  final T value;
  _Option(this.label, this.value);
}
