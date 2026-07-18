import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import '../../models/reminder.dart';
import '../../models/reminder_status.dart';
import 'providers/reminder_provider.dart';

class VoiceAlarmScreen extends ConsumerStatefulWidget {
  final String reminderId;

  const VoiceAlarmScreen({super.key, required this.reminderId});

  @override
  ConsumerState<VoiceAlarmScreen> createState() => _VoiceAlarmScreenState();
}

class _VoiceAlarmScreenState extends ConsumerState<VoiceAlarmScreen> {
  final FlutterTts _flutterTts = FlutterTts();
  Reminder? _reminder;
  bool _isSpeaking = false;
  Timer? _repeatTimer;
  Timer? _maxDurationTimer;

  @override
  void initState() {
    super.initState();
    _initTTS();
  }

  void _initTTS() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);

    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      _scheduleNextSpeak();
    });

    // We delay fetching the reminder slightly to ensure providers are initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReminderAndStart();
    });
  }

  void _loadReminderAndStart() {
    final reminders = ref.read(reminderListProvider);
    try {
      _reminder = reminders.firstWhere((r) => r.id == widget.reminderId);
    } catch (e) {
      // Reminder not found, maybe already deleted
      _stopAndDismiss();
      return;
    }

    if (_reminder != null) {
      _speakLoop();

      if (_reminder!.voiceMaxDuration > 0) {
        _maxDurationTimer = Timer(Duration(seconds: _reminder!.voiceMaxDuration), () {
          _stopAndDismiss();
        });
      }
    }
  }

  void _speakLoop() async {
    if (!mounted || _reminder == null || _isSpeaking) return;

    String textToSpeak = _reminder!.title;
    if (_reminder!.notes != null && _reminder!.notes!.isNotEmpty) {
      textToSpeak += ". ${_reminder!.notes}";
    }

    _isSpeaking = true;
    await _flutterTts.speak(textToSpeak);
  }

  void _scheduleNextSpeak() {
    if (!mounted || _reminder == null) return;
    
    _repeatTimer?.cancel();
    _repeatTimer = Timer(Duration(seconds: _reminder!.voiceRepeatInterval), () {
      if (mounted) {
        _speakLoop();
      }
    });
  }

  void _stopAndDismiss() {
    _flutterTts.stop();
    _repeatTimer?.cancel();
    _maxDurationTimer?.cancel();
    
    if (mounted) {
      if (GoRouter.of(context).canPop()) {
        context.pop();
      } else {
        context.go('/home');
      }
    }
  }

  void _snooze() async {
    if (_reminder == null) return;
    
    _stopAndDismiss();
    
    final newTime = DateTime.now().add(const Duration(minutes: 10));
    final updatedReminder = _reminder!.copyWith(
      date: DateTime(newTime.year, newTime.month, newTime.day),
      hour: newTime.hour,
      minute: newTime.minute,
      status: ReminderStatus.pending,
    );
    
    await ref.read(reminderListProvider.notifier).updateReminder(updatedReminder);
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _repeatTimer?.cancel();
    _maxDurationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reminder == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black, // Distraction free alarm screen
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            const Icon(
              Icons.notifications_active_rounded,
              size: 80,
              color: Colors.white,
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                _reminder!.title.toUpperCase(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
            ),
            if (_reminder!.notes != null && _reminder!.notes!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0),
                child: Text(
                  _reminder!.notes!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
            ],
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
              decoration: BoxDecoration(
                color: Colors.grey.shade900,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: OutlinedButton(
                      onPressed: _snooze,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white30, width: 2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text(
                        'SNOOZE 10 MIN',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 64,
                    child: FilledButton(
                      onPressed: _stopAndDismiss,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      ),
                      child: const Text(
                        'STOP',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
