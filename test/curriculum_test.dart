import 'package:flutter_test/flutter_test.dart';
import 'package:adviseme/data/catalog.dart';
import 'package:adviseme/data/engineering_curriculum.dart';

void main() {
  test('Six majors have unique catalog codes and 146-credit targets', () {
    expect(Catalog.majors.length, 6);
    for (final major in Catalog.majors) {
      final rows = curriculumFor(major.id);
      expect(rows, isNotEmpty);
      expect(rows.map((c)=>c['code']).toSet().length, rows.length);
      expect(curriculumGoals(major.id).values.fold<int>(0,(a,b)=>a+b),146);
    }
  });
  test('New majors do not invent class times', () {
    for (final major in Catalog.majors.where((m)=>m.id!='computer-engineering')) {
      expect(major.courses.every((c)=>c.sections.every((s)=>s.times.isEmpty && s.professorId.isEmpty)),isTrue);
    }
  });
}
