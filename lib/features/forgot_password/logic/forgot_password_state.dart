abstract class ForgotPasswordState {}

class ForgotPasswordInitial extends ForgotPasswordState {}

// =================== Forgot Password (Request OTP/Link) States ===================
class ForgotPasswordLoading extends ForgotPasswordState {}

class ForgotPasswordSuccess extends ForgotPasswordState {
  ForgotPasswordSuccess(this.message);
  final String message;
}

class ForgotPasswordError extends ForgotPasswordState {
  ForgotPasswordError(this.error);
  final String error;
}

// =================== Verify OTP States ===================
// Since verification is done by checking the code locally and then resetting password
class VerifyOtpSuccess extends ForgotPasswordState {}

class VerifyOtpError extends ForgotPasswordState {
  VerifyOtpError(this.error);
  final String error;
}

// =================== Reset Password States ===================
class ResetPasswordLoading extends ForgotPasswordState {}

class ResetPasswordSuccess extends ForgotPasswordState {}

class ResetPasswordError extends ForgotPasswordState {
  ResetPasswordError(this.error);
  final String error;
}
