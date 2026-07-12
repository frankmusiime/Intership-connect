import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/chat_message.dart';
import '../models/notification_item.dart';
import 'notification_repository.dart';
import '../services/firebase_providers.dart';

class ChatRepository {
  final FirebaseFirestore _db;
  ChatRepository(this._db);
  CollectionReference<Map<String, dynamic>> get _chats =>
      _db.collection('chats');

  String _idFor(String a, String b) {
    final s = [a, b]..sort();
    return '${s[0]}_${s[1]}';
  }

  Future<String> ensureThread({
    required String me,
    required String other,
    required Map<String, String> names,
    required Map<String, String?> photos,
  }) async {
    final id = _idFor(me, other);
    final doc = _chats.doc(id);
    final snap = await doc.get();
    if (!snap.exists) {
      final t = ChatThread(
        id: id,
        participants: [me, other],
        participantNames: names,
        participantPhotos: photos,
        unread: {me: 0, other: 0},
      );
      await doc.set(t.toMap());
    }
    return id;
  }

  Stream<List<ChatThread>> watchThreads(String me) {
    return Stream<List<ChatThread>>.multi((controller) async {
      StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subscription;

      Future<void> startFallback() async {
        await subscription?.cancel();
        subscription =
            _chats.where('participants', arrayContains: me).snapshots().listen(
          (snapshot) {
            final threads =
                snapshot.docs.map((d) => ChatThread.fromMap(d.data())).toList();
            threads.sort((a, b) => (b.lastMessageAt ??
                    DateTime.fromMillisecondsSinceEpoch(0))
                .compareTo(
                    a.lastMessageAt ?? DateTime.fromMillisecondsSinceEpoch(0)));
            controller.add(threads);
          },
          onError: controller.addError,
        );
      }

      subscription = _chats
          .where('participants', arrayContains: me)
          .orderBy('lastMessageAt', descending: true)
          .snapshots()
          .listen(
        (snapshot) {
          controller.add(
            snapshot.docs.map((d) => ChatThread.fromMap(d.data())).toList(),
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          final errorText = error.toString();
          if (errorText.contains('failed-precondition') ||
              errorText.contains('requires an index')) {
            unawaited(startFallback());
            return;
          }
          controller.addError(error, stackTrace);
        },
      );

      controller.onCancel = () => subscription?.cancel();
    });
  }

  Stream<List<ChatMessage>> watchMessages(String chatId) => _chats
      .doc(chatId)
      .collection('messages')
      .orderBy('createdAt')
      .snapshots()
      .map((s) => s.docs.map((d) => ChatMessage.fromMap(d.data())).toList());

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final id = const Uuid().v4();
    final msg = ChatMessage(
        id: id, senderId: senderId, text: text, createdAt: DateTime.now());
    final batch = _db.batch();
    batch.set(_chats.doc(chatId).collection('messages').doc(id), msg.toMap());
    batch.update(_chats.doc(chatId), {
      'lastMessage': text,
      'lastSenderId': senderId,
      'lastMessageAt': Timestamp.now(),
      'unread.$receiverId': FieldValue.increment(1),
    });
    await batch.commit();

    final thread = await _chats.doc(chatId).get();
    final threadData = thread.data() ?? {};
    final participantNames = Map<String, String>.from(
      threadData['participantNames'] as Map? ?? {},
    );
    final senderName = participantNames[senderId] ?? 'Someone';
    await NotificationRepository(_db).push(AppNotification(
      id: '',
      userId: receiverId,
      type: AppNotificationType.message,
      title: 'New message from $senderName',
      body: text,
      data: {'chatId': chatId, 'senderId': senderId},
      createdAt: DateTime.now(),
    ));
  }

  Future<void> markRead(String chatId, String me) =>
      _chats.doc(chatId).update({'unread.$me': 0});
}

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(ref.read(firestoreProvider)),
);
