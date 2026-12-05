import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/glass.dart';
import '../../widgets/photo_view.dart';
import 'booking_flow.dart';
import 'success_screen.dart';

/// 06 · Step 4 - review & confirm (FR-06).
/// Lecture 2: reasonableness check (class clash warning), allow
/// reconsideration (edit), and a dialog - not a dead end - on conflicts.
class ReviewScreen extends StatefulWidget {
  final BookingDraft draft;
  const ReviewScreen({super.key, required this.draft});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  late final TextEditingController _note = TextEditingController(text: widget.draft.note);
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  /// FR-06: take or choose a photo. It is shrunk so it fits in the booking.
  Future<void> _pickPhoto(ImageSource source) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await ImagePicker().pickImage(source: source, maxWidth: 1000, maxHeight: 1000, imageQuality: 60);
      if (file == null) return; // cancelled
      final bytes = await file.readAsBytes();
      if (bytes.length > 600 * 1024) {
        messenger.showSnackBar(const SnackBar(content: Text('This photo is too large. Please choose another one.')));
        return;
      }
      if (!mounted) return;
      setState(() {
        widget.draft
          ..photo = base64Encode(bytes)
          ..attachment = file.name;
      });
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not open the camera or gallery.')));
    }
  }

  void _choosePhotoSource() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take a photo'),
            onTap: () {
              Navigator.pop(sheet);
              _pickPhoto(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from gallery'),
            onTap: () {
              Navigator.pop(sheet);
              _pickPhoto(ImageSource.gallery);
            },
          ),
        ]),
      ),
    );
  }

  Future<void> _confirm() async {
    final state = AppScope.read(context);
    final d = widget.draft..note = _note.text.trim();
    setState(() => _saving = true);
    try {
      final booking = await state.book(
          slot: d.slot!, topic: d.topic!, type: d.type, note: d.note, attachment: d.attachment, photo: d.photo);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => SuccessScreen(booking: booking)),
        (route) => route.isFirst,
      );
    } on SlotTakenException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      final choice = await showModalBottomSheet<_ConflictChoice>(
        context: context,
        isScrollControlled: true,
        isDismissible: false,
        backgroundColor: Colors.transparent,
        barrierColor: const Color(0x47141C3C),
        builder: (_) => _ConflictSheet(takenSlot: d.slot!, alternatives: e.alternatives),
      );
      if (!mounted || choice == null) return;
      if (choice.slot != null) {
        setState(() => d.slot = choice.slot);
        await _confirm();
      } else {
        Navigator.pop(context); // back to the time picker, with the refreshed list
      }
    } on BookingRuleException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final d = widget.draft;
    final slot = d.slot!;
    final clash = state.classClash(slot);

    Widget row(IconData icon, String label, String value, {VoidCallback? onEdit}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(children: [
            Icon(icon, size: 20, color: AppColors.muted),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(value,
                  textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
            ),
            if (onEdit != null)
              InkWell(
                onTap: onEdit,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text('Edit',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ),
          ]),
        );

    return StepScaffold(
      appBarTitle: appBarTitleFor(d),
      step: 4,
      stepLabel: 'Review',
      title: 'Review & confirm',
      helpText:
          'Check the details, then confirm. Your topic, note and photo are shared only with this professor. You can cancel for free up to 2 hours before the meeting.',
      bottom: PrimaryButton(
        label: 'Confirm booking',
        icon: Icons.check_rounded,
        loading: _saving,
        onPressed: _confirm,
      ),
      children: [
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Column(children: [
            row(Icons.person_outline_rounded, d.type == BookingType.advising ? 'Advisor' : 'Professor', d.professor!.name),
            const Divider(height: 1, color: AppColors.line),
            row(Icons.calendar_today_outlined, 'When', '${fmtDay(slot.start)} · ${fmtTime(slot.start)}',
                onEdit: () => Navigator.pop(context)),
            const Divider(height: 1, color: AppColors.line),
            row(Icons.place_outlined, 'Where', d.professor!.office),
            const Divider(height: 1, color: AppColors.line),
            row(d.topic!.icon, 'Topic', d.topic!.title),
          ]),
        ),
        const SizedBox(height: 12),
        if (clash != null) ...[
          InfoBanner(
            kind: BannerKind.warn,
            title: 'Heads up:',
            message:
                'you have ${clash.course} class ${clash.timeLabel} that day. Book anyway or pick another time.',
          ),
          const SizedBox(height: 14),
        ],
        Text.rich(
          TextSpan(children: [
            const TextSpan(text: 'Note ', style: TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(
                text: d.topic!.isOther ? '· please describe your problem' : '· optional',
                style: const TextStyle()),
          ]),
          style: const TextStyle(fontSize: 13.5),
        ),
        const SizedBox(height: 7),
        TextField(
          controller: _note,
          maxLength: 300,
          minLines: 2,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          decoration: fieldDecoration(context, hint: 'Anything the professor should know before you meet?'),
        ),
        const SizedBox(height: 6),
        const Text.rich(
          TextSpan(children: [
            TextSpan(text: 'Photo ', style: TextStyle(fontWeight: FontWeight.w600)),
            TextSpan(text: '· optional', style: TextStyle()),
          ]),
          style: TextStyle(fontSize: 13.5),
        ),
        const SizedBox(height: 7),
        if (d.photo == null)
          GlassCard(
            onTap: _choosePhotoSource,
            child: const Row(children: [
              IconBox(Icons.add_photo_alternate_outlined, size: 38),
              SizedBox(width: 12),
              Expanded(child: Text('Attach a photo (e.g. a hold notice)', style: TextStyle(fontWeight: FontWeight.w500))),
            ]),
          )
        else
          GlassCard(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              PhotoView(d.photo!, height: 150),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(d.attachment ?? 'photo.jpg',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('${(d.photo!.length * 3 / 4 / 1024).round()} KB', style: AppText.small),
                  ]),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    d.photo = null;
                    d.attachment = null;
                  }),
                  child: const Text('Remove', style: TextStyle(color: AppColors.bad, fontWeight: FontWeight.w600)),
                ),
              ]),
            ]),
          ),
      ],
    );
  }
}

