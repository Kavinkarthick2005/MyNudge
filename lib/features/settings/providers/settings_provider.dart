import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../models/reminder_priority.dart';

class AppSettings {
  final bool globalNotifications;
  final bool vibration;
  final String timeFormat; // '12h', '24h', 'system'
  final int defaultSnooze; // 5, 10, 15, 30
  final ReminderPriority defaultPriority;
  final String globalVoiceAnnouncements; // 'Off', 'HighPriority', 'All'

  AppSettings({
    this.globalNotifications = true,
    this.vibration = true,
    this.timeFormat = 'system',
    this.defaultSnooze = 10,
    this.defaultPriority = ReminderPriority.medium,
    this.globalVoiceAnnouncements = 'HighPriority',
  });

  AppSettings copyWith({
    bool? globalNotifications,
    bool? vibration,
    String? timeFormat,
    int? defaultSnooze,
    ReminderPriority? defaultPriority,
    String? globalVoiceAnnouncements,
  }) {
    return AppSettings(
      globalNotifications: globalNotifications ?? this.globalNotifications,
      vibration: vibration ?? this.vibration,
      timeFormat: timeFormat ?? this.timeFormat,
      defaultSnooze: defaultSnooze ?? this.defaultSnooze,
      defaultPriority: defaultPriority ?? this.defaultPriority,
      globalVoiceAnnouncements: globalVoiceAnnouncements ?? this.globalVoiceAnnouncements,
    );
  }
}

class SettingsNotifier extends StateNotifier<AppSettings> {
  final SharedPreferences _prefs;

  SettingsNotifier(this._prefs) : super(AppSettings()) {
    _loadSettings();
  }

  void _loadSettings() {
    state = AppSettings(
      globalNotifications: _prefs.getBool('globalNotifications') ?? true,
      vibration: _prefs.getBool('vibration') ?? true,
      timeFormat: _prefs.getString('timeFormat') ?? 'system',
      defaultSnooze: _prefs.getInt('defaultSnooze') ?? 10,
      defaultPriority: ReminderPriority.values.firstWhere(
        (e) => e.name == (_prefs.getString('defaultPriority') ?? 'medium'),
        orElse: () => ReminderPriority.medium,
      ),
      globalVoiceAnnouncements: _prefs.getString('globalVoiceAnnouncements') ?? 'HighPriority',
    );
  }

  Future<void> updateGlobalNotifications(bool value) async {
    await _prefs.setBool('globalNotifications', value);
    state = state.copyWith(globalNotifications: value);
  }

  Future<void> updateVibration(bool value) async {
    await _prefs.setBool('vibration', value);
    state = state.copyWith(vibration: value);
  }

  Future<void> updateTimeFormat(String value) async {
    await _prefs.setString('timeFormat', value);
    state = state.copyWith(timeFormat: value);
  }

  Future<void> updateDefaultSnooze(int value) async {
    await _prefs.setInt('defaultSnooze', value);
    state = state.copyWith(defaultSnooze: value);
  }

  Future<void> updateDefaultPriority(ReminderPriority value) async {
    await _prefs.setString('defaultPriority', value.name);
    state = state.copyWith(defaultPriority: value);
  }

  Future<void> updateGlobalVoiceAnnouncements(String value) async {
    await _prefs.setString('globalVoiceAnnouncements', value);
    state = state.copyWith(globalVoiceAnnouncements: value);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in ProviderScope');
});

final settingsProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsNotifier(prefs);
});
