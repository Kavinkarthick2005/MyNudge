import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/reminder_filter.dart';
import '../../../core/utils/reminder_sorter.dart';
import '../../../models/reminder.dart';
import '../../../models/reminder_status.dart';
import '../reminder/providers/reminder_provider.dart';
import 'providers/home_provider.dart';
import 'widgets/hero_section.dart';
import 'widgets/reminder_card.dart';
import 'widgets/expandable_search.dart';
import 'widgets/empty_state.dart';
import 'widgets/quick_add_sheet.dart';
import 'widgets/animated_fab.dart';
import '../../../services/local_telemetry.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      LocalTelemetry.recordHomeMounted();
    });
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final reminders = ref.watch(reminderListProvider);
    final activeFilter = ref.watch(activeFilterProvider);
    final activeSort = ref.watch(activeSortProvider);
    final searchQuery = ref.watch(searchQueryProvider);
    
    final notifier = ref.read(reminderListProvider.notifier);

    // Basic Stats
    final todayReminders = ReminderFilter.getToday(reminders);
    final upcomingReminders = ReminderFilter.getThisWeek(reminders) + ReminderFilter.getTomorrow(reminders);
    final completedReminders = ReminderFilter.getCompleted(reminders);
    // Overdue is technically pending and date is before today
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    final overdueReminders = reminders.where((r) {
      if (r.status != ReminderStatus.pending) return false;
      if (r.date == null) return false;
      final local = r.date!.toLocal();
      final localDate = DateTime(local.year, local.month, local.day);
      return localDate.isBefore(startOfToday);
    }).toList();
    
    final completedToday = todayReminders.where((r) => r.status == ReminderStatus.completed).length;

    // Filter Reminders for List
    List<Reminder> displayReminders = List.from(reminders);
    
    // Apply Search
    if (searchQuery.isNotEmpty) {
      displayReminders = displayReminders.where((r) => 
        r.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
        (r.description?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false)
      ).toList();
    } else {
      // Apply Filter if no search
      switch (activeFilter) {
        case DashboardFilter.all:
          displayReminders = displayReminders.where((r) => r.status != ReminderStatus.archived).toList();
          break;
        case DashboardFilter.today:
          displayReminders = ReminderFilter.getToday(displayReminders);
          break;
        case DashboardFilter.upcoming:
          displayReminders = displayReminders.where((r) {
            if (r.date == null) return false;
            return r.date!.isAfter(startOfToday) || r.date!.isAtSameMomentAs(startOfToday.add(const Duration(days: 1)));
          }).toList();
          break;
        case DashboardFilter.completed:
          displayReminders = ReminderFilter.getCompleted(displayReminders);
          break;
        case DashboardFilter.pinned:
          displayReminders = displayReminders.where((r) => r.isPinned).toList();
          break;
        case DashboardFilter.overdue:
          displayReminders = overdueReminders;
          break;
        case DashboardFilter.archived:
          displayReminders = ReminderFilter.getArchived(displayReminders);
          break;
      }
    }

    // Apply Sort
    switch (activeSort) {
      case DashboardSort.date:
        ReminderSorter.sortByDate(displayReminders);
        break;
      case DashboardSort.time:
        ReminderSorter.sortByTime(displayReminders);
        break;
      case DashboardSort.priority:
        ReminderSorter.sortByPriority(displayReminders);
        break;
      case DashboardSort.created:
        ReminderSorter.sortByCreatedAt(displayReminders);
        break;
      case DashboardSort.alphabetical:
        displayReminders.sort((a, b) => a.title.compareTo(b.title));
        break;
      case DashboardSort.pinnedFirst:
        ReminderSorter.sortPinnedFirst(displayReminders);
        break;
    }
    
    // Always put incomplete first unless filtering strictly by completed
    if (activeFilter != DashboardFilter.completed) {
      ReminderSorter.sortIncompleteFirst(displayReminders);
    }

    // Grouping logic for "Smart Sections"
    final Map<String, List<Reminder>> sections = {};

    if (activeFilter == DashboardFilter.archived) {
      sections['Archived'] = displayReminders;
    } else if (activeSort == DashboardSort.date || activeSort == DashboardSort.time) {
      final pinned = displayReminders.where((r) => r.isPinned).toList();
      final today = ReminderFilter.getToday(displayReminders).where((r) => !r.isPinned).toList();
      final tomorrow = ReminderFilter.getTomorrow(displayReminders).where((r) => !r.isPinned).toList();
      
      // This week (excluding today and tomorrow)
      final tomorrowDate = startOfToday.add(const Duration(days: 1));
      final thisWeek = ReminderFilter.getThisWeek(displayReminders).where((r) {
        if (r.isPinned) return false;
        if (r.date == null) return false;
        return r.date!.isAfter(tomorrowDate);
      }).toList();
      
      // Later (dates after this week, or no date)
      final endOfWeek = startOfToday.add(Duration(days: 7 - startOfToday.weekday));
      final later = displayReminders.where((r) {
        if (r.isPinned) return false;
        if (r.status == ReminderStatus.archived) return false;
        if (r.date == null) return true;
        return r.date!.isAfter(endOfWeek);
      }).toList();

      if (pinned.isNotEmpty) sections['📌 Pinned'] = pinned;
      if (today.isNotEmpty) sections['Today'] = today;
      if (tomorrow.isNotEmpty) sections['Tomorrow'] = tomorrow;
      if (thisWeek.isNotEmpty) sections['This Week'] = thisWeek;
      if (later.isNotEmpty) sections['Later'] = later;
    } else {
      String sortName = 'Priority';
      if (activeSort == DashboardSort.alphabetical) {
        sortName = 'A–Z';
      } else if (activeSort == DashboardSort.created) {
        sortName = 'Created Date';
      } else if (activeSort == DashboardSort.pinnedFirst) {
        sortName = 'Pinned First';
      }
      
      sections['All Nudges • Sorted by $sortName'] = displayReminders;
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _GlassAppBar(
        activeSort: activeSort,
        onSortSelected: (sort) => ref.read(activeSortProvider.notifier).state = sort,
        onSettingsTap: () => context.push('/settings'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                ExpandableSearch(
                  onChanged: (val) => ref.read(searchQueryProvider.notifier).state = val,
                ),
                Expanded(
                  child: displayReminders.isEmpty && reminders.isEmpty
                      ? EmptyState(
                          onAddNudge: () => context.push('/add_reminder'),
                        ).animate().fade(duration: 400.ms).scaleXY(begin: 0.9)
                      : CustomScrollView(
                          physics: const BouncingScrollPhysics(),
                          slivers: [
                            SliverToBoxAdapter(
                              child: HeroSection(
                                greeting: _getGreeting(),
                                completedToday: completedToday,
                                totalToday: todayReminders.length,
                                todayCount: todayReminders.length,
                                upcomingCount: upcomingReminders.length,
                                completedCount: completedReminders.length,
                                overdueCount: overdueReminders.length,
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: _buildFilterChips(context, ref, activeFilter),
                            ),
                            const SliverToBoxAdapter(child: SizedBox(height: 16)),
                            if (displayReminders.isEmpty)
                              SliverToBoxAdapter(
                                child: _StitchEmptyState(
                                  onLearnMore: () => context.push('/add_reminder'),
                                ),
                              )
                            else
                              ...sections.entries.map((entry) {
                                return SliverMainAxisGroup(
                                  slivers: [
                                    SliverToBoxAdapter(
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                                        child: Text(
                                          entry.key,
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                                color: Theme.of(context).colorScheme.primary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ).animate().fade(duration: 300.ms).slideY(begin: 0.2),
                                      ),
                                    ),
                                    SliverList(
                                      delegate: SliverChildBuilderDelegate(
                                        (context, index) {
                                           final reminder = entry.value[index];
                                          // Calculate stagger delay based on overall index
                                          final delayMs = 400 + (index * 50);
                                          return ReminderCard(
                                            reminder: reminder,
                                            onTap: () {
                                              context.push('/edit_reminder', extra: reminder);
                                            },
                                            onComplete: () {
                                              final wasCompleted = reminder.status.name == 'completed';
                                              notifier.toggleCompleted(reminder.id);
                                              SemanticsService.sendAnnouncement(
                                                View.of(context),
                                                wasCompleted
                                                    ? '${reminder.title} marked as pending'
                                                    : '${reminder.title} marked as complete',
                                                TextDirection.ltr,
                                              );
                                            },
                                            onPin: () => notifier.togglePinned(reminder.id),
                                            onArchive: () {
                                              if (reminder.status == ReminderStatus.archived) {
                                                notifier.restoreReminder(reminder.id);
                                                SemanticsService.sendAnnouncement(
                                                  View.of(context),
                                                  '${reminder.title} restored',
                                                  TextDirection.ltr,
                                                );
                                              } else {
                                                notifier.archiveReminder(reminder.id);
                                                SemanticsService.sendAnnouncement(
                                                  View.of(context),
                                                  '${reminder.title} archived',
                                                  TextDirection.ltr,
                                                );
                                              }
                                            },
                                            onDelete: () {
                                              notifier.deleteReminder(reminder.id);
                                              SemanticsService.sendAnnouncement(
                                                View.of(context),
                                                '${reminder.title} deleted',
                                                TextDirection.ltr,
                                              );
                                            },
                                          ).animate().fade(duration: 300.ms, delay: delayMs.ms).slideX(begin: 0.1);
                                        },
                                        childCount: entry.value.length,
                                      ),
                                    ),
                                  ],
                                );
                              }),
                            const SliverToBoxAdapter(child: SizedBox(height: 100)), // Space for FAB
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: AnimatedFab(
        label: 'Add Nudge',
        icon: Icons.add_rounded,
        onTap: () => context.push('/add_reminder'),
        onLongPress: () {
          QuickAddSheet.show(
            context,
            onSave: (reminder) {
              ref.read(reminderListProvider.notifier).addReminder(reminder);
            },
          );
        },
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, WidgetRef ref, DashboardFilter activeFilter) {
    final chips = [
      (DashboardFilter.all,       'All'),
      (DashboardFilter.today,     'Today'),
      (DashboardFilter.upcoming,  'Upcoming'),
      (DashboardFilter.completed, 'Completed'),
      (DashboardFilter.pinned,    'Pinned'),
      (DashboardFilter.overdue,   'Overdue'),
      (DashboardFilter.archived,  'Archived'),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Row(
        children: chips.map((entry) {
          final (filter, label) = entry;
          final isSelected = activeFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Semantics(
              label: '$label filter, ${isSelected ? 'selected' : 'not selected'}',
              excludeSemantics: true,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                child: GestureDetector(
                  onTap: () => ref.read(activeFilterProvider.notifier).state = filter,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary.withValues(alpha: 0.6)
                            : AppColors.outlineVariant.withValues(alpha: 0.6),
                        width: isSelected ? 1.5 : 1,
                      ),
                      boxShadow: isSelected
                          ? [BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.15),
                              blurRadius: 12,
                              spreadRadius: -2,
                            )]
                          : null,
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontFamily: 'Hanken Grotesk',
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

// ── Glassmorphism AppBar ───────────────────────────────────────────────────────

class _GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final DashboardSort activeSort;
  final ValueChanged<DashboardSort> onSortSelected;
  final VoidCallback onSettingsTap;

  const _GlassAppBar({
    required this.activeSort,
    required this.onSortSelected,
    required this.onSettingsTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: preferredSize.height + MediaQuery.of(context).padding.top,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top,
            left: 20,
            right: 8,
          ),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.80),
            border: Border(bottom: BorderSide(
              color: AppColors.outlineVariant.withValues(alpha: 0.2),
            )),
          ),
          child: Row(
            children: [
              Text(
                'My Nudge',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
              ),
              const Spacer(),
              // Sort
              PopupMenuButton<DashboardSort>(
                icon: Icon(Icons.sort_rounded, color: AppColors.onSurfaceVariant),
                onSelected: onSortSelected,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: AppColors.surfaceContainerHigh,
                itemBuilder: (context) => [
                  const PopupMenuItem(value: DashboardSort.date,         child: Text('Sort by Date')),
                  const PopupMenuItem(value: DashboardSort.time,         child: Text('Sort by Time')),
                  const PopupMenuItem(value: DashboardSort.priority,     child: Text('Sort by Priority')),
                  const PopupMenuItem(value: DashboardSort.created,      child: Text('Sort by Created')),
                  const PopupMenuItem(value: DashboardSort.alphabetical, child: Text('Sort Alphabetically')),
                  const PopupMenuItem(value: DashboardSort.pinnedFirst,  child: Text('Pinned First')),
                ],
              ),
              // Settings
              IconButton(
                icon: Icon(Icons.settings_outlined, color: AppColors.onSurfaceVariant),
                onPressed: onSettingsTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Stitch-spec empty state (spinning dashed ring + inbox icon) ───────────────

class _StitchEmptyState extends StatefulWidget {
  final VoidCallback onLearnMore;
  const _StitchEmptyState({required this.onLearnMore});

  @override
  State<_StitchEmptyState> createState() => _StitchEmptyStateState();
}

class _StitchEmptyStateState extends State<_StitchEmptyState>
    with SingleTickerProviderStateMixin {
  late AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(vsync: this, duration: const Duration(seconds: 20))
      ..repeat();
  }

  @override
  void dispose() { _spin.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Spinning dashed ring
          SizedBox(
            width: 96, height: 96,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceContainerLow,
                  ),
                  child: Icon(
                    Icons.inbox_rounded,
                    color: AppColors.outlineVariant,
                    size: 36,
                  ),
                ),
                RotationTransition(
                  turns: _spin,
                  child: Container(
                    width: 96, height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.outlineVariant.withValues(alpha: 0.35),
                        width: 1.5,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fade(duration: 400.ms).scale(begin: const Offset(0.8, 0.8)),

          const SizedBox(height: 24),

          Text(
            'No nudges found.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
            textAlign: TextAlign.center,
          ).animate().fade(duration: 400.ms, delay: 100.ms).slideY(begin: 0.2),

          const SizedBox(height: 8),

          Text(
            'Your timeline is clear. Take a moment to breathe or plan your next move.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ).animate().fade(duration: 400.ms, delay: 150.ms),

          const SizedBox(height: 16),

          GestureDetector(
            onTap: widget.onLearnMore,
            child: Text(
              'Add your first Nudge',
              style: TextStyle(
                fontFamily: 'Hanken Grotesk',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.primary,
                decoration: TextDecoration.underline,
                decorationColor: AppColors.primary,
              ),
            ),
          ).animate().fade(duration: 400.ms, delay: 200.ms),
        ],
      ),
    );
  }
}
