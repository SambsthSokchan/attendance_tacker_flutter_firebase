import 'package:attendance_tracker/core/utils/date_formatters.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/scores/models/exam_score.dart';
import 'package:attendance_tracker/features/scores/screens/add_exam_score_screen.dart';
import 'package:attendance_tracker/features/scores/screens/all_exams_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Scores tab matching the Scores mockup with subject chips, chart, and exam list.
class ScoresScreen extends StatefulWidget {
  const ScoresScreen({super.key});

  @override
  State<ScoresScreen> createState() => _ScoresScreenState();
}

class _ScoresScreenState extends State<ScoresScreen> {
  String? _selectedCourseId;

  void _openAddScore(BuildContext context, String courseId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddExamScoreScreen(initialCourseId: courseId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = AttendanceProvider.of(context);
    final courses = provider.courses;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (courses.isEmpty) {
      return const SafeArea(
        child: Center(child: Text('Add a class first to track scores.')),
      );
    }

    final activeCourseId =
        courses.any((c) => c.id == _selectedCourseId)
            ? _selectedCourseId!
            : courses.first.id;
    final scores = provider.scoresForCourse(activeCourseId);

    final latest = scores.isNotEmpty ? scores.last : null;
    final bestPct = scores.isEmpty
        ? 0
        : scores.map((s) => s.percentage).reduce((a, b) => a > b ? a : b);
    final avgPct = scores.isEmpty
        ? 0
        : (scores.fold<int>(0, (sum, s) => sum + s.percentage) / scores.length)
            .round();

    final recentReversed = scores.reversed.toList();
    final visibleExams = recentReversed.take(2).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Scores',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
              IconButton.filled(
                onPressed: () => _openAddScore(context, activeCourseId),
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
                for (var i = 0; i < courses.length; i++) ...[
                  ChoiceChip(
                    label: Text(courses[i].name),
                    selected: courses[i].id == activeCourseId,
                    onSelected: (_) =>
                        setState(() => _selectedCourseId = courses[i].id),
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: courses[i].id == activeCourseId
                          ? colorScheme.onPrimary
                          : colorScheme.onSurfaceVariant,
                    ),
                    selectedColor: colorScheme.primary,
                    backgroundColor: colorScheme.surface,
                    side: BorderSide(
                      color: courses[i].id == activeCourseId
                          ? colorScheme.primary
                          : colorScheme.outline,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  if (i < courses.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ScoreMetricCard(
                  label: 'Latest',
                  value: latest != null
                      ? '${latest.score}/${latest.maxScore}'
                      : '--',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScoreMetricCard(
                  label: 'Best',
                  value: scores.isNotEmpty ? '$bestPct%' : '--',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ScoreMetricCard(
                  label: 'Average',
                  value: scores.isNotEmpty ? '$avgPct%' : '--',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ScoreProgressChartCard(scores: scores),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recent exams',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
              if (scores.length > 2)
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => AllExamsScreen(
                          courseId: activeCourseId,
                        ),
                      ),
                    );
                  },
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
          if (visibleExams.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'No exam scores recorded yet.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            )
          else
            for (var i = 0; i < visibleExams.length; i++) ...[
              _RecentExamCard(exam: visibleExams[i]),
              if (i < visibleExams.length - 1) const SizedBox(height: 10),
            ],
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _openAddScore(context, activeCourseId),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Add exam score'),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScoreMetricCard extends StatelessWidget {
  const _ScoreMetricCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScoreProgressChartCard extends StatelessWidget {
  const _ScoreProgressChartCard({required this.scores});

  final List<ExamScore> scores;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final chartScores =
        scores.length > 5 ? scores.sublist(scores.length - 5) : scores;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Score progress',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            if (chartScores.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'Add exam scores to see your progress chart.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              SizedBox(
                height: 155,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < chartScores.length; i++)
                      Expanded(
                        child: _ScoreBarColumn(
                          exam: chartScores[i],
                          isLatest: i == chartScores.length - 1,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ScoreBarColumn extends StatelessWidget {
  const _ScoreBarColumn({
    required this.exam,
    required this.isLatest,
  });

  final ExamScore exam;
  final bool isLatest;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fraction = (exam.percentage / 100).clamp(0.12, 1.0);
    final barHeight = 104 * fraction;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          '${exam.score}',
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 32,
          height: barHeight,
          decoration: BoxDecoration(
            color: isLatest
                ? colorScheme.primary
                : colorScheme.primary.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          exam.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RecentExamCard extends StatelessWidget {
  const _RecentExamCard({required this.exam});

  final ExamScore exam;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final dateStr =
        '${exam.date.day.toString().padLeft(2, '0')} ${DateFormatters.monthShort(exam.date)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exam.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateStr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFDCFCE7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${exam.score}/${exam.maxScore}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF15803D),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
