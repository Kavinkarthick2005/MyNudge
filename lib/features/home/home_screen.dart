import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/utils/reminder_filter.dart';
import '../../../core/utils/reminder_sorter.dart';
import '../../../models/reminder.dart';
import '../../../models/reminder_status.dart';
import '../reminder/providers/reminder_provider.dart';
import 'providers/home_provider.dart';
import 'widgets/hero_section.dart';
import 'widgets/horizontal_stats.dart';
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
    final overdueReminders = reminders.where((r) => 
      r.status == ReminderStatus.pending && 
      r.date != null && 
      r.date!.isBefore(startOfToday)
    ).toList();
    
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

    if (activeSort == DashboardSort.date || activeSort == DashboardSort.time) {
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
      appBar: AppBar(
        title: const Text('My Nudge'),
        actions: [
          PopupMenuButton<DashboardSort>(
            icon: const Icon(Icons.sort_rounded),
            onSelected: (sort) => ref.read(activeSortProvider.notifier).state = sort,
            itemBuilder: (context) => [
              const PopupMenuItem(value: DashboardSort.date, child: Text('Sort by Date')),
              const PopupMenuItem(value: DashboardSort.time, child: Text('Sort by Time')),
              const PopupMenuItem(value: DashboardSort.priority, child: Text('Sort by Priority')),
              const PopupMenuItem(value: DashboardSort.created, child: Text('Sort by Created')),
              const PopupMenuItem(value: DashboardSort.alphabetical, child: Text('Sort Alphabetically')),
              const PopupMenuItem(value: DashboardSort.pinnedFirst, child: Text('Pinned First')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
          const SizedBox(width: 8),
        ],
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
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 24.0),
                                child: HorizontalStats(
                                  todayCount: todayReminders.length,
                                  upcomingCount: upcomingReminders.length,
                                  completedCount: completedReminders.length,
                                  overdueCount: overdueReminders.length,
                                ),
                              ),
                            ),
                            SliverToBoxAdapter(
                              child: _buildFilterChips(context, ref, activeFilter),
                            ),
                            const SliverToBoxAdapter(child: SizedBox(height: 16)),
                            if (displayReminders.isEmpty)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.all(32.0),
                                  child: Center(
                                    child: Text(
                                      'No nudges found.',
                                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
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
                                              notifier.archiveReminder(reminder.id);
                                              SemanticsService.sendAnnouncement(
                                                View.of(context),
                                                '${reminder.title} archived',
                                                TextDirection.ltr,
                                              );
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
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: DashboardFilter.values.map((filter) {
          final isSelected = activeFilter == filter;
          String label = filter.name.substring(0, 1).toUpperCase() + filter.name.substring(1);
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: Semantics(
              label: '$label filter, ${isSelected ? 'selected' : 'not selected'}',
              excludeSemantics: true,
              child: ChoiceChip(
                label: Text(label),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    ref.read(activeFilterProvider.notifier).state = filter;
                  }
                },
                showCheckmark: false,
                selectedColor: Theme.of(context).colorScheme.primaryContainer,
                labelStyle: TextStyle(
                  color: isSelected
                      ? Theme.of(context).colorScheme.onPrimaryContainer
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ).animate(target: isSelected ? 1 : 0).scaleXY(begin: 1.0, end: 1.05, duration: 150.ms),
            ),
          );
        }).toList(),
      ),
    );
  }
}
