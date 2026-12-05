import 'additional_curricula.dart';

// Source: Computer Engineering Curriculum - Starting 202310 5y.pdf, pages 1–3.
const engineeringCurriculum = <Map<String, dynamic>>[
  {
    "code": "ENG240",
    "name": "English Communication",
    "credits": 3,
    "category": "General education",
    "term": 1,
    "pre": [],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GEAD",
    "name": "Artistic Discovery and Education",
    "credits": 3,
    "category": "General education",
    "term": 9,
    "pre": [],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GERE",
    "name": "Intercultural and Religious fluency",
    "credits": 3,
    "category": "General education",
    "term": 3,
    "pre": [],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GEHS",
    "name": "Lebanese History and Legacy",
    "credits": 3,
    "category": "General education",
    "term": 3,
    "pre": [],
    "co": [],
    "passing": "60"
  },
  {
    "code": "ECO350",
    "name": "Engineering Economics",
    "credits": 3,
    "category": "General education",
    "term": 8,
    "pre": [],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GEN410",
    "name": "Engineering Projects Management",
    "credits": 2,
    "category": "General education",
    "term": 10,
    "pre": [
      "GEN350"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GEN303",
    "name": "Innovation&Entrep.for Engineer",
    "credits": 2,
    "category": "General education",
    "term": 10,
    "pre": [
      "GIN480"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GEN301",
    "name": "Law for Engineers",
    "credits": 2,
    "category": "General education",
    "term": 6,
    "pre": [
      "Language"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GEN302",
    "name": "Engineering Ethics",
    "credits": 1,
    "category": "General education",
    "term": 6,
    "pre": [
      "Language"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "CHM212",
    "name": "General Chemistry",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 1,
    "pre": [],
    "co": [],
    "passing": "60"
  },
  {
    "code": "CHM270",
    "name": "General Chemistry Lab",
    "credits": 1,
    "category": "Mathematics and sciences",
    "term": 1,
    "pre": [],
    "co": [
      "CHM212"
    ],
    "passing": "60"
  },
  {
    "code": "GEN250",
    "name": "Modern Physics",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 8,
    "pre": [
      "MAT220"
    ],
    "co": [
      "GEN270"
    ],
    "passing": "60"
  },
  {
    "code": "GEN270",
    "name": "Physics Lab",
    "credits": 1,
    "category": "Mathematics and sciences",
    "term": 8,
    "pre": [],
    "co": [
      "GEN250"
    ],
    "passing": "60"
  },
  {
    "code": "GEN350",
    "name": "Mathematics for Engineers",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 5,
    "pre": [
      "MAT220",
      "MAT310",
      "MAT313"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GEN428",
    "name": "Numerical Analysis",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 7,
    "pre": [
      "MAT220",
      "MAT310",
      "GIN221",
      "STA320"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "MAT202",
    "name": "Elements of Mathematical Structures",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 1,
    "pre": [],
    "co": [],
    "passing": "60"
  },
  {
    "code": "MAT213",
    "name": "Single Variable Calculus",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 1,
    "pre": [],
    "co": [],
    "passing": "60"
  },
  {
    "code": "MAT220",
    "name": "Differential Equations",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 2,
    "pre": [
      "MAT213"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "MAT310",
    "name": "Linear Algebra",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 2,
    "pre": [
      "MAT202"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "MAT313",
    "name": "Multivariable Calculus",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 4,
    "pre": [
      "MAT213"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "STA320",
    "name": "Probability and Statistics",
    "credits": 3,
    "category": "Mathematics and sciences",
    "term": 5,
    "pre": [
      "MAT213"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GEL211",
    "name": "Electric Circuits",
    "credits": 3,
    "category": "Engineering core",
    "term": 2,
    "pre": [
      "MAT220(Y)"
    ],
    "co": [
      "GEL271"
    ],
    "passing": "60"
  },
  {
    "code": "GEL271",
    "name": "Electric Circuits Lab",
    "credits": 1,
    "category": "Engineering core",
    "term": 2,
    "pre": [],
    "co": [
      "GEL211"
    ],
    "passing": "60"
  },
  {
    "code": "GEL311",
    "name": "Logic Design",
    "credits": 3,
    "category": "Engineering core",
    "term": 4,
    "pre": [
      "GIN221"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GEL313",
    "name": "Electronics",
    "credits": 3,
    "category": "Engineering core",
    "term": 4,
    "pre": [
      "GEL211"
    ],
    "co": [
      "GEL371"
    ],
    "passing": "70"
  },
  {
    "code": "GEL314",
    "name": "Digital Electronics",
    "credits": 2,
    "category": "Engineering core",
    "term": 5,
    "pre": [
      "GEL311"
    ],
    "co": [
      "GEL372"
    ],
    "passing": "70"
  },
  {
    "code": "GEL371",
    "name": "Electronics Lab",
    "credits": 1,
    "category": "Engineering core",
    "term": 4,
    "pre": [
      "GEL271"
    ],
    "co": [
      "GEL313"
    ],
    "passing": "70"
  },
  {
    "code": "GEL372",
    "name": "Digital Circuits Lab",
    "credits": 1,
    "category": "Engineering core",
    "term": 5,
    "pre": [],
    "co": [
      "GEL314"
    ],
    "passing": "70"
  },
  {
    "code": "GEL420",
    "name": "Non Linear Electronics",
    "credits": 3,
    "category": "Engineering core",
    "term": 8,
    "pre": [
      "GEL313"
    ],
    "co": [
      "GEL472"
    ],
    "passing": "70"
  },
  {
    "code": "GEL445",
    "name": "Microprocessors",
    "credits": 3,
    "category": "Engineering core",
    "term": 7,
    "pre": [
      "GEL314"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GEL472",
    "name": "Non Linear Electronics Lab",
    "credits": 1,
    "category": "Engineering core",
    "term": 8,
    "pre": [],
    "co": [
      "GEL420"
    ],
    "passing": "70"
  },
  {
    "code": "GEL474",
    "name": "Microprocessors Lab",
    "credits": 1,
    "category": "Engineering core",
    "term": 7,
    "pre": [
      "GEL445"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GEN499",
    "name": "Seminars and Conferences",
    "credits": 0,
    "category": "Engineering core",
    "term": 13,
    "pre": [
      "GIN596",
      "Special Approval"
    ],
    "co": [],
    "passing": "P"
  },
  {
    "code": "GIN221",
    "name": "Introduction to Programming",
    "credits": 3,
    "category": "Engineering core",
    "term": 1,
    "pre": [],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GIN231",
    "name": "Data Structures and Algorithms",
    "credits": 3,
    "category": "Engineering core",
    "term": 2,
    "pre": [
      "GIN221"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GIN300",
    "name": "Database Systems",
    "credits": 3,
    "category": "Engineering core",
    "term": 4,
    "pre": [
      "GIN231"
    ],
    "co": [
      "GIN371"
    ],
    "passing": "70"
  },
  {
    "code": "GIN311",
    "name": "Elements of Discrete Mathematics",
    "credits": 2,
    "category": "Engineering core",
    "term": 2,
    "pre": [
      "MAT202",
      "GIN221"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN314",
    "name": "Object Oriented Design",
    "credits": 3,
    "category": "Engineering core",
    "term": 5,
    "pre": [
      "GIN231"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN321",
    "name": "Algorithmics",
    "credits": 3,
    "category": "Engineering core",
    "term": 4,
    "pre": [
      "GIN231",
      "GIN311"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN371",
    "name": "Database Lab",
    "credits": 1,
    "category": "Engineering core",
    "term": 4,
    "pre": [],
    "co": [
      "GIN300"
    ],
    "passing": "70"
  },
  {
    "code": "GIN400",
    "name": "Advanced Database Systems",
    "credits": 3,
    "category": "Engineering core",
    "term": 10,
    "pre": [
      "GIN300",
      "GIN321"
    ],
    "co": [
      "GIN401"
    ],
    "passing": "70"
  },
  {
    "code": "GIN401",
    "name": "Advanced Database Lab",
    "credits": 1,
    "category": "Engineering core",
    "term": 10,
    "pre": [],
    "co": [
      "GIN400"
    ],
    "passing": "70"
  },
  {
    "code": "GIN421",
    "name": "Operating Systems",
    "credits": 3,
    "category": "Engineering core",
    "term": 5,
    "pre": [
      "GIN321"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN425",
    "name": "Software Engineering Design",
    "credits": 3,
    "category": "Engineering core",
    "term": 8,
    "pre": [
      "GIN314"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN446",
    "name": "Web Programming",
    "credits": 3,
    "category": "Engineering core",
    "term": 7,
    "pre": [
      "GIN300"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN450",
    "name": "Advanced Computer Architecture",
    "credits": 3,
    "category": "Engineering core",
    "term": 8,
    "pre": [
      "GEL445"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN480",
    "name": "Internship I",
    "credits": 1,
    "category": "Engineering core",
    "term": 9,
    "pre": [
      "GIN446"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN527",
    "name": "Distributed Systems",
    "credits": 3,
    "category": "Engineering core",
    "term": 11,
    "pre": [
      "GRT431"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN581",
    "name": "Internship II",
    "credits": 1,
    "category": "Engineering core",
    "term": 13,
    "pre": [
      "GIN480"
    ],
    "co": [
      "GIN596"
    ],
    "passing": "70"
  },
  {
    "code": "GIN596",
    "name": "Final Project I",
    "credits": 1,
    "category": "Engineering core",
    "term": 13,
    "pre": [
      "Special Approval"
    ],
    "co": [],
    "passing": "P"
  },
  {
    "code": "GIN597",
    "name": "Final Project II",
    "credits": 3,
    "category": "Engineering core",
    "term": 14,
    "pre": [
      "GIN596"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GRT431",
    "name": "Network Architecture and Protocols",
    "credits": 3,
    "category": "Engineering core",
    "term": 7,
    "pre": [
      "GEL311",
      "GIN231"
    ],
    "co": [
      "GRT473"
    ],
    "passing": "70"
  },
  {
    "code": "GRT473",
    "name": "Network Architecture and Protocols Lab",
    "credits": 1,
    "category": "Engineering core",
    "term": 7,
    "pre": [],
    "co": [
      "GRT431"
    ],
    "passing": "70"
  },
  {
    "code": "GEL521",
    "name": "Machine Learning Control",
    "credits": 2,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GEN428",
      "GIN321"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN525",
    "name": "Computer Network Security",
    "credits": 3,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GRT431"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN526",
    "name": "Planning and Configuration of Computer Networks",
    "credits": 3,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GRT431"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN528",
    "name": "Mobile Devices Programming",
    "credits": 2,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GIN446"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GRT531",
    "name": "Advanced Networks Architectures",
    "credits": 3,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GRT431"
    ],
    "co": [
      "GRT532"
    ],
    "passing": "70"
  },
  {
    "code": "GRT532",
    "name": "Advanced Networks Architectures Lab",
    "credits": 1,
    "category": "Technical elective",
    "term": 0,
    "pre": [],
    "co": [
      "GRT531"
    ],
    "passing": "70"
  },
  {
    "code": "GEL558",
    "name": "Microcontrollers",
    "credits": 3,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GEL445",
      "GIN231"
    ],
    "co": [
      "GEL575"
    ],
    "passing": "70"
  },
  {
    "code": "GEL575",
    "name": "Microcontrollers Lab",
    "credits": 1,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GEL474"
    ],
    "co": [
      "GEL558"
    ],
    "passing": "70"
  },
  {
    "code": "GRT560",
    "name": "Digital Image Processing and Coding",
    "credits": 3,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GRT410",
      "STA320"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GRT573",
    "name": "Digital Image Processing Lab",
    "credits": 1,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GRT560(Y)"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN515",
    "name": "Deep Learning",
    "credits": 3,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GEL521"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GEN510",
    "name": "Agile Methodology: Design&Dev.",
    "credits": 2,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GIN221",
      "GEN410"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GIN456",
    "name": "Human-Robot Interaction: Design Principles and Methods",
    "credits": 3,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "GIN446"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GMC320",
    "name": "Dynamics",
    "credits": 3,
    "category": "Faculty elective",
    "term": 0,
    "pre": [
      "MAT220"
    ],
    "co": [],
    "passing": "60"
  },
  {
    "code": "GRT410",
    "name": "Signals and Systems",
    "credits": 3,
    "category": "Faculty elective",
    "term": 0,
    "pre": [
      "GEN350"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GMC340",
    "name": "Thermodynamics",
    "credits": 3,
    "category": "Faculty elective",
    "term": 0,
    "pre": [
      "CHM212"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GRT423",
    "name": "Waves and Propagation",
    "credits": 3,
    "category": "Faculty elective",
    "term": 0,
    "pre": [
      "GRT320"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GEN450",
    "name": "Finite Elements",
    "credits": 3,
    "category": "Faculty elective",
    "term": 0,
    "pre": [
      "GEN428"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "GRT320",
    "name": "Electrostatics and Magnetism",
    "credits": 3,
    "category": "Faculty elective",
    "term": 0,
    "pre": [
      "MAT313"
    ],
    "co": [],
    "passing": "70"
  },
  {
    "code": "APPROVED500",
    "name": "Pre-approved 500 level engineering course",
    "credits": 3,
    "category": "Technical elective",
    "term": 0,
    "pre": [
      "Special Approval"
    ],
    "co": [],
    "passing": "70"
  }
];

List<Map<String,dynamic>> curriculumFor(String major) => major == 'computer-engineering' ? engineeringCurriculum : additionalCurricula[major] ?? const [];
const engineeringMajorNames = <String,String>{
 'computer-engineering':'Computer Engineering',
 'mechanical-engineering':'Mechanical Engineering',
 'electrical-engineering':'Electrical and Electronics Engineering',
 'chemical-engineering':'Chemical Engineering',
 'civil-engineering':'Civil Engineering',
 'biomedical-engineering':'Biomedical Engineering',
};
bool isCurriculumElective(Map<String,dynamic> c) => (c['category'] as String).contains('elective');
Map<String,int> curriculumGoals(String major) {
 switch(major){
 case 'mechanical-engineering': return {'General education':22,'Mathematics and sciences':32,'Engineering core':81,'Technical elective':11};
 case 'electrical-engineering': return {'General education':22,'Mathematics and sciences':29,'Engineering core':81,'Faculty elective':3,'Technical elective':11};
 case 'chemical-engineering': return {'General education':22,'Mathematics and sciences':32,'Engineering core':80,'Technical elective':12};
 case 'civil-engineering': return {'General education':22,'Mathematics and sciences':32,'Engineering core':75,'Technical elective':17};
 case 'biomedical-engineering': return {'General education':22,'Mathematics and sciences':42,'Engineering core':58,'Faculty elective 1':4,'Faculty elective 2':6,'Technical elective':14};
 default: return {'General education':22,'Mathematics and sciences':32,'Engineering core':69,'Faculty elective':6,'Technical elective':17};
 }
}
String curriculumNote(String major) {
 switch(major){
 case 'mechanical-engineering': return 'Fall 202310 plan photograph. The 11 technical elective credits are required, but no specific elective list or passing grades are supplied. Some arrows cannot be reliably traced; ask your advisor. Senior design requires special approval, 120 validated credits and GPA 75/100.';
 case 'electrical-engineering': return 'Admitted after Fall 2022–2023. Y means the prerequisite may be taken concurrently. Final Project I requires 120 credits and GPA ≥75. ENG140 is referenced but not listed. Category subtotals for core courses are derived from the term plan.';
 case 'chemical-engineering': return 'Source: BE Program.xlsx. GCH515 has no credit value in the curriculum sheet and is absent from the term plan; it is recorded with zero counted credits pending confirmation. GCH555 has no passing grade listed. CHE alternatives require advisor confirmation.';
 case 'civil-engineering': return '146-credit curriculum sheet. No recommended term schedule is supplied. General education alternatives are grouped by requirement; choose one option per group. Confirm Y notation with your advisor.';
 case 'biomedical-engineering': return 'Curriculum sheet, 146 credits. Conflicts include GEL-221 vs GEL211, GBM401/GBM440 circular prerequisites, GBN440, duplicate elective rules and missing grades. Crossed-out older math codes are not separate credit-bearing courses. Confirm with your advisor. No term schedule is supplied.';
 default: return '202310 five-year plan. Graduation target 146 credits confirmed by user. GEN499 and GEN270 requirements differ across pages. GE choices require the separate catalog. Confirm Y notation and approvals with your advisor.';
 }
}
