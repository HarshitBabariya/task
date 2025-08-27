import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nb_utils/nb_utils.dart'; // For AppButton
import 'package:task/common/widget/common_image_view.dart';
import 'package:task/common/widget/common_snackbar.dart';
import 'package:task/const/const_color.dart';
import 'package:task/views/home/home_model.dart';
import 'user_detail_bloc.dart';
import 'user_detail_event.dart';
import 'user_detail_state.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key});

  static Widget builder({required int userId}) {
    return BlocProvider(
      create: (context) =>
          UserDetailBloc()..add(FetchSingleUser(userId: userId)),
      child: const UserDetailScreen(),
    );
  }

  Future<User?> _showEditUserDialog(BuildContext context, User user) async {
    final nameController = TextEditingController(text: user.firstName ?? "");
    final emailController = TextEditingController(text: user.email ?? "");
    final avatarController = TextEditingController(text: user.avatar ?? "");

    return await showDialog<User>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text("Edit User"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: nameController,
                textFieldType: TextFieldType.NAME,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: emailController,
                textFieldType: TextFieldType.EMAIL,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              const SizedBox(height: 12),
              AppTextField(
                controller: avatarController,
                textFieldType: TextFieldType.URL,
                decoration: const InputDecoration(labelText: "Avatar URL"),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                final updatedUser = user.copyWith(
                  firstName: nameController.text,
                  email: emailController.text,
                  avatar: avatarController.text,
                );
                Navigator.pop(context, updatedUser);
              },
              child: const Text("Save"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserDetailBloc, UserDetailState>(
      listener: (context, state) {
        if (state.firebaseStatus == FirebaseStatus.success) {
          showCommonSnackbar(
            context: context,
            title: state.message ?? "Success!",
            isError: false,
          );
        } else if (state.firebaseStatus == FirebaseStatus.failed) {
          showCommonSnackbar(
            context: context,
            title: state.message ?? "An error occurred.",
            isError: true,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("User Details"),
          centerTitle: true,
          backgroundColor: AppColors.primaryColor,
          elevation: 0,
        ),
        body: BlocBuilder<UserDetailBloc, UserDetailState>(
          builder: (context, state) {
            if (state.userDetailStatus == UserDetailStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.userDetailStatus == UserDetailStatus.failed ||
                state.user == null) {
              return Center(
                child: Text(state.message ?? "Failed to load user data."),
              );
            }

            final user = state.user!;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  /// Profile Card
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          ClipOval(
                            child: CommonImageView(
                              imagePath: user.avatar ?? "",
                              source: ImageSource.network,
                              height: 120,
                              width: 120,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${user.firstName ?? ""} ${user.lastName ?? ""}',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            user.email ?? "No email",
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: Colors.grey[700]),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'User ID: ${user.id}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  if (state.firebaseStatus == FirebaseStatus.loading)
                    Center(child: const CircularProgressIndicator())
                  else
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [

                        AppButton(
                          text: 'Add User to Firebase',
                          color: Colors.green,
                          textColor: Colors.white,
                          shapeBorder: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onTap: state.isUserInFirebase
                              ? null
                              : () {
                            context.read<UserDetailBloc>().add(
                              AddUserToFirebase(user: user),
                            );
                          },
                        ),
                        const SizedBox(height: 14),

                        AppButton(
                          text: 'Update User in Firebase',
                          color: Colors.blue,
                          textColor: Colors.white,
                          shapeBorder: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onTap: state.isUserInFirebase
                              ? () async {
                            final updatedUser = await _showEditUserDialog(context, user);
                            if (updatedUser != null) {
                              context.read<UserDetailBloc>().add(
                                UpdateUserInFirebase(user: updatedUser),
                              );
                            }
                          }
                              : null,
                        ),
                        const SizedBox(height: 14),

                        AppButton(
                          text: 'Delete User from Firebase',
                          color: Colors.red,
                          textColor: Colors.white,
                          shapeBorder: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          onTap: state.isUserInFirebase
                              ? () {
                            context.read<UserDetailBloc>().add(
                              DeleteUserFromFirebase(userId: user.id!),
                            );
                          }
                              : null,
                        ),
                      ],
                    ),

                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
