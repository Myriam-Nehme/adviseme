import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import '../../widgets/photo_view.dart';
import '../features/appointment_tools.dart';

/// Professor's view of one meeting: the student, the topic, their note
/// and photo, so the professor can prepare (FR-14).
class ProfBookingDetailScreen extends StatelessWidget {
  final Booking booking;
  const ProfBookingDetailScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final b = booking;
    final initials = b.studentName.split(' ').map((p) => p[0]).take(2).join();


    Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(children: [
            Icon(icon, size: 20, color: AppColors.muted),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(value,
                  textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ),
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
                const Expanded(child: Text('Meeting', textAlign: TextAlign.center, style: AppText.h2)),
                const SizedBox(width: 48),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 14, 20, 24), children: [
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Avatar(initials: initials, color: const Color(0xFFD9546A), size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(b.studentName, style: AppText.bodyStrong.copyWith(fontSize: 16.5)),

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
                const SizedBox(height: 18),
                ProfessorMeetingTools(booking:b),
                const SizedBox(height:18),
                const SectionLabel("Student's note"),
                GlassCard(
                  child: b.note.isEmpty
                      ? const Text('No note was added.', style: AppText.small)
                      : Text(b.note, style: AppText.body),
                ),
                if (b.attachment != null) ...[
                  const SizedBox(height: 18),
                  const SectionLabel('Attachment'),
                  GlassCard(
                    child: b.photo != null
                        ? PhotoView(b.photo!, height: 220)
                        : Row(children: [
                            const IconBox(Icons.image_outlined, size: 38),
                            const SizedBox(width: 12),
                            Expanded(child: Text(b.attachment!, style: const TextStyle(fontWeight: FontWeight.w600))),
                          ]),
                  ),
                ],
                const SizedBox(height: 18),
                InfoBanner(
                  kind: BannerKind.info,
                  message: state.clock().isBefore(b.slot.start.subtract(AppState.cancelCutoff))
                      ? 'The student can still cancel until ${fmtDayTime(b.slot.start.subtract(AppState.cancelCutoff))}. You will see it here.'
                      : 'Cancellation is closed: this meeting is confirmed.',
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
