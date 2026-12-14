import 'package:material_ui/material_ui.dart';

/// Attendance outcome for a single class session.
enum AttendanceStatus { present, late, absent }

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
    this.minGoal = 75,
    this.records = const [],
  });

  final String id;
  final String name;
  final String code;
  final List<String> days;
  final String time;
  final Color color;
  final int minGoal;
  final List<AttendanceRecord> records;

  String get daysLabel => days.join(', ');

  int get totalSessions => records.length;

  int get presentCount =>
      records.where((r) => r.status == AttendanceStatus.present).length;

  int get lateCount =>
      records.where((r) => r.status == AttendanceStatus.late).length;

  int get absentCount =>
      records.where((r) => r.status == AttendanceStatus.absent).length;

  /// Present and late sessions count as attended.
  int get attendedCount => presentCount + lateCount;

  double get attendanceRate =>
      totalSessions == 0 ? 1.0 : attendedCount / totalSessions;

  int get attendancePercentage => (attendanceRate * 100).round();

  bool get meetsGoal => attendancePercentage >= minGoal;

  ClassCourse copyWith({
    String? id,
    String? name,
    String? code,
    List<String>? days,
    String? time,
    Color? color,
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
      minGoal: minGoal ?? this.minGoal,
      records: records ?? this.records,
    );
  }
}
