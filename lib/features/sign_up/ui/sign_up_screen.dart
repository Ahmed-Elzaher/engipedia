import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/routing/routes.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/widgets/app_text_button.dart';
import '../../../core/widgets/app_text_form_field.dart';
import '../../../core/widgets/social_login_button.dart';
import '../logic/sign_up_cubit.dart';
import '../logic/sign_up_state.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // Password Visibility States فقط في الشاشة
  bool isPasswordHidden = true;
  bool isConfirmPasswordHidden = true;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.primary100,
        body: SafeArea(
          child: BlocListener<SignUpCubit, SignUpState>(
            listenWhen: (previous, current) =>
                current is SignUpSuccess || current is SignUpError,
            listener: (context, state) {
              if (state is SignUpSuccess) {
                // الانتقال للشاشة الرئيسية بعد نجاح التسجيل
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  Routes.homeScreen,
                  (route) => false,
                );
              }
              if (state is SignUpError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.error),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Form(
                  // ربط الـ formKey الخاص بالـ Cubit
                  key: context.read<SignUpCubit>().formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 16.h),
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(
                          Icons.arrow_circle_left_outlined,
                          color: AppColors.accentBlue,
                          size: 28.w,
                        ),
                      ),
                      SizedBox(height: 38.h),
                      Center(
                        child: SizedBox(
                          width: 345.w,
                          child: Column(
                            children: [
                              Text(
                                'Let’s Create Your Account',
                                textAlign: TextAlign.center,
                                style: AppStyles.h3Bold25.copyWith(
                                  color: AppColors.primary900,
                                  fontSize: 25.sp,
                                  height: 1.2,
                                ),
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'Sign up to access courses, track your progress, and stay updated throughout the semester.',
                                textAlign: TextAlign.center,
                                style: AppStyles.pMedium16.copyWith(
                                  color: AppColors.primary800,
                                  height: 1.5,
                                  letterSpacing: 0.5.w,
                                ),
                              ),
                              SizedBox(height: 16.h),
                              RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  text: 'Already have an account? ',
                                  style: AppStyles.pMedium16.copyWith(
                                    color: AppColors.primary800,
                                    height: 1.5,
                                    letterSpacing: 0.5.w,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Sign In',
                                      style: AppStyles.pMedium16.copyWith(
                                        color: AppColors.primary800,
                                        height: 1.5,
                                        letterSpacing: 0.5.w,
                                        decoration: TextDecoration.underline,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          Navigator.pop(context);
                                        },
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 46.h),
                      _buildInputBlock(
                        label: 'First Name',
                        controller:
                            context.read<SignUpCubit>().firstNameController,
                        validator: (value) =>
                            value!.isEmpty ? 'Enter your first name' : null,
                      ),
                      SizedBox(height: 24.h),
                      _buildInputBlock(
                        label: 'Last Name',
                        controller:
                            context.read<SignUpCubit>().lastNameController,
                        validator: (value) =>
                            value!.isEmpty ? 'Enter your last name' : null,
                      ),
                      SizedBox(height: 24.h),
                      _buildInputBlock(
                        label: 'Email',
                        controller: context.read<SignUpCubit>().emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) =>
                            value!.isEmpty ? 'Enter your email' : null,
                      ),
                      SizedBox(height: 24.h),
                      _buildInputBlock(
                        label: 'Password',
                        controller:
                            context.read<SignUpCubit>().passwordController,
                        isPassword: true,
                        isHidden: isPasswordHidden,
                        onToggleVisibility: () {
                          setState(() {
                            isPasswordHidden = !isPasswordHidden;
                          });
                        },
                        validator: (value) =>
                            value!.isEmpty ? 'Enter your password' : null,
                      ),
                      SizedBox(height: 16.h),
                      _buildPasswordCriteriaBlock(),
                      SizedBox(height: 24.h),
                      _buildInputBlock(
                        label: 'Confirm Password',
                        controller: context
                            .read<SignUpCubit>()
                            .confirmPasswordController,
                        isPassword: true,
                        isHidden: isConfirmPasswordHidden,
                        onToggleVisibility: () {
                          setState(() {
                            isConfirmPasswordHidden = !isConfirmPasswordHidden;
                          });
                        },
                        validator: (value) {
                          if (value!.isEmpty) return 'Confirm your password';
                          if (value !=
                              context
                                  .read<SignUpCubit>()
                                  .passwordController
                                  .text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      SizedBox(height: 40.h),

                      // زرار التسجيل
                      BlocBuilder<SignUpCubit, SignUpState>(
                        builder: (context, state) => AppTextButton(
                          buttonText:
                              state is SignUpLoading ? 'Loading...' : 'Sign up',
                          onPressed: state is SignUpLoading
                              ? () {}
                              : () {
                                  if (context
                                          .read<SignUpCubit>()
                                          .formKey
                                          .currentState
                                          ?.validate() ==
                                      true) {
                                    context
                                        .read<SignUpCubit>()
                                        .emitSignUpStates();
                                  }
                                },
                        ),
                      ),

                      SizedBox(height: 32.h),
                      Row(
                        children: [
                          const Expanded(
                              child: Divider(
                                  color: AppColors.primary900, thickness: 1)),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: Text(
                              'Or Continue with',
                              style: AppStyles.pMedium16.copyWith(
                                color: AppColors.primary900,
                                letterSpacing: 0.5.w,
                              ),
                            ),
                          ),
                          const Expanded(
                              child: Divider(
                                  color: Color(0xFF0A0E29), thickness: 1)),
                        ],
                      ),
                      SizedBox(height: 24.h),
                      SocialLoginButton(
                        text: 'Continue With Google',
                        iconPath: AppAssets.googleIcon,
                        iconWidth: 24,
                        iconHeight: 24,
                        onPressed: () {
                          context.read<SignUpCubit>().continueWithGoogle();
                        },
                      ),
                      SizedBox(height: 16.h),
                      SocialLoginButton(
                        text: 'Continue With Facebook',
                        iconPath: AppAssets.facebookIcon,
                        iconWidth: 32,
                        iconHeight: 32,
                        onPressed: () {
                          // TODO: Implement Facebook Sign Up
                        },
                      ),
                      SizedBox(height: 40.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  // --- Helpers ---
  Widget _buildInputBlock({
    required String label,
    required TextEditingController controller,
    bool isPassword = false,
    bool isHidden = true,
    VoidCallback? onToggleVisibility,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) =>
      SizedBox(
        width: 345.w,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: AppStyles.pMedium16.copyWith(
                    color: AppColors.primary900,
                    letterSpacing: 0.5.w,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (isPassword && onToggleVisibility != null)
                  GestureDetector(
                    onTap: onToggleVisibility,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isHidden ? Icons.visibility_off : Icons.visibility,
                          size: 18.w,
                          color: AppColors.primary900,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          isHidden ? 'Hide' : 'Show',
                          style: AppStyles.pMedium16.copyWith(
                            color: AppColors.primary900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            SizedBox(height: 8.h),
            AppTextFormField(
              labelText: '',
              controller: controller,
              isObscureText: isHidden && isPassword,
              validator: validator,
              keyboardType: keyboardType ?? TextInputType.text,
            ),
          ],
        ),
      );

  Widget _buildPasswordCriteriaBlock() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCriteriaItem('Use 8 or more characters'),
          _buildCriteriaItem('One special character'),
          _buildCriteriaItem('One number'),
          _buildCriteriaItem('One Uppercase character'),
          _buildCriteriaItem('One lowercase character'),
        ],
      );

  Widget _buildCriteriaItem(String text) => Padding(
        padding: EdgeInsets.only(bottom: 8.h),
        child: Row(
          children: [
            Container(
              width: 8.w,
              height: 8.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary800,
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              text,
              style: AppStyles.captionRegularItalic13
                  .copyWith(color: AppColors.primary800),
            ),
          ],
        ),
      );
}
