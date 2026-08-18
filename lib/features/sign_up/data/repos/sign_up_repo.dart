import 'package:engipedia/features/sign_up/data/model/sign_up_request_body.dart';
import '../../../../core/networking/api_service.dart';

class SignUpRepo {
  SignUpRepo(this._apiService);
  final ApiService _apiService;

  Future<dynamic> signUp(SignUpRequestBody signUpRequestBody) async {
    try {
      final response = await _apiService.signUp(signUpRequestBody);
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
