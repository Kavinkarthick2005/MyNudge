import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../../models/reminder.dart';
import '../../models/reminder_category.dart';
import '../../models/reminder_priority.dart';
import '../../models/reminder_repeat.dart';
import '../../models/reminder_status.dart';
import '../../shared/widgets/category_selector.dart';
import '../../shared/widgets/color_picker_row.dart';
import '../../shared/widgets/icon_picker_sheet.dart';
import '../../shared/widgets/live_preview_card.dart';
import '../../shared/widgets/priority_selector.dart';
import '../../shared/widgets/quick_date_chips.dart';
import '../../shared/widgets/notification_preview_card.dart';
import 'providers/reminder_provider.dart';

enum ReminderFormMode {
  create,
  edit,
}

class AddReminderScreen extends ConsumerStatefulWidget {
  final ReminderFormMode mode;
  final Reminder? existingReminder;

  const AddReminderScreen({
    super.key,
    this.mode = ReminderFormMode.create,
    this.existingReminder,
  });

  @override
  ConsumerState<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends ConsumerState<AddReminderScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime? _selectedDate;
  int? _selectedHour;
  int? _selectedMinute;
  ReminderCategory _category = ReminderCategory.personal;
  ReminderPriority _priority = ReminderPriority.medium;
  ReminderRepeat _repeat = ReminderRepeat.none;
  int? _color;
  String? _icon;
  
  bool _notificationEnabled = true;
  bool _vibrate = true;
  bool _isPinned = false;
  bool _voiceAnnouncement = false;
  int _voiceRepeatInterval = 10;
  int _voiceMaxDuration = 60;
  final FlutterTts _flutterTts = FlutterTts();



  @override
  void initState() {
    super.initState();
    if (widget.mode == ReminderFormMode.edit && widget.existingReminder != null) {
      final r = widget.existingReminder!;
      _titleController.text = r.title;
      _descriptionController.text = r.description ?? '';
      _notesController.text = r.notes ?? '';
      _selectedDate = r.date;
      _selectedHour = r.hour;
      _selectedMinute = r.minute;
      _category = r.category;
      _priority = r.priority;
      _repeat = r.repeat;
      _color = r.color;
      _icon = r.icon;
      _notificationEnabled = r.notificationEnabled;
      _vibrate = r.vibrate;
      _isPinned = r.isPinned;
      _voiceAnnouncement = r.voiceAnnouncement;
      _voiceRepeatInterval = r.voiceRepeatInterval;
      _voiceMaxDuration = r.voiceMaxDuration;
    } else {
      final now = DateTime.now();
      _selectedDate = DateTime(now.year, now.month, now.day);
    }
    _titleController.addListener(_onFieldChanged);
    _descriptionController.addListener(_onFieldChanged);
    _notesController.addListener(_onFieldChanged);
  }

  bool _isDirty() {
    if (widget.mode == ReminderFormMode.create) {
      return _titleController.text.trim().isNotEmpty || 
             _descriptionController.text.trim().isNotEmpty || 
             _notesController.text.trim().isNotEmpty;
    }
    final r = widget.existingReminder!;
    return _titleController.text.trim() != r.title ||
           (_descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim()) != r.description ||
           (_notesController.text.trim().isEmpty ? null : _notesController.text.trim()) != r.notes ||
           _selectedDate != r.date ||
           _selectedHour != r.hour ||
           _selectedMinute != r.minute ||
           _category != r.category ||
           _priority != r.priority ||
           _repeat != r.repeat ||
           _color != r.color ||
           _icon != r.icon ||
           _notificationEnabled != r.notificationEnabled ||
           _vibrate != r.vibrate ||
           _isPinned != r.isPinned ||
           _voiceAnnouncement != r.voiceAnnouncement ||
           _voiceRepeatInterval != r.voiceRepeatInterval ||
           _voiceMaxDuration != r.voiceMaxDuration;
  }

  @override
  void dispose() {
    _flutterTts.stop();
    _titleController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    setState(() {}); // Update live preview and button state
  }

  void _previewVoice() async {
    final title = _titleController.text.trim();
    final notes = _notesController.text.trim();
    if (title.isEmpty) return;
    String textToSpeak = title;
    if (notes.isNotEmpty) {
      textToSpeak += ". $notes";
    }
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.speak(textToSpeak);
  }

  void _markChanged() {
    setState(() {});
  }

  bool _isValid() {
    final title = _titleController.text.trim();
    return title.isNotEmpty && title.length <= 100;
  }

