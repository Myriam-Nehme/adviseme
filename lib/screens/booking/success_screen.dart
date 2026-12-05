import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';

/// 08 · Booked! Clear success state, reminders on by default (FR-12),
/// and a 10-second Undo (Lecture 2: provide undo).
class SuccessScreen extends StatefulWidget {
  final Booking booking;
  const SuccessScreen({super.key, required this.booking});

  @override
  State<SuccessScreen> createState() => _SuccessScreenState();
}

class _SuccessScreenState extends State<SuccessScreen> with SingleTickerProviderStateMixin {
  static const undoWindow = Duration(seconds: 10);
  late final AnimationController _undo = AnimationController(vsync: this, duration: undoWindow)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() => _undoExpired = true);
    })
    ..forward();
  bool _undoExpired = false;

  @override
  void dispose() {
    _undo.dispose();
    super.dispose();
  }

  void _close(int tab) {
    AppScope.read(context).setTab(tab);
    Navigator.of(context).pop();
  }

  Future<void> _doUndo() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    _undo.stop();
    await state.undoBooking(widget.booking);
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Booking undone. The slot is free again.')));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final b = widget.booking;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close(0);
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: GlassBackground(
          base: Colors.white,
          child: SafeArea(
            child: Stack(children: [
              ListView(padding: const EdgeInsets.fromLTRB(20, 40, 20, 220), children: [
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.4, end: 1),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.elasticOut,
                    builder: (_, v, child) => Transform.scale(scale: v, child: child),
                    child: Container(
                      width: 124,
                      height: 124,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.okSoft,
                        border: Border.all(color: const Color(0xFFF2FBF8), width: 14),
                      ),
                      child: Center(
                        child: Container(
                          width: 76,
                          height: 76,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.ok,
                            boxShadow: [
                              BoxShadow(color: Color(0x990B8A67), blurRadius: 24, offset: Offset(0, 12), spreadRadius: -8)
                            ],
                          ),
                          child: const Icon(Icons.check_rounded, color: Colors.white, size: 42, semanticLabel: 'Success'),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                Semantics(
                  liveRegion: true,
                  child: Text("You're booked",
                      textAlign: TextAlign.center, style: AppText.title.copyWith(fontSize: 28)),
                ),
                const SizedBox(height: 8),
                Text(
                  '${b.professor.shortName} can see your topic${b.note.isEmpty ? '' : ' and note'} before the meeting.',
                  textAlign: TextAlign.center,
                  style: AppText.body,
                ),
                const SizedBox(height: 26),
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    Row(children: [
                      Container(
                        width: 54,
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        decoration:
                            BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(13)),
                        child: Column(children: [
                          Text(weekdayShort(b.slot.start).toUpperCase(),
                              style: const TextStyle(color: Color(0xFFC9D5FF), fontSize: 10.5, fontWeight: FontWeight.w700)),
                          Text('${toBeirut(b.slot.start).day}',
                              style: const TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.w700)),
                        ]),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('${fmtTime(b.slot.start)} – ${fmtTime(b.slot.end)}', style: AppText.bodyStrong),
                          Text('${b.professor.name} · ${b.professor.office}', style: AppText.small),
                        ]),
                      ),
                    ]),
                    const Divider(height: 26, color: AppColors.line),
                    Row(children: [
                      const Icon(Icons.notifications_none_rounded, color: AppColors.ink2),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Reminders', style: TextStyle(fontWeight: FontWeight.w600)),
                          Text('24 h and 1 h before', style: AppText.small),
                        ]),
                      ),
                      Switch(value: b.reminders, onChanged: (v) => state.setReminders(b, v)),
                    ]),
                  ]),
                ),
                const SizedBox(height: 14),
                Text('Free cancellation up to 2 hours before',
                    textAlign: TextAlign.center, style: AppText.small),
              ]),
              Positioned(
                left: 20,
                right: 20,
                bottom: 12,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _undoExpired
                        ? const SizedBox(height: 0)
                        : _UndoToast(controller: _undo, onUndo: _doUndo),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(label: 'View my appointments', onPressed: () => _close(1)),
                  const SizedBox(height: 10),
                  SecondaryButton(label: 'Back to home', onPressed: () => _close(0)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _UndoToast extends StatelessWidget {
  final AnimationController controller;
  final VoidCallback onUndo;
  const _UndoToast({required this.controller, required this.onUndo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
      decoration: BoxDecoration(
        color: const Color(0xE6141A2E),
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 24, offset: Offset(0, 12), spreadRadius: -10)],
      ),
      child: Row(children: [
        const Icon(Icons.check_rounded, color: Color(0xFF5EE0B8), size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            const Text('Booking confirmed', style: TextStyle(color: Colors.white, fontSize: 14)),
            const SizedBox(height: 6),
            AnimatedBuilder(
              animation: controller,
              builder: (_, __) => ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: 1 - controller.value,
                  minHeight: 3,
                  backgroundColor: Colors.white.withAlpha(40),
                  color: Colors.white,
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(width: 6),
        TextButton.icon(
          onPressed: onUndo,
          style: TextButton.styleFrom(foregroundColor: const Color(0xFF9DB4FF), minimumSize: const Size(48, 48)),
          icon: const Icon(Icons.undo_rounded, size: 18),
          label: const Text('Undo', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        ),
      ]),
    );
  }
}
