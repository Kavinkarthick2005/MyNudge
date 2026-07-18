import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../settings/providers/settings_provider.dart';
import '../../reminder/providers/reminder_provider.dart';
import '../../../models/reminder.dart';

class LiveClock extends ConsumerStatefulWidget {
  const LiveClock({super.key});

  @override
  ConsumerState<LiveClock> createState() => _LiveClockState();
}

class _LiveClockState extends ConsumerState<LiveClock> {
  late Timer _timer;
  late DateTime _now;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _getGreeting() {
    final hour = _now.hour;
    if (hour < 12) return '🌅 Good Morning';
    if (hour < 17) return '☀️ Good Afternoon';
    if (hour < 21) return '🌇 Good Evening';
    return '🌙 Good Night';
  }

  Reminder? _getNextReminder(List<Reminder> reminders) {
    final now = DateTime.now();
    Reminder? nextReminder;
    Duration minDiff = const Duration(days: 999);

    for (final r in reminders) {
      if (r.date == null || r.hour == null || r.minute == null) continue;
      
      final scheduled = DateTime(r.date!.year, r.date!.month, r.date!.day, r.hour!, r.minute!);
      if (scheduled.isAfter(now)) {
        final diff = scheduled.difference(now);
        if (diff < minDiff) {
          minDiff = diff;
          nextReminder = r;
        }
      }
    }
    return nextReminder;
  }

  String _formatRelativeTime(DateTime scheduled) {
    final diff = scheduled.difference(DateTime.now());
    if (diff.inMinutes < 60) {
      return 'in ${diff.inMinutes} min';
    } else if (diff.inHours < 24 && scheduled.day == DateTime.now().day) {
      return 'Today • ${DateFormat.jm().format(scheduled)}';
    } else {
      return DateFormat('MMM d • jm').format(scheduled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final reminders = ref.watch(reminderListProvider);
    
    final nextReminder = _getNextReminder(reminders);
    final greeting = _getGreeting();
    
    final is24Hour = settings.timeFormat == '24h' || (settings.timeFormat == 'system' && MediaQuery.of(context).alwaysUse24HourFormat);
    final timeFormatStr = is24Hour ? 'HH:mm' : 'h:mm a';
    
    String timeStr = DateFormat(timeFormatStr).format(_now);
    final dateStr = DateFormat('EEEE, d MMMM').format(_now);

    final semanticsLabel = '$greeting. Current time is $timeStr, $dateStr. '
        '${nextReminder != null ? 'Next Nudge is ${nextReminder.title} ${_formatRelativeTime(DateTime(nextReminder.date!.year, nextReminder.date!.month, nextReminder.date!.day, nextReminder.hour!, nextReminder.minute!))}.' : 'You are all caught up.'}';

    return Semantics(
      container: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
          child: Text(
            greeting,
            key: ValueKey(greeting),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Time',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(animation),
                    child: child,
                  ),
                ),
                child: Text(
                  timeStr,
                  key: ValueKey(timeStr),
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -2,
                        height: 1.1,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
              ),
              Text(
                dateStr,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 24),
              Container(height: 1, color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
              const SizedBox(height: 16),
              
              if (nextReminder != null) ...[
                Text(
                  'Next Nudge',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (nextReminder.icon != null) ...[
                      Text(nextReminder.icon!, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 12),
                    ] else ...[
                      Icon(Icons.notifications_active_rounded, color: Theme.of(context).colorScheme.primary, size: 22),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Text(
                        nextReminder.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _formatRelativeTime(DateTime(
                          nextReminder.date!.year,
                          nextReminder.date!.month,
                          nextReminder.date!.day,
                          nextReminder.hour!,
                          nextReminder.minute!,
                        )),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      'You\'re all caught up ✨',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    ));
  }
}