  void _saveReminder() async {
    if (!_isValid() || (widget.mode == ReminderFormMode.edit && !_isDirty())) return;

    final isEdit = widget.mode == ReminderFormMode.edit;
    final id = isEdit ? widget.existingReminder!.id : const Uuid().v4();
    final createdAt = isEdit ? widget.existingReminder!.createdAt : DateTime.now();
    final status = isEdit ? widget.existingReminder!.status : ReminderStatus.pending;

    final newReminder = Reminder(
      id: id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
      date: _selectedDate,
      hour: _selectedHour,
      minute: _selectedMinute,
      category: _category,
      priority: _priority,
      repeat: _repeat,
      status: status,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      color: _color,
      icon: _icon,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      notificationEnabled: _notificationEnabled,
      vibrate: _vibrate,
      isPinned: _isPinned,
      voiceAnnouncement: _voiceAnnouncement,
      voiceRepeatInterval: _voiceRepeatInterval,
      voiceMaxDuration: _voiceMaxDuration,
    );

    // Save
    if (isEdit) {
      await ref.read(reminderListProvider.notifier).updateReminder(newReminder);
    } else {
      await ref.read(reminderListProvider.notifier).addReminder(newReminder);
    }

    if (!mounted) return;
    
    // Pop back
    context.pop();

    // Show SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isEdit ? 'Nudge updated ✓' : '✅ ${newReminder.title} added.'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: isEdit ? null : SnackBarAction(
          label: 'Undo',
          onPressed: () {
            ref.read(reminderListProvider.notifier).deleteReminder(newReminder.id);
          },
        ),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (!_isDirty()) return true;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.mode == ReminderFormMode.edit ? 'Discard changes?' : 'Discard this nudge?'),
        content: const Text("Your changes haven't been saved."),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    
    return result ?? false;
  }

  void _deleteReminder() async {
    if (widget.existingReminder == null) return;
    
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete nudge?'),
        content: const Text('This action cannot be undone here.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final r = widget.existingReminder!;
    await ref.read(reminderListProvider.notifier).deleteReminder(r.id);
    
    if (!mounted) return;
    context.pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Nudge deleted.'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            ref.read(reminderListProvider.notifier).addReminder(r);
          },
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (date != null) {
      _selectedDate = DateTime(date.year, date.month, date.day);
      _markChanged();
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedHour != null 
          ? TimeOfDay(hour: _selectedHour!, minute: _selectedMinute!) 
          : TimeOfDay.now(),
    );
    if (time != null) {
      _selectedHour = time.hour;
      _selectedMinute = time.minute;
      _markChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.mode == ReminderFormMode.edit ? 'Edit Nudge' : 'Add Nudge'),
          centerTitle: true,
          actions: [
            if (widget.mode == ReminderFormMode.edit)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: Theme.of(context).colorScheme.error,
                onPressed: _deleteReminder,
              ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                physics: const BouncingScrollPhysics(),
                children: [
                  LivePreviewCard(
                    title: _titleController.text.trim(),
                    date: _selectedDate,
                    hour: _selectedHour,
                    minute: _selectedMinute,
                    category: _category,
                    repeat: _repeat,
                    color: _color,
                    icon: _icon,
                  ),
                  const SizedBox(height: 16),
                  if (_notificationEnabled) ...[
                    NotificationPreviewCard(
                      title: _titleController.text.trim(),
                      description: _descriptionController.text.trim(),
                      date: _selectedDate,
                      hour: _selectedHour,
                      minute: _selectedMinute,
                    ),
                  ],
                  const SizedBox(height: 32),
                  
                  // What Section
                  Text(
                    'What',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _titleController,
                    autofocus: true,
                    maxLength: 100,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: 'What do you need to remember?',
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      counterText: '${_titleController.text.length} / 100',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descriptionController,
                    maxLength: 500,
                    maxLines: 3,
                    minLines: 1,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      hintText: 'Add more details...',
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      counterText: '',
                    ),
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // When Section
                  Text(
                    'When',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  QuickDateChips(
                    selectedDate: _selectedDate,
                    onDateSelected: (date) {
                      _selectedDate = date;
                      _markChanged();
                    },
                    onPickDateTap: _pickDate,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _selectedHour = null;
                            _selectedMinute = null;
                            _markChanged();
                          },
                          icon: Icon(
                            Icons.timer_off_outlined,
                            color: _selectedHour == null 
                                ? Theme.of(context).colorScheme.primary 
                                : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          label: Text('No Time'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(
                              color: _selectedHour == null 
                                  ? Theme.of(context).colorScheme.primary 
                                  : Theme.of(context).colorScheme.outlineVariant,
                            ),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickTime,
                          icon: Icon(
                            Icons.access_time,
                            color: _selectedHour != null 
                                ? Theme.of(context).colorScheme.primary 
                                : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          label: Text(
                            _selectedHour != null 
                                ? TimeOfDay(hour: _selectedHour!, minute: _selectedMinute!).format(context)
                                : 'Select Time',
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: BorderSide(
                              color: _selectedHour != null 
                                  ? Theme.of(context).colorScheme.primary 
                                  : Theme.of(context).colorScheme.outlineVariant,
                            ),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<ReminderRepeat>(
                    initialValue: _repeat,
                    decoration: InputDecoration(
                      labelText: 'Repeat',
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: ReminderRepeat.values.map((repeat) {
                      return DropdownMenuItem(
                        value: repeat,
                        child: Text(repeat.name.substring(0, 1).toUpperCase() + repeat.name.substring(1)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        _repeat = value;
                        _markChanged();
                      }
                    },
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Classification Section
                  Text(
                    'Classification',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  CategorySelector(
                    selectedCategory: _category,
                    onCategoryChanged: (cat) {
                      _category = cat;
                      _markChanged();
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Priority',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 8),
                  PrioritySelector(
                    selectedPriority: _priority,
                    onPriorityChanged: (pri) {
                      _priority = pri;
                      _markChanged();
                    },
                  ),
                  
                  const SizedBox(height: 32),

                  // Appearance Section
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  ColorPickerRow(
                    selectedColor: _color,
                    onColorChanged: (color) {
                      _color = color;
                      _markChanged();
                    },
                  ),
                  const SizedBox(height: 20),
                  ListTile(
                    onTap: () {
                      IconPickerSheet.show(
                        context,
                        selectedIcon: _icon,
                        onIconSelected: (icon) {
                          _icon = icon;
                          _markChanged();
                        },
                      );
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                    ),
                    leading: const Icon(Icons.stars_rounded),
                    title: const Text('Choose Icon'),
                    trailing: const Icon(Icons.chevron_right),
                  ),

                  const SizedBox(height: 32),
                  
                  // Options Section
                  Text(
                    'Options',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Notification Enabled'),
                    value: _notificationEnabled,
                    onChanged: (val) {
                      _notificationEnabled = val;
                      _markChanged();
                    },
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  SwitchListTile(
                    title: const Text('Vibration'),
                    value: _vibrate,
                    onChanged: (val) {
                      _vibrate = val;
                      _markChanged();
                    },
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  SwitchListTile(
                    title: const Text('Pin Reminder'),
                    value: _isPinned,
                    onChanged: (val) {
                      _isPinned = val;
                      _markChanged();
                    },
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  SwitchListTile(
                    title: const Text('🔊 Voice Reminder'),
                    subtitle: const Text('Read reminder aloud when it triggers'),
                    value: _voiceAnnouncement,
                    onChanged: (val) {
                      _voiceAnnouncement = val;
                      _markChanged();
                    },
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  if (_voiceAnnouncement) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            value: _voiceRepeatInterval,
                            decoration: InputDecoration(
                              labelText: 'Repeat every',
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                            ),
                            items: const [
                              DropdownMenuItem(value: 5, child: Text('5 seconds')),
                              DropdownMenuItem(value: 10, child: Text('10 seconds')),
                              DropdownMenuItem(value: 15, child: Text('15 seconds')),
                              DropdownMenuItem(value: 30, child: Text('30 seconds')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                _voiceRepeatInterval = val;
                                _markChanged();
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<int>(
                            value: _voiceMaxDuration,
                            decoration: InputDecoration(
                              labelText: 'Maximum duration',
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                            ),
                            items: const [
                              DropdownMenuItem(value: 30, child: Text('30 seconds')),
                              DropdownMenuItem(value: 60, child: Text('1 minute')),
                              DropdownMenuItem(value: 120, child: Text('2 minutes')),
                              DropdownMenuItem(value: 0, child: Text('Until stopped')),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                _voiceMaxDuration = val;
                                _markChanged();
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _previewVoice,
                            icon: const Icon(Icons.volume_up_rounded),
                            label: const Text('Preview Voice'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 32),
                  
                  // Notes Section
                  Text(
                    'Notes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    maxLines: 5,
                    minLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Any extra notes?',
                      filled: true,
                      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 80), // Extra space for scrolling above button
                ],
              ),
            ),
            
            // Sticky Bottom Button
            SafeArea(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.shadow.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: (!_isValid() || (widget.mode == ReminderFormMode.edit && !_isDirty())) ? null : _saveReminder,
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      widget.mode == ReminderFormMode.edit ? 'Save Changes' : 'Create Nudge',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
