import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class QuickDateChips extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onDateSelected;
  final VoidCallback onPickDateTap;

  const QuickDateChips({
    super.key,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onPickDateTap,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    
    // Calculate "This Weekend" (Saturday)
    int daysUntilSaturday = DateTime.saturday - today.weekday;
    if (daysUntilSaturday <= 0) daysUntilSaturday += 7;
    final thisWeekend = today.add(Duration(days: daysUntilSaturday));

    bool isToday = selectedDate != null && selectedDate!.isAtSameMomentAs(today);
    bool isTomorrow = selectedDate != null && selectedDate!.isAtSameMomentAs(tomorrow);
    bool isWeekend = selectedDate != null && selectedDate!.isAtSameMomentAs(thisWeekend);
    
    // If it's a custom date (not one of the quick options), we still highlight the "Pick Date" chip
    bool isCustom = selectedDate != null && !isToday && !isTomorrow && !isWeekend;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          _DateChip(
            label: 'Today',
            isSelected: isToday,
            onTap: () => onDateSelected(today),
          ),
          const SizedBox(width: 8),
          _DateChip(
            label: 'Tomorrow',
            isSelected: isTomorrow,
            onTap: () => onDateSelected(tomorrow),
          ),
          const SizedBox(width: 8),
          _DateChip(
            label: 'This Weekend',
            isSelected: isWeekend,
            onTap: () => onDateSelected(thisWeekend),
          ),
          const SizedBox(width: 8),
          _DateChip(
            label: isCustom ? DateFormat('MMM d, yyyy').format(selectedDate!) : 'Pick Date',
            isSelected: isCustom,
            onTap: onPickDateTap,
            icon: Icons.calendar_today_rounded,
          ),
        ],
      ),
    );
  }
}

class _DateChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  const _DateChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimaryContainer
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
          ],
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      selectedColor: Theme.of(context).colorScheme.primaryContainer,
      labelStyle: TextStyle(
        color: isSelected
            ? Theme.of(context).colorScheme.onPrimaryContainer
            : Theme.of(context).colorScheme.onSurfaceVariant,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    );
  }
}
