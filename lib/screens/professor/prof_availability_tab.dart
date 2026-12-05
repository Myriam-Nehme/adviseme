import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';
import '../shell_screen.dart';

/// Professor publishes weekly office hours (FR-13).
/// Lecture 2: restrain invalid hours (end before start, overlaps),
/// warn before removing hours that already have bookings, offer undo.
class ProfAvailabilityTab extends StatefulWidget {
  const ProfAvailabilityTab({super.key});

  @override
  State<ProfAvailabilityTab> createState() => _ProfAvailabilityTabState();
}

class _ProfAvailabilityTabState extends State<ProfAvailabilityTab> {
  static const _days = [
    DateTime.monday,
    DateTime.tuesday,
    DateTime.wednesday,
    DateTime.thursday,
    DateTime.friday,
    DateTime.saturday,
  ];
  static const _names = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  bool _saving = false;

  String _t(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

  Future<TimeOfDay?> _pick(String help, TimeOfDay initial) => showTimePicker(
        context: context,
        initialTime: initial,
        helpText: help,
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
      );

  void _toast(String text, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), action: action));
  }

  Future<void> _save(Map<int, List<List<int>>> hours, String message, {Map<int, List<List<int>>>? undoTo}) async {
    final state = AppScope.read(context);
    setState(() => _saving = true);
    await state.saveWeeklyHours(hours);
    if (!mounted) return;
    setState(() => _saving = false);
    _toast(message,
        action: undoTo == null
            ? null
            : SnackBarAction(label: 'Undo', onPressed: () => _save(undoTo, 'Change undone.')));
  }

  Future<void> _add(int weekday) async {
    final state = AppScope.read(context);
    final before = state.myWeeklyHours;
    final start = await _pick('Office hours start', const TimeOfDay(hour: 10, minute: 0));
    if (start == null || !mounted) return;
    final end = await _pick('Office hours end', TimeOfDay(hour: (start.hour + 1) % 24, minute: start.minute));
    if (end == null || !mounted) return;
    final s = start.hour * 60 + start.minute;
    final e = end.hour * 60 + end.minute;
    final minLen = state.professor!.sessionMinutes;

    // Restrain invalid input with a clear reason.
    if (e - s < minLen) {
      _toast('The end time must be at least $minLen minutes after the start.');
      return;
    }
    if (s < 7 * 60 || e > 20 * 60) {
      _toast('Office hours must be between 07:00 and 20:00.');
      return;
    }
    final day = before[weekday] ?? <List<int>>[];
    final overlap = day.any((w) => s < w[1] && e > w[0]);
    if (overlap) {
      _toast('These hours overlap hours you already have on ${_names[weekday - 1]}.');
      return;
    }
    final after = {for (final k in before.keys) k: [...before[k]!]};
    after[weekday] = [...day, [s, e]]..sort((a, b) => a[0].compareTo(b[0]));
    final slots = (e - s) ~/ minLen;
    await _save(after, 'Added ${_names[weekday - 1]} ${_t(s)}–${_t(e)} · $slots new slots per week.', undoTo: before);
  }

  Future<void> _remove(int weekday, List<int> window) async {
    final state = AppScope.read(context);
    final before = state.myWeeklyHours;
    final booked = state.bookingsInWindow(weekday, window[0], window[1]);
    if (booked > 0) {
      // Warn: removing hours never cancels students' meetings.
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Remove these hours?'),
          content: Text(
              '$booked student${booked == 1 ? ' is' : 's are'} already booked in ${_names[weekday - 1]} ${_t(window[0])}–${_t(window[1])}. '
              'Their meetings stay; only the free slots will disappear.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep hours')),
            TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Remove', style: TextStyle(color: AppColors.bad))),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    final after = {for (final k in before.keys) k: [...before[k]!]};
    after[weekday] = after[weekday]!.where((w) => !(w[0] == window[0] && w[1] == window[1])).toList();
    await _save(after, 'Removed ${_names[weekday - 1]} ${_t(window[0])}–${_t(window[1])}.', undoTo: before);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final prof = state.professor!;
    final hours = state.myWeeklyHours;
    final free = state.freeSlots(prof.id).length;
    final booked = state.profUpcoming.length;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20 + tabLeftPadding(context), 16, 20, tabBottomPadding(context)),
        children: [
          Row(children: [
            Expanded(child: Text('Office hours', style: AppText.title.copyWith(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.ink))),
            if (_saving) const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          ]),
          const SizedBox(height: 6),
          Text(
              'Students can book ${prof.sessionMinutes}-minute sessions in these hours, up to 14 days ahead.',
              style: AppText.small),
          const SizedBox(height: 14),
          Row(children: [
            Flexible(child: StatusTag('$free free slots', kind: TagKind.ok)),
            const SizedBox(width: 8),
            Flexible(child: StatusTag('$booked booked', kind: TagKind.info, icon: Icons.event_available_outlined)),
          ]),
          const SizedBox(height: 18),
          ..._days.map((d) {
            final windows = hours[d] ?? const <List<int>>[];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(_names[d - 1], style: AppText.bodyStrong)),
                    TextButton.icon(
                      onPressed: _saving ? null : () => _add(d),
                      icon: const Icon(Icons.add_rounded, size: 18),
                      label: const Text('Add', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  if (windows.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text('No office hours', style: AppText.small),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: windows
                          .map((w) => InputChip(
                                label: Text('${_t(w[0])} – ${_t(w[1])}',
                                    style: const TextStyle(fontWeight: FontWeight.w600)),
                                onDeleted: _saving ? null : () => _remove(d, w),
                                deleteButtonTooltipMessage: 'Remove these hours',
                                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ))
                          .toList(),
                    ),
                ]),
              ),
            );
          }),
          const SizedBox(height: 6),
          const InfoBanner(
            kind: BannerKind.info,
            message: 'Changing your hours never cancels a booked meeting. Removed hours only hide free slots.',
          ),
        ],
      ),
    );
  }
}
