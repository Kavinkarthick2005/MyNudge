// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reminder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$Reminder {
  @HiveField(0)
  String get id => throw _privateConstructorUsedError;
  @HiveField(1)
  String get title => throw _privateConstructorUsedError;
  @HiveField(2)
  String? get description => throw _privateConstructorUsedError;
  @HiveField(3)
  DateTime? get date => throw _privateConstructorUsedError;
  @HiveField(4)
  int? get hour => throw _privateConstructorUsedError;
  @HiveField(5)
  int? get minute => throw _privateConstructorUsedError;
  @HiveField(6)
  ReminderCategory get category => throw _privateConstructorUsedError;
  @HiveField(7)
  ReminderPriority get priority => throw _privateConstructorUsedError;
  @HiveField(8)
  ReminderRepeat get repeat => throw _privateConstructorUsedError;
  @HiveField(9)
  ReminderStatus get status => throw _privateConstructorUsedError;
  @HiveField(10)
  List<String> get tags => throw _privateConstructorUsedError;
  @HiveField(11)
  bool get isPinned => throw _privateConstructorUsedError;
  @HiveField(12)
  DateTime get createdAt => throw _privateConstructorUsedError;
  @HiveField(13)
  DateTime get updatedAt => throw _privateConstructorUsedError;
  @HiveField(14)
  int? get color => throw _privateConstructorUsedError;
  @HiveField(15)
  String? get icon => throw _privateConstructorUsedError;
  @HiveField(16)
  String? get notes => throw _privateConstructorUsedError;
  @HiveField(17)
  bool get notificationEnabled => throw _privateConstructorUsedError;
  @HiveField(18)
  bool get vibrate => throw _privateConstructorUsedError;
  @HiveField(19)
  String? get sound => throw _privateConstructorUsedError;
  @HiveField(20)
  bool get isArchived => throw _privateConstructorUsedError;
  @HiveField(21)
  DateTime? get completedAt => throw _privateConstructorUsedError;
  @HiveField(22)
  DateTime? get lastTriggeredAt => throw _privateConstructorUsedError;
  @HiveField(23)
  String? get cloudId => throw _privateConstructorUsedError;
  @HiveField(24)
  bool get voiceAnnouncement => throw _privateConstructorUsedError;
  @HiveField(25)
  int get voiceRepeatInterval =>
      throw _privateConstructorUsedError; // 5, 10, 15, 30 seconds
  @HiveField(26)
  int get voiceMaxDuration => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ReminderCopyWith<Reminder> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReminderCopyWith<$Res> {
  factory $ReminderCopyWith(Reminder value, $Res Function(Reminder) then) =
      _$ReminderCopyWithImpl<$Res, Reminder>;
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String title,
      @HiveField(2) String? description,
      @HiveField(3) DateTime? date,
      @HiveField(4) int? hour,
      @HiveField(5) int? minute,
      @HiveField(6) ReminderCategory category,
      @HiveField(7) ReminderPriority priority,
      @HiveField(8) ReminderRepeat repeat,
      @HiveField(9) ReminderStatus status,
      @HiveField(10) List<String> tags,
      @HiveField(11) bool isPinned,
      @HiveField(12) DateTime createdAt,
      @HiveField(13) DateTime updatedAt,
      @HiveField(14) int? color,
      @HiveField(15) String? icon,
      @HiveField(16) String? notes,
      @HiveField(17) bool notificationEnabled,
      @HiveField(18) bool vibrate,
      @HiveField(19) String? sound,
      @HiveField(20) bool isArchived,
      @HiveField(21) DateTime? completedAt,
      @HiveField(22) DateTime? lastTriggeredAt,
      @HiveField(23) String? cloudId,
      @HiveField(24) bool voiceAnnouncement,
      @HiveField(25) int voiceRepeatInterval,
      @HiveField(26) int voiceMaxDuration});
}

