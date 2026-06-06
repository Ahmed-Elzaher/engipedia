import 'package:engipedia/features/sign_up/data/repos/sign_up_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/model/sign_up_request_body.dart';
import 'sign_up_state.dart';

class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit(this._signUpRepo) : super(const SignUpInitial());

  final SignUpRepo _signUpRepo;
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
      final response = await _signUpRepo.signUp(
        SignUpRequestBody(
          // دمجنا الاسم الأول والأخير عشان الباك إند بيستقبل name واحد
          name: '${firstNameController.text.trim()} ${lastNameController.text.trim()}',
          email: emailController.text.trim(),
          password: passwordController.text,
        ),
      );
      emit(SignUpSuccess(response));
    } catch (error) {
      emit(SignUpError(error: error.toString()));
    }
  }

  // أزرار السوشيال ميديا (وهمية مؤقتاً للتخطي)
  Future<void> continueWithGoogle() async {
    emit(const SignUpLoading());
    await Future.delayed(const Duration(seconds: 1));
    emit(const SignUpSuccess('Dummy Google Sign Up Success'));
  }

  Future<void> continueWithFacebook() async {
    emit(const SignUpLoading());
    await Future.delayed(const Duration(seconds: 1));
    emit(const SignUpSuccess('Dummy Facebook Sign Up Success'));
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