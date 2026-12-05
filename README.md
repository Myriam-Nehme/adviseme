# AdviseMe – Flutter app

Academic advising & office-hours scheduling. GIN528 Mobile Programming, USEK, Fall 2026–2027.
Myriam Nehme · Lea Saleh · Serge Khoury

The app is built from our high-fidelity prototype: it has the "liquid glass" style and follows the Lecture 2 error-prevention and recovery guidelines. It runs on **Android and iOS** from one codebase (NFR-09).

---

## 0. Backend

The app uses **Firebase** (Authentication + Cloud Firestore) as its real backend. Data is saved online and syncs live between phones.
**Follow `FIREBASE_SETUP.md` once before the first run.**
To run without internet on demo data, set `const useFirebase = false;` in `lib/main.dart`.

## 1. Run it (first time)

You need **Flutter 3.24 or newer** (`flutter --version`). Android Studio or VS Code with the Flutter extension both work.

```bash
cd adviseme
flutter create . --project-name adviseme --org lb.edu.usek --platforms android,ios
flutter pub get
flutter run
```

`flutter create .` only adds the missing `android/` and `ios/` folders. It does **not** overwrite our code.

**Accounts** (same app, two interfaces, password `123456` for both)

| Type `…` in the email field | Opens |
|---|---|
| `lea.saleh` | **Student** interface (Lea Saleh) |
| `doctor` | **Professor** interface (Dr. Joseph Zalaket, advisor + GIN400) |

The `@net.usek.edu.lb` part is added automatically. With Firebase, the first sign-in creates the account. Book as Lea on one phone, and the meeting appears live on the doctor's phone with Lea's topic and note.

Run the tests:

```bash
flutter test
```

---

## 2. What to try (prototype test script)

| # | Task | What it shows |
|---|------|---------------|
| 1 | Sign in with a wrong password | Restrain: clear message, attempts left, cursor back in the password field. After 3 tries, a 5-minute lock |
| 2 | Home → **Academic Advising** | The two booking types come first |
| 3 | Type `regestration` in the search | Self-correct: "Showing results for registration" |
| 4 | Pick **Registration hold** → Dr. Joseph Zalaket (your advisor) | Availability is shown before you tap |
| 5 | Pick a Tuesday or Thursday morning slot → Continue | Review screen warns about your GIN528 class (reasonableness check) |
| 6 | **Confirm booking** | The first advising booking with Dr. Zalaket is "taken" by another student → conflict sheet with the nearest free times |
| 7 | Book the suggested time | Success screen with a 10-second **Undo** and reminders on |
| 8 | Appointments tab → open it → **Cancel appointment** | Confirmation sheet (safe button first, destructive one apart), then Undo in the snackbar |
| 9 | Office hours → **Dr. Hayssam Serhan** | Fully booked → earliest later date, another professor, or emergency request |
| 10 | Send the emergency request | Requires a reason and a confirmation. Only 1 per semester |
| 11 | Office hours → **Dr. Elie Saad** | "Has not posted office hours yet" case |

The conflict demo can be turned off in **Profile → Demo settings**.

**Professor (`doctor`)**

| # | Task | What it shows |
|---|------|---------------|
| P1 | Sign in as `doctor` | Schedule: today, next 7 days, pending requests, meetings grouped by day |
| P2 | Tap a meeting | Student, topic, note and photo, to prepare (FR-14) |
| P3 | **Office hours** → Add on Monday 15:00–16:00 | New slots appear for students immediately (FR-13). Invalid hours (end before start, overlaps) are refused |
| P4 | Remove hours that already have bookings | Warning: the meetings stay, only free slots go. Undo in the snackbar |
| P5 | **Requests** → Rami Khoury → Propose a time | Booking is created and the student is notified (FR-15) |
| P6 | Reply with a note | Note only, Send stays disabled until something is written |

---

## 3. Project structure

