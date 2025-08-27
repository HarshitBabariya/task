// FILE: lib/views/user_detail/user_detail_bloc.dart

import 'dart:async';
import 'package:task/views/user_details/user_detail_event.dart';
import 'package:task/views/user_details/user_detail_repo.dart';
import 'package:task/views/user_details/user_detail_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserDetailBloc extends Bloc<UserDetailEvent, UserDetailState> {
  final UserDetailRepo _repo = UserDetailRepo();

  UserDetailBloc() : super(UserDetailState()) {
    on<FetchSingleUser>(_fetchSingleUser);
    on<AddUserToFirebase>(_addUserToFirebase);
    on<UpdateUserInFirebase>(_updateUserInFirebase);
    on<DeleteUserFromFirebase>(_deleteUserFromFirebase);
  }

  FutureOr<void> _fetchSingleUser(
      FetchSingleUser event,
      Emitter<UserDetailState> emit,
      ) async {
    emit(state.copyWith(userDetailStatus: UserDetailStatus.loading));
    try {
      final response = await _repo.fetchSingleUserAPI(userId: event.userId);
      if (response.success && response.data != null) {
        emit(state.copyWith(
          userDetailStatus: UserDetailStatus.loaded,
          user: response.data,
        ));
      } else {
        emit(state.copyWith(
          userDetailStatus: UserDetailStatus.failed,
          message: response.message,
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        userDetailStatus: UserDetailStatus.failed,
        message: e.toString(),
      ));
    }
  }

  FutureOr<void> _handleFirebaseOperation(
      Future<void> Function() operation,
      Emitter<UserDetailState> emit,
      String successMessage,
      ) async {
    emit(state.copyWith(firebaseStatus: FirebaseStatus.loading));
    try {
      await operation();
      emit(state.copyWith(
        firebaseStatus: FirebaseStatus.success,
        message: successMessage,
      ));
    } catch (e) {
      emit(state.copyWith(
        firebaseStatus: FirebaseStatus.failed,
        message: e.toString(),
      ));
    }
  }

  FutureOr<void> _addUserToFirebase(
      AddUserToFirebase event,
      Emitter<UserDetailState> emit,
      ) async {
    await _handleFirebaseOperation(
          () => _repo.addOrUpdateUserInFirebase(event.user),
      emit,
      'User added to Firebase successfully!',
    );
    emit(state.copyWith(isUserInFirebase: true));
  }

  FutureOr<void> _updateUserInFirebase(
      UpdateUserInFirebase event,
      Emitter<UserDetailState> emit,
      ) async {
    await _handleFirebaseOperation(
          () => _repo.addOrUpdateUserInFirebase(event.user),
      emit,
      'User updated in Firebase successfully!',
    );
    emit(state.copyWith(isUserInFirebase: true));
  }

  FutureOr<void> _deleteUserFromFirebase(
      DeleteUserFromFirebase event,
      Emitter<UserDetailState> emit,
      ) async {
    await _handleFirebaseOperation(
          () => _repo.deleteUserFromFirebase(event.userId),
      emit,
      'User deleted from Firebase successfully!',
    );
    emit(state.copyWith(isUserInFirebase: false));
  }

}