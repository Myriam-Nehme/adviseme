import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../utils/text_match.dart';
import '../../widgets/glass.dart';
import 'advisor_screen.dart';
import 'booking_flow.dart';

/// 03 · Step 1 - "What do you need help with?" (FR-03)
/// Lecture 2: self-correct typos, tap instead of type, context-sensitive help.
class TopicScreen extends StatefulWidget {
  final BookingDraft draft;
  const TopicScreen({super.key, required this.draft});

  @override
  State<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends State<TopicScreen> {
  final _search = TextEditingController();
  Topic? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.draft.topic;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _matches(Topic t, String q) =>
      t.title.toLowerCase().contains(q) || t.keywords.any((k) => k.contains(q));

  void _continue() {
    final draft = widget.draft..topic = _selected;
    final next = draft.professor == null ? AdvisorScreen(draft: draft) : screenForProfessor(context, draft);
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final topics = state.topicsFor(widget.draft.type);
    final q = _search.text.trim().toLowerCase();

    String? correctedTo;
    List<Topic> results;
    if (q.isEmpty) {
      results = topics.where((t) => !t.isOther).take(2).toList();
    } else {
      results = topics.where((t) => _matches(t, q)).toList();
      if (results.isEmpty) {
        final vocab = <String>{for (final t in topics) ...t.keywords, for (final t in topics) ...t.title.toLowerCase().split(' ')};
        correctedTo = bestCorrection(q, vocab);
        if (correctedTo != null) results = topics.where((t) => _matches(t, correctedTo!)).toList();
      }
    }
    final String? correction = correctedTo;
    final noMatch = q.isNotEmpty && results.isEmpty;
    final other = topics.firstWhere((t) => t.isOther);

    Widget topicCard(Topic t) {
      final selected = _selected?.id == t.id;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Semantics(
          selected: selected,
          child: GlassCard(
            onTap: () => setState(() => _selected = t),
            tint: selected ? const Color(0xF2F7F9FF) : null,
            borderColor: selected ? AppColors.primary : null,
            borderWidth: selected ? 1.5 : 1,
            padding: const EdgeInsets.all(13),
            child: Row(children: [
              IconBox(t.icon,
                  bg: t.id.endsWith('hold') ? AppColors.badSoft : AppColors.primarySoft,
                  fg: t.id.endsWith('hold') ? AppColors.bad : AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.title, style: AppText.bodyStrong),
                  const SizedBox(height: 2),
                  Text(t.subtitle, style: AppText.small),
                ]),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 150),
                opacity: selected ? 1 : 0,
                child: const CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.check_rounded, size: 15, color: Colors.white),
                ),
              ),
            ]),
          ),
        ),
      );
    }

    return StepScaffold(
      appBarTitle: appBarTitleFor(widget.draft),
      step: 1,
      stepLabel: 'Topic',
      title: 'What do you need\nhelp with?',
      helpText:
          'Pick the topic closest to your problem. It routes you to the right person and tells the professor why you are coming, so the meeting is short and useful. If nothing fits, choose "Other" and explain in the note.',
      bottom: Column(mainAxisSize: MainAxisSize.min, children: [
        if (_selected == null)
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Choose a topic to continue', style: AppText.small),
          ),
        PrimaryButton(label: 'Continue', onPressed: _selected == null ? null : _continue),
      ]),
      children: [
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: fieldDecoration(context, 
            icon: Icons.search_rounded,
            hint: 'Search, e.g. "hold" or "exam"',
            suffix: q.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                    onPressed: () => setState(_search.clear),
                  ),
          ),
        ),
        const SizedBox(height: 10),
        if (correction != null)
          Semantics(
            liveRegion: true,
            child: Row(children: [
              const Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              const Text('Showing results for ', style: TextStyle(fontSize: 13)),
              Text(correction,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            ]),
          ),
        const SizedBox(height: 12),
        if (noMatch) ...[
          const InfoBanner(kind: BannerKind.info, message: 'No match - choose Other and describe it in your note.'),
          const SizedBox(height: 10),
          topicCard(other),
        ] else ...[
          SectionLabel(q.isEmpty ? 'Most common' : '${results.length} result${results.length == 1 ? '' : 's'}'),
          ...results.map(topicCard),
        ],
        const SizedBox(height: 10),
        const SectionLabel('Or tap a topic'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: topics.map((t) {
            final selected = _selected?.id == t.id;
            return ChoiceChip(
              label: Text(t.isOther ? '+ Other' : t.title),
              selected: selected,
              showCheckmark: true,
              onSelected: (_) => setState(() => _selected = t),
              labelStyle: TextStyle(
                  fontWeight: FontWeight.w500, color: selected ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).colorScheme.onSurface, fontSize: 13.5),
              backgroundColor: Theme.of(context).colorScheme.surface,
              selectedColor: Theme.of(context).colorScheme.primaryContainer,
              side: BorderSide(color: selected ? AppColors.primary : AppColors.line),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              materialTapTargetSize: MaterialTapTargetSize.padded,
            );
          }).toList(),
        ),
      ],
    );
  }
}
