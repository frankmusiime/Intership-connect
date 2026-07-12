import 'package:cloud_firestore/cloud_firestore.dart';
enum VerificationStatus { pending, approved, rejected;
  String get value => name;
  static VerificationStatus fromString(String? s) =>
    VerificationStatus.values.firstWhere((e) => e.value == s, orElse: () => VerificationStatus.pending);
}
class VerificationRequest {
  final String id;
  final String founderId;
  final String startupId;
  final String startupName;
  final String aluEmail;
  final String businessDescription;
  final List<String> evidenceUrls;
  final VerificationStatus status;
  final String? note;
  final DateTime createdAt;
  final DateTime? reviewedAt;
  const VerificationRequest({
    required this.id, required this.founderId, required this.startupId,
    required this.startupName, required this.aluEmail,
    required this.businessDescription, required this.createdAt,
    this.evidenceUrls = const [], this.status = VerificationStatus.pending,
    this.note, this.reviewedAt,
  });
  Map<String, dynamic> toMap() => {
    'id': id, 'founderId': founderId, 'startupId': startupId,
    'startupName': startupName, 'aluEmail': aluEmail,
    'businessDescription': businessDescription, 'evidenceUrls': evidenceUrls,
    'status': status.value, 'note': note,
    'createdAt': Timestamp.fromDate(createdAt),
    'reviewedAt': reviewedAt == null ? null : Timestamp.fromDate(reviewedAt!),
  };
  factory VerificationRequest.fromMap(Map<String, dynamic> m) => VerificationRequest(
    id: m['id'] as String, founderId: m['founderId'] as String,
    startupId: m['startupId'] as String,
    startupName: m['startupName'] as String? ?? '',
    aluEmail: m['aluEmail'] as String? ?? '',
    businessDescription: m['businessDescription'] as String? ?? '',
    evidenceUrls: List<String>.from(m['evidenceUrls'] as List? ?? []),
    status: VerificationStatus.fromString(m['status'] as String?),
    note: m['note'] as String?,
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    reviewedAt: (m['reviewedAt'] as Timestamp?)?.toDate(),
  );
}
