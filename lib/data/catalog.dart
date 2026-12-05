import 'package:flutter/material.dart';

import '../models/models.dart';
import 'engineering_curriculum.dart';

/// One class meeting: weekday + start/end (minutes from midnight).
class ClassTime {
  final int weekday;
  final int start;
  final int end;
  const ClassTime(this.weekday, this.start, this.end);
}

/// One section of a course: who teaches it and when.
/// [professorId] '' = not known yet; [times] empty = schedule not published.
class Section {
  final String professorId;
  final List<ClassTime> times;
  const Section({this.professorId = '', this.times = const []});

  String get timeLabel {
    if (times.isEmpty) return 'Schedule TBA';
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    String f(int m) => '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
    final dayList = times.map((t) => days[t.weekday - 1]).join('/');
    return '$dayList ${f(times.first.start)}–${f(times.first.end)}';
  }
}

/// A course of the curriculum.
/// [year] = the year it is normally taken (0 = technical elective).
class CatalogCourse {
  final String code;
  final String name;
  final int credits;
  final int year;
  final List<Section> sections;
  const CatalogCourse(this.code, this.name, this.credits, this.year, {this.sections = const [Section()]});

  bool get isElective => year == 0;

  /// The section the student chose (index), or the first one.
  Section section(int? index) =>
      index != null && index >= 0 && index < sections.length ? sections[index] : sections.first;
}

class Major {
  final String id;
  final String name;
  final IconData icon;

  /// Advisors suggested for this major (professor ids).
  final List<String> advisorIds;
  final List<CatalogCourse> courses;
  const Major({required this.id, required this.name, required this.icon, required this.advisorIds, required this.courses});
}

const _mon = DateTime.monday, _tue = DateTime.tuesday, _wed = DateTime.wednesday;
const _thu = DateTime.thursday, _fri = DateTime.friday;

/// Majors, courses and sections. To add a major, add one Major(...) block.
/// Professor ids are the ones in DemoRepository.professors.
class Catalog {
  static const _scheduledMajors = [
    // Bachelor of Engineering - Computer Engineering (curriculum starting 202310, 5 years).
    Major(
      id: 'computer-engineering',
      name: 'Computer Engineering',
      icon: Icons.memory_rounded,
      advisorIds: ['joseph'],
      courses: [
        // ---------------------------------------------------------- Year 1
        CatalogCourse('GIN221', 'Introduction to Programming', 3, 1, sections: [
          Section(professorId: 'pascal', times: [ClassTime(_tue, 750, 825), ClassTime(_thu, 750, 825)]),
          Section(professorId: 'jennifer', times: [ClassTime(_mon, 480, 555), ClassTime(_fri, 480, 555)]),
          Section(professorId: 'ziad', times: [ClassTime(_tue, 840, 915), ClassTime(_thu, 840, 915)]),
        ]),
        CatalogCourse('GIN231', 'Data Structures and Algorithms', 3, 1, sections: [
          Section(professorId: 'diala', times: [ClassTime(_tue, 570, 645), ClassTime(_thu, 570, 645)]),
        ]),
        CatalogCourse('GIN311', 'Elements of Discrete Mathematics', 2, 1, sections: [
          Section(professorId: 'diala', times: [ClassTime(_tue, 750, 800), ClassTime(_thu, 750, 800)]),
        ]),
        // ---------------------------------------------------------- Year 2
        CatalogCourse('GIN300', 'Database Systems', 3, 2, sections: [
          Section(professorId: 'diala', times: [ClassTime(_tue, 660, 735), ClassTime(_thu, 660, 735)]),
        ]),
        CatalogCourse('GIN371', 'Database Lab', 1, 2, sections: [
          Section(professorId: 'rawad', times: [ClassTime(_tue, 930, 1030)]),
          Section(professorId: 'rawad', times: [ClassTime(_wed, 1020, 1120)]),
        ]),
        CatalogCourse('GIN321', 'Algorithmics', 3, 2),
        CatalogCourse('GIN314', 'Object Oriented Design', 3, 2),
        CatalogCourse('GIN421', 'Operating Systems', 3, 2),
        // ---------------------------------------------------------- Year 3
        CatalogCourse('GIN446', 'Web Programming', 3, 3),
        CatalogCourse('GIN450', 'Advanced Computer Architecture', 3, 3, sections: [Section(professorId: 'charbel')]),
        CatalogCourse('GIN425', 'Software Engineering Design', 3, 3),
        CatalogCourse('GIN480', 'Internship I', 1, 3),
        // ---------------------------------------------------------- Year 4
        CatalogCourse('GIN400', 'Advanced Database Systems', 3, 4, sections: [
          Section(professorId: 'joseph', times: [ClassTime(_tue, 930, 1005)]),
        ]),
        CatalogCourse('GIN401', 'Advanced Database Lab', 1, 4, sections: [
          Section(professorId: 'bruno', times: [ClassTime(_wed, 1020, 1120)]),
        ]),
        CatalogCourse('GIN527', 'Distributed Systems', 3, 4),
        // ---------------------------------------------------------- Year 5
        CatalogCourse('GIN581', 'Internship II', 1, 5),
        CatalogCourse('GIN596', 'Final Project I', 1, 5),
        CatalogCourse('GIN597', 'Final Project II', 3, 5),
        // ---------------------------------------------- Technical electives
        CatalogCourse('GIN525', 'Computer Network Security', 3, 0),
        CatalogCourse('GIN526', 'Planning and Configuration of Computer Networks', 3, 0),
        CatalogCourse('GIN528', 'Mobile Devices Programming', 2, 0, sections: [
          Section(professorId: 'charbel', times: [ClassTime(_tue, 570, 645), ClassTime(_thu, 570, 645)]),
        ]),
        CatalogCourse('GIN515', 'Deep Learning', 3, 0),
        CatalogCourse('GIN456', 'Human-Robot Interaction: Design Principles and Methods', 3, 0, sections: [
          Section(professorId: 'saad', times: [ClassTime(_fri, 480, 555)]),
        ]),
        CatalogCourse('GEL521', 'Machine Learning Control', 2, 0, sections: [Section(professorId: 'hayssam')]),
      ],
    ),
  ];

