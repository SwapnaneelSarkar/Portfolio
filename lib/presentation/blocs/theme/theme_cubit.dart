import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Light/dark preference. Light until the visitor picks dark, then the choice
/// is remembered.
class ThemeCubit extends Cubit<ThemeMode> {
  static const _key = 'theme_mode';

  ThemeCubit() : super(ThemeMode.light) {
    _restore();
  }

  Future<void> _restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      switch (prefs.getString(_key)) {
        case 'light':
          emit(ThemeMode.light);
        case 'dark':
          emit(ThemeMode.dark);
      }
    } catch (_) {
      // Storage blocked (private window): stay on light.
    }
  }

  /// Flips to the opposite of whatever is currently showing.
  Future<void> toggle(Brightness showing) async {
    final next =
        showing == Brightness.dark ? ThemeMode.light : ThemeMode.dark;
    emit(next);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, next.name);
    } catch (_) {}
  }
}

extension ShownTheme on BuildContext {
  /// Whether the app is showing its dark theme. Use this rather than the
  /// ambient [Theme], which is dark inside the light theme's ink blocks.
  bool get showsDark => switch (watch<ThemeCubit>().state) {
        ThemeMode.dark => true,
        ThemeMode.light => false,
        ThemeMode.system =>
          MediaQuery.platformBrightnessOf(this) == Brightness.dark,
      };
}
