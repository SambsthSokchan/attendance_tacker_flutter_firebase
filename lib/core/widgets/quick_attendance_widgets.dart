import 'package:attendance_tracker/core/widgets/attendance_status_badge.dart';
import 'package:attendance_tracker/features/attendance/models/class_course.dart';
import 'package:material_ui/material_ui.dart';

/// Visual styling helpers for [AttendanceStanding].
extension AttendanceStandingStyle on AttendanceStanding {
  String get label => switch (this) {
        AttendanceStanding.safe => 'Safe',
        AttendanceStanding.warning => 'Warning',
        AttendanceStanding.danger => 'Danger',
      };

  Color get backgroundColor => switch (this) {
        AttendanceStanding.safe => const Color(0xFFDCFCE7),
        AttendanceStanding.warning => const Color(0xFFFEF3C7),
        AttendanceStanding.danger => const Color(0xFFFEE2E2),
      };

  Color get foregroundColor => switch (this) {
        AttendanceStanding.safe => const Color(0xFF15803D),
        AttendanceStanding.warning => const Color(0xFFB45309),
        AttendanceStanding.danger => const Color(0xFFB91C1C),
      };

  Color get barColor => switch (this) {
        AttendanceStanding.safe => const Color(0xFF16A34A),
        AttendanceStanding.warning => const Color(0xFFF59E0B),
        AttendanceStanding.danger => const Color(0xFFDC2626),
      };
}

/// Pill badge showing a course's percentage and standing (e.g. `92% Safe`).
class StandingBadge extends StatelessWidget {
  const StandingBadge({
    super.key,
    required this.percentage,
    required this.standing,
  });

  final int percentage;
  final AttendanceStanding standing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: standing.backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$percentage% ${standing.label}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: standing.foregroundColor,
        ),
      ),
    );
  }
}

/// Three quick-mark buttons (`Present`, `Absent`, `Cancelled`) shared by Home and Classes.
/// When [markedStatus] is provided, displays the marked confirmation bar with an [onUndo] action.
class QuickMarkActionRow extends StatelessWidget {
  const QuickMarkActionRow({
    super.key,
    required this.onMark,
    this.markedStatus,
    this.onUndo,
  });

  final ValueChanged<AttendanceStatus> onMark;
  final AttendanceStatus? markedStatus;
  final VoidCallback? onUndo;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (markedStatus != null) {
      final (bg, fg, icon) = switch (markedStatus!) {
        AttendanceStatus.present => (
            isDark ? const Color(0xFF14532D) : const Color(0xFFDCFCE7),
            isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D),
            Icons.check_rounded,
          ),
        AttendanceStatus.late => (
            isDark ? const Color(0xFF422006) : const Color(0xFFFEF3C7),
            isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
            Icons.schedule_rounded,
          ),
        AttendanceStatus.absent => (
            isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
            isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
            Icons.close_rounded,
          ),
        AttendanceStatus.cancelled => (
            isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
            isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            Icons.block_rounded,
          ),
      };

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Marked ${markedStatus!.label.toLowerCase()}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
            if (onUndo != null)
              GestureDetector(
                onTap: onUndo,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Undo',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: _QuickActionPill(
            label: 'Present',
            icon: Icons.check_rounded,
            backgroundColor:
                isDark ? const Color(0xFF14532D) : const Color(0xFFDCFCE7),
            foregroundColor:
                isDark ? const Color(0xFF86EFAC) : const Color(0xFF15803D),
            onTap: () => onMark(AttendanceStatus.present),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionPill(
            label: 'Absent',
            icon: Icons.close_rounded,
            backgroundColor:
                isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
            foregroundColor:
                isDark ? const Color(0xFFFCA5A5) : const Color(0xFFB91C1C),
            onTap: () => onMark(AttendanceStatus.absent),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickActionPill(
            label: 'Cancelled',
            backgroundColor:
                isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
            foregroundColor:
                isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569),
            onTap: () => onMark(AttendanceStatus.cancelled),
          ),
        ),
      ],
    );
  }
}

class _QuickActionPill extends StatelessWidget {
  const _QuickActionPill({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: foregroundColor),
                const SizedBox(width: 4),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: foregroundColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
