import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/dependency_injection.dart';
import '../../features/ai_assistant/ui/ai_assistant_screen.dart';
import '../../features/check_email/ui/check_email_screen.dart';
import '../../features/courses/data/model/subject_model.dart';
import '../../features/courses/ui/screens/course_details_screen.dart';
import '../../features/forgot_password/logic/forgot_password_cubit.dart';
import '../../features/forgot_password/ui/create_new_password_screen.dart';
import '../../features/forgot_password/ui/forgot_password_screen.dart';
import '../../features/home/ui/screens/main_screen.dart';
import '../../features/hub/ui/hub_screen.dart';
import '../../features/onb/ui/onboarding_screen.dart';
import '../../features/profile/ui/screens/profile_screen.dart';
import '../../features/sign_in/logic/sign_in_cubit.dart';
import '../../features/sign_in/ui/sign_in_screen.dart';
import '../../features/sign_up/logic/sign_up_cubit.dart';
import '../../features/sign_up/ui/sign_up_screen.dart';
import '../../features/Start/ui/start_screen.dart';
import 'routes.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: Routes.startScreen,
    routes: [
      GoRoute(
        path: Routes.startScreen,
        builder: (context, state) => const StartScreen(),
      ),
      GoRoute(
        path: Routes.onboardingScreen,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.signInScreen,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<SignInCubit>(),
          child: const SignInScreen(),
        ),
      ),
      GoRoute(
        path: Routes.forgotPasswordScreen,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<ForgotPasswordCubit>(),
          child: const ForgotPasswordScreen(),
        ),
      ),
      GoRoute(
        path: Routes.checkEmailScreen,
        builder: (context, state) => BlocProvider.value(
          value: getIt<ForgotPasswordCubit>(),
          child: const CheckEmailScreen(),
        ),
      ),
      GoRoute(
        path: Routes.createNewPasswordScreen,
        builder: (context, state) => BlocProvider.value(
          value: getIt<ForgotPasswordCubit>(),
          child: const CreateNewPasswordScreen(),
        ),
      ),
      GoRoute(
        path: Routes.signUpScreen,
        builder: (context, state) => BlocProvider(
          create: (context) => getIt<SignUpCubit>(),
          child: const SignUpScreen(),
        ),
      ),
      GoRoute(
        path: Routes.homeScreen,
        builder: (context, state) => const MainScreen(),
      ),
      GoRoute(
        path: Routes.aiAssistantScreen,
        builder: (context, state) => const AiAssistantScreen(),
      ),
      GoRoute(
        path: Routes.hubScreen,
        builder: (context, state) => const HubScreen(),
      ),
      GoRoute(
        path: Routes.profileScreen,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: Routes.courseDetailsScreen,
        builder: (context, state) {
          final subject = state.extra as SubjectModel?;
          return CourseDetailsScreen(subject: subject);
        },
      ),
    ],
  );
}
