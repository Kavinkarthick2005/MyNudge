import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class HorizontalStats extends StatelessWidget {
  final int todayCount;
  final int upcomingCount;
  final int completedCount;
  final int overdueCount;

  const HorizontalStats({
    super.key,
    required this.todayCount,
    required this.upcomingCount,
    required this.completedCount,
    required this.overdueCount,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          _StatCard(
            title: 'Today',
            count: todayCount,
            color: Theme.of(context).colorScheme.primary,
            icon: Icons.wb_sunny_rounded,
          ).animate().fade(duration: 400.ms, delay: 200.ms).slideX(begin: 0.1, end: 0),
          const SizedBox(width: 12),
          
          _StatCard(
            title: 'Upcoming',
            count: upcomingCount,
            color: Colors.blue,
            icon: Icons.calendar_month_rounded,
          ).animate().fade(duration: 400.ms, delay: 250.ms).slideX(begin: 0.1, end: 0),
          const SizedBox(width: 12),
          
          _StatCard(
            title: 'Completed',
            count: completedCount,
            color: Colors.green,
            icon: Icons.task_alt_rounded,
          ).animate().fade(duration: 400.ms, delay: 300.ms).slideX(begin: 0.1, end: 0),
          const SizedBox(width: 12),
          
          _StatCard(
            title: 'Overdue',
            count: overdueCount,
            color: Colors.red,
            icon: Icons.warning_rounded,
          ).animate().fade(duration: 400.ms, delay: 350.ms).slideX(begin: 0.1, end: 0),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _StatCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 16),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
