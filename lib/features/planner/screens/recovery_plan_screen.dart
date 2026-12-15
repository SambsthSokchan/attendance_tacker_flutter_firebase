import 'package:attendance_tracker/core/widgets/quick_attendance_widgets.dart';
import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/profile/screens/reminders_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Recovery plan screen showing how to get back above the minimum attendance goal.
class RecoveryPlanScreen extends StatefulWidget {
  const RecoveryPlanScreen({
    super.key,
    this.initialCourseId,
  });

  final String? initialCourseId;

  @override
  State<RecoveryPlanScreen> createState() => _RecoveryPlanScreenState();
}

class _RecoveryPlanScreenState extends State<RecoveryPlanScreen> {
  String? _selectedCourseId;

  @override
  void initState() {
    super.initState();
    _selectedCourseId = widget.initialCourseId;
  }

  /// Consecutive classes needed to reach [minGoal]%.
  int _classesInARowToRecover(ClassCourse course) {
    if (course.meetsGoal) return 0;
    final goal = course.minGoal / 100.0;
    if (goal >= 1.0) return course.classesLeft;
    final needed =
        ((goal * course.totalSessions - course.attendedCount) / (1.0 - goal))
            .ceil();
    return needed > 0 ? needed : 0;
  }

  /// Skips remaining over the rest of the term while still finishing at [minGoal]%.
  int _skipsLeftInTerm(ClassCourse course) {
    final totalEnd = course.totalSessions + course.classesLeft;
    final minRequired = (totalEnd * (course.minGoal / 100.0)).ceil();
    final maxAllowedTotalAbsences = totalEnd - minRequired;
    final currentAbsences = course.totalSessions - course.attendedCount;
    final left = maxAllowedTotalAbsences - currentAbsences;
    return left > 0 ? left : 0;
  }

  @override
  Widget build(BuildContext context) {
    final provider = AttendanceProvider.of(context);
    final courses = provider.courses;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    if (courses.isEmpty) {
      return const Scaffold(
        body: SafeArea(child: Center(child: Text('No classes available.'))),
      );
    }

    final course = courses.firstWhere(
      (c) => c.id == _selectedCourseId,
      orElse: () => courses.first,
    );

    final recoverStreak = _classesInARowToRecover(course);
    final skipsLeft = _skipsLeftInTerm(course);
    final classesLeft = course.classesLeft;
    final neededOfLeft = (classesLeft - skipsLeft).clamp(0, classesLeft);
    final isEligible = recoverStreak <= classesLeft;

    final alertBg = course.meetsGoal
        ? (isDark ? const Color(0xFF14532D) : const Color(0xFFDCFCE7))
        : (isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2));
    final alertFg = course.meetsGoal
        ? (isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D))
        : (isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C));

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: OutlinedButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(42, 42),
                    maximumSize: const Size(42, 42),
                    foregroundColor: colorScheme.onSurface,
                  ),
                  child: const Icon(Icons.chevron_left_rounded, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  'Recovery plan',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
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
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: alertBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: colorScheme.surface,
                    child: Icon(
                      course.meetsGoal
                          ? Icons.check_circle_outline_rounded
                          : Icons.warning_amber_rounded,
                      size: 19,
                      color: alertFg,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          course.meetsGoal
                              ? '${course.name} is above the minimum'
                              : '${course.name} is below the minimum',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${course.attendancePercentage}% now · ${course.minGoal}% required',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    SizedBox(
                      width: 78,
                      height: 78,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 78,
                            height: 78,
                            child: CircularProgressIndicator(
                              value: course.attendanceRate.clamp(0.0, 1.0),
                              strokeWidth: 8,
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
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 18),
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
                            'Attended ${course.attendedCount} of ${course.totalSessions} classes',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          Text(
                            '$classesLeft classes left this term',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Column(
                children: [
                  _RecoveryStepTile(
                    icon: Icons.check_rounded,
                    iconBg: colorScheme.primaryContainer,
                    iconColor: colorScheme.primary,
                    title: recoverStreak == 0
                        ? 'Already on track'
                        : 'Attend $recoverStreak classes in a row',
                    subtitle: recoverStreak == 0
                        ? 'Your attendance is at or above ${course.minGoal}%'
                        : 'to get back to ${course.minGoal}%',
                  ),
                  const Divider(height: 1),
                  _RecoveryStepTile(
                    icon: Icons.calendar_today_outlined,
                    iconBg: const Color(0xFFFEF3C7),
                    iconColor: const Color(0xFFB45309),
                    title: '$skipsLeft skips left',
                    subtitle: 'in the rest of this term',
                  ),
                  const Divider(height: 1),
                  _RecoveryStepTile(
                    icon: Icons.track_changes_rounded,
                    iconBg: isEligible
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFFEE2E2),
                    iconColor: isEligible
                        ? const Color(0xFF15803D)
                        : const Color(0xFFB91C1C),
                    title: isEligible
                        ? 'Final exam: still eligible'
                        : 'Final exam: at risk',
                    subtitle: isEligible
                        ? 'if you attend $neededOfLeft of the next $classesLeft classes'
                        : 'not enough classes left to reach ${course.minGoal}%',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RemindersScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.notifications_none_rounded, size: 20),
                label: const Text('Remind me before every class'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecoveryStepTile extends StatelessWidget {
  const _RecoveryStepTile({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: iconBg,
        child: Icon(icon, size: 18, color: iconColor),
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
