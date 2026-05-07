import 'package:hive/hive.dart';

part 'job_application_model.g.dart';

enum ApplicationStatus {
  applied,
  shortlisted,
  interviewScheduled,
  rejected,
  selected,
}

@HiveType(typeId: 3)
class JobApplication extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String companyName;

  @HiveField(2)
  String jobRole;

  @HiveField(3)
  DateTime dateApplied;

  @HiveField(4)
  String resumeId;

  @HiveField(5)
  String resumeName;

  @HiveField(6)
  int statusIndex; // 0=applied, 1=shortlisted, 2=interview, 3=rejected, 4=selected

  @HiveField(7)
  String? notes;

  @HiveField(8)
  String? jobUrl;

  @HiveField(9)
  DateTime createdAt;

  @HiveField(10)
  DateTime updatedAt;

  JobApplication({
    required this.id,
    required this.companyName,
    required this.jobRole,
    required this.dateApplied,
    required this.resumeId,
    required this.resumeName,
    required this.statusIndex,
    this.notes,
    this.jobUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  ApplicationStatus get status => ApplicationStatus.values[statusIndex];

  set status(ApplicationStatus s) {
    statusIndex = s.index;
  }

  String get statusLabel {
    switch (status) {
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.shortlisted:
        return 'Shortlisted';
      case ApplicationStatus.interviewScheduled:
        return 'Interview Scheduled';
      case ApplicationStatus.rejected:
        return 'Rejected';
      case ApplicationStatus.selected:
        return 'Selected';
    }
  }

  JobApplication copyWith({
    String? id,
    String? companyName,
    String? jobRole,
    DateTime? dateApplied,
    String? resumeId,
    String? resumeName,
    int? statusIndex,
    String? notes,
    String? jobUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JobApplication(
      id: id ?? this.id,
      companyName: companyName ?? this.companyName,
      jobRole: jobRole ?? this.jobRole,
      dateApplied: dateApplied ?? this.dateApplied,
      resumeId: resumeId ?? this.resumeId,
      resumeName: resumeName ?? this.resumeName,
      statusIndex: statusIndex ?? this.statusIndex,
      notes: notes ?? this.notes,
      jobUrl: jobUrl ?? this.jobUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
