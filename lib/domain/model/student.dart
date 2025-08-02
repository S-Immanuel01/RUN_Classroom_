class Student {
  final String name;
  final List<List<double>> embeddings;
  final String? department;
  final String? faculty;
  final String? matriculationNumber;
  final String? level;

  const Student({
    required this.name,
    required this.embeddings,
    this.department,
    this.faculty,
    this.matriculationNumber,
    this.level,
  });

  static Map<String, dynamic> convertNestedArraysToMap(
    List<List<double>> embeddings,
  ) {
    final Map<String, dynamic> result = {};

    for (int i = 0; i < embeddings.length; i++) {
      result['embedding_$i'] = embeddings[i];
    }

    return result;
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      name: json['name'],
      embeddings: json['embeddings'],
      department: json['department'],
      faculty: json['faculty'],
      matriculationNumber: json['matriculationNumber'],
      level: json['level'],
    );
  }

  static toJson(Student studentsDetails) {
    final embedding = convertNestedArraysToMap(studentsDetails.embeddings);
    return {
      "name": studentsDetails.name,
      "embeddings": embedding,
      "department": studentsDetails.department,
      "faculty": studentsDetails.faculty,
      "matriculationNumber": studentsDetails.matriculationNumber,
      'level': studentsDetails.level,
    };
  }
}
