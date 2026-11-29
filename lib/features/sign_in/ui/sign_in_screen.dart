import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/routes.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_styles.dart';
import '../../../core/widgets/app_text_button.dart';
import '../../../core/widgets/app_text_form_field.dart';
import '../../../core/widgets/social_login_button.dart';
import '../logic/sign_in_cubit.dart';
import '../logic/sign_in_state.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool isPasswordHidden = true;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.primary100,
        body: SafeArea(
          child: BlocListener<SignInCubit, SignInState>(
            listenWhen: (previous, current) =>
                current is SignInSuccess || current is SignInError,
            listener: (context, state) {
              if (state is SignInSuccess) {
                context.go(Routes.homeScreen);
              }
              if (state is SignInError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.error),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildHeader(),
                        SizedBox(height: 32.h),
                        _buildForm(),
                        SizedBox(height: 32.h),
                        _buildSignInButton(),
                        SizedBox(height: 12.h),
                        _buildGuestButton(),
                        SizedBox(height: 24.h),
                        _buildDivider(),
                        SizedBox(height: 24.h),
                        _buildSocialLogins(),
                        SizedBox(height: 32.h),
                        _buildFooter(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _buildSignInButton() => BlocBuilder<SignInCubit, SignInState>(
        builder: (context, state) => AppTextButton(
          buttonText: state is SignInLoading ? 'Loading...' : 'Sign In',
          onPressed: state is SignInLoading
              ? () {}
              : () {
                  // التعديل: قراءة الـ Validation من الكوبيت
                  if (context
                          .read<SignInCubit>()
                          .formKey
                          .currentState
                          ?.validate() ==
                      true) {
                    context.read<SignInCubit>().emitSignInStates();
                  }
                },
        ),
      );

  Widget _buildGuestButton() => SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: () => context.go(Routes.homeScreen),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary700,
            side: BorderSide(color: AppColors.primary700, width: 1.2.w),
            padding: EdgeInsets.symmetric(vertical: 14.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          child: Text(
            'Continue as guest',
            style: AppStyles.pMedium16.copyWith(color: AppColors.primary700),
          ),
        ),
      );

  Widget _buildHeader() => Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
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
          SizedBox(height: 16.h),
          Text(
            'Welcome Back',
            style: AppStyles.titleBoldMontserrat.copyWith(
              color: AppColors.primary900,
              fontSize: 25.sp,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Sign in to access your courses, track\nyour progress, and continue your\nlearning journey',
            textAlign: TextAlign.center,
            style: AppStyles.pMedium16.copyWith(color: AppColors.primary700),
          ),
        ],
      );

  Widget _buildForm() => Form(
        // التعديل: ربط الـ Form بـ المفتاح الموجود في الكوبيت
        key: context.read<SignInCubit>().formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AppTextFormField(
              labelText: 'Email',
              controller: context.read<SignInCubit>().emailController,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                }
                return null;
              },
            ),
            SizedBox(height: 16.h),
            AppTextFormField(
              labelText: 'Password',
              controller: context.read<SignInCubit>().passwordController,
              isObscureText: isPasswordHidden,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }
                return null;
              },
              labelRightWidget: GestureDetector(
                onTap: () =>
                    setState(() => isPasswordHidden = !isPasswordHidden),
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
                      style: AppStyles.captionRegularMontserrat.copyWith(
                        color: const Color(0xFF0A0E29),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 12.h),
            GestureDetector(
              onTap: () => context.push(Routes.forgotPasswordScreen),
              child: Text(
                'Forget Password',
                style: AppStyles.captionRegularMontserrat.copyWith(
                  color: const Color(0xFF0A0E29),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildDivider() => Row(
        children: [
          const Expanded(
              child: Divider(color: Color(0xFF0A0E29), thickness: 1)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              'Or Continue with',
              style:
                  AppStyles.pMedium16.copyWith(color: const Color(0xFF0A0E29)),
            ),
          ),
          const Expanded(
              child: Divider(color: Color(0xFF0A0E29), thickness: 1)),
        ],
      );

  Widget _buildSocialLogins() => Column(
        children: [
          SocialLoginButton(
            text: 'Continue With Google',
            iconPath: AppAssets.googleIcon,
            iconWidth: 24,
            iconHeight: 24,
            onPressed: () => context.read<SignInCubit>().continueWithGoogle(),
          ),
          SizedBox(height: 16.h),
          SocialLoginButton(
            text: 'Continue With Facebook',
            iconPath: AppAssets.facebookIcon,
            iconWidth: 32,
            iconHeight: 32,
            onPressed: () => context.read<SignInCubit>().continueWithFacebook(),
          ),
        ],
      );

  Widget _buildFooter() => Column(
        children: [
          Center(
            child: Text(
              "Don't have an account?",
              style:
                  AppStyles.h4Bold20.copyWith(color: const Color(0xFF0A0E29)),
            ),
          ),
          SizedBox(height: 16.h),
          AppTextButton(
            buttonText: 'Sign up',
            onPressed: () => context.push(Routes.signUpScreen),
          ),
        ],
      );
}
