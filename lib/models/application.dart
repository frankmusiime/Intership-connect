import 'package:cloud_firestore/cloud_firestore.dart';

enum ApplicationStatus { applied, reviewed, interview, accepted, rejected;
  String get value => name;
  String get label => name[0].toUpperCase() + name.substring(1);
  static ApplicationStatus fromString(String? s) =>
    ApplicationStatus.values.firstWhere((e) => e.value == s, orElse: () => ApplicationStatus.applied);
}

class Application {
  final String id;
  final String internshipId;
  final String internshipTitle;
  final String startupId;
  final String founderId;
  final String studentId;
  final String studentName;
  final String? studentPhotoUrl;
  final String? cvUrl;
  final String? coverLetter;
  final String? portfolioUrl;
  final ApplicationStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Application({
    required this.id, required this.internshipId, required this.internshipTitle,
    required this.startupId, required this.founderId,
    required this.studentId, required this.studentName, required this.createdAt,
    this.studentPhotoUrl, this.cvUrl, this.coverLetter, this.portfolioUrl,
    this.status = ApplicationStatus.applied,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'internshipId': internshipId, 'internshipTitle': internshipTitle,
    'startupId': startupId, 'founderId': founderId,
    'studentId': studentId, 'studentName': studentName,
    'studentPhotoUrl': studentPhotoUrl,
    'cvUrl': cvUrl, 'coverLetter': coverLetter, 'portfolioUrl': portfolioUrl,
    'status': status.value,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': updatedAt == null ? null : Timestamp.fromDate(updatedAt!),
  };

  factory Application.fromMap(Map<String, dynamic> m) => Application(
    id: m['id'] as String,
    internshipId: m['internshipId'] as String,
    internshipTitle: m['internshipTitle'] as String? ?? '',
    startupId: m['startupId'] as String,
    founderId: m['founderId'] as String,
    studentId: m['studentId'] as String,
    studentName: m['studentName'] as String? ?? '',
    studentPhotoUrl: m['studentPhotoUrl'] as String?,
    cvUrl: m['cvUrl'] as String?,
    coverLetter: m['coverLetter'] as String?,
    portfolioUrl: m['portfolioUrl'] as String?,
    status: ApplicationStatus.fromString(m['status'] as String?),
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
  );

  Application copyWith({ApplicationStatus? status}) => Application(
    id: id, internshipId: internshipId, internshipTitle: internshipTitle,
    startupId: startupId, founderId: founderId,
    studentId: studentId, studentName: studentName, createdAt: createdAt,
    studentPhotoUrl: studentPhotoUrl,
    cvUrl: cvUrl, coverLetter: coverLetter, portfolioUrl: portfolioUrl,
    status: status ?? this.status, updatedAt: DateTime.now(),
  );
}
