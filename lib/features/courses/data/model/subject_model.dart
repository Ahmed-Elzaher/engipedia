class SubjectModel {
  SubjectModel({
    required this.id,
    required this.name,
    required this.code,
    required this.description,
    required this.department,
    required this.year,
    required this.driveLink,
    required this.instructor,
    required this.createdAt,
  });

  factory SubjectModel.fromJson(Map<String, dynamic> json) => SubjectModel(
        id: json['_id'] ?? '',
        name: json['name'] ?? '',
        code: json['code'] ?? '',
        description: json['description'] ?? '',
        department: json['department'] ?? '',
        year: json['year'] ?? '',
        driveLink: json['driveLink'] ?? '',
        instructor: json['instructor'] ?? '',
        createdAt: json['createdAt'] ?? '',
      );
  final String id;
  final String name;
  final String code;
  final String description;
  final String department;
  final String year;
  final String driveLink;
  final String instructor;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'code': code,
        'description': description,
        'department': department,
        'year': year,
        'driveLink': driveLink,
        'instructor': instructor,
        'createdAt': createdAt,
      };
}
