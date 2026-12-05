import 'package:flutter/material.dart';

import '../data/demo_repository.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import 'home_router.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _user = TextEditingController();
  final _password = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _obscure = true;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _user.addListener(() => setState(() {}));
    _password.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _user.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  String get _email {
    final u = _user.text.trim();
    return u.contains('@') ? u : '$u@${DemoRepository.universityDomain}';
  }

  Future<void> _submit() async {
    final state = AppScope.read(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await state.signIn(_email, _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (error == null) {
      Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => homeFor(state)));
    } else {
      setState(() => _error = error);
      _password.clear();
      _passwordFocus.requestFocus();
    }
  }

  Future<void> _forgotPassword() async {
    if (_user.text.trim().isEmpty) {
      setState(() => _error = 'Type your university email first, then tap Forgot password.');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    try {
      await AppScope.read(context).repo.resetPassword(_email);
      messenger.showSnackBar(SnackBar(content: Text('If an account exists, a reset link was sent to $_email.')));
    } on BookingRuleException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  String _lockText(AppState s) {
    final left = s.lockedUntil!.difference(s.clock());
    final m = left.inMinutes;
    final sec = (left.inSeconds % 60).toString().padLeft(2, '0');
    return 'Too many attempts. Try again in $m:$sec.';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final locked = state.isLocked;
    final passwordError = _error != null && !_error!.startsWith('Only');
    final canSubmit = !locked && _user.text.trim().isNotEmpty && _password.text.isNotEmpty;
    final desktop = MediaQuery.sizeOf(context).width >= 1000;
    final dark = Theme.of(context).brightness == Brightness.dark;

    final form = GlassCard(
      radius: 34,
      padding: const EdgeInsets.all(28),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(colors: [Color(0xFF6E63FF), Color(0xFF4F46E5)]),
              boxShadow: const [BoxShadow(color: Color(0x664F46E5), blurRadius: 24, offset: Offset(0, 12), spreadRadius: -10)],
            ),
            child: const Icon(Icons.school_rounded, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 14),
          const Expanded(child: Text('AdviseMe', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.7))),
        ]),
        const SizedBox(height: 28),
        Text('Welcome back', style: AppText.title.copyWith(color: dark ? Colors.white : AppColors.ink, fontSize: 34)),
        const SizedBox(height: 8),
        Text('Sign in with your university account to manage advising, office hours, and bookings.', style: AppText.body.copyWith(color: dark ? AppColors.darkMuted : AppColors.muted)),
        const SizedBox(height: 22),
        if (locked)
          InfoBanner(kind: BannerKind.bad, message: _lockText(state))
        else if (_error != null)
          InfoBanner(kind: BannerKind.bad, message: _error!),
        if (locked || _error != null) const SizedBox(height: 18),
        const Text('University email', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: _user,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _passwordFocus.requestFocus(),
          decoration: fieldDecoration(context, 
            icon: Icons.mail_outline_rounded,
            hint: 'e.g. karim.haddad',
            suffixText: _user.text.contains('@') ? null : '@${DemoRepository.universityDomain}',
            error: _error != null && _error!.startsWith('Only'),
          ),
        ),
        const SizedBox(height: 14),
        const Text('Password', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        TextField(
          controller: _password,
          focusNode: _passwordFocus,
          obscureText: _obscure,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => canSubmit ? _submit() : null,
          decoration: fieldDecoration(context, 
            icon: Icons.lock_outline_rounded,
            hint: 'Password',
            error: passwordError,
            suffix: TextButton(
              onPressed: () => setState(() => _obscure = !_obscure),
              child: Text(_obscure ? 'Show' : 'Hide', style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ),
        if (passwordError) ...[
          const SizedBox(height: 6),
          const Text('Re-enter your password', style: TextStyle(color: AppColors.bad, fontSize: 12.5)),
        ],
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: _forgotPassword,
            child: const Text('Forgot password?', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 10),
        PrimaryButton(label: 'Sign in', loading: _loading, onPressed: canSubmit ? _submit : null),
        const SizedBox(height: 14),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.lock_outline_rounded, size: 14, color: AppColors.muted),
          const SizedBox(width: 6),
          Flexible(child: Text('Only university accounts can sign in', style: AppText.small.copyWith(color: dark ? AppColors.darkMuted : AppColors.muted))),
        ]),
      ]),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: centeredPage(
            context,
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: desktop ? 1120 : 540),
                child: desktop
                    ? Row(children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 18),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(30)),
                                  child: const Text('USEK • academic scheduling platform', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
                                ),
                                const SizedBox(height: 18),
                                Text('A cleaner, smarter advising experience.', style: AppText.title.copyWith(fontSize: 46, color: dark ? Colors.white : AppColors.ink)),
                                const SizedBox(height: 14),
                                Text('AdviseMe now includes a refreshed visual language, improved booking flow, dark mode, and responsive layouts for desktop and mobile.', style: AppText.body.copyWith(fontSize: 16, color: dark ? AppColors.darkMuted : AppColors.ink2)),
                                const SizedBox(height: 24),
                                Wrap(spacing: 12, runSpacing: 12, children: const [
                                  _FeatureChip(icon: Icons.calendar_month_rounded, label: 'Improved booking calendar'),
                                  _FeatureChip(icon: Icons.dark_mode_rounded, label: 'Dark mode'),
                                  _FeatureChip(icon: Icons.desktop_windows_rounded, label: 'Desktop layout'),
                                ]),
                              ],
                            ),
                          ),
                        ),
                        Expanded(child: form),
                      ])
                    : SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: form,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FeatureChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ]),
    );
  }
}
