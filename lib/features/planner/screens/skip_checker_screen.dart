import 'package:attendance_tracker/core/widgets/quick_attendance_widgets.dart';
import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/planner/screens/recovery_plan_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Planner tab implementing the "Skip checker" what-if simulator.
class SkipCheckerScreen extends StatefulWidget {
  const SkipCheckerScreen({super.key});

  @override
  State<SkipCheckerScreen> createState() => _SkipCheckerScreenState();
}

class _SkipCheckerScreenState extends State<SkipCheckerScreen> {
  String? _selectedCourseId;

  AttendanceStanding _standingFor(double pct, int minGoal) {
    if (pct >= minGoal + 5) return AttendanceStanding.safe;
    if (pct >= minGoal) return AttendanceStanding.warning;
    return AttendanceStanding.danger;
  }

  int _maxSkippable(ClassCourse course) {
    if (course.minGoal <= 0) return 99;
    final maxTotal = (course.attendedCount * 100 / course.minGoal).floor();
    final diff = maxTotal - course.totalSessions;
    return diff > 0 ? diff : 0;
  }

  @override
  Widget build(BuildContext context) {
    final provider = AttendanceProvider.of(context);
    final courses = provider.courses;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (courses.isEmpty) {
      return const SafeArea(
        child: Center(child: Text('Add a class first to use Skip checker.')),
      );
    }

    final course = courses.firstWhere(
      (c) => c.id == _selectedCourseId,
      orElse: () => courses.first,
    );

    final attended = course.attendedCount;
    final total = course.totalSessions;
    final attendNextPct = ((attended + 1) / (total + 1)) * 100;
    final miss1Pct = (attended / (total + 1)) * 100;
    final miss2Pct = (attended / (total + 2)) * 100;
    final miss3Pct = (attended / (total + 3)) * 100;
    final skippable = _maxSkippable(course);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(
            'Skip checker',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'What happens if I skip the next class?',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < courses.length; i++) ...[
                  ChoiceChip(
                    label: Text(courses[i].name),
                    selected: courses[i].id == course.id,
                    onSelected: (_) =>
                        setState(() => _selectedCourseId = courses[i].id),
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: courses[i].id == course.id
                          ? colorScheme.onPrimary
                          : colorScheme.onSurfaceVariant,
                    ),
                    selectedColor: colorScheme.primary,
                    backgroundColor: colorScheme.surface,
                    side: BorderSide(
                      color: courses[i].id == course.id
                          ? colorScheme.primary
                          : colorScheme.outline,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  if (i < courses.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${course.attendedCount} of ${course.totalSessions} classes attended',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: course.standing.backgroundColor,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'Minimum ${course.minGoal}%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: course.standing.foregroundColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 68,
                          height: 68,
                          child: CircularProgressIndicator(
                            value: course.attendanceRate.clamp(0.0, 1.0),
                            strokeWidth: 7,
                            strokeCap: StrokeCap.round,
                            backgroundColor:
                                colorScheme.outline.withValues(alpha: 0.35),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              course.standing.barColor,
                            ),
                          ),
                        ),
                        Text(
                          '${course.attendancePercentage}%',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'If I...',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 10),
          _SimulationRowCard(
            title: 'Attend the next class',
            newPct: attendNextPct,
            standing: _standingFor(attendNextPct, course.minGoal),
          ),
          const SizedBox(height: 8),
          _SimulationRowCard(
            title: 'Miss 1 class',
            newPct: miss1Pct,
            standing: _standingFor(miss1Pct, course.minGoal),
          ),
          const SizedBox(height: 8),
          _SimulationRowCard(
            title: 'Miss 2 classes',
            newPct: miss2Pct,
            standing: _standingFor(miss2Pct, course.minGoal),
          ),
          const SizedBox(height: 8),
          _SimulationRowCard(
            title: 'Miss 3 classes',
            newPct: miss3Pct,
            standing: _standingFor(miss3Pct, course.minGoal),
          ),
          const SizedBox(height: 14),
          Card(
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RecoveryPlanScreen(
                      initialCourseId: course.id,
                    ),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: skippable > 0
                          ? const Color(0xFFFEF3C7)
                          : const Color(0xFFFEE2E2),
                      child: Icon(
                        skippable > 0
                            ? Icons.check_rounded
                            : Icons.warning_amber_rounded,
                        size: 18,
                        color: skippable > 0
                            ? const Color(0xFFB45309)
                            : const Color(0xFFB91C1C),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            skippable == 0
                                ? 'You cannot skip any more classes'
                                : skippable == 1
                                    ? 'You can skip only 1 more class'
                                    : 'You can skip up to $skippable more classes',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            skippable == 0
                                ? 'to reach ${course.minGoal}% or above.'
                                : 'and still stay at ${course.minGoal}% or above.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Cancelled classes, holidays and rescheduled lessons do not affect your attendance.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SimulationRowCard extends StatelessWidget {
  const _SimulationRowCard({
    required this.title,
    required this.newPct,
    required this.standing,
  });

  final String title;
  final double newPct;
  final AttendanceStanding standing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final bgColor = switch (standing) {
      AttendanceStanding.safe =>
        isDark ? const Color(0xFF14532D) : const Color(0xFFDCFCE7),
      AttendanceStanding.warning =>
        isDark ? const Color(0xFF422006) : const Color(0xFFFEF3C7),
      AttendanceStanding.danger =>
        isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
    };

    final textColor = switch (standing) {
      AttendanceStanding.safe =>
        isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D),
      AttendanceStanding.warning =>
        isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
      AttendanceStanding.danger =>
        isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'New attendance ${newPct.toStringAsFixed(1)}%',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            standing.label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
