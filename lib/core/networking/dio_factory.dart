import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../utils/token_manager.dart';
import 'auth_interceptor.dart';
import 'demo_adapter.dart';

class DioFactory {
  DioFactory._();

  static Dio? _dio;

  static Dio getDio({TokenManager? tokenManager}) {
    const Duration timeout = Duration(seconds: 30);

    if (_dio == null) {
      _dio = Dio();
      _dio!
        ..options.connectTimeout = timeout
        ..options.receiveTimeout = timeout
        ..options.headers = {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        };

      // Demo build: answer every request locally with simulated data.
      if (kDemoMode) {
        _dio!.httpClientAdapter = DemoHttpClientAdapter();
      }

      _addDioInterceptor(tokenManager);
    }
    return _dio!;
  }

  static void _addDioInterceptor(TokenManager? tokenManager) {
    // Add Auth Interceptor
    if (tokenManager != null) {
      _dio?.interceptors.add(AuthInterceptor(tokenManager));
    }

    // Add Logger
    _dio?.interceptors.add(
      PrettyDioLogger(
        requestBody: true,
        requestHeader: true,
        responseHeader: true,
      ),
    );
  }
}
