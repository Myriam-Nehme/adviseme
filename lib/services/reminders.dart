import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/models.dart';
import '../utils/format.dart';

/// Phone notifications 24 h and 1 h before each appointment (FR-12).
/// They are scheduled on the phone, so they arrive even when the app is closed.
class Reminders {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  /// What is scheduled now: booking id -> start time + switch, to avoid
  /// rescheduling everything on every data change.
  static final Map<String, String> _scheduled = {};

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'appointment_reminders',
      'Appointment reminders',
      channelDescription: 'Reminders 24 hours and 1 hour before a meeting',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Call once at start-up. Asks for permission to show notifications.
  static Future<void> init() async {
    if (kIsWeb) return; // reminders are for phones
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _ready = true;
    } catch (e) {
      debugPrint('Reminders are off: $e');
    }
  }

  /// Makes the scheduled reminders match the student's upcoming bookings.
  static Future<void> sync(List<Booking> upcoming) async {
    if (!_ready) return;
    try {
      final wanted = <String, Booking>{
        for (final b in upcoming)
          if (b.reminders && b.status == BookingStatus.upcoming) b.id: b
      };
      // cancelled, past, or reminders switched off
      for (final id in _scheduled.keys.toList()) {
        if (!wanted.containsKey(id)) {
          await _cancel(id);
          _scheduled.remove(id);
        }
      }
      for (final b in wanted.values) {
        final key = '${b.slot.start.millisecondsSinceEpoch}';
        if (_scheduled[b.id] == key) continue;
        await _schedule(b);
        _scheduled[b.id] = key;
      }
    } catch (e) {
      debugPrint('Could not schedule reminders: $e');
    }
  }

  /// On sign-out: remove every reminder of this account.
  static Future<void> clear() async {
    _scheduled.clear();
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('Could not clear reminders: $e');
    }
  }

  static Future<void> _schedule(Booking b) async {
    await _cancel(b.id);
    final times = [
      (0, const Duration(hours: 24), 'Tomorrow'),
      (1, const Duration(hours: 1), 'In 1 hour'),
    ];
    for (final (which, before, label) in times) {
      final at = b.slot.start.subtract(before);
      if (!at.isAfter(DateTime.now())) continue; // too late for this one
      await _plugin.zonedSchedule(
        id: _id(b.id, which),
        title: '$label: meeting with ${b.professor.shortName}',
        body: '${fmtDayTime(b.slot.start)} · ${b.professor.office} · ${b.topic.title}',
        scheduledDate: tz.TZDateTime.from(at, tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  static Future<void> _cancel(String bookingId) async {
    await _plugin.cancel(id: _id(bookingId, 0));
    await _plugin.cancel(id: _id(bookingId, 1));
  }

  /// A stable number for each reminder (same on every app start).
  static int _id(String bookingId, int which) {
    var h = 0x811c9dc5;
    for (final c in bookingId.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0x7fffffff;
    }
    return (h & 0x3ffffff) * 2 + which;
  }
}
