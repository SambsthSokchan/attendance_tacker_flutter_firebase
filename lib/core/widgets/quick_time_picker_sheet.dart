import 'package:material_ui/material_ui.dart';

/// Displays a bottom-sheet time picker matching the Set Reminder / Study Time mockups.
Future<TimeOfDay?> showQuickTimePickerSheet(
  BuildContext context, {
  required String title,
  required TimeOfDay initialTime,
}) {
  return showModalBottomSheet<TimeOfDay>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _QuickTimePickerSheet(
      title: title,
      initialTime: initialTime,
    ),
  );
}

class _QuickTimePickerSheet extends StatefulWidget {
  const _QuickTimePickerSheet({
    required this.title,
    required this.initialTime,
  });

  final String title;
  final TimeOfDay initialTime;

  @override
  State<_QuickTimePickerSheet> createState() => _QuickTimePickerSheetState();
}

class _QuickTimePickerSheetState extends State<_QuickTimePickerSheet> {
  static const List<int> _minutes = [0, 15, 30, 45];

  late int _hour12;
  late int _minute;
  late bool _isPm;

  @override
  void initState() {
    super.initState();
    _isPm = widget.initialTime.period == DayPeriod.pm;
    final h = widget.initialTime.hourOfPeriod;
    _hour12 = h == 0 ? 12 : h;
    final rawMin = widget.initialTime.minute;
    _minute = _minutes.reduce(
      (a, b) => (rawMin - a).abs() <= (rawMin - b).abs() ? a : b,
    );
  }

  void _confirm() {
    var hour24 = _hour12 % 12;
    if (_isPm) hour24 += 12;
    Navigator.of(context).pop(TimeOfDay(hour: hour24, minute: _minute));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            for (final rowHours in const [
              [1, 2, 3, 4, 5, 6],
              [7, 8, 9, 10, 11, 12],
            ]) ...[
              Row(
                children: [
                  for (var i = 0; i < rowHours.length; i++) ...[
                    Expanded(
                      child: _SelectablePill(
                        label: '${rowHours[i]}',
                        selected: _hour12 == rowHours[i],
                        onTap: () => setState(() => _hour12 = rowHours[i]),
                      ),
                    ),
                    if (i < rowHours.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 8),
            ],
            const SizedBox(height: 4),
            Row(
              children: [
                for (var i = 0; i < _minutes.length; i++) ...[
                  Expanded(
                    child: _SelectablePill(
                      label: _minutes[i].toString().padLeft(2, '0'),
                      selected: _minute == _minutes[i],
                      onTap: () => setState(() => _minute = _minutes[i]),
                    ),
                  ),
                  if (i < _minutes.length - 1) const SizedBox(width: 8),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SelectablePill(
                    label: 'AM',
                    selected: !_isPm,
                    onTap: () => setState(() => _isPm = false),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SelectablePill(
                    label: 'PM',
                    selected: _isPm,
                    onTap: () => setState(() => _isPm = true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _confirm,
                child: const Text('Set time'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectablePill extends StatelessWidget {
  const _SelectablePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? colorScheme.primaryContainer : colorScheme.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? colorScheme.primary : colorScheme.outline,
              width: selected ? 1.4 : 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: selected ? colorScheme.primary : colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
