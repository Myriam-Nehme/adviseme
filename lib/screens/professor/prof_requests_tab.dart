import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import '../shell_screen.dart';

/// Emergency requests sent to the professor (FR-15).
/// Answer by proposing a time (creates the booking), with a note, or decline.
class ProfRequestsTab extends StatelessWidget {
  const ProfRequestsTab({super.key});

  Future<void> _propose(BuildContext context, EmergencyRequest r) async {
    final state = AppScope.read(context);
    final result = await showModalBottomSheet<_Answer>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProposeSheet(request: r, slots: state.freeSlots(state.professor!.id).take(9).toList()),
    );
    if (result == null || !context.mounted) return;
    await _send(context, r, result);
  }

  Future<void> _reply(BuildContext context, EmergencyRequest r, {bool decline = false}) async {
    final result = await showModalBottomSheet<_Answer>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ReplySheet(request: r, decline: decline),
    );
    if (result == null || !context.mounted) return;
    await _send(context, r, result);
  }

  Future<void> _send(BuildContext context, EmergencyRequest r, _Answer a) async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await state.respondToEmergency(r, slot: a.slot, message: a.message, decline: a.decline);
      messenger.showSnackBar(SnackBar(
          content: Text(a.decline
              ? 'Request declined. ${r.studentName} has been notified.'
              : a.slot != null
                  ? 'Meeting booked with ${r.studentName} on ${fmtDayTime(a.slot!.start)}. They have been notified.'
                  : 'Reply sent to ${r.studentName}.')));
    } on BookingRuleException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = state.clock();
    final all = state.profRequests;
    final pending = all.where((r) => r.status == EmergencyStatus.pending).toList();
    final answered = all.where((r) => r.status != EmergencyStatus.pending).toList();

    Widget header(EmergencyRequest r) {
      final initials = r.studentName.split(' ').map((p) => p[0]).take(2).join();
      return Row(children: [
        Avatar(initials: initials, color: const Color(0xFFD9546A), size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(r.studentName, style: AppText.bodyStrong),
            Text('Sent ${fmtAgo(r.sentAt, now)}', style: AppText.small),
          ]),
        ),
      ]);
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20 + tabLeftPadding(context), 16, 20, tabBottomPadding(context)),
        children: [
          Text('Emergency requests', style: AppText.title.copyWith(color: Theme.of(context).brightness == Brightness.dark ? Colors.white : AppColors.ink)),
          const SizedBox(height: 6),
          const Text(
            'Students can send one per semester when you are fully booked. Answer with a time or a short note.',
            style: AppText.small,
          ),
          const SizedBox(height: 18),
          SectionLabel('Waiting for you (${pending.length})'),
          if (pending.isEmpty)
            const InfoBanner(kind: BannerKind.info, message: 'No requests waiting. You are all caught up.')
          else
            ...pending.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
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
                      header(r),
                      const SizedBox(height: 12),
                      Text(r.reason, style: AppText.body.copyWith(color: AppColors.warnText)),
                      const SizedBox(height: 14),
                      PrimaryButton(
                        label: 'Propose a time',
                        icon: Icons.event_available_rounded,
                        height: 50,
                        onPressed: () => _propose(context, r),
                      ),
                      const SizedBox(height: 10),
                      SecondaryButton(
                        label: 'Reply with a note',
                        icon: Icons.mail_outline_rounded,
                        onPressed: () => _reply(context, r),
                      ),
                      const SizedBox(height: 4),
                      TextButton.icon(
                        onPressed: () => _reply(context, r, decline: true),
                        icon: const Icon(Icons.block_rounded, color: AppColors.bad, size: 19),
                        label: const Text('Decline',
                            style: TextStyle(color: AppColors.bad, fontWeight: FontWeight.w600)),
                      ),
                    ]),
                  ),
                )),
          if (answered.isNotEmpty) ...[
            const SizedBox(height: 10),
            const SectionLabel('Answered'),
            ...answered.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: GlassCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      header(r),
                      const SizedBox(height: 10),
                      Text(r.reason, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.small),
                      const SizedBox(height: 10),
                      StatusTag(
                        switch (r.status) {
                          EmergencyStatus.accepted => 'Time proposed · ${fmtDayTime(r.proposedSlot!.start)}',
                          EmergencyStatus.declined => 'Declined',
                          _ => 'Replied with a note',
                        },
                        kind: r.status == EmergencyStatus.accepted ? TagKind.ok : TagKind.info,
                        icon: switch (r.status) {
                          EmergencyStatus.accepted => Icons.check_rounded,
                          EmergencyStatus.declined => Icons.block_rounded,
                          _ => Icons.mail_outline_rounded,
                        },
                      ),
                      if ((r.reply ?? '').isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text('You: "${r.reply}"', style: AppText.small),
                      ],
                    ]),
                  ),
                )),
          ],
        ],
      ),
    );
  }
}

