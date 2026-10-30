/// Demo content for the clear-out features: the seasonal nudge on Home and
/// the upcoming DreamStill swap event. Both are sample content, not live data.
library;

class SeasonalNudge {
  const SeasonalNudge(this.season, this.title, this.body);
  final String season;
  final String title;
  final String body;
}

/// Clear-outs happen at natural moments (WRAP, 2025), so the prompt follows
/// the time of year. August–September is Vancouver's student move-out season.
SeasonalNudge seasonalNudge(DateTime now) {
  switch (now.month) {
    case 3:
    case 4:
    case 5:
      return const SeasonalNudge('spring', 'Spring’s here!', 'Spring cleaning is the perfect time to sort your closet.');
    case 6:
    case 7:
      return const SeasonalNudge('summer', 'Summer clear-out!', 'Switching to summer clothes? Pull out what you didn’t wear.');
    case 8:
    case 9:
      return const SeasonalNudge('moving', 'Moving season!', 'Packing up? Fewer clothes means fewer boxes.');
    case 10:
    case 11:
      return const SeasonalNudge('fall', 'Fall closet switch!', 'Packing away summer clothes? Pull out what you didn’t wear.');
    default:
      return const SeasonalNudge('new-year', 'New year, lighter closet!', 'Start the year with only clothes you love.');
  }
}

class DemoEvent {
  const DemoEvent({required this.id, required this.title, required this.start, required this.end, required this.place, required this.details});
  final String id;
  final String title;
  final DateTime start;
  final DateTime end;
  final String place;
  final String details;
}

/// A DreamStill clothing swap on the next Saturday at least two days away.
DemoEvent upcomingSwapEvent(DateTime now) {
  var day = DateTime(now.year, now.month, now.day).add(const Duration(days: 2));
  while (day.weekday != DateTime.saturday) {
    day = day.add(const Duration(days: 1));
  }
  return DemoEvent(
    id: 'dreamstill-swap-${day.year}-${day.month}-${day.day}',
    title: 'DreamStill Clothing Swap',
    start: day.add(const Duration(hours: 11)),
    end: day.add(const Duration(hours: 15)),
    place: 'Mount Pleasant Community Centre, 1 Kingsway, Vancouver',
    details: 'Bring up to 5 clean items, leave with something new to you. Free.',
  );
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// e.g. "Sat, Nov 7".
String shortDate(DateTime d) => '${_days[d.weekday - 1]}, ${_months[d.month - 1]} ${d.day}';

/// e.g. "10:30 am".
String shortTime(DateTime d) {
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m ${d.hour < 12 ? 'am' : 'pm'}';
}

/// Opens a pre-filled Google Calendar event. The calendar app then handles
/// the reminder, which also works on the web demo (no push notifications).
Uri googleCalendarUrl({required String title, required DateTime start, required DateTime end, String details = '', String location = ''}) {
  String fmt(DateTime d) {
    final u = d.toUtc();
    String two(int v) => v.toString().padLeft(2, '0');
    return '${u.year}${two(u.month)}${two(u.day)}T${two(u.hour)}${two(u.minute)}00Z';
  }

  return Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': title,
    'dates': '${fmt(start)}/${fmt(end)}',
    'details': details,
    'location': location,
  });
}
