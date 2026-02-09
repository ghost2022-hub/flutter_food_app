import 'package:flutter_riverpod/legacy.dart';
import 'package:hungry/core/utils/pref_helper.dart';
import 'package:hungry/features/auth/data/auth_repo.dart';
import 'package:hungry/features/auth/data/profile_state.dart';

class ProfileNotifier extends StateNotifier<ProfileState> {
  final AuthRepo authRepo;
  ProfileNotifier(this.authRepo) : super(ProfileState());

  Future<void> autoLogin() async {
    state = state.copyWith(isLoading: true);
    final token = await PrefHelper.getToken();
    if (token == null || token == 'guest') {
      state = state.copyWith(isGuest: true);
    }
    state = state.copyWith(isGuest: false, isLoading: false);
    getProfileData();
  }

  Future<void> getProfileData() async {
    if (state.isGuest == false) {
      try {
        state = state.copyWith(isLoading: true);
        final res = await authRepo.getProfileData();
        state = state.copyWith(isLoading: false, user: res);
      } catch (e) {
        state = state.copyWith(isLoading: false, error: e.toString());
      }
    }
  }

  Future<void> saveProfileData(
    String name,
    String email,
    String address,
    String visa,
  ) async {
    try {
      await authRepo.updateProfileData(name, email, address, visa);
      getProfileData();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }
}

final profileDataProvider =
    StateNotifierProvider<ProfileNotifier, ProfileState>((ref) {
      return ProfileNotifier(AuthRepo());
    });
