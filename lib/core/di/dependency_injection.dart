import 'package:dio/dio.dart';
import 'package:engipedia/features/sign_in/data/sign_in_repo.dart';
import 'package:engipedia/features/sign_in/logic/sign_in_cubit.dart';
import 'package:engipedia/features/sign_up/data/repos/sign_up_repo.dart';
import 'package:engipedia/features/sign_up/logic/sign_up_cubit.dart'; // إضافة Import الـ SignUpCubit
import 'package:get_it/get_it.dart';

import '../networking/api_service.dart';
import '../networking/dio_factory.dart';

final getIt = GetIt.instance;

Future<void> setupGetIt() async {
  // Register Dio singleton
  final Dio dio = DioFactory.getDio();
  getIt.registerLazySingleton<Dio>(() => dio);

  // Register ApiService singleton
  getIt.registerLazySingleton<ApiService>(() => ApiService(getIt<Dio>()));

  // ==================== Sign In Feature ====================
  // Register SignIn Repository singleton
  getIt.registerLazySingleton<SignInRepo>(
    () => SignInRepo(getIt<ApiService>()),
  );

  // Register SignIn Cubit as factory (new instance per use)
  getIt.registerFactory<SignInCubit>(() => SignInCubit(getIt<SignInRepo>()));

  // ==================== Sign Up Feature ====================
  // Register SignUp Repository singleton
  getIt.registerLazySingleton<SignUpRepo>(
    () => SignUpRepo(getIt<ApiService>()),
  );

  // Register SignUp Cubit as factory (new instance per use)
  getIt.registerFactory<SignUpCubit>(() => SignUpCubit(getIt<SignUpRepo>()));
}