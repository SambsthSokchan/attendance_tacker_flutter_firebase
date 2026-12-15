import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:material_ui/material_ui.dart';

/// Visual styling tokens for each [AttendanceStatus].
extension AttendanceStatusStyle on AttendanceStatus {
  String get label => switch (this) {
        AttendanceStatus.present => 'Present',
        AttendanceStatus.late => 'Late',
        AttendanceStatus.absent => 'Absent',
        AttendanceStatus.cancelled => 'Cancelled',
      };

  Color get backgroundColor => switch (this) {
        AttendanceStatus.present => const Color(0xFFDCFCE7),
        AttendanceStatus.late => const Color(0xFFFEF3C7),
        AttendanceStatus.absent => const Color(0xFFFEE2E2),
        AttendanceStatus.cancelled => const Color(0xFFF1F5F9),
      };

  Color get foregroundColor => switch (this) {
        AttendanceStatus.present => const Color(0xFF15803D),
        AttendanceStatus.late => const Color(0xFFB45309),
        AttendanceStatus.absent => const Color(0xFFB91C1C),
        AttendanceStatus.cancelled => const Color(0xFF475569),
      };

  Color get dotColor => switch (this) {
        AttendanceStatus.present => const Color(0xFF16A34A),
        AttendanceStatus.late => const Color(0xFFD97706),
        AttendanceStatus.absent => const Color(0xFFDC2626),
        AttendanceStatus.cancelled => const Color(0xFF64748B),
      };
}

/// Pill badge displaying an [AttendanceStatus].
class AttendanceStatusBadge extends StatelessWidget {
  const AttendanceStatusBadge({
    super.key,
    required this.status,
  });

  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: status.foregroundColor,
        ),
      ),
    );
  }
}
