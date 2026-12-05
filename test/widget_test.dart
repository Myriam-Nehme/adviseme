import 'package:adviseme/data/demo_repository.dart';
import 'package:adviseme/main.dart';
import 'package:adviseme/models/models.dart';
import 'package:adviseme/state/app_state.dart';
import 'package:adviseme/utils/text_match.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

AppState newState() => AppState(DemoRepository(latency: Duration.zero));

void main() {
  group('Sign in (FR-01)', () {
    testWidgets('correct password opens Home', (tester) async {
      await tester.pumpWidget(AdviseMeApp(state: newState()));
      await tester.pump(); // StartScreen checks for a saved account first
      await tester.enterText(find.byType(TextField).at(0), 'lea.saleh');
      await tester.enterText(find.byType(TextField).at(1), DemoRepository.demoPassword);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Hi, Lea'), findsOneWidget);
      expect(find.text('Book a meeting'.toUpperCase()), findsOneWidget);
    });

    testWidgets('wrong password is restrained with a clear message', (tester) async {
      await tester.pumpWidget(AdviseMeApp(state: newState()));
      await tester.pump(); // StartScreen checks for a saved account first
      await tester.enterText(find.byType(TextField).at(0), 'lea.saleh');
      await tester.enterText(find.byType(TextField).at(1), 'wrong');
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Incorrect password'), findsOneWidget);
      expect(find.text('Re-enter your password'), findsOneWidget);
    });
  });

  group('Self-correct search', () {
    test('typo is corrected to the closest topic word', () {
      expect(bestCorrection('regestration', ['registration', 'hold', 'exam']), 'registration');
      expect(bestCorrection('xyzxyz', ['registration', 'hold']), isNull);
    });
  });

  group('Booking rules', () {
    late AppState state;
    setUp(() async {
      state = newState();
      await state.signIn(DemoRepository.student.email, DemoRepository.demoPassword);
    });

    test('only free, future slots in the next 14 days are offered (FR-05)', () {
      final now = DateTime.now();
      for (final s in state.freeSlots('joseph')) {
        expect(s.isFree, isTrue);
        expect(s.start.isAfter(now), isTrue);
        expect(s.start.difference(now).inDays, lessThan(15));
      }
    });

    test('a taken slot cannot be double-booked (FR-07)', () async {
      final slot = state.freeSlots('joseph').first;
      final topic = state.topicsFor(BookingType.advising).first;
      // Demo conflict: another student saves first.
      await expectLater(
        state.book(slot: slot, topic: topic, type: BookingType.advising),
        throwsA(isA<SlotTakenException>()),
      );
      expect(state.freeSlots('joseph').contains(slot), isFalse);
    });

    test('second advising meeting with the same advisor is refused (FR-17)', () async {
      (state.repo as DemoRepository).simulateConflict = false;
      final topic = state.topicsFor(BookingType.advising).first;
      final slots = state.freeSlots('joseph');
      await state.book(slot: slots[0], topic: topic, type: BookingType.advising);
      await expectLater(
        state.book(slot: slots[1], topic: topic, type: BookingType.advising),
        throwsA(isA<BookingRuleException>()),
      );
    });

    test('fully booked and no-hours professors are reported (FR-09)', () {
      expect(state.availability('hayssam'), ProfessorAvailability.fullyBooked);
      expect(state.availability('saad'), ProfessorAvailability.noHours);
      expect(state.availability('joseph'), ProfessorAvailability.available);
    });

    test('only one emergency request per semester (FR-10)', () async {
      final p = state.professorById('hayssam');
      await state.sendEmergency(p, 'Hold must be lifted before Friday');
      expect(state.emergencyLeft, 0);
      await expectLater(state.sendEmergency(p, 'Again please, urgent'), throwsA(isA<BookingRuleException>()));
    });

    test('cancelling frees the slot again (FR-11)', () async {
      (state.repo as DemoRepository).simulateConflict = false;
      final topic = state.topicsFor(BookingType.advising).first;
      final slot = state.freeSlots('joseph').last;
      final b = await state.book(slot: slot, topic: topic, type: BookingType.advising);
      expect(slot.isFree, isFalse);
      await state.cancel(b);
      expect(slot.isFree, isTrue);
    });
  });

  group('Professor interface', () {
    late AppState state;
    setUp(() async {
      state = newState();
    });

    testWidgets('doctor account opens the professor interface', (tester) async {
      await tester.pumpWidget(AdviseMeApp(state: state));
      await tester.pump(); // StartScreen checks for a saved account first
      await tester.enterText(find.byType(TextField).at(0), 'doctor');
      await tester.enterText(find.byType(TextField).at(1), DemoRepository.demoPassword);
      await tester.tap(find.text('Sign in'));
      await tester.pumpAndSettle();
      expect(state.isProfessor, isTrue);
      expect(find.text('Hi, Dr. Zalaket'), findsOneWidget);
    });

    test('a student booking shows up in the professor schedule (FR-14)', () async {
      await state.signIn(DemoRepository.student.email, DemoRepository.demoPassword);
      (state.repo as DemoRepository).simulateConflict = false;
      final slot = state.freeSlots('joseph').first;
      await state.book(
          slot: slot, topic: state.topicsFor(BookingType.advising).first, type: BookingType.advising, note: 'Hold');
      state.signOut();
      await state.signIn(DemoRepository.doctorEmail, DemoRepository.demoPassword);
      expect(state.profUpcoming.any((b) => b.studentName == 'Lea Saleh' && b.note == 'Hold'), isTrue);
    });

    test('students only see their own bookings', () async {
      await state.signIn(DemoRepository.student.email, DemoRepository.demoPassword);
      expect(state.upcoming.every((b) => b.studentId == 'lea'), isTrue);
    });

    test('changing hours keeps booked meetings (FR-13)', () async {
      await state.signIn(DemoRepository.doctorEmail, DemoRepository.demoPassword);
      final bookedBefore = state.profUpcoming.length;
      await state.saveWeeklyHours({});
      expect(state.freeSlots('joseph'), isEmpty);
      expect(state.profUpcoming.length, bookedBefore);
    });

    test('proposing a time books the student and notifies them (FR-15)', () async {
      await state.signIn(DemoRepository.doctorEmail, DemoRepository.demoPassword);
      final r = state.profRequests.first;
      final slot = state.freeSlots('joseph').first;
      await state.respondToEmergency(r, slot: slot, message: 'See you then');
      expect(r.status, EmergencyStatus.accepted);
      expect(slot.isFree, isFalse);
      expect(state.pendingRequests, 0);
    });
  });
}
