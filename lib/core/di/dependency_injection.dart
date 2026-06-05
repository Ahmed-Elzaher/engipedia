import 'package:dio/dio.dart';
import 'package:engipedia/features/sign_in/data/sign_in_repo.dart';
import 'package:engipedia/features/sign_in/logic/sign_in_cubit.dart';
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

  // Register SignIn Repository singleton
  getIt.registerLazySingleton<SignInRepo>(
    () => SignInRepo(getIt<ApiService>()),
  );

  // Register SignIn Cubit as factory (new instance per use)
  getIt.registerFactory<SignInCubit>(() => SignInCubit(getIt<SignInRepo>()));
}
