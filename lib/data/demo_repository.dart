import 'package:flutter/material.dart';

import '../models/models.dart';
import 'booking_repository.dart';

/// In-memory backend with realistic demo data.
///
/// Dates are generated relative to "today" so the demo always has
/// upcoming slots. Both demo accounts use the password 123456:
///   student:   lea.saleh@net.usek.edu.lb
///   professor: doctor@net.usek.edu.lb  (signs in as Dr. Joseph Zalaket)
class DemoRepository implements BookingRepository {
  static const demoPassword = '123456';
  static const universityDomain = 'net.usek.edu.lb';
  static const doctorEmail = 'doctor@net.usek.edu.lb';
  static const doctorProfessorId = 'joseph';

  /// When true, the first booking with Dr. Zalaket is "stolen" by another
  /// student a moment before it is saved, so the conflict flow can be demoed.
  bool simulateConflict = true;
  bool _conflictShown = false;

  final Duration latency;
  final DateTime Function() clock;

  DemoRepository({this.latency = const Duration(milliseconds: 700), DateTime Function()? clock})
      : clock = clock ?? DateTime.now {
    _seed();
  }

  @override
  Stream<void> get changes => const Stream<void>.empty();

  @override
  Future<void> signOut() async {}

  @override
  Future<Account?> restoreSession() async => null; // demo: always start at sign-in

  Student? _profile; // the demo student's edited profile

  @override
  Future<Student> saveProfile(Student s) async {
    await _wait();
    _profile = s;
    return s;
  }

  @override
  Future<void> resetPassword(String email) async {} // demo data: nothing to reset

  /// Topic lists, shared with the Firebase backend.
  static List<Topic> topicsOf(BookingType type) => type == BookingType.advising ? _advisingTopics : _officeTopics;

  // ---------------------------------------------------------------- data

  @override
  final List<Professor> professors = const [
    Professor(
      id: 'charbel',
      name: 'Dr. Charbel Fares',
      initials: 'CF',
      title: 'Faculty of Engineering',
      office: 'Room B-204',
      color: Color(0xFFE2557A),
      courses: ['GIN528', 'GIN450'],
    ),
    Professor(
      id: 'hayssam',
      name: 'Dr. Hayssam Serhan',
      initials: 'HS',
      title: 'Faculty of Engineering',
      office: 'Office C-010',
      color: Color(0xFF2A9D8F),
      courses: ['GEL521'],
    ),
    Professor(
      id: 'joseph',
      name: 'Dr. Joseph Zalaket',
      initials: 'JZ',
      title: 'Academic advisor · Faculty of Engineering',
      office: 'Office B-215',
      color: Color(0xFF3B5BDB),
      isAdvisor: true,
      courses: ['GIN400'],
    ),
    Professor(
      id: 'rawad',
      name: 'Mr. Rawad Jaafoury',
      initials: 'RJ',
      title: 'Faculty of Engineering',
      office: 'Office C-118',
      color: Color(0xFF5B5BD6),
      courses: ['GIN371'],
    ),
    // Computer Engineering instructors this semester (offices not known yet)
    Professor(
      id: 'pascal',
      name: 'Ing. Pascal Damien',
      initials: 'PD',
      title: 'Faculty of Engineering',
      office: 'Office TBA',
      color: Color(0xFF7C3AED),
      courses: ['GIN221'],
    ),
    Professor(
      id: 'jennifer',
      name: 'Dr. Jennifer Rizkallah',
      initials: 'JR',
      title: 'Faculty of Engineering',
      office: 'Office TBA',
      color: Color(0xFFDB2777),
      courses: ['GIN221'],
    ),
    Professor(
      id: 'ziad',
      name: 'Ziad Eid',
      initials: 'ZE',
      title: 'Faculty of Engineering',
      office: 'Office TBA',
      color: Color(0xFF0F766E),
      courses: ['GIN221'],
    ),
    Professor(
      id: 'diala',
      name: 'Dr. Diala Abi Haidar',
      initials: 'DA',
      title: 'Faculty of Engineering',
      office: 'Office TBA',
      color: Color(0xFFB45309),
      courses: ['GIN231', 'GIN311', 'GIN300'],
    ),
    Professor(
      id: 'bruno',
      name: 'Mr. Bruno Farjallah',
      initials: 'BF',
      title: 'Faculty of Engineering',
      office: 'Office TBA',
      color: Color(0xFF4D7C0F),
      courses: ['GIN401'],
    ),
    Professor(
      id: 'saad',
      name: 'Dr. Elie Saad',
      initials: 'ES',
      title: 'Faculty of Engineering',
      office: 'Office C-221',
      color: Color(0xFF0E7490),
      courses: ['GIN456'],
    ),
  ];