  // Curriculum entries supply academic metadata; existing sections retain their IDs and times.
  static final List<Major> majors = [
    for (final entry in engineeringMajorNames.entries)
      Major(id: entry.key, name: entry.value,
        icon: entry.key == 'computer-engineering' ? Icons.memory_rounded : Icons.school_outlined,
        advisorIds: entry.key == 'computer-engineering' ? _scheduledMajors.first.advisorIds : const [],
        courses: [
          for (final c in curriculumFor(entry.key))
            if (!(c['code'] as String).startsWith('APPROVED'))
              CatalogCourse(c['code'] as String, c['name'] as String, c['credits'] as int,
                isCurriculumElective(c) ? 0 : (c['term'] == 0 ? -1 : ((c['term'] as int)+2)~/3),
                sections: entry.key == 'computer-engineering' ? (_scheduledMajors.first.courses.where((x)=>x.code==c['code']).firstOrNull?.sections ?? const [Section()]) : const [Section()]),
        ]),
  ];

  static const years = [1, 2, 3, 4, 5];

  static Major? major(String id) => majors.where((m) => m.id == id).firstOrNull;

  static CatalogCourse? course(String majorId, String code) =>
      major(majorId)?.courses.where((c) => c.code == code).firstOrNull;

  /// The weekly timetable for the chosen courses and sections (class-clash warning).
  static List<ClassSession> timetableFor(String majorId, List<String> courseCodes, Map<String, int> sections) {
    final m = major(majorId);
    if (m == null) return const [];
    return [
      for (final c in m.courses)
        if (courseCodes.contains(c.code))
          for (final t in c.section(sections[c.code]).times) ClassSession(c.code, t.weekday, t.start, t.end)
    ];
  }

  /// Professor ids of the student's own sections (FR-04).
  static Set<String> professorsOf(Student s) {
    final ids = <String>{};
    for (final code in s.courses) {
      final c = course(s.major, code);
      if (c == null) continue;
      final id = c.section(s.sections[code]).professorId;
      if (id.isNotEmpty) ids.add(id);
    }
    return ids;
  }
}
