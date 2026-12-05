import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/appointment_tile.dart';
import '../../widgets/glass.dart';
import '../booking/booking_flow.dart';
import '../shell_screen.dart';
import '../features/study_hub.dart';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final student = state.student!;
    final now = state.clock();
    final daysToReg = state.registrationOpens.difference(dateOnly(now)).inDays;
    final last = state.lastCompleted;
    final upcoming = state.upcoming;
    final holdTopic = state.topicsFor(BookingType.advising).first;
    final professors = {state.myAdvisor, ...state.myCourseProfessors}.toList();
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1100;
    final tablet = width >= 780;
    final dark = Theme.of(context).brightness == Brightness.dark;

    Widget meetingCard({required String title, required String subtitle, required IconData icon, required VoidCallback onTap, bool primary = false}) {
      final child = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: primary ? Colors.white.withAlpha(38) : AppColors.primarySoft,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: primary ? Colors.white : AppColors.primary),
        ),
        const Spacer(),
        Text(title, style: TextStyle(color: primary ? Colors.white : (dark ? Colors.white : AppColors.ink), fontWeight: FontWeight.w700, fontSize: 22, height: 1.15)),
        const SizedBox(height: 6),
        Text(subtitle, style: TextStyle(color: primary ? Colors.white70 : (dark ? AppColors.darkMuted : AppColors.muted), fontSize: 13)),
      ]);
      if (primary) {
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(colors: [Color(0xFF5B4FF0), Color(0xFF2739C8)]),
            boxShadow: const [BoxShadow(color: Color(0x664F46E5), blurRadius: 28, offset: Offset(0, 14), spreadRadius: -10)],
          ),
          child: Material(type: MaterialType.transparency, child: InkWell(borderRadius: BorderRadius.circular(28), onTap: onTap, child: Padding(padding: const EdgeInsets.all(20), child: child))),
        );
      }
      return GlassCard(radius: 28, padding: const EdgeInsets.all(20), onTap: onTap, child: child);
    }

    Widget statsPanel() => GlassCard(
          radius: 28,
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('Overview', style: AppText.bodyStrong.copyWith(fontSize: 16)),
              const Spacer(),
              StatusTag('${upcoming.length} upcoming', kind: TagKind.info),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _MiniStat(label: 'Advisor', value: state.myAdvisor.shortName)),
              const SizedBox(width: 12),
              Expanded(child: _MiniStat(label: 'Courses', value: '${student.courses.length} enrolled')),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: _MiniStat(label: 'Emergency', value: '${state.emergencyLeft} left')),
              const SizedBox(width: 12),
              Expanded(child: _MiniStat(label: 'Past meetings', value: '${state.past.length} total')),
            ]),
          ]),
        );

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20 + tabLeftPadding(context), 16, 20, tabBottomPadding(context)),
        children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(fmtLongDate(now), style: TextStyle(color: dark ? AppColors.darkMuted : AppColors.muted, fontSize: 13.5)),
                const SizedBox(height: 4),
                Text('Hi, ${student.firstName}', style: AppText.title.copyWith(fontSize: desktop ? 38 : 31, color: dark ? Colors.white : AppColors.ink)),
              ]),
            ),
            GlassIconButton(icon: Icons.notifications_none_rounded, tooltip: 'Alerts', showDot: state.unreadCount > 0, onPressed: () => state.setTab(3)),
          ]),
          const SizedBox(height: 12),
          GlassCard(onTap: () => openFeature(context, const StudyHub()), child: const ListTile(leading: Icon(Icons.school_outlined), title: Text('Academic workspace'), subtitle: Text('Timetable · Analytics · Degree progress'), trailing: Icon(Icons.chevron_right))),
          const SizedBox(height: 18),
          if (state.upcomingAdvisingWith(student.advisorId) == null) ...[
            InfoBanner(
              kind: BannerKind.warn,
              title: 'Registration hold active.',
              message: 'Registration opens in $daysToReg days. Book your advisor to lift the hold before your registration window.',
              trailing: TextButton(
                onPressed: () => startBooking(context, type: BookingType.advising, topic: holdTopic),
                style: TextButton.styleFrom(foregroundColor: AppColors.warnText, minimumSize: const Size(48, 40), padding: EdgeInsets.zero),
                child: const Text('Fix', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 18),
          ],
          if (desktop)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                flex: 7,
                child: Column(children: [
                  Row(children: [
                    Expanded(child: SizedBox(height: 210, child: meetingCard(title: 'Academic\nAdvising', subtitle: 'Your assigned advisor', icon: Icons.school_rounded, primary: true, onTap: () => startBooking(context, type: BookingType.advising)))),
                    const SizedBox(width: 14),
                    Expanded(child: SizedBox(height: 210, child: meetingCard(title: 'Course\nOffice Hours', subtitle: 'Your ${student.courses.length} courses', icon: Icons.menu_book_rounded, onTap: () => startBooking(context, type: BookingType.officeHours)))),
                  ]),
                  const SizedBox(height: 16),
                  statsPanel(),
                ]),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 5,
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  GlassCard(
                    radius: 28,
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Expanded(child: Text('Upcoming', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16))),
                        if (upcoming.isNotEmpty)
                          TextButton(onPressed: () => state.setTab(1), child: const Text('See all')),
                      ]),
                      if (upcoming.isEmpty)
                        const InfoBanner(kind: BannerKind.info, message: 'No upcoming meetings. Book one from the cards on the left.')
                      else
                        ...upcoming.take(3).map((b) => Padding(padding: const EdgeInsets.only(bottom: 10), child: AppointmentTile(booking: b))),
                    ]),
                  ),
                  if (last != null) ...[
                    const SizedBox(height: 16),
                    GlassCard(
                      radius: 28,
                      onTap: () => startBooking(context, type: last.type, topic: last.topic, professor: last.professor),
                      child: Row(children: [
                        const IconBox(Icons.repeat_rounded, bg: AppColors.okSoft, fg: AppColors.ok, size: 42),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('Quick rebook', style: TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          Text('${last.professor.shortName} · ${last.topic.title}', style: AppText.small),
                        ])),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                      ]),
                    ),
                  ],
                ]),
              ),
            ])
          else ...[
            Row(children: [
              Expanded(child: SizedBox(height: 170, child: meetingCard(title: 'Academic\nAdvising', subtitle: 'Your advisor', icon: Icons.school_rounded, primary: true, onTap: () => startBooking(context, type: BookingType.advising)))),
              const SizedBox(width: 12),
              Expanded(child: SizedBox(height: 170, child: meetingCard(title: 'Course\nOffice Hours', subtitle: 'Your ${student.courses.length} courses', icon: Icons.menu_book_rounded, onTap: () => startBooking(context, type: BookingType.officeHours)))),
            ]),
            const SizedBox(height: 16),
            statsPanel(),
          ],
          const SizedBox(height: 20),
          if (!desktop) ...[
            SectionLabel('Upcoming', trailing: upcoming.isEmpty ? null : GestureDetector(onTap: () => state.setTab(1), child: const Text('See all', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)))),
            if (upcoming.isEmpty)
              const InfoBanner(kind: BannerKind.info, message: 'No upcoming meetings. Book one above in a few taps.')
            else
              ...upcoming.take(2).map((b) => Padding(padding: const EdgeInsets.only(bottom: 10), child: AppointmentTile(booking: b))),
            if (last != null) ...[
              const SizedBox(height: 14),
              const SectionLabel('Quick rebook'),
              GlassCard(
                onTap: () => startBooking(context, type: last.type, topic: last.topic, professor: last.professor),
                child: Row(children: [
                  const IconBox(Icons.repeat_rounded, bg: AppColors.okSoft, fg: AppColors.ok, size: 40),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${last.professor.name} · ${last.professor.courses.isEmpty ? 'Advising' : last.professor.courses.first}', style: AppText.bodyStrong.copyWith(fontSize: 14)),
                    Text('${last.topic.title} · same as last time', style: AppText.small),
                  ])),
                  const Text('Book', style: TextStyle(fontWeight: FontWeight.w700)),
                ]),
              ),
            ],
          ],
          const SizedBox(height: 20),
          const SectionLabel('Your professors'),
          if (desktop)
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final p in professors)
                  SizedBox(
                    width: 220,
                    child: _ProfessorTile(
                      professor: p,
                      caption: p.id == student.advisorId ? 'Advisor' : (p.courses.isEmpty ? '' : p.courses.first),
                      onTap: () => startBooking(context, type: p.id == student.advisorId ? BookingType.advising : BookingType.officeHours, professor: p),
                    ),
                  ),
              ],
            )
          else
            SizedBox(
              height: scaledHeight(context, 150),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: professors.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final p = professors[i];
                  return SizedBox(
                    width: tablet ? 200 : 156,
                    child: _ProfessorTile(
                      professor: p,
                      caption: p.id == student.advisorId ? 'Advisor' : (p.courses.isEmpty ? '' : p.courses.first),
                      onTap: () => startBooking(context, type: p.id == student.advisorId ? BookingType.advising : BookingType.officeHours, professor: p),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? const Color(0xAA202A42) : const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 12.5, color: dark ? AppColors.darkMuted : AppColors.muted)),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontWeight: FontWeight.w700, color: dark ? Colors.white : AppColors.ink)),
      ]),
    );
  }
}

class _ProfessorTile extends StatelessWidget {
  final Professor professor;
  final String caption;
  final VoidCallback onTap;
  const _ProfessorTile({required this.professor, required this.caption, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = professor.color;
    return GlassCard(
      radius: 24,
      onTap: onTap,
      child: SizedBox(
        height: 104,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Avatar(initials: professor.initials, color: c, size: 42),
          const Spacer(),
          Text(professor.shortName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
          const SizedBox(height: 4),
          Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5)),
        ]),
      ),
    );
  }
}
