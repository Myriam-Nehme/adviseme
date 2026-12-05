import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import 'booking_flow.dart';
import 'review_screen.dart';

class TimeScreen extends StatefulWidget {
  final BookingDraft draft;
  const TimeScreen({super.key, required this.draft});

  @override
  State<TimeScreen> createState() => _TimeScreenState();
}

class _TimeScreenState extends State<TimeScreen> {
  DateTime? _day;
  Slot? _slot;

  @override
  void initState() {
    super.initState();
    _slot = widget.draft.slot;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = widget.draft.professor!;
    final days = state.windowDaysList;
    _day ??= _slot != null ? dateOnly(_slot!.start) : (state.nextFreeSlot(p.id) != null ? dateOnly(state.nextFreeSlot(p.id)!.start) : days.first);
    final slots = state.freeSlotsOn(p.id, _day!);
    if (_slot != null && !_slot!.isFree) _slot = null;
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1100;
    final tablet = width >= 780;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final morning = slots.where((s) => toBeirut(s.start).hour < 12).toList();
    final afternoon = slots.where((s) => toBeirut(s.start).hour >= 12).toList();

    Widget slotChip(Slot s) {
      final selected = _slot?.id == s.id;
      return Semantics(
        selected: selected,
        button: true,
        label: '${fmtDay(s.start)} at ${fmtTime(s.start)}',
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => setState(() => _slot = s),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 54,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : (dark ? const Color(0xAA202A42) : Colors.white.withAlpha(185)),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: selected ? AppColors.primary : (dark ? AppColors.darkLine : Colors.white)),
              boxShadow: selected ? [BoxShadow(color: AppColors.primary.withAlpha(95), blurRadius: 20, offset: const Offset(0, 10), spreadRadius: -10)] : null,
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              if (selected) const Icon(Icons.check_rounded, size: 17, color: Colors.white),
              if (selected) const SizedBox(width: 5),
              Text(fmtTime(s.start), style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5, color: selected ? Colors.white : (dark ? Colors.white : AppColors.ink), fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ),
        ),
      );
    }

    Widget slotGrid(List<Slot> list) {
      final count = desktop ? 4 : (tablet ? 4 : 3);
      return GridView.count(
        crossAxisCount: count,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: desktop ? 2.55 : 2.15,
        children: list.map(slotChip).toList(),
      );
    }

    final dayPicker = desktop
        ? GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 0.9),
            itemCount: days.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, i) {
              final d = days[i];
              final free = state.freeSlotsOn(p.id, d).length;
              final selected = sameDay(d, _day!);
              final enabled = free > 0;
              return _DayCard(day: d, freeCount: free, selected: selected, enabled: enabled, onTap: enabled ? () => setState(() { _day = d; _slot = null; }) : null);
            },
          )
        : SizedBox(
            height: scaledHeight(context, 86),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final d = days[i];
                final free = state.freeSlotsOn(p.id, d).length;
                final selected = sameDay(d, _day!);
                final enabled = free > 0;
                return SizedBox(
                  width: 62,
                  child: _DayCard(day: d, freeCount: free, selected: selected, enabled: enabled, onTap: enabled ? () => setState(() { _day = d; _slot = null; }) : null),
                );
              },
            ),
          );

    return StepScaffold(
      appBarTitle: appBarTitleFor(widget.draft),
      step: 3,
      stepLabel: 'Time',
      title: 'Pick a time',
      helpText: 'Only free times in the next 14 days are shown. Taken and past times are hidden, so any time you see can really be booked. Greyed-out days are fully booked.',
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.info_outline_rounded, size: 14, color: AppColors.muted),
            const SizedBox(width: 6),
            Flexible(child: Text(_slot == null ? 'Choose a date and time to continue' : 'Past and taken slots are never shown', style: AppText.small, textAlign: TextAlign.center)),
          ]),
        ),
        PrimaryButton(
          label: 'Continue',
          trailing: _slot == null ? null : fmtDayTime(_slot!.start),
          onPressed: _slot == null ? null : () { widget.draft.slot = _slot; Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReviewScreen(draft: widget.draft))); },
        ),
      ]),
      children: [
        GlassCard(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Avatar(initials: p.initials, color: p.color, size: 42),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name, style: AppText.bodyStrong.copyWith(fontSize: 15)),
              Text('${p.office} · ${p.sessionMinutes}-minute sessions', style: AppText.small),
            ])),
            StatusTag('${slots.length} free today', kind: slots.isEmpty ? TagKind.neutral : TagKind.ok),
          ]),
        ),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: Text('${monthLong(_day!)} ${_day!.year}', style: AppText.bodyStrong)),
          Text('Next 14 days', style: TextStyle(color: dark ? AppColors.darkMuted : AppColors.muted, fontSize: 12.5)),
        ]),
        const SizedBox(height: 10),
        dayPicker,
        const SizedBox(height: 22),
        if (slots.isEmpty) const InfoBanner(kind: BannerKind.info, message: 'No free times on this day. Pick another day above.'),
        if (morning.isNotEmpty) ...[
          const SectionLabel('Morning'),
          slotGrid(morning),
          const SizedBox(height: 18),
        ],
        if (afternoon.isNotEmpty) ...[
          const SectionLabel('Afternoon'),
          slotGrid(afternoon),
        ],
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  final DateTime day;
  final int freeCount;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;
  const _DayCard({required this.day, required this.freeCount, required this.selected, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      label: '${fmtDay(day)}, ${enabled ? '$freeCount free' : 'full'}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : enabled ? (dark ? const Color(0xAA202A42) : Colors.white.withAlpha(185)) : (dark ? const Color(0x66202A42) : const Color(0xFFE9ECF2)),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: selected ? AppColors.primary : (dark ? AppColors.darkLine : Colors.white)),
            boxShadow: selected ? const [BoxShadow(color: Color(0x664F46E5), blurRadius: 18, offset: Offset(0, 10), spreadRadius: -8)] : null,
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(weekdayShort(day).toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: selected ? const Color(0xFFD6D2FF) : (dark ? AppColors.darkMuted : AppColors.muted))),
            Text('${day.day}', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: selected ? Colors.white : (enabled ? (dark ? Colors.white : AppColors.ink) : const Color(0xFF9AA1B2)))),
            Text(enabled ? '$freeCount free' : 'Full', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: selected ? Colors.white : (enabled ? (dark ? const Color(0xFF66E5B6) : AppColors.ok) : (dark ? AppColors.darkMuted : AppColors.muted)))),
          ]),
        ),
      ),
    );
  }
}
