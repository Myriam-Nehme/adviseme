const additionalCurricula = <String, List<Map<String, dynamic>>>{
  "civil-engineering": [
    {
      "code": "ENG240",
      "name": "English Communication",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEAD",
      "name": "Artistic Discovery and Education — GEAD200 Contemporary cinema; GEAD205 Artistic technics of the icons; GEAD210 Musical listening and appreciation; GEAD215 Conservation and Restauration of Cultural Property; GEAD220 Appreciation of theatre and acting (choose one)",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GERE",
      "name": "Intercultural and Religious Fluency — GERE200 The Eastern Churches and the ecclesial and social interculturality; GERE205 Religious and Cultural Pluralism; GERE210 Moral issues through the lens of Christianity (choose one)",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEHS",
      "name": "Lebanese History and Legacy — GEHS205 Topics in Ancient and Medieval History of Lebanon; GEHS210 Topics in Modern and Contemporary History of Lebanon; GEHS215 Phoenician Language & Civilization; GEHS220 History and Message of Lebanese Philosophy (choose one)",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "ECO350",
      "name": "Engineering Economics",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GCV302",
      "name": "History of Architecture",
      "credits": 2,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEN301",
      "name": "Law for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN302",
      "name": "Engineering Ethics",
      "credits": 1,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN303",
      "name": "Innovation and Entrepreneurship for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "CHM212",
      "name": "General Chemistry",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "CHM270",
      "name": "General Chemistry Lab",
      "credits": 1,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [],
      "co": [
        "CHM212"
      ],
      "passing": "60"
    },
    {
      "code": "GEN270",
      "name": "Physics Lab",
      "credits": 1,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN350",
      "name": "Mathematics for Engineers",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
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
      "term": 0,
      "pre": [
        "MAT220",
        "MAT310",
        "GIN221",
        "STA320(Y)"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "MAT202",
      "name": "Elements of Mathematical Structures",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "MAT213",
      "name": "Single Variable Calculus",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "MAT220",
      "name": "Differential Equations",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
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
      "term": 0,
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
      "term": 0,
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
      "term": 0,
      "pre": [
        "MAT213"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GMC320",
      "name": "Dynamics",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [
        "MAT220"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GCV300",
      "name": "Fundamentals of Environmental Engineering",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "CHM212",
        "CHM270(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV301",
      "name": "Surveying",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV320",
        "MAT313"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV305",
      "name": "Structural Analysis",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GMC440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV310",
      "name": "Reinforced Concrete I",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV305"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV320",
      "name": "Technical Drawings",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV330",
      "name": "Structural Design Software",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV405",
      "name": "Reinforced Concrete II",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV410",
      "name": "Geology",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV420",
      "name": "Soil Mechanics",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GMC440",
        "GCV410(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV430",
      "name": "Construction Materials",
      "credits": 2,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GMC440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV435",
      "name": "Hydraulics",
      "credits": 2,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GMC430"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV440",
      "name": "Geometric Design of Roads",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV430",
        "GCV320"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV450",
      "name": "Architectural Project",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV302",
        "GCV320"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV460",
      "name": "Management and Site Organization",
      "credits": 2,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV405"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV462",
      "name": "Building Legislation",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV450"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV463",
      "name": "Specifications and Bill of Quantities",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV450"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV465",
      "name": "Foundations and Retaining Walls",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV310",
        "GCV420"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV471",
      "name": "Soil Mechanics Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV420"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV472",
      "name": "Construction Materials Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV430"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV477",
      "name": "Hydraulics Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV480",
      "name": "Internship I",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV305",
        "Special Approval"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV501",
      "name": "Seismic Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV310",
        "GEN450(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV521",
      "name": "Steel Structures",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV526",
      "name": "Building Project",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV462",
        "GCV463",
        "GCV465"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV581",
      "name": "Internship II",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV596(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV596",
      "name": "Final Project I",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "Special Approval"
      ],
      "co": [],
      "passing": "P"
    },
    {
      "code": "GCV597",
      "name": "Final Project II",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV596"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL211",
      "name": "Electric Circuits",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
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
      "term": 0,
      "pre": [],
      "co": [
        "GEL211"
      ],
      "passing": "60"
    },
    {
      "code": "GEN450",
      "name": "Finite Element Method",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEN428"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEN499",
      "name": "Seminars and Conferences",
      "credits": 0,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCV596(Y)"
      ],
      "co": [],
      "passing": "P"
    },
    {
      "code": "GIN221",
      "name": "Introduction to Programming",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GMC310",
      "name": "Statics",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "MAT213"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GMC340",
      "name": "Thermodynamics",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "CHM212"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GMC430",
      "name": "Fluid Mechanics",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GMC340",
        "GMC320",
        "MAT313(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GMC440",
      "name": "Strength of Materials",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "MAT220",
        "GMC310"
      ],
      "co": [
        "GMC472"
      ],
      "passing": "70"
    },
    {
      "code": "GMC472",
      "name": "Strength of Materials Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [],
      "co": [
        "GMC440"
      ],
      "passing": "70"
    },
    {
      "code": "GCV502",
      "name": "Urban Planning",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV504",
      "name": "Prestressed Concrete",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV505",
      "name": "Advanced Structural Analysis",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV305"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV510",
      "name": "Sustainable Construction",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV430",
        "GCV450"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV512",
      "name": "Bridges",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV514",
      "name": "Pavement Analysis, Design, and Maintenance",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV515",
      "name": "Underground Structures",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEN450",
        "GCV310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV516",
      "name": "Special Structures",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEN450",
        "GCV310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV517",
      "name": "Offshore Structures",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEN450",
        "GCV310",
        "GCV435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV518",
      "name": "Hydraulic Structures",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEN450",
        "GCV310",
        "GCV435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV520",
      "name": "BIM Dimensions in Engineering",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV330",
        "GCV463"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV522",
      "name": "MEP Systems",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GMC340",
        "GEL211",
        "GCV450"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV524",
      "name": "Finishing",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV320",
        "GCV430"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV525",
      "name": "Maintenance, Rehabilitation and Retrofitting of Buildings",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV531",
      "name": "Hydrogeology",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV410",
        "GCV435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV532",
      "name": "Rock Mechanics",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEN450",
        "GCV420"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV533",
      "name": "Geographic Information Systems",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV301",
        "GCV310",
        "GCV320"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV534",
      "name": "Soil Dynamics",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV501"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV535",
      "name": "Slope Stability, Excavation and Shoring",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV465"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV536",
      "name": "Geotechnics of Roads",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV465"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV541",
      "name": "Wastewater Collection and Treatment",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV300",
        "GCV435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV542",
      "name": "Management and Economy of Water",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV543",
      "name": "Irrigation Network",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV544",
      "name": "Hydrology",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV550",
      "name": "Highway and Road Design",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV551",
      "name": "Transportation Systems and Traffic Analysis",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV552",
      "name": "Statistical Methods for Transportation Data Analysis",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "STA320",
        "GCV440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV553",
      "name": "Traffic Management Systems",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV554",
      "name": "Highway Construction",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCV555",
      "name": "Highway Safety",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCV440"
      ],
      "co": [],
      "passing": "70"
    }
  ],
  "electrical-engineering": [
    {
      "code": "ENG240",
      "name": "English Language Skills",
      "credits": 3,
      "category": "General education",
      "term": 1,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEAD",
      "name": "Artistic Discovery (Refer to Catalog)",
      "credits": 3,
      "category": "General education",
      "term": 1,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GERE",
      "name": "Intercultural and Religious Fluency",
      "credits": 3,
      "category": "General education",
      "term": 6,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEHS",
      "name": "Lebanese History and Legacy",
      "credits": 3,
      "category": "General education",
      "term": 4,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "ECO350",
      "name": "Engineering Economics",
      "credits": 3,
      "category": "General education",
      "term": 5,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN301",
      "name": "Law for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 7,
      "pre": [
        "ENG140"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN302",
      "name": "Engineering Ethics",
      "credits": 1,
      "category": "General education",
      "term": 7,
      "pre": [
        "ENG140"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN303",
      "name": "Innovation and Entrepreneurship for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 10,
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
      "term": 2,
      "pre": [
        "CHM212(Y)"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN270",
      "name": "Physics Lab",
      "credits": 1,
      "category": "Mathematics and sciences",
      "term": 2,
      "pre": [],
      "co": [],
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
      "term": 4,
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
      "term": 2,
      "pre": [
        "MAT213"
      ],
      "co": [],
      "passing": "60"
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
      "pre": [
        "GEL211(Y)"
      ],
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
      "code": "GEL311",
      "name": "Logic Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 3,
      "pre": [
        "GIN221"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL312",
      "name": "Electric Power Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 3,
      "pre": [
        "GEL211"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL314",
      "name": "Digital Electronics",
      "credits": 2,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "GEL311"
      ],
      "co": [
        "GEL372"
      ],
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
      "code": "GEL340",
      "name": "Technical Drawing and Computer Aided Design",
      "credits": 1,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "GEL211"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL371",
      "name": "Electronics Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "GEL271",
        "GEL313(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL372",
      "name": "Digital Circuits Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "GEL314(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL373",
      "name": "Electric Power Systems Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "GEL312"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL420",
      "name": "Non Linear Electronics",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "GEL313"
      ],
      "co": [
        "GEL472"
      ],
      "passing": "70"
    },
    {
      "code": "GEL440",
      "name": "Electrical Installation Design",
      "credits": 2,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "GEL340",
        "GEL312"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL445",
      "name": "Microprocessors",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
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
      "term": 5,
      "pre": [
        "GEL420(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GRT320",
      "name": "Electrostatics and Magnetism",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "MAT313"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GRT410",
      "name": "Signals and Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 6,
      "pre": [
        "GEN350"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL421",
      "name": "Power Electronics",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GEL312",
        "GEL420"
      ],
      "co": [
        "GEL470"
      ],
      "passing": "70"
    },
    {
      "code": "GEL425",
      "name": "Linear Control Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GEN428"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL450",
      "name": "Electric Machines I",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GEL312",
        "GRT320"
      ],
      "co": [
        "GEL471"
      ],
      "passing": "70"
    },
    {
      "code": "GEL470",
      "name": "Power Electronics Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GEL421(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL471",
      "name": "Electric Machines I Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GEL450(Y)",
        "GEL373"
      ],
      "co": [],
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
      "code": "GEL480",
      "name": "Internship I",
      "credits": 1,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GEL440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL537",
      "name": "Advanced Electrical Installations Design",
      "credits": 2,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GEL440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL441",
      "name": "Electrical Instrumentation Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GEL314",
        "GEL313"
      ],
      "co": [
        "GEL475"
      ],
      "passing": "70"
    },
    {
      "code": "GEL455",
      "name": "Electric Machines II",
      "credits": 3,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GEL450"
      ],
      "co": [
        "GEL476"
      ],
      "passing": "70"
    },
    {
      "code": "GEL475",
      "name": "Electrical Instrumentation Design Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GEL441(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL476",
      "name": "Electric Machines II Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GEL471",
        "GEL455(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL477",
      "name": "Linear Control Systems Lab for Electrical Engineers",
      "credits": 1,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GEL425(Y)",
        "GEL475(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL521",
      "name": "Machine Learning Control",
      "credits": 2,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GEL425"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL558",
      "name": "Microcontrollers",
      "credits": 3,
      "category": "Engineering core",
      "term": 8,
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
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GEL558(Y)",
        "GEL474(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL581",
      "name": "Internship II",
      "credits": 1,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "GEL596(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL596",
      "name": "Final Project I",
      "credits": 1,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "120 credits and GPA>=75"
      ],
      "co": [],
      "passing": "P"
    },
    {
      "code": "GEL531",
      "name": "Generation and Transport of Electrical Energy",
      "credits": 3,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "GEL455"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL560",
      "name": "Industrial Programming",
      "credits": 2,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "GEL558"
      ],
      "co": [
        "GEL572"
      ],
      "passing": "70"
    },
    {
      "code": "GEL572",
      "name": "Industrial Programming Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "GEL560(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL597",
      "name": "Final Project II",
      "credits": 3,
      "category": "Engineering core",
      "term": 11,
      "pre": [
        "GEL596"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEN499",
      "name": "Seminars and Conferences",
      "credits": 0,
      "category": "Engineering core",
      "term": 11,
      "pre": [
        "GEL596(Y)"
      ],
      "co": [],
      "passing": "P"
    },
    {
      "code": "GEL552",
      "name": "Robotics",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL425"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL533",
      "name": "Mechatronics",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL441",
        "GEL450"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL536",
      "name": "Industrial Maintenance",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL455"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL538",
      "name": "Machines Diagnosis Methods",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL455",
        "GEL421",
        "GRT410"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL539",
      "name": "Renewable Energy",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL455"
      ],
      "co": [
        "GEL573"
      ],
      "passing": "70"
    },
    {
      "code": "GEL556",
      "name": "Digital and Non-Linear Control",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL425"
      ],
      "co": [
        "GEL574"
      ],
      "passing": "70"
    },
    {
      "code": "GEL550",
      "name": "Applied Digital System Design Techniques",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL314",
        "GEL372"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL573",
      "name": "Renewable Energy Lab",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL539(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL574",
      "name": "Digital and Non-Linear Control Lab",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL556(Y)",
        "GEL477"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEN510",
      "name": "Agile Development Methodology & Documentation",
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
      "name": "Human-Robot Interaction",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL425"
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
        "GIN231",
        "MAT310",
        "STA320",
        "GEL521"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GRT421",
      "name": "Digital Signal Processing",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEN428",
        "GRT410",
        "GEL420"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GRT432",
      "name": "Analog and Digital Communications",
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
      "code": "GRT470",
      "name": "Digital Signal Processing Lab",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GRT421(Y)"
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
      "code": "GIN314",
      "name": "Object Oriented Design",
      "credits": 3,
      "category": "Faculty elective",
      "term": 0,
      "pre": [
        "GIN231"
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
        "MAT220(Y)"
      ],
      "co": [],
      "passing": "60"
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
    }
  ],
  "chemical-engineering": [
    {
      "code": "GEAD",
      "name": "Artistic Discovery",
      "credits": 3,
      "category": "General education",
      "term": 9,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "ENG240",
      "name": "English Communication Skills",
      "credits": 3,
      "category": "General education",
      "term": 1,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "ECO350",
      "name": "Engineering Economics",
      "credits": 3,
      "category": "General education",
      "term": 5,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GERE",
      "name": "Intercultural and Religious Fluency",
      "credits": 3,
      "category": "General education",
      "term": 8,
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
      "name": "Innovation and Entrepreneurship for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 8,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN301",
      "name": "Law for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 7,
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
      "term": 8,
      "pre": [
        "Language"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GMC320",
      "name": "Dynamics",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 3,
      "pre": [
        "MAT220"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN270",
      "name": "Physics Lab",
      "credits": 1,
      "category": "Mathematics and sciences",
      "term": 2,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "CHM212",
      "name": "General Chemistry (CHM212 or CHE212 per term plan)",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 1,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "CHM270",
      "name": "General Chemistry Lab (CHM270 or CHE270 per term plan)",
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
      "code": "GEN350",
      "name": "Mathematics for Engineers",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 8,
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
      "term": 6,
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
      "name": "Element of Mathematical Structures",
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
      "term": 4,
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
      "term": 4,
      "pre": [
        "MAT213"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GCH310",
      "name": "Organic Chemistry",
      "credits": 3,
      "category": "Engineering core",
      "term": 2,
      "pre": [
        "CHM212 Or CHE212"
      ],
      "co": [
        "GCH371"
      ],
      "passing": "70"
    },
    {
      "code": "GCH347",
      "name": "Materials Sciences",
      "credits": 3,
      "category": "Engineering core",
      "term": 6,
      "pre": [
        "CHM212 Or CHE212"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH355",
      "name": "Principles of Chemical Engineering",
      "credits": 3,
      "category": "Engineering core",
      "term": 2,
      "pre": [
        "CHM212 Or CHE212",
        "MAT213"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH371",
      "name": "Organic Chemistry Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 2,
      "pre": [
        "CHM270 Or CHE270"
      ],
      "co": [
        "GCH310"
      ],
      "passing": "70"
    },
    {
      "code": "GCH410",
      "name": "Physical Chemistry",
      "credits": 3,
      "category": "Engineering core",
      "term": 2,
      "pre": [
        "CHM212 Or CHE212",
        "MAT213",
        "GMC340"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH412",
      "name": "Chemical Engineering Thermodynamics",
      "credits": 3,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "GCH355",
        "GMC340",
        "MAT220",
        "GCH410"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH415",
      "name": "Applied Organic Chemistry",
      "credits": 3,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "GCH310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH434",
      "name": "Mass Transfer Operations",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GMC451"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH435",
      "name": "Chemical Kinetics and Reactor Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "GCH410",
        "GCH355",
        "GMC451(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH440",
      "name": "Environment and Security in Chemical Industry",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GCH355"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH445",
      "name": "Hydraulics",
      "credits": 2,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "GMC430"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH450",
      "name": "Separation Processes",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "GCH412",
        "GMC451(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH451",
      "name": "Unit Operations of Chemical Engineering",
      "credits": 3,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GCH434",
        "GCH450"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH465",
      "name": "Design of Chemical Reactors",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GCH435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH470",
      "name": "Process Design and Control",
      "credits": 3,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GEL425",
        "GCH435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH471",
      "name": "Separation and Spectroscopic Techniques Lab",
      "credits": 2,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GCH310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH472",
      "name": "Process Engineering Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GCH435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH474",
      "name": "Process instrumentation and measurments",
      "credits": 3,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "GCH470"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH475",
      "name": "Process Control Laboratory",
      "credits": 1,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GCH470(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH480",
      "name": "Internship I",
      "credits": 1,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GCH450",
        "GCH435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH525",
      "name": "Plant Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "GCH450",
        "GCH435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH515",
      "name": "Sustainable Development and Ecodesign",
      "credits": 0,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GCH440",
        "Credits require confirmation"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH562",
      "name": "Process Simulation Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GCH450",
        "GCH435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH573",
      "name": "Advanced Process Engineering Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "GCH450",
        "GCH434"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH581",
      "name": "Internship II",
      "credits": 1,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "GCH596(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH596",
      "name": "Final Project I",
      "credits": 1,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "Special Approval"
      ],
      "co": [],
      "passing": "P"
    },
    {
      "code": "GCH597",
      "name": "Final Project II",
      "credits": 3,
      "category": "Engineering core",
      "term": 11,
      "pre": [
        "GCH596"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL211",
      "name": "Electric Circuits",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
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
      "term": 5,
      "pre": [],
      "co": [
        "GEL211"
      ],
      "passing": "60"
    },
    {
      "code": "GEL425",
      "name": "Linear Control Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "GEN428"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEN499",
      "name": "Seminars and Conferences",
      "credits": 0,
      "category": "Engineering core",
      "term": 11,
      "pre": [
        "GCH596(Y)"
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
      "code": "GMC340",
      "name": "Thermodynamics",
      "credits": 3,
      "category": "Engineering core",
      "term": 2,
      "pre": [
        "CHM212 Or CHE212"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GMC430",
      "name": "Fluid Mechanics",
      "credits": 3,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "GMC340",
        "MAT313(Y)",
        "GMC320"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GMC451",
      "name": "Heat Transfer",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "GMC430"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GMC471",
      "name": "Fluid and Thermal Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "GMC451",
        "GMC435 Or GCH445"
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
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH455",
      "name": "Interfacial Phenomena and Colloids",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH310"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH541",
      "name": "Introduction to Petroleum Engineering",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH415"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH543",
      "name": "Drilling Engineering",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH415"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH544",
      "name": "Midstream Oil and Gas Fundamentals",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH445 (Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH545",
      "name": "Advanced Chemical Engineering Thermodynamics",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH547",
      "name": "Advanced Kinetics and Reactor Design",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH548",
      "name": "Mathematical Modeling",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH549",
      "name": "Unit Integration Design and Control",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH550",
      "name": "Catalytic Processes",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH435"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH551",
      "name": "Applied Electrochemistry and Corrosion",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH347"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH555",
      "name": "Sustainable Development and Ecodesign",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GCH558",
      "name": "Petroleum Geology",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH347"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH559",
      "name": "Formation Evaluation",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH558"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GMC563",
      "name": "Fluid Rheology",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GMC430"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH564",
      "name": "Water and Waste Treatment",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH445 (Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH565",
      "name": "Food and Pharmaceutical Processes",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH450"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH566",
      "name": "Production and Processing of Metals",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH570",
      "name": "Petroleum Laboratory",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH347"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH571",
      "name": "Process Integration Lab",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH574",
      "name": "Properties of Polymers",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH347"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH575",
      "name": "Petroleum Refining Techniques",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH415"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH579",
      "name": "Analysis of Petroleum Products Lab",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GCH415"
      ],
      "co": [],
      "passing": "70"
    }
  ],
  "biomedical-engineering": [
    {
      "code": "ENG240",
      "name": "English Communication",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEAD",
      "name": "Artistic Discovery and Education",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GERE",
      "name": "Intercultural and Religious Fluency",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEHS",
      "name": "Lebanese History and Legacy",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "ECO350",
      "name": "Engineering Economics",
      "credits": 3,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN410",
      "name": "Engineering Projects Management",
      "credits": 2,
      "category": "General education",
      "term": 0,
      "pre": [
        "GEN350"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN303",
      "name": "Innovation and Entrepreneurship for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN301",
      "name": "Law for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 0,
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
      "term": 0,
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
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "CHM270",
      "name": "Laboratory of General Chemistry",
      "credits": 1,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [
        "CHM212(Y)"
      ],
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
      "term": 0,
      "pre": [
        "MAT220 or MAT227"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN270",
      "name": "Physics Lab",
      "credits": 1,
      "category": "Mathematics and sciences",
      "term": 0,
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
      "term": 0,
      "pre": [
        "MAT220 or MAT227",
        "MAT310 or MAT307",
        "MAT313 or MAT337"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEN428",
      "name": "Numerical Analysis",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [
        "MAT220 or MAT227",
        "MAT310 or MAT307",
        "GIN221",
        "STA320(Y) or STA307(Y)"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "MAT202",
      "name": "Elements of Mathematical Structures",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "MAT213",
      "name": "Single Variable Calculus",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "60"
    },
    {
      "code": "MAT220",
      "name": "Differential Equations",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [
        "MAT213 or MAT217"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "MAT310",
      "name": "Linear Algebra",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [
        "MAT202 or MAT207"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "MAT313",
      "name": "Multivariable Calculus",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [
        "MAT213 or MAT217"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "STA320",
      "name": "Probability and Statistics",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [
        "MAT213 or MAT217"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GBM330",
      "name": "Biology for Biomedical Engineers",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM377",
      "name": "Biology for Biomedical Engineers Lab",
      "credits": 1,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [],
      "co": [
        "GBM330"
      ],
      "passing": "70"
    },
    {
      "code": "GBM340",
      "name": "Physiology for Biomedical Engineers",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [
        "GBM330"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM440",
      "name": "BioPhysics and BioElectricity",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 0,
      "pre": [
        "GBM401"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GIN221",
      "name": "Introduction to Programming",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEL221",
      "name": "Electric Circuits (printed GEL-221)",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "MAT220(Y) or MAT227(Y)"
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
      "term": 0,
      "pre": [],
      "co": [
        "GEL211"
      ],
      "passing": "60"
    },
    {
      "code": "GIN231",
      "name": "Data Structures and Algorithms",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GIN221"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEL311",
      "name": "Logic Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GIN221"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM401",
      "name": "Introduction to Biomedical Engineering",
      "credits": 2,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GBM440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL314",
      "name": "Digital Electronics",
      "credits": 2,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEL311"
      ],
      "co": [
        "GEL372"
      ],
      "passing": "70"
    },
    {
      "code": "GEL372",
      "name": "Digital Circuits Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [],
      "co": [
        "GEL314"
      ],
      "passing": "70"
    },
    {
      "code": "GEL313",
      "name": "Electronics",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEL211"
      ],
      "co": [
        "GEL371"
      ],
      "passing": "70"
    },
    {
      "code": "GEL371",
      "name": "Electronics Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEL271"
      ],
      "co": [
        "GEL313"
      ],
      "passing": "70"
    },
    {
      "code": "GEL312",
      "name": "Electronic Power Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEL211"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL441",
      "name": "Electrical Instrumentation Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEL312",
        "GEL314"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL475",
      "name": "Electrical Instrumentation Design Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEL441(Y)"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GRT410",
      "name": "Signals and Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEN350"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM416",
      "name": "Medical Imaging Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GBM401",
        "GBM440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM451",
      "name": "Medical Instrumentation Design and Development",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEL441(Y)",
        "GBM440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM471",
      "name": "Medical Instrumentation Design and Development Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [],
      "co": [
        "GBM451"
      ],
      "passing": "70"
    },
    {
      "code": "GEL425",
      "name": "Linear Control Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEN428"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM462",
      "name": "Biomedical Signal Analysis",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GRT410",
        "GBM451"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM472",
      "name": "Biomedical Signal Analysis Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GRT410",
        "GBM471"
      ],
      "co": [
        "GBM462"
      ],
      "passing": "70"
    },
    {
      "code": "GBM507",
      "name": "Biocompatibility and Biomaterials of Medical Devices",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GBM401",
        "GBN440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM417",
      "name": "Health Information Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GBM416",
        "GIN231"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM480",
      "name": "Internship I",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GBM440"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL581",
      "name": "Internship II",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEL596(Y)",
        "GEL480"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL596",
      "name": "Final Project I",
      "credits": 1,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "Special Approval"
      ],
      "co": [],
      "passing": "P"
    },
    {
      "code": "GEL597",
      "name": "Final Project II",
      "credits": 3,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GEL596"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEN499",
      "name": "Seminars and Conferences",
      "credits": 0,
      "category": "Engineering core",
      "term": 0,
      "pre": [
        "GBM596(Y) or GCH596(Y) or GCV596(Y) or GRT596(Y) or GIN596(Y) or GEL596(Y) or GMC596(Y)"
      ],
      "co": [],
      "passing": "P"
    },
    {
      "code": "GBM501",
      "name": "Health and Hospitals Services",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GBM401"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM502",
      "name": "Biochemistry for Biomedical Engineers",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "CHM212"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM503",
      "name": "Biochemistry for Biomedical Engineers Lab",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "CHM270"
      ],
      "co": [
        "GBM502"
      ],
      "passing": "70"
    },
    {
      "code": "GBM548",
      "name": "Applied Medical Image Processing",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GBM462"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM549",
      "name": "Applied Medical Image Processing Lab",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [
        "GBM548"
      ],
      "passing": "70"
    },
    {
      "code": "GBM520",
      "name": "Bioinformatics",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "Conflicting source prerequisites: GBM417 and GIN231 or none"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM521",
      "name": "Bioinformatics Lab",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "Conflicting source prerequisite/corequisite: GBM520"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM530",
      "name": "Modeling of Physiological Systems",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GBM340",
        "GEL425"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM531",
      "name": "Modeling of Physiological Systems Lab",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [
        "GBM530"
      ],
      "passing": "70"
    },
    {
      "code": "GBM532",
      "name": "Regulation of medical devices",
      "credits": 1,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GBM401"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM509",
      "name": "Artificial organs and rehabilitation engineering",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GBM507"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM537",
      "name": "Design of Medical Equipment",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GBM416",
        "GBM451",
        "GEL312"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM536",
      "name": "Nuclear Medicine",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GBM416"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM538",
      "name": "Control of Biological and Drug Delivery Systems",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GBM340",
        "GEL425"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM539",
      "name": "Control of Biological and Drug Delivery Systems Lab",
      "credits": 2,
      "category": "Technical elective",
      "term": 0,
      "pre": [],
      "co": [
        "GBM538"
      ],
      "passing": "70"
    },
    {
      "code": "GBM550",
      "name": "Hospital and Medical Equipment Planning",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "GEL340"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GBM505",
      "name": "Statistics and clinical cases",
      "credits": 3,
      "category": "Technical elective",
      "term": 0,
      "pre": [
        "STA307",
        "GBM401"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GIN371",
      "name": "Database Laboratory",
      "credits": 1,
      "category": "Faculty elective 1",
      "term": 0,
      "pre": [],
      "co": [
        "GIN300"
      ],
      "passing": "70"
    },
    {
      "code": "GIN300",
      "name": "Database Systems",
      "credits": 3,
      "category": "Faculty elective 1",
      "term": 0,
      "pre": [
        "GIN231"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL430",
      "name": "Electric Machines",
      "credits": 3,
      "category": "Faculty elective 1",
      "term": 0,
      "pre": [
        "GEL320 or GEL410 or GEL312"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL473",
      "name": "Electric Machines Lab",
      "credits": 1,
      "category": "Faculty elective 1",
      "term": 0,
      "pre": [],
      "co": [
        "GEL430"
      ],
      "passing": "70"
    },
    {
      "code": "GCH310",
      "name": "Organic Chemistry",
      "credits": 3,
      "category": "Faculty elective 1",
      "term": 0,
      "pre": [
        "CHM212"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GCH371",
      "name": "Organic Chemistry Lab",
      "credits": 1,
      "category": "Faculty elective 1",
      "term": 0,
      "pre": [
        "CHM270"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GIN515",
      "name": "Deep Learning",
      "credits": 3,
      "category": "Faculty elective 2",
      "term": 0,
      "pre": [
        "GIN231",
        "MAT310",
        "STA320"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GMC320",
      "name": "Dynamics of particles",
      "credits": 3,
      "category": "Faculty elective 2",
      "term": 0,
      "pre": [
        "MAT220"
      ],
      "co": [],
      "passing": "60"
    },
    {
      "code": "GEL440",
      "name": "Electric Installation Design",
      "credits": 2,
      "category": "Faculty elective 2",
      "term": 0,
      "pre": [
        "GEL340",
        "GEL312"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GRT320",
      "name": "Electrostatics and Magnetism",
      "credits": 3,
      "category": "Faculty elective 2",
      "term": 0,
      "pre": [
        "MAT313"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GIN5280",
      "name": "Mobile Devices Programming",
      "credits": 2,
      "category": "Faculty elective 2",
      "term": 0,
      "pre": [
        "GIN446 or GIN473"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GEL340",
      "name": "Technical Drawing and Computer Aided Design",
      "credits": 1,
      "category": "Faculty elective 2",
      "term": 0,
      "pre": [
        "GEL211"
      ],
      "co": [],
      "passing": "70"
    },
    {
      "code": "GIN446",
      "name": "Web Programming",
      "credits": 3,
      "category": "Faculty elective 2",
      "term": 0,
      "pre": [
        "GIN300"
      ],
      "co": [],
      "passing": "70"
    }
  ],
  "mechanical-engineering": [
    {
      "code": "ENG240",
      "name": "English Communication",
      "credits": 3,
      "category": "General education",
      "term": 1,
      "pre": [],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEAD",
      "name": "Artistic Discovery and Education (GEAD200/205/210/215/220)",
      "credits": 3,
      "category": "General education",
      "term": 9,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GERE",
      "name": "Intercultural and Religious Fluency (GERE200/205/210)",
      "credits": 3,
      "category": "General education",
      "term": 8,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEHS",
      "name": "Lebanese History and Legacy (GEHS205/210/215/220)",
      "credits": 3,
      "category": "General education",
      "term": 6,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "ECO350",
      "name": "Engineering Economics",
      "credits": 3,
      "category": "General education",
      "term": 7,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEN303",
      "name": "Innovation and Entrepreneurship for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 2,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEN301",
      "name": "Law for Engineers",
      "credits": 2,
      "category": "General education",
      "term": 4,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEN302",
      "name": "Engineering Ethics",
      "credits": 1,
      "category": "General education",
      "term": 9,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEN410",
      "name": "Engineering Project Management",
      "credits": 2,
      "category": "General education",
      "term": 8,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "CHM212",
      "name": "General Chemistry",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 1,
      "pre": [],
      "co": [],
      "passing": "?"
    },
    {
      "code": "CHM270",
      "name": "General Chemistry Lab",
      "credits": 1,
      "category": "Mathematics and sciences",
      "term": 1,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [
        "CHM212"
      ],
      "passing": "?"
    },
    {
      "code": "GEN270",
      "name": "Physics Lab",
      "credits": 1,
      "category": "Mathematics and sciences",
      "term": 10,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEN350",
      "name": "Mathematics for Engineers",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 7,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEN428",
      "name": "Numerical Analysis",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 5,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "MAT202",
      "name": "Elements of Mathematical Structures",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 1,
      "pre": [],
      "co": [],
      "passing": "?"
    },
    {
      "code": "MAT213",
      "name": "Single Variable Calculus",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 1,
      "pre": [],
      "co": [],
      "passing": "?"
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
      "co": [
        "GEL211"
      ],
      "passing": "?"
    },
    {
      "code": "MAT310",
      "name": "Linear Algebra",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 4,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "MAT313",
      "name": "Multivariable Calculus",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 2,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "STA320",
      "name": "Probability and Statistics",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 4,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC320",
      "name": "Dynamics",
      "credits": 3,
      "category": "Mathematics and sciences",
      "term": 3,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GIN221",
      "name": "Introduction to Programming",
      "credits": 3,
      "category": "Engineering core",
      "term": 1,
      "pre": [],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEL211",
      "name": "Electric Circuits",
      "credits": 3,
      "category": "Engineering core",
      "term": 2,
      "pre": [],
      "co": [
        "GEL271",
        "MAT220"
      ],
      "passing": "?"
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
      "passing": "?"
    },
    {
      "code": "GMC310",
      "name": "Statics",
      "credits": 3,
      "category": "Engineering core",
      "term": 2,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC340",
      "name": "Thermodynamics",
      "credits": 3,
      "category": "Engineering core",
      "term": 2,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC260",
      "name": "Mechanical Engineering Graphics",
      "credits": 3,
      "category": "Engineering core",
      "term": 3,
      "pre": [],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC430",
      "name": "Fluid Mechanics I",
      "credits": 3,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [
        "MAT313"
      ],
      "passing": "?"
    },
    {
      "code": "GMC440",
      "name": "Strength of Materials",
      "credits": 3,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [
        "GMC472"
      ],
      "passing": "?"
    },
    {
      "code": "GMC472",
      "name": "Strength of Materials Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 4,
      "pre": [],
      "co": [
        "GMC440"
      ],
      "passing": "?"
    },
    {
      "code": "GEL320",
      "name": "Analog and Digital Electronic Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 4,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEL430",
      "name": "Electric Machines",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC330",
      "name": "Dynamics of Rigid Bodies",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC420",
      "name": "Applied Thermodynamics",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC445",
      "name": "Metallurgy",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC464",
      "name": "Fluid II",
      "credits": 3,
      "category": "Engineering core",
      "term": 5,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEL425",
      "name": "Linear Control System",
      "credits": 3,
      "category": "Engineering core",
      "term": 6,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC450",
      "name": "Theory of Machines",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC451",
      "name": "Heat Transfer",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC454",
      "name": "Manufacturing Technology",
      "credits": 3,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [
        "GMC470"
      ],
      "passing": "?"
    },
    {
      "code": "GMC470",
      "name": "Manufacturing Technology Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 7,
      "pre": [],
      "co": [
        "GMC454"
      ],
      "passing": "?"
    },
    {
      "code": "GEL473",
      "name": "Electric Machine Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC475",
      "name": "Mechanical Control System Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 7,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC425",
      "name": "Instrumentation and Measurements for Mechanical Engineering",
      "credits": 3,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [
        "GMC471"
      ],
      "passing": "?"
    },
    {
      "code": "GMC461",
      "name": "Heating and Plumbing Systems",
      "credits": 3,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC480",
      "name": "Internship I",
      "credits": 1,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC452",
      "name": "Mechanical Vibrations",
      "credits": 3,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC444",
      "name": "Stress Analysis and Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 8,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC471",
      "name": "Thermal and Fluid Lab",
      "credits": 1,
      "category": "Engineering core",
      "term": 9,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC555",
      "name": "Thermal System Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GMC541",
      "name": "Machinery Design",
      "credits": 3,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "Prerequisite arrows require confirmation"
      ],
      "co": [],
      "passing": "?"
    },
    {
      "code": "GEN499",
      "name": "Seminars and Conferences",
      "credits": 0,
      "category": "Engineering core",
      "term": 10,
      "pre": [],
      "co": [
        "GMC596"
      ],
      "passing": "?"
    },
    {
      "code": "GMC581",
      "name": "Internship II",
      "credits": 1,
      "category": "Engineering core",
      "term": 10,
      "pre": [],
      "co": [
        "GMC596"
      ],
      "passing": "?"
    },
    {
      "code": "GMC596",
      "name": "Senior Design Project I",
      "credits": 1,
      "category": "Engineering core",
      "term": 10,
      "pre": [
        "Special Approval: GPA 75/100 and 120 validated credits"
      ],
      "co": [
        "GMC581"
      ],
      "passing": "?"
    },
    {
      "code": "GMC597",
      "name": "Senior Design Project II",
      "credits": 3,
      "category": "Engineering core",
      "term": 11,
      "pre": [
        "GMC596"
      ],
      "co": [],
      "passing": "?"
    }
  ]
};
