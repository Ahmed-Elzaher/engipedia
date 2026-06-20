import 'package:engipedia/features/sign_up/data/repos/sign_up_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/utils/token_manager.dart';
import '../data/model/sign_up_request_body.dart';
import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit(this._signUpRepo, {TokenManager? tokenManager})
      : _tokenManager = tokenManager,
        super(const SignUpInitial());

  final SignUpRepo _signUpRepo;
  final TokenManager? _tokenManager;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  Future<void> emitSignUpStates() async {
    if (formKey.currentState?.validate() != true) return;

    emit(const SignUpLoading());
    try {
      final fullName =
          '${firstNameController.text.trim()} ${lastNameController.text.trim()}';
      final email = emailController.text.trim();

      final response = await _signUpRepo.signUp(
        SignUpRequestBody(
          name: fullName,
          email: email,
          password: passwordController.text,
        ),
      );

      // Extract token from response
      final token = response['token'] ?? response['data']?['token'];
      final userId = response['_id'] ?? response['data']?['_id'];

      if (token != null) {
        // Save token to SharedPreferences
        await _tokenManager?.saveUserData(
          token: token,
          userId: userId ?? '',
          userName: fullName,
          userEmail: email,
        );
      }

      emit(SignUpSuccess(response));
    } on Exception catch (error) {
      final errorMessage = _parseErrorMessage(error);
      emit(SignUpError(error: errorMessage));
    }
  }

  String _parseErrorMessage(Exception error) {
    final errorStr = error.toString();

    if (errorStr.contains('email')) {
      return 'البريد الإلكتروني موجود بالفعل';
    } else if (errorStr.contains('password')) {
      return 'كلمة المرور ضعيفة. استخدم أحرف وأرقام';
    } else if (errorStr.contains('Connection refused')) {
      return 'فشل الاتصال بالخادم';
    } else if (errorStr.contains('timeout')) {
      return 'انتهت مهلة الاتصال';
    } else {
      return errorStr.replaceAll('Exception: ', '');
    }
  }

  // Social Login Methods
  Future<void> continueWithGoogle() async {
    emit(const SignUpLoading());
    try {
      // TODO: Implement actual Google Sign Up with google_sign_in package
      // For now, just simulate success
      await Future.delayed(const Duration(seconds: 1));
      emit(const SignUpSuccess({'message': 'Google Sign Up Success'}));
    } catch (error) {
      emit(const SignUpError(error: 'فشل تسجيل الدخول عبر Google'));
    }
  }

  Future<void> continueWithFacebook() async {
    emit(const SignUpLoading());
    try {
      // TODO: Implement actual Facebook Sign Up with flutter_facebook_auth package
      // For now, just simulate success
      await Future.delayed(const Duration(seconds: 1));
      emit(const SignUpSuccess({'message': 'Facebook Sign Up Success'}));
    } catch (error) {
      emit(const SignUpError(error: 'فشل تسجيل الدخول عبر Facebook'));
    }
  }

  @override
  Future<void> close() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    return super.close();
  }
}
