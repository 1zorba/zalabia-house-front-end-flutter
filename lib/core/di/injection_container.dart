import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:zalabia_house/core/network/api_client.dart';
import 'package:zalabia_house/core/storage/secure_storage_service.dart';
import 'package:zalabia_house/core/theme/theme_cubit.dart';

import 'package:zalabia_house/features/auth/data/repositories/auth_repository.dart';
import 'package:zalabia_house/features/auth/data/services/auth_service.dart';
import 'package:zalabia_house/features/auth/logic/cubit/auth_cubit.dart';
import 'package:zalabia_house/features/auth/logic/cubit/login_cubit.dart';
import 'package:zalabia_house/features/auth/logic/cubit/register_cubit.dart';
import 'package:zalabia_house/features/auth/logic/cubit/verify_email_cubit.dart';

import 'package:zalabia_house/features/categories/data/services/categories_service.dart';
import 'package:zalabia_house/features/categories/data/repositories/categories_repository.dart';
import 'package:zalabia_house/features/categories/logic/cubit/categories_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // 1. Core

  sl.registerLazySingleton<http.Client>(() => http.Client());

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(sl<FlutterSecureStorage>()),
  );

  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl<http.Client>()));

  // 2. Theme

  sl.registerLazySingleton<ThemeCubit>(() => ThemeCubit());

  // 3. Auth Service

  sl.registerLazySingleton<AuthService>(() => AuthService(sl<ApiClient>()));

  // 4. Auth Repository

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(
      authService: sl<AuthService>(),
      secureStorage: sl<SecureStorageService>(),
    ),
  );

  // 5. Auth Cubits

  sl.registerLazySingleton<AuthCubit>(() => AuthCubit(sl<AuthRepository>()));

  sl.registerFactory<LoginCubit>(
    () => LoginCubit(
      authRepository: sl<AuthRepository>(),
      authCubit: sl<AuthCubit>(),
    ),
  );

  sl.registerFactory<RegisterCubit>(() => RegisterCubit(sl<AuthRepository>()));

  sl.registerFactory<VerifyEmailCubit>(
    () => VerifyEmailCubit(sl<AuthRepository>()),
  );

  // 6. Categories Service

  sl.registerLazySingleton<CategoriesService>(
    () => CategoriesService(sl<ApiClient>()),
  );

  // 7. Categories Repository

  sl.registerLazySingleton<CategoriesRepository>(
    () => CategoriesRepository(sl<CategoriesService>()),
  );

  // 8. Categories Cubit

  sl.registerFactory<CategoriesCubit>(
    () => CategoriesCubit(sl<CategoriesRepository>()),
  );
}
