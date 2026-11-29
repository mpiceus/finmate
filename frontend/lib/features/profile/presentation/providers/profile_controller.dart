import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_exception.dart';
import '../../data/profile_repository.dart';
import '../../data/user_profile.dart';

final currentUserProvider = FutureProvider<UserProfile>(
  (ref) => ref.watch(profileRepositoryProvider).getProfile(),
  retry: (_, _) => null,
);

class ProfileMutationState {
  const ProfileMutationState({
    this.submitting = false,
    this.error,
    this.fieldErrors = const {},
    this.unknown = false,
  });
  final bool submitting, unknown;
  final Object? error;
  final Map<String, List<String>> fieldErrors;
}

final profileMutationProvider =
    NotifierProvider<ProfileMutationController, ProfileMutationState>(
      ProfileMutationController.new,
    );

class ProfileMutationController extends Notifier<ProfileMutationState> {
  @override
  ProfileMutationState build() => const ProfileMutationState();

  Future<UserProfile?> update(String fullName) async {
    if (state.submitting) return null;
    state = const ProfileMutationState(submitting: true);
    try {
      final value = await ref
          .read(profileRepositoryProvider)
          .updateProfile(fullName);
      state = const ProfileMutationState();
      ref.invalidate(currentUserProvider);
      return value;
    } catch (error) {
      state = ProfileMutationState(
        error: error,
        fieldErrors: error is ValidationApiException ? error.errors : const {},
        unknown: error is NetworkApiException,
      );
      return null;
    }
  }
}

final passwordMutationProvider =
    NotifierProvider<PasswordMutationController, ProfileMutationState>(
      PasswordMutationController.new,
    );

class PasswordMutationController extends Notifier<ProfileMutationState> {
  @override
  ProfileMutationState build() => const ProfileMutationState();

  Future<bool> change({
    required String currentPassword,
    required String password,
    required String confirmation,
  }) async {
    if (state.submitting) return false;
    state = const ProfileMutationState(submitting: true);
    try {
      await ref.read(profileRepositoryProvider).changePassword({
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': confirmation,
      });
      state = const ProfileMutationState();
      return true;
    } catch (error) {
      state = ProfileMutationState(
        error: error,
        fieldErrors: error is ValidationApiException ? error.errors : const {},
        unknown: error is NetworkApiException,
      );
      return false;
    }
  }
}
