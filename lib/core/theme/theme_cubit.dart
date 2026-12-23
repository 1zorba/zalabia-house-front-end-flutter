import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  static const String _themeKey = 'app_theme_mode';

  ThemeCubit() : super(ThemeMode.light) {
    loadTheme();
  }

  Future<void> loadTheme() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final savedTheme = preferences.getString(_themeKey);

      final ThemeMode themeMode;

      switch (savedTheme) {
        case 'dark':
          themeMode = ThemeMode.dark;
          break;
        case 'system':
          themeMode = ThemeMode.system;
          break;
        case 'light':
        default:
          themeMode = ThemeMode.light;
      }

      if (!isClosed) {
        emit(themeMode);
      }
    } catch (_) {
      // عند فشل قراءة الإعدادات نستمر بالوضع الفاتح.
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    // نحدث الواجهة مباشرة دون انتظار التخزين.
    emit(mode);

    try {
      final preferences = await SharedPreferences.getInstance();

      final value = switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };

      await preferences.setString(_themeKey, value);
    } catch (_) {
      // يبقى الاختيار فعالًا خلال الجلسة الحالية.
    }
  }

  Future<void> toggleTheme() async {
    final newTheme = state == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;

    await setTheme(newTheme);
  }
}