import 'package:flutter/material.dart';
import '../../models/reminder_priority.dart';

class PrioritySelector extends StatelessWidget {
  final ReminderPriority selectedPriority;
  final ValueChanged<ReminderPriority> onPriorityChanged;

  const PrioritySelector({
    super.key,
    required this.selectedPriority,
    required this.onPriorityChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<ReminderPriority>(
      segments: ReminderPriority.values.map((priority) {
        String label = priority.name.substring(0, 1).toUpperCase() + priority.name.substring(1);
        return ButtonSegment<ReminderPriority>(
          value: priority,
          label: Text(label),
        );
      }).toList(),
      selected: {selectedPriority},
      onSelectionChanged: (Set<ReminderPriority> newSelection) {
        onPriorityChanged(newSelection.first);
      },
      style: SegmentedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
