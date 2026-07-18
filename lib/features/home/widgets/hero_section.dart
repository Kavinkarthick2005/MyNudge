import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'live_clock.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HeroSection extends StatelessWidget {
  final int completedToday;
  final int totalToday;
  final String greeting;

  const HeroSection({
    super.key,
    required this.completedToday,
    required this.totalToday,
    required this.greeting,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = totalToday == 0 ? 0 : completedToday / totalToday;
    final int percentage = (progress * 100).round();
    final int nudgesLeft = totalToday - completedToday;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LiveClock(),
          
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Today\'s Focus',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '$nudgesLeft Nudges Left',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '$completedToday / $totalToday Completed',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  label: 'Today\'s progress: $completedToday of $totalToday reminders completed, $percentage percent',
                  child: SizedBox(
                    width: 80,
                    height: 80,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: progress),
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return CircularProgressIndicator(
                              value: value,
                              strokeWidth: 8,
                              strokeCap: StrokeCap.round,
                              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                              color: Theme.of(context).colorScheme.primary,
                            );
                          },
                        ),
                        Center(
                          child: Text(
                            '$percentage%',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fade(duration: 500.ms, delay: 150.ms).scaleXY(begin: 0.95, end: 1.0, curve: Curves.easeOutCubic),
        ],
      ),
    );
  }
}
