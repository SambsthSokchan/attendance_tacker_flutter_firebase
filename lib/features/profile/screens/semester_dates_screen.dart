import 'package:attendance_tracker/core/utils/date_formatters.dart';
import 'package:attendance_tracker/core/widgets/labeled_text_field.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Semester dates configuration screen matching the Semester Dates mockup.
class SemesterDatesScreen extends StatefulWidget {
  const SemesterDatesScreen({super.key});

  @override
  State<SemesterDatesScreen> createState() => _SemesterDatesScreenState();
}

class _SemesterDatesScreenState extends State<SemesterDatesScreen> {
  final _nameController = TextEditingController();
  final _weeksController = TextEditingController();
  DateTime _startDate = DateTime(2026, 9, 1);
  DateTime _endDate = DateTime(2026, 12, 18);
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final provider = AttendanceProvider.of(context);
      _nameController.text = provider.semesterName;
      _weeksController.text = '${provider.teachingWeeks}';
      _startDate = provider.semesterStartDate;
      _endDate = provider.semesterEndDate;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weeksController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) =>
      '${DateFormatters.monthShort(date)} ${date.day}, ${date.year}';

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _save() {
    final name = _nameController.text.trim();
    final weeks = int.tryParse(_weeksController.text.trim()) ?? 16;
    AttendanceProvider.of(context).updateSemesterDates(
      name: name.isEmpty ? 'Fall 2026' : name,
      startDate: _startDate,
      endDate: _endDate,
      teachingWeeks: weeks > 0 ? weeks : 16,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved ${name.isEmpty ? 'Fall 2026' : name} (${_formatDate(_startDate)} – ${_formatDate(_endDate)}).',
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
                  'Semester dates',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            LabeledTextField(
              label: 'Semester name',
              hintText: 'Fall 2026',
              controller: _nameController,
            ),
            const SizedBox(height: 14),
            Text(
              'Start date',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                onTap: () => _pickDate(isStart: true),
                title: Text(
                  _formatDate(_startDate),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'End date',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: ListTile(
                onTap: () => _pickDate(isStart: false),
                title: Text(
                  _formatDate(_endDate),
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: 14),
            LabeledTextField(
              label: 'Teaching weeks',
              hintText: '16',
              controller: _weeksController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
