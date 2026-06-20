import '../../../../core/networking/api_service.dart';
import '../models/forgot_password_request.dart';
import '../models/forgot_password_response.dart';
import '../models/reset_password_request.dart';
import '../models/reset_password_response.dart';

class ForgotPasswordRepo {
  ForgotPasswordRepo(this._apiService);
  final ApiService _apiService;

  Future<ForgotPasswordResponse> forgotPassword(
      ForgotPasswordRequest request) async {
    try {
      final response = await _apiService.forgotPassword(request.email);
      return ForgotPasswordResponse.fromJson(response as Map<String, dynamic>);
    } catch (error) {
      rethrow;
    }
  }

  Future<ResetPasswordResponse> resetPassword(
      ResetPasswordRequest request) async {
    try {
      final response =
          await _apiService.resetPassword(request.token, request.password);
      return ResetPasswordResponse.fromJson(response as Map<String, dynamic>);
    } catch (error) {
      rethrow;
    }
  }
}
