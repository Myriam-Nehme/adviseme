import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/booking_repository.dart';
import '../data/catalog.dart';
import '../models/models.dart';
import '../services/reminders.dart';
import '../utils/format.dart';

/// Central app state. Screens read it with `AppScope.of(context)` and
/// rebuild automatically when it calls `notifyListeners()`.
class AppState extends ChangeNotifier {
  final BookingRepository repo;
  final DateTime Function() clock;

  AppState(this.repo, {DateTime Function()? clock}) : clock = clock ?? DateTime.now {
    // Live updates: rebuild the screens whenever the backend data changes.
    _changesSub = repo.changes.listen((_) {
      notifyListeners();
      _syncReminders();
    });
  }

  /// Keeps the phone reminders in line with the bookings (FR-12).
  void _syncReminders() {
    if (student != null) Reminders.sync(upcoming);
  }

  StreamSubscription<void>? _changesSub;

  static const windowDays = 14; // FR-05
  static const maxLoginAttempts = 3;
  static const cancelCutoff = Duration(hours: 2); // FR-11
  static const emergencyPerSemester = 1; // FR-10

  // ------------------------------------------------------------ session

  Student? student;
  Professor? professor; // set when a professor signs in
  String? accountEmail;
  int failedAttempts = 0;
  DateTime? lockedUntil;
  int tabIndex = 0;
  ThemeMode themeMode = ThemeMode.system;

  bool get isProfessor => professor != null;

  /// A new student must choose major, courses and advisor first.
  bool get needsSetup => student != null && !student!.isSetUp;

  /// Saves the student's choices from the setup screen.
  Future<void> saveProfile({
    required String major,
    required int year,
    required List<String> courses,
    required Map<String, int> sections,
    required String advisorId,
  }) async {
    final previous = student!;
    final scheduled = Catalog.timetableFor(major, courses, sections);
    final knownCodes = scheduled.map((c)=>c.course).toSet();
    final timetable = <ClassSession>[
      ...scheduled,
      if(previous.major == major)
        for(final c in previous.timetable)
          if(courses.contains(c.course) && !knownCodes.contains(c.course) && (previous.sections[c.course]??0)==(sections[c.course]??0)) c,
    ];
    final updated = previous.copyWith(
      major: major,
      year: year,
      courses: courses,
      sections: sections,
      advisorId: advisorId,
      timetable: timetable,
    );
    student = await repo.saveProfile(updated);
    notifyListeners();
  }
  String? get currentUserId => student?.id ?? professor?.id;

  bool get isLocked => lockedUntil != null && clock().isBefore(lockedUntil!);
  int get attemptsLeft => maxLoginAttempts - failedAttempts;

  /// Returns null on success, or an error message to show (Lecture 2: Restrain).
  /// After success, check [isProfessor] to open the right interface.
  Future<String?> signIn(String email, String password) async {
    if (isLocked) return 'Too many attempts. Try again in a few minutes.';
    try {
      final account = await repo.signIn(email.trim(), password);
      student = account.student;
      professor = account.professor;
      accountEmail = account.email;
      failedAttempts = 0;
      lockedUntil = null;
      tabIndex = 0;
      _seedNotifications();
      _syncReminders();
      notifyListeners();
      return null;
    } on BookingRuleException catch (e) {
      if (e.message != 'Incorrect password.') return e.message; // e.g. no internet
      failedAttempts++;
      if (failedAttempts >= maxLoginAttempts) {
        lockedUntil = clock().add(const Duration(minutes: 5));
        failedAttempts = 0;
        notifyListeners();
        return 'Too many attempts. Sign-in is locked for 5 minutes.';
      }
      notifyListeners();
      return 'Incorrect password. $attemptsLeft attempt${attemptsLeft == 1 ? '' : 's'} left before a 5-minute lock.';
    }
  }

  /// Reopens the account saved on the phone, even offline (NFR-08).
  /// Returns true when an account was reopened.
  Future<bool> restoreSession() async {
    final account = await repo.restoreSession();
    if (account == null) return false;
    student = account.student;
    professor = account.professor;
    accountEmail = account.email;
    tabIndex = 0;
    _syncReminders();
    notifyListeners();
    return true;
  }

  void signOut() {
    Reminders.clear();
    repo.signOut();
    student = null;
    professor = null;
    accountEmail = null;
    tabIndex = 0;
    notifyListeners();
  }

  void setTab(int i) {
    tabIndex = i;
    notifyListeners();
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    themeMode = ThemeMode.values.firstWhere((m) => m.name == prefs.getString('themeMode'), orElse: () => ThemeMode.system);
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
    SharedPreferences.getInstance().then((p) => p.setString('themeMode', mode.name));
  }

  void toggleDarkMode(bool enabled) {
    setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }

  // --------------------------------------------------------- professors

  List<Professor> get professors => repo.professors;
  Professor professorById(String id) => repo.professorById(id);

  Professor get myAdvisor => repo.professorById(student!.advisorId);

  List<Professor> get otherAdvisors =>
      professors.where((p) => p.isAdvisor && p.id != student!.advisorId).toList();

  /// Professors of the student's own course sections (FR-04).
  List<Professor> get myCourseProfessors {
    final ids = Catalog.professorsOf(student!);
    if (ids.isEmpty) {
      // older profiles without a major: match by course code
      return professors.where((p) => p.courses.any((c) => student!.courses.contains(c))).toList();
    }
    return professors.where((p) => ids.contains(p.id)).toList();
  }

  DateTime get _windowEnd => addDays(clock(), windowDays);

  /// Free, future slots within the next 14 days (FR-05).
  List<Slot> freeSlots(String professorId) =>
      repo.slotsFor(professorId).where((s) => s.isFree && s.start.isBefore(_windowEnd)).toList();

  List<Slot> freeSlotsOn(String professorId, DateTime day) =>
      freeSlots(professorId).where((s) => sameDay(s.start, day)).toList();

  bool hasPostedHours(String professorId) => repo.slotsFor(professorId).isNotEmpty;

  ProfessorAvailability availability(String professorId) {
    if (!hasPostedHours(professorId)) return ProfessorAvailability.noHours;
    return freeSlots(professorId).isEmpty ? ProfessorAvailability.fullyBooked : ProfessorAvailability.available;
  }

  Slot? nextFreeSlot(String professorId) {
    final s = freeSlots(professorId);
    return s.isEmpty ? null : s.first;
  }

  /// First free slot after the 14-day window, if any.
  Slot? earliestLaterSlot(String professorId) {
    for (final s in repo.slotsFor(professorId)) {
      if (s.isFree && !s.start.isBefore(_windowEnd)) return s;
    }
    return null;
  }

  List<DateTime> get windowDaysList {
    final now = clock();
    return List.generate(windowDays, (i) => addDays(now, i));
  }

  // ----------------------------------------------------------- topics

  List<Topic> topicsFor(BookingType type) => repo.topicsFor(type);

  // ---------------------------------------------------------- bookings

  List<Booking> get _all => student == null ? const [] : repo.bookingsOf(student!.id);

  List<Booking> get upcoming => _all
      .where((b) => b.status == BookingStatus.upcoming && b.slot.end.isAfter(clock()))
      .toList()
    ..sort((a, b) => a.slot.start.compareTo(b.slot.start));

  List<Booking> get past => _all
      .where((b) => b.status != BookingStatus.upcoming || !b.slot.end.isAfter(clock()))
      .toList()
    ..sort((a, b) => b.slot.start.compareTo(a.slot.start));

  Booking? get lastCompleted {
    for (final b in past) {
      if (b.status == BookingStatus.completed) return b;
    }
    return null;
  }

