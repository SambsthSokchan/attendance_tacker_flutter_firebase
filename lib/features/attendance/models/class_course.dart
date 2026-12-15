import 'package:material_ui/material_ui.dart';

/// Attendance outcome for a single class session.
enum AttendanceStatus { present, late, absent, cancelled }

/// Standing tier relative to a course's minimum attendance goal.
enum AttendanceStanding { safe, warning, danger }

/// A single recorded attendance entry for a class session.
class AttendanceRecord {
  const AttendanceRecord({
    required this.date,
    required this.status,
    this.note,
  });

  final DateTime date;
  final AttendanceStatus status;
  final String? note;

  Map<String, dynamic> toMap() => {
        'date': date.toIso8601String(),
        'status': status.name,
        if (note != null) 'note': note,
      };

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    final statusName = map['status'] as String? ?? 'present';
    final status = AttendanceStatus.values.firstWhere(
      (s) => s.name == statusName,
      orElse: () => AttendanceStatus.present,
    );
    return AttendanceRecord(
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      status: status,
      note: map['note'] as String?,
    );
  }
}

/// Course metadata and attendance history for a student's class.
class ClassCourse {
  const ClassCourse({
    required this.id,
    required this.name,
    required this.code,
    required this.days,
    required this.time,
    required this.color,
    this.room = 'Room 204',
    this.totalClasses = 40,
    this.minGoal = 75,
    this.records = const [],
  });

  final String id;
  final String name;
  final String code;
  final List<String> days;
  final String time;
  final Color color;
  final String room;
  final int totalClasses;
  final int minGoal;
  final List<AttendanceRecord> records;

  String get daysLabel => days.join(', ');

  int get totalSessions =>
      records.where((r) => r.status != AttendanceStatus.cancelled).length;

  int get presentCount =>
      records.where((r) => r.status == AttendanceStatus.present).length;

  int get lateCount =>
      records.where((r) => r.status == AttendanceStatus.late).length;

  int get absentCount =>
      records.where((r) => r.status == AttendanceStatus.absent).length;

  int get cancelledCount =>
      records.where((r) => r.status == AttendanceStatus.cancelled).length;

  int get classesLeft {
    final left = totalClasses - totalSessions;
    return left > 0 ? left : 0;
  }

  /// Present and late sessions count as attended.
  int get attendedCount => presentCount + lateCount;

  double get attendanceRate =>
      totalSessions == 0 ? 1.0 : attendedCount / totalSessions;

  int get attendancePercentage => (attendanceRate * 100).round();

  bool get meetsGoal => attendancePercentage >= minGoal;

  AttendanceStanding get standing {
    if (attendancePercentage >= minGoal + 5) return AttendanceStanding.safe;
    if (attendancePercentage >= minGoal) return AttendanceStanding.warning;
    return AttendanceStanding.danger;
  }

  ClassCourse copyWith({
    String? id,
    String? name,
    String? code,
    List<String>? days,
    String? time,
    Color? color,
    String? room,
    int? totalClasses,
    int? minGoal,
    List<AttendanceRecord>? records,
  }) {
    return ClassCourse(
      id: id ?? this.id,
      name: name ?? this.name,
      code: code ?? this.code,
      days: days ?? this.days,
      time: time ?? this.time,
      color: color ?? this.color,
      room: room ?? this.room,
      totalClasses: totalClasses ?? this.totalClasses,
      minGoal: minGoal ?? this.minGoal,
      records: records ?? this.records,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'code': code,
        'days': days,
        'time': time,
        'colorValue': color.toARGB32(),
        'room': room,
        'totalClasses': totalClasses,
        'minGoal': minGoal,
        'records': records.map((r) => r.toMap()).toList(),
      };

  factory ClassCourse.fromMap(String id, Map<String, dynamic> map) {
    final rawRecords = map['records'] as List<dynamic>? ?? const [];
    return ClassCourse(
      id: id,
      name: map['name'] as String? ?? 'Class',
      code: map['code'] as String? ?? '',
      days: List<String>.from(map['days'] as List<dynamic>? ?? const ['Mon']),
      time: map['time'] as String? ?? '09:00 AM',
      color: Color(map['colorValue'] as int? ?? 0xFF1C5FE6),
      room: map['room'] as String? ?? 'Room 204',
      totalClasses: map['totalClasses'] as int? ?? 40,
      minGoal: map['minGoal'] as int? ?? 75,
      records: rawRecords
          .whereType<Map<String, dynamic>>()
          .map(AttendanceRecord.fromMap)
          .toList(),
    );
  }
}
