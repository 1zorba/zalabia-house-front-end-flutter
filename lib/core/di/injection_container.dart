import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Core
import '../network/api_client.dart';
import '../storage/secure_storage_service.dart';

// Auth - Services
import '../../features/auth/data/services/auth_service.dart';

// Auth - Repositories
import '../../features/auth/data/repositories/auth_repository.dart';

// Auth - Cubits
import '../../features/auth/logic/cubit/auth_cubit.dart';
import '../../features/auth/logic/cubit/login_cubit.dart';
import '../../features/auth/logic/cubit/register_cubit.dart';
import '../../features/auth/logic/cubit/verify_email_cubit.dart';

final GetIt sl = GetIt.instance;

Future<void> initializeDependencies() async {
  // ============================================================
  // 1. Core Dependencies
  // ============================================================

  sl.registerLazySingleton<http.Client>(() => http.Client());

  sl.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(),
  );

  sl.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(sl<FlutterSecureStorage>()),
  );

  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl<http.Client>()));

  // ============================================================
  // 2. Auth Services
  // ============================================================

  sl.registerLazySingleton<AuthService>(() => AuthService(sl<ApiClient>()));

  // ============================================================
  // 3. Auth Repositories
  // ============================================================

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(
      authService: sl<AuthService>(),
      secureStorage: sl<SecureStorageService>(),
    ),
  );

  // ============================================================
  // 4. Auth Cubits
  // ============================================================

  // نسخة واحدة مشتركة طوال عمر التطبيق.
  sl.registerLazySingleton<AuthCubit>(() => AuthCubit(sl<AuthRepository>()));

  // نسخة جديدة لكل عملية إنشاء LoginCubit.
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
}
