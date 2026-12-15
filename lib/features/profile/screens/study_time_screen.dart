import 'package:attendance_tracker/core/widgets/quick_time_picker_sheet.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Study time & daily goal configuration screen matching the Study Time mockup.
class StudyTimeScreen extends StatefulWidget {
  const StudyTimeScreen({super.key});

  @override
  State<StudyTimeScreen> createState() => _StudyTimeScreenState();
}

class _StudyTimeScreenState extends State<StudyTimeScreen> {
  static const List<String> _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  int _dailyGoalHours = 2;
  TimeOfDay _preferredTime = const TimeOfDay(hour: 19, minute: 0);
  final Set<int> _studyDays = {0, 1, 2, 3, 4, 6};
  final Set<String> _selectedCourseIds = {};
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final provider = AttendanceProvider.of(context);
      _dailyGoalHours = provider.studyGoalHours;
      _preferredTime = provider.studyTime;
      _studyDays
        ..clear()
        ..addAll(provider.studyDays);
      _selectedCourseIds
        ..clear()
        ..addAll(
          provider.studyCourseIds.where(
            (id) => provider.courses.any((c) => c.id == id),
          ),
        );
      if (_selectedCourseIds.isEmpty && provider.courses.isNotEmpty) {
        _selectedCourseIds.add(provider.courses.first.id);
      }
      _initialized = true;
    }
  }

  Future<void> _pickTime() async {
    final picked = await showQuickTimePickerSheet(
      context,
      title: 'Set study time',
      initialTime: _preferredTime,
    );
    if (picked != null) {
      setState(() => _preferredTime = picked);
    }
  }

  void _toggleDay(int index) {
    setState(() {
      if (_studyDays.contains(index) && _studyDays.length > 1) {
        _studyDays.remove(index);
      } else {
        _studyDays.add(index);
      }
    });
  }

  void _savePlan() {
    AttendanceProvider.of(context).updateStudyPlan(
      goalHours: _dailyGoalHours,
      time: _preferredTime,
      days: _studyDays,
      courseIds: _selectedCourseIds,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved $_dailyGoalHours h/day study plan at ${_preferredTime.format(context)}.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final courses = AttendanceProvider.of(context).courses;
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
                Text(
                  'Study time',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                child: Column(
                  children: [
                    Text(
                      'Daily study goal',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: _dailyGoalHours > 1
                              ? () => setState(() => _dailyGoalHours--)
                              : null,
                          style: OutlinedButton.styleFrom(
                            shape: const CircleBorder(),
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(42, 42),
                            maximumSize: const Size(42, 42),
                            foregroundColor: colorScheme.onSurface,
                          ),
                          child: const Icon(Icons.remove_rounded, size: 20),
                        ),
                        const SizedBox(width: 24),
                        Text(
                          '$_dailyGoalHours h',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(width: 24),
                        IconButton.filled(
                          onPressed: _dailyGoalHours < 12
                              ? () => setState(() => _dailyGoalHours++)
                              : null,
                          icon: const Icon(Icons.add_rounded, size: 20),
                          style: IconButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: colorScheme.onPrimary,
                            minimumSize: const Size(42, 42),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Preferred study time',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                onTap: _pickTime,
                leading: Icon(
                  Icons.access_time_rounded,
                  color: colorScheme.onSurfaceVariant,
                ),
                title: Text(
                  _preferredTime.format(context),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Study days',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < _dayLetters.length; i++)
                  GestureDetector(
                    onTap: () => _toggleDay(i),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _studyDays.contains(i)
                            ? colorScheme.primary
                            : colorScheme.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _studyDays.contains(i)
                              ? colorScheme.primary
                              : colorScheme.outline,
                        ),
                      ),
                      child: Text(
                        _dayLetters[i],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _studyDays.contains(i)
                              ? colorScheme.onPrimary
                              : colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Subjects to study',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < courses.length; i++) ...[
                    CheckboxListTile(
                      controlAffinity: ListTileControlAffinity.leading,
                      value: _selectedCourseIds.contains(courses[i].id),
                      onChanged: (checked) {
                        setState(() {
                          if (checked == true) {
                            _selectedCourseIds.add(courses[i].id);
                          } else {
                            _selectedCourseIds.remove(courses[i].id);
                          }
                        });
                      },
                      title: Text(
                        courses[i].name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (i < courses.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _savePlan,
                child: const Text('Save study plan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
