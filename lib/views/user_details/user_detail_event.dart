import 'package:equatable/equatable.dart';
import 'package:task/views/home/home_model.dart'; // <-- Use your actual User model path

abstract class UserDetailEvent extends Equatable {
  const UserDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Fetch single user from API
class FetchSingleUser extends UserDetailEvent {
  final int userId;
  const FetchSingleUser({required this.userId});

  @override
  List<Object?> get props => [userId];
}

/// Add user to Firebase
class AddUserToFirebase extends UserDetailEvent {
  final User user;
  const AddUserToFirebase({required this.user});

  @override
  List<Object?> get props => [user];
}

/// Update user in Firebase
class UpdateUserInFirebase extends UserDetailEvent {
  final User user;
  const UpdateUserInFirebase({required this.user});

  @override
  List<Object?> get props => [user];
}

/// Delete user from Firebase
class DeleteUserFromFirebase extends UserDetailEvent {
  final int userId;
  const DeleteUserFromFirebase({required this.userId});

  @override
  List<Object?> get props => [userId];
}
