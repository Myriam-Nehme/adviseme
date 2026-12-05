import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import 'academic_progress.dart';

void openFeature(BuildContext context, Widget screen) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

class FeaturePage extends StatelessWidget {
  final String title;
  final Widget child;
  const FeaturePage({super.key, required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: GlassBackground(child: SafeArea(child: Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1000), child: child)))));
}

class StudyHub extends StatelessWidget {
  const StudyHub({super.key});
  @override
  Widget build(BuildContext context) => FeaturePage(title: 'Academic workspace', child: ListView(padding: const EdgeInsets.all(20), children: [
    for (final item in <(IconData,String,String,Widget)>[
      (Icons.calendar_view_week, 'My timetable', 'Classes and appointments in Beirut time', const TimetableScreen()),
      (Icons.insights, 'Meeting analytics', 'Your actual appointment history', const AnalyticsScreen()),
      (Icons.school_outlined, 'Academic progress', 'Credits, completed courses and GPA', const AcademicProgressScreen()),
    ]) Padding(padding: const EdgeInsets.only(bottom: 12), child: GlassCard(onTap: () => openFeature(context,item.$4), child: ListTile(leading: Icon(item.$1), title: Text(item.$2), subtitle: Text(item.$3), trailing: const Icon(Icons.chevron_right)))),
  ]));
}

class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key});
  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}
