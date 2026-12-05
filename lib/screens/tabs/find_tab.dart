import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/glass.dart';
import '../../widgets/professor_status.dart';
import '../booking/booking_flow.dart';
import '../shell_screen.dart';

/// Find a professor: search everyone the student can book.
class FindTab extends StatefulWidget {
  const FindTab({super.key});

  @override
  State<FindTab> createState() => _FindTabState();
}

class _FindTabState extends State<FindTab> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final student = state.student!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final q = _query.text.trim().toLowerCase();
    final bookable = <Professor>{state.myAdvisor, ...state.otherAdvisors, ...state.myCourseProfessors}.toList();
    final results = bookable
        .where((p) =>
            q.isEmpty ||
            p.name.toLowerCase().contains(q) ||
            p.title.toLowerCase().contains(q) ||
            p.courses.any((c) => c.toLowerCase().contains(q)))
        .toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20 + tabLeftPadding(context), 16, 20, tabBottomPadding(context)),
        children: [
          Text('Find a professor', style: AppText.title.copyWith(color: dark ? Colors.white : AppColors.ink)),
          const SizedBox(height: 16),
          TextField(
            controller: _query,
            onChanged: (_) => setState(() {}),
            textInputAction: TextInputAction.search,
            decoration: fieldDecoration(context, 
              icon: Icons.search_rounded,
              hint: 'Name or course code (e.g. GIN528)',
              suffix: q.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                      onPressed: () => setState(_query.clear),
                    ),
            ),
          ),
          const SizedBox(height: 18),
          if (results.isEmpty)
            const InfoBanner(kind: BannerKind.info, message: 'No professor matches. Try a course code like GIN528.')
          else
            ...results.map((p) {
              final isAdvisor = p.isAdvisor;
              final caption = p.id == student.advisorId
                  ? 'Your advisor · ${p.courses.join(', ')}'
                  : isAdvisor
                      ? 'Department advisor'
                      : '${p.courses.join(', ')} · ${p.title}';
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  onTap: () => startBooking(context,
                      type: isAdvisor ? BookingType.advising : BookingType.officeHours, professor: p),
                  child: Row(children: [
                    Avatar(initials: p.initials, color: p.color),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.name, style: AppText.bodyStrong),
                        Text(caption, style: AppText.small),
                        const SizedBox(height: 6),
                        ProfessorStatusTag(professor: p),
                      ]),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
                  ]),
                ),
              );
            }),
        ],
      ),
    );
  }
}
