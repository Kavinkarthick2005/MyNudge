import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../settings/providers/settings_provider.dart';
import '../../reminder/providers/reminder_provider.dart';
import '../../../models/reminder.dart';
import '../../../core/theme/app_theme.dart';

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
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _getGreeting() {
    final h = _now.hour;
    if (h < 12) return '🌅 Good Morning';
    if (h < 17) return '☀️ Good Afternoon';
    if (h < 21) return '🌇 Good Evening';
    return '🌙 Good Night';
  }

  Reminder? _getNextReminder(List<Reminder> reminders) {
    final now = DateTime.now();
    Reminder? next;
    Duration minDiff = const Duration(days: 999);
    for (final r in reminders) {
      if (r.date == null || r.hour == null || r.minute == null) continue;
      final scheduled = DateTime(r.date!.year, r.date!.month, r.date!.day, r.hour!, r.minute!);
      if (scheduled.isAfter(now)) {
        final diff = scheduled.difference(now);
        if (diff < minDiff) { minDiff = diff; next = r; }
      }
    }
    return next;
  }

  String _formatRelativeTime(DateTime scheduled) {
    final diff = scheduled.difference(DateTime.now());
    if (diff.inMinutes < 60) return 'in ${diff.inMinutes} min';
    if (diff.inHours < 24 && scheduled.day == DateTime.now().day) {
      return 'Today • ${DateFormat.jm().format(scheduled)}';
    }
    return DateFormat('MMM d • ').format(scheduled) + DateFormat.jm().format(scheduled);
  }

  @override
  Widget build(BuildContext context) {
    final settings   = ref.watch(settingsProvider);
    final reminders  = ref.watch(reminderListProvider);
    final nextReminder = _getNextReminder(reminders);
    final greeting   = _getGreeting();

    final is24Hour = settings.timeFormat == '24h' ||
        (settings.timeFormat == 'system' && MediaQuery.of(context).alwaysUse24HourFormat);
    final timeStr = DateFormat(is24Hour ? 'HH:mm' : 'h:mm a').format(_now);
    final dateStr = DateFormat('EEEE, d MMMM').format(_now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Greeting row ──────────────────────────────────────────────────────
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
          child: Text(
            greeting,
            key: ValueKey(greeting),
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ).animate().fade(duration: 400.ms).slideY(begin: -0.1),

        const SizedBox(height: 16),

        // ── Hero glass card ───────────────────────────────────────────────────
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E).withValues(alpha: 0.80),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: const Color(0xFF2C2C2E).withValues(alpha: 0.5),
                ),
              ),
              child: Stack(
                children: [
                  // Ambient glow blob (top-right)
                  Positioned(
                    top: -60,
                    right: -60,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary.withValues(alpha: 0.06),
                      ),
                    ),
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // CURRENT TIME label
                      Text(
                        'CURRENT TIME',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: AppColors.onSurfaceVariant,
                              letterSpacing: 2.0,
                              fontWeight: FontWeight.w700,
                            ),
                      ),

                      const SizedBox(height: 8),

                      // Big clock
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: SlideTransition(
                            position: Tween<Offset>(
                                    begin: const Offset(0, 0.15), end: Offset.zero)
                                .animate(anim),
                            child: child,
                          ),
                        ),
                        child: Text(
                          timeStr,
                          key: ValueKey(timeStr),
                          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                                color: AppColors.onSurface,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -2,
                                height: 1.05,
                              ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // Date
                      Text(
                        dateStr,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppColors.onSurfaceVariant,
                              fontWeight: FontWeight.w300,
                            ),
                      ),

                      // Separator
                      const SizedBox(height: 24),
                      Container(height: 1, color: AppColors.separator),
                      const SizedBox(height: 20),

                      // Next Nudge inner card
                      _NextNudgeCard(
                        nextReminder: nextReminder,
                        formatTime: _formatRelativeTime,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ).animate().fade(duration: 500.ms, delay: 150.ms).scaleXY(begin: 0.97, end: 1.0, curve: Curves.easeOutCubic),
      ],
    );
  }
}

// ── Inner "Next Nudge" card ────────────────────────────────────────────────────

class _NextNudgeCard extends StatelessWidget {
  final Reminder? nextReminder;
  final String Function(DateTime) formatTime;

  const _NextNudgeCard({required this.nextReminder, required this.formatTime});

  @override
  Widget build(BuildContext context) {
    if (nextReminder == null) {
      // Caught-up state
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green.withValues(alpha: 0.15),
              ),
              child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 22),
            ),
            const SizedBox(width: 14),
            Text(
              "You're all caught up ✨",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.green,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      );
    }

    final r = nextReminder!;
    final scheduled = DateTime(r.date!.year, r.date!.month, r.date!.day, r.hour!, r.minute!);
    final timeLabel = formatTime(scheduled);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          // Icon circle
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primary.withValues(alpha: 0.12),
            ),
            child: r.icon != null
                ? Center(child: Text(r.icon!, style: const TextStyle(fontSize: 20)))
                : Icon(Icons.notifications_rounded, color: AppColors.primary, size: 22),
          ),

          const SizedBox(width: 14),

          // Title + label
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NEXT NUDGE',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceVariant,
                        letterSpacing: 1.5,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  r.title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Time pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
            ),
            child: Text(
              timeLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
