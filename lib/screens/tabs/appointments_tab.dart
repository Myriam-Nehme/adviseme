import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/appointment_tile.dart';
import '../../widgets/glass.dart';
import '../shell_screen.dart';

class AppointmentsTab extends StatefulWidget {
  const AppointmentsTab({super.key});

  @override
  State<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends State<AppointmentsTab> {
  bool _showPast = false;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final list = (_showPast ? state.past : state.upcoming).where((b) => ('${b.professor.name} ${b.topic.title} ${b.status.name}').toLowerCase().contains(_query.toLowerCase())).toList();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1100;

    Widget segment(String label, bool selected, VoidCallback onTap) => Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : (dark ? Colors.white : AppColors.ink))),
            ),
          ),
        );

    final listView = list.isEmpty
        ? InfoBanner(kind: BannerKind.info, message: _showPast ? 'No past appointments yet.' : 'You have no upcoming appointments.')
        : Column(children: [for (final b in list) Padding(padding: const EdgeInsets.only(bottom: 10), child: AppointmentTile(booking: b))]);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20 + tabLeftPadding(context), 16, 20, tabBottomPadding(context)),
        children: [
          Text('Appointments', style: AppText.title.copyWith(color: dark ? Colors.white : AppColors.ink)),
          const SizedBox(height: 8),
          Text('Track upcoming meetings, review past ones, and open details for reminders or cancellation.', style: TextStyle(color: dark ? AppColors.darkMuted : AppColors.muted, height: 1.45)),
          const SizedBox(height: 18),
          TextField(onChanged:(v)=>setState(()=>_query=v),decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'Filter by professor, topic or status')),
          const SizedBox(height: 18),
          if (desktop)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(
                width: 280,
                child: Column(children: [
                  GlassCard(
                    radius: 28,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('View', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 12),
                      GlassCard(
                        radius: 20,
                        padding: const EdgeInsets.all(6),
                        tint: dark ? const Color(0x55202A42) : const Color(0xFFF6F7FB),
                        child: Row(children: [
                          segment('Upcoming', !_showPast, () => setState(() => _showPast = false)),
                          segment('Past', _showPast, () => setState(() => _showPast = true)),
                        ]),
                      ),
                      const SizedBox(height: 18),
                      _AppointmentCountCard(label: 'Upcoming', value: '${state.upcoming.length}', icon: Icons.event_available_rounded),
                      const SizedBox(height: 12),
                      _AppointmentCountCard(label: 'Past', value: '${state.past.length}', icon: Icons.history_rounded),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(width: 18),
              Expanded(child: listView),
            ])
          else ...[
            GlassCard(
              radius: 22,
              padding: const EdgeInsets.all(6),
              tint: dark ? const Color(0x55202A42) : const Color(0xFFF6F7FB),
              child: Row(children: [
                segment('Upcoming', !_showPast, () => setState(() => _showPast = false)),
                segment('Past', _showPast, () => setState(() => _showPast = true)),
              ]),
            ),
            const SizedBox(height: 18),
            listView,
          ],
        ],
      ),
    );
  }
}

class _AppointmentCountCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _AppointmentCountCard({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: dark ? const Color(0xAA202A42) : const Color(0xFFF7F8FC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        IconBox(icon, size: 40),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: dark ? AppColors.darkMuted : AppColors.muted)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: dark ? Colors.white : AppColors.ink)),
        ])),
      ]),
    );
  }
}
