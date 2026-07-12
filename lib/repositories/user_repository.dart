import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';
import '../models/app_user.dart';
import '../services/firebase_providers.dart';

class UserRepository {
  final FirebaseFirestore _db;
  UserRepository(this._db);

  Future<void> updateProfile(AppUser user) => _db
      .collection(FirestorePaths.users)
      .doc(user.uid)
      .set(user.toMap(), SetOptions(merge: true));

  Stream<AppUser?> watchUser(String uid) => _db
      .collection(FirestorePaths.users)
      .doc(uid)
      .snapshots()
      .map((s) => s.exists ? AppUser.fromMap(s.data()!) : null);

  Future<AppUser?> getUser(String uid) async {
    final s = await _db.collection(FirestorePaths.users).doc(uid).get();
    return s.exists ? AppUser.fromMap(s.data()!) : null;
  }

  Future<void> addFcmToken(String uid, String token) =>
      _db.collection(FirestorePaths.users).doc(uid).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
      });
}

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepository(ref.read(firestoreProvider)),
);
