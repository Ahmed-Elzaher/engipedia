import 'package:engipedia/features/sign_in/data/model/sign_in_request_body.dart';
import 'package:engipedia/features/sign_in/data/sign_in_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
// تعديل الـ Import لاستيراد الكلاس المطلوب حصراً من الحزمة الرسمية وتجنب الملفات المحلية
import 'package:google_sign_in/google_sign_in.dart' show GoogleSignIn, GoogleSignInAccount, GoogleSignInAuthentication;
import 'sign_in_state.dart';

class SignInCubit extends Cubit<SignInState> {
  final SignInRepo _signInRepo;

  SignInCubit(this._signInRepo) : super(const SignInInitial());

  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  // إزالة الـ alias واستخدام الكلاس المستورد مباشرة لضمان قراءته من الحزمة الرسمية
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  // 1. تسجيل الدخول العادي (إيميل وباسورد)
  Future<void> emitSignInStates() async {
    if (!formKey.currentState!.validate()) return; 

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

      // نستخدم idToken لأنه المطلوب للـ Custom Backend
      final idToken = googleAuth.idToken;

      if (idToken != null) {
        // الـ ربط الحقيقي: نرسل الـ idToken للـ Repo ومستقبل الـ Response الحقيقي
        // final response = await _signInRepo.loginWithGoogle(idToken);
        // emit(SignInSuccess(response));

        // مؤقتاً لحين رد الباك إند:
        await Future.delayed(const Duration(seconds: 1));
        emit(const SignInSuccess('Google Login Success (Token Secured)'));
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
          // الـ ربط الحقيقي: نرسل الـ accessToken للـ Repo
          // final response = await _signInRepo.loginWithFacebook(accessToken);
          // emit(SignInSuccess(response));

          // مؤقتاً لحين رد الباك إند:
          await Future.delayed(const Duration(seconds: 1));
          emit(const SignInSuccess('Facebook Login Success (Token Secured)'));
        } else {
          emit(const SignInError(
              error: 'Could not retrieve Facebook Access Token'));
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