  static const _advisingTopics = [
    Topic(
        id: 'adv-hold',
        title: 'Registration hold',
        subtitle: 'Lift a hold before the deadline',
        icon: Icons.block_rounded,
        type: BookingType.advising,
        keywords: ['registration', 'hold', 'blocked', 'financial']),
    Topic(
        id: 'adv-plan',
        title: 'Course registration plan',
        subtitle: "Plan next semester's courses",
        icon: Icons.format_list_bulleted_rounded,
        type: BookingType.advising,
        keywords: ['registration', 'courses', 'plan', 'schedule', 'selection']),
    Topic(
        id: 'adv-major',
        title: 'Major change',
        subtitle: 'Switch or add a major or minor',
        icon: Icons.swap_horiz_rounded,
        type: BookingType.advising,
        keywords: ['major', 'minor', 'change', 'transfer']),
    Topic(
        id: 'adv-audit',
        title: 'Graduation audit',
        subtitle: 'Check remaining credits',
        icon: Icons.school_outlined,
        type: BookingType.advising,
        keywords: ['graduation', 'audit', 'credits', 'degree']),
    Topic(
        id: 'adv-withdraw',
        title: 'Withdrawal',
        subtitle: 'Drop a course or withdraw',
        icon: Icons.logout_rounded,
        type: BookingType.advising,
        keywords: ['withdrawal', 'withdraw', 'drop']),
    Topic(
        id: 'adv-other',
        title: 'Other',
        subtitle: 'Describe it in your note',
        icon: Icons.edit_outlined,
        type: BookingType.advising,
        keywords: ['other']),
  ];

  static const _officeTopics = [
    Topic(
        id: 'oh-content',
        title: 'Course content',
        subtitle: 'A concept from the lectures',
        icon: Icons.menu_book_rounded,
        type: BookingType.officeHours,
        keywords: ['content', 'lecture', 'concept', 'chapter']),
    Topic(
        id: 'oh-assignment',
        title: 'Assignment help',
        subtitle: 'Questions about homework or labs',
        icon: Icons.assignment_outlined,
        type: BookingType.officeHours,
        keywords: ['assignment', 'homework', 'lab', 'exercise']),
    Topic(
        id: 'oh-exam',
        title: 'Exam review',
        subtitle: 'Go over an exam or prepare',
        icon: Icons.fact_check_outlined,
        type: BookingType.officeHours,
        keywords: ['exam', 'midterm', 'final', 'quiz', 'review']),
    Topic(
        id: 'oh-grade',
        title: 'Grade question',
        subtitle: 'Discuss a grade',
        icon: Icons.grade_outlined,
        type: BookingType.officeHours,
        keywords: ['grade', 'mark', 'score']),
    Topic(
        id: 'oh-project',
        title: 'Project feedback',
        subtitle: 'Get feedback on your project',
        icon: Icons.lightbulb_outline_rounded,
        type: BookingType.officeHours,
        keywords: ['project', 'feedback', 'prototype']),
    Topic(
        id: 'oh-other',
        title: 'Other',
        subtitle: 'Describe it in your note',
        icon: Icons.edit_outlined,
        type: BookingType.officeHours,
        keywords: ['other']),
  ];

  static const student = Student(
    id: 'lea',
    name: 'Lea Saleh',
    email: 'lea.saleh@net.usek.edu.lb',
    advisorId: 'joseph',
    major: 'computer-engineering',
    year: 3,
    courses: ['GEL521', 'GIN400', 'GIN401', 'GIN450', 'GIN456', 'GIN528'],
    timetable: [
      ClassSession('GIN528', DateTime.tuesday, 9 * 60 + 30, 10 * 60 + 45),
      ClassSession('GIN528', DateTime.thursday, 9 * 60 + 30, 10 * 60 + 45),
      ClassSession('GIN401', DateTime.monday, 11 * 60, 12 * 60 + 15),
      ClassSession('GIN401', DateTime.wednesday, 11 * 60, 12 * 60 + 15),
      ClassSession('GIN456', DateTime.friday, 8 * 60, 9 * 60 + 15),
    ],
  );

  final Map<String, List<Slot>> _slots = {};
  final List<Booking> _bookings = [];
  final List<EmergencyRequest> _emergencies = [];
  int _ids = 0;