class _ConflictChoice {
  final Slot? slot;
  const _ConflictChoice(this.slot);
}

/// 07 · "This slot was just taken" (FR-07).
class _ConflictSheet extends StatefulWidget {
  final Slot takenSlot;
  final List<Slot> alternatives;
  const _ConflictSheet({required this.takenSlot, required this.alternatives});

  @override
  State<_ConflictSheet> createState() => _ConflictSheetState();
}

class _ConflictSheetState extends State<_ConflictSheet> {
  late Slot? _pick = widget.alternatives.isEmpty ? null : widget.alternatives.first;

  @override
  Widget build(BuildContext context) {
    return GlassSheet(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        const Align(
            alignment: Alignment.centerLeft,
            child: IconBox(Icons.refresh_rounded, bg: AppColors.warnSoft, fg: AppColors.warn, size: 58)),
        const SizedBox(height: 16),
        Text('This slot was just taken', style: AppText.title.copyWith(fontSize: 22)),
        const SizedBox(height: 6),
        Text.rich(
          TextSpan(children: [
            const TextSpan(text: 'Another student booked '),
            TextSpan(
                text: '${weekdayShort(widget.takenSlot.start)} ${fmtTime(widget.takenSlot.start)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            const TextSpan(text: ' a few seconds ago. Your note and topic are kept.'),
          ]),
          style: AppText.body,
        ),
        const SizedBox(height: 18),
        if (widget.alternatives.isEmpty)
          const InfoBanner(kind: BannerKind.info, message: 'No other free times in the next 14 days.')
        else ...[
          const SectionLabel('Still free'),
          Row(
            children: widget.alternatives.map((s) {
              final sel = _pick?.id == s.id;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Semantics(
                    selected: sel,
                    button: true,
                    child: GestureDetector(
                      onTap: () => setState(() => _pick = s),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: sel ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: sel ? AppColors.primary : AppColors.line, width: sel ? 1.5 : 1),
                        ),
                        child: Text('${weekdayShort(s.start)} ${fmtTime(s.start)}',
                            style: TextStyle(
                                fontWeight: FontWeight.w600, color: sel ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).colorScheme.onSurface)),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 18),
        if (_pick != null)
          PrimaryButton(
            label: 'Book ${weekdayShort(_pick!.start)} ${fmtTime(_pick!.start)} instead',
            onPressed: () => Navigator.pop(context, _ConflictChoice(_pick)),
          ),
        const SizedBox(height: 6),
        TextButton(
          onPressed: () => Navigator.pop(context, const _ConflictChoice(null)),
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: const Text('See all times',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
        ),
      ]),
    );
  }
}
