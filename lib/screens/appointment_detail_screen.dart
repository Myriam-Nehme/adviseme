import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/glass.dart';
import '../widgets/photo_view.dart';
import 'features/appointment_tools.dart';
import 'features/study_hub.dart';

/// Appointment details with cancellation (FR-11).
/// Lecture 2: confirm drastic actions, keep the safe option primary and
/// separate it from the destructive one, and offer Undo afterwards.
class AppointmentDetailScreen extends StatelessWidget {
  final Booking booking;
  const AppointmentDetailScreen({super.key, required this.booking});

  Future<void> _askCancel(BuildContext context) async {
    final state = AppScope.read(context);
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x47141C3C),
      builder: (_) => _CancelSheet(booking: booking, deadline: state.cancelDeadline(booking)),
    );
    if (confirmed != true || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await state.cancel(booking);
      navigator.pop();
      messenger.showSnackBar(SnackBar(
        content: const Text('Appointment cancelled. The slot is free for other students.'),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            try {
              await state.restore(booking);
            } on BookingRuleException catch (e) {
              messenger.showSnackBar(SnackBar(content: Text(e.message)));
            }
          },
        ),
      ));
    } on BookingRuleException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final b = booking;
    final isUpcoming = b.status == BookingStatus.upcoming && b.slot.end.isAfter(state.clock());
    final canCancel = isUpcoming && state.canCancel(b);

    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(children: [
            Icon(icon, size: 20, color: AppColors.muted),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 12),
            Expanded(
                child: Text(value,
                    textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
          ]),
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Row(children: [
                GlassIconButton(
                    icon: Icons.chevron_left_rounded, tooltip: 'Back', onPressed: () => Navigator.pop(context)),
                const Expanded(child: Text('Appointment', textAlign: TextAlign.center, style: AppText.h2)),
                const SizedBox(width: 48),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 24), children: [
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Avatar(initials: b.professor.initials, color: b.professor.color, size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(b.professor.name, style: AppText.bodyStrong.copyWith(fontSize: 16.5)),
                        Text(b.professor.title, style: AppText.small),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 12),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Column(children: [
                    row(Icons.calendar_today_outlined, 'When',
                        '${fmtDay(b.slot.start)} · ${fmtTime(b.slot.start)}–${fmtTime(b.slot.end)}'),
                    const Divider(height: 1, color: AppColors.line),
                    row(Icons.place_outlined, 'Where', b.professor.office),
                    const Divider(height: 1, color: AppColors.line),
                    row(b.topic.icon, 'Topic', b.topic.title),
                    const Divider(height: 1, color: AppColors.line),
                    row(Icons.category_outlined, 'Type', b.type.label),
                  ]),
                ),
                const SizedBox(height:12),
                GlassCard(child: Column(children:[
                  if(isUpcoming) TextButton.icon(onPressed:()=>openFeature(context,AppointmentPass(booking:b)),icon:const Icon(Icons.qr_code),label:const Text('Appointment pass')),
                  if(isUpcoming) TextButton.icon(onPressed:()=>addCalendar(context,b),icon:const Icon(Icons.event),label:const Text('Add to Google Calendar')),
                  if(canCancel) TextButton.icon(onPressed:()=>rescheduleDialog(context,b),icon:const Icon(Icons.edit_calendar),label:const Text('Reschedule')),
                  TextButton.icon(onPressed:()=>openFeature(context,BookingChat(booking:b)),icon:const Icon(Icons.chat),label:const Text('Messages')),
                ])),
                if (b.note.isNotEmpty || b.attachment != null) ...[
                  const SizedBox(height: 18),
                  const SectionLabel('Shared with the professor'),
                  GlassCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      if (b.note.isNotEmpty) Text(b.note, style: AppText.body),
                      if (b.attachment != null) ...[
                        if (b.note.isNotEmpty) const SizedBox(height: 10),
                        if (b.photo != null)
                          PhotoView(b.photo!)
                        else
                          Row(children: [
                            const Icon(Icons.image_outlined, size: 18, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Flexible(child: Text(b.attachment!, style: const TextStyle(fontWeight: FontWeight.w600))),
                          ]),
                      ],
                    ]),
                  ),
                ],
                if (isUpcoming) ...[
                  const SizedBox(height: 18),
                  GlassCard(
                    child: Row(children: [
                      const Icon(Icons.notifications_none_rounded, color: AppColors.ink2),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Reminders', style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('24 h and 1 h before', style: AppText.small),
                        ]),
                      ),
                      Switch(value: b.reminders, onChanged: (v) => state.setReminders(b, v)),
                    ]),
                  ),
                  const SizedBox(height: 18),
                  if (canCancel)
                    InfoBanner(
                        kind: BannerKind.info,
                        message: 'Free cancellation until ${fmtDayTime(state.cancelDeadline(b))}.')
                  else
                    const InfoBanner(
                        kind: BannerKind.warn,
                        message: 'Cancellation closes 2 hours before the meeting. Please contact the professor directly.'),
                ] else ...[
                  const SizedBox(height: 18),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: StatusTag(
                    b.status == BookingStatus.cancelled ? 'Cancelled' : 'Completed',
                    kind: b.status == BookingStatus.cancelled ? TagKind.bad : TagKind.neutral,
                    icon: b.status == BookingStatus.cancelled ? Icons.close_rounded : Icons.check_rounded,
                  ),
                  ),
                ],
              ]),
            ),
            if (isUpcoming)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: SecondaryButton(
                  label: 'Cancel appointment',
                  icon: Icons.delete_outline_rounded,
                  foreground: canCancel ? AppColors.bad : AppColors.muted,
                  borderColor: canCancel ? AppColors.badBorder : null,
                  onPressed: canCancel ? () => _askCancel(context) : null,
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// 09 · "Cancel this appointment?" confirmation.
class _CancelSheet extends StatelessWidget {
  final Booking booking;
  final DateTime deadline;
  const _CancelSheet({required this.booking, required this.deadline});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return GlassSheet(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        const Align(
            alignment: Alignment.centerLeft,
            child: IconBox(Icons.delete_outline_rounded, bg: AppColors.badSoft, fg: AppColors.bad, size: 58)),
        const SizedBox(height: 16),
        Text('Cancel this appointment?', style: AppText.title.copyWith(fontSize: 22)),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(children: [
            const TextSpan(text: 'Your meeting with '),
            TextSpan(
                text: '${b.professor.shortName} on ${fmtDayTime(b.slot.start)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const TextSpan(text: ' will be released to other students.'),
          ]),
          style: AppText.body,
        ),
        const SizedBox(height: 16),
        InfoBanner(
            kind: BannerKind.info,
            message: 'Free cancellation until ${fmtDayTime(deadline)}. Your emergency request is not used.'),
        const SizedBox(height: 22),
        // Safe action first and primary...
        PrimaryButton(label: 'Keep appointment', onPressed: () => Navigator.pop(context, false)),
        // ...destructive action spaced apart, different style, explicit wording.
        const SizedBox(height: 26),
        SecondaryButton(
          label: 'Yes, cancel appointment',
          icon: Icons.delete_outline_rounded,
          foreground: AppColors.bad,
          borderColor: AppColors.badBorder,
          onPressed: () => Navigator.pop(context, true),
        ),
      ]),
    );
  }
}
