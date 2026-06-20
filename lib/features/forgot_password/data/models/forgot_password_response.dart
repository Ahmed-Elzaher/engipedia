class ForgotPasswordResponse {
  factory ForgotPasswordResponse.fromJson(Map<String, dynamic> json) =>
      ForgotPasswordResponse(
        success: json['success'] ?? false,
        data: json['data'] as String?,
        error: json['error'] as String?,
      );
  ForgotPasswordResponse({
    required this.success,
    this.data,
    this.error,
  });

  final bool success;
  final String? data;
  final String? error;
}
