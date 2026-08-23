import 'package:find_pair07flu/game/game_cubit.dart';
import 'package:find_pair07flu/settings/settings_cubit.dart';
import 'package:find_pair07flu/settings/settings_state.dart';
import 'package:find_pair07flu/theme/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  static const _levelColors = [
    Color(0xFFE86A92),
    Color(0xFF7B61FF),
    Color(0xFF3BA7A0),
    Color(0xFFF29B4B),
    Color(0xFF4B8BD8),
    Color(0xFFB46CD9),
    Color(0xFF46A65A),
    Color(0xFFE05A47),
    Color(0xFF4C6FFF),
    Color(0xFF1CA6C9),
    Color(0xFF8BBF45),
    Color(0xFFDC7042),
    Color(0xFF92715A),
  ];

  static const _levelIcons = [
    Icons.star_rounded,
    Icons.favorite_rounded,
    Icons.bolt_rounded,
    Icons.local_fire_department_rounded,
    Icons.diamond_rounded,
    Icons.music_note_rounded,
    Icons.lightbulb_rounded,
    Icons.rocket_launch_rounded,
    Icons.pets_rounded,
    Icons.public_rounded,
    Icons.water_drop_rounded,
    Icons.auto_awesome_rounded,
    Icons.cake_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SettingsCubit()..loadProgress(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Настройки')),
        body: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final themeCubit = BlocProvider.of<ThemeCubit>(context);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                Text(
                  'Твой прогресс',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Продолжай находить одинаковые пары',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 18),
                Card(
                  elevation: 0,
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: state.completedLevels > 0 ? () => _showLevels(context, state) : null,
                              child: Tooltip(
                                message: state.completedLevels > 0 ? 'Открыть уровни' : 'Пройди первый уровень',
                                child: Container(
                                  width: 62,
                                  height: 62,
                                  decoration: BoxDecoration(
                                    color: state.completedLevels > 0
                                        ? _levelColors[0]
                                        : Theme.of(context).colorScheme.surface.withValues(alpha: 0.65),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    state.completedLevels > 0 ? Icons.emoji_events_rounded : Icons.lock_open_rounded,
                                    color: Colors.white,
                                    size: 32,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Уровень ${state.currentLevel}',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 3),
                                  Text('${state.completedLevels} из ${state.totalLevels} пройдено'),
                                ],
                              ),
                            ),
                            Text(
                              '${(state.progress * 100).round()}%',
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            minHeight: 10,
                            value: state.progress,
                            backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.65),
                            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).colorScheme.primary),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Нажми на трофей, чтобы открыть уровни', style: Theme.of(context).textTheme.bodySmall),
                            const Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 32),
                Text('Внешний вид', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Card(
                  elevation: 0,
                  child: Column(
                    children: [
                      SwitchListTile.adaptive(
                        title: const Text('Темная тема'),
                        subtitle: Text(themeCubit.state == ThemeMode.dark ? 'Включена' : 'Выключена'),
                        secondary: Icon(themeCubit.state == ThemeMode.dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded),
                        value: themeCubit.state == ThemeMode.dark,
                        onChanged: (_) => themeCubit.toggle(),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.palette_outlined),
                        title: const Text('Стиль игры'),
                        subtitle: const Text('Яркие цвета и иконки'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showStyleInfo(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: () => _confirmReset(context),
                  icon: const Icon(Icons.restart_alt_rounded),
                  label: const Text('Сбросить прогресс'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _showStyleInfo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => const Padding(
        padding: EdgeInsets.fromLTRB(24, 4, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Стиль игры', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            SizedBox(height: 8),
            Text('Каждый уровень использует свой цвет и набор символов, чтобы игру было легче запоминать.'),
          ],
        ),
      ),
    );
  }

  void _showLevels(BuildContext context, SettingsState state) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.62,
        minChildSize: 0.45,
        maxChildSize: 0.9,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
          children: [
            Text('Все уровни', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${state.completedLevels} из ${state.totalLevels} уровней пройдено'),
            const SizedBox(height: 18),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.totalLevels,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.95,
              ),
              itemBuilder: (context, index) {
                final level = index + 1;
                final isCompleted = level <= state.completedLevels;
                final isCurrent = level == state.currentLevel;
                final active = isCompleted || isCurrent;
                return Card(
                  elevation: 0,
                  color: active ? _levelColors[index % _levelColors.length] : Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isCompleted ? Icons.check_rounded : (isCurrent ? _levelIcons[index % _levelIcons.length] : Icons.lock_outline_rounded),
                        color: active ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant,
                        size: 25,
                      ),
                      const SizedBox(height: 5),
                      Text('$level', style: TextStyle(color: active ? Colors.white : Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 17, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Icon(isCompleted ? Icons.star_rounded : Icons.star_border_rounded, color: isCompleted ? Colors.amber : Colors.white70, size: 16),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final shouldReset = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Сбросить прогресс?'),
        content: const Text('Все пройденные уровни будут заблокированы.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Отмена')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Сбросить')),
        ],
      ),
    );
    if (shouldReset == true && context.mounted) {
      await BlocProvider.of<SettingsCubit>(context).resetProgress();
      if (context.mounted) await BlocProvider.of<GameCubit>(context).resetProgress();
    }
  }
}