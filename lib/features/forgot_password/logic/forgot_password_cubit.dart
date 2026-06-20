import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/forgot_password_request.dart';
import '../data/models/reset_password_request.dart';
import '../data/repos/forgot_password_repo.dart';
import 'forgot_password_state.dart';

class ForgotPasswordCubit extends Cubit<ForgotPasswordState> {
  ForgotPasswordCubit(this._forgotPasswordRepo)
      : super(ForgotPasswordInitial());
  final ForgotPasswordRepo _forgotPasswordRepo;

  String? _otpToken;

  /// 1. طلب الـ OTP أو رابط التفعيل
  Future<void> requestOtp(String email) async {
    emit(ForgotPasswordLoading());
    try {
      final response = await _forgotPasswordRepo.forgotPassword(
        ForgotPasswordRequest(email: email),
      );
      if (response.success) {
        emit(ForgotPasswordSuccess(
            response.data ?? 'OTP/Link sent successfully'));
      } else {
        emit(ForgotPasswordError(response.error ?? 'Failed to send OTP/Link'));
      }
    } catch (e) {
      emit(ForgotPasswordError(e.toString()));
    }
  }

  /// 2. التحقق من الـ OTP
  /// لا يوجد endpoint مخصص للتحقق في الباك إند قبل تغيير كلمة المرور،
  /// لذا نحفظه محليًا لنستخدمه في الخطوة التالية.
  void verifyOtp(String otp) {
    if (otp.isEmpty) {
      emit(VerifyOtpError('OTP/Token cannot be empty'));
      return;
    }
    _otpToken = otp;
    emit(VerifyOtpSuccess());
  }

  /// 3. تغيير كلمة المرور
  Future<void> resetPassword(String newPassword) async {
    if (_otpToken == null) {
      emit(ResetPasswordError('No OTP/Token provided. Please verify first.'));
      return;
    }

    emit(ResetPasswordLoading());
    try {
      final response = await _forgotPasswordRepo.resetPassword(
        ResetPasswordRequest(token: _otpToken!, password: newPassword),
      );
      if (response.success) {
        emit(ResetPasswordSuccess());
      } else {
        emit(ResetPasswordError(response.error ?? 'Failed to reset password'));
      }
    } catch (e) {
      emit(ResetPasswordError(e.toString()));
    }
  }
}
