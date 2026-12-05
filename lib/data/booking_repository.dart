import '../models/models.dart';

/// Everything the app needs from a backend.
///
/// The app ships with [DemoRepository] (in-memory demo data). To go live,
/// write a `FirebaseRepository implements BookingRepository` and pass it
/// to `AppState` in `main.dart` - no screen needs to change.
abstract class BookingRepository {
  /// Fires whenever data changes on the server (live updates).
  Stream<void> get changes;

  /// Signs in with a university account and tells whether it is a student
  /// or a professor. Throws [BookingRuleException] on failure.
  Future<Account> signIn(String email, String password);

  /// Reopens the last signed-in account without a password, using the data
  /// saved on the phone, so it also works offline (NFR-08).
  /// Returns null when nobody is signed in.
  Future<Account?> restoreSession();

  /// Sends a password-reset email to a university account.
  Future<void> resetPassword(String email);

  Future<void> signOut();

  /// Saves the student's major, year, courses, timetable and advisor.
  Future<Student> saveProfile(Student student);

  List<Professor> get professors;
  Professor professorById(String id);

  List<Topic> topicsFor(BookingType type);

  /// All future slots (free and taken) for a professor, sorted by time.
  List<Slot> slotsFor(String professorId);

  /// Saves a booking. The server decides who was first (FR-07):
  /// throws [SlotTakenException] if the slot was taken in the meantime.
  Future<Booking> book({
    required Student student,
    required Slot slot,
    required Topic topic,
    required BookingType type,
    String note = '',
    String? attachment,
    String? photo,
  });

  Future<void> cancel(Booking booking);

  Future<void> reschedule(Booking booking, Slot next);

  /// Deletes a booking made by mistake (Undo right after booking).
  Future<void> discard(Booking booking);

  /// Puts a cancelled/undone booking back (used by Undo).
  Future<void> restore(Booking booking);

  /// Saves the reminders switch of a booking (FR-12).
  Future<void> setReminders(Booking booking, bool on);

  /// A student's own bookings.
  List<Booking> bookingsOf(String studentId);

  /// Every booking with a professor - the professor's schedule (FR-14).
  List<Booking> bookingsForProfessor(String professorId);

  /// Weekly office hours: weekday -> list of [startMinute, endMinute] (FR-13).
  Map<int, List<List<int>>> weeklyHours(String professorId);

  /// Replaces the weekly hours. Booked meetings are always kept.
  Future<void> setWeeklyHours(String professorId, Map<int, List<List<int>>> hours);

  Future<EmergencyRequest> sendEmergency({
    required Student student,
    required Professor professor,
    required String reason,
  });

  List<EmergencyRequest> emergencyRequestsOf(String studentId);

  /// Requests sent to a professor, newest first (FR-15).
  List<EmergencyRequest> emergencyRequestsFor(String professorId);

  /// Professor answers: propose a time ([slot] != null, creates a booking),
  /// reply with a note only, or decline ([decline] = true) (FR-15).
  Future<void> respondToEmergency(EmergencyRequest request,
      {Slot? slot, required String message, bool decline = false});

  // ------------------------------------------------------- alerts

  List<AppNotification> notificationsFor(String userId);

  /// Adds an alert to a user's inbox and returns its id.
  /// [kind]: ok, warn, bolt, mail or info.
  Future<String> addNotification(String userId, {required String title, required String body, required String kind});

  Future<void> deleteNotification(String userId, String notificationId);

  Future<void> markNotificationsRead(String userId);
}
