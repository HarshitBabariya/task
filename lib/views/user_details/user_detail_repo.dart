// FILE: lib/views/user_detail/user_detail_repo.dart

import 'package:task/api2/api_service.dart';
import 'package:task/api2/response_model.dart';
import 'package:task/const/const_api.dart';
import 'package:task/service/firebase_service.dart';
import 'package:task/views/home/home_model.dart';

class UserDetailRepo {
  final ApiService _apiService = ApiService();
  final FirebaseService _firebaseService = FirebaseService(); // Instantiate Firebase Service

  /// Fetches a single user from the reqres API.
  Future<ApiResponse<User>> fetchSingleUserAPI({required int userId}) async {
    try {
      var response = await _apiService.get(
        "${ConstApi.baseUrl}users/$userId",
        // The API returns { "data": { ...user_fields } }
        // So we need to extract the user object from the "data" key.
        fromJson: (json) => User.fromJson(json['data']),
      );
      return response;
    } on ApiException catch (e) {
      return ApiResponse.error(e.message, statusCode: e.statusCode);
    }
  }

  /// Adds or updates the user in Firebase.
  Future<void> addOrUpdateUserInFirebase(User user) async {
    await _firebaseService.addOrUpdateUser(user);
  }

  /// Deletes the user from Firebase.
  Future<void> deleteUserFromFirebase(int userId) async {
    await _firebaseService.deleteUser(userId);
  }
}