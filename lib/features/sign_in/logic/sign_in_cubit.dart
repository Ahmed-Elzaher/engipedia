import 'package:engipedia/features/sign_in/data/model/sign_in_request_body.dart';
import 'package:engipedia/features/sign_in/data/sign_in_repo.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/networking/demo_adapter.dart';
import '../../../core/utils/token_manager.dart';
import 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  SignInCubit(this._signInRepo, {TokenManager? tokenManager})
      : _tokenManager = tokenManager,
        super(const SignInInitial());

  final SignInRepo _signInRepo;
  final TokenManager? _tokenManager;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  // 1. تسجيل الدخول العادي (إيميل وباسورد)
  Future<void> emitSignInStates() async {
    if (formKey.currentState?.validate() != true) return;

    emit(const SignInLoading());
    try {
      final response = await _signInRepo.login(
        SignInRequestBody(
          email: emailController.text.trim(),
          password: passwordController.text,
        ),
      );

      final token = response['token'] ?? response['data']?['token'];
      final userId = response['_id'] ?? response['data']?['_id'];
      final userName = response['name'] ?? response['data']?['name'] ?? 'User';
      final userEmail = emailController.text.trim();

      if (token != null) {
        await _tokenManager?.saveUserData(
          token: token,
          userId: userId ?? '',
          userName: userName,
          userEmail: userEmail,
        );
      }

      emit(SignInSuccess(response));
    } on Exception catch (error) {
      final errorMessage = _parseErrorMessage(error);
      emit(SignInError(error: errorMessage));
    }
  }

  // 2. تسجيل الدخول بجوجل
  Future<void> continueWithGoogle() async {
    if (kDemoMode) return _demoSocialLogin();
    emit(const SignInLoading());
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
        final response = await _signInRepo.loginWithGoogle(firebaseToken);

        final token = response['token'] ?? response['data']?['token'];
        if (token != null) {
          await _tokenManager?.saveUserData(
            token: token,
            userId: response['user']?['id'] ?? response['data']?['_id'] ?? '',
            userName: googleUser.displayName ?? 'User',
            userEmail: googleUser.email,
          );
        }

        emit(SignInSuccess(response));
      } else {
        emit(const SignInError(error: 'Could not retrieve Firebase ID Token'));
      }
    } on Exception catch (error) {
      final errorMessage = _parseErrorMessage(error);
      emit(SignInError(error: errorMessage));
    }
  }

  // 3. تسجيل الدخول بفيسبوك
  Future<void> continueWithFacebook() async {
    if (kDemoMode) return _demoSocialLogin();
    emit(const SignInLoading());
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
            final response = await _signInRepo.loginWithFacebook(firebaseToken);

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

            emit(SignInSuccess(response));
          } else {
            emit(const SignInError(
                error: 'Could not retrieve Firebase ID Token'));
          }
        } else {
          emit(const SignInError(
              error: 'Could not retrieve Facebook Access Token'));
        }
      } else if (result.status == LoginStatus.cancelled) {
        emit(const SignInInitial());
      } else {
        emit(SignInError(error: result.message ?? 'Facebook login failed'));
      }
    } on Exception catch (error) {
      final errorMessage = _parseErrorMessage(error);
      emit(SignInError(error: errorMessage));
    }
  }

  // Demo build: Google/Facebook SDKs are unavailable, so sign in as a demo user.
  Future<void> _demoSocialLogin() async {
    emit(const SignInLoading());
    try {
      final response = await _signInRepo.loginWithGoogle('demo-social-token');
      await _tokenManager?.saveUserData(
        token: response['token'] as String,
        userId: response['user']?['id'] ?? '',
        userName: 'Demo Student',
        userEmail: 'demo@engipedia.app',
      );
      emit(SignInSuccess(response));
    } on Exception catch (error) {
      emit(SignInError(error: _parseErrorMessage(error)));
    }
  }

  String _parseErrorMessage(Exception error) {
    final errorStr = error.toString();

    if (errorStr.contains('Invalid credentials')) {
      return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';
    } else if (errorStr.contains('Connection refused')) {
      return 'فشل الاتصال بالخادم. تحقق من الإنترنت';
    } else if (errorStr.contains('SocketException')) {
      return 'خطأ في الاتصال بالشبكة';
    } else if (errorStr.contains('timeout')) {
      return 'انتهت مهلة الاتصال. حاول لاحقاً';
    } else if (errorStr.contains('404')) {
      return 'الخادم غير متاح حالياً';
    } else if (errorStr.contains('401')) {
      return 'بيانات الدخول غير صحيحة';
    } else if (errorStr.contains('500')) {
      return 'خطأ في الخادم. حاول لاحقاً';
    } else {
      return errorStr.replaceAll('Exception: ', '');
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}
