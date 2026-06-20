import 'package:dio/dio.dart';
import '../utils/token_manager.dart';

class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokenManager);

  final TokenManager _tokenManager;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenManager.getToken();

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token expired or invalid
      _tokenManager.logout();
      // يمكن تفعيل logout من الـ app هنا
    }

    return handler.next(err);
  }
}
