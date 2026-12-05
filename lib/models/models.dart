import 'package:flutter/material.dart';

import '../utils/format.dart';

/// The two booking types students choose from first (FR-02).
enum BookingType { advising, officeHours }

extension BookingTypeLabel on BookingType {
  String get label => this == BookingType.advising ? 'Academic Advising' : 'Course Office Hours';
}

/// A problem category the student picks (FR-03).
class Topic {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final BookingType type;
  final List<String> keywords;

  const Topic({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.type,
    this.keywords = const [],
  });

  bool get isOther => id.endsWith('other');
}

class Professor {
  final String id;
  final String name;
  final String initials;
  final String title;
  final String office;
  final Color color;
  final bool isAdvisor;

  /// Course codes this professor teaches, e.g. ["GIN528"].
  final List<String> courses;
  final int sessionMinutes;

  const Professor({
    required this.id,
    required this.name,
    required this.initials,
    required this.title,
    required this.office,
    required this.color,
    this.isAdvisor = false,
    this.courses = const [],
    this.sessionMinutes = 20,
  });

  /// "Dr. Joseph Zalaket" -> "Dr. Zalaket", "Dr. Diala Abi Haidar" -> "Dr. Abi Haidar".
  String get shortName {
    final p = name.split(' ');
    if (p.length < 3 || !p.first.endsWith('.')) return name;
    const particles = ['Abi', 'Abou', 'Abu', 'El', 'Al', 'Bou'];
    final last = p.length >= 4 && particles.contains(p[p.length - 2]) ? '${p[p.length - 2]} ${p.last}' : p.last;
    return '${p.first} $last';
  }
}

/// One bookable time block published by a professor.
class Slot {
  final String id;
  final String professorId;
  final DateTime start;
  final int minutes;

  /// null = free, otherwise the id of the student who holds it.
  String? bookedBy;

  Slot({required this.id, required this.professorId, required this.start, required this.minutes, this.bookedBy});

  DateTime get end => start.add(Duration(minutes: minutes));
  bool get isFree => bookedBy == null;
}

enum BookingStatus { upcoming, completed, cancelled }

class Booking {
  final String id;
  final String studentId;
  final String studentName;
  Slot slot;
  final Professor professor;
  final Topic topic;
  final BookingType type;
  final String note;

  /// File name of the photo, shown in lists.
  final String? attachment;

  /// The photo itself: a small JPEG as base64 text (FR-06), or null.
  final String? photo;
  BookingStatus status;
  String? attendance;
  bool reminders;

  Booking({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.slot,
    required this.professor,
    required this.topic,
    required this.type,
    this.note = '',
    this.attachment,
    this.photo,
    this.status = BookingStatus.upcoming,
    this.attendance,
    this.reminders = true,
  });
}

/// A class in the student's weekly timetable, used for the
/// "reasonableness check" (schedule clash warning).
class ClassSession {
  final String course;
  final int weekday; // DateTime.monday ... DateTime.sunday
  final int startMinute; // minutes from midnight
  final int endMinute;

  const ClassSession(this.course, this.weekday, this.startMinute, this.endMinute);

  bool overlaps(DateTime startTime, DateTime endTime) {
    // timetable times are university (Beirut) times
    final start = toBeirut(startTime), end = toBeirut(endTime);
    if (start.weekday != weekday) return false;
    final s = start.hour * 60 + start.minute;
    final e = end.hour * 60 + end.minute;
    return s < endMinute && e > startMinute;
  }

  String get timeLabel {
    String f(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
    return '${f(startMinute)}–${f(endMinute)}';
  }
}

class Student {
  final String id;
  final String name;
  final String email;
  final String advisorId;
  final List<String> courses;
  final List<ClassSession> timetable;

  /// Major id (see data/catalog.dart) and year of study, chosen by the student.
  /// An empty major means the profile is not set up yet.
  final String major;
  final int year;

  /// Chosen section of each course: course code -> section index.
  final Map<String, int> sections;

  const Student({
    required this.id,
    required this.name,
    required this.email,
    required this.advisorId,
    required this.courses,
    required this.timetable,
    this.major = '',
    this.year = 0,
    this.sections = const {},
  });

  bool get isSetUp => major.isNotEmpty && advisorId.isNotEmpty;

  Student copyWith({
    String? advisorId,
    List<String>? courses,
    List<ClassSession>? timetable,
    String? major,
    int? year,
    Map<String, int>? sections,
  }) =>
      Student(
        id: id,
        name: name,
        email: email,
        advisorId: advisorId ?? this.advisorId,
        courses: courses ?? this.courses,
        timetable: timetable ?? this.timetable,
        major: major ?? this.major,
        year: year ?? this.year,
        sections: sections ?? this.sections,
      );

  String get firstName => name.split(' ').first;
  String get initials => name.split(' ').map((p) => p[0]).take(2).join();
}

/// pending -> the professor has not answered yet
/// accepted -> the professor proposed a time (a booking was created)
/// replied -> the professor answered with a note only
/// declined -> the professor declined the request (FR-15)
enum EmergencyStatus { pending, accepted, replied, declined }

class EmergencyRequest {
  final String id;
  final String studentId;
  final String studentName;
  final Professor professor;
  final String reason;
  final DateTime sentAt;
  EmergencyStatus status;
  String? reply;
  Slot? proposedSlot;

  EmergencyRequest({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.professor,
    required this.reason,
    required this.sentAt,
    this.status = EmergencyStatus.pending,
  });
}

enum Role { student, professor }

/// Who signed in: a student or a professor (same app, two interfaces).
class Account {
  final Role role;
  final String email;
  final Student? student;
  final Professor? professor;
  const Account.student(Student s, this.email)
      : role = Role.student,
        student = s,
        professor = null;
  const Account.professor(Professor p, this.email)
      : role = Role.professor,
        professor = p,
        student = null;
}

/// An in-app alert. [kind] is one of: ok, warn, bolt, mail, info.
/// (Stored as text so it can live in the database.)
class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  final String kind;
  bool read;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.kind,
    this.read = false,
  });

  IconData get icon => switch (kind) {
        'ok' => Icons.check_circle_outline_rounded,
        'warn' => Icons.warning_amber_rounded,
        'bolt' => Icons.bolt_rounded,
        'mail' => Icons.mail_outline_rounded,
        _ => Icons.event_available_rounded,
      };

  Color get color => switch (kind) {
        'ok' => const Color(0xFF0B8A67),
        'warn' || 'bolt' => const Color(0xFFB36B0C),
        _ => const Color(0xFF2446C7),
      };
}

/// Availability of a professor over the next 14 days (FR-09).
enum ProfessorAvailability { available, fullyBooked, noHours }

/// Thrown when another student saved the same slot first (FR-07).
class SlotTakenException implements Exception {
  final List<Slot> alternatives;
  SlotTakenException(this.alternatives);
}

/// Thrown when a booking rule is broken (FR-08, FR-11, FR-17).
class BookingRuleException implements Exception {
  final String message;
  BookingRuleException(this.message);
  @override
  String toString() => message;
}