class _Answer {
  final Slot? slot;
  final String message;
  final bool decline;
  const _Answer(this.slot, this.message, {this.decline = false});
}

/// Pick one of your free slots (or a note) to answer the request.
class _ProposeSheet extends StatefulWidget {
  final EmergencyRequest request;
  final List<Slot> slots;
  const _ProposeSheet({required this.request, required this.slots});

  @override
  State<_ProposeSheet> createState() => _ProposeSheetState();
}

class _ProposeSheetState extends State<_ProposeSheet> {
  Slot? _pick;
  final _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: GlassSheet(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          const Align(alignment: Alignment.centerLeft, child: IconBox(Icons.event_available_rounded, size: 52)),
          const SizedBox(height: 14),
          Text('Propose a time to ${widget.request.studentName.split(' ').first}',
              style: AppText.title.copyWith(fontSize: 21)),
          const SizedBox(height: 6),
          const Text('The meeting is booked right away and the student gets an alert.', style: AppText.small),
          const SizedBox(height: 16),
          if (widget.slots.isEmpty)
            const InfoBanner(
                kind: BannerKind.info,
                message: 'You have no free slots in the next 14 days. Add office hours, or reply with a note.')
          else ...[
            const SectionLabel('Your next free slots'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.slots.map((s) {
                final sel = _pick?.id == s.id;
                return ChoiceChip(
                  label: Text('${fmtDay(s.start)} · ${fmtTime(s.start)}'),
                  selected: sel,
                  onSelected: (_) => setState(() => _pick = s),
                  labelStyle: TextStyle(fontWeight: FontWeight.w600, color: sel ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).colorScheme.onSurface),
                  selectedColor: Theme.of(context).colorScheme.primaryContainer,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  side: BorderSide(color: sel ? AppColors.primary : AppColors.line),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 16),
          TextField(
            controller: _message,
            maxLength: 200,
            maxLines: 2,
            minLines: 1,
            textCapitalization: TextCapitalization.sentences,
            decoration: fieldDecoration(context, hint: 'Message (optional), e.g. "Bring the hold notice"'),
          ),
          const SizedBox(height: 6),
          PrimaryButton(
            label: _pick == null ? 'Choose a time' : 'Book ${weekdayShort(_pick!.start)} ${fmtTime(_pick!.start)}',
            onPressed: _pick == null ? null : () => Navigator.pop(context, _Answer(_pick, _message.text.trim())),
          ),
        ]),
      ),
    );
  }
}

/// Answer with a short note only, or decline (the note is then optional).
class _ReplySheet extends StatefulWidget {
  final EmergencyRequest request;
  final bool decline;
  const _ReplySheet({required this.request, this.decline = false});

  @override
  State<_ReplySheet> createState() => _ReplySheetState();
}

class _ReplySheetState extends State<_ReplySheet> {
  final _message = TextEditingController();

  @override
  void initState() {
    super.initState();
    _message.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final decline = widget.decline;
    final ok = decline || _message.text.trim().length >= 5;
    final name = widget.request.studentName.split(' ').first;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: GlassSheet(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Align(
              alignment: Alignment.centerLeft,
              child: IconBox(decline ? Icons.block_rounded : Icons.mail_outline_rounded, size: 52)),
          const SizedBox(height: 14),
          Text(decline ? "Decline $name's request?" : 'Reply to $name', style: AppText.title.copyWith(fontSize: 21)),
          const SizedBox(height: 6),
          Text(
              decline
                  ? '$name will be told the request was declined. You can add a short reason.'
                  : 'For example: "Email me the notice, I will lift the hold today."',
              style: AppText.small),
          const SizedBox(height: 16),
          TextField(
            controller: _message,
            autofocus: true,
            maxLength: 300,
            maxLines: 4,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: fieldDecoration(context, hint: decline ? 'Reason (optional)' : 'Your reply (required)'),
          ),
          const SizedBox(height: 6),
          PrimaryButton(
            label: decline ? 'Decline request' : 'Send reply',
            color: decline ? AppColors.bad : AppColors.primary,
            onPressed: ok ? () => Navigator.pop(context, _Answer(null, _message.text.trim(), decline: decline)) : null,
          ),
        ]),
      ),
    );
  }
}
