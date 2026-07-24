import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../../services/notification_service.dart';
import '../../../models/reminder.dart';
import '../../../models/reminder_category.dart';
import '../../../models/reminder_priority.dart';
import '../../../models/reminder_repeat.dart';
import '../../../models/reminder_status.dart';

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../reminder/providers/reminder_provider.dart';
import '../../../services/local_telemetry.dart';

/// Developer Options / Notification Debug screen.
///
/// Styled per the "Midnight Precision" design system (Stitch:
/// `developer_option_nudge`). Uses a bento-style telemetry grid, glass cards,
/// dev-amber accents for debug-only elements, and permission status chips.
class NotificationDebugScreen extends ConsumerStatefulWidget {
  const NotificationDebugScreen({super.key});

  @override
  ConsumerState<NotificationDebugScreen> createState() =>
      _NotificationDebugScreenState();
}

class _NotificationDebugScreenState
    extends ConsumerState<NotificationDebugScreen> {
  final NotificationService _notificationService = NotificationService();
  PermissionStatus _notificationStatus = PermissionStatus.denied;
  PermissionStatus _exactAlarmStatus = PermissionStatus.denied;
  List<PendingNotificationRequest> _pendingNotifications = [];
  Map<String, dynamic> _telemetry = {};
  bool _loading = true;

  // Dev-amber accent used for debug-only surfaces.
  static const Color _devAmber = Color(0xFFFFB300);

  @override
  void initState() {
    super.initState();
    _refreshAll();
  }

  Future<void> _refreshAll() async {
    try {
      await Future.wait([
        _checkPermissions(),
        _refreshPending(),
        _refreshTelemetry(),
      ]);
    } catch (e) {
      debugPrint('Error loading debug options: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _checkPermissions() async {
    try {
      final notification = await Permission.notification.status;
      final exactAlarm = await Permission.scheduleExactAlarm.status;
      if (mounted) {
        setState(() {
          _notificationStatus = notification;
          _exactAlarmStatus = exactAlarm;
        });
      }
    } catch (e) {
      debugPrint('Error checking permissions: $e');
    }
  }

  Future<void> _refreshPending() async {
    final pending = await _notificationService.getPendingNotifications();
    if (mounted) {
      setState(() => _pendingNotifications = pending);
    }
  }

  Future<void> _refreshTelemetry() async {
    final repo = ref.read(reminderRepositoryProvider);
    final reminders = repo.getAllReminders();
    final jsonStr = repo.exportReminders();
    final bytes = utf8.encode(jsonStr).length;
    final data = await LocalTelemetry.snapshot(
      reminderCount: reminders.length,
      dbSizeBytes: bytes,
    );
    if (mounted) {
      setState(() => _telemetry = data);
    }
  }

  Future<void> _requestPermissions() async {
    await _notificationService.requestPermissions();
    await _checkPermissions();
  }

  Future<void> _testImmediate() async {
    final reminder = Reminder(
      id: 'test_immediate',
      title: 'Immediate Test Notification',
      description: 'This is a test notification fired immediately.',
      date: DateTime.now(),
      hour: DateTime.now().hour,
      minute: DateTime.now().minute,
      category: ReminderCategory.personal,
      priority: ReminderPriority.high,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      notificationEnabled: true,
      vibrate: true,
      isPinned: false,
    );
    // Directly show to simulate immediate
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.show(
      id: 0,
      title: reminder.title,
      body: reminder.description,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'test_channel',
          'Test Channel',
          importance: Importance.max,
          priority: Priority.max,
        ),
      ),
    );
  }

  Future<void> _testSchedule30s() async {
    final now = DateTime.now().add(const Duration(seconds: 30));
    final reminder = Reminder(
      id: 'test_30s',
      title: 'Scheduled Test',
      description: 'Scheduled exactly 30 seconds ago.',
      date: now,
      hour: now.hour,
      minute: now.minute,
      category: ReminderCategory.personal,
      priority: ReminderPriority.critical,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      notificationEnabled: true,
      vibrate: true,
      isPinned: false,
    );
    await _notificationService.scheduleReminder(reminder);
    await _refreshPending();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scheduled for 30s from now!')),
      );
    }
  }

  Future<void> _cancelAll() async {
    await _notificationService.cancelAll();
    await _refreshPending();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // ── Glass AppBar ──────────────────────────────────────────────
          SliverAppBar(
            automaticallyImplyLeading: false,
            pinned: true,
            expandedHeight: 100,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  color: colorScheme.surface.withValues(alpha: 0.8),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16.0,
                        vertical: 8.0,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back),
                            style: IconButton.styleFrom(
                              backgroundColor: colorScheme.surfaceContainerHigh,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Developer Options',
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              letterSpacing: -0.01,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _devAmber,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'DEBUG',
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              color: Colors.black,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 1.2,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'System diagnostics & internal tools',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Body ──────────────────────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.only(top: 120),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  _buildTelemetrySection(theme, colorScheme),
                  const SizedBox(height: 32),
                  _buildPermissionsSection(theme, colorScheme),
                  const SizedBox(height: 32),
                  _buildActionsSection(theme, colorScheme),
                  const SizedBox(height: 32),
                  _buildPendingSection(theme, colorScheme),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── Telemetry (Bento Grid) ──────────────────────────────────────────────
  Widget _buildTelemetrySection(ThemeData theme, ColorScheme colorScheme) {
    final avgStartup = _telemetry['Avg Startup (ms)'] ?? 0;
    final appStarts = _telemetry['App Starts'] ?? 0;
    final dbSize = _telemetry['Database Size'] ?? '0 B';
    final scheduled = _telemetry['Notifications Scheduled'] ?? 0;
    final fired = _telemetry['Notifications Fired'] ?? 0;
    final reminders = _telemetry['Reminder Count'] ?? 0;
    final widgets = _telemetry['Widgets Updated'] ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'LOCAL TELEMETRY',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              'Last sync: Just now',
              style: theme.textTheme.labelSmall?.copyWith(
                color: _devAmber,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            // Use 2 columns on phone, 4 on wider screens.
            final crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: crossAxisCount == 4 ? 1.2 : 1.4,
              children: [
                // Large startup card (spans 2 columns)
                _BentoCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  span: crossAxisCount == 4 ? 2 : 2,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.rocket_launch,
                              color: colorScheme.primary,
                              size: 28,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Avg Startup Time',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '$avgStartup',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        fontFamily: 'JetBrains Mono',
                                        fontWeight: FontWeight.w600,
                                        color: colorScheme.primary,
                                      ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'ms',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                _StatCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  label: 'App Starts',
                  value: '$appStarts',
                ),
                _StatCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  label: 'DB Size',
                  value: '$dbSize',
                  valueColor: _devAmber,
                ),
                _StatCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  label: 'Scheduled',
                  value: '$scheduled',
                ),
                _StatCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  label: 'Fired',
                  value: '$fired',
                ),
                _StatCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  label: 'Reminders',
                  value: '$reminders',
                ),
                _StatCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  label: 'Widgets',
                  value: '$widgets',
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ── Permissions ─────────────────────────────────────────────────────────
  Widget _buildPermissionsSection(ThemeData theme, ColorScheme colorScheme) {
    final notifGranted = _notificationStatus.isGranted;
    final exactAlarmGranted = _exactAlarmStatus.isGranted;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: _devAmber, width: 4)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Permissions',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              FilledButton(
                onPressed: _requestPermissions,
                style: FilledButton.styleFrom(
                  backgroundColor: _devAmber,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Request Permissions',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PermissionChip(
                icon: Icons.check_circle,
                label: 'Notifications: ${notifGranted ? "Granted" : "Denied"}',
                granted: notifGranted,
              ),
              _PermissionChip(
                icon: Icons.warning,
                label:
                    'Exact Alarm: ${exactAlarmGranted ? "Granted" : "Missing"}',
                granted: exactAlarmGranted,
              ),
              _PermissionChip(
                icon: Icons.info,
                label: 'Battery Opt: Restricted',
                granted: false,
                neutral: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Quick Actions ───────────────────────────────────────────────────────
  Widget _buildActionsSection(ThemeData theme, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'DIAGNOSTICS & ACTIONS',
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 600 ? 2 : 1;
            return GridView.count(
              crossAxisCount: crossAxisCount,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: crossAxisCount == 2 ? 3.5 : 2.2,
              children: [
                _ActionCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  icon: Icons.bolt,
                  iconColor: colorScheme.primary,
                  iconBgColor: colorScheme.primary.withValues(alpha: 0.1),
                  title: 'Fire Immediate Notification',
                  subtitle: 'Trigger push event instantly',
                  onTap: _testImmediate,
                ),
                _ActionCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  icon: Icons.timer,
                  iconColor: _devAmber,
                  iconBgColor: _devAmber.withValues(alpha: 0.1),
                  title: 'Schedule Test Alarm',
                  subtitle: 'Set a trigger for +30 seconds',
                  onTap: _testSchedule30s,
                ),
                _ActionCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  icon: Icons.delete_sweep,
                  iconColor: colorScheme.error,
                  iconBgColor: colorScheme.error.withValues(alpha: 0.1),
                  title: 'Cancel All Notifications',
                  subtitle: 'Flush entire system queue',
                  onTap: _cancelAll,
                ),
                _ActionCard(
                  theme: theme,
                  colorScheme: colorScheme,
                  icon: Icons.refresh,
                  iconColor: colorScheme.secondary,
                  iconBgColor: colorScheme.secondary.withValues(alpha: 0.1),
                  title: 'Refresh Diagnostics',
                  subtitle: 'Reload telemetry and DB stats',
                  onTap: _refreshAll,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  // ── Pending Scheduled Alarms ────────────────────────────────────────────
  Widget _buildPendingSection(ThemeData theme, ColorScheme colorScheme) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh,
              border: Border(
                bottom: BorderSide(color: colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'PENDING SCHEDULED ALARMS',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurface,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Total: ${_pendingNotifications.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontFamily: 'JetBrains Mono',
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_pendingNotifications.isEmpty)
            Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainer,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colorScheme.outlineVariant.withValues(
                          alpha: 0.3,
                        ),
                      ),
                    ),
                    child: Icon(
                      Icons.notifications_off,
                      size: 40,
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No pending notifications',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'The scheduling queue is currently empty. Use the tools above to trigger test alarms.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextButton.icon(
                    onPressed: _refreshPending,
                    icon: const Icon(Icons.sync, size: 18),
                    label: const Text('Manual Refresh'),
                  ),
                ],
              ),
            )
          else
            ..._pendingNotifications.map(
              (p) => ListTile(
                title: Text(p.title ?? 'No title'),
                subtitle: Text(p.body ?? 'No body'),
                trailing: Text(
                  'ID: ${p.id}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontFamily: 'JetBrains Mono',
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Helper Widgets ────────────────────────────────────────────────────────

/// Bento card that can span multiple grid columns.
class _BentoCard extends StatelessWidget {
  const _BentoCard({
    required this.theme,
    required this.colorScheme,
    required this.child,
    this.span = 1,
  });

  final ThemeData theme;
  final ColorScheme colorScheme;
  final Widget child;
  final int span;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: child,
    );
  }
}

/// Small statistic card for the bento grid.
class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.theme,
    required this.colorScheme,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final ThemeData theme;
  final ColorScheme colorScheme;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontFamily: 'JetBrains Mono',
              fontWeight: FontWeight.w500,
              color: valueColor ?? colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

/// Permission status chip with colored background.
class _PermissionChip extends StatelessWidget {
  const _PermissionChip({
    required this.icon,
    required this.label,
    required this.granted,
    this.neutral = false,
  });

  final IconData icon;
  final String label;
  final bool granted;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final Color border;

    if (neutral) {
      bg = Theme.of(context).colorScheme.surfaceContainerHigh;
      fg = Theme.of(context).colorScheme.onSurfaceVariant;
      border = Theme.of(context).colorScheme.outlineVariant;
    } else if (granted) {
      bg = const Color(0xFF10B981).withValues(alpha: 0.1);
      fg = const Color(0xFF34D399);
      border = const Color(0xFF10B981).withValues(alpha: 0.2);
    } else {
      bg = const Color(0xFFFFB300).withValues(alpha: 0.1);
      fg = const Color(0xFFFFB300);
      border = const Color(0xFFFFB300).withValues(alpha: 0.2);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: fg),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
          ),
        ],
      ),
    );
  }
}

/// Action card with icon container, title, and subtitle.
class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.theme,
    required this.colorScheme,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final ThemeData theme;
  final ColorScheme colorScheme;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colorScheme.outlineVariant),
          ),
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