```
lib/
  main.dart                     app entry, picks the data source
  theme/app_theme.dart          colours, text styles, field style
  models/models.dart            Topic, Professor, Slot, Booking, Student…
  data/
    booking_repository.dart     interface the app talks to
    firebase_repository.dart    real backend: Firebase Auth + Firestore
    demo_repository.dart        offline demo data (useFirebase = false)
  state/app_state.dart          booking rules + AppScope (state access)
  utils/                        date formatting, typo correction
  widgets/
    glass.dart                  glass card, buttons, tags, floating tab bar
    appointment_tile.dart
    professor_status.dart
  screens/
    sign_in_screen.dart         01
    shell_screen.dart           floating glass tab bar + 5 tabs
    tabs/                       home (02), appointments, find, alerts, profile
    booking/
      topic_screen.dart         03  step 1
      advisor_screen.dart       04  step 2
      time_screen.dart          05  step 3
      review_screen.dart        06  step 4 + 07 conflict sheet
      success_screen.dart       08  success + undo
      unavailable_screen.dart   10  fully booked / no hours + emergency
    appointment_detail_screen.dart   09 cancel confirmation
    professor/                  doctor interface
      professor_shell.dart      glass tab bar: Schedule, Office hours, Requests, Profile
      prof_schedule_tab.dart    upcoming meetings (FR-14)
      prof_booking_detail.dart  one meeting with the student's note/photo
      prof_availability_tab.dart weekly office hours editor (FR-13)
      prof_requests_tab.dart    answer emergency requests (FR-15)
      prof_profile_tab.dart
test/widget_test.dart           sign-in + booking-rule tests
assets/fonts/                   Inter font (SIL Open Font License)
```

State management uses only Flutter: a `ChangeNotifier` (`AppState`) shared through an `InheritedNotifier` (`AppScope`). There are no third-party packages.

---

## 4. Requirements covered

| Requirement | Where |
|-------------|-------|
| FR-01 university sign-in (students and professors) | `sign_in_screen.dart`, `FirebaseRepository.signIn` (email verification; professor emails listed in `professors/{id}.emails`) |
| FR-02 two booking types | `home_tab.dart` |
| FR-03 search & pick a problem | `topic_screen.dart` |
| FR-04 relevant professors only | `setup_screen.dart` (each student picks major, year, courses, advisor; catalog in `data/catalog.dart`), `advisor_screen.dart`, `AppState.myCourseProfessors` |
| FR-05 free future slots, next 14 days | `time_screen.dart`, `AppState.freeSlots` |
| FR-06 note + photo | `review_screen.dart` (camera or gallery, `image_picker`), `widgets/photo_view.dart` |
| FR-07 no double booking | `DemoRepository.book` → conflict sheet |
| FR-08 reject invalid bookings | Continue disabled + server re-check |
| FR-09 no hours / fully booked | `unavailable_screen.dart` |
| FR-10 one emergency request per semester | `unavailable_screen.dart`, `AppState.emergencyLeft` |
| FR-11 cancel up to 2 h before | `appointment_detail_screen.dart` |
| FR-12 reminders 24 h and 1 h before | `services/reminders.dart` (`flutter_local_notifications`) |
| FR-13 publish availability | `professor/prof_availability_tab.dart` |
| FR-14 see bookings with note/photo | `professor/prof_schedule_tab.dart`, `prof_booking_detail.dart` |
| FR-15 accept, reply or decline emergency requests | `professor/prof_requests_tab.dart` |
| FR-16 upcoming & past list | `appointments_tab.dart` |
| FR-17 one advising meeting per advisor | `AppState.book`, `advisor_screen.dart` |
| NFR-06 accessibility | 48 dp targets, 4.5:1 text colours, status in text + icon, Semantics labels, text size up to 200% (`scaledHeight`) |
| NFR-08 offline | `StartScreen` in `main.dart` reopens the saved account; Firestore keeps data on the phone |
| NFR-10 Beirut time with weekday | `utils/format.dart` (`timezone`, Asia/Beirut) |


---

## 5. Next steps

1. **Real photo:** Firebase Storage (Blaze plan) + `image_picker` in `review_screen.dart`.
2. **Push reminders:** `flutter_local_notifications` for the 24 h / 1 h reminders, Cloud Messaging for alerts when the app is closed.
3. **Email verification:** call `sendEmailVerification()` after the first sign-in.
4. **More professor accounts:** today only `doctor@` becomes a professor. Map each professor's real email to their `professors/{id}` document.
