import 'package:flutter/material.dart';

import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';
import '../shell_screen.dart';
import '../sign_in_screen.dart';
import '../features/appearance.dart';

/// Professor profile and sign out.
class ProfProfileTab extends StatelessWidget {
  const ProfProfileTab({super.key});

  Future<void> _signOut(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('Students can still book your published office hours.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Stay signed in')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign out', style: TextStyle(color: AppColors.bad)),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final state = AppScope.read(context);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const SignInScreen()),
      (_) => false,
    );
    state.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = state.professor;
    if (p == null) return const SizedBox.shrink();

    Widget info(IconData icon, String label, String value) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: AppColors.muted),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle()),
          const SizedBox(width: 16),
          Expanded(
            child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        ]);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20 + tabLeftPadding(context), 16, 20, tabBottomPadding(context)),
        children: [
          Text('Profile', style: AppText.title.copyWith(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.ink)),
          const SizedBox(height: 16),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              LocalProfilePhoto(userId:p.id,initials:p.initials,color:p.color),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.name, style: AppText.bodyStrong.copyWith(fontSize: 17)),
                  Text(state.accountEmail ?? '', style: AppText.small),
                  const SizedBox(height: 6),
                  const StatusTag('Professor account', kind: TagKind.info, icon: Icons.verified_outlined),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 18),
          const SectionLabel('Teaching'),
          GlassCard(
            child: Column(children: [
              info(Icons.menu_book_outlined, 'Courses', p.courses.join(', ')),
              const Divider(height: 22, color: AppColors.line),
              info(Icons.school_outlined, 'Academic advisor', p.isAdvisor ? 'Yes' : 'No'),
              const Divider(height: 22, color: AppColors.line),
              info(Icons.place_outlined, 'Office', p.office),
              const Divider(height: 22, color: AppColors.line),
              info(Icons.timer_outlined, 'Session length', '${p.sessionMinutes} min'),
              const Divider(height: 22, color: AppColors.line),
              info(Icons.event_available_outlined, 'Upcoming meetings', '${state.profUpcoming.length}'),
            ]),
          ),
          const SizedBox(height: 18),
          const AppearanceSettings(),
          const SizedBox(height: 24),
          SecondaryButton(
            label: 'Sign out',
            icon: Icons.logout_rounded,
            foreground: AppColors.bad,
            onPressed: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}
