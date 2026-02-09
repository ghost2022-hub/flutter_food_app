import 'package:hungry/features/auth/data/user_model.dart';

class ProfileState {
  final UserModel? user;
  final bool isLoading;
  final String? error;
  final bool isGuest;

  ProfileState({
    this.user,
    this.error,
    this.isLoading = false,
    this.isGuest = true,
  });

  ProfileState copyWith({
    UserModel? user,
    bool? isLoading,
    String? error,
    bool? isGuest,
  }) {
    return ProfileState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isGuest: isGuest ?? this.isGuest,
    );
  }
}
