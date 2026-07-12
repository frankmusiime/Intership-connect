import 'package:cloud_firestore/cloud_firestore.dart';

enum AppNotificationType { application, message, verification, newInternship, system;
  String get value => name;
  static AppNotificationType fromString(String? s) =>
    AppNotificationType.values.firstWhere((e) => e.value == s, orElse: () => AppNotificationType.system);
}

class AppNotification {
  final String id;
  final String userId;
  final AppNotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final bool read;
  final DateTime createdAt;
  const AppNotification({
    required this.id, required this.userId, required this.type,
    required this.title, required this.body, required this.createdAt,
    this.data = const {}, this.read = false,
  });
  Map<String, dynamic> toMap() => {
    'id': id, 'userId': userId, 'type': type.value,
    'title': title, 'body': body, 'data': data, 'read': read,
    'createdAt': Timestamp.fromDate(createdAt),
  };
  factory AppNotification.fromMap(Map<String, dynamic> m) => AppNotification(
    id: m['id'] as String, userId: m['userId'] as String,
    type: AppNotificationType.fromString(m['type'] as String?),
    title: m['title'] as String? ?? '', body: m['body'] as String? ?? '',
    data: Map<String, dynamic>.from(m['data'] as Map? ?? {}),
    read: m['read'] as bool? ?? false,
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}
