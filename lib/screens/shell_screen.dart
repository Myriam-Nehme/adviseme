import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import 'tabs/alerts_tab.dart';
import 'tabs/appointments_tab.dart';
import 'tabs/find_tab.dart';
import 'tabs/home_tab.dart';
import 'tabs/profile_tab.dart';

class ShellScreen extends StatelessWidget {
  const ShellScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final student = state.student;
    if (student == null) return const SizedBox.shrink();

    final tabs = const [HomeTab(), AppointmentsTab(), FindTab(), AlertsTab(), ProfileTab()];
    final items = [
      const NavItem(Icons.home_outlined, Icons.home_rounded, 'Home'),
      const NavItem(Icons.calendar_month_outlined, Icons.calendar_month_rounded, 'Appointments'),
      const NavItem(Icons.search_rounded, Icons.search_rounded, 'Find'),
      NavItem(Icons.notifications_none_rounded, Icons.notifications_rounded, 'Alerts', dot: state.unreadCount > 0),
      NavItem(
        Icons.person_outline_rounded,
        Icons.person_rounded,
        'Profile',
        custom: Container(
          width: 31,
          height: 31,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(colors: [Color(0xFFF08A6C), Color(0xFFD9546A)]),
            border: Border.all(color: state.tabIndex == 4 ? AppColors.ink : Colors.white, width: 2),
          ),
          child: Text(student.initials, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
        ),
      ),
    ];

    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1100;
    final tablet = width >= 780;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassBackground(
        child: SafeArea(
          child: desktop
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      _DesktopSidebar(
                        studentName: student.name,
                        studentEmail: student.email,
                        studentInitials: student.initials,
                        index: state.tabIndex,
                        unread: state.unreadCount > 0,
                        onSelect: (i) {
                          state.setTab(i);
                          if (i == 3) Future<void>.delayed(const Duration(seconds: 2), state.markAllRead);
                        },
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: GlassCard(
                          radius: 34,
                          padding: EdgeInsets.zero,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(34),
                            child: IndexedStack(index: state.tabIndex, children: tabs),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    Positioned.fill(
                      child: IndexedStack(index: state.tabIndex, children: tabs),
                    ),
                    if (tablet)
                      Positioned(
                        left: 20,
                        top: 12,
                        bottom: 20,
                        child: _CompactRail(
                          index: state.tabIndex,
                          unread: state.unreadCount > 0,
                          studentInitials: student.initials,
                          onSelect: (i) {
                            state.setTab(i);
                            if (i == 3) Future<void>.delayed(const Duration(seconds: 2), state.markAllRead);
                          },
                        ),
                      ),
                    if (!tablet)
                      Positioned(
                        left: 14,
                        right: 14,
                        bottom: bottomInset + 12,
                        child: GlassNavBar(
                          index: state.tabIndex,
                          onTap: (i) {
                            state.setTab(i);
                            if (i == 3) Future<void>.delayed(const Duration(seconds: 2), state.markAllRead);
                          },
                          items: items,
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

double tabBottomPadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width >= 1100) return 28;
  if (width >= 780) return 28;
  return MediaQuery.of(context).padding.bottom + 110;
}

double tabLeftPadding(BuildContext context) => MediaQuery.sizeOf(context).width >= 780 && MediaQuery.sizeOf(context).width < 1100 ? 102 : 0;

class _DesktopSidebar extends StatelessWidget {
  final String studentName;
  final String studentEmail;
  final String studentInitials;
  final int index;
  final bool unread;
  final ValueChanged<int> onSelect;

  const _DesktopSidebar({required this.studentName, required this.studentEmail, required this.studentInitials, required this.index, required this.unread, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final items = [
      (0, Icons.home_rounded, 'Home'),
      (1, Icons.calendar_month_rounded, 'Appointments'),
      (2, Icons.search_rounded, 'Find a professor'),
      (3, Icons.notifications_rounded, 'Alerts'),
      (4, Icons.person_rounded, 'Profile'),
    ];

    return SizedBox(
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
                    gradient: const LinearGradient(colors: [Color(0xFF6E63FF), Color(0xFF4F46E5)]),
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
                  Avatar(initials: studentInitials, color: const Color(0xFFD9546A), size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(studentName, style: const TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(studentEmail, style: const TextStyle(fontSize: 12.5)),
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
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: _SideNavTile(
                        icon: item.$2,
                        label: item.$3,
                        selected: index == item.$1,
                        showDot: item.$1 == 3 && unread,
                        onTap: () => onSelect(item.$1),
                      ),
                    ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF5349EA), Color(0xFF837AFF)]),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Responsive redesign', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      SizedBox(height: 6),
                      Text('Desktop sidebar, mobile tab bar, and a cleaner booking experience.', style: TextStyle(color: Colors.white70, fontSize: 12.5, height: 1.4)),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactRail extends StatelessWidget {
  final int index;
  final bool unread;
  final String studentInitials;
  final ValueChanged<int> onSelect;
  const _CompactRail({required this.index, required this.unread, required this.studentInitials, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final items = [
      (0, Icons.home_outlined, Icons.home_rounded),
      (1, Icons.calendar_month_outlined, Icons.calendar_month_rounded),
      (2, Icons.search_rounded, Icons.search_rounded),
      (3, Icons.notifications_none_rounded, Icons.notifications_rounded),
      (4, Icons.person_outline_rounded, Icons.person_rounded),
    ];
    return GlassCard(
      radius: 32,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
      child: Column(
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: GestureDetector(
                onTap: () => onSelect(item.$1),
                child: Stack(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: index == item.$1 ? const Color(0x16141E46) : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: item.$1 == 4
                          ? Center(
                              child: Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFFF08A6C), Color(0xFFD9546A)])),
                                child: Text(studentInitials, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                              ),
                            )
                          : Icon(index == item.$1 ? item.$3 : item.$2, color: index == item.$1 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    if (item.$1 == 3 && unread)
                      Positioned(
                        right: 14,
                        top: 14,
                        child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.dot, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.4))),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SideNavTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool showDot;
  final VoidCallback onTap;
  const _SideNavTile({required this.icon, required this.label, required this.selected, required this.onTap, this.showDot = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Theme.of(context).colorScheme.primaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Stack(
                children: [
                  Icon(icon, color: selected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant),
                  if (showDot)
                    Positioned(
                      right: -1,
                      top: -1,
                      child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AppColors.dot, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 1.4))),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w600, color: selected ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).colorScheme.onSurface))),
            ],
          ),
        ),
      ),
    );
  }
}
