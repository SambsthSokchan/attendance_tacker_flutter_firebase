import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Default minimum attendance selector screen matching the Minimum Attendance mockup.
class MinimumAttendanceScreen extends StatelessWidget {
  const MinimumAttendanceScreen({super.key});

  static const List<int> _options = [60, 65, 70, 75, 80, 85, 90];

  @override
  Widget build(BuildContext context) {
    final provider = AttendanceProvider.of(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
                        'Minimum attendance',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Default for new classes',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < _options.length; i++) ...[
                    ListTile(
                      onTap: () => provider.setDefaultMinGoal(_options[i]),
                      title: Text(
                        '${_options[i]}%',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      trailing: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: provider.defaultMinGoal == _options[i]
                              ? colorScheme.primary
                              : Colors.transparent,
                          border: Border.all(
                            color: provider.defaultMinGoal == _options[i]
                                ? colorScheme.primary
                                : colorScheme.outline,
                            width: 1.5,
                          ),
                        ),
                        child: provider.defaultMinGoal == _options[i]
                            ? Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: colorScheme.onPrimary,
                              )
                            : null,
                      ),
                    ),
                    if (i < _options.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'You can set a different rule for each class when you edit it.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