/// @nodoc
class _$ReminderCopyWithImpl<$Res, $Val extends Reminder>
    implements $ReminderCopyWith<$Res> {
  _$ReminderCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? date = freezed,
    Object? hour = freezed,
    Object? minute = freezed,
    Object? category = null,
    Object? priority = null,
    Object? repeat = null,
    Object? status = null,
    Object? tags = null,
    Object? isPinned = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? color = freezed,
    Object? icon = freezed,
    Object? notes = freezed,
    Object? notificationEnabled = null,
    Object? vibrate = null,
    Object? sound = freezed,
    Object? isArchived = null,
    Object? completedAt = freezed,
    Object? lastTriggeredAt = freezed,
    Object? cloudId = freezed,
    Object? voiceAnnouncement = null,
    Object? voiceRepeatInterval = null,
    Object? voiceMaxDuration = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      date: freezed == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      hour: freezed == hour
          ? _value.hour
          : hour // ignore: cast_nullable_to_non_nullable
              as int?,
      minute: freezed == minute
          ? _value.minute
          : minute // ignore: cast_nullable_to_non_nullable
              as int?,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as ReminderCategory,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as ReminderPriority,
      repeat: null == repeat
          ? _value.repeat
          : repeat // ignore: cast_nullable_to_non_nullable
              as ReminderRepeat,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as ReminderStatus,
      tags: null == tags
          ? _value.tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isPinned: null == isPinned
          ? _value.isPinned
          : isPinned // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      color: freezed == color
          ? _value.color
          : color // ignore: cast_nullable_to_non_nullable
              as int?,
      icon: freezed == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      notificationEnabled: null == notificationEnabled
          ? _value.notificationEnabled
          : notificationEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      vibrate: null == vibrate
          ? _value.vibrate
          : vibrate // ignore: cast_nullable_to_non_nullable
              as bool,
      sound: freezed == sound
          ? _value.sound
          : sound // ignore: cast_nullable_to_non_nullable
              as String?,
      isArchived: null == isArchived
          ? _value.isArchived
          : isArchived // ignore: cast_nullable_to_non_nullable
              as bool,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastTriggeredAt: freezed == lastTriggeredAt
          ? _value.lastTriggeredAt
          : lastTriggeredAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      cloudId: freezed == cloudId
          ? _value.cloudId
          : cloudId // ignore: cast_nullable_to_non_nullable
              as String?,
      voiceAnnouncement: null == voiceAnnouncement
          ? _value.voiceAnnouncement
          : voiceAnnouncement // ignore: cast_nullable_to_non_nullable
              as bool,
      voiceRepeatInterval: null == voiceRepeatInterval
          ? _value.voiceRepeatInterval
          : voiceRepeatInterval // ignore: cast_nullable_to_non_nullable
              as int,
      voiceMaxDuration: null == voiceMaxDuration
          ? _value.voiceMaxDuration
          : voiceMaxDuration // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReminderImplCopyWith<$Res>
    implements $ReminderCopyWith<$Res> {
  factory _$$ReminderImplCopyWith(
          _$ReminderImpl value, $Res Function(_$ReminderImpl) then) =
      __$$ReminderImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String title,
      @HiveField(2) String? description,
      @HiveField(3) DateTime? date,
      @HiveField(4) int? hour,
      @HiveField(5) int? minute,
      @HiveField(6) ReminderCategory category,
      @HiveField(7) ReminderPriority priority,
      @HiveField(8) ReminderRepeat repeat,
      @HiveField(9) ReminderStatus status,
      @HiveField(10) List<String> tags,
      @HiveField(11) bool isPinned,
      @HiveField(12) DateTime createdAt,
      @HiveField(13) DateTime updatedAt,
      @HiveField(14) int? color,
      @HiveField(15) String? icon,
      @HiveField(16) String? notes,
      @HiveField(17) bool notificationEnabled,
      @HiveField(18) bool vibrate,
      @HiveField(19) String? sound,
      @HiveField(20) bool isArchived,
      @HiveField(21) DateTime? completedAt,
      @HiveField(22) DateTime? lastTriggeredAt,
      @HiveField(23) String? cloudId,
      @HiveField(24) bool voiceAnnouncement,
      @HiveField(25) int voiceRepeatInterval,
      @HiveField(26) int voiceMaxDuration});
}

