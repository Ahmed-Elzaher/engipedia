import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../core/networking/api_constants.dart';

class AiAssistantRepo {
  AiAssistantRepo(this._dio);
  final Dio _dio;

  Future<String> askQuestion(String question) async {
    try {
      // سطور الطباعة دي عشان نراقب الريكويست قبل ما يخرج
      debugPrint('=== AI Request Started ===');
      debugPrint('Base URL: ${_dio.options.baseUrl}');
      debugPrint('Full Path: ${_dio.options.baseUrl}/api/ai/chat');

      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}/api/ai/chat',
        data: {
          'question': question,
        },
      );

      debugPrint('=== AI Request Success: ${response.data} ===');
      return response.data['answer'] ?? 'لم يتم توليد إجابة.';
    } on DioException catch (e) {
      // هنا هنطبع تفاصيل الإيرور لو الريكويست فشل
      debugPrint('=== Dio Error ===');
      debugPrint('Message: ${e.message}');
      debugPrint('Type: ${e.type}');
      debugPrint('Response Data: ${e.response?.data}');

      return e.response?.data['message'] ?? 'حدث خطأ في الاتصال بالخادم.';
    } catch (e) {
      debugPrint('=== General Error: $e ===');
      return 'حدث خطأ غير متوقع.';
    }
  }
}
