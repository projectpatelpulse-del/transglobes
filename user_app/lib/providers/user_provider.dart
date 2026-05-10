import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

import '../models/user_model.dart';
import '../services/rest_api_repository.dart';

/// Notifier to manage the User Profile reactively.
class UserProfileNotifier extends AsyncNotifier<UserModel?> {
  @override
  FutureOr<UserModel?> build() async {
    return _fetchProfile();
  }

  /// Fetches the profile from the backend API.
  Future<UserModel?> _fetchProfile() async {
    try {
      final restRepo = ref.read(restApiRepositoryProvider);
      final response = await restRepo.getProfile();

      if (response.success && response.data != null) {
        final userData = response.data!;
        return UserModel(
          id: userData['id']?.toString() ?? userData['_id']?.toString() ?? '',
          firebaseId: userData['firebaseId']?.toString() ?? userData['uid']?.toString() ?? '',
          name: userData['name']?.toString() ?? '',
          email: userData['email']?.toString() ?? '',
          phoneNumber: userData['phone']?.toString() ?? '',
          profilePic: userData['profilePic']?.toString(),
        );
      }
      
      // Fallback to local session if API fails but user is logged in
      final authService = ref.read(authServiceProvider);
      final user = authService.currentUser;
      if (user != null) {
        return UserModel(
          id: user.uid, 
          firebaseId: user.uid,
          email: user.email ?? '',
          name: user.displayName,
          phoneNumber: user.phoneNumber,
        );
      }
      return null;
    } catch (e) {
      debugPrint('Failed to fetch profile via REST: $e');
      return null;
    }
  }

  /// Refreshes the state by manually re-fetching.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchProfile());
  }
}

/// A global provider for the full user profile.
final fullUserProfileProvider = AsyncNotifierProvider.autoDispose<UserProfileNotifier, UserModel?>(() {
  return UserProfileNotifier();
});

/// A compatibility provider for the user's display name.
final userProfileProvider = Provider.autoDispose<AsyncValue<String>>((ref) {
  final fullProfile = ref.watch(fullUserProfileProvider);
  return fullProfile.whenData((user) => user?.name ?? 'Transglobal User');
});
