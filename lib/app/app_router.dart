import 'dart:async';

import 'package:flutter/material.dart';
 import 'package:go_router/go_router.dart';
import 'package:zalabia_house/features/auth/ui/screens/Home_screen.dart';
import 'package:zalabia_house/features/categories/ui/screens/categories_screen.dart';
import 'package:zalabia_house/features/home/splash_screen.dart';

import '../core/di/injection_container.dart';
import '../features/auth/logic/cubit/auth_cubit.dart';
import '../features/auth/logic/cubit/auth_state.dart';

import '../features/auth/ui/screens/login_screen.dart';
import '../features/auth/ui/screens/register_screen.dart';
import '../features/auth/ui/screens/verify_email_screen.dart';

import 'route_names.dart';

class AppRouter {
  AppRouter._();

  static final AuthCubit _authCubit = sl<AuthCubit>();

  static final _AuthRefreshListenable _refreshListenable =
      _AuthRefreshListenable(_authCubit);

  static final GoRouter router = GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: _refreshListenable,
    routes: [
      // Splash
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // Login
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),

      // Register
      GoRoute(
        path: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),

      // Verify Email
      GoRoute(
        path: RouteNames.verifyEmail,
        builder: (context, state) {
          final email = state.uri.queryParameters['email'] ?? '';

          return VerifyEmailScreen(email: email);
        },
      ),

      // Home
      GoRoute(
        path: RouteNames.home,
        builder: (context, state) => const HomeScreen(),
      ),
    ],

    // حماية المسارات
    redirect: (context, state) {
      final authStatus = _authCubit.state.status;
      final currentPath = state.matchedLocation;

      final isSplash = currentPath == RouteNames.splash;
      final isAuthPage =
          currentPath == RouteNames.login ||
          currentPath == RouteNames.register ||
          currentPath == RouteNames.verifyEmail;

      // انتظر انتهاء فحص الجلسة
      if (authStatus == AuthStatus.initial ||
          authStatus == AuthStatus.loading) {
        return isSplash ? null : RouteNames.splash;
      }

      // المستخدم مسجل دخوله
      if (authStatus == AuthStatus.authenticated) {
        if (isSplash || isAuthPage) {
          return RouteNames.home;
        }
        if (authStatus == AuthStatus.failure) {
          return null;
        }
        return null;
      }

      // المستخدم غير مسجل أو تعذر التحقق من جلسته
      if (isSplash || currentPath == RouteNames.home) {
        return RouteNames.login;
      }

      return null;
    },
  );
}

// ============================================================
// الاستماع لتغيّر حالة المصادقة وإعادة تقييم redirect
// ============================================================

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(AuthCubit authCubit) {
    _subscription = authCubit.stream.listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

// ============================================================
// شاشة التحميل أثناء التحقق من الجلسة
// ============================================================