  /// FR-17: one upcoming advising appointment with the same advisor at a time.
  Booking? upcomingAdvisingWith(String professorId) {
    for (final b in upcoming) {
      if (b.type == BookingType.advising && b.professor.id == professorId) return b;
    }
    return null;
  }

  /// Reasonableness check: does this slot clash with one of the student's classes?
  ClassSession? classClash(Slot slot) {
    for (final c in student!.timetable) {
      if (c.overlaps(slot.start, slot.end)) return c;
    }
    return null;
  }

  Future<Booking> book({
    required Slot slot,
    required Topic topic,
    required BookingType type,
    String note = '',
    String? attachment,
    String? photo,
  }) async {
    if (type == BookingType.advising) {
      final existing = upcomingAdvisingWith(slot.professorId);
      if (existing != null) {
        throw BookingRuleException(
            'You already have a meeting with ${existing.professor.shortName} on ${fmtDayTime(existing.slot.start)}.');
      }
    }
    try {
      final b = await repo.book(
          student: student!, slot: slot, topic: topic, type: type, note: note, attachment: attachment, photo: photo);
      _lastBookingAlert = await repo.addNotification(student!.id,
          title: 'Booking confirmed', body: '${b.professor.shortName} · ${fmtDayTime(b.slot.start)}', kind: 'ok');
      _syncReminders();
      notifyListeners();
      return b;
    } on SlotTakenException {
      notifyListeners(); // the taken slot disappears from every list
      rethrow;
    }
  }

  /// Undo right after booking (Lecture 2: provide undo).
  Future<void> undoBooking(Booking b) async {
    await repo.discard(b);
    final alert = _lastBookingAlert;
    if (alert != null) await repo.deleteNotification(student!.id, alert);
    _lastBookingAlert = null;
    _syncReminders();
    notifyListeners();
  }

  bool canCancel(Booking b) => clock().isBefore(b.slot.start.subtract(cancelCutoff));

  DateTime cancelDeadline(Booking b) => b.slot.start.subtract(cancelCutoff);

  Future<void> reschedule(Booking b, Slot next) async {
    if (!canCancel(b) || !freeSlots(b.professor.id).any((s) => s.id == next.id)) {
      throw BookingRuleException('The original or selected time is no longer eligible.');
    }
    await repo.reschedule(b, next);
    _syncReminders();
    notifyListeners();
  }

  Future<void> cancel(Booking b) async {
    if (!canCancel(b)) {
      throw BookingRuleException('Appointments can only be cancelled up to 2 hours before they start.');
    }
    await repo.cancel(b);
    _syncReminders();
    notifyListeners();
  }

  Future<void> restore(Booking b) async {
    await repo.restore(b);
    _syncReminders();
    notifyListeners();
  }

  void setReminders(Booking b, bool on) {
    b.reminders = on;
    _syncReminders();
    notifyListeners();
    repo.setReminders(b, on);
  }

  // --------------------------------------------------------- emergency

  List<EmergencyRequest> get emergencyRequests => student == null ? const [] : repo.emergencyRequestsOf(student!.id);

  int get emergencyLeft => emergencyPerSemester - emergencyRequests.length;

  Future<void> sendEmergency(Professor p, String reason) async {
    await repo.sendEmergency(student: student!, professor: p, reason: reason);
    await repo.addNotification(student!.id,
        title: 'Emergency request sent', body: '${p.shortName} will propose a time or reply with a note.', kind: 'bolt');
    notifyListeners();
  }

  // ------------------------------------------------------ notifications

  /// Alerts are stored by the backend, per account, so a professor's
  /// reply reaches the student on their own phone.
  final Set<String> _seeded = {};
  String? _lastBookingAlert;

  List<AppNotification> get notifications =>
      currentUserId == null ? const <AppNotification>[] : repo.notificationsFor(currentUserId!);

  int get unreadCount => notifications.where((n) => !n.read).length;

