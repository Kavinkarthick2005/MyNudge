import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/reminder_category.dart';
import '../../models/reminder_repeat.dart';
import '../../models/reminder_priority.dart';
import 'icon_picker_sheet.dart';

class LivePreviewCard extends StatelessWidget {
  final String title;
  final DateTime? date;
  final int? hour;
  final int? minute;
  final ReminderCategory category;
  final ReminderPriority priority;
  final ReminderRepeat repeat;
  final int? color;
  final String? icon;

  const LivePreviewCard({
    super.key,
    required this.title,
    required this.date,
    required this.hour,
    required this.minute,
    required this.category,
    required this.priority,
    required this.repeat,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    String timeString = '';
    if (hour != null && minute != null) {
      final timeOfDay = TimeOfDay(hour: hour!, minute: minute!);
      timeString = timeOfDay.format(context);
    }

    String dateString = '';
    if (date != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      
      if (date!.isAtSameMomentAs(today)) {
        dateString = 'Today';
      } else if (date!.isAtSameMomentAs(tomorrow)) {
        dateString = 'Tomorrow';
      } else {
        dateString = DateFormat('MMM d').format(date!);
      }
    }

    String dateTimeStr = [dateString, timeString].where((s) => s.isNotEmpty).join(' • ');

    IconData? displayIcon;
    if (icon != null) {
      for (final group in IconPickerSheet.iconGroups.values) {
        for (final item in group) {
          if (item['name'] == icon) {
            displayIcon = item['icon'] as IconData;
            break;
          }
        }
      }
    }
    
    // Default fallback icon based on category if none selected
    displayIcon ??= Icons.task_alt_rounded;

    final Color themePrimary = Theme.of(context).colorScheme.primaryContainer;
    final Color activeColor = color != null ? Color(color!) : themePrimary;

    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            activeColor.withValues(alpha: 0.2),
            Theme.of(context).colorScheme.surfaceContainer,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: activeColor.withValues(alpha: 0.3),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.antiAlias,
        children: [
          // Background blur glow
          Positioned(
            right: -48,
            top: -48,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: activeColor.withValues(alpha: 0.1),
                boxShadow: [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.2),
                    blurRadius: 40,
                    spreadRadius: 20,
                  )
                ],
              ),
            ),
          ),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: activeColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Icon(
                        displayIcon,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                title.isEmpty ? 'New Nudge' : title,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  if (dateTimeStr.isNotEmpty) ...[
                    Text(
                      dateTimeStr,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '•',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    category.name.substring(0, 1).toUpperCase() + category.name.substring(1),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  if (priority == ReminderPriority.high || priority == ReminderPriority.critical) ...[
                    const SizedBox(width: 8),
                    Text(
                      '•',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${priority.name.substring(0, 1).toUpperCase()}${priority.name.substring(1)}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).colorScheme.onErrorContainer,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
