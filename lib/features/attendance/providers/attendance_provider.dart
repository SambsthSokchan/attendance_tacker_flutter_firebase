import 'dart:async';

import 'package:attendance_tracker/core/utils/date_formatters.dart';
import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:attendance_tracker/features/scores/models/exam_score.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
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
  AttendanceProvider({
    List<ClassCourse>? initialCourses,
    List<ExamScore>? initialScores,
  })  : _courses = List<ClassCourse>.from(initialCourses ?? _seedCourses()),
        _examScores = List<ExamScore>.from(initialScores ?? _seedScores()) {
    _initAuthSync();
  }

  final List<ClassCourse> _courses;
  final List<ExamScore> _examScores;
  StreamSubscription<User?>? _authSubscription;
  String? _activeUid;

  void _initAuthSync() {
    if (Firebase.apps.isEmpty) return;
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _activeUid = null;
        return;
      }
      if (_activeUid != user.uid) {
        _activeUid = user.uid;
        unawaited(_syncFromFirestore(user.uid));
      }
    });
  }

  DocumentReference<Map<String, dynamic>>? get _userDoc {
    if (Firebase.apps.isEmpty) return null;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  Map<String, dynamic> _settingsMap() => {
        'defaultMinGoal': _defaultMinGoal,
        'dailyReminder': _dailyReminder,
        'darkMode': _darkMode,
        'studyGoalHours': _studyGoalHours,
        'studyHour': _studyHour,
        'studyMinute': _studyMinute,
        'studyDays': _studyDays.toList(),
        'studyCourseIds': _studyCourseIds.toList(),
        'quizReminder': _quizReminder,
        'examReminder': _examReminder,
        'studyReminder': _studyReminder,
        'reminderDays': _reminderDays.toList(),
        'reminderHour': _reminderHour,
        'reminderMinute': _reminderMinute,
        'semesterName': _semesterName,
        'semesterStartDate': _semesterStartDate.toIso8601String(),
        'semesterEndDate': _semesterEndDate.toIso8601String(),
        'teachingWeeks': _teachingWeeks,
      };

  Future<void> _saveSettingsToFirestore() async {
    final doc = _userDoc;
    if (doc == null) return;
    await doc.set(_settingsMap(), SetOptions(merge: true));
  }

  Future<void> _syncFromFirestore(String uid) async {
    try {
      final userDocRef = FirebaseFirestore.instance.collection('users').doc(uid);
      final userSnap = await userDocRef.get();
      final coursesSnap = await userDocRef.collection('courses').get();
      final scoresSnap = await userDocRef.collection('examScores').get();

      if (!userSnap.exists && coursesSnap.docs.isEmpty) {
        await _seedFirestoreForUser(userDocRef);
        return;
      }

      if (userSnap.exists && userSnap.data() != null) {
        final data = userSnap.data()!;
        _defaultMinGoal = data['defaultMinGoal'] as int? ?? _defaultMinGoal;
        _dailyReminder = data['dailyReminder'] as bool? ?? _dailyReminder;
        _darkMode = data['darkMode'] as bool? ?? _darkMode;
        _studyGoalHours = data['studyGoalHours'] as int? ?? _studyGoalHours;
        _studyHour = data['studyHour'] as int? ?? _studyHour;
        _studyMinute = data['studyMinute'] as int? ?? _studyMinute;
        _studyDays = Set<int>.from(
          data['studyDays'] as List<dynamic>? ?? _studyDays.toList(),
        );
        _studyCourseIds = Set<String>.from(
          data['studyCourseIds'] as List<dynamic>? ?? _studyCourseIds.toList(),
        );
        _quizReminder = data['quizReminder'] as bool? ?? _quizReminder;
        _examReminder = data['examReminder'] as bool? ?? _examReminder;
        _studyReminder = data['studyReminder'] as bool? ?? _studyReminder;
        _reminderDays = Set<int>.from(
          data['reminderDays'] as List<dynamic>? ?? _reminderDays.toList(),
        );
        _reminderHour = data['reminderHour'] as int? ?? _reminderHour;
        _reminderMinute = data['reminderMinute'] as int? ?? _reminderMinute;
        _semesterName = data['semesterName'] as String? ?? _semesterName;
        _semesterStartDate =
            DateTime.tryParse(data['semesterStartDate'] as String? ?? '') ??
                _semesterStartDate;
        _semesterEndDate =
            DateTime.tryParse(data['semesterEndDate'] as String? ?? '') ??
                _semesterEndDate;
        _teachingWeeks = data['teachingWeeks'] as int? ?? _teachingWeeks;
      }

      _courses
        ..clear()
        ..addAll(
          coursesSnap.docs.map((d) => ClassCourse.fromMap(d.id, d.data())),
        );
      _examScores
        ..clear()
        ..addAll(
          scoresSnap.docs.map((d) => ExamScore.fromMap(d.id, d.data())),
        );
      notifyListeners();
    } catch (e, stack) {
      debugPrint('Firestore sync error: $e\n$stack');
    }
  }

  Future<void> _seedFirestoreForUser(
    DocumentReference<Map<String, dynamic>> userDocRef,
  ) async {
    final batch = FirebaseFirestore.instance.batch();
    batch.set(userDocRef, _settingsMap());
    for (final course in _courses) {
      batch.set(
        userDocRef.collection('courses').doc(course.id),
        course.toMap(),
      );
    }
    for (final score in _examScores) {
      batch.set(
        userDocRef.collection('examScores').doc(score.id),
        score.toMap(),
      );
    }
    await batch.commit();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
  int _defaultMinGoal = 75;
  bool _dailyReminder = true;
  bool _darkMode = false;
  int _studyGoalHours = 2;
  int _studyHour = 19;
  int _studyMinute = 0;
  Set<int> _studyDays = {0, 1, 2, 3, 4, 6};
  Set<String> _studyCourseIds = {'cs-301', 'des-204'};
  bool _quizReminder = true;
  bool _examReminder = true;
  bool _studyReminder = false;
  Set<int> _reminderDays = {0, 1, 2, 3, 4};
  int _reminderHour = 7;
  int _reminderMinute = 30;
  String _semesterName = 'Fall 2026';
  DateTime _semesterStartDate = DateTime(2026, 9, 1);
  DateTime _semesterEndDate = DateTime(2026, 12, 18);
  int _teachingWeeks = 16;

  List<ClassCourse> get courses => List.unmodifiable(_courses);

  int get defaultMinGoal => _defaultMinGoal;
  bool get dailyReminder => _dailyReminder;
  bool get darkMode => _darkMode;
  int get studyGoalHours => _studyGoalHours;
  TimeOfDay get studyTime => TimeOfDay(hour: _studyHour, minute: _studyMinute);
  Set<int> get studyDays => Set.unmodifiable(_studyDays);
  Set<String> get studyCourseIds => Set.unmodifiable(_studyCourseIds);
  bool get quizReminder => _quizReminder;
  bool get examReminder => _examReminder;
  bool get studyReminder => _studyReminder;
  Set<int> get reminderDays => Set.unmodifiable(_reminderDays);
  TimeOfDay get reminderTime =>
      TimeOfDay(hour: _reminderHour, minute: _reminderMinute);
  String get semesterName => _semesterName;
  DateTime get semesterStartDate => _semesterStartDate;
  DateTime get semesterEndDate => _semesterEndDate;
  int get teachingWeeks => _teachingWeeks;

  void updateSemesterDates({
    required String name,
    required DateTime startDate,
    required DateTime endDate,
    required int teachingWeeks,
  }) {
    _semesterName = name;
    _semesterStartDate = startDate;
    _semesterEndDate = endDate;
    _teachingWeeks = teachingWeeks;
    notifyListeners();
    unawaited(_saveSettingsToFirestore());
  }

  void updateReminders({
    required bool classReminder,
    required bool quizReminder,
    required bool examReminder,
    required bool studyReminder,
    required Set<int> days,
    required TimeOfDay time,
  }) {
    _dailyReminder = classReminder;
    _quizReminder = quizReminder;
    _examReminder = examReminder;
    _studyReminder = studyReminder;
    _reminderDays = Set<int>.from(days);
    _reminderHour = time.hour;
    _reminderMinute = time.minute;
    notifyListeners();
    unawaited(_saveSettingsToFirestore());
  }

  void updateStudyPlan({
    required int goalHours,
    required TimeOfDay time,
    required Set<int> days,
    required Set<String> courseIds,
  }) {
    _studyGoalHours = goalHours;
    _studyHour = time.hour;
    _studyMinute = time.minute;
    _studyDays = Set<int>.from(days);
    _studyCourseIds = Set<String>.from(courseIds);
    notifyListeners();
    unawaited(_saveSettingsToFirestore());
  }

  int get totalCourses => _courses.length;

  int get atRiskCount => _courses.where((c) => !c.meetsGoal).length;

  int get needAttentionCount =>
      _courses.where((c) => c.standing != AttendanceStanding.safe).length;

  AttendanceStanding get overallStanding {
    if (overallPercentage >= _defaultMinGoal + 5) {
      return AttendanceStanding.safe;
    }
    if (overallPercentage >= _defaultMinGoal) {
      return AttendanceStanding.warning;
    }
    return AttendanceStanding.danger;
  }

  List<ExamScore> get examScores => List.unmodifiable(_examScores);

  List<ExamScore> scoresForCourse(String courseId) =>
      _examScores.where((s) => s.courseId == courseId).toList();

  void addExamScore(ExamScore score) {
    _examScores.add(score);
    notifyListeners();
    unawaited(_userDoc?.collection('examScores').doc(score.id).set(score.toMap()));
  }

  void deleteExamScore(String scoreId) {
    _examScores.removeWhere((s) => s.id == scoreId);
    notifyListeners();
    unawaited(_userDoc?.collection('examScores').doc(scoreId).delete());
  }

  AttendanceRecord quickMarkAttendance(
    String courseId,
    AttendanceStatus status,
  ) {
    final record = AttendanceRecord(date: DateTime.now(), status: status);
    addRecord(courseId, record);
    return record;
  }

  void removeRecord(String courseId, AttendanceRecord record) {
    final index = _courses.indexWhere((c) => c.id == courseId);
    if (index == -1) return;
    final course = _courses[index];
    final updated = List<AttendanceRecord>.from(course.records)..remove(record);
    final updatedCourse = course.copyWith(records: updated);
    _courses[index] = updatedCourse;
    notifyListeners();
    unawaited(
      _userDoc?.collection('courses').doc(courseId).set(updatedCourse.toMap()),
    );
  }

  void resetDemo() {
    _courses
      ..clear()
      ..addAll(_seedCourses());
    _examScores
      ..clear()
      ..addAll(_seedScores());
    _defaultMinGoal = 75;
    _dailyReminder = true;
    notifyListeners();
    final doc = _userDoc;
    if (doc != null) {
      unawaited(_seedFirestoreForUser(doc));
    }
  }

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
    unawaited(_saveSettingsToFirestore());
  }

  void setDailyReminder(bool enabled) {
    _dailyReminder = enabled;
    notifyListeners();
    unawaited(_saveSettingsToFirestore());
  }

  void setDarkMode(bool enabled) {
    _darkMode = enabled;
    notifyListeners();
    unawaited(_saveSettingsToFirestore());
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
    unawaited(_userDoc?.collection('courses').doc(course.id).set(course.toMap()));
  }

  void deleteCourse(String courseId) {
    _courses.removeWhere((c) => c.id == courseId);
    _examScores.removeWhere((s) => s.courseId == courseId);
    notifyListeners();
    unawaited(_userDoc?.collection('courses').doc(courseId).delete());
  }

  void addRecord(String courseId, AttendanceRecord record) {
    final index = _courses.indexWhere((c) => c.id == courseId);
    if (index == -1) return;

    final course = _courses[index];
    final updatedCourse = course.copyWith(
      records: [...course.records, record],
    );
    _courses[index] = updatedCourse;
    notifyListeners();
    unawaited(
      _userDoc?.collection('courses').doc(courseId).set(updatedCourse.toMap()),
    );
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
        room: 'Room 204',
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
        room: 'Room 110',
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
        room: 'Room 305',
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
        room: 'Room 108',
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

  static List<ExamScore> _seedScores() {
    return [
      ExamScore(
        id: 's1',
        courseId: 'cs-301',
        title: 'Quiz 1',
        score: 78,
        date: DateTime(2026, 10, 12),
      ),
      ExamScore(
        id: 's2',
        courseId: 'cs-301',
        title: 'Quiz 2',
        score: 84,
        date: DateTime(2026, 10, 26),
      ),
      ExamScore(
        id: 's3',
        courseId: 'cs-301',
        title: 'Midterm',
        score: 88,
        date: DateTime(2026, 11, 5),
      ),
      ExamScore(
        id: 's4',
        courseId: 'cs-301',
        title: 'Quiz 3',
        score: 92,
        date: DateTime(2026, 11, 18),
      ),
      ExamScore(
        id: 's5',
        courseId: 'des-204',
        title: 'Quiz 1',
        score: 70,
        date: DateTime(2026, 10, 10),
      ),
      ExamScore(
        id: 's6',
        courseId: 'des-204',
        title: 'Quiz 2',
        score: 78,
        date: DateTime(2026, 10, 24),
      ),
      ExamScore(
        id: 's7',
        courseId: 'des-204',
        title: 'Midterm',
        score: 82,
        date: DateTime(2026, 11, 1),
      ),
      ExamScore(
        id: 's8',
        courseId: 'des-204',
        title: 'Quiz 3',
        score: 92,
        date: DateTime(2026, 11, 5),
      ),
      ExamScore(
        id: 's9',
        courseId: 'des-204',
        title: 'Quiz 4',
        score: 85,
        date: DateTime(2026, 11, 18),
      ),
      ExamScore(
        id: 's10',
        courseId: 'cs-310',
        title: 'Quiz 1',
        score: 80,
        date: DateTime(2026, 10, 15),
      ),
      ExamScore(
        id: 's11',
        courseId: 'cs-310',
        title: 'Midterm',
        score: 86,
        date: DateTime(2026, 11, 8),
      ),
      ExamScore(
        id: 's12',
        courseId: 'math-202',
        title: 'Quiz 1',
        score: 68,
        date: DateTime(2026, 10, 18),
      ),
      ExamScore(
        id: 's13',
        courseId: 'math-202',
        title: 'Midterm',
        score: 74,
        date: DateTime(2026, 11, 10),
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
