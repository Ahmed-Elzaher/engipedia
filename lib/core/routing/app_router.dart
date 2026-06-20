import 'package:engipedia/features/ai_assistant/ui/ai_assistant_screen.dart';
import 'package:engipedia/features/courses/ui/screens/course_details_screen.dart';
import 'package:engipedia/features/profile/ui/screens/profile_screen.dart';
import 'package:engipedia/features/sign_up/ui/sign_up_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/dependency_injection.dart';
import '../../features/check_email/ui/check_email_screen.dart';
import '../../features/courses/data/model/subject_model.dart';
import '../../features/forgot_password/logic/forgot_password_cubit.dart';
import '../../features/forgot_password/ui/create_new_password_screen.dart';
import '../../features/forgot_password/ui/forgot_password_screen.dart';
import '../../features/home/ui/screens/main_screen.dart';
import '../../features/hub/ui/hub_screen.dart';
import '../../features/onb/ui/onboarding_screen.dart';
import '../../features/sign_in/logic/sign_in_cubit.dart';
import '../../features/sign_in/ui/sign_in_screen.dart';
import '../../features/sign_up/logic/sign_up_cubit.dart'; // إضافة الـ Import الخاص بالـ SignUpCubit
import '../../features/start/ui/start_screen.dart';
import 'routes.dart';

class AppRouter {
  Route? generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.startScreen:
        return MaterialPageRoute(builder: (_) => const StartScreen());

      case Routes.onboardingScreen:
        return MaterialPageRoute(builder: (_) => const OnboardingScreen());

      case Routes.signInScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => getIt<SignInCubit>(),
            child: const SignInScreen(),
          ),
        );

      case Routes.forgotPasswordScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => getIt<ForgotPasswordCubit>(),
            child: const ForgotPasswordScreen(),
          ),
        );

      case Routes.checkEmailScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: getIt<ForgotPasswordCubit>(),
            child: const CheckEmailScreen(),
          ),
        );

      case Routes.createNewPasswordScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: getIt<ForgotPasswordCubit>(),
            child: const CreateNewPasswordScreen(),
          ),
        );

      case Routes.signUpScreen:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) =>
                getIt<SignUpCubit>(), // تعديل الـ Cubit هنا ليكون للـ Sign Up
            child: const SignUpScreen(),
          ),
        );

      case Routes.homeScreen:
        return MaterialPageRoute(builder: (_) => const MainScreen());

      case Routes.aiAssistantScreen:
        return MaterialPageRoute(builder: (_) => const AiAssistantScreen());

      case Routes.hubScreen:
        return MaterialPageRoute(builder: (_) => const HubScreen());

      case Routes.profileScreen:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case Routes.courseDetailsScreen:
        final subject = settings.arguments as SubjectModel?;
        return MaterialPageRoute(
          builder: (_) => CourseDetailsScreen(subject: subject),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
