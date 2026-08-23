import 'package:find_pair07flu/game/game_cubit.dart';
import 'package:find_pair07flu/settings/settings_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit()
      : super(const SettingsState(
          currentLevel: 1,
          completedLevels: 0,
          totalLevels: GameCubit.totalLevels,
          isLoading: true,
        ));

  Future<void> loadProgress() async {
    final preferences = await SharedPreferences.getInstance();
    final currentLevel = preferences.getInt(GameCubit.levelKey) ?? 1;

    emit(SettingsState(
      currentLevel: currentLevel.clamp(1, GameCubit.totalLevels),
      completedLevels: (currentLevel - 1).clamp(0, GameCubit.totalLevels),
      totalLevels: GameCubit.totalLevels,
    ));
  }

  Future<void> resetProgress() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setInt(GameCubit.levelKey, 1);
    emit(const SettingsState(
      currentLevel: 1,
      completedLevels: 0,
      totalLevels: GameCubit.totalLevels,
    ));
  }
}