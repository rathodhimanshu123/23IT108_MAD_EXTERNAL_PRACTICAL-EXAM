import 'package:hive/hive.dart';

part 'resume_model.g.dart';

@HiveType(typeId: 0)
class Education extends HiveObject {
  @HiveField(0)
  String institution;

  @HiveField(1)
  String degree;

  @HiveField(2)
  String year;

  @HiveField(3)
  String grade;

  Education({
    required this.institution,
    required this.degree,
    required this.year,
    required this.grade,
  });

  Education copyWith({
    String? institution,
    String? degree,
    String? year,
    String? grade,
  }) {
    return Education(
      institution: institution ?? this.institution,
      degree: degree ?? this.degree,
      year: year ?? this.year,
      grade: grade ?? this.grade,
    );
  }

  Map<String, dynamic> toMap() => {
        'institution': institution,
        'degree': degree,
        'year': year,
        'grade': grade,
      };
}

@HiveType(typeId: 1)
class Experience extends HiveObject {
  @HiveField(0)
  String company;

  @HiveField(1)
  String role;

  @HiveField(2)
  String duration;

  @HiveField(3)
  String description;

  Experience({
    required this.company,
    required this.role,
    required this.duration,
    required this.description,
  });

  Experience copyWith({
    String? company,
    String? role,
    String? duration,
    String? description,
  }) {
    return Experience(
      company: company ?? this.company,
      role: role ?? this.role,
      duration: duration ?? this.duration,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toMap() => {
        'company': company,
        'role': role,
        'duration': duration,
        'description': description,
      };
}

@HiveType(typeId: 2)
class Resume extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String profileTitle;

  @HiveField(3)
  String email;

  @HiveField(4)
  String phone;

  @HiveField(5)
  String address;

  @HiveField(6)
  String summary;

  @HiveField(7)
  List<String> skills;

  @HiveField(8)
  List<Education> education;

  @HiveField(9)
  List<Experience> experience;

  @HiveField(10)
  DateTime createdAt;

  @HiveField(11)
  DateTime updatedAt;

  Resume({
    required this.id,
    required this.name,
    required this.profileTitle,
    required this.email,
    required this.phone,
    required this.address,
    required this.summary,
    required this.skills,
    required this.education,
    required this.experience,
    required this.createdAt,
    required this.updatedAt,
  });

  Resume copyWith({
    String? id,
    String? name,
    String? profileTitle,
    String? email,
    String? phone,
    String? address,
    String? summary,
    List<String>? skills,
    List<Education>? education,
    List<Experience>? experience,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Resume(
      id: id ?? this.id,
      name: name ?? this.name,
      profileTitle: profileTitle ?? this.profileTitle,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      summary: summary ?? this.summary,
      skills: skills ?? this.skills,
      education: education ?? this.education,
      experience: experience ?? this.experience,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
