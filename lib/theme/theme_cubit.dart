import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  static const _darkModeKey = 'dark_mode';

  ThemeCubit() : super(ThemeMode.light);

  Future<void> load() async {
    final preferences = await SharedPreferences.getInstance();
    emit(preferences.getBool(_darkModeKey) == true ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> toggle() async {
    final nextMode = state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    emit(nextMode);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_darkModeKey, nextMode == ThemeMode.dark);
  }
}