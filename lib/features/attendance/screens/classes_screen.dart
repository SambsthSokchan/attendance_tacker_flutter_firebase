import 'package:attendance_tracker/core/widgets/attendance_status_badge.dart';
import 'package:attendance_tracker/core/widgets/quick_attendance_widgets.dart';
import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/attendance/screens/add_class_screen.dart';
import 'package:attendance_tracker/features/attendance/screens/class_detail_screen.dart';
import 'package:material_ui/material_ui.dart';

enum _ClassesFilter { all, safe, warning, danger }

/// Classes tab matching the Classes mockup with standing filters and quick-mark actions.
class ClassesScreen extends StatefulWidget {
  const ClassesScreen({super.key});

  @override
  State<ClassesScreen> createState() => _ClassesScreenState();
}

class _ClassesScreenState extends State<ClassesScreen> {
  _ClassesFilter _filter = _ClassesFilter.all;

  @override
  Widget build(BuildContext context) {
    final provider = AttendanceProvider.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final filtered = provider.courses.where((course) {
      return switch (_filter) {
        _ClassesFilter.all => true,
        _ClassesFilter.safe => course.standing == AttendanceStanding.safe,
        _ClassesFilter.warning => course.standing == AttendanceStanding.warning,
        _ClassesFilter.danger => course.standing == AttendanceStanding.danger,
      };
    }).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Classes',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              IconButton.filled(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AddClassScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.add_rounded),
                style: IconButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final filter in _ClassesFilter.values) ...[
                  _FilterChipButton(
                    label: switch (filter) {
                      _ClassesFilter.all => 'All',
                      _ClassesFilter.safe => 'Safe',
                      _ClassesFilter.warning => 'Warning',
                      _ClassesFilter.danger => 'Danger',
                    },
                    selected: _filter == filter,
                    onTap: () => setState(() => _filter = filter),
                  ),
                  if (filter != _ClassesFilter.values.last)
                    const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No classes match this filter.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < filtered.length; i++) ...[
              _ClassDetailOverviewCard(course: filtered[i]),
              if (i < filtered.length - 1) const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      showCheckmark: false,
      labelStyle: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: selected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant,
      ),
      selectedColor: colorScheme.primary,
      backgroundColor: colorScheme.surface,
      side: BorderSide(
        color: selected ? colorScheme.primary : colorScheme.outline,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
      ),
    );
  }
}

class _ClassDetailOverviewCard extends StatelessWidget {
  const _ClassDetailOverviewCard({required this.course});

  final ClassCourse course;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final provider = AttendanceProvider.of(context);
    final standing = course.standing;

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
                          '${course.daysLabel} · Next ${course.time}',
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
                    standing: standing,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Present ${course.attendedCount}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                  Text(
                    'Absent ${course.absentCount}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                  Text(
                    'Min ${course.minGoal}%',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: course.attendanceRate.clamp(0.0, 1.0),
                  minHeight: 7,
                  backgroundColor: colorScheme.outline.withValues(alpha: 0.4),
                  valueColor: AlwaysStoppedAnimation<Color>(standing.barColor),
                ),
              ),
              const SizedBox(height: 14),
              QuickMarkActionRow(
                onMark: (status) {
                  provider.quickMarkAttendance(course.id, status);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Marked ${course.name} as ${status.label}.',
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
