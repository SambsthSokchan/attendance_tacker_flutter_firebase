import 'package:attendance_tracker/core/widgets/quick_time_picker_sheet.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Reminder preferences screen matching the Reminders mockup.
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  static const List<String> _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  bool _classReminder = true;
  bool _quizReminder = true;
  bool _examReminder = true;
  bool _studyReminder = false;
  final Set<int> _repeatDays = {0, 1, 2, 3, 4};
  TimeOfDay _remindTime = const TimeOfDay(hour: 7, minute: 30);
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final provider = AttendanceProvider.of(context);
      _classReminder = provider.dailyReminder;
      _quizReminder = provider.quizReminder;
      _examReminder = provider.examReminder;
      _studyReminder = provider.studyReminder;
      _repeatDays
        ..clear()
        ..addAll(provider.reminderDays);
      _remindTime = provider.reminderTime;
      _initialized = true;
    }
  }

  Future<void> _pickTime() async {
    final picked = await showQuickTimePickerSheet(
      context,
      title: 'Set reminder time',
      initialTime: _remindTime,
    );
    if (picked != null) {
      setState(() => _remindTime = picked);
    }
  }

  void _toggleDay(int index) {
    setState(() {
      if (_repeatDays.contains(index) && _repeatDays.length > 1) {
        _repeatDays.remove(index);
      } else {
        _repeatDays.add(index);
      }
    });
  }

  void _save() {
    AttendanceProvider.of(context).updateReminders(
      classReminder: _classReminder,
      quizReminder: _quizReminder,
      examReminder: _examReminder,
      studyReminder: _studyReminder,
      days: _repeatDays,
      time: _remindTime,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reminders saved for ${_remindTime.format(context)}.',
        ),
      ),
    );
    Navigator.of(context).pop();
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
                Text(
                  'Reminders',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Card(
              child: Column(
                children: [
                  _ReminderSwitchTile(
                    icon: Icons.notifications_none_rounded,
                    title: 'Class reminder',
                    subtitle: '15 minutes before',
                    value: _classReminder,
                    onChanged: (v) => setState(() => _classReminder = v),
                  ),
                  const Divider(height: 1),
                  _ReminderSwitchTile(
                    icon: Icons.menu_book_outlined,
                    title: 'Quiz reminder',
                    subtitle: '1 day before',
                    value: _quizReminder,
                    onChanged: (v) => setState(() => _quizReminder = v),
                  ),
                  const Divider(height: 1),
                  _ReminderSwitchTile(
                    icon: Icons.track_changes_rounded,
                    title: 'Exam reminder',
                    subtitle: '3 days before',
                    value: _examReminder,
                    onChanged: (v) => setState(() => _examReminder = v),
                  ),
                  const Divider(height: 1),
                  _ReminderSwitchTile(
                    icon: Icons.access_time_rounded,
                    title: 'Study reminder',
                    subtitle: 'Every day at study time',
                    value: _studyReminder,
                    onChanged: (v) => setState(() => _studyReminder = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Repeat on',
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
                        color: _repeatDays.contains(i)
                            ? colorScheme.primary
                            : colorScheme.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _repeatDays.contains(i)
                              ? colorScheme.primary
                              : colorScheme.outline,
                        ),
                      ),
                      child: Text(
                        _dayLetters[i],
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: _repeatDays.contains(i)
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
              'Remind me at',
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
                  _remindTime.format(context),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save reminders'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReminderSwitchTile extends StatelessWidget {
  const _ReminderSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SwitchListTile(
      secondary: CircleAvatar(
        radius: 18,
        backgroundColor: colorScheme.primaryContainer,
        child: Icon(icon, size: 19, color: colorScheme.primary),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12.5,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}
