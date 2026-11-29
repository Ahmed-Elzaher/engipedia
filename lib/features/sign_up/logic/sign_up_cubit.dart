import 'package:engipedia/features/sign_up/data/repos/sign_up_repo.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/networking/demo_adapter.dart';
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

  // Demo build: Google/Facebook SDKs are unavailable, so sign in as a demo user.
  Future<void> _demoSocialLogin() async {
    emit(const SignUpLoading());
    try {
      final response = await _signUpRepo.loginWithGoogle('demo-social-token');
      await _tokenManager?.saveUserData(
        token: response['token'] as String,
        userId: response['user']?['id'] ?? '',
        userName: 'Demo Student',
        userEmail: 'demo@engipedia.app',
      );
      emit(SignUpSuccess(response));
    } on Exception catch (error) {
      emit(SignUpError(error: _parseErrorMessage(error)));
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
    if (kDemoMode) return _demoSocialLogin();
    emit(const SignUpLoading());
    try {
      await GoogleSignIn.instance.initialize();
      final GoogleSignInAccount googleUser =
          await GoogleSignIn.instance.authenticate();

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final String? firebaseToken = await userCredential.user?.getIdToken();

      if (firebaseToken != null) {
        final response = await _signUpRepo.loginWithGoogle(firebaseToken);

        final token = response['token'] ?? response['data']?['token'];
        if (token != null) {
          await _tokenManager?.saveUserData(
            token: token,
            userId: response['user']?['id'] ?? response['data']?['_id'] ?? '',
            userName: googleUser.displayName ?? 'User',
            userEmail: googleUser.email,
          );
        }

        emit(SignUpSuccess(response));
      } else {
        emit(const SignUpError(error: 'Could not retrieve Firebase ID Token'));
      }
    } on Exception catch (error) {
      final errorMessage = _parseErrorMessage(error);
      emit(SignUpError(error: errorMessage));
    }
  }

  Future<void> continueWithFacebook() async {
    if (kDemoMode) return _demoSocialLogin();
    emit(const SignUpLoading());
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['public_profile', 'email'],
      );

      if (result.status == LoginStatus.success) {
        final accessToken = result.accessToken?.tokenString;

        if (accessToken != null) {
          final AuthCredential credential =
              FacebookAuthProvider.credential(accessToken);
          final UserCredential userCredential =
              await FirebaseAuth.instance.signInWithCredential(credential);
          final String? firebaseToken = await userCredential.user?.getIdToken();

          if (firebaseToken != null) {
            final response = await _signUpRepo.loginWithFacebook(firebaseToken);

            final token = response['token'] ?? response['data']?['token'];
            if (token != null) {
              final userData = await FacebookAuth.instance.getUserData();
              await _tokenManager?.saveUserData(
                token: token,
                userId:
                    response['user']?['id'] ?? response['data']?['_id'] ?? '',
                userName: userData['name'] ?? 'User',
                userEmail: userData['email'] ?? '',
              );
            }

            emit(SignUpSuccess(response));
          } else {
            emit(const SignUpError(
                error: 'Could not retrieve Firebase ID Token'));
          }
        } else {
          emit(const SignUpError(
              error: 'Could not retrieve Facebook Access Token'));
        }
      } else if (result.status == LoginStatus.cancelled) {
        emit(const SignUpInitial());
      } else {
        emit(SignUpError(error: result.message ?? 'Facebook login failed'));
      }
    } on Exception catch (error) {
      final errorMessage = _parseErrorMessage(error);
      emit(SignUpError(error: errorMessage));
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
