import 'package:attendance_tracker/core/widgets/confirm_action_dialog.dart';
import 'package:attendance_tracker/features/attendance/providers/attendance_provider.dart';
import 'package:attendance_tracker/features/auth/screens/login_screen.dart';
import 'package:attendance_tracker/features/auth/utils/auth_helpers.dart';
import 'package:attendance_tracker/features/profile/screens/edit_profile_screen.dart';
import 'package:attendance_tracker/features/profile/screens/minimum_attendance_screen.dart';
import 'package:attendance_tracker/features/profile/screens/reminders_screen.dart';
import 'package:attendance_tracker/features/profile/screens/semester_dates_screen.dart';
import 'package:attendance_tracker/features/profile/screens/special_days_screen.dart';
import 'package:attendance_tracker/features/profile/screens/study_time_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

/// Account & settings screen matching the Account mockup.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _initialsFor(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  Future<void> _editGoal(
    BuildContext context,
    AttendanceProvider provider,
  ) async {
    var selectedGoal = provider.defaultMinGoal.toDouble();
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Minimum Attendance Goal'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${selectedGoal.round()}%',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  Slider(
                    value: selectedGoal,
                    min: 50,
                    max: 95,
                    divisions: 9,
                    onChanged: (value) =>
                        setDialogState(() => selectedGoal = value),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(selectedGoal.round()),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      provider.setDefaultMinGoal(result);
    }
  }

  void _showInfoMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final provider = AttendanceProvider.of(context);
    final displayName = AuthHelpers.currentDisplayName();
    final email = AuthHelpers.currentEmail();
    final initials = _initialsFor(displayName);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Text(
            'Account',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const EditProfileScreen(),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Text(
                        initials,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                _AccountOptionTile(
                  icon: Icons.notifications_none_rounded,
                  title: 'Reminders',
                  subtitle: 'Class, quiz and exam alerts',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RemindersScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _AccountOptionTile(
                  icon: Icons.access_time_rounded,
                  title: 'Study time',
                  subtitle: 'Daily goal and schedule',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const StudyTimeScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _AccountOptionTile(
                  icon: Icons.track_changes_rounded,
                  title: 'Minimum attendance',
                  subtitle: 'Default is ${provider.defaultMinGoal}%',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MinimumAttendanceScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _AccountOptionTile(
                  icon: Icons.wb_sunny_outlined,
                  title: 'Holidays and cancelled classes',
                  subtitle: 'Do not count against attendance',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SpecialDaysScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _AccountOptionTile(
                  icon: Icons.calendar_today_outlined,
                  title: 'Semester dates',
                  subtitle: '${provider.semesterName} · ${provider.teachingWeeks} weeks',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SemesterDatesScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: CircleAvatar(
                    radius: 18,
                    backgroundColor: colorScheme.primaryContainer,
                    child: Icon(
                      Icons.dark_mode_outlined,
                      size: 19,
                      color: colorScheme.primary,
                    ),
                  ),
                  title: const Text(
                    'Dark mode',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                  ),
                  subtitle: Text(
                    'Switch between light and dark',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  value: provider.darkMode,
                  onChanged: provider.setDarkMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                final confirmed = await showConfirmActionDialog(
                  context,
                  title: 'Log out?',
                  message: 'You can log back in any time.',
                  confirmLabel: 'Log out',
                );
                if (!confirmed || !context.mounted) return;
                if (Firebase.apps.isNotEmpty) {
                  await FirebaseAuth.instance.signOut();
                }
                if (!context.mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  LoginScreen.routeName,
                  (_) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2),
                foregroundColor:
                    isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626),
              ),
              icon: const Icon(Icons.logout_rounded, size: 19),
              label: const Text('Log out'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                provider.resetDemo();
                _showInfoMessage(context, 'Demo data restored.');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark
                    ? const Color(0xFF1E293B)
                    : const Color(0xFFF1F5F9),
                foregroundColor: colorScheme.onSurfaceVariant,
              ),
              child: const Text('Restart demo'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountOptionTile extends StatelessWidget {
  const _AccountOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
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
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}
