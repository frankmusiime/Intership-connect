import 'package:cloud_firestore/cloud_firestore.dart';
class Bookmark {
  final String id;
  final String userId;
  final String internshipId;
  final DateTime createdAt;
  const Bookmark({required this.id, required this.userId, required this.internshipId, required this.createdAt});
  Map<String, dynamic> toMap() => {
    'id': id, 'userId': userId, 'internshipId': internshipId,
    'createdAt': Timestamp.fromDate(createdAt),
  };
  factory Bookmark.fromMap(Map<String, dynamic> m) => Bookmark(
    id: m['id'] as String, userId: m['userId'] as String,
    internshipId: m['internshipId'] as String,
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}