  Future<void> markAllRead() async {
    final id = currentUserId;
    if (id == null) return;
    await repo.markNotificationsRead(id);
    notifyListeners();
  }

  DateTime get registrationOpens => addDays(clock(), 10);

  void _seedNotifications() {
    final id = currentUserId;
    if (id == null || student == null || !_seeded.add(id)) return;
    if (notifications.any((n) => n.title.startsWith('Registration hold'))) return;
    repo.addNotification(id,
        title: 'Registration hold on your account',
        body: 'Registration opens on ${fmtDay(registrationOpens)}. Book your advisor to lift the hold.',
        kind: 'warn');
  }

  // ======================================================= professor side

  /// Upcoming meetings with the signed-in professor (FR-14).
  List<Booking> get profUpcoming => professor == null
      ? const []
      : (repo
          .bookingsForProfessor(professor!.id)
          .where((b) => b.status == BookingStatus.upcoming && b.slot.end.isAfter(clock()))
          .toList()
        ..sort((a, b) => a.slot.start.compareTo(b.slot.start)));

  List<Booking> profBookingsOn(DateTime day) => profUpcoming.where((b) => sameDay(b.slot.start, day)).toList();

  /// Weekly office hours of the signed-in professor (FR-13).
  Map<int, List<List<int>>> get myWeeklyHours => repo.weeklyHours(professor!.id);

  Future<void> saveWeeklyHours(Map<int, List<List<int>>> hours) async {
    await repo.setWeeklyHours(professor!.id, hours);
    notifyListeners();
  }

  /// How many booked meetings fall inside a time window on future dates.
  int bookingsInWindow(int weekday, int startMinute, int endMinute) => profUpcoming.where((b) {
        final s = toBeirut(b.slot.start);
        final m = s.hour * 60 + s.minute;
        return s.weekday == weekday && m >= startMinute && m < endMinute;
      }).length;

  List<EmergencyRequest> get profRequests => professor == null ? const [] : repo.emergencyRequestsFor(professor!.id);

  int get pendingRequests => profRequests.where((r) => r.status == EmergencyStatus.pending).length;

  /// Professor answers an emergency request (FR-15): propose a time,
  /// reply with a note, or decline. The student is notified.
  Future<void> respondToEmergency(EmergencyRequest r,
      {Slot? slot, required String message, bool decline = false}) async {
    await repo.respondToEmergency(r, slot: slot, message: message, decline: decline);
    final who = professor!.shortName;
    if (decline) {
      await repo.addNotification(r.studentId,
          title: '$who declined your request',
          body: message.isEmpty ? 'Please book a regular slot or contact the office.' : message,
          kind: 'warn');
    } else if (slot != null) {
      await repo.addNotification(r.studentId,
          title: '$who proposed a time',
          body: '${fmtDayTime(slot.start)} · ${professor!.office}. $message'.trim(),
          kind: 'ok');
    } else {
      await repo.addNotification(r.studentId, title: '$who replied to your request', body: message, kind: 'mail');
    }
    notifyListeners();
  }

  /// Ticks once a second so countdowns (lock timer) refresh.
  Timer? _ticker;
  void startTicker() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (lockedUntil != null) notifyListeners();
    });
  }

  @override
  void dispose() {
    _changesSub?.cancel();
    _ticker?.cancel();
    super.dispose();
  }
}

/// Makes [AppState] available to every widget below it.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  /// Read the state and rebuild when it changes.
  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Read the state without listening (use inside callbacks).
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

/// What the student has chosen so far in the booking flow.
class BookingDraft {
  BookingType type;
  Topic? topic;
  Professor? professor;
  Slot? slot;
  String note = '';
  String? attachment;

  /// The chosen photo as base64 JPEG text (FR-06).
  String? photo;

  /// True when the professor was chosen before the topic (e.g. quick rebook).
  final bool professorPreset;

  BookingDraft({required this.type, this.topic, this.professor}) : professorPreset = professor != null;
}
