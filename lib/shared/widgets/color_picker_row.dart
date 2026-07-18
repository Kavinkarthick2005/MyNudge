import 'package:flutter/material.dart';

class ColorPickerRow extends StatelessWidget {
  final int? selectedColor;
  final ValueChanged<int?> onColorChanged;

  const ColorPickerRow({
    super.key,
    required this.selectedColor,
    required this.onColorChanged,
  });

  static const List<Color> colors = [
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.pink,
    Colors.red,
    Colors.yellow,
    Colors.grey,
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: [
          // Option for no color
          _ColorNode(
            color: null,
            isSelected: selectedColor == null,
            onTap: () => onColorChanged(null),
          ),
          const SizedBox(width: 12),
          ...colors.map((color) {
            final isSelected = selectedColor == color.toARGB32();
            return Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: _ColorNode(
                color: color,
                isSelected: isSelected,
                onTap: () => onColorChanged(color.toARGB32()),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _ColorNode extends StatelessWidget {
  final Color? color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorNode({
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color ?? Theme.of(context).colorScheme.surfaceContainerHighest,
          border: isSelected
              ? Border.all(
                  color: color != null
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.primary,
                  width: 3,
                )
              : Border.all(
                  color: Colors.transparent,
                  width: 3,
                ),
        ),
        child: color == null
            ? Icon(
                Icons.do_not_disturb_alt,
                size: 20,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              )
            : null,
      ),
    );
  }
}
