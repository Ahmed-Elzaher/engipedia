import 'package:dio/dio.dart';
import 'package:engipedia/features/ai_assistant/data/ai_repo.dart';
import 'package:engipedia/features/ai_assistant/logic/ai_assistant_cubit.dart';
import 'package:engipedia/features/courses/data/courses_repo.dart';
import 'package:engipedia/features/courses/logic/courses_cubit.dart';
import 'package:engipedia/features/forgot_password/data/repos/forgot_password_repo.dart';
import 'package:engipedia/features/forgot_password/logic/forgot_password_cubit.dart';
import 'package:engipedia/features/hub/data/hub_repo.dart';
import 'package:engipedia/features/hub/logic/hub_cubit.dart';
import 'package:engipedia/features/progress/progress_cubit.dart';
import 'package:engipedia/features/progress/progress_repo.dart';
import 'package:engipedia/features/sign_in/data/sign_in_repo.dart';
import 'package:engipedia/features/sign_in/logic/sign_in_cubit.dart';
import 'package:engipedia/features/sign_up/data/repos/sign_up_repo.dart';
import 'package:engipedia/features/sign_up/logic/sign_up_cubit.dart';
import 'package:get_it/get_it.dart';

import '../networking/api_service.dart';
import '../networking/dio_factory.dart';
import '../utils/recent_courses_manager.dart';
import '../utils/token_manager.dart';

final getIt = GetIt.instance;

Future<void> setupGetIt() async {
  // Initialize TokenManager
  final tokenManager = TokenManager();
  await tokenManager.init();
  getIt.registerSingleton<TokenManager>(tokenManager);

  // Initialize RecentCoursesManager
  final recentCoursesManager = RecentCoursesManager();
  await recentCoursesManager.init();
  getIt.registerSingleton<RecentCoursesManager>(recentCoursesManager);

  // Register Dio singleton
  final Dio dio = DioFactory.getDio(tokenManager: tokenManager);
  getIt.registerLazySingleton<Dio>(() => dio);

  // Register ApiService singleton
  getIt.registerLazySingleton<ApiService>(() => ApiService(getIt<Dio>()));

  // ==================== Sign In Feature ====================
  // Register SignIn Repository singleton
  getIt.registerLazySingleton<SignInRepo>(
    () => SignInRepo(getIt<ApiService>()),
  );

  // Register SignIn Cubit as factory (new instance per use)
  getIt.registerFactory<SignInCubit>(
    () => SignInCubit(getIt<SignInRepo>(), tokenManager: getIt<TokenManager>()),
  );

  // ==================== Sign Up Feature ====================
  // Register SignUp Repository singleton
  getIt.registerLazySingleton<SignUpRepo>(
    () => SignUpRepo(getIt<ApiService>()),
  );

  // Register SignUp Cubit as factory (new instance per use)
  getIt.registerFactory<SignUpCubit>(
    () => SignUpCubit(getIt<SignUpRepo>(), tokenManager: getIt<TokenManager>()),
  );

  // ==================== Courses Feature ====================
  // Register Courses Repository singleton
  getIt.registerLazySingleton<CoursesRepo>(
    () => CoursesRepo(getIt<ApiService>()),
  );

  // Register Courses Cubit as factory (new instance per use)
  getIt.registerFactory<CoursesCubit>(() => CoursesCubit(getIt<CoursesRepo>()));

  // ==================== Hub (Community) Feature ====================
  // Register Hub Repository singleton
  getIt.registerLazySingleton<HubRepo>(
    () => HubRepo(getIt<ApiService>()),
  );

  // Register Hub Cubit as factory (new instance per use)
  getIt.registerFactory<HubCubit>(() => HubCubit(getIt<HubRepo>()));

  // ==================== Progress Feature ====================
  // Register Progress Repository singleton
  getIt.registerLazySingleton<ProgressRepo>(
    () => ProgressRepo(getIt<ApiService>()),
  );

  // Register Progress Cubit as factory (new instance per use)
  getIt.registerFactory<ProgressCubit>(
      () => ProgressCubit(getIt<ProgressRepo>()));

  // في ملف dependency_injection.dart
  getIt.registerLazySingleton<AiAssistantRepo>(() => AiAssistantRepo(getIt()));
  getIt.registerFactory<AiAssistantCubit>(() => AiAssistantCubit(getIt()));

  // ==================== Forgot Password Feature ====================
  getIt.registerLazySingleton<ForgotPasswordRepo>(
    () => ForgotPasswordRepo(getIt<ApiService>()),
  );
  getIt.registerFactory<ForgotPasswordCubit>(
    () => ForgotPasswordCubit(getIt<ForgotPasswordRepo>()),
  );
}
