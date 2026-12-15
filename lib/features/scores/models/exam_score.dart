/// A single graded exam or quiz score for a course.
class ExamScore {
  const ExamScore({
    required this.id,
    required this.courseId,
    required this.title,
    required this.score,
    this.maxScore = 100,
    required this.date,
  });

  final String id;
  final String courseId;
  final String title;
  final int score;
  final int maxScore;
  final DateTime date;

  int get percentage => maxScore == 0 ? 0 : ((score / maxScore) * 100).round();

  Map<String, dynamic> toMap() => {
        'courseId': courseId,
        'title': title,
        'score': score,
        'maxScore': maxScore,
        'date': date.toIso8601String(),
      };

  factory ExamScore.fromMap(String id, Map<String, dynamic> map) {
    return ExamScore(
      id: id,
      courseId: map['courseId'] as String? ?? '',
      title: map['title'] as String? ?? 'Exam',
      score: map['score'] as int? ?? 0,
      maxScore: map['maxScore'] as int? ?? 100,
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
