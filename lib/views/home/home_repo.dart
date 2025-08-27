import 'package:task/api2/api_service.dart';
import 'package:task/api2/response_model.dart';
import 'package:task/const/const_api.dart';
import 'package:task/views/home/home_model.dart';

class HomeRepo {
  final ApiService _apiService = ApiService();

  Future<ApiResponse<UserModel>> fetchUserAPI({required int page}) async {
    try {
      var response = await _apiService.get(
        "${ConstApi.baseUrl}users?page=$page",
        // queryParameters: {"per_page": 10},
        fromJson: (json) => UserModel.fromJson(json),
      );
      return response;
    } on ApiException catch (e) {
      return ApiResponse.error(e.message, statusCode: e.statusCode);
    }
  }
}
