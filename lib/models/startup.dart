import 'package:cloud_firestore/cloud_firestore.dart';

enum StartupStatus { pending, approved, rejected, suspended;
  String get value => name;
  static StartupStatus fromString(String? s) =>
      StartupStatus.values.firstWhere((e) => e.value == s, orElse: () => StartupStatus.pending);
}

class Startup {
  final String id;
  final String founderId;
  final String name;
  final String description;
  final String? logoUrl;
  final String? bannerUrl;
  final String? website;
  final String? location;
  final String industry;
  final String? mission;
  final String? vision;
  final List<Map<String, dynamic>> team;
  final Map<String, String> socials;
  final StartupStatus status;
  final String? rejectionReason;
  final DateTime createdAt;
  final DateTime? approvedAt;

  const Startup({
    required this.id,
    required this.founderId,
    required this.name,
    required this.description,
    required this.industry,
    required this.createdAt,
    this.logoUrl, this.bannerUrl, this.website, this.location,
    this.mission, this.vision,
    this.team = const [],
    this.socials = const {},
    this.status = StartupStatus.pending,
    this.rejectionReason,
    this.approvedAt,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'founderId': founderId, 'name': name, 'description': description,
    'logoUrl': logoUrl, 'bannerUrl': bannerUrl, 'website': website,
    'location': location, 'industry': industry, 'mission': mission, 'vision': vision,
    'team': team, 'socials': socials,
    'status': status.value, 'rejectionReason': rejectionReason,
    'createdAt': Timestamp.fromDate(createdAt),
    'approvedAt': approvedAt == null ? null : Timestamp.fromDate(approvedAt!),
    'nameLower': name.toLowerCase(),
  };

  factory Startup.fromMap(Map<String, dynamic> m) => Startup(
    id: m['id'] as String,
    founderId: m['founderId'] as String,
    name: m['name'] as String,
    description: m['description'] as String? ?? '',
    industry: m['industry'] as String? ?? 'Other',
    logoUrl: m['logoUrl'] as String?, bannerUrl: m['bannerUrl'] as String?,
    website: m['website'] as String?, location: m['location'] as String?,
    mission: m['mission'] as String?, vision: m['vision'] as String?,
    team: List<Map<String, dynamic>>.from(m['team'] as List? ?? []),
    socials: Map<String, String>.from(m['socials'] as Map? ?? {}),
    status: StartupStatus.fromString(m['status'] as String?),
    rejectionReason: m['rejectionReason'] as String?,
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    approvedAt: (m['approvedAt'] as Timestamp?)?.toDate(),
  );
}
