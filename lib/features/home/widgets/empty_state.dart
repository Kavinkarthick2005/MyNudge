import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class EmptyState extends StatefulWidget {
  final VoidCallback onAddNudge;

  const EmptyState({
    super.key,
    required this.onAddNudge,
  });

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState> {
  // Five rotating messages as suggested in the plan.
  static const _messages = [
    ('🎉', "You're all caught up!", 'Great work today.'),
    ('✨', 'Great work today.', 'Enjoy the rest of your day.'),
    ('🌟', 'Enjoy the rest of your day.', 'Small nudges, big consistency.'),
    ('💪', 'Small nudges, big consistency.', 'Keep showing up — it counts.'),
    ('🧘', 'Fully present, fully free.', 'Add a nudge to get started.'),
  ];

  late final int _index;

  @override
  void initState() {
    super.initState();
    // Pick a random message each time the empty state is shown.
    _index = Random().nextInt(_messages.length);
  }

  @override
  Widget build(BuildContext context) {
    final (emoji, headline, subtitle) = _messages[_index];

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 64.0, horizontal: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primaryContainer
                    .withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 48),
              ),
            ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
            const SizedBox(height: 24),
            Text(
              headline,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ).animate().fade(duration: 400.ms, delay: 100.ms).slideY(begin: 0.2),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ).animate().fade(duration: 400.ms, delay: 150.ms),
            const SizedBox(height: 32),
            Semantics(
              label: 'Add a new nudge',
              button: true,
              child: FilledButton.icon(
                onPressed: widget.onAddNudge,
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Nudge'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48), // Enforce 48dp touch target
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ).animate().fade(duration: 400.ms, delay: 200.ms).slideY(begin: 0.2),
          ],
        ),
      ),
    );
  }
}
