import 'package:flutter/material.dart';

import '../../data/catalog.dart';
import '../../data/demo_repository.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';
import '../setup_screen.dart';
import '../features/course_history.dart';
import '../features/appearance.dart';
import '../shell_screen.dart';
import '../sign_in_screen.dart';

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  Future<void> _signOut() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can sign back in with your university account at any time.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay signed in')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out', style: TextStyle(color: AppColors.bad))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final state = AppScope.read(context);
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const SignInScreen()), (_) => false);
    state.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final s = state.student;
    if (s == null) return const SizedBox.shrink();
    final repo = state.repo;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final isDark = state.themeMode == ThemeMode.dark || (state.themeMode == ThemeMode.system && dark);
    final width = MediaQuery.sizeOf(context).width;
    final desktop = width >= 1100;

    final summary = GlassCard(
      radius: 28,
      padding: const EdgeInsets.all(18),
      child: Row(children: [
        LocalProfilePhoto(userId:s.id,initials:s.initials,color:const Color(0xFFD9546A)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.name, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: dark ? Colors.white : AppColors.ink)),
            Text(s.email, style: TextStyle(color: dark ? AppColors.darkMuted : AppColors.muted)),
            const SizedBox(height: 4),
            Text('Advisor: ${state.myAdvisor.name}', style: TextStyle(color: dark ? AppColors.darkMuted : AppColors.muted)),
          ]),
        ),
      ]),
    );

    final details = GlassCard(
      radius: 28,
      child: Column(children: [
        _InfoRow(icon: Icons.school_outlined, label: 'Major', value: '${Catalog.major(s.major)?.name ?? '-'}${s.year > 0 ? ' · Year ${s.year}' : ''}'),
        const Divider(height: 22, color: AppColors.line),
        _InfoRow(icon: Icons.menu_book_outlined, label: 'Courses', value: s.courses.join(', ')),
        const Divider(height: 22, color: AppColors.line),
        _InfoRow(icon: Icons.bolt_rounded, label: 'Emergency requests', value: state.emergencyLeft > 0 ? '${state.emergencyLeft} left' : 'Used'),
        const Divider(height: 22, color: AppColors.line),
        _InfoRow(icon: Icons.event_available_outlined, label: 'Upcoming meetings', value: '${state.upcoming.length}'),
      ]),
    );

    const appearance = AppearanceSettings();

    final actions = Column(children: [
      SecondaryButton(label: 'Edit my courses', icon: Icons.edit_outlined, onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SetupScreen(editing: true)))),
      if(s.major.isNotEmpty) ...[const SizedBox(height:12), SecondaryButton(label:'Review academic history', icon:Icons.history_rounded,onPressed:()=>Navigator.of(context).push(MaterialPageRoute<void>(builder:(_)=>const CourseHistoryScreen(editing:true))))],
      const SizedBox(height: 12),
      SecondaryButton(label: 'Sign out', icon: Icons.logout_rounded, foreground: AppColors.bad, onPressed: _signOut),
    ]);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20 + tabLeftPadding(context), 16, 20, tabBottomPadding(context)),
        children: [
          Text('Profile', style: AppText.title.copyWith(color: dark ? Colors.white : AppColors.ink)),
          const SizedBox(height: 18),
          if (desktop)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 5, child: Column(children: [summary, const SizedBox(height: 16), details])),
              const SizedBox(width: 16),
              Expanded(
                flex: 4,
                child: Column(children: [appearance, const SizedBox(height: 16), if (repo is DemoRepository) _DemoCard(repo: repo), const SizedBox(height: 16), actions]),
              ),
            ])
          else ...[
            summary,
            const SizedBox(height: 18),
            details,
            const SizedBox(height: 18),
            appearance,
            if (repo is DemoRepository) ...[
              const SizedBox(height: 18),
              _DemoCard(repo: repo),
            ],
            const SizedBox(height: 24),
            actions,
          ],
        ],
      ),
    );
  }
}

class _DemoCard extends StatefulWidget {
  final DemoRepository repo;
  const _DemoCard({required this.repo});

  @override
  State<_DemoCard> createState() => _DemoCardState();
}

class _DemoCardState extends State<_DemoCard> {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 28,
      child: Row(children: [
        const Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Demo settings', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            SizedBox(height: 8),
            Text('Simulate a booking conflict for the first advising booking with Dr. Zalaket.', style: AppText.small),
          ]),
        ),
        Switch(value: widget.repo.simulateConflict, onChanged: (v) => setState(() => widget.repo.simulateConflict = v)),
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 20, color: dark ? AppColors.darkMuted : AppColors.muted),
      const SizedBox(width: 12),
      Text(label, style: TextStyle(color: dark ? AppColors.darkMuted : AppColors.ink2)),
      const SizedBox(width: 16),
      Expanded(child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w700, color: dark ? Colors.white : AppColors.ink))),
    ]);
  }
}
