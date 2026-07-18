import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/theme_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _globalNotifications = true;
  bool _vibration = true;
  String _notificationStyle = 'Detailed';

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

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
            value: _globalNotifications,
            onChanged: (val) {
              setState(() => _globalNotifications = val);
            },
            shape: RoundedRectangleBorder(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            secondary: const Icon(Icons.notifications_active_rounded),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Vibration'),
            value: _vibration,
            onChanged: _globalNotifications ? (val) {
              setState(() => _vibration = val);
            } : null,
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            secondary: const Icon(Icons.vibration_rounded),
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Default Sound'),
            subtitle: const Text('System Default'),
            enabled: _globalNotifications,
            trailing: const Icon(Icons.chevron_right),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            leading: const Icon(Icons.music_note_rounded),
            onTap: () {}, // Future custom sounds
          ),
          const Divider(height: 1),
          ListTile(
            title: const Text('Notification Style'),
            subtitle: Text(_notificationStyle),
            enabled: _globalNotifications,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            trailing: const Icon(Icons.chevron_right),
            tileColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            leading: const Icon(Icons.design_services_rounded),
            onTap: () => _showStylePicker(context),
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

  void _showStylePicker(BuildContext context) {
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
              'Notification Style',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('Detailed'),
              subtitle: const Text('Includes description and rich metadata'),
              trailing: _notificationStyle == 'Detailed' ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
              onTap: () {
                setState(() => _notificationStyle = 'Detailed');
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('Minimal'),
              subtitle: const Text('Only the title and time'),
              trailing: _notificationStyle == 'Minimal' ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary) : null,
              onTap: () {
                setState(() => _notificationStyle = 'Minimal');
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
