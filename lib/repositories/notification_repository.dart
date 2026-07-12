import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/notification_item.dart';
import '../services/firebase_providers.dart';

class NotificationRepository {
  final FirebaseFirestore _db;
  NotificationRepository(this._db);
  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.notifications);

  Future<void> push(AppNotification n) async {
    final id = n.id.isEmpty ? const Uuid().v4() : n.id;
    await _col.doc(id).set(AppNotification(
          id: id,
          userId: n.userId,
          type: n.type,
          title: n.title,
          body: n.body,
          data: n.data,
          read: false,
          createdAt: DateTime.now(),
        ).toMap());
  }

  List<AppNotification> _sortedByCreatedAtDesc(List<AppNotification> items) {
    items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Stream<List<AppNotification>> watch(String userId) => _col
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => _sortedByCreatedAtDesc(
            s.docs.map((d) => AppNotification.fromMap(d.data())).toList(),
          ))
      .map((items) => items.take(100).toList());

  Future<void> markRead(String id) => _col.doc(id).update({'read': true});

  Future<void> markAllRead(String userId) async {
    final snap = await _col.where('userId', isEqualTo: userId).get();
    final unread = snap.docs.where((doc) {
      final data = doc.data();
      return data['read'] != true;
    }).toList();
    if (unread.isEmpty) return;
    final batch = _db.batch();
    for (final doc in unread) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => NotificationRepository(ref.read(firestoreProvider)),
);
