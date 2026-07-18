import 'package:flutter/material.dart';

class IconPickerSheet extends StatelessWidget {
  final String? selectedIcon;
  final ValueChanged<String?> onIconSelected;

  const IconPickerSheet({
    super.key,
    required this.selectedIcon,
    required this.onIconSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required String? selectedIcon,
    required ValueChanged<String?> onIconSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return IconPickerSheet(
            selectedIcon: selectedIcon,
            onIconSelected: (icon) {
              onIconSelected(icon);
              Navigator.pop(context);
            },
          );
        },
      ),
    );
  }

  // Define icon groups based on user request
  static const Map<String, List<Map<String, dynamic>>> iconGroups = {
    'Fitness': [
      {'name': 'fitness_center', 'icon': Icons.fitness_center_rounded},
      {'name': 'directions_run', 'icon': Icons.directions_run_rounded},
      {'name': 'pool', 'icon': Icons.pool_rounded},
    ],
    'Coding': [
      {'name': 'computer', 'icon': Icons.computer_rounded},
      {'name': 'code', 'icon': Icons.code_rounded},
      {'name': 'terminal', 'icon': Icons.terminal_rounded},
    ],
    'Study': [
      {'name': 'menu_book', 'icon': Icons.menu_book_rounded},
      {'name': 'school', 'icon': Icons.school_rounded},
      {'name': 'edit_document', 'icon': Icons.edit_document}, // Use rounded if available, else fallback
    ],
    'Health': [
      {'name': 'favorite', 'icon': Icons.favorite_rounded},
      {'name': 'medical_services', 'icon': Icons.medical_services_rounded},
      {'name': 'water_drop', 'icon': Icons.water_drop_rounded},
    ],
    'Work': [
      {'name': 'work', 'icon': Icons.work_rounded},
      {'name': 'assignment', 'icon': Icons.assignment_rounded},
      {'name': 'calendar_month', 'icon': Icons.calendar_month_rounded},
    ],
    'Travel': [
      {'name': 'flight', 'icon': Icons.flight_rounded},
      {'name': 'directions_car', 'icon': Icons.directions_car_rounded},
      {'name': 'train', 'icon': Icons.train_rounded},
    ],
    'Shopping': [
      {'name': 'shopping_cart', 'icon': Icons.shopping_cart_rounded},
      {'name': 'shopping_bag', 'icon': Icons.shopping_bag_rounded},
      {'name': 'store', 'icon': Icons.store_rounded},
    ],
    'Food': [
      {'name': 'restaurant', 'icon': Icons.restaurant_rounded},
      {'name': 'local_cafe', 'icon': Icons.local_cafe_rounded},
      {'name': 'fastfood', 'icon': Icons.fastfood_rounded},
    ],
    'Pets': [
      {'name': 'pets', 'icon': Icons.pets_rounded},
    ],
    'Other': [
      {'name': 'star', 'icon': Icons.star_rounded},
      {'name': 'alarm', 'icon': Icons.alarm_rounded},
      {'name': 'notifications', 'icon': Icons.notifications_rounded},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 12),
        Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outlineVariant,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Select Icon',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: iconGroups.keys.length + 1, // +1 for "None" option at top
            itemBuilder: (context, index) {
              if (index == 0) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: Colors.transparent,
                    child: Icon(Icons.do_not_disturb_alt),
                  ),
                  title: const Text('No Icon'),
                  onTap: () => onIconSelected(null),
                  trailing: selectedIcon == null
                      ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
                      : null,
                );
              }
              final groupName = iconGroups.keys.elementAt(index - 1);
              final icons = iconGroups[groupName]!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  Text(
                    groupName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: icons.map((iconData) {
                      final name = iconData['name'] as String;
                      final icon = iconData['icon'] as IconData;
                      final isSelected = selectedIcon == name;
                      
                      return InkWell(
                        onTap: () => onIconSelected(name),
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? Theme.of(context).colorScheme.primaryContainer
                                : Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.transparent,
                              width: 2,
                            )
                          ),
                          child: Icon(
                            icon,
                            color: isSelected
                                ? Theme.of(context).colorScheme.onPrimaryContainer
                                : Theme.of(context).colorScheme.onSurfaceVariant,
                            size: 28,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
