import 'package:timezone/timezone.dart' as tz;

/// Small date/time helpers (no intl package needed).
/// All times are shown in the university's time zone (Asia/Beirut),
/// with the day of the week (NFR-10), whatever time zone the phone uses.
const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];

// ------------------------------------------------------- Beirut time (NFR-10)

tz.Location? _beirutLocation;

/// Asia/Beirut, or null if the time zone database was not loaded
/// (e.g. in unit tests) - then the phone's own time zone is used.
tz.Location? get _beirut {
  if (_beirutLocation != null) return _beirutLocation;
  try {
    _beirutLocation = tz.getLocation('Asia/Beirut');
  } catch (_) {
    return null;
  }
  return _beirutLocation;
}

/// The wall-clock time in Beirut for this moment (use it to read
/// .hour, .weekday, .day... - not for comparing moments).
DateTime toBeirut(DateTime d) {
  final loc = _beirut;
  if (loc == null) return d;
  final b = tz.TZDateTime.from(d, loc);
  return DateTime(b.year, b.month, b.day, b.hour, b.minute, b.second);
}

/// The moment when Beirut clocks show this date and time.
/// Overflow is allowed (e.g. day 32, minute 600).
DateTime fromBeirut(int year, int month, int day, [int hour = 0, int minute = 0]) {
  final n = DateTime.utc(year, month, day, hour, minute);
  final loc = _beirut;
  if (loc == null) return DateTime(n.year, n.month, n.day, n.hour, n.minute);
  final t = tz.TZDateTime(loc, n.year, n.month, n.day, n.hour, n.minute);
  return DateTime.fromMillisecondsSinceEpoch(t.millisecondsSinceEpoch);
}

/// Midnight (Beirut) of the day [d] falls on.
DateTime dateOnly(DateTime d) {
  final b = toBeirut(d);
  return fromBeirut(b.year, b.month, b.day);
}

/// Midnight (Beirut) [days] days after the day of [d] (safe across clock changes).
DateTime addDays(DateTime d, int days) {
  final b = toBeirut(d);
  return fromBeirut(b.year, b.month, b.day + days);
}

bool sameDay(DateTime a, DateTime b) {
  final x = toBeirut(a), y = toBeirut(b);
  return x.year == y.year && x.month == y.month && x.day == y.day;
}

// ----------------------------------------------------------------- text

String _two(int n) => n.toString().padLeft(2, '0');

String fmtTime(DateTime d) {
  final b = toBeirut(d);
  return '${_two(b.hour)}:${_two(b.minute)}';
}

String weekdayShort(DateTime d) => _weekdays[toBeirut(d).weekday - 1].substring(0, 3);

String monthShort(DateTime d) => _months[toBeirut(d).month - 1].substring(0, 3);

String monthLong(DateTime d) => _months[toBeirut(d).month - 1];

/// "Tue 10 Nov"
String fmtDay(DateTime d) => '${weekdayShort(d)} ${toBeirut(d).day} ${monthShort(d)}';

/// "Tue 10 Nov, 10:00"
String fmtDayTime(DateTime d) => '${fmtDay(d)}, ${fmtTime(d)}';

/// "Wednesday, 4 November"
String fmtLongDate(DateTime d) {
  final b = toBeirut(d);
  return '${_weekdays[b.weekday - 1]}, ${b.day} ${_months[b.month - 1]}';
}

/// "2 h ago", "just now"
String fmtAgo(DateTime d, DateTime now) {
  final diff = now.difference(d);
  if (diff.inMinutes < 1) return 'just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  return '${diff.inDays} d ago';
}
