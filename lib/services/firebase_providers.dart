import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../firebase_options.dart';

final firebaseAuthProvider =
    Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);
final firestoreProvider =
    Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
final storageProvider = Provider<FirebaseStorage>((ref) {
  final bucket = DefaultFirebaseOptions.currentPlatform.storageBucket;
  if (bucket == null || bucket.isEmpty) {
    return FirebaseStorage.instance;
  }
  return FirebaseStorage.instanceFor(bucket: bucket);
});
