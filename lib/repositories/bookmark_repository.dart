import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/firestore_ids.dart';
import '../models/bookmark.dart';
import '../services/firebase_providers.dart';

class BookmarkRepository {
  final FirebaseFirestore _db;
  BookmarkRepository(this._db);
  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(FirestorePaths.bookmarks);

  Stream<List<Bookmark>> watch(String userId) => _col
      .where('userId', isEqualTo: userId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map((d) => Bookmark.fromMap(d.data())).toList());

  Future<void> add(String userId, String internshipId) async {
    final id = createBookmarkId(userId, internshipId);
    final b = Bookmark(
        id: id,
        userId: userId,
        internshipId: internshipId,
        createdAt: DateTime.now());
    await _col.doc(id).set(b.toMap(), SetOptions(merge: true));
  }

  Future<void> remove(String bookmarkId) => _col.doc(bookmarkId).delete();

  Future<bool> isBookmarked(String userId, String internshipId) async {
    final s = await _col
        .where('userId', isEqualTo: userId)
        .where('internshipId', isEqualTo: internshipId)
        .limit(1)
        .get();
    return s.docs.isNotEmpty;
  }
}

final bookmarkRepositoryProvider = Provider<BookmarkRepository>(
  (ref) => BookmarkRepository(ref.read(firestoreProvider)),
);
