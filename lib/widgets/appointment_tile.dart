import 'package:flutter/material.dart';

import '../models/models.dart';
import '../screens/appointment_detail_screen.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import 'glass.dart';

class AppointmentTile extends StatelessWidget {
  final Booking booking;
  const AppointmentTile({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final start = b.slot.start;
    final cancelled = b.status == BookingStatus.cancelled;
    final done = b.status == BookingStatus.completed || (!cancelled && b.slot.end.isBefore(DateTime.now()));
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AppointmentDetailScreen(booking: b))),
      child: Row(children: [
        Container(
          width: 56,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: cancelled || done ? (dark ? const Color(0xAA202A42) : const Color(0xFFEDEFF4)) : AppColors.primarySoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: [
            Text(weekdayShort(start).toUpperCase(), style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: cancelled || done ? (dark ? AppColors.darkMuted : AppColors.muted) : AppColors.primary)),
            Text(toBeirut(start).day.toString().padLeft(2, '0'), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, height: 1.1, color: cancelled || done ? (dark ? Colors.white : AppColors.ink2) : AppColors.primary)),
          ]),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              '${b.type == BookingType.advising ? 'Advising' : (b.professor.courses.isEmpty ? 'Office hours' : '${b.professor.courses.first} · Office hours')} · ${fmtTime(start)}',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: dark ? Colors.white : AppColors.ink),
            ),
            const SizedBox(height: 3),
            Text('${b.professor.name} · ${b.professor.office}', style: TextStyle(fontSize: 12.5, color: dark ? AppColors.darkMuted : AppColors.muted)),
            if (cancelled || done) ...[
              const SizedBox(height: 6),
              StatusTag(cancelled ? 'Cancelled' : 'Completed', kind: cancelled ? TagKind.bad : TagKind.neutral, icon: cancelled ? Icons.close_rounded : Icons.check_rounded),
            ],
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: dark ? AppColors.darkMuted : AppColors.muted),
      ]),
    );
  }
}