  /// Weekly office hours: professorId -> weekday -> list of [startMinute, endMinute].
  /// Editable by professors (FR-13).
  final Map<String, Map<int, List<List<int>>>> _weeklyHours = {
    'joseph': {
      DateTime.tuesday: [
        [600, 720],
        [840, 900]
      ],
      DateTime.wednesday: [
        [600, 720]
      ],
      DateTime.thursday: [
        [600, 720]
      ],
    },
    'charbel': {
      DateTime.monday: [
        [690, 750]
      ],
      DateTime.thursday: [
        [690, 750]
      ],
    },
    'hayssam': {
      DateTime.tuesday: [
        [780, 840]
      ],
      DateTime.friday: [
        [780, 840]
      ],
    },
    'rawad': {
      DateTime.tuesday: [
        [900, 960]
      ],
      DateTime.thursday: [
        [900, 960]
      ],
    },
    // 'saad' has not posted office hours yet (FR-09 "no hours" case).
  };

  /// Other (fictional) students, so the professor's schedule looks real.
  static const _otherStudents = [
    ['stu-1', 'Karim Nassar'],
    ['stu-2', 'Maya Haddad'],
    ['stu-3', 'Rami Khoury'],
    ['stu-4', 'Nour Abi Saab'],
    ['stu-5', 'Jad Fakhoury'],
    ['stu-6', 'Sara Daher'],
  ];
  static const _demoNotes = [
    'I paid my fees last week but the hold is still there.',
    'Not sure which electives to take next semester.',
    '',
    'Question about the last lab.',
    '',
    'Can we review my midterm together?',
  ];

  static const _horizonDays = 28;

  List<Slot> _generate(String professorId, DateTime from, DateTime until) {
    final p = professorById(professorId);
    final hours = _weeklyHours[professorId] ?? const {};
    final list = <Slot>[];
    // Step by calendar day (not 24 h) so daylight-saving changes don't shift slots.
    for (var day = DateTime(from.year, from.month, from.day);
        day.isBefore(until);
        day = DateTime(day.year, day.month, day.day + 1)) {
      for (final window in hours[day.weekday] ?? const <List<int>>[]) {
        for (var m = window[0]; m + p.sessionMinutes <= window[1]; m += p.sessionMinutes) {
          final start = DateTime(day.year, day.month, day.day, 0, m);
          list.add(Slot(
              id: '${p.id}-${start.millisecondsSinceEpoch}', professorId: p.id, start: start, minutes: p.sessionMinutes));
        }
      }
    }
    return list;
  }

  Booking _addBooking(Slot slot, String studentId, String studentName, Topic topic, BookingType type,
      {String note = '', String? attachment, String? photo, BookingStatus status = BookingStatus.upcoming}) {
    slot.bookedBy = studentId;
    final b = Booking(
      id: 'b${_ids++}',
      studentId: studentId,
      studentName: studentName,
      slot: slot,
      professor: professorById(slot.professorId),
      topic: topic,
      type: type,
      note: note,
      attachment: attachment,
      photo: photo,
      status: status,
    );
    _bookings.add(b);
    return b;
  }

  /// Books [slot] for a fictional student (used by the seed and the conflict demo).
  void _bookForOther(Slot slot, int n) {
    final who = _otherStudents[n % _otherStudents.length];
    final p = professorById(slot.professorId);
    final type = p.isAdvisor ? BookingType.advising : BookingType.officeHours;
    final topics = topicsFor(type);
    _addBooking(slot, who[0], who[1], topics[n % (topics.length - 1)], type, note: _demoNotes[n % _demoNotes.length]);
  }

