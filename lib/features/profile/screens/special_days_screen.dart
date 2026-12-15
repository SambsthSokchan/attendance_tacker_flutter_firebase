import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:material_ui/material_ui.dart';

class _SpecialDayRule {
  _SpecialDayRule({
    required this.title,
    required this.subtitle,
    required this.enabled,
  });

  final String title;
  final String subtitle;
  bool enabled;
}

/// Special days & holidays screen matching the Special Days mockup.
class SpecialDaysScreen extends StatefulWidget {
  const SpecialDaysScreen({super.key});

  @override
  State<SpecialDaysScreen> createState() => _SpecialDaysScreenState();
}

class _SpecialDaysScreenState extends State<SpecialDaysScreen> {
  final List<_SpecialDayRule> _rules = [
    _SpecialDayRule(
      title: 'Teacher cancelled class',
      subtitle: 'Marked Cancelled automatically',
      enabled: true,
    ),
    _SpecialDayRule(
      title: 'Public holiday',
      subtitle: 'No class and no reminders',
      enabled: true,
    ),
    _SpecialDayRule(
      title: 'Rescheduled lesson',
      subtitle: 'Class moves to the new time',
      enabled: false,
    ),
  ];

  Future<void> _addSpecialDay() async {
    final courses = AttendanceProvider.of(context).courses;
    const types = ['Teacher cancelled', 'Public holiday', 'Rescheduled'];
    var selectedType = types.first;
    var selectedCourseName = courses.isNotEmpty ? courses.first.name : 'All classes';

    final added = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            final colorScheme = theme.colorScheme;

            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add special day',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final type in types)
                          ChoiceChip(
                            label: Text(type),
                            selected: selectedType == type,
                            onSelected: (_) =>
                                setSheetState(() => selectedType = type),
                            showCheckmark: false,
                            labelStyle: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: selectedType == type
                                  ? colorScheme.onPrimary
                                  : colorScheme.onSurfaceVariant,
                            ),
                            selectedColor: colorScheme.primary,
                            backgroundColor: colorScheme.surface,
                            side: BorderSide(
                              color: selectedType == type
                                  ? colorScheme.primary
                                  : colorScheme.outline,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                      ],
                    ),
                    if (courses.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Which class?',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final course in courses)
                            ChoiceChip(
                              label: Text(course.name),
                              selected: selectedCourseName == course.name,
                              onSelected: (_) => setSheetState(
                                () => selectedCourseName = course.name,
                              ),
                              showCheckmark: false,
                              labelStyle: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: selectedCourseName == course.name
                                    ? colorScheme.onPrimary
                                    : colorScheme.onSurfaceVariant,
                              ),
                              selectedColor: colorScheme.primary,
                              backgroundColor: colorScheme.surface,
                              side: BorderSide(
                                color: selectedCourseName == course.name
                                    ? colorScheme.primary
                                    : colorScheme.outline,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(sheetContext).pop(true),
                        child: const Text('Add'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (added == true) {
      setState(() {
        _rules.add(
          _SpecialDayRule(
            title: selectedType,
            subtitle: selectedType == 'Public holiday'
                ? 'No class and no reminders'
                : '$selectedCourseName · Excluded from attendance',
            enabled: true,
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
                        'Special days',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'These do not count against your attendance',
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
                  for (var i = 0; i < _rules.length; i++) ...[
                    SwitchListTile(
                      secondary: CircleAvatar(
                        radius: 18,
                        backgroundColor: colorScheme.primaryContainer,
                        child: Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        _rules[i].title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14.5,
                        ),
                      ),
                      subtitle: Text(
                        _rules[i].subtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      value: _rules[i].enabled,
                      onChanged: (v) => setState(() => _rules[i].enabled = v),
                    ),
                    if (i < _rules.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _addSpecialDay,
                icon: const Icon(Icons.add_rounded, size: 20),
                label: const Text('Add special day'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
