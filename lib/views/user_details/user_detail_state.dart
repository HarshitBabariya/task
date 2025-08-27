// FILE: lib/views/user_detail/user_detail_state.dart

import 'package:task/views/home/home_model.dart';

enum UserDetailStatus { initial, loading, loaded, failed }
enum FirebaseStatus { initial, loading, success, failed }

class UserDetailState {
  final User? user;
  final UserDetailStatus userDetailStatus;
  final FirebaseStatus firebaseStatus;
  final String? message;
  final bool isUserInFirebase;

  UserDetailState({
    this.user,
    this.userDetailStatus = UserDetailStatus.initial,
    this.firebaseStatus = FirebaseStatus.initial,
    this.message,
    this.isUserInFirebase = false,
  });

  UserDetailState copyWith({
    User? user,
    UserDetailStatus? userDetailStatus,
    FirebaseStatus? firebaseStatus,
    String? message,
    bool? isUserInFirebase,
  }) {
    return UserDetailState(
      user: user ?? this.user,
      userDetailStatus: userDetailStatus ?? this.userDetailStatus,
      firebaseStatus: firebaseStatus ?? this.firebaseStatus,
      message: message ?? this.message,
      isUserInFirebase: isUserInFirebase ?? this.isUserInFirebase,
    );
  }
}
