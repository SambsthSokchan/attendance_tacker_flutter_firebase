import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/attendance/screens/class_detail_screen.dart';
import 'package:attendance_tracker/features/planner/screens/recovery_plan_screen.dart';
import 'package:material_ui/material_ui.dart';

class _NotificationItem {
  const _NotificationItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
}

/// Notifications screen matching the Notifications mockup.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _allRead = false;

  int _maxSkippable(ClassCourse course) {
    if (course.minGoal <= 0) return 0;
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
    final isDark = theme.brightness == Brightness.dark;

    final items = <_NotificationItem>[];

    if (courses.isNotEmpty) {
      items.add(
        _NotificationItem(
          icon: Icons.notifications_none_rounded,
          iconBg: isDark ? const Color(0xFF422006) : const Color(0xFFFEF3C7),
          iconColor: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
          title: '${courses.first.name} quiz in 2 hours',
          subtitle: '${courses.first.time} · ${courses.first.room}',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ClassDetailScreen(courseId: courses.first.id),
            ),
          ),
        ),
      );
    }

    for (final course in courses) {
      if (course.standing == AttendanceStanding.warning) {
        final skips = _maxSkippable(course);
        items.add(
          _NotificationItem(
            icon: Icons.warning_amber_rounded,
            iconBg: isDark ? const Color(0xFF422006) : const Color(0xFFFEF3C7),
            iconColor:
                isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
            title: '${course.name} attendance is ${course.attendancePercentage}%',
            subtitle: skips == 1
                ? 'You can skip 1 more class'
                : 'You can skip $skips more classes',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ClassDetailScreen(courseId: course.id),
              ),
            ),
          ),
        );
      } else if (course.standing == AttendanceStanding.danger) {
        items.add(
          _NotificationItem(
            icon: Icons.warning_amber_rounded,
            iconBg: isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
            iconColor:
                isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626),
            title: '${course.name} attendance is ${course.attendancePercentage}%',
            subtitle: 'Below the minimum · see recovery plan',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => RecoveryPlanScreen(initialCourseId: course.id),
              ),
            ),
          ),
        );
      }
    }

    if (courses.length > 1) {
      items.add(
        _NotificationItem(
          icon: Icons.track_changes_rounded,
          iconBg: isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
          iconColor: isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626),
          title: 'Exam in 3 days',
          subtitle: '${courses[1].name} midterm · 03 Dec',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => ClassDetailScreen(courseId: courses[1].id),
            ),
          ),
        ),
      );
    }

    final unreadCount = _allRead ? 0 : items.length;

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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notifications',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        unreadCount == 0 ? 'All read' : '$unreadCount new',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: _allRead
                      ? null
                      : () => setState(() => _allRead = true),
                  child: const Text(
                    'Mark all read',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'You are all caught up!',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              )
            else
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < items.length; i++) ...[
                      ListTile(
                        onTap: items[i].onTap,
                        leading: CircleAvatar(
                          radius: 19,
                          backgroundColor: items[i].iconBg,
                          child: Icon(
                            items[i].icon,
                            size: 19,
                            color: items[i].iconColor,
                          ),
                        ),
                        title: Text(
                          items[i].title,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight:
                                _allRead ? FontWeight.w500 : FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          items[i].subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (i < items.length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
