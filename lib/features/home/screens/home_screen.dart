import 'package:attendance_tracker/core/utils/date_formatters.dart';
import 'package:attendance_tracker/core/widgets/attendance_status_badge.dart';
import 'package:attendance_tracker/core/widgets/quick_attendance_widgets.dart';
import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/attendance/screens/class_detail_screen.dart';
import 'package:attendance_tracker/features/auth/utils/auth_helpers.dart';
import 'package:attendance_tracker/features/home/screens/notifications_screen.dart';
import 'package:attendance_tracker/features/profile/screens/study_time_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Main student dashboard matching the Home mockup.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onSeeAllClasses,
  });

  final VoidCallback? onSeeAllClasses;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Map<String, AttendanceRecord> _markedToday = {};

  void _handleQuickMark(
    AttendanceProvider provider,
    ClassCourse course,
    AttendanceStatus status,
  ) {
    final record = provider.quickMarkAttendance(course.id, status);
    setState(() => _markedToday[course.id] = record);
    final updated = provider.courseById(course.id);
    final pct = updated?.attendancePercentage ?? course.attendancePercentage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${course.name}: marked ${status.label.toLowerCase()}. Now $pct%',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleUndo(AttendanceProvider provider, String courseId) {
    final record = _markedToday.remove(courseId);
    if (record != null) {
      provider.removeRecord(courseId, record);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final provider = AttendanceProvider.of(context);
    final courses = provider.courses;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          _HomeHeader(
            alertCount: provider.needAttentionCount,
            onNotificationsTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: 18),
          _OverallAttendanceHeroCard(provider: provider),
          const SizedBox(height: 12),
          _HighlightBanner(
            icon: Icons.notifications_none_rounded,
            label: 'Next alert',
            title: courses.isNotEmpty
                ? '${courses.first.name} quiz in 2 hours'
                : 'No upcoming alerts',
            subtitle: courses.isNotEmpty
                ? '${courses.first.time} · ${courses.first.room}'
                : 'All caught up',
            backgroundColor:
                isDark ? const Color(0xFF422006) : const Color(0xFFFEF3C7),
            iconBackgroundColor:
                isDark ? const Color(0xFF713F12) : const Color(0xFFFFFFFF),
            accentColor:
                isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const StudyTimeScreen(),
                ),
              );
            },
            child: _HighlightBanner(
              icon: Icons.access_time_rounded,
              label: 'Study time',
              title: () {
                final studyCourses = courses
                    .where((c) => provider.studyCourseIds.contains(c.id))
                    .toList();
                final subject = studyCourses.isNotEmpty
                    ? studyCourses.first.name
                    : (courses.isNotEmpty ? courses.first.name : 'Evening');
                return '$subject revision · ${provider.studyTime.format(context)}';
              }(),
              backgroundColor:
                  isDark ? const Color(0xFF1E3A5F) : const Color(0xFFE8F0FE),
              iconBackgroundColor:
                  isDark ? const Color(0xFF1D4ED8) : const Color(0xFFFFFFFF),
              accentColor: colorScheme.primary,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's classes",
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 18,
                ),
              ),
              TextButton(
                onPressed: widget.onSeeAllClasses,
                style: TextButton.styleFrom(
                  foregroundColor: colorScheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: const Text(
                  'See all',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < courses.length && i < 3; i++) ...[
            _TodayClassCard(
              course: courses[i],
              markedRecord: _markedToday[courses[i].id],
              onMark: (status) =>
                  _handleQuickMark(provider, courses[i], status),
              onUndo: () => _handleUndo(provider, courses[i].id),
            ),
            if (i < courses.length - 1 && i < 2) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.alertCount,
    required this.onNotificationsTap,
  });

  final int alertCount;
  final VoidCallback onNotificationsTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final displayName = AuthHelpers.currentDisplayName();
    final now = DateTime.now();
    final dateLabel =
        '${DateFormatters.weekdayShort(now)}, ${now.day} ${DateFormatters.monthShort(now)}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Hello, $displayName',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            OutlinedButton(
              onPressed: onNotificationsTap,
              style: OutlinedButton.styleFrom(
                shape: const CircleBorder(),
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 44),
                maximumSize: const Size(44, 44),
                side: BorderSide(color: colorScheme.outline),
                foregroundColor: colorScheme.onSurface,
              ),
              child: const Icon(Icons.notifications_none_rounded, size: 22),
            ),
            if (alertCount > 0)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.error,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colorScheme.surface, width: 1.5),
                  ),
                  child: Text(
                    '$alertCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _OverallAttendanceHeroCard extends StatelessWidget {
  const _OverallAttendanceHeroCard({required this.provider});

  final AttendanceProvider provider;

  @override
  Widget build(BuildContext context) {
    final standing = provider.overallStanding;
    final attentionCount = provider.needAttentionCount;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1C5FE6), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overall attendance',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${provider.overallPercentage}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${provider.totalCourses} subjects · $attentionCount need attention',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 82,
            height: 82,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 82,
                  height: 82,
                  child: CircularProgressIndicator(
                    value: provider.overallRate.clamp(0.0, 1.0),
                    strokeWidth: 7,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    standing.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HighlightBanner extends StatelessWidget {
  const _HighlightBanner({
    required this.icon,
    required this.label,
    required this.title,
    required this.backgroundColor,
    required this.iconBackgroundColor,
    required this.accentColor,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String title;
  final String? subtitle;
  final Color backgroundColor;
  final Color iconBackgroundColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconBackgroundColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 19, color: accentColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TodayClassCard extends StatelessWidget {
  const _TodayClassCard({
    required this.course,
    required this.onMark,
    required this.onUndo,
    this.markedRecord,
  });

  final ClassCourse course;
  final AttendanceRecord? markedRecord;
  final ValueChanged<AttendanceStatus> onMark;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ClassDetailScreen(courseId: course.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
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
                          '${course.time} · ${course.room}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StandingBadge(
                    percentage: course.attendancePercentage,
                    standing: course.standing,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              QuickMarkActionRow(
                markedStatus: markedRecord?.status,
                onMark: onMark,
                onUndo: onUndo,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
