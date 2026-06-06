import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart' show GoogleSignIn, GoogleSignInAccount, GoogleSignInAuthentication;

import 'package:engipedia/features/sign_in/data/model/sign_in_request_body.dart';
import 'package:engipedia/features/sign_in/data/sign_in_repo.dart';
import 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  SignInCubit(this._signInRepo) : super(const SignInInitial());
  
  final SignInRepo _signInRepo;

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  // 1. تسجيل الدخول العادي (إيميل وباسورد)
  Future<void> emitSignInStates() async {
    // التعديل هنا: استخدام ? لحماية الكود من الكراش لو كان الـ Form غير مربوط
    if (formKey.currentState?.validate() != true) return; 

    emit(const SignInLoading());
    try {
      final response = await _signInRepo.login(
        SignInRequestBody(
          email: emailController.text,
          password: passwordController.text,
        ),
      );
      emit(SignInSuccess(response)); 
    } catch (error) {
      emit(SignInError(error: error.toString()));
    }
  }

  // 2. تسجيل الدخول بجوجل
  Future<void> continueWithGoogle() async {
    emit(const SignInLoading());
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        emit(const SignInInitial());
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken != null) {
        final response = await _signInRepo.loginWithGoogle(idToken);
        emit(SignInSuccess(response));
      } else {
        emit(const SignInError(error: 'Could not retrieve Google ID Token'));
      }
    } catch (error) {
      emit(SignInError(error: error.toString()));
    }
  }

  // 3. تسجيل الدخول بفيسبوك
  Future<void> continueWithFacebook() async {
    emit(const SignInLoading());
    try {
      final LoginResult result = await FacebookAuth.instance
          .login(permissions: ['public_profile', 'email']);

      if (result.status == LoginStatus.success) {
        final accessToken = result.accessToken?.tokenString;

        if (accessToken != null) {
          final response = await _signInRepo.loginWithFacebook(accessToken);
          emit(SignInSuccess(response));
        } else {
          emit(const SignInError(error: 'Could not retrieve Facebook Access Token'));
        }
      } else if (result.status == LoginStatus.cancelled) {
        emit(const SignInInitial());
      } else {
        emit(SignInError(error: result.message ?? 'Facebook login failed'));
      }
    } catch (error) {
      emit(SignInError(error: error.toString()));
    }
  }

  @override
  Future<void> close() {
    emailController.dispose();
    passwordController.dispose();
    return super.close();
  }
}