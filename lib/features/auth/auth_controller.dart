import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/app_user.dart';
import '../../models/user_role.dart';
import '../../repositories/auth_repository.dart';

class AuthController extends AsyncNotifier<AppUser?> {
  @override
  Future<AppUser?> build() async {
    try {
      final repo = ref.watch(authRepositoryProvider);
      final user = await repo.currentAppUser();
      debugPrint('AuthController: User loaded - ${user?.email ?? "null"}');
      
      // Listen to auth state changes to update when user logs in/out
      final sub = repo.authStateChanges().listen((_) {
        // Don't invalidate self, just let the stream provider handle updates
        debugPrint('AuthController: Auth state changed');
      });
      ref.onDispose(sub.cancel);
      
      return user;
    } catch (e, st) {
      debugPrint('AuthController: Error loading user - $e\n$st');
      return null;
    }
  }

  Future<void> signUp({
    required String email, required String password,
    required String fullName, required UserRole role,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(authRepositoryProvider)
      .signUpEmail(email: email, password: password, fullName: fullName, role: role));
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() =>
      ref.read(authRepositoryProvider).signInEmail(email, password));
  }

  Future<void> signInGoogle({UserRole roleOnCreate = UserRole.student}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() =>
      ref.read(authRepositoryProvider).signInGoogle(roleOnCreate: roleOnCreate));
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(null);
  }
}

final authControllerProvider = AsyncNotifierProvider<AuthController, AppUser?>(AuthController.new);
