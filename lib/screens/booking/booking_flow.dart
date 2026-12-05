import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import 'advisor_screen.dart';
import 'time_screen.dart';
import 'topic_screen.dart';
import 'unavailable_screen.dart';

/// Starts the booking journey at the right step depending on what is
/// already known (e.g. quick rebook skips the topic and professor steps).
void startBooking(BuildContext context, {required BookingType type, Topic? topic, Professor? professor}) {
  final draft = BookingDraft(type: type, topic: topic, professor: professor);
  final Widget first;
  if (topic == null) {
    first = TopicScreen(draft: draft);
  } else if (professor == null) {
    first = AdvisorScreen(draft: draft);
  } else {
    first = screenForProfessor(context, draft);
  }
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => first));
}

/// After a professor is chosen: the time picker, or the "never a dead end"
/// screen when they are fully booked / have no hours (FR-09).
Widget screenForProfessor(BuildContext context, BookingDraft draft) {
  final state = AppScope.read(context);
  final availability = state.availability(draft.professor!.id);
  if (availability == ProfessorAvailability.available) return TimeScreen(draft: draft);
  return UnavailableScreen(draft: draft);
}

String appBarTitleFor(BookingDraft d) => d.type.label;