class _TimetableScreenState extends State<TimetableScreen> {
  int week = 0;
  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = state.clock();
    final monday = addDays(now, 1 - toBeirut(now).weekday + week * 7);
    final classes = state.student?.timetable ?? const <ClassSession>[];
    final bookings = state.student != null ? [...state.upcoming, ...state.past.where((b) => b.status != BookingStatus.cancelled)] : state.repo.bookingsForProfessor(state.professor!.id).where((b) => b.status != BookingStatus.cancelled).toList();
    final scheme = Theme.of(context).colorScheme;
    final events = <({int day, int start, int end, String title, String detail, bool booking})>[
      for (final c in classes)
        (day: c.weekday, start: c.startMinute, end: c.endMinute, title: c.course, detail: c.timeLabel, booking: false),
      for (final b in bookings)
        for (int i = 0; i < 7; i++)
          if (sameDay(b.slot.start, addDays(monday, i)))
            (day: i + 1, start: toBeirut(b.slot.start).hour * 60 + toBeirut(b.slot.start).minute,
             end: toBeirut(b.slot.end).hour * 60 + toBeirut(b.slot.end).minute,
             title: state.student != null ? b.professor.name : b.studentName,
             detail: '${fmtTime(b.slot.start)} – ${fmtTime(b.slot.end)} · ${b.topic.title}', booking: true),
    ];
    const hourHeight = 72.0;
    const timeWidth = 62.0;
    const gridHeight = 12 * hourHeight;
    return FeaturePage(title: 'Weekly calendar', child: ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [IconButton(tooltip: 'Previous week', onPressed: () => setState(() => week--), icon: const Icon(Icons.chevron_left)), Expanded(child: Text('${fmtDay(monday)} – ${fmtDay(addDays(monday,4))}', textAlign: TextAlign.center)), IconButton(tooltip: 'Next week', onPressed: () => setState(() => week++), icon: const Icon(Icons.chevron_right))]),
      TextButton(onPressed: () => setState(() => week=0), child: const Text('This week')),
      const Text('Beirut time · 08:00–20:00 · Scroll sideways on smaller screens'),
      const SizedBox(height: 8),
      Wrap(spacing: 16, children: [Text('Classes', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.bold)), Text('Appointments', style: TextStyle(color: scheme.tertiary, fontWeight: FontWeight.bold))]),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, constraints) {
        final w = constraints.maxWidth < 760 ? 760.0 : constraints.maxWidth;
        final dayWidth = (w - timeWidth) / 5;
        return SingleChildScrollView(scrollDirection: Axis.horizontal, child: SizedBox(width: w, child: Column(children: [
          Row(children: [const SizedBox(width: timeWidth), for (int i=0;i<5;i++) SizedBox(width: dayWidth, child: Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(fmtDay(addDays(monday,i)), textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: sameDay(now,addDays(monday,i)) ? scheme.primary : scheme.onSurface))) )]),
          SizedBox(height: gridHeight + 24, child: Stack(children: [
            for (int h=0;h<=12;h++) Positioned(top: h*hourHeight, left: 0, right: 0, child: Row(children: [SizedBox(width: timeWidth, child: Text('${(h+8).toString().padLeft(2,'0')}:00', style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12))), Expanded(child: Divider(height: 1, color: scheme.outlineVariant))])),
            for (int i=0;i<=5;i++) Positioned(top: 0, bottom: 24, left: timeWidth+i*dayWidth-1, child: Container(width: 1, color: scheme.outlineVariant)),
            for (int d=1;d<=5;d++) ..._dayBlocks(events.where((e)=>e.day==d && e.end>480 && e.start<1200).toList(), d, dayWidth, timeWidth, hourHeight, scheme),
          ])),
        ])));
      }),
      const SizedBox(height: 12),
      for (final e in events.where((e)=>e.day>5 || e.start<480 || e.end>1200)) ListTile(title: Text(e.title), subtitle: Text('Outside calendar hours · ${e.detail}')),
      const Text('Classes repeat weekly from saved course sections. Courses with schedules TBA do not appear until a schedule is available.'),
    ]));
  }

  List<Widget> _dayBlocks(List<({int day, int start, int end, String title, String detail, bool booking})> events, int day, double width, double gutter, double hourHeight, ColorScheme scheme) {
    events.sort((a,b)=>a.start.compareTo(b.start));
    final ends = <int>[];
    final lanes = <int>[];
    for (final e in events) {
      var lane = ends.indexWhere((end)=>end<=e.start);
      if (lane<0) { lane=ends.length; ends.add(e.end); } else { ends[lane]=e.end; }
      lanes.add(lane);
    }
    final laneWidth = width / (ends.isEmpty ? 1 : ends.length);
    return [for (int i=0;i<events.length;i++) Positioned(
      left: gutter+(day-1)*width+lanes[i]*laneWidth+2,
      width: laneWidth-4,
      top: (events[i].start.clamp(480,1200)-480)*hourHeight/60,
      height: (events[i].end.clamp(480,1200)-events[i].start.clamp(480,1200))*hourHeight/60,
      child: Tooltip(message: '${events[i].title} · ${events[i].detail}', child: GestureDetector(onTap: () => showDialog<void>(context: context, builder: (context)=>AlertDialog(title: Text(events[i].title), content: Text(events[i].detail), actions: [TextButton(onPressed: ()=>Navigator.pop(context),child: const Text('Close'))])), child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        decoration: BoxDecoration(color: events[i].booking ? scheme.tertiaryContainer : scheme.primaryContainer, borderRadius: BorderRadius.circular(6)),
        child: ClipRect(child: Text('${events[i].title}\n${events[i].detail}', style: TextStyle(fontSize: 11, color: events[i].booking ? scheme.onTertiaryContainer : scheme.onPrimaryContainer), overflow: TextOverflow.clip)),
      ))),
    )];
  }
}

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s=AppScope.of(context);
    final all=s.student!=null?s.repo.bookingsOf(s.student!.id):s.repo.bookingsForProfessor(s.professor!.id);
    final completed=all.where((b)=>b.status==BookingStatus.completed).length;
    final cancelled=all.where((b)=>b.status==BookingStatus.cancelled).length;
    final attended=all.where((b)=>b.attendance=='attended').length;
    final noShow=all.where((b)=>b.attendance=='no_show').length;
    final upcoming=all.where((b)=>b.status==BookingStatus.upcoming && b.slot.end.isAfter(s.clock())).length;
    final month=toBeirut(s.clock());
    final counts=List.generate(6,(i){final m=DateTime(month.year,month.month-5+i); return all.where((b){final d=toBeirut(b.slot.start);return d.year==m.year&&d.month==m.month;}).length;});
    final max=counts.fold<int>(1,(a,b)=>a>b?a:b);
    final csv='Date,Type,Status\n${all.map((b)=>'${fmtDayTime(b.slot.start)},${b.type.name},${b.status.name}').join('\n')}';
    return FeaturePage(title: 'Appointment analytics', child: ListView(padding: const EdgeInsets.all(20), children: [
      for(final item in [('Upcoming',upcoming),('Marked completed',completed),('Cancelled',cancelled),('Attended',attended),('No-show',noShow),('All appointments',all.length)]) Padding(padding: const EdgeInsets.only(bottom: 8),child: GlassCard(child: ListTile(title: Text(item.$1),trailing: Text('${item.$2}',style: Theme.of(context).textTheme.headlineSmall)))),
      GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start,children:[const Text('Bookings over six months'), for(int i=0;i<6;i++) Padding(padding: const EdgeInsets.symmetric(vertical:8),child: Row(children:[SizedBox(width:70,child: Text('${DateTime(month.year,month.month-5+i).month}/${DateTime(month.year,month.month-5+i).year}')),Expanded(child: LinearProgressIndicator(value:counts[i]/max)),const SizedBox(width:12),Text('${counts[i]}')]))])),
      const SizedBox(height:12), OutlinedButton.icon(onPressed: () async {await Clipboard.setData(ClipboardData(text:csv));if(context.mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('CSV copied. Paste into a .csv file.')));},icon:const Icon(Icons.copy),label:const Text('Copy CSV')),
      const Text('Completed counts reflect explicitly recorded completion; elapsed time alone does not establish attendance.'),
    ]));
  }
}

