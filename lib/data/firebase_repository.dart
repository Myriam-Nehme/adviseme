import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/models.dart';
import '../utils/format.dart';
import 'booking_repository.dart';
import 'demo_repository.dart';

/// Real backend: Firebase Authentication + Cloud Firestore.
///
/// Firestore collections
///   users/{uid}            role, name, email, advisorId, courses, timetable, professorId
///   professors/{id}        name, office, courses, isAdvisor, weeklyHours [{day,start,end}]
///   taken/{slotId}         one doc per booked slot -> guarantees no double booking (FR-07)
///   bookings/{autoId}      the booking details (topic, note, status...)
///   emergencies/{autoId}   emergency requests and the professor's answer
///   notifications/{autoId} in-app alerts per user
///
/// Slots are not stored: they are computed from each professor's weekly
/// hours, and a slot is "taken" when taken/{slotId} exists.
/// Data is cached in memory and kept live with snapshot listeners, so the
/// screens stay exactly the same as with the demo backend.
class FirebaseRepository implements BookingRepository {
  final FirebaseFirestore db;
  final FirebaseAuth auth;

  FirebaseRepository({FirebaseFirestore? db, FirebaseAuth? auth})
      : db = db ?? FirebaseFirestore.instance,
        auth = auth ?? FirebaseAuth.instance;

  static const _domain = DemoRepository.universityDomain;
  static const _horizonDays = 28;

  // ------------------------------------------------------------ live sync

  final _changes = StreamController<void>.broadcast();
  final List<StreamSubscription<dynamic>> _subs = [];
  String? _uid;

  @override
  Stream<void> get changes => _changes.stream;
  void _changed() => _changes.add(null);

  // in-memory cache, filled by the listeners
  List<Professor> _professors = [];
  final Map<String, Map<int, List<List<int>>>> _hours = {};
  final Map<String, String> _profEmails = {}; // email -> professor id (FR-01)
  final Map<String, Slot> _slotById = {};
  final Map<String, List<Slot>> _slots = {};
  final Map<String, _Taken> _taken = {};
  final Map<String, Booking> _bookings = {};
  final Map<String, EmergencyRequest> _emergencies = {};
  final Map<String, AppNotification> _notifications = {};

  CollectionReference<Map<String, dynamic>> get _users => db.collection('users');
  CollectionReference<Map<String, dynamic>> get _profs => db.collection('professors');
  CollectionReference<Map<String, dynamic>> get _takenCol => db.collection('taken');
  CollectionReference<Map<String, dynamic>> get _bookingsCol => db.collection('bookings');
  CollectionReference<Map<String, dynamic>> get _emergencyCol => db.collection('emergencies');
  CollectionReference<Map<String, dynamic>> get _notifCol => db.collection('notifications');

  /// Listens to a query; the returned future completes on the first snapshot.
  Future<void> _listen(Query<Map<String, dynamic>> q, void Function(QuerySnapshot<Map<String, dynamic>>) onData) {
    final first = Completer<void>();
    _subs.add(q.snapshots().listen((snap) {
      onData(snap);
      if (!first.isCompleted) first.complete();
      _changed();
    }, onError: (Object e) {
      debugPrint('Firestore listener error: $e');
      if (!first.isCompleted) first.complete();
    }));
    return first.future;
  }

  Future<void> _stop() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    _professors = [];
    _hours.clear();
    _profEmails.clear();
    _slotById.clear();
    _slots.clear();
    _taken.clear();
    _bookings.clear();
    _emergencies.clear();
    _notifications.clear();
  }

  // --------------------------------------------------------------- auth

  @override
  Future<Account> signIn(String email, String password) async {
    final e = email.toLowerCase().trim();
    if (!e.endsWith('@$_domain')) throw BookingRuleException('Only university accounts can sign in.');

    var created = false;
    try {
      await auth.signInWithEmailAndPassword(email: e, password: password);
    } on FirebaseAuthException catch (err) {
      switch (err.code) {
        case 'network-request-failed':
          throw BookingRuleException('No internet connection. Check your connection and try again.');
        case 'too-many-requests':
          throw BookingRuleException('Too many attempts. Please wait a few minutes and try again.');
        case 'user-disabled':
          throw BookingRuleException('This account is disabled. Contact the IT helpdesk.');
        case 'wrong-password':
          throw BookingRuleException('Incorrect password.');
        case 'user-not-found':
        case 'invalid-credential':
        case 'invalid-login-credentials':
          // Wrong password, or first sign-in: university emails get an account automatically.
          if (password.length < 6) throw BookingRuleException('Incorrect password.');
          try {
            await auth.createUserWithEmailAndPassword(email: e, password: password);
            created = true;
          } on FirebaseAuthException catch (c) {
            if (c.code == 'network-request-failed') {
              throw BookingRuleException('No internet connection. Check your connection and try again.');
            }
            throw BookingRuleException('Incorrect password.');
          }
        default:
          throw BookingRuleException('Sign-in failed (${err.code}). Please try again.');
      }
    }

    // Real USEK accounts must prove they own the inbox (email verification).
    // The demo accounts are skipped so the class demo still works.
    if (!demoAccounts.contains(e)) {
      await auth.currentUser!.reload();
      if (!auth.currentUser!.emailVerified) {
        try {
          await auth.currentUser!.sendEmailVerification();
        } catch (_) {
          // too many emails sent recently: the earlier link still works
        }
        await auth.signOut();
        throw BookingRuleException(created
            ? 'Account created. We sent a link to $e. Open it (check Junk too), then sign in again.'
            : 'Please verify your email first. We sent a new link to $e (check Junk too).');
      }
      await auth.currentUser!.getIdToken(true); // refresh so the rules see the verified email
    }

    return _startSession(e);
  }

  /// Reopens the account saved on the phone (NFR-08). Firestore keeps a copy
  /// of the data on the device, so appointments show even without internet.
  @override
  Future<Account?> restoreSession() async {
    try {
      final user = await auth.authStateChanges().first.timeout(const Duration(seconds: 3));
      final email = user?.email?.toLowerCase();
      if (user == null || email == null || !email.endsWith('@$_domain')) return null;
      if (!user.emailVerified && !demoAccounts.contains(email)) return null;
      return await _startSession(email, restoring: true);
    } catch (e) {
      debugPrint('Could not reopen the saved account: $e');
      return null;
    }
  }

  /// Starts the live listeners for the signed-in user.
  /// [restoring]: reopening a saved account (maybe offline): no seeding,
  /// no profile creation, shorter waits.
  Future<Account> _startSession(String e, {bool restoring = false}) async {
    _uid = auth.currentUser!.uid;
    await _stop();
    if (!restoring) await _seedIfEmpty();
    final wait = Duration(seconds: restoring ? 4 : 12);

    // Professors first: a professor account needs its Professor object.
    await _listen(_profs, _onProfessors).timeout(wait, onTimeout: () {});
    final account = await _loadOrCreateProfile(e, canCreate: !restoring);

    final firsts = <Future<void>>[
      _listen(_takenCol, _onTaken),
      _listen(_notifCol.where('userId', isEqualTo: _uid), _onNotifications),
    ];
    if (account.role == Role.student) {
      firsts.add(_listen(_bookingsCol.where('studentId', isEqualTo: _uid), _onBookings));
      firsts.add(_listen(_emergencyCol.where('studentId', isEqualTo: _uid), _onEmergencies));
    } else {
      final pid = account.professor!.id;
      firsts.add(_listen(_bookingsCol.where('professorId', isEqualTo: pid), _onBookings));
      firsts.add(_listen(_emergencyCol.where('professorId', isEqualTo: pid), _onEmergencies));
    }
    await Future.wait(firsts).timeout(wait, onTimeout: () => <void>[]);
    return account;
  }

  /// Accounts used in the class demo: they do not need email verification.
  static const demoAccounts = {DemoRepository.doctorEmail, 'lea.saleh@${DemoRepository.universityDomain}'};

  @override
  Future<void> resetPassword(String email) async {
    final e = email.toLowerCase().trim();
    if (!e.endsWith('@$_domain')) throw BookingRuleException('Only university accounts can sign in.');
    try {
      await auth.sendPasswordResetEmail(email: e);
    } on FirebaseAuthException catch (err) {
      if (err.code == 'network-request-failed') {
        throw BookingRuleException('No internet connection. Check your connection and try again.');
      }
      // other errors (e.g. no account yet) are not shown, so nobody can test which emails exist
    }
  }

  @override
  Future<Student> saveProfile(Student st) async {
    await _guard(() => _users.doc(_uid).update({
          'major': st.major,
          'year': st.year,
          'sections': st.sections,
          'advisorId': st.advisorId,
          'courses': st.courses,
          'timetable': [
            for (final c in st.timetable)
              {'course': c.course, 'weekday': c.weekday, 'start': c.startMinute, 'end': c.endMinute}
          ],
        }));
    return st;
  }

  @override
  Future<void> signOut() async {
    await _stop();
    _uid = null;
    await auth.signOut();
  }

  /// Reads users/{uid}; on first sign-in creates it.
  /// An email listed in a professor's "emails" field (Firebase console >
  /// professors/{id}) becomes that professor's account (FR-01);
  /// every other university email is a student.
  Future<Account> _loadOrCreateProfile(String email, {bool canCreate = true}) async {
    final ref = _users.doc(_uid);
    var snap = await ref.get();
    if (!snap.exists) {
      if (!canCreate) throw BookingRuleException('Please sign in again.');
      final profId = _profEmails[email] ??
          (email == DemoRepository.doctorEmail ? DemoRepository.doctorProfessorId : null);
      final prof = profId == null ? null : _professors.where((p) => p.id == profId).firstOrNull;
      if (prof != null) {
        await ref.set({'role': 'professor', 'email': email, 'name': prof.name, 'professorId': prof.id});
      } else {
        // A new student: major, courses and advisor are chosen in the
        // "Set up your profile" screen right after sign-in.
        await ref.set({'role': 'student', 'email': email, 'name': _nameFromEmail(email)});
      }
      snap = await ref.get();
    }
    final data = snap.data()!;
    if (data['role'] == 'professor') {
      return Account.professor(professorById(data['professorId'] as String), email);
    }
    // The demo student keeps her ready-made profile so the class demo works.
    const demo = DemoRepository.student;
    final isDemo = email == demo.email && data['major'] == null;
    final student = Student(
      id: _uid!,
      name: data['name'] as String? ?? _nameFromEmail(email),
      email: email,
      major: isDemo ? demo.major : data['major'] as String? ?? '',
      year: isDemo ? demo.year : (data['year'] as num?)?.toInt() ?? 0,
      sections: {
        for (final e in ((data['sections'] as Map?) ?? const {}).entries)
          e.key as String: (e.value as num).toInt()
      },
      advisorId: isDemo ? demo.advisorId : data['advisorId'] as String? ?? '',
      courses: isDemo ? demo.courses : List<String>.from(data['courses'] as List? ?? const []),
      timetable: [
        for (final m in (data['timetable'] as List? ?? const []))
          ClassSession(
            (m as Map)['course'] as String,
            (m['weekday'] as num).toInt(),
            (m['start'] as num).toInt(),
            (m['end'] as num).toInt(),
          )
      ],
    );
    return Account.student(isDemo ? student.copyWith(timetable: demo.timetable) : student, email);
  }

  /// "lea.saleh@..." -> "Lea Saleh"
  static String _nameFromEmail(String email) => email
      .split('@')
      .first
      .split(RegExp(r'[._-]'))
      .where((p) => p.isNotEmpty)
      .map((p) => p[0].toUpperCase() + p.substring(1))
      .join(' ');

  /// First run on an empty database: create the professors and one demo
  /// emergency request so the doctor account has something to answer.
  Future<void> _seedIfEmpty() async {
    try {
      await _seed();
    } catch (e) {
      // only the demo accounts may seed (see firestore.rules)
      debugPrint('Seeding skipped: $e');
    }
  }

  /// Creates the professors that are not in the database yet (first run,
  /// or professors added to the app later), plus a demo emergency request
  /// on the very first run.
  Future<void> _seed() async {
    final existing = await _profs.get();
    final have = existing.docs.map((d) => d.id).toSet();
    final demo = DemoRepository(latency: Duration.zero);
    final missing = demo.professors.where((p) => !have.contains(p.id)).toList();
    if (missing.isEmpty) return;
    final batch = db.batch();
    for (final p in missing) {
      final hours = demo.weeklyHours(p.id);
      batch.set(_profs.doc(p.id), {
        'name': p.name,
        'initials': p.initials,
        'title': p.title,
        'office': p.office,
        'color': p.color.toARGB32(),
        'isAdvisor': p.isAdvisor,
        'courses': p.courses,
        'sessionMinutes': p.sessionMinutes,
        'weeklyHours': _hoursToList(hours),
        // university emails that open this professor's interface (FR-01)
        'emails': p.id == DemoRepository.doctorProfessorId ? [DemoRepository.doctorEmail] : <String>[],
      });
    }
    if (have.isNotEmpty) {
      await batch.commit();
      return;
    }
    batch.set(_emergencyCol.doc(), {
      'studentId': 'demo-rami',
      'studentName': 'Rami Khoury',
      'professorId': DemoRepository.doctorProfessorId,
      'reason': 'My registration hold is blocking me and registration closes in 2 days. Could we meet before then?',
      'sentAt': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 2))),
      'status': 'pending',
    });
    await batch.commit();
  }

  static List<Map<String, int>> _hoursToList(Map<int, List<List<int>>> hours) => [
        for (final e in hours.entries)
          for (final w in e.value) {'day': e.key, 'start': w[0], 'end': w[1]}
      ];

  // ------------------------------------------------------ snapshot parsing

  void _onProfessors(QuerySnapshot<Map<String, dynamic>> snap) {
    _professors = [
      for (final d in snap.docs)
        if (d.data()['name'] != null)
          Professor(
            id: d.id,
            name: d.data()['name'] as String,
            initials: d.data()['initials'] as String? ?? '',
            title: d.data()['title'] as String? ?? '',
            office: d.data()['office'] as String? ?? '',
            color: Color((d.data()['color'] as num?)?.toInt() ?? 0xFF3B5BDB),
            isAdvisor: d.data()['isAdvisor'] as bool? ?? false,
            courses: List<String>.from(d.data()['courses'] as List? ?? const []),
            sessionMinutes: (d.data()['sessionMinutes'] as num?)?.toInt() ?? 20,
          )
    ];
    _hours.clear();
    _profEmails.clear();
    for (final d in snap.docs) {
      for (final em in (d.data()['emails'] as List? ?? const [])) {
        _profEmails[(em as String).toLowerCase().trim()] = d.id;
      }
      final map = <int, List<List<int>>>{};
      for (final w in (d.data()['weeklyHours'] as List? ?? const [])) {
        final m = w as Map;
        map.putIfAbsent((m['day'] as num).toInt(), () => []).add([(m['start'] as num).toInt(), (m['end'] as num).toInt()]);
      }
      _hours[d.id] = map;
    }
    for (final p in _professors) {
      _rebuildSlots(p.id);
    }
  }

  void _onTaken(QuerySnapshot<Map<String, dynamic>> snap) {
    _taken.clear();
    for (final d in snap.docs) {
      final data = d.data();
      _taken[d.id] = _Taken(
        professorId: data['professorId'] as String,
        start: (data['start'] as Timestamp).toDate(),
        minutes: (data['minutes'] as num).toInt(),
        studentId: data['studentId'] as String,
      );
    }
    for (final p in _professors) {
      _rebuildSlots(p.id);
    }
  }

  /// Uses Beirut time, so every phone computes the same id (NFR-10).
  static String slotIdFor(String professorId, DateTime startTime) {
    String two(int n) => n.toString().padLeft(2, '0');
    final start = toBeirut(startTime);
    return '$professorId-${start.year}${two(start.month)}${two(start.day)}${two(start.hour)}${two(start.minute)}';
  }

  /// Computes the slots of the next 28 days from the weekly hours and marks
  /// the taken ones. Slot objects are reused so screens keep valid references.
  void _rebuildSlots(String professorId) {
    final p = _professors.where((x) => x.id == professorId).firstOrNull;
    if (p == null) return;
    final today = toBeirut(DateTime.now());
    final hours = _hours[professorId] ?? const {};
    final ids = <String>{};
    final list = <Slot>[];
    Slot slotAt(DateTime start, int minutes) {
      final id = slotIdFor(professorId, start);
      final s = _slotById.putIfAbsent(id, () => Slot(id: id, professorId: professorId, start: start, minutes: minutes));
      s.bookedBy = _taken[id]?.studentId;
      return s;
    }

    for (var d = 0; d < _horizonDays; d++) {
      // a calendar day in Beirut; office hours are Beirut times (NFR-10)
      final day = DateTime.utc(today.year, today.month, today.day + d);
      for (final w in hours[day.weekday] ?? const <List<int>>[]) {
        for (var m = w[0]; m + p.sessionMinutes <= w[1]; m += p.sessionMinutes) {
          final s = slotAt(fromBeirut(day.year, day.month, day.day, 0, m), p.sessionMinutes);
          if (ids.add(s.id)) list.add(s);
        }
      }
    }
    // Booked meetings stay even if the professor removed those hours.
    for (final e in _taken.entries) {
      if (e.value.professorId == professorId && !ids.contains(e.key)) {
        final s = slotAt(e.value.start, e.value.minutes);
        if (ids.add(s.id)) list.add(s);
      }
    }
    list.sort((a, b) => a.start.compareTo(b.start));
    _slots[professorId] = list;
  }

  void _onBookings(QuerySnapshot<Map<String, dynamic>> snap) {
    final seen = <String>{};
    for (final d in snap.docs) {
      final data = d.data();
      seen.add(d.id);
      final status = switch (data['status']) {
        'cancelled' => BookingStatus.cancelled,
        'completed' => BookingStatus.completed,
        _ => BookingStatus.upcoming,
      };
      final existing = _bookings[d.id];
      if (existing != null && existing.slot.id == data['slotId']) {
        existing.status = status;
        existing.attendance = data['attendance'] as String?;
        existing.reminders = data['reminders'] as bool? ?? true;
        continue;
      }
      final pid = data['professorId'] as String;
      final prof = _professors.where((p) => p.id == pid).firstOrNull;
      if (prof == null) continue;
      final start = (data['start'] as Timestamp).toDate();
      final minutes = (data['minutes'] as num?)?.toInt() ?? prof.sessionMinutes;
      final slotId = data['slotId'] as String? ?? slotIdFor(pid, start);
      final slot = _slotById[slotId] ??
          Slot(
            id: slotId,
            professorId: pid,
            start: start,
            minutes: minutes,
            bookedBy: status == BookingStatus.upcoming ? data['studentId'] as String : null,
          );
      final type = data['type'] == 'advising' ? BookingType.advising : BookingType.officeHours;
      _bookings[d.id] = Booking(
        id: d.id,
        studentId: data['studentId'] as String,
        studentName: data['studentName'] as String? ?? 'Student',
        slot: slot,
        professor: prof,
        topic: _topic(data['topicId'] as String?, type),
        type: type,
        note: data['note'] as String? ?? '',
        attachment: data['attachment'] as String?,
        photo: data['photo'] as String?,
        status: status,
        attendance: data['attendance'] as String?,
        reminders: data['reminders'] as bool? ?? true,
      );
    }
    _bookings.removeWhere((id, _) => !seen.contains(id));
  }

  Topic _topic(String? id, BookingType type) {
    final list = DemoRepository.topicsOf(type);
    return list.where((t) => t.id == id).firstOrNull ?? list.last;
  }

  void _onEmergencies(QuerySnapshot<Map<String, dynamic>> snap) {
    final seen = <String>{};
    for (final d in snap.docs) {
      final data = d.data();
      seen.add(d.id);
      final status = switch (data['status']) {
        'accepted' => EmergencyStatus.accepted,
        'replied' => EmergencyStatus.replied,
        'declined' => EmergencyStatus.declined,
        _ => EmergencyStatus.pending,
      };
      final prof = _professors.where((p) => p.id == data['professorId']).firstOrNull;
      if (prof == null) continue;
      final r = _emergencies.putIfAbsent(
        d.id,
        () => EmergencyRequest(
          id: d.id,
          studentId: data['studentId'] as String,
          studentName: data['studentName'] as String? ?? 'Student',
          professor: prof,
          reason: data['reason'] as String? ?? '',
          sentAt: (data['sentAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        ),
      );
      r.status = status;
      r.reply = data['reply'] as String?;
      final ps = data['proposedStart'] as Timestamp?;
      if (ps != null) {
        final id = data['proposedSlotId'] as String;
        r.proposedSlot = _slotById[id] ??
            Slot(id: id, professorId: prof.id, start: ps.toDate(), minutes: prof.sessionMinutes, bookedBy: r.studentId);
      }
    }
    _emergencies.removeWhere((id, _) => !seen.contains(id));
  }

  void _onNotifications(QuerySnapshot<Map<String, dynamic>> snap) {
    _notifications
      ..clear()
      ..addEntries(snap.docs.map((d) {
        final data = d.data();
        return MapEntry(
          d.id,
          AppNotification(
            id: d.id,
            title: data['title'] as String? ?? '',
            body: data['body'] as String? ?? '',
            time: (data['time'] as Timestamp?)?.toDate() ?? DateTime.now(),
            kind: data['kind'] as String? ?? 'info',
            read: data['read'] as bool? ?? false,
          ),
        );
      }));
  }

  // --------------------------------------------------------- read access

  @override
  List<Professor> get professors => _professors;

  @override
  Professor professorById(String id) => _professors.firstWhere((p) => p.id == id);

  @override
  List<Topic> topicsFor(BookingType type) => DemoRepository.topicsOf(type);

  @override
  List<Slot> slotsFor(String professorId) {
    final now = DateTime.now();
    return (_slots[professorId] ?? const <Slot>[]).where((s) => s.start.isAfter(now)).toList();
  }

  @override
  List<Booking> bookingsOf(String studentId) => _bookings.values.where((b) => b.studentId == studentId).toList();

  @override
  List<Booking> bookingsForProfessor(String professorId) =>
      _bookings.values.where((b) => b.professor.id == professorId).toList();

  @override
  Map<int, List<List<int>>> weeklyHours(String professorId) {
    final h = _hours[professorId] ?? const {};
    return {for (final e in h.entries) e.key: [for (final w in e.value) List<int>.from(w)]};
  }

  @override
  List<EmergencyRequest> emergencyRequestsOf(String studentId) =>
      _emergencies.values.where((r) => r.studentId == studentId).toList();

  @override
  List<EmergencyRequest> emergencyRequestsFor(String professorId) =>
      _emergencies.values.where((r) => r.professor.id == professorId).toList()
        ..sort((a, b) => b.sentAt.compareTo(a.sentAt));

  @override
  List<AppNotification> notificationsFor(String userId) =>
      userId == _uid ? (_notifications.values.toList()..sort((a, b) => b.time.compareTo(a.time))) : const [];

  // ----------------------------------------------------------- writes

  Map<String, dynamic> _bookingDoc(
    Slot slot, {
    required String studentId,
    required String studentName,
    required Topic topic,
    required BookingType type,
    String note = '',
    String? attachment,
    String? photo,
  }) =>
      {
        'slotId': slot.id,
        'professorId': slot.professorId,
        'studentId': studentId,
        'studentName': studentName,
        'start': Timestamp.fromDate(slot.start),
        'minutes': slot.minutes,
        'topicId': topic.id,
        'type': type == BookingType.advising ? 'advising' : 'officeHours',
        'note': note,
        'attachment': attachment,
        'photo': photo,
        'status': 'upcoming',
        'reminders': true,
        'createdAt': FieldValue.serverTimestamp(),
      };

  Map<String, dynamic> _takenDoc(Slot slot, String studentId) => {
        'professorId': slot.professorId,
        'start': Timestamp.fromDate(slot.start),
        'minutes': slot.minutes,
        'studentId': studentId,
      };

  /// FR-07 / NFR-05: the transaction creates taken/{slotId} only if it does
  /// not exist yet, so two students can never get the same slot.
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
    if (!slot.start.isAfter(DateTime.now())) {
      throw BookingRuleException('This time has already passed. Please choose another slot.');
    }
    final takenRef = _takenCol.doc(slot.id);
    final bookingRef = _bookingsCol.doc();
    final ok = await _guard(() => db.runTransaction<bool>((tx) async {
          final t = await tx.get(takenRef);
          if (t.exists) return false;
          tx.set(takenRef, _takenDoc(slot, student.id));
          tx.set(
              bookingRef,
              _bookingDoc(slot,
                  studentId: student.id,
                  studentName: student.name,
                  topic: topic,
                  type: type,
                  note: note,
                  attachment: attachment,
                  photo: photo));
          return true;
        }));
    if (!ok) {
      slot.bookedBy = 'other';
      _changed();
      final alternatives = slotsFor(slot.professorId).where((s) => s.isFree).take(3).toList();
      throw SlotTakenException(alternatives);
    }
    slot.bookedBy = student.id;
    final b = Booking(
      id: bookingRef.id,
      studentId: student.id,
      studentName: student.name,
      slot: slot,
      professor: professorById(slot.professorId),
      topic: topic,
      type: type,
      note: note,
      attachment: attachment,
      photo: photo,
    );
    _bookings[b.id] = b;
    return b;
  }

  @override
  Future<void> reschedule(Booking booking, Slot next) async {
    if (booking.studentId != _uid || booking.status != BookingStatus.upcoming || next.professorId != booking.professor.id || next.id == booking.slot.id || !next.start.isAfter(DateTime.now())) {
      throw BookingRuleException('Choose a different future time with the same professor.');
    }
    final old = booking.slot;
    final ref = _bookingsCol.doc(booking.id);
    final oldRef = _takenCol.doc(old.id);
    final newRef = _takenCol.doc(next.id);
    await _guard(() => db.runTransaction<void>((tx) async {
      final current = await tx.get(ref);
      final oldHold = await tx.get(oldRef);
      final newHold = await tx.get(newRef);
      final data = current.data();
      if (data == null || data['studentId'] != _uid || data['status'] != 'upcoming' || data['slotId'] != old.id || oldHold.data()?['studentId'] != _uid || !(data['start'] as Timestamp).toDate().isAfter(DateTime.now().add(const Duration(hours: 2)))) {
        throw BookingRuleException('The original appointment can no longer be rescheduled.');
      }
      if (newHold.exists) throw BookingRuleException('This new time was just taken. Your original booking is unchanged.');
      tx.set(newRef, _takenDoc(next, booking.studentId));
      tx.update(ref, {'slotId': next.id, 'start': Timestamp.fromDate(next.start), 'minutes': next.minutes});
      tx.delete(oldRef);
    }));
    old.bookedBy = null;
    next.bookedBy = booking.studentId;
    booking.slot = next;
    _changed();
  }

  @override
  Future<void> cancel(Booking booking) async {
    await _guard(() async {
      final batch = db.batch();
      batch.update(_bookingsCol.doc(booking.id), {'status': 'cancelled'});
      batch.delete(_takenCol.doc(booking.slot.id)); // the slot is free again (FR-11)
      await batch.commit();
    });
    booking.status = BookingStatus.cancelled;
    booking.slot.bookedBy = null;
  }

  @override
  Future<void> discard(Booking booking) async {
    await _guard(() async {
      final batch = db.batch();
      batch.delete(_bookingsCol.doc(booking.id));
      batch.delete(_takenCol.doc(booking.slot.id));
      await batch.commit();
    });
    booking.slot.bookedBy = null;
    _bookings.remove(booking.id);
  }

  @override
  Future<void> restore(Booking booking) async {
    final takenRef = _takenCol.doc(booking.slot.id);
    final ok = await _guard(() => db.runTransaction<bool>((tx) async {
          final t = await tx.get(takenRef);
          if (t.exists && t.data()?['studentId'] != booking.studentId) return false;
          tx.set(takenRef, _takenDoc(booking.slot, booking.studentId));
          tx.update(_bookingsCol.doc(booking.id), {'status': 'upcoming'});
          return true;
        }));
    if (!ok) throw BookingRuleException('Sorry, someone else booked this slot in the meantime.');
    booking.slot.bookedBy = booking.studentId;
    booking.status = BookingStatus.upcoming;
  }

  @override
  Future<void> setReminders(Booking booking, bool on) =>
      _guard(() => _bookingsCol.doc(booking.id).update({'reminders': on}));

  @override
  Future<void> setWeeklyHours(String professorId, Map<int, List<List<int>>> hours) async {
    await _guard(() => _profs.doc(professorId).update({'weeklyHours': _hoursToList(hours)}));
    _hours[professorId] = {for (final e in hours.entries) if (e.value.isNotEmpty) e.key: e.value};
    _rebuildSlots(professorId);
  }

  @override
  Future<EmergencyRequest> sendEmergency({
    required Student student,
    required Professor professor,
    required String reason,
  }) async {
    if (emergencyRequestsOf(student.id).isNotEmpty) {
      throw BookingRuleException('You have already used your emergency request this semester.');
    }
    final ref = _emergencyCol.doc();
    final now = DateTime.now();
    await _guard(() => ref.set({
          'studentId': student.id,
          'studentName': student.name,
          'professorId': professor.id,
          'reason': reason,
          'sentAt': Timestamp.fromDate(now),
          'status': 'pending',
        }));
    final r = EmergencyRequest(
        id: ref.id, studentId: student.id, studentName: student.name, professor: professor, reason: reason, sentAt: now);
    _emergencies[r.id] = r;
    return r;
  }

  @override
  Future<void> respondToEmergency(EmergencyRequest request,
      {Slot? slot, required String message, bool decline = false}) async {
    if (request.status != EmergencyStatus.pending) {
      throw BookingRuleException('This request has already been answered.');
    }
    final reqRef = _emergencyCol.doc(request.id);
    if (slot == null) {
      await _guard(() => reqRef.update({'status': decline ? 'declined' : 'replied', 'reply': message}));
      request
        ..status = decline ? EmergencyStatus.declined : EmergencyStatus.replied
        ..reply = message;
      return;
    }
    final p = request.professor;
    final type = p.isAdvisor ? BookingType.advising : BookingType.officeHours;
    final takenRef = _takenCol.doc(slot.id);
    final ok = await _guard(() => db.runTransaction<bool>((tx) async {
          final t = await tx.get(takenRef);
          if (t.exists) return false;
          tx.set(takenRef, _takenDoc(slot, request.studentId));
          tx.set(
              _bookingsCol.doc(),
              _bookingDoc(slot,
                  studentId: request.studentId,
                  studentName: request.studentName,
                  topic: topicsFor(type).last,
                  type: type,
                  note: 'Emergency: ${request.reason}'));
          tx.update(reqRef, {
            'status': 'accepted',
            'reply': message,
            'proposedSlotId': slot.id,
            'proposedStart': Timestamp.fromDate(slot.start),
          });
          return true;
        }));
    if (!ok) throw BookingRuleException('That time was just taken. Please pick another one.');
    slot.bookedBy = request.studentId;
    request
      ..status = EmergencyStatus.accepted
      ..reply = message
      ..proposedSlot = slot;
  }

  // ------------------------------------------------------------ alerts

  @override
  Future<String> addNotification(String userId,
      {required String title, required String body, required String kind}) async {
    final ref = _notifCol.doc();
    final now = DateTime.now();
    await _guard(() => ref.set({
          'userId': userId,
          'title': title,
          'body': body,
          'kind': kind,
          'time': Timestamp.fromDate(now),
          'read': false,
        }));
    if (userId == _uid) {
      _notifications[ref.id] = AppNotification(id: ref.id, title: title, body: body, time: now, kind: kind);
    }
    return ref.id;
  }

  @override
  Future<void> deleteNotification(String userId, String notificationId) async {
    _notifications.remove(notificationId);
    await _guard(() => _notifCol.doc(notificationId).delete());
  }

  @override
  Future<void> markNotificationsRead(String userId) async {
    final unread = _notifications.values.where((n) => !n.read).toList();
    if (unread.isEmpty) return;
    for (final n in unread) {
      n.read = true;
    }
    await _guard(() async {
      final batch = db.batch();
      for (final n in unread) {
        batch.update(_notifCol.doc(n.id), {'read': true});
      }
      await batch.commit();
    });
  }

  /// Turns Firebase errors into clear messages for the user (Lecture 2).
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on FirebaseException catch (e) {
      debugPrint('Firebase error: ${e.code} ${e.message}');
      switch (e.code) {
        case 'permission-denied':
          throw BookingRuleException('You are not allowed to do this. Check the Firestore rules.');
        case 'unavailable':
          throw BookingRuleException('No connection to the server. Check your internet and try again.');
        default:
          throw BookingRuleException('Something went wrong (${e.code}). Please try again.');
      }
    }
  }
}

class _Taken {
  final String professorId;
  final DateTime start;
  final int minutes;
  final String studentId;
  const _Taken({required this.professorId, required this.start, required this.minutes, required this.studentId});
}
