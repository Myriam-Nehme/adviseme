import 'package:flutter/material.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../utils/format.dart';
import 'glass.dart';

/// "Next free · Tue 10:00" / "Fully booked" / "No hours posted".
/// Status is written in words with an icon - never colour alone.
class ProfessorStatusTag extends StatelessWidget {
  final Professor professor;
  const ProfessorStatusTag({super.key, required this.professor});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    switch (state.availability(professor.id)) {
      case ProfessorAvailability.available:
        final s = state.nextFreeSlot(professor.id)!;
        return StatusTag('Next free · ${weekdayShort(s.start)} ${fmtTime(s.start)}', kind: TagKind.ok);
      case ProfessorAvailability.fullyBooked:
        return const StatusTag('Fully booked', kind: TagKind.bad);
      case ProfessorAvailability.noHours:
        return const StatusTag('No hours posted', kind: TagKind.neutral, icon: Icons.event_busy_outlined);
    }
  }
}
