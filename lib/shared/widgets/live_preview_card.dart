import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/reminder_category.dart';
import '../../models/reminder_repeat.dart';
import 'icon_picker_sheet.dart';

class LivePreviewCard extends StatelessWidget {
  final String title;
  final DateTime? date;
  final int? hour;
  final int? minute;
  final ReminderCategory category;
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color != null 
            ? Color(color!).withValues(alpha: 0.1) 
            : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color != null 
              ? Color(color!).withValues(alpha: 0.3)
              : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color != null 
                  ? Color(color!).withValues(alpha: 0.2)
                  : Theme.of(context).colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              displayIcon,
              color: color != null 
                  ? Color(color!)
                  : Theme.of(context).colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.isEmpty ? 'New Nudge' : title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: title.isEmpty 
                            ? Theme.of(context).colorScheme.onSurfaceVariant 
                            : Theme.of(context).colorScheme.onSurface,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (dateTimeStr.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    dateTimeStr,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: color != null 
                              ? Color(color!)
                              : Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      category.name.substring(0, 1).toUpperCase() + category.name.substring(1),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    if (repeat != ReminderRepeat.none) ...[
                      const SizedBox(width: 8),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        repeat.name.substring(0, 1).toUpperCase() + repeat.name.substring(1),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
