import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'professor/professor_shell.dart';
import 'features/course_history.dart';
import 'features/admin_screen.dart';

/// The first screen after sign-in: professor interface, profile setup
/// (new students), or the student home.
Widget homeFor(AppState state) {
  return AdminGate(fallback: state.isProfessor ? const ProfessorShell() : const CourseHistoryGate());
}
