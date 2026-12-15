import 'package:attendance_tracker/core/widgets/labeled_text_field.dart';
import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:material_ui/material_ui.dart';

/// Form screen for adding a new class matching the Add Class mockup.
class AddClassScreen extends StatefulWidget {
  const AddClassScreen({super.key});

  @override
  State<AddClassScreen> createState() => _AddClassScreenState();
}

class _AddClassScreenState extends State<AddClassScreen> {
  static const List<({String short, String full})> _weekDays = [
    (short: 'M', full: 'Mon'),
    (short: 'T', full: 'Tue'),
    (short: 'W', full: 'Wed'),
    (short: 'T', full: 'Thu'),
    (short: 'F', full: 'Fri'),
    (short: 'S', full: 'Sat'),
    (short: 'S', full: 'Sun'),
  ];

  static const List<Color> _palette = [
    Color(0xFF1C5FE6),
    Color(0xFF7C3AED),
    Color(0xFF0D9488),
    Color(0xFFD97706),
    Color(0xFFDB2777),
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _subjectController = TextEditingController();
  final _totalClassesController = TextEditingController(text: '40');
  final _attendedController = TextEditingController(text: '0');
  final _missedController = TextEditingController(text: '0');
  final _timeController = TextEditingController(text: '09:00');
  final _roomController = TextEditingController(text: 'Room 101');

  int _minGoal = 75;
  final Set<int> _selectedDayIndices = {0};

  @override
  void dispose() {
    _nameController.dispose();
    _subjectController.dispose();
    _totalClassesController.dispose();
    _attendedController.dispose();
    _missedController.dispose();
    _timeController.dispose();
    _roomController.dispose();
    super.dispose();
  }

  void _toggleDay(int index) {
    setState(() {
      if (_selectedDayIndices.contains(index) &&
          _selectedDayIndices.length > 1) {
        _selectedDayIndices.remove(index);
      } else {
        _selectedDayIndices.add(index);
      }
    });
  }

  void _saveCourse() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final provider = AttendanceProvider.of(context);
    final attended = int.tryParse(_attendedController.text.trim()) ?? 0;
    final missed = int.tryParse(_missedController.text.trim()) ?? 0;
    final total = int.tryParse(_totalClassesController.text.trim()) ?? 40;
    final now = DateTime.now();

    final initialRecords = <AttendanceRecord>[
      for (var i = 0; i < attended; i++)
        AttendanceRecord(
          date: now.subtract(Duration(days: i + 1)),
          status: AttendanceStatus.present,
        ),
      for (var i = 0; i < missed; i++)
        AttendanceRecord(
          date: now.subtract(Duration(days: attended + i + 1)),
          status: AttendanceStatus.absent,
        ),
    ];

    final days = (_selectedDayIndices.toList()..sort())
        .map((i) => _weekDays[i].full)
        .toList();

    final subject = _subjectController.text.trim();
    final room = _roomController.text.trim();

    final course = ClassCourse(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      code: subject.isEmpty ? 'COURSE' : subject,
      days: days,
      time: _timeController.text.trim(),
      room: room.isEmpty ? 'Room 101' : room,
      totalClasses: total > 0 ? total : 40,
      color: _palette[provider.courses.length % _palette.length],
      minGoal: _minGoal,
      records: initialRecords,
    );

    provider.addCourse(course);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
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
                    'Add class',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              LabeledTextField(
                label: 'Class name',
                hintText: 'e.g. Biology',
                controller: _nameController,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter class name'
                    : null,
              ),
              const SizedBox(height: 14),
              LabeledTextField(
                label: 'Subject',
                hintText: 'e.g. Life sciences',
                controller: _subjectController,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: LabeledTextField(
                      label: 'Total classes',
                      hintText: '40',
                      controller: _totalClassesController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Minimum attendance',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 13.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<int>(
                          initialValue: _minGoal,
                          items: const [65, 70, 75, 80, 85, 90]
                              .map(
                                (g) => DropdownMenuItem<int>(
                                  value: g,
                                  child: Text('$g%'),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _minGoal = v);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: LabeledTextField(
                      label: 'Already attended',
                      hintText: '0',
                      controller: _attendedController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LabeledTextField(
                      label: 'Already missed',
                      hintText: '0',
                      controller: _missedController,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: LabeledTextField(
                      label: 'Time',
                      hintText: '09:00',
                      controller: _timeController,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LabeledTextField(
                      label: 'Room',
                      hintText: 'Room 101',
                      controller: _roomController,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Days',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < _weekDays.length; i++)
                    GestureDetector(
                      onTap: () => _toggleDay(i),
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _selectedDayIndices.contains(i)
                              ? colorScheme.primary
                              : colorScheme.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedDayIndices.contains(i)
                                ? colorScheme.primary
                                : colorScheme.outline,
                          ),
                        ),
                        child: Text(
                          _weekDays[i].short,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: _selectedDayIndices.contains(i)
                                ? colorScheme.onPrimary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveCourse,
                  child: const Text('Save class'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
