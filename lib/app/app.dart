import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zalabia_house/core/di/injection_container.dart';
import 'package:zalabia_house/core/theme/app_theme.dart';
import 'package:zalabia_house/core/theme/theme_cubit.dart';
import 'package:zalabia_house/features/auth/logic/cubit/auth_cubit.dart';

 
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
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(
          value: sl<AuthCubit>(),
        ),
        BlocProvider<ThemeCubit>.value(
          value: sl<ThemeCubit>(),
        ),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'بيت الزلابيا والبرعي',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,

            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}



 