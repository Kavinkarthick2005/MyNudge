import '../../models/reminder.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/home_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/reminder/add_reminder_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/settings/notification_debug_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/reminder/voice_alarm_screen.dart';
import '../../features/splash/splash_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/add_reminder',
      builder: (context, state) => const AddReminderScreen(mode: ReminderFormMode.create),
    ),
    GoRoute(
      path: '/edit_reminder',
      builder: (context, state) {
        final reminder = state.extra as Reminder?;
        return AddReminderScreen(
          mode: ReminderFormMode.edit,
          existingReminder: reminder,
        );
      },
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
    GoRoute(
      path: '/notification_debug',
      builder: (context, state) => const NotificationDebugScreen(),
    ),
    GoRoute(
      path: '/voice_alarm/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return VoiceAlarmScreen(reminderId: id);
      },
    ),
  ],
);