  void _seed() {
    final now = clock();
    final today = DateTime(now.year, now.month, now.day);
    for (final p in professors) {
      _slots[p.id] = _generate(p.id, today, today.add(const Duration(days: _horizonDays)));
    }

    // Some of Dr. Zalaket's slots are already taken by other students.
    var i = 0;
    var n = 0;
    for (final s in _slots['joseph']!) {
      if (i % 3 == 2) _bookForOther(s, n++);
      i++;
    }
    // Dr. Serhan is fully booked for the next 14 days (FR-09 "fully booked" case).
    for (final s in _slots['hayssam']!) {
      if (s.start.isBefore(today.add(const Duration(days: 15)))) _bookForOther(s, n++);
    }

    // Lea already has one upcoming and one past GIN528 office-hours meeting with Dr. Fares.
    final fares = professorById('charbel');
    final faresSlots = _slots['charbel']!.where((s) => s.start.isAfter(now)).toList();
    if (faresSlots.isNotEmpty) {
      _addBooking(faresSlots.first, student.id, student.name, _officeTopics[1], BookingType.officeHours,
          note: 'Question about the Lab 3 navigation exercise.');
    }
    final pastStart = today.subtract(const Duration(days: 9)).add(const Duration(hours: 11, minutes: 30));
    _bookings.add(Booking(
      id: 'b${_ids++}',
      studentId: student.id,
      studentName: student.name,
      slot: Slot(id: 'past-1', professorId: 'charbel', start: pastStart, minutes: 20, bookedBy: student.id),
      professor: fares,
      topic: _officeTopics[1],
      type: BookingType.officeHours,
      status: BookingStatus.completed,
    ));

    // An emergency request waiting for Dr. Zalaket (doctor account demo).
    _emergencies.add(EmergencyRequest(
      id: 'e${_ids++}',
      studentId: 'stu-3',
      studentName: 'Rami Khoury',
      professor: professorById('joseph'),
      reason: 'My registration hold is blocking me and registration closes in 2 days. Could we meet before then?',
      sentAt: now.subtract(const Duration(hours: 2)),
    ));
  }

  Future<void> _wait() => Future<void>.delayed(latency);

  // ---------------------------------------------------------- interface

  @override
  Future<Account> signIn(String email, String password) async {
    await _wait();
    final e = email.toLowerCase().trim();
    if (!e.endsWith('@$universityDomain')) {
      throw BookingRuleException('Only university accounts can sign in.');
    }
    if (password != demoPassword) throw BookingRuleException('Incorrect password.');
    if (e == student.email) return Account.student(_profile ?? student, e);
    if (e == doctorEmail) return Account.professor(professorById(doctorProfessorId), e);
    throw BookingRuleException('Incorrect password.');
  }

  @override
  Professor professorById(String id) => professors.firstWhere((p) => p.id == id);

  @override
  List<Topic> topicsFor(BookingType type) => type == BookingType.advising ? _advisingTopics : _officeTopics;

  @override
  List<Slot> slotsFor(String professorId) {
    final now = clock();
    return (_slots[professorId] ?? const <Slot>[]).where((s) => s.start.isAfter(now)).toList()
      ..sort((a, b) => a.start.compareTo(b.start));
  }

  @override
  Future<Booking> book({
    required Student student,
    required Slot slot,
    required Topic topic,
    required BookingType type,
    String note = '',
    String? attachment,
    String? photo,
  }) async {
    await _wait();
    // FR-08: re-check on the "server".
    if (!slot.start.isAfter(clock())) {
      throw BookingRuleException('This time has already passed. Please choose another slot.');
    }
    // Demo of the race condition: another student saves first.
    if (simulateConflict && !_conflictShown && slot.professorId == 'joseph' && slot.isFree) {
      _conflictShown = true;
      _bookForOther(slot, 0);
    }
    if (!slot.isFree) {
      final alternatives = slotsFor(slot.professorId).where((s) => s.isFree).take(3).toList();
      throw SlotTakenException(alternatives);
    }
    return _addBooking(slot, student.id, student.name, topic, type, note: note, attachment: attachment, photo: photo);
  }

  @override
  Future<void> reschedule(Booking booking, Slot next) async {
    if (booking.status != BookingStatus.upcoming || !booking.slot.start.isAfter(clock().add(const Duration(hours: 2))) || !next.start.isAfter(clock()) || next.professorId != booking.professor.id || !next.isFree) {
      throw BookingRuleException('This appointment or new time is no longer eligible.');
    }
    booking.slot.bookedBy = null;
    next.bookedBy = booking.studentId;
    booking.slot = next;
  }

  @override
  Future<void> cancel(Booking booking) async {
    await Future<void>.delayed(latency ~/ 2);
    booking.status = BookingStatus.cancelled;
    booking.slot.bookedBy = null; // slot becomes available again (FR-11)
  }

  @override
  Future<void> discard(Booking booking) async {
    booking.slot.bookedBy = null;
    _bookings.remove(booking);
  }

  @override
  Future<void> restore(Booking booking) async {
    if (!booking.slot.isFree && booking.slot.bookedBy != booking.studentId) {
      throw BookingRuleException('Sorry, someone else booked this slot in the meantime.');
    }
    booking.slot.bookedBy = booking.studentId;
    booking.status = BookingStatus.upcoming;
    if (!_bookings.contains(booking)) _bookings.add(booking);
  }

