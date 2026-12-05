import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import '../shell_screen.dart';
import 'prof_booking_detail.dart';
import '../features/study_hub.dart';

/// Professor home: who is coming, when, and why (FR-14).
class ProfScheduleTab extends StatelessWidget {
  const ProfScheduleTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final prof = state.professor!;
    final now = state.clock();
    final upcoming = state.profUpcoming;
    final today = upcoming.where((b) => sameDay(b.slot.start, now)).length;
    final week = upcoming.where((b) => b.slot.start.isBefore(addDays(now, 7))).length;
    final pending = state.pendingRequests;
    final dark = Theme.of(context).brightness == Brightness.dark;

    // Group the next 14 days of meetings by day.
    final days = <DateTime, List<Booking>>{};
    for (final b in upcoming) {
      final d = dateOnly(b.slot.start);
      if (d.isBefore(addDays(now, AppState.windowDays))) {
        days.putIfAbsent(d, () => []).add(b);
      }
    }

    Widget stat(String value, String label, IconData icon, {VoidCallback? onTap, bool highlight = false}) => Expanded(
          child: GlassCard(
            onTap: onTap,
            padding: const EdgeInsets.all(14),
            tint: highlight ? const Color(0xF2FFF5E6) : null,
            borderColor: highlight ? AppColors.warnBorder : null,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, size: 20, color: highlight ? AppColors.warn : AppColors.primary),
              const SizedBox(height: 10),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, letterSpacing: -0.5)),
              Text(label, style: AppText.small),
            ]),
          ),
        );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20 + tabLeftPadding(context), 12, 20, tabBottomPadding(context)),
        children: [
          Text(fmtLongDate(now), style: const TextStyle(fontSize: 13.5)),
          const SizedBox(height: 2),
          Text('Hi, ${prof.shortName}', style: AppText.title.copyWith(fontSize: 26)),
          const SizedBox(height: 4),
          Text(
              '${prof.isAdvisor ? 'Academic advisor · ' : ''}${prof.courses.join(', ')} · ${prof.office}',
              style: AppText.small),
          const SizedBox(height: 18),
          if (pending > 0) ...[
            InfoBanner(
              kind: BannerKind.warn,
              title: '$pending emergency request${pending == 1 ? '' : 's'} waiting.',
              message: 'Propose a time or reply with a note.',
              trailing: TextButton(
                onPressed: () => state.setTab(2),
                style: TextButton.styleFrom(
                    foregroundColor: AppColors.warnText, minimumSize: const Size(48, 40), padding: EdgeInsets.zero),
                child: const Text('Answer', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Row(children: [
            stat('$today', 'Today', Icons.today_outlined),
            const SizedBox(width: 10),
            stat('$week', 'Next 7 days', Icons.date_range_outlined),
            const SizedBox(width: 10),
            stat('$pending', 'Requests', Icons.bolt_rounded, highlight: pending > 0, onTap: () => state.setTab(2)),
          ]),
          const SizedBox(height: 16),
          Wrap(spacing: 12, children: [OutlinedButton.icon(onPressed: () => openFeature(context, const TimetableScreen()), icon: const Icon(Icons.calendar_view_week), label: const Text('Weekly calendar')), OutlinedButton.icon(onPressed: () => openFeature(context, const AnalyticsScreen()), icon: const Icon(Icons.insights), label: const Text('Analytics'))]),
          const SizedBox(height: 22),
          if (days.isEmpty)
            const InfoBanner(
                kind: BannerKind.info,
                message: 'No meetings booked in the next 14 days. Students see your free office hours in the app.')
          else
            for (final entry in days.entries) ...[
              SectionLabel(sameDay(entry.key, now)
                  ? 'Today · ${fmtDay(entry.key)}'
                  : sameDay(entry.key, addDays(now, 1))
                      ? 'Tomorrow · ${fmtDay(entry.key)}'
                      : fmtDay(entry.key)),
              ...entry.value.map((b) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ProfMeetingCard(booking: b),
                  )),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}

/// One meeting in the professor's schedule.
class ProfMeetingCard extends StatelessWidget {
  final Booking booking;
  const ProfMeetingCard({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final initials = b.studentName.split(' ').map((p) => p[0]).take(2).join();
    return GlassCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => ProfBookingDetailScreen(booking: b))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 58,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(13)),
          child: Column(children: [
            Text(fmtTime(b.slot.start),
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            Text('${b.slot.minutes} min', style: const TextStyle(fontSize: 11)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Avatar(initials: initials, color: const Color(0xFF8A93A8), size: 24),
              const SizedBox(width: 8),
              Expanded(child: Text(b.studentName, style: AppText.bodyStrong.copyWith(fontSize: 14.5))),
              if (b.attachment != null) const Icon(Icons.image_outlined, size: 17, color: AppColors.muted),
            ]),
            const SizedBox(height: 6),
            Row(children: [
              Icon(b.topic.icon, size: 15, color: AppColors.ink2),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                    '${b.topic.title} · ${b.type == BookingType.advising ? 'Advising' : 'Office hours'}',
                    style: const TextStyle(fontSize: 13)),
              ),
            ]),
            if (b.note.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('"${b.note}"',
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.small.copyWith(fontStyle: FontStyle.italic)),
            ],
          ]),
        ),
      ]),
    );
  }
}
