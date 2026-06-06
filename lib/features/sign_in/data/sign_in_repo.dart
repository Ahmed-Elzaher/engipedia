import '../../../../core/networking/api_service.dart';
import 'model/sign_in_request_body.dart';

class SignInRepo {
  SignInRepo(this._apiService);
  final ApiService _apiService;

  Future<dynamic> login(SignInRequestBody signInRequestBody) async {
    try {
      final response = await _apiService.login(signInRequestBody);
      return response;
    } catch (error) {
      rethrow;
    }
  }

  Future<dynamic> loginWithGoogle(String token) async {
    try {
      final response = await _apiService.loginWithGoogle(token);
      return response;
    } catch (error) {
      rethrow;
    }
  }

  Future<dynamic> loginWithFacebook(String token) async {
    try {
      final response = await _apiService.loginWithFacebook(token);
      return response;
    } catch (error) {
      rethrow;
    }
  }
}