/// @nodoc
class __$$ReminderImplCopyWithImpl<$Res>
    extends _$ReminderCopyWithImpl<$Res, _$ReminderImpl>
    implements _$$ReminderImplCopyWith<$Res> {
  __$$ReminderImplCopyWithImpl(
      _$ReminderImpl _value, $Res Function(_$ReminderImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? description = freezed,
    Object? date = freezed,
    Object? hour = freezed,
    Object? minute = freezed,
    Object? category = null,
    Object? priority = null,
    Object? repeat = null,
    Object? status = null,
    Object? tags = null,
    Object? isPinned = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? color = freezed,
    Object? icon = freezed,
    Object? notes = freezed,
    Object? notificationEnabled = null,
    Object? vibrate = null,
    Object? sound = freezed,
    Object? isArchived = null,
    Object? completedAt = freezed,
    Object? lastTriggeredAt = freezed,
    Object? cloudId = freezed,
    Object? voiceAnnouncement = null,
    Object? voiceRepeatInterval = null,
    Object? voiceMaxDuration = null,
  }) {
    return _then(_$ReminderImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      title: null == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      date: freezed == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      hour: freezed == hour
          ? _value.hour
          : hour // ignore: cast_nullable_to_non_nullable
              as int?,
      minute: freezed == minute
          ? _value.minute
          : minute // ignore: cast_nullable_to_non_nullable
              as int?,
      category: null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as ReminderCategory,
      priority: null == priority
          ? _value.priority
          : priority // ignore: cast_nullable_to_non_nullable
              as ReminderPriority,
      repeat: null == repeat
          ? _value.repeat
          : repeat // ignore: cast_nullable_to_non_nullable
              as ReminderRepeat,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as ReminderStatus,
      tags: null == tags
          ? _value._tags
          : tags // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isPinned: null == isPinned
          ? _value.isPinned
          : isPinned // ignore: cast_nullable_to_non_nullable
              as bool,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      color: freezed == color
          ? _value.color
          : color // ignore: cast_nullable_to_non_nullable
              as int?,
      icon: freezed == icon
          ? _value.icon
          : icon // ignore: cast_nullable_to_non_nullable
              as String?,
      notes: freezed == notes
          ? _value.notes
          : notes // ignore: cast_nullable_to_non_nullable
              as String?,
      notificationEnabled: null == notificationEnabled
          ? _value.notificationEnabled
          : notificationEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      vibrate: null == vibrate
          ? _value.vibrate
          : vibrate // ignore: cast_nullable_to_non_nullable
              as bool,
      sound: freezed == sound
          ? _value.sound
          : sound // ignore: cast_nullable_to_non_nullable
              as String?,
      isArchived: null == isArchived
          ? _value.isArchived
          : isArchived // ignore: cast_nullable_to_non_nullable
              as bool,
      completedAt: freezed == completedAt
          ? _value.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      lastTriggeredAt: freezed == lastTriggeredAt
          ? _value.lastTriggeredAt
          : lastTriggeredAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      cloudId: freezed == cloudId
          ? _value.cloudId
          : cloudId // ignore: cast_nullable_to_non_nullable
              as String?,
      voiceAnnouncement: null == voiceAnnouncement
          ? _value.voiceAnnouncement
          : voiceAnnouncement // ignore: cast_nullable_to_non_nullable
              as bool,
      voiceRepeatInterval: null == voiceRepeatInterval
          ? _value.voiceRepeatInterval
          : voiceRepeatInterval // ignore: cast_nullable_to_non_nullable
              as int,
      voiceMaxDuration: null == voiceMaxDuration
          ? _value.voiceMaxDuration
          : voiceMaxDuration // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$ReminderImpl extends _Reminder {
  const _$ReminderImpl(
      {@HiveField(0) required this.id,
      @HiveField(1) required this.title,
      @HiveField(2) this.description,
      @HiveField(3) this.date,
      @HiveField(4) this.hour,
      @HiveField(5) this.minute,
      @HiveField(6) required this.category,
      @HiveField(7) required this.priority,
      @HiveField(8) required this.repeat,
      @HiveField(9) required this.status,
      @HiveField(10) final List<String> tags = const [],
      @HiveField(11) this.isPinned = false,
      @HiveField(12) required this.createdAt,
      @HiveField(13) required this.updatedAt,
      @HiveField(14) this.color,
      @HiveField(15) this.icon,
      @HiveField(16) this.notes,
      @HiveField(17) this.notificationEnabled = true,
      @HiveField(18) this.vibrate = true,
      @HiveField(19) this.sound,
      @HiveField(20) this.isArchived = false,
      @HiveField(21) this.completedAt,
      @HiveField(22) this.lastTriggeredAt,
      @HiveField(23) this.cloudId,
      @HiveField(24) this.voiceAnnouncement = false,
      @HiveField(25) this.voiceRepeatInterval = 10,
      @HiveField(26) this.voiceMaxDuration = 60})
      : _tags = tags,
        super._();

  @override
  @HiveField(0)
  final String id;
  @override
  @HiveField(1)
  final String title;
  @override
  @HiveField(2)
  final String? description;
  @override
  @HiveField(3)
  final DateTime? date;
  @override
  @HiveField(4)
  final int? hour;
  @override
  @HiveField(5)
  final int? minute;
  @override
  @HiveField(6)
  final ReminderCategory category;
  @override
  @HiveField(7)
  final ReminderPriority priority;
  @override
  @HiveField(8)
  final ReminderRepeat repeat;
  @override
  @HiveField(9)
  final ReminderStatus status;
  final List<String> _tags;
  @override
  @JsonKey()
  @HiveField(10)
  List<String> get tags {
    if (_tags is EqualUnmodifiableListView) return _tags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tags);
  }

  @override
  @JsonKey()
  @HiveField(11)
  final bool isPinned;
  @override
  @HiveField(12)
  final DateTime createdAt;
  @override
  @HiveField(13)
  final DateTime updatedAt;
  @override
  @HiveField(14)
  final int? color;
  @override
  @HiveField(15)
  final String? icon;
  @override
  @HiveField(16)
  final String? notes;
  @override
  @JsonKey()
  @HiveField(17)
  final bool notificationEnabled;
  @override
  @JsonKey()
  @HiveField(18)
  final bool vibrate;
  @override
  @HiveField(19)
  final String? sound;
  @override
  @JsonKey()
  @HiveField(20)
  final bool isArchived;
  @override
  @HiveField(21)
  final DateTime? completedAt;
  @override
  @HiveField(22)
  final DateTime? lastTriggeredAt;
  @override
  @HiveField(23)
  final String? cloudId;
  @override
  @JsonKey()
  @HiveField(24)
  final bool voiceAnnouncement;
  @override
  @JsonKey()
  @HiveField(25)
  final int voiceRepeatInterval;
// 5, 10, 15, 30 seconds
  @override
  @JsonKey()
  @HiveField(26)
  final int voiceMaxDuration;

  @override
  String toString() {
    return 'Reminder(id: $id, title: $title, description: $description, date: $date, hour: $hour, minute: $minute, category: $category, priority: $priority, repeat: $repeat, status: $status, tags: $tags, isPinned: $isPinned, createdAt: $createdAt, updatedAt: $updatedAt, color: $color, icon: $icon, notes: $notes, notificationEnabled: $notificationEnabled, vibrate: $vibrate, sound: $sound, isArchived: $isArchived, completedAt: $completedAt, lastTriggeredAt: $lastTriggeredAt, cloudId: $cloudId, voiceAnnouncement: $voiceAnnouncement, voiceRepeatInterval: $voiceRepeatInterval, voiceMaxDuration: $voiceMaxDuration)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReminderImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.date, date) || other.date == date) &&
            (identical(other.hour, hour) || other.hour == hour) &&
            (identical(other.minute, minute) || other.minute == minute) &&
            (identical(other.category, category) ||
                other.category == category) &&
            (identical(other.priority, priority) ||
                other.priority == priority) &&
            (identical(other.repeat, repeat) || other.repeat == repeat) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other._tags, _tags) &&
            (identical(other.isPinned, isPinned) ||
                other.isPinned == isPinned) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.color, color) || other.color == color) &&
            (identical(other.icon, icon) || other.icon == icon) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.notificationEnabled, notificationEnabled) ||
                other.notificationEnabled == notificationEnabled) &&
            (identical(other.vibrate, vibrate) || other.vibrate == vibrate) &&
            (identical(other.sound, sound) || other.sound == sound) &&
            (identical(other.isArchived, isArchived) ||
                other.isArchived == isArchived) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.lastTriggeredAt, lastTriggeredAt) ||
                other.lastTriggeredAt == lastTriggeredAt) &&
            (identical(other.cloudId, cloudId) || other.cloudId == cloudId) &&
            (identical(other.voiceAnnouncement, voiceAnnouncement) ||
                other.voiceAnnouncement == voiceAnnouncement) &&
            (identical(other.voiceRepeatInterval, voiceRepeatInterval) ||
                other.voiceRepeatInterval == voiceRepeatInterval) &&
            (identical(other.voiceMaxDuration, voiceMaxDuration) ||
                other.voiceMaxDuration == voiceMaxDuration));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        id,
        title,
        description,
        date,
        hour,
        minute,
        category,
        priority,
        repeat,
        status,
        const DeepCollectionEquality().hash(_tags),
        isPinned,
        createdAt,
        updatedAt,
        color,
        icon,
        notes,
        notificationEnabled,
        vibrate,
        sound,
        isArchived,
        completedAt,
        lastTriggeredAt,
        cloudId,
        voiceAnnouncement,
        voiceRepeatInterval,
        voiceMaxDuration
      ]);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReminderImplCopyWith<_$ReminderImpl> get copyWith =>
      __$$ReminderImplCopyWithImpl<_$ReminderImpl>(this, _$identity);
}

abstract class _Reminder extends Reminder {
  const factory _Reminder(
      {@HiveField(0) required final String id,
      @HiveField(1) required final String title,
      @HiveField(2) final String? description,
      @HiveField(3) final DateTime? date,
      @HiveField(4) final int? hour,
      @HiveField(5) final int? minute,
      @HiveField(6) required final ReminderCategory category,
      @HiveField(7) required final ReminderPriority priority,
      @HiveField(8) required final ReminderRepeat repeat,
      @HiveField(9) required final ReminderStatus status,
      @HiveField(10) final List<String> tags,
      @HiveField(11) final bool isPinned,
      @HiveField(12) required final DateTime createdAt,
      @HiveField(13) required final DateTime updatedAt,
      @HiveField(14) final int? color,
      @HiveField(15) final String? icon,
      @HiveField(16) final String? notes,
      @HiveField(17) final bool notificationEnabled,
      @HiveField(18) final bool vibrate,
      @HiveField(19) final String? sound,
      @HiveField(20) final bool isArchived,
      @HiveField(21) final DateTime? completedAt,
      @HiveField(22) final DateTime? lastTriggeredAt,
      @HiveField(23) final String? cloudId,
      @HiveField(24) final bool voiceAnnouncement,
      @HiveField(25) final int voiceRepeatInterval,
      @HiveField(26) final int voiceMaxDuration}) = _$ReminderImpl;
  const _Reminder._() : super._();

