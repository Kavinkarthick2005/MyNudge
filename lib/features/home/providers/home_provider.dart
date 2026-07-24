import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DashboardFilter {
  all,
  today,
  upcoming,
  completed,
  pinned,
  overdue,
  archived,
}

enum DashboardSort {
  date,
  time,
  priority,
  created,
  alphabetical,
  pinnedFirst
}

final activeFilterProvider = StateProvider<DashboardFilter>((ref) => DashboardFilter.today);
final activeSortProvider = StateProvider<DashboardSort>((ref) => DashboardSort.date);
final searchQueryProvider = StateProvider<String>((ref) => '');
