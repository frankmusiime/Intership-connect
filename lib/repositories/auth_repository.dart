import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/constants/app_constants.dart';
import '../core/errors/exception_handler.dart';
import '../core/errors/failures.dart';
import '../models/app_user.dart';
import '../models/user_role.dart';
import '../services/firebase_providers.dart';

class AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  AuthRepository(this._auth, this._db);

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<AppUser> signUpEmail({
    required String email,
    required String password,
    required String fullName,
    required UserRole role,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      await cred.user!.updateDisplayName(fullName);
      await cred.user!.sendEmailVerification();
      final user = AppUser(
        uid: cred.user!.uid,
        email: email,
        fullName: fullName,
        role: role,
        createdAt: DateTime.now(),
        emailVerified: cred.user!.emailVerified,
      );
      await _db
          .collection(FirestorePaths.users)
          .doc(user.uid)
          .set(user.toMap());
      return user;
    } catch (e) {
      throw ExceptionHandler.handle(e);
    }
  }

  Future<AppUser> signInEmail(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return _fetchUser(cred.user!.uid);
    } catch (e) {
      throw ExceptionHandler.handle(e);
    }
  }

  Future<AppUser> signInGoogle(
      {UserRole roleOnCreate = UserRole.student}) async {
    try {
      final g = await GoogleSignIn().signIn();
      if (g == null) throw const AuthFailure('Sign in cancelled');
      final gAuth = await g.authentication;
      final cred = GoogleAuthProvider.credential(
          accessToken: gAuth.accessToken, idToken: gAuth.idToken);
      final res = await _auth.signInWithCredential(cred);
      final uid = res.user!.uid;
      final snap = await _db.collection(FirestorePaths.users).doc(uid).get();
      if (!snap.exists) {
        final user = AppUser(
          uid: uid,
          email: res.user!.email ?? '',
          fullName: res.user!.displayName ?? '',
          role: roleOnCreate,
          createdAt: DateTime.now(),
          emailVerified: res.user!.emailVerified,
          photoUrl: res.user!.photoURL,
        );
        await _db.collection(FirestorePaths.users).doc(uid).set(user.toMap());
        return user;
      }
      return AppUser.fromMap(snap.data()!);
    } catch (e) {
      throw ExceptionHandler.handle(e);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw ExceptionHandler.handle(e);
    }
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut();
    } catch (_) {
      // Ignore errors if user didn't sign in with Google
    }
    await _auth.signOut();
  }

  Future<AppUser> _fetchUser(String uid) async {
    final snap = await _db.collection(FirestorePaths.users).doc(uid).get();
    if (!snap.exists) throw const AuthFailure('User profile not found.');
    return AppUser.fromMap(snap.data()!);
  }

  Future<AppUser?> currentAppUser() async {
    final u = _auth.currentUser;
    if (u == null) return null;
    final snap = await _db.collection(FirestorePaths.users).doc(u.uid).get();
    if (!snap.exists) return null;
    return AppUser.fromMap(snap.data()!);
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(
      ref.read(firebaseAuthProvider), ref.read(firestoreProvider)),
);

final authStateProvider = StreamProvider<User?>(
  (ref) => ref.read(authRepositoryProvider).authStateChanges(),
);

final currentAppUserProvider = FutureProvider<AppUser?>((ref) async {
  ref.watch(authStateProvider);
  return ref.read(authRepositoryProvider).currentAppUser();
});
