import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/engineering_curriculum.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/glass.dart';
import 'features/course_history.dart';
import 'sign_in_screen.dart';

/// "Set up your profile": major, year, courses and advisor.
/// Shown once after a new student signs in, and from Profile > Edit my courses.
/// With this, each student only sees their own professors (FR-04) and advisor (FR-17).
class SetupScreen extends StatefulWidget {
  final bool editing;
  const SetupScreen({super.key, this.editing = false});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late String _majorId;
  int _year = 0;
  final Set<String> _courses = {};
  final Map<String, int> _sections = {}; // course code -> chosen section
  String? _advisorId;
  String _courseQuery = '';
  bool _saving = false;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final s = AppScope.read(context).student!;
    _majorId = Catalog.major(s.major)?.id ?? Catalog.majors.first.id;
    _year = s.year;
    if (s.isSetUp) {
      _courses.addAll(s.courses);
      _sections.addAll(s.sections);
      _advisorId = s.advisorId;
    } else {
      _advisorId = Catalog.major(_majorId)!.advisorIds.firstOrNull;
    }
  }

  Major get _major => Catalog.major(_majorId)!;

  bool get _canSave => _year > 0 && _courses.isNotEmpty && _advisorId != null;

  /// Two chosen courses that meet at the same time, if any.
  String? get _clash {
    final picked = _major.courses.where((c) => _courses.contains(c.code)).toList();
    for (var i = 0; i < picked.length; i++) {
      for (var j = i + 1; j < picked.length; j++) {
        for (final a in picked[i].section(_sections[picked[i].code]).times) {
          for (final b in picked[j].section(_sections[picked[j].code]).times) {
            if (a.weekday == b.weekday && a.start < b.end && b.start < a.end) {
              return '${picked[i].code} and ${picked[j].code} meet at the same time.';
            }
          }
        }
      }
    }
    return null;
  }

  Future<void> _save() async {
    final state = AppScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final codes = _major.courses.where((c) => _courses.contains(c.code)).map((c) => c.code).toList();
      await state.saveProfile(
        major: _majorId,
        year: _year,
        courses: codes,
        sections: {for (final c in codes) c: _sections[c] ?? 0},
        advisorId: _advisorId!,
      );
      if (!mounted) return;
      if (widget.editing) {
        Navigator.pop(context);
        messenger.showSnackBar(const SnackBar(content: Text('Your courses and advisor were saved.')));
      } else {
        Navigator.of(context).pushReplacement(MaterialPageRoute<void>(builder: (_) => const CourseHistoryGate()));
      }
    } on BookingRuleException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _signOut() {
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
    final student = state.student;
    if (student == null) return const SizedBox.shrink();

    String profName(String id) => state.professors.where((p) => p.id == id).firstOrNull?.shortName ?? '';

    // advisors: the major's suggested ones first, then every other advisor
    final advisors = [
      ...state.professors.where((p) => p.isAdvisor && _major.advisorIds.contains(p.id)),
      ...state.professors.where((p) => p.isAdvisor && !_major.advisorIds.contains(p.id)),
    ];

    Widget selectCard({required bool selected, required VoidCallback onTap, required Widget child}) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: GlassCard(
            onTap: onTap,
            borderColor: selected ? AppColors.primary : null,
            borderWidth: selected ? 1.5 : 1.0,
            child: child,
          ),
        );

    void toggle(String code) => setState(() => _courses.contains(code) ? _courses.remove(code) : _courses.add(code));

    bool matches(CatalogCourse c) => '${c.code} ${c.name}'.toLowerCase().contains(_courseQuery.trim().toLowerCase());
    Map<String, dynamic>? metadata(CatalogCourse c) => curriculumFor(_majorId).where((e) => e['code'] == c.code).firstOrNull;
    bool faculty(CatalogCourse c) => (metadata(c)?['category'] as String? ?? '').startsWith('Faculty elective');
    Widget courseCard(CatalogCourse c) {
      final m = metadata(c);
      final picked = _courses.contains(c.code);
      final sec = c.section(_sections[c.code]);
      final prof = profName(sec.professorId);
      final many = c.sections.length > 1;
      return selectCard(
        selected: picked,
        onTap: () => toggle(c.code),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Checkbox(value: picked, onChanged: (_) => toggle(c.code)),
            const SizedBox(width: 4),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${c.code} · ${c.name}', style: AppText.bodyStrong),
                Text(
                  many && !picked
                      ? '${c.credits} cr · ${c.sections.length} sections'
                      : '${c.credits} cr · ${sec.timeLabel}${prof.isEmpty ? '' : ' · $prof'}',
                  style: AppText.small,
                ),
              ]),
            ),
          ]),
          if (m != null)
            Padding(padding: const EdgeInsets.only(left: 48, top: 4), child: Text(
              'Passing: ${m['passing']} · Prerequisites: ${(m['pre'] as List).isEmpty ? 'None' : (m['pre'] as List).join(', ')} · Corequisites: ${(m['co'] as List).isEmpty ? 'None' : (m['co'] as List).join(', ')}', style: AppText.small)),
          // several sections: the student picks theirs
          if (many && picked) ...[
            const SizedBox(height: 8),
            const Text('Choose your section', style: AppText.step),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < c.sections.length; i++)
                ChoiceChip(
                  label: Text('${c.sections[i].timeLabel} · ${profName(c.sections[i].professorId)}'),
                  selected: (_sections[c.code] ?? 0) == i,
                  onSelected: (_) => setState(() => _sections[c.code] = i),
                  labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: (_sections[c.code] ?? 0) == i ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).colorScheme.onSurface),
                  selectedColor: Theme.of(context).colorScheme.primaryContainer,
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  side: BorderSide(color: (_sections[c.code] ?? 0) == i ? AppColors.primary : AppColors.line),
                ),
            ]),
          ],
        ]),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(children: [
                if (widget.editing)
                  GlassIconButton(
                      icon: Icons.chevron_left_rounded, tooltip: 'Back', onPressed: () => Navigator.maybePop(context))
                else
                  const SizedBox(width: 48),
                Expanded(
                  child: Text(widget.editing ? 'Edit my courses' : 'Welcome, ${student.firstName}',
                      textAlign: TextAlign.center, style: AppText.h2),
                ),
                const SizedBox(width: 48),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                children: [
                  Text(widget.editing ? 'Your semester' : 'Set up your profile', style: AppText.title),
                  const SizedBox(height: 6),
                  const Text(
                    'So AdviseMe only shows your professors, your advisor and your class times.',
                    style: AppText.small,
                  ),
                  const SizedBox(height: 18),

                  // 1. Major
                  const SectionLabel('1 · Major'),
                  for (final m in Catalog.majors.where((m) => !widget.editing || m.id == _majorId))
                    selectCard(
                      selected: m.id == _majorId,
                      onTap: () => setState(() {
                        if (m.id == _majorId) return;
                        _majorId = m.id;
                        _courses.clear();
                        _sections.clear();
                        _advisorId = m.advisorIds.firstOrNull;
                      }),
                      child: Row(children: [
                        IconBox(m.icon, size: 40),
                        const SizedBox(width: 12),
                        Expanded(child: Text(m.name, style: AppText.bodyStrong)),
                        if (m.id == _majorId) const Icon(Icons.check_circle_rounded, color: AppColors.primary),
                      ]),
                    ),
                  const SizedBox(height: 8),

                  // 2. Year
                  const SectionLabel('2 · Year'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final y in Catalog.years)
                        ChoiceChip(
                          label: Text('Year $y'),
                          selected: y == _year,
                          onSelected: (_) => setState(() => _year = y),
                          labelStyle: TextStyle(
                              fontWeight: FontWeight.w600, color: y == _year ? Theme.of(context).colorScheme.onPrimaryContainer : Theme.of(context).colorScheme.onSurface),
                          selectedColor: Theme.of(context).colorScheme.primaryContainer,
                          backgroundColor: Theme.of(context).colorScheme.surface,
                          side: BorderSide(color: y == _year ? AppColors.primary : AppColors.line),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // 3. Courses
                  const SectionLabel('3 · My courses this semester'),
                  TextField(onChanged: (v) => setState(() => _courseQuery = v), decoration: fieldDecoration(context, hint: 'Search course code or name', icon: Icons.search)),
                  const SizedBox(height: 8),
                  Text('${_courses.length} selected', style: AppText.small),
                  const SizedBox(height: 8),
                  if (_year == 0 && _courseQuery.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: InfoBanner(kind: BannerKind.info, message: 'Choose your year above to see its courses first.'),
                    )
                  else ...[
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text('Year $_year and courses without a term assignment', style: AppText.step),
                    ),
                    for (final c in _major.courses.where((c) => !c.isElective && (c.year == _year || c.year == -1 || _courseQuery.isNotEmpty) && matches(c))) courseCard(c),
                  ],
                  const Padding(
                    padding: EdgeInsets.only(top: 4, bottom: 8),
                    child: Text('Technical electives', style: AppText.step),
                  ),
                  for (final c in _major.courses.where((c) => c.isElective && !faculty(c) && matches(c))) courseCard(c),
                  const SectionLabel('Faculty electives'),
                  for (final c in _major.courses.where((c) => faculty(c) && matches(c))) courseCard(c),
                  Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      childrenPadding: EdgeInsets.zero,
                      initiallyExpanded: _major.courses
                          .any((c) => !c.isElective && c.year != _year && c.year != -1 && _courses.contains(c.code)),
                      title: const Text('Courses from other years', style: AppText.step),
                      subtitle: const Text('For courses you are retaking or taking early', style: AppText.small),
                      children: [
                        for (final c in _major.courses.where((c) => !c.isElective && c.year != _year && c.year != -1 && _courseQuery.isEmpty && matches(c))) courseCard(c),
                      ],
                    ),
                  ),
                  if (_clash != null) ...[
                    InfoBanner(kind: BannerKind.warn, message: '${_clash!} Check your sections.'),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 8),

                  // 4. Advisor
                  const SectionLabel('4 · My advisor'),
                  if (advisors.isEmpty)
                    const InfoBanner(kind: BannerKind.info, message: 'Advisors are loading. Check your connection.')
                  else
                    for (final p in advisors)
                      selectCard(
                        selected: p.id == _advisorId,
                        onTap: () => setState(() => _advisorId = p.id),
                        child: Row(children: [
                          Avatar(initials: p.initials, color: p.color),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(p.name, style: AppText.bodyStrong),
                              Text(_major.advisorIds.contains(p.id) ? 'Advisor for ${_major.name}' : p.office,
                                  style: AppText.small),
                            ]),
                          ),
                          if (p.id == _advisorId) const Icon(Icons.check_circle_rounded, color: AppColors.primary),
                        ]),
                      ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (!_canSave)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      _year == 0
                          ? 'Choose your year to continue.'
                          : _courses.isEmpty
                              ? 'Tick at least one course to continue.'
                              : 'Choose your advisor to continue.',
                      style: AppText.small,
                      textAlign: TextAlign.center,
                    ),
                  ),
                PrimaryButton(
                  label: widget.editing ? 'Save changes' : 'Save and continue',
                  loading: _saving,
                  onPressed: _canSave ? _save : null,
                ),
                if (!widget.editing)
                  TextButton(
                    onPressed: _signOut,
                    child: const Text('Not you? Sign out', style: TextStyle()),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
