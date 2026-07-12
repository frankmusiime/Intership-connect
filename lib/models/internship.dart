import 'package:cloud_firestore/cloud_firestore.dart';

enum WorkMode { remote, hybrid, onsite;
  String get value => name;
  static WorkMode fromString(String? s) =>
    WorkMode.values.firstWhere((e) => e.value == s, orElse: () => WorkMode.remote);
}

enum InternshipStatus { draft, active, closed;
  String get value => name;
  static InternshipStatus fromString(String? s) =>
    InternshipStatus.values.firstWhere((e) => e.value == s, orElse: () => InternshipStatus.active);
}

class Internship {
  final String id;
  final String startupId;
  final String startupName;
  final String? startupLogoUrl;
  final String founderId;
  final String title;
  final String description;
  final List<String> responsibilities;
  final List<String> requirements;
  final List<String> requiredSkills;
  final String category;
  final String? location;
  final WorkMode workMode;
  final bool isPaid;
  final String? compensation;
  final String duration;
  final DateTime deadline;
  final InternshipStatus status;
  final int applicationCount;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Internship({
    required this.id, required this.startupId, required this.startupName,
    required this.founderId, required this.title, required this.description,
    required this.category, required this.workMode, required this.isPaid,
    required this.duration, required this.deadline,
    required this.createdAt,
    this.startupLogoUrl,
    this.responsibilities = const [], this.requirements = const [],
    this.requiredSkills = const [],
    this.location, this.compensation,
    this.status = InternshipStatus.active,
    this.applicationCount = 0,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'startupId': startupId, 'startupName': startupName,
    'startupLogoUrl': startupLogoUrl, 'founderId': founderId,
    'title': title, 'titleLower': title.toLowerCase(),
    'description': description,
    'responsibilities': responsibilities, 'requirements': requirements,
    'requiredSkills': requiredSkills.map((s) => s.toLowerCase()).toList(),
    'category': category, 'location': location,
    'workMode': workMode.value, 'isPaid': isPaid, 'compensation': compensation,
    'duration': duration,
    'deadline': Timestamp.fromDate(deadline),
    'status': status.value,
    'applicationCount': applicationCount,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': updatedAt == null ? null : Timestamp.fromDate(updatedAt!),
  };

  factory Internship.fromMap(Map<String, dynamic> m) => Internship(
    id: m['id'] as String,
    startupId: m['startupId'] as String,
    startupName: m['startupName'] as String? ?? '',
    startupLogoUrl: m['startupLogoUrl'] as String?,
    founderId: m['founderId'] as String,
    title: m['title'] as String,
    description: m['description'] as String? ?? '',
    responsibilities: List<String>.from(m['responsibilities'] as List? ?? []),
    requirements: List<String>.from(m['requirements'] as List? ?? []),
    requiredSkills: List<String>.from(m['requiredSkills'] as List? ?? []),
    category: m['category'] as String? ?? 'General',
    location: m['location'] as String?,
    workMode: WorkMode.fromString(m['workMode'] as String?),
    isPaid: m['isPaid'] as bool? ?? false,
    compensation: m['compensation'] as String?,
    duration: m['duration'] as String? ?? '',
    deadline: (m['deadline'] as Timestamp?)?.toDate() ?? DateTime.now().add(const Duration(days: 30)),
    status: InternshipStatus.fromString(m['status'] as String?),
    applicationCount: m['applicationCount'] as int? ?? 0,
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
  );
}
