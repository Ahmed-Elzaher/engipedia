class ResetPasswordResponse {
  factory ResetPasswordResponse.fromJson(Map<String, dynamic> json) =>
      ResetPasswordResponse(
        success: json['success'] ?? false,
        token: json['token'] as String?,
        error: json['error'] as String?,
      );
  ResetPasswordResponse({
    required this.success,
    this.token,
    this.error,
  });

  final bool success;
  final String? token;
  final String? error;
}
