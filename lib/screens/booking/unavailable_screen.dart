import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import 'review_screen.dart';
import '../features/waitlist.dart';

/// 10 · Fully booked / no hours posted - never a dead end (FR-09, FR-10).
/// Explains which case applies, offers the next date or another professor,
/// and the once-per-semester emergency request.
class UnavailableScreen extends StatefulWidget {
  final BookingDraft draft;
  const UnavailableScreen({super.key, required this.draft});

  @override
  State<UnavailableScreen> createState() => _UnavailableScreenState();
}

class _UnavailableScreenState extends State<UnavailableScreen> {
  final _reason = TextEditingController();
  bool _sending = false;
  bool _triedEmpty = false;
  static const _minReason = 10;

  @override
  void initState() {
    super.initState();
    _reason.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final state = AppScope.read(context);
    final p = widget.draft.professor!;
    if (_reason.text.trim().length < _minReason) {
      setState(() => _triedEmpty = true);
      return;
    }
    // Drastic, one-time action -> ask for confirmation (Lecture 2).
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Use your emergency request?'),
        content: Text(
            'You can send only one emergency request per semester. ${p.shortName} will propose a time or reply with a note.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Not now')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.warn),
            child: const Text('Send request'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _sending = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await state.sendEmergency(p, _reason.text.trim());
      messenger.showSnackBar(const SnackBar(content: Text('Emergency request sent. You will get an alert when they reply.')));
    } on BookingRuleException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final d = widget.draft;
    final p = d.professor!;
    final availability = state.availability(p.id);
    final later = state.earliestLaterSlot(p.id);
    final noHours = availability == ProfessorAvailability.noHours;
    final left = state.emergencyLeft;
    final sentTo = state.emergencyRequests.where((r) => r.professor.id == p.id).toList();
    final reasonOk = _reason.text.trim().length >= _minReason;

    Widget option(IconData icon, String label, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [
                IconBox(icon, size: 38),
                const SizedBox(width: 12),
                Expanded(child: Text(label, style: AppText.bodyStrong.copyWith(fontSize: 14.5))),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ]),
            ),
          ),
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Row(children: [
                GlassIconButton(
                    icon: Icons.chevron_left_rounded, tooltip: 'Back', onPressed: () => Navigator.pop(context)),
                Expanded(child: Text(p.name, textAlign: TextAlign.center, style: AppText.h2)),
                const SizedBox(width: 48),
              ]),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
                Center(
                  child: IconBox(noHours ? Icons.event_busy_outlined : Icons.event_busy_rounded,
                      bg: AppColors.badSoft, fg: AppColors.bad, size: 82),
                ),
                const SizedBox(height: 18),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    noHours ? '${p.shortName} has not posted\noffice hours yet' : 'Fully booked for the\nnext 14 days',
                    textAlign: TextAlign.center,
                    style: AppText.title.copyWith(fontSize: 22),
                  ),
                ),
                const SizedBox(height: 8),
                if (later != null)
                  Text.rich(
                    TextSpan(children: [
                      const TextSpan(text: 'Earliest opening: '),
                      TextSpan(
                          text: fmtDayTime(later.start),
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ]),
                    textAlign: TextAlign.center,
                    style: AppText.body,
                  )
                else
                  Text(
                    noHours ? 'Try another professor or send an emergency request.' : 'No later openings yet.',
                    textAlign: TextAlign.center,
                    style: AppText.body,
                  ),
                const SizedBox(height: 20),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  child: Column(children: [
                    if (later != null) ...[
                      option(Icons.calendar_today_outlined, 'Book ${fmtDayTime(later.start)}', () {
                        d.slot = later;
                        if (d.topic == null) {
                          // topic is chosen first in every flow, but stay safe
                          d.topic = state.topicsFor(d.type).last;
                        }
                        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => ReviewScreen(draft: d)));
                      }),
                      const Divider(height: 1, color: AppColors.line),
                    ],
                    if (d.type == BookingType.officeHours || state.otherAdvisors.isNotEmpty)
                    option(Icons.group_outlined,
                        d.type == BookingType.advising ? 'Try another advisor' : 'Try another professor', () {
                      if (d.professorPreset) {
                        Navigator.popUntil(context, (r) => r.isFirst);
                        state.setTab(2);
                      } else {
                        Navigator.pop(context);
                      }
                    }),
                  ]),
                ),
                const SizedBox(height: 16),
                WaitlistControl(professor:p),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: const LinearGradient(
                        colors: [Color(0xFFFFF8EC), Color(0xFFFFF1DC)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                    border: Border.all(color: AppColors.warnBorder),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      const IconBox(Icons.bolt_rounded, bg: Colors.white, fg: AppColors.warn, size: 38),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text('Emergency request',
                            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.5, color: Color(0xFF6B4106))),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                        child: Text('$left of ${AppState.emergencyPerSemester} left',
                            style: const TextStyle(color: AppColors.warn, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    if (sentTo.isNotEmpty)
                      InfoBanner(
                        kind: BannerKind.info,
                        message: switch (sentTo.first.status) {
                          EmergencyStatus.pending => 'Request sent. You will get an alert when the professor replies.',
                          EmergencyStatus.accepted =>
                            '${p.shortName} booked you on ${fmtDayTime(sentTo.first.proposedSlot!.start)}. It is in your appointments.',
                          EmergencyStatus.replied => '${p.shortName} replied: "${sentTo.first.reply ?? ''}"',
                          EmergencyStatus.declined => (sentTo.first.reply ?? '').isEmpty
                              ? '${p.shortName} declined your request. Please book a regular slot.'
                              : '${p.shortName} declined your request: "${sentTo.first.reply}"',
                        },
                      )
                    else if (left <= 0)
                      const Text("You've already used your emergency request this semester.",
                          style: TextStyle(color: AppColors.warnText, fontSize: 13.5, height: 1.4))
                    else ...[
                      const Text(
                        "For real urgency only, like a hold two days before a deadline. Explain why; the professor will propose a time or reply with a note.",
                        style: TextStyle(color: AppColors.warnText, fontSize: 13, height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _reason,
                        maxLength: 200,
                        maxLines: 3,
                        minLines: 1,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: fieldDecoration(context, 
                          hint: 'Reason (required)',
                          error: _triedEmpty && !reasonOk,
                        ),
                      ),
                      if (!reasonOk)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(children: [
                            Icon(Icons.info_outline_rounded,
                                size: 14, color: _triedEmpty ? AppColors.bad : AppColors.warnText),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text('Add a short reason ($_minReason+ characters) to send',
                                  style: TextStyle(
                                      fontSize: 12.5, color: _triedEmpty ? AppColors.bad : AppColors.warnText)),
                            ),
                          ]),
                        ),
                      PrimaryButton(
                        label: 'Send request',
                        height: 50,
                        color: AppColors.warn,
                        loading: _sending,
                        onPressed: reasonOk ? _send : null,
                      ),
                    ],
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
