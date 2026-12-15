import 'package:attendance_tracker/core/widgets/labeled_text_field.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/scores/models/exam_score.dart';
import 'package:material_ui/material_ui.dart';

/// Form screen for adding a new exam or quiz score matching the Add Exam Score mockup.
class AddExamScoreScreen extends StatefulWidget {
  const AddExamScoreScreen({
    super.key,
    this.initialCourseId,
  });

  final String? initialCourseId;

  @override
  State<AddExamScoreScreen> createState() => _AddExamScoreScreenState();
}

class _AddExamScoreScreenState extends State<AddExamScoreScreen> {
  final _formKey = GlobalKey<FormState>();
  final _examNameController = TextEditingController();
  final _scoreController = TextEditingController();
  final _totalMarksController = TextEditingController(text: '100');
  String? _selectedCourseId;

  @override
  void initState() {
    super.initState();
    _selectedCourseId = widget.initialCourseId;
  }

  @override
  void dispose() {
    _examNameController.dispose();
    _scoreController.dispose();
    _totalMarksController.dispose();
    super.dispose();
  }

  void _saveExam(AttendanceProvider provider, String courseId) {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final score = int.parse(_scoreController.text.trim());
    final maxScore = int.parse(_totalMarksController.text.trim());

    provider.addExamScore(
      ExamScore(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        courseId: courseId,
        title: _examNameController.text.trim(),
        score: score,
        maxScore: maxScore,
        date: DateTime.now(),
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = AttendanceProvider.of(context);
    final courses = provider.courses;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final activeCourseId =
        courses.any((c) => c.id == _selectedCourseId)
            ? _selectedCourseId!
            : courses.first.id;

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
                    'Add exam score',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Class',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: activeCourseId,
                items: courses
                    .map(
                      (c) => DropdownMenuItem<String>(
                        value: c.id,
                        child: Text(c.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCourseId = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              LabeledTextField(
                label: 'Exam name',
                hintText: 'e.g. Quiz 5',
                controller: _examNameController,
                textInputAction: TextInputAction.next,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter exam name'
                    : null,
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: LabeledTextField(
                      label: 'Score',
                      hintText: '85',
                      controller: _scoreController,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = int.tryParse(v?.trim() ?? '');
                        if (n == null || n < 0) return 'Enter valid score';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: LabeledTextField(
                      label: 'Total marks',
                      hintText: '100',
                      controller: _totalMarksController,
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = int.tryParse(v?.trim() ?? '');
                        if (n == null || n <= 0) return 'Must be > 0';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _saveExam(provider, activeCourseId),
                  child: const Text('Save exam'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
