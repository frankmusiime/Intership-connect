import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_role.dart';

class AppUser {
  final String uid;
  final String email;
  final String fullName;
  final UserRole role;
  final String? photoUrl;
  final String? phone;
  final String? bio;
  final List<String> skills;
  final String? cvUrl;
  final String? portfolioUrl;
  final String? linkedIn;
  final String? github;
  final List<Map<String, dynamic>> education;
  final List<Map<String, dynamic>> experience;
  final List<Map<String, dynamic>> projects;
  final List<String> interests;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool emailVerified;
  final List<String> fcmTokens;

  const AppUser({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.role,
    this.photoUrl,
    this.phone,
    this.bio,
    this.skills = const [],
    this.cvUrl,
    this.portfolioUrl,
    this.linkedIn,
    this.github,
    this.education = const [],
    this.experience = const [],
    this.projects = const [],
    this.interests = const [],
    required this.createdAt,
    this.updatedAt,
    this.emailVerified = false,
    this.fcmTokens = const [],
  });

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'email': email,
    'fullName': fullName,
    'role': role.value,
    'photoUrl': photoUrl,
    'phone': phone,
    'bio': bio,
    'skills': skills,
    'cvUrl': cvUrl,
    'portfolioUrl': portfolioUrl,
    'linkedIn': linkedIn,
    'github': github,
    'education': education,
    'experience': experience,
    'projects': projects,
    'interests': interests,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': updatedAt == null ? null : Timestamp.fromDate(updatedAt!),
    'emailVerified': emailVerified,
    'fcmTokens': fcmTokens,
  };

  factory AppUser.fromMap(Map<String, dynamic> m) => AppUser(
    uid: m['uid'] as String,
    email: m['email'] as String,
    fullName: m['fullName'] as String? ?? '',
    role: UserRole.fromString(m['role'] as String?),
    photoUrl: m['photoUrl'] as String?,
    phone: m['phone'] as String?,
    bio: m['bio'] as String?,
    skills: List<String>.from(m['skills'] as List? ?? []),
    cvUrl: m['cvUrl'] as String?,
    portfolioUrl: m['portfolioUrl'] as String?,
    linkedIn: m['linkedIn'] as String?,
    github: m['github'] as String?,
    education: List<Map<String, dynamic>>.from(m['education'] as List? ?? []),
    experience: List<Map<String, dynamic>>.from(m['experience'] as List? ?? []),
    projects: List<Map<String, dynamic>>.from(m['projects'] as List? ?? []),
    interests: List<String>.from(m['interests'] as List? ?? []),
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    updatedAt: (m['updatedAt'] as Timestamp?)?.toDate(),
    emailVerified: m['emailVerified'] as bool? ?? false,
    fcmTokens: List<String>.from(m['fcmTokens'] as List? ?? []),
  );

  AppUser copyWith({
    String? fullName, String? photoUrl, String? phone, String? bio,
    List<String>? skills, String? cvUrl, String? portfolioUrl,
    String? linkedIn, String? github,
    List<Map<String, dynamic>>? education,
    List<Map<String, dynamic>>? experience,
    List<Map<String, dynamic>>? projects,
    List<String>? interests, bool? emailVerified, List<String>? fcmTokens,
  }) => AppUser(
    uid: uid, email: email, role: role, createdAt: createdAt,
    fullName: fullName ?? this.fullName,
    photoUrl: photoUrl ?? this.photoUrl,
    phone: phone ?? this.phone,
    bio: bio ?? this.bio,
    skills: skills ?? this.skills,
    cvUrl: cvUrl ?? this.cvUrl,
    portfolioUrl: portfolioUrl ?? this.portfolioUrl,
    linkedIn: linkedIn ?? this.linkedIn,
    github: github ?? this.github,
    education: education ?? this.education,
    experience: experience ?? this.experience,
    projects: projects ?? this.projects,
    interests: interests ?? this.interests,
    emailVerified: emailVerified ?? this.emailVerified,
    fcmTokens: fcmTokens ?? this.fcmTokens,
    updatedAt: DateTime.now(),
  );
}
