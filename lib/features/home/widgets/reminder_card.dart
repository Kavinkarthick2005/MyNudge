import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import '../../../models/reminder.dart';
import '../../../models/reminder_repeat.dart';
import '../../../models/reminder_priority.dart';
import '../../../models/reminder_status.dart';
import '../../../shared/widgets/icon_picker_sheet.dart'; // To get icons

class ReminderCard extends StatelessWidget {
  final Reminder reminder;
  final VoidCallback onComplete;
  final VoidCallback onPin;
  final VoidCallback onArchive;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const ReminderCard({
    super.key,
    required this.reminder,
    required this.onComplete,
    required this.onPin,
    required this.onArchive,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    String timeString = '';
    if (reminder.hour != null && reminder.minute != null) {
      final timeOfDay = TimeOfDay(hour: reminder.hour!, minute: reminder.minute!);
      timeString = timeOfDay.format(context);
    }

    String dateString = '';
    if (reminder.date != null) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));
      
      if (reminder.date!.isAtSameMomentAs(today)) {
        dateString = 'Today';
      } else if (reminder.date!.isAtSameMomentAs(tomorrow)) {
        dateString = 'Tomorrow';
      } else {
        dateString = DateFormat('MMM d').format(reminder.date!);
      }
    }

    String dateTimeStr = [dateString, timeString].where((s) => s.isNotEmpty).join(' • ');

    IconData? displayIcon;
    if (reminder.icon != null) {
      for (final group in IconPickerSheet.iconGroups.values) {
        for (final item in group) {
          if (item['name'] == reminder.icon) {
            displayIcon = item['icon'] as IconData;
            break;
          }
        }
      }
    }
    displayIcon ??= Icons.task_alt_rounded;

    final isCompleted = reminder.status == ReminderStatus.completed;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 6.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Slidable(
          key: ValueKey(reminder.id),
          startActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              SlidableAction(
                onPressed: (_) => onComplete(),
                backgroundColor: isCompleted ? Colors.amber : Colors.green,
                foregroundColor: Colors.white,
                icon: isCompleted ? Icons.undo_rounded : Icons.check_circle_rounded,
                label: isCompleted ? 'Undo' : 'Complete',
              ),
              SlidableAction(
                onPressed: (_) => onPin(),
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                icon: reminder.isPinned ? Icons.push_pin_outlined : Icons.push_pin_rounded,
                label: reminder.isPinned ? 'Unpin' : 'Pin',
              ),
            ],
          ),
          endActionPane: ActionPane(
            motion: const ScrollMotion(),
            children: [
              SlidableAction(
                onPressed: (_) => onArchive(),
                backgroundColor: Colors.blueGrey,
                foregroundColor: Colors.white,
                icon: reminder.status == ReminderStatus.archived ? Icons.unarchive_rounded : Icons.archive_rounded,
                label: reminder.status == ReminderStatus.archived ? 'Restore' : 'Archive',
              ),
              SlidableAction(
                onPressed: (_) => _confirmDelete(context),
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                icon: Icons.delete_rounded,
                label: 'Delete',
              ),
            ],
          ),
          child: Semantics(
            label: '${reminder.title}. ${isCompleted ? "Completed" : "Pending"}${dateTimeStr.isNotEmpty ? ". $dateTimeStr" : ""}',
            hint: 'Swipe right to complete or pin. Swipe left to archive or delete.',
            child: InkWell(
              onTap: onTap,
              child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: reminder.color != null 
                    ? Color(reminder.color!).withValues(alpha: 0.1) 
                    : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                border: Border.all(
                  color: reminder.color != null 
                      ? Color(reminder.color!).withValues(alpha: 0.3)
                      : Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    label: isCompleted
                        ? 'Mark ${reminder.title} as incomplete'
                        : 'Mark ${reminder.title} as complete',
                    button: true,
                    child: Tooltip(
                      message: isCompleted ? 'Mark incomplete' : 'Mark complete',
                      child: GestureDetector(
                        onTap: onComplete,
                        behavior: HitTestBehavior.opaque,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          child: Center(
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: isCompleted
                                    ? Theme.of(context).colorScheme.primary
                                    : (reminder.color != null
                                        ? Color(reminder.color!).withValues(alpha: 0.2)
                                        : Theme.of(context).colorScheme.surfaceContainerHighest),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                isCompleted ? Icons.check_rounded : displayIcon,
                                color: isCompleted
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : (reminder.color != null
                                        ? Color(reminder.color!)
                                        : Theme.of(context).colorScheme.primary),
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                reminder.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                                      color: isCompleted ? Theme.of(context).colorScheme.onSurfaceVariant : null,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (reminder.isPinned)
                              Icon(
                                Icons.push_pin_rounded,
                                size: 16,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                          ],
                        ),
                        if (dateTimeStr.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                reminder.notificationEnabled 
                                    ? Icons.notifications_active_rounded 
                                    : Icons.notifications_off_rounded,
                                size: 14,
                                color: isCompleted
                                    ? Theme.of(context).colorScheme.onSurfaceVariant
                                    : (reminder.notificationEnabled ? Colors.green : Colors.grey),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                dateTimeStr,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: isCompleted
                                          ? Theme.of(context).colorScheme.onSurfaceVariant
                                          : (reminder.color != null 
                                              ? Color(reminder.color!)
                                              : Theme.of(context).colorScheme.primary),
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _buildChip(
                              context, 
                              reminder.category.name, 
                              Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            if (reminder.repeat != ReminderRepeat.none)
                              _buildChip(
                                context, 
                                'Daily', 
                                Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            if (reminder.priority == ReminderPriority.high || reminder.priority == ReminderPriority.critical)
                              _buildChip(
                                context, 
                                'High Priority', 
                                Colors.red.shade400,
                                isHighlight: true,
                              ),
                          ],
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
    );
  }

  Widget _buildChip(BuildContext context, String label, Color color, {bool isHighlight = false}) {
    // Capitalize first letter
    final capitalized = label.isNotEmpty ? label.substring(0, 1).toUpperCase() + label.substring(1) : label;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isHighlight ? color.withValues(alpha: 0.1) : Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        capitalized,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isHighlight ? color : Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Nudge?'),
        content: const Text('Are you sure you want to delete this reminder? This action cannot be undone.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              onDelete();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
