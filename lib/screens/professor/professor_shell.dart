import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';
import 'prof_availability_tab.dart';
import 'prof_profile_tab.dart';
import 'prof_requests_tab.dart';
import 'prof_schedule_tab.dart';

class ProfessorShell extends StatelessWidget {
  const ProfessorShell({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final prof = state.professor;
    if (prof == null) return const SizedBox.shrink();

    final index = state.tabIndex.clamp(0, 3);
    final tabs = const [ProfScheduleTab(), ProfAvailabilityTab(), ProfRequestsTab(), ProfProfileTab()];
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1100;
    final tablet = width >= 780;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: desktop
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 286,
                        child: Column(
                          children: [
                            GlassCard(
                              radius: 30,
                              padding: const EdgeInsets.all(20),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Row(children: [
                                  Container(
                                    width: 52,
                                    height: 52,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(18),
                                      gradient: LinearGradient(colors: [Color.lerp(prof.color, Colors.white, 0.18)!, prof.color]),
                                    ),
                                    child: const Icon(Icons.school_rounded, color: Colors.white),
                                  ),
                                  const SizedBox(width: 12),
                                  const Expanded(child: Text('AdviseMe', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700))),
                                ]),
                                const SizedBox(height: 18),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(20)),
                                  child: Row(children: [
                                    Avatar(initials: prof.initials, color: prof.color, size: 44),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text(prof.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                        const SizedBox(height: 2),
                                        Text(prof.title, style: const TextStyle(fontSize: 12.5)),
                                      ]),
                                    ),
                                  ]),
                                ),
                              ]),
                            ),
                            const SizedBox(height: 18),
                            Expanded(
                              child: GlassCard(
                                radius: 30,
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  children: [
                                    _ProfessorNavTile(icon: Icons.calendar_month_rounded, label: 'Schedule', selected: index == 0, onTap: () => state.setTab(0)),
                                    _ProfessorNavTile(icon: Icons.schedule_rounded, label: 'Office hours', selected: index == 1, onTap: () => state.setTab(1)),
                                    _ProfessorNavTile(icon: Icons.bolt_rounded, label: 'Emergency requests', selected: index == 2, showDot: state.pendingRequests > 0, onTap: () => state.setTab(2)),
                                    _ProfessorNavTile(icon: Icons.person_rounded, label: 'Profile', selected: index == 3, onTap: () => state.setTab(3)),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(colors: [Color.lerp(prof.color, Colors.white, 0.08)!, prof.color]),
                                        borderRadius: BorderRadius.circular(24),
                                      ),
                                      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text('Professor workspace', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                                        SizedBox(height: 6),
                                        Text('Manage meetings, update office hours, and review emergency requests.', style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4)),
                                      ]),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: GlassCard(
                          radius: 34,
                          padding: EdgeInsets.zero,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(34),
                            child: IndexedStack(index: index, children: tabs),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    Positioned.fill(child: IndexedStack(index: index, children: tabs)),
                    if (tablet)
                      Positioned(
                        left: 20,
                        top: 12,
                        bottom: 20,
                        child: GlassCard(
                          radius: 32,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                          child: Column(children: [
                            for (final item in [
                              (0, Icons.calendar_month_outlined, Icons.calendar_month_rounded),
                              (1, Icons.schedule_outlined, Icons.schedule_rounded),
                              (2, Icons.bolt_outlined, Icons.bolt_rounded),
                              (3, Icons.person_outline_rounded, Icons.person_rounded),
                            ])
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: GestureDetector(
                                  onTap: () => state.setTab(item.$1),
                                  child: Stack(children: [
                                    AnimatedContainer(
                                      duration: const Duration(milliseconds: 220),
                                      width: 62,
                                      height: 62,
                                      decoration: BoxDecoration(color: index == item.$1 ? const Color(0x16141E46) : Colors.transparent, borderRadius: BorderRadius.circular(20)),
                                      child: item.$1 == 3
                                          ? Center(child: Avatar(initials: prof.initials, color: prof.color, size: 30))
                                          : Icon(index == item.$1 ? item.$3 : item.$2, color: index == item.$1 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant),
                                    ),
                                    if (item.$1 == 2 && state.pendingRequests > 0)
                                      Positioned(
                                        right: 14,
                                        top: 14,
                                        child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.dot, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.4))),
                                      ),
                                  ]),
                                ),
                              ),
                          ]),
                        ),
                      ),
                    if (!tablet)
                      Positioned(
                        left: 14,
                        right: 14,
                        bottom: bottomInset + 12,
                        child: GlassNavBar(
                          index: index,
                          onTap: state.setTab,
                          items: [
                            const NavItem(Icons.calendar_month_outlined, Icons.calendar_month_rounded, 'Schedule'),
                            const NavItem(Icons.schedule_outlined, Icons.schedule_rounded, 'Hours'),
                            NavItem(Icons.bolt_outlined, Icons.bolt_rounded, 'Requests', dot: state.pendingRequests > 0),
                            NavItem(Icons.person_outline_rounded, Icons.person_rounded, 'Profile', custom: Avatar(initials: prof.initials, color: prof.color, size: 26)),
                          ],
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ProfessorNavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool showDot;
  final VoidCallback onTap;
  const _ProfessorNavTile({required this.icon, required this.label, required this.selected, required this.onTap, this.showDot = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: selected ? Theme.of(context).colorScheme.primaryContainer : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(children: [
              Stack(children: [
                Icon(icon, color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant),
                if (showDot)
                  Positioned(
                    right: -1,
                    top: -1,
                    child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.dot, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.4))),
                  ),
              ]),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w600, color: selected ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).colorScheme.onSurface))),
            ]),
          ),
        ),
      ),
    );
  }
}
