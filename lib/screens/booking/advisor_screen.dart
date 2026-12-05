import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import '../../widgets/professor_status.dart';
import 'booking_flow.dart';

/// 04 · Step 2 - choose advisor / professor (FR-04).
/// Availability is visible before tapping; the chosen topic stays visible.
class AdvisorScreen extends StatelessWidget {
  final BookingDraft draft;
  const AdvisorScreen({super.key, required this.draft});

  void _choose(BuildContext context, Professor p) {
    final state = AppScope.read(context);
    // FR-17: one upcoming advising appointment with the same advisor at a time (Restrain).
    final existing = draft.type == BookingType.advising ? state.upcomingAdvisingWith(p.id) : null;
    if (existing != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            'You already have a meeting with ${p.shortName} on ${fmtDayTime(existing.slot.start)}. Cancel it first or choose another advisor.'),
      ));
      return;
    }
    draft.professor = p;
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screenForProfessor(context, draft)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final advising = draft.type == BookingType.advising;

    Widget row(Professor p, String subtitle) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassCard(
            onTap: () => _choose(context, p),
            child: Row(children: [
              Avatar(initials: p.initials, color: p.color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: AppText.bodyStrong),
                  Text(subtitle, style: AppText.small),
                  const SizedBox(height: 6),
                  ProfessorStatusTag(professor: p),
                ]),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
            ]),
          ),
        );

    final children = <Widget>[
      Row(children: [
        Flexible(child: StatusTag(draft.topic!.title, icon: draft.topic!.icon)),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Change', style: TextStyle(fontWeight: FontWeight.w600)),
        ),
      ]),
      const SizedBox(height: 10),
    ];

    if (advising) {
      final mine = state.myAdvisor;
      final next = state.nextFreeSlot(mine.id);
      children.addAll([
        const SectionLabel('Assigned to you'),
        GlassCard(
          onTap: () => _choose(context, mine),
          borderColor: AppColors.primary,
          borderWidth: 1.5,
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Row(children: [
              Avatar(initials: mine.initials, color: mine.color, size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(mine.name, style: AppText.bodyStrong.copyWith(fontSize: 16)),
                  Text(mine.title, style: AppText.small),
                ]),
              ),
            ]),
            const Divider(height: 26, color: AppColors.line),
            Row(children: [
              Flexible(child: ProfessorStatusTag(professor: mine)),
              const Spacer(),
              if (next != null)
                const Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('View times', style: TextStyle(fontWeight: FontWeight.w600)),
                  Icon(Icons.chevron_right_rounded, color: AppColors.primary, size: 18),
                ]),
            ]),
          ]),
        ),
        if (state.otherAdvisors.isNotEmpty) ...[
          const SizedBox(height: 22),
          const SectionLabel('Department advisors'),
          ...state.otherAdvisors.map((p) => row(p, p.title)),
        ],
      ]);
    } else {
      children.addAll([
        const SectionLabel('Your courses'),
        ...state.myCourseProfessors.map((p) => row(p, '${p.courses.join(', ')} · ${p.title}')),
      ]);
    }

    return StepScaffold(
      appBarTitle: appBarTitleFor(draft),
      step: 2,
      stepLabel: advising ? 'Advisor' : 'Professor',
      title: advising ? 'Choose your advisor' : 'Choose a professor',
      helpText: advising
          ? 'Your assigned advisor knows your file best. If they are fully booked, you can book their next opening or send an emergency request.'
          : 'Only the professors of the courses you are enrolled in are listed. Their next free time is shown before you tap.',
      children: children,
    );
  }
}