  @override
  List<Booking> bookingsOf(String studentId) => _bookings.where((b) => b.studentId == studentId).toList();

  @override
  List<Booking> bookingsForProfessor(String professorId) =>
      _bookings.where((b) => b.professor.id == professorId).toList();

  // ------------------------------------------------------- availability

  @override
  Map<int, List<List<int>>> weeklyHours(String professorId) {
    final h = _weeklyHours[professorId] ?? const {};
    return {for (final e in h.entries) e.key: [for (final w in e.value) List<int>.from(w)]};
  }

  @override
  Future<void> setWeeklyHours(String professorId, Map<int, List<List<int>>> hours) async {
    await Future<void>.delayed(latency ~/ 2);
    _weeklyHours[professorId] = {
      for (final e in hours.entries)
        if (e.value.isNotEmpty) e.key: [for (final w in e.value) List<int>.from(w)]
    };
    // Keep every booked slot; replace the free future slots with the new hours.
    final now = clock();
    final today = DateTime(now.year, now.month, now.day);
    final old = _slots[professorId] ?? <Slot>[];
    final kept = old.where((s) => !s.isFree || !s.start.isAfter(now)).toList();
    final fresh = _generate(professorId, today, today.add(const Duration(days: _horizonDays)))
        .where((s) => s.start.isAfter(now) && !kept.any((k) => k.start == s.start))
        .toList();
    _slots[professorId] = [...kept, ...fresh]..sort((a, b) => a.start.compareTo(b.start));
  }

  // ---------------------------------------------------------- emergency

  @override
  Future<EmergencyRequest> sendEmergency({
    required Student student,
    required Professor professor,
    required String reason,
  }) async {
    await _wait();
    if (emergencyRequestsOf(student.id).isNotEmpty) {
      throw BookingRuleException('You have already used your emergency request this semester.');
    }
    final r = EmergencyRequest(
      id: 'e${_ids++}',
      studentId: student.id,
      studentName: student.name,
      professor: professor,
      reason: reason,
      sentAt: clock(),
    );
    _emergencies.add(r);
    return r;
  }

  @override
  List<EmergencyRequest> emergencyRequestsOf(String studentId) =>
      _emergencies.where((r) => r.studentId == studentId).toList();

  @override
  List<EmergencyRequest> emergencyRequestsFor(String professorId) =>
      _emergencies.where((r) => r.professor.id == professorId).toList()..sort((a, b) => b.sentAt.compareTo(a.sentAt));

  @override
  Future<void> respondToEmergency(EmergencyRequest request,
      {Slot? slot, required String message, bool decline = false}) async {
    await _wait();
    if (request.status != EmergencyStatus.pending) {
      throw BookingRuleException('This request has already been answered.');
    }
    if (slot != null) {
      if (!slot.isFree) throw BookingRuleException('That time was just taken. Please pick another one.');
      final p = request.professor;
      final type = p.isAdvisor ? BookingType.advising : BookingType.officeHours;
      final topic = topicsFor(type).last; // "Other" - the reason is kept as the note
      _addBooking(slot, request.studentId, request.studentName, topic, type, note: 'Emergency: ${request.reason}');
      request.proposedSlot = slot;
      request.status = EmergencyStatus.accepted;
    } else {
      request.status = decline ? EmergencyStatus.declined : EmergencyStatus.replied;
    }
    request.reply = message;
  }

  @override
  Future<void> setReminders(Booking booking, bool on) async {
    booking.reminders = on;
  }

  // ------------------------------------------------------------- alerts

  final Map<String, List<AppNotification>> _inbox = {};

  @override
  List<AppNotification> notificationsFor(String userId) => _inbox.putIfAbsent(userId, () => []);

  @override
  Future<String> addNotification(String userId,
      {required String title, required String body, required String kind}) async {
    final n = AppNotification(id: 'n${_ids++}', title: title, body: body, time: clock(), kind: kind);
    _inbox.putIfAbsent(userId, () => []).insert(0, n);
    return n.id;
  }

  @override
  Future<void> deleteNotification(String userId, String notificationId) async {
    _inbox[userId]?.removeWhere((n) => n.id == notificationId);
  }

  @override
  Future<void> markNotificationsRead(String userId) async {
    for (final n in notificationsFor(userId)) {
      n.read = true;
    }
  }
}
