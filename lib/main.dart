import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'features/reminder/providers/reminder_provider.dart';
import 'models/reminder_adapter.dart';

import 'models/reminder_category.dart';
import 'models/reminder_priority.dart';
import 'models/reminder_repeat.dart';
import 'models/reminder_status.dart';
import 'services/reminder_repository.dart';
import 'services/notification_service.dart';
import 'services/home_widget_service.dart';
import 'services/local_telemetry.dart';
import 'core/database/database_migration.dart';
import 'models/notification_event.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/settings/providers/settings_provider.dart';

import 'package:home_widget/home_widget.dart';

@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? uri) async {
  if (uri?.host == 'widget' && uri?.path == '/complete') {
    final id = uri?.queryParameters['id'];
    if (id != null) {
      await Hive.initFlutter();
      
      if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(ReminderCategoryAdapter());
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(ReminderPriorityAdapter());
      if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(ReminderRepeatAdapter());
      if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(ReminderStatusAdapter());
      if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(ReminderAdapter());
      
      final notificationService = NotificationService();
      await notificationService.init();
      
      final homeWidgetService = HomeWidgetService();
      
      final repository = ReminderRepository(notificationService, homeWidgetService);
      await repository.init();
      
      await repository.toggleCompleted(id);
    }
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Global error handlers (Phase 5 — Crash Safety) ──────────────────────
  FlutterError.onError = (FlutterErrorDetails details) {
    // Log to console in debug; in release this is silent but keeps app alive.
    if (kDebugMode) {
      FlutterError.dumpErrorToConsole(details);
    }
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      // ignore: avoid_print
      print('[PlatformDispatcher] Uncaught error: $error\n$stack');
    }
    // Return true to prevent the error from propagating and crashing the app.
    return true;
  };
  // ────────────────────────────────────────────────────────────────────────
  if (!kIsWeb) {
    HomeWidget.registerInteractivityCallback(backgroundCallback);
  }
  
  await Hive.initFlutter();
  
  Hive.registerAdapter(ReminderCategoryAdapter());
  Hive.registerAdapter(ReminderPriorityAdapter());
  Hive.registerAdapter(ReminderRepeatAdapter());
  Hive.registerAdapter(ReminderStatusAdapter());
  Hive.registerAdapter(ReminderAdapter());
  Hive.registerAdapter(NotificationEventAdapter());
  
  await Hive.openBox<NotificationEvent>('notification_events');
  
  final notificationService = NotificationService();
  await notificationService.init();
  
  final homeWidgetService = HomeWidgetService();
  await homeWidgetService.init();
  
  final repository = ReminderRepository(notificationService, homeWidgetService);
  await repository.init();

  // ── Database migration (runs before any data access) ─────────────────────
  await DatabaseMigration.runIfNeeded(repository);
  // ─────────────────────────────────────────────────────────────────────────

  // ── Local telemetry — record this app start ───────────────────────────────
  await LocalTelemetry.recordAppStart();
  // ─────────────────────────────────────────────────────────────────────────

  // ── Debug-only: auto-seed sample data when DB is empty (Phase 7) ─────────
  if (kDebugMode) {
    await repository.seedSampleData();
  }
  // ─────────────────────────────────────────────────────────────────────────

  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        reminderRepositoryProvider.overrideWithValue(repository),
      ],
      child: const MyNudgeApp(),
    ),
  );
}

class MyNudgeApp extends ConsumerStatefulWidget {
  const MyNudgeApp({super.key});

  @override
  ConsumerState<MyNudgeApp> createState() => _MyNudgeAppState();
}

class _MyNudgeAppState extends ConsumerState<MyNudgeApp> {
  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      HomeWidget.widgetClicked.listen(_handleDeepLink);
      _checkForInitialUri();
    }
  }

  Future<void> _checkForInitialUri() async {
    final uri = await HomeWidget.initiallyLaunchedFromHomeWidget();
    if (uri != null) {
      _handleDeepLink(uri);
    }
  }

  void _handleDeepLink(Uri? uri) {
    if (uri == null) return;
    if (uri.host == 'widget') {
      if (uri.path == '/add') {
        appRouter.push('/add_reminder');
      } else if (uri.path == '/edit') {
        final id = uri.queryParameters['id'];
        if (id != null) {
          appRouter.push('/edit_reminder/$id');
        }
      } else if (uri.path == '/dashboard') {
        appRouter.go('/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'My Nudge',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
