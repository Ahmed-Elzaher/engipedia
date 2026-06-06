import 'package:dio/dio.dart';
import 'package:engipedia/features/sign_in/data/model/sign_in_request_body.dart';
import 'api_constants.dart';

class ApiService {
  ApiService(this._dio);
  final Dio _dio;

  Future<dynamic> login(SignInRequestBody signInRequestBody) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.login}',
        data: signInRequestBody.toJson(),
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error connecting to server');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<dynamic> signUp(dynamic signUpRequestBody) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.signUp}',
        data: signUpRequestBody.toJson(),
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error creating account');
    }
  }

  Future<dynamic> loginWithGoogle(String token) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}/api/auth/google',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error connecting to Google auth');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<dynamic> loginWithFacebook(String token) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}/api/auth/facebook',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error connecting to Facebook auth');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }
}