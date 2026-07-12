import 'package:cloud_firestore/cloud_firestore.dart';

class ChatThread {
  final String id;
  final List<String> participants;
  final Map<String, String> participantNames;
  final Map<String, String?> participantPhotos;
  final String? lastMessage;
  final String? lastSenderId;
  final DateTime? lastMessageAt;
  final Map<String, int> unread;

  const ChatThread({
    required this.id, required this.participants,
    required this.participantNames, required this.participantPhotos,
    this.lastMessage, this.lastSenderId, this.lastMessageAt,
    this.unread = const {},
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'participants': participants,
    'participantNames': participantNames,
    'participantPhotos': participantPhotos,
    'lastMessage': lastMessage,
    'lastSenderId': lastSenderId,
    'lastMessageAt': lastMessageAt == null ? null : Timestamp.fromDate(lastMessageAt!),
    'unread': unread,
  };

  factory ChatThread.fromMap(Map<String, dynamic> m) => ChatThread(
    id: m['id'] as String,
    participants: List<String>.from(m['participants'] as List? ?? []),
    participantNames: Map<String, String>.from(m['participantNames'] as Map? ?? {}),
    participantPhotos: Map<String, String?>.from(m['participantPhotos'] as Map? ?? {}),
    lastMessage: m['lastMessage'] as String?,
    lastSenderId: m['lastSenderId'] as String?,
    lastMessageAt: (m['lastMessageAt'] as Timestamp?)?.toDate(),
    unread: Map<String, int>.from(m['unread'] as Map? ?? {}),
  );
}

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final bool read;
  const ChatMessage({
    required this.id, required this.senderId, required this.text,
    required this.createdAt, this.read = false,
  });

  Map<String, dynamic> toMap() => {
    'id': id, 'senderId': senderId, 'text': text,
    'createdAt': Timestamp.fromDate(createdAt), 'read': read,
  };

  factory ChatMessage.fromMap(Map<String, dynamic> m) => ChatMessage(
    id: m['id'] as String,
    senderId: m['senderId'] as String,
    text: m['text'] as String? ?? '',
    createdAt: (m['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    read: m['read'] as bool? ?? false,
  );
}
