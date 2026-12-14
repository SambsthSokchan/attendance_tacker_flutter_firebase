import 'package:attendance_tracker/core/utils/date_formatters.dart';
import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:material_ui/material_ui.dart';

/// A course paired with a single logged attendance record.
class DatedAttendanceEntry {
  const DatedAttendanceEntry({
    required this.course,
    required this.record,
  });

  final ClassCourse course;
  final AttendanceRecord record;
}

/// Shared state controller for student courses and attendance records.
class AttendanceProvider extends ChangeNotifier {
  AttendanceProvider({List<ClassCourse>? initialCourses})
      : _courses = List<ClassCourse>.from(initialCourses ?? _seedCourses());

  final List<ClassCourse> _courses;
  int _defaultMinGoal = 75;
  bool _dailyReminder = true;
  bool _darkMode = false;

  List<ClassCourse> get courses => List.unmodifiable(_courses);

  int get defaultMinGoal => _defaultMinGoal;
  bool get dailyReminder => _dailyReminder;
  bool get darkMode => _darkMode;

  int get totalCourses => _courses.length;

  int get atRiskCount => _courses.where((c) => !c.meetsGoal).length;

  ClassCourse? courseById(String id) {
    for (final course in _courses) {
      if (course.id == id) return course;
    }
    return null;
  }

  List<DatedAttendanceEntry> entriesForDate(DateTime date) {
    final entries = <DatedAttendanceEntry>[];
    for (final course in _courses) {
      for (final record in course.records) {
        if (DateFormatters.isSameDay(record.date, date)) {
          entries.add(DatedAttendanceEntry(course: course, record: record));
        }
      }
    }
    return entries;
  }

  void setDefaultMinGoal(int goal) {
    _defaultMinGoal = goal;
    notifyListeners();
  }

  void setDailyReminder(bool enabled) {
    _dailyReminder = enabled;
    notifyListeners();
  }

  void setDarkMode(bool enabled) {
    _darkMode = enabled;
    notifyListeners();
  }

  int get totalSessions =>
      _courses.fold(0, (sum, course) => sum + course.totalSessions);

  int get totalPresent =>
      _courses.fold(0, (sum, course) => sum + course.presentCount);

  int get totalLate =>
      _courses.fold(0, (sum, course) => sum + course.lateCount);

  int get totalAbsent =>
      _courses.fold(0, (sum, course) => sum + course.absentCount);

  int get totalAttended => totalPresent + totalLate;

  double get overallRate =>
      totalSessions == 0 ? 1.0 : totalAttended / totalSessions;

  int get overallPercentage => (overallRate * 100).round();

  void addCourse(ClassCourse course) {
    _courses.add(course);
    notifyListeners();
  }

  void addRecord(String courseId, AttendanceRecord record) {
    final index = _courses.indexWhere((c) => c.id == courseId);
    if (index == -1) return;

    final course = _courses[index];
    _courses[index] = course.copyWith(
      records: [...course.records, record],
    );
    notifyListeners();
  }

  /// Provides access to the nearest [AttendanceProvider] in the widget tree.
  static AttendanceProvider of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AttendanceScope>();
    assert(scope != null, 'No AttendanceScope found in widget tree.');
    return scope!.notifier!;
  }

  static List<ClassCourse> _seedCourses() {
    final now = DateTime(2026, 12, 14);
    List<AttendanceRecord> buildRecords(
      List<AttendanceStatus> statuses, {
      int stepDays = 2,
    }) {
      return List.generate(statuses.length, (i) {
        final status = statuses[i];
        return AttendanceRecord(
          date: now.subtract(Duration(days: (statuses.length - i) * stepDays)),
          status: status,
          note: status == AttendanceStatus.late
              ? 'Arrived 10 mins late'
              : status == AttendanceStatus.absent
                  ? 'Missed session'
                  : null,
        );
      });
    }

    return [
      ClassCourse(
        id: 'cs-301',
        name: 'Mobile App Dev',
        code: 'CS 301',
        days: const ['Mon', 'Wed', 'Fri'],
        time: '09:00 AM',
        color: const Color(0xFF1C5FE6),
        minGoal: 75,
        records: buildRecords([
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.late,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.absent,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
        ]),
      ),
      ClassCourse(
        id: 'des-204',
        name: 'UI/UX Design',
        code: 'DES 204',
        days: const ['Tue', 'Thu'],
        time: '11:00 AM',
        color: const Color(0xFF7C3AED),
        minGoal: 75,
        records: buildRecords([
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.absent,
          AttendanceStatus.present,
          AttendanceStatus.late,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.absent,
          AttendanceStatus.present,
        ], stepDays: 3),
      ),
      ClassCourse(
        id: 'cs-310',
        name: 'Database Systems',
        code: 'CS 310',
        days: const ['Mon', 'Wed'],
        time: '02:00 PM',
        color: const Color(0xFF0D9488),
        minGoal: 75,
        records: buildRecords([
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.absent,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.absent,
          AttendanceStatus.present,
        ], stepDays: 3),
      ),
      ClassCourse(
        id: 'math-202',
        name: 'Linear Algebra',
        code: 'MATH 202',
        days: const ['Tue', 'Thu'],
        time: '03:30 PM',
        color: const Color(0xFFD97706),
        minGoal: 75,
        records: buildRecords([
          AttendanceStatus.present,
          AttendanceStatus.absent,
          AttendanceStatus.present,
          AttendanceStatus.absent,
          AttendanceStatus.late,
          AttendanceStatus.present,
          AttendanceStatus.absent,
          AttendanceStatus.present,
          AttendanceStatus.present,
          AttendanceStatus.present,
        ], stepDays: 3),
      ),
    ];
  }
}

/// Exposes an [AttendanceProvider] to descendant widgets.
class AttendanceScope extends InheritedNotifier<AttendanceProvider> {
  const AttendanceScope({
    super.key,
    required AttendanceProvider provider,
    required super.child,
  }) : super(notifier: provider);
}
