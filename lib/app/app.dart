import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/di/injection_container.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/logic/cubit/auth_cubit.dart';

import 'app_router.dart';

class zalabia extends StatefulWidget {
  const zalabia({super.key});

  @override
  State<zalabia> createState() => _zalabiaState();
}

class _zalabiaState extends State<zalabia> {
  @override
  void initState() {
    super.initState();

    unawaited(sl<AuthCubit>().checkAuth());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>.value(
      value: sl<AuthCubit>(),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'بيت الزلابيا والبرعي',
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
