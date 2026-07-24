import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'live_clock.dart';
import '../../../core/theme/app_theme.dart';

class HeroSection extends StatelessWidget {
  final int completedToday;
  final int totalToday;
  final String greeting;
  final int todayCount;
  final int upcomingCount;
  final int completedCount;
  final int overdueCount;

  const HeroSection({
    super.key,
    required this.completedToday,
    required this.totalToday,
    required this.greeting,
    this.todayCount = 0,
    this.upcomingCount = 0,
    this.completedCount = 0,
    this.overdueCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = totalToday == 0 ? 0 : completedToday / totalToday;
    final int percentage = (progress * 100).round();
    final int nudgesLeft = totalToday - completedToday;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hero Clock ─────────────────────────────────────────────────────
          const LiveClock(),

          const SizedBox(height: 20),

          // ── Bento grid: Progress + Stats ────────────────────────────────────
          _buildBentoRow(context, percentage, nudgesLeft, progress),
        ],
      ),
    );
  }

  Widget _buildBentoRow(
    BuildContext context,
    int percentage,
    int nudgesLeft,
    double progress,
  ) {
    // On narrow screens stack vertically; on wide screens put side-by-side
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 480;
        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress card – 1 col
              Expanded(
                flex: 3,
                child: _ProgressCard(
                  percentage: percentage,
                  nudgesLeft: nudgesLeft,
                  completedToday: completedToday,
                  totalToday: totalToday,
                  progress: progress,
                ),
              ),
              const SizedBox(width: 12),
              // Stats 2×2 – 2 cols
              Expanded(
                flex: 4,
                child: _StatGrid(
                  todayCount: todayCount,
                  upcomingCount: upcomingCount,
                  completedCount: completedCount,
                  overdueCount: overdueCount,
                ),
              ),
            ],
          );
        } else {
          // Narrow: stack
          return Column(
            children: [
              _ProgressCard(
                percentage: percentage,
                nudgesLeft: nudgesLeft,
                completedToday: completedToday,
                totalToday: totalToday,
                progress: progress,
              ),
              const SizedBox(height: 12),
              _StatGrid(
                todayCount: todayCount,
                upcomingCount: upcomingCount,
                completedCount: completedCount,
                overdueCount: overdueCount,
              ),
            ],
          );
        }
      },
    );
  }
}

// ── Progress Card ──────────────────────────────────────────────────────────────

class _ProgressCard extends StatelessWidget {
  final int percentage;
  final int nudgesLeft;
  final int completedToday;
  final int totalToday;
  final double progress;

  const _ProgressCard({
    required this.percentage,
    required this.nudgesLeft,
    required this.completedToday,
    required this.totalToday,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1E).withValues(alpha: 0.80),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: const Color(0xFF2C2C2E).withValues(alpha: 0.5),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Progress ring
              Semantics(
                label:
                    'Today\'s progress: $completedToday of $totalToday completed, $percentage percent',
                child: SizedBox(
                  width: 120,
                  height: 120,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CustomPaint(painter: _RingPainter(progress: progress)),
                      Center(
                        child: Text(
                          '$percentage%',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                color: AppColors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                "Today's Focus",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                '$nudgesLeft Nudges Left',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                '$completedToday / $totalToday Completed',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        )
        .animate()
        .fade(duration: 500.ms, delay: 200.ms)
        .scaleXY(begin: 0.95, end: 1.0, curve: Curves.easeOutCubic);
  }
}

// ── Custom ring painter matching Stitch SVG spec (stroke-width 6, rounded linecap) ─

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = (size.shortestSide / 2) - 8;

    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = const Color(0xFF2C2C2E);

    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = AppColors.primary
      ..strokeCap = StrokeCap.round;

    // Track
    canvas.drawCircle(Offset(cx, cy), radius, trackPaint);

    // Arc
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: radius),
        -math.pi / 2, // start at top
        2 * math.pi * progress, // sweep
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}

// ── 2×2 Stat grid ─────────────────────────────────────────────────────────────

class _StatGrid extends StatelessWidget {
  final int todayCount;
  final int upcomingCount;
  final int completedCount;
  final int overdueCount;

  const _StatGrid({
    required this.todayCount,
    required this.upcomingCount,
    required this.completedCount,
    required this.overdueCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Today',
                count: todayCount,
                icon: Icons.wb_sunny_rounded,
                iconColor: AppColors.primary,
                numberColor: AppColors.primary,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x1A4B8EFF), Color(0x000A0A0A)],
                ),
                leftBorderColor: Color(0x664B8EFF),
                delay: 250,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Upcoming',
                count: upcomingCount,
                icon: Icons.calendar_month_rounded,
                iconColor: AppColors.onSurfaceVariant,
                numberColor: AppColors.onSurface,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x0DC8C6C8), Color(0x000A0A0A)],
                ),
                leftBorderColor: Color(0x66414755),
                delay: 300,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                label: 'Completed',
                count: completedCount,
                icon: Icons.check_circle_rounded,
                iconColor: const Color(0x9993FFB2),
                numberColor: AppColors.onSurface,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x0D93FFB2), Color(0x000A0A0A)],
                ),
                leftBorderColor: Color(0x3393FFB2),
                delay: 350,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                label: 'Overdue',
                count: overdueCount,
                icon: Icons.warning_rounded,
                iconColor: AppColors.error,
                numberColor: AppColors.error,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0x0DFFB4AB), Color(0x000A0A0A)],
                ),
                leftBorderColor: Color(0x66FFB4AB),
                delay: 400,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color iconColor;
  final Color numberColor;
  final Gradient gradient;
  final Color leftBorderColor;
  final int delay;

  const _StatCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.iconColor,
    required this.numberColor,
    required this.gradient,
    required this.leftBorderColor,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: gradient,
            color: const Color(0xFF1C1C1E).withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFF2C2C2E).withValues(alpha: 0.5),
            ),
          ),
          child: Stack(
            children: [
              // Left accent bar (stitch design)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(width: 3, color: leftBorderColor),
              ),
              // Content
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, color: iconColor, size: 22),
                    const SizedBox(height: 12),
                    Text(
                      '$count',
                      style: Theme.of(context).textTheme.headlineLarge
                          ?.copyWith(
                            color: numberColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        .animate()
        .fade(duration: 400.ms, delay: delay.ms)
        .scaleXY(begin: 0.93, end: 1.0, curve: Curves.easeOutCubic);
  }
}