  @override
  @HiveField(0)
  String get id;
  @override
  @HiveField(1)
  String get title;
  @override
  @HiveField(2)
  String? get description;
  @override
  @HiveField(3)
  DateTime? get date;
  @override
  @HiveField(4)
  int? get hour;
  @override
  @HiveField(5)
  int? get minute;
  @override
  @HiveField(6)
  ReminderCategory get category;
  @override
  @HiveField(7)
  ReminderPriority get priority;
  @override
  @HiveField(8)
  ReminderRepeat get repeat;
  @override
  @HiveField(9)
  ReminderStatus get status;
  @override
  @HiveField(10)
  List<String> get tags;
  @override
  @HiveField(11)
  bool get isPinned;
  @override
  @HiveField(12)
  DateTime get createdAt;
  @override
  @HiveField(13)
  DateTime get updatedAt;
  @override
  @HiveField(14)
  int? get color;
  @override
  @HiveField(15)
  String? get icon;
  @override
  @HiveField(16)
  String? get notes;
  @override
  @HiveField(17)
  bool get notificationEnabled;
  @override
  @HiveField(18)
  bool get vibrate;
  @override
  @HiveField(19)
  String? get sound;
  @override
  @HiveField(20)
  bool get isArchived;
  @override
  @HiveField(21)
  DateTime? get completedAt;
  @override
  @HiveField(22)
  DateTime? get lastTriggeredAt;
  @override
  @HiveField(23)
  String? get cloudId;
  @override
  @HiveField(24)
  bool get voiceAnnouncement;
  @override
  @HiveField(25)
  int get voiceRepeatInterval;
  @override // 5, 10, 15, 30 seconds
  @HiveField(26)
  int get voiceMaxDuration;
  @override
  @JsonKey(ignore: true)
  _$$ReminderImplCopyWith<_$ReminderImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
