import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/reminder.dart';
import '../../models/reminder_category.dart';
import '../../models/reminder_priority.dart';
import '../../models/reminder_repeat.dart';
import '../../models/reminder_status.dart';
import 'providers/reminder_provider.dart';

class VoiceAlarmScreen extends ConsumerStatefulWidget {
  final String reminderId;

  const VoiceAlarmScreen({super.key, required this.reminderId});

  @override
  ConsumerState<VoiceAlarmScreen> createState() => _VoiceAlarmScreenState();
}

class _VoiceAlarmScreenState extends ConsumerState<VoiceAlarmScreen>
    with TickerProviderStateMixin {
  final FlutterTts _flutterTts = FlutterTts();
  Reminder? _reminder;
  bool _isSpeaking = false;
  Timer? _repeatTimer;
  Timer? _maxDurationTimer;

  // Animations
  late AnimationController _breatheController;
  late Animation<double> _breatheAnimation;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();

    // Breathing icon animation
    _breatheController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _breatheAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _breatheController, curve: Curves.easeInOut),
    );

    // Waveform animation controller
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _initTTS();
  }

  void _initTTS() async {
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);

    _flutterTts.setCompletionHandler(() {
      _isSpeaking = false;
      _scheduleNextSpeak();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadReminderAndStart();
    });
  }

  void _loadReminderAndStart() {
    final reminders = ref.read(reminderListProvider);
    try {
      _reminder = reminders.firstWhere((r) => r.id == widget.reminderId);
    } catch (e) {
      _reminder = Reminder(
        id: 'preview',
        title: 'Preview Nudge',
        description: 'This is a preview of your voice alarm.',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        voiceAnnouncement: true,
        voiceMaxDuration: 30,
      );
    }

    if (_reminder != null) {
      _speakLoop();

      if (_reminder!.voiceMaxDuration > 0) {
        _maxDurationTimer = Timer(
          Duration(seconds: _reminder!.voiceMaxDuration),
          () {
            _stopAndDismiss();
          },
        );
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
      if (mounted) _speakLoop();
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

  void _markComplete() async {
    if (_reminder == null) return;
    final updated = _reminder!.copyWith(status: ReminderStatus.completed);
    await ref.read(reminderListProvider.notifier).updateReminder(updated);
    _stopAndDismiss();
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

    await ref
        .read(reminderListProvider.notifier)
        .updateReminder(updatedReminder);
  }

  @override
  void dispose() {
    _breatheController.dispose();
    _waveController.dispose();
    _flutterTts.stop();
    _repeatTimer?.cancel();
    _maxDurationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reminder == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0A0A0A),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final cs = Theme.of(context).colorScheme;

    String timeStr = '';
    if (_reminder!.date != null) {
      timeStr = DateFormat('EEE, MMM d').format(_reminder!.date!);
    }
    if (_reminder!.hour != null && _reminder!.minute != null) {
      final tod = TimeOfDay(hour: _reminder!.hour!, minute: _reminder!.minute!);
      timeStr += timeStr.isNotEmpty
          ? ' • ${tod.format(context)}'
          : tod.format(context);
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // Subtle gradient overlay (top dark → transparent → bottom dark)
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x00000000),
                  Color(0xCC000000),
                ],
                stops: [0.0, 0.4, 1.0],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Header status bar mimic
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.alarm,
                            size: 18,
                            color: cs.onSurface.withValues(alpha: 0.6),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'NUDGE ALERT',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: cs.onSurface.withValues(alpha: 0.6),
                                  letterSpacing: 2,
                                ),
                          ),
                        ],
                      ),
                      Text(
                        TimeOfDay.now().format(context),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Central content
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Pulsing icon with glow
                      _buildPulsingIcon(cs),

                      const SizedBox(height: 32),

                      // Title
                      Text(
                        _reminder!.title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: cs.onSurface,
                            ),
                      ),

                      if (_reminder!.description != null &&
                          _reminder!.description!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          _reminder!.description!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: cs.onSurfaceVariant),
                        ),
                      ],

                      const SizedBox(height: 24),

                      // Metadata chips
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          if (timeStr.isNotEmpty)
                            _buildChip(
                              context,
                              cs,
                              Icons.calendar_today,
                              timeStr,
                              cs.primary,
                            ),
                          _buildChip(
                            context,
                            cs,
                            Icons.person_outline,
                            _reminder!.category.name[0].toUpperCase() +
                                _reminder!.category.name.substring(1),
                            cs.onSurface,
                          ),
                          _buildChip(
                            context,
                            cs,
                            Icons.priority_high,
                            _reminder!.priority.name[0].toUpperCase() +
                                _reminder!.priority.name.substring(1),
                            cs.primary,
                            isPrimary: true,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // Voice waveform indicator
                      _buildWaveform(cs),
                    ],
                  ),
                ),

                const Spacer(),

                // Action buttons
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                  child: Column(
                    children: [
                      // Primary: Mark as Completed
                      SizedBox(
                        width: double.infinity,
                        height: 64,
                        child: FilledButton.icon(
                          onPressed: _markComplete,
                          style: FilledButton.styleFrom(
                            backgroundColor: cs.primary,
                            foregroundColor: cs.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            elevation: 4,
                            shadowColor: cs.primary.withValues(alpha: 0.4),
                          ),
                          icon: const Icon(Icons.check_circle_outline),
                          label: const Text(
                            'Mark as Completed',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Secondary: Snooze + Stop
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: OutlinedButton.icon(
                                onPressed: _snooze,
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: cs.outline),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  backgroundColor: Colors.black.withValues(
                                    alpha: 0.4,
                                  ),
                                  foregroundColor: cs.onSurface,
                                ),
                                icon: const Icon(Icons.snooze, size: 20),
                                label: const Text('Snooze (10m)'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 56,
                              child: FilledButton.icon(
                                onPressed: _stopAndDismiss,
                                style: FilledButton.styleFrom(
                                  backgroundColor: cs.errorContainer,
                                  foregroundColor: cs.onErrorContainer,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.stop_circle_outlined,
                                  size: 20,
                                ),
                                label: const Text('Stop Alarm'),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Swipe-to-dismiss hint
                      Container(
                        width: 48,
                        height: 4,
                        decoration: BoxDecoration(
                          color: cs.onSurfaceVariant.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPulsingIcon(ColorScheme cs) {
    return AnimatedBuilder(
      animation: _breatheController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Glow layer
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.primary.withValues(
                  alpha: 0.08 * _breatheAnimation.value,
                ),
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(
                      alpha: 0.15 * _breatheAnimation.value,
                    ),
                    blurRadius: 60,
                    spreadRadius: 20,
                  ),
                ],
              ),
            ),
            // Icon container
            Transform.scale(
              scale: _breatheAnimation.value,
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.surfaceContainerHigh,
                  border: Border.all(
                    color: cs.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  Icons.notifications_active_rounded,
                  color: cs.primary,
                  size: 48,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildChip(
    BuildContext context,
    ColorScheme cs,
    IconData icon,
    String label,
    Color color, {
    bool isPrimary = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isPrimary
            ? cs.primary.withValues(alpha: 0.1)
            : cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(100),
        border: isPrimary
            ? Border.all(color: cs.primary.withValues(alpha: 0.2))
            : null,
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform(ColorScheme cs) {
    return Column(
      children: [
        AnimatedBuilder(
          animation: _waveController,
          builder: (context, _) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(5, (i) {
                final delays = [0.1, 0.3, 0.2, 0.4, 0.1];
                final phase = (_waveController.value + delays[i]) % 1.0;
                final height = 4.0 + 12.0 * sin(phase * pi).clamp(0.0, 1.0);
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 4,
                  height: height,
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(100),
                  ),
                );
              }),
            );
          },
        ),
        const SizedBox(height: 8),
        Text(
          'SPEAKING...',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: cs.onSurfaceVariant,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}
