import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/widgets/app_text_button.dart';
import '../../../core/widgets/app_text_form_field.dart';
import '../logic/forgot_password_cubit.dart';
import '../logic/forgot_password_state.dart';

class CreateNewPasswordScreen extends StatefulWidget {
  const CreateNewPasswordScreen({super.key});

  @override
  State<CreateNewPasswordScreen> createState() =>
      _CreateNewPasswordScreenState();
}

class _CreateNewPasswordScreenState extends State<CreateNewPasswordScreen> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();
  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;

  @override
  void dispose() {
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.primary100,
        body: SafeArea(
          child: BlocListener<ForgotPasswordCubit, ForgotPasswordState>(
            listener: (context, state) {
              if (state is ResetPasswordSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Password reset successfully! Please login.'),
                    backgroundColor: Colors.green,
                  ),
                );
                // Go back to login screen
                context.go(Routes.signInScreen);
              } else if (state is ResetPasswordError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.error),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: 16.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          onTap: () => context.pop(),
                          child: Icon(
                            Icons.arrow_circle_left_outlined,
                            color: AppColors.accentBlue,
                            size: 28.w,
                          ),
                        ),
                      ),
                      SizedBox(height: 100.h),
                      Text(
                        'Create New Password',
                        style: AppStyles.h3Bold25.copyWith(
                          color: AppColors.primary900,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        'Your new password must be different\nfrom previous used passwords.',
                        textAlign: TextAlign.center,
                        style: AppStyles.pMedium16.copyWith(
                          color: AppColors.primary800,
                          letterSpacing: 0.5.w,
                        ),
                      ),
                      SizedBox(height: 48.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Password',
                          style: AppStyles.pMedium16.copyWith(
                            color: AppColors.primary900,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      AppTextFormField(
                        labelText: '',
                        controller: passwordController,
                        isObscureText: isPasswordHidden,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a new password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                        labelRightWidget: GestureDetector(
                          onTap: () => setState(
                              () => isPasswordHidden = !isPasswordHidden),
                          child: Row(
                            children: [
                              Icon(
                                isPasswordHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 18.w,
                                color: const Color(0xFF0A0E29),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                isPasswordHidden ? 'Hide' : 'Show',
                                style:
                                    AppStyles.captionRegularMontserrat.copyWith(
                                  color: const Color(0xFF0A0E29),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 24.h),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Confirm Password',
                          style: AppStyles.pMedium16.copyWith(
                            color: AppColors.primary900,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(height: 8.h),
                      AppTextFormField(
                        labelText: '',
                        controller: confirmPasswordController,
                        isObscureText: isConfirmPasswordHidden,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                        labelRightWidget: GestureDetector(
                          onTap: () => setState(() => isConfirmPasswordHidden =
                              !isConfirmPasswordHidden),
                          child: Row(
                            children: [
                              Icon(
                                isConfirmPasswordHidden
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 18.w,
                                color: const Color(0xFF0A0E29),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                isConfirmPasswordHidden ? 'Hide' : 'Show',
                                style:
                                    AppStyles.captionRegularMontserrat.copyWith(
                                  color: const Color(0xFF0A0E29),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 60.h),
                      BlocBuilder<ForgotPasswordCubit, ForgotPasswordState>(
                        builder: (context, state) => AppTextButton(
                          buttonText: state is ResetPasswordLoading
                              ? 'Resetting...'
                              : 'Reset Password',
                          onPressed: state is ResetPasswordLoading
                              ? () {}
                              : () {
                                  if (formKey.currentState!.validate()) {
                                    context
                                        .read<ForgotPasswordCubit>()
                                        .resetPassword(passwordController.text);
                                  }
                                },
                        ),
                      ),
                      SizedBox(height: 24.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
