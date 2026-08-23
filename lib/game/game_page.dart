import 'package:find_pair07flu/game/game_cubit.dart';
import 'package:find_pair07flu/game/game_state.dart';
import 'package:find_pair07flu/settings/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.title});

  final String title;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<GameCubit>(context).startGame();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GameCubit, GameState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) async {
        if (state.status == GameStatus.levelComplete) {
          final completedLevel = state.level;
          await Future<void>.delayed(const Duration(milliseconds: 1100));
          if (!context.mounted) return;
          final cubit = BlocProvider.of<GameCubit>(context);
          if (cubit.state.status == GameStatus.levelComplete && cubit.state.level == completedLevel) {
            await cubit.nextLevel();
          }
        } else if (state.status == GameStatus.gameWon) {
          await showDialog<void>(
            context: context,
            barrierDismissible: false,
            builder: (_) => AlertDialog(
              title: const Text('Победа!'),
              content: const Text('Вы прошли все уровни.'),
              actions: [
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    BlocProvider.of<GameCubit>(context).restartLevel();
                  },
                  child: const Text('Сыграть еще раз'),
                ),
              ],
            ),
          );
        }
      },
      child: BlocBuilder<GameCubit, GameState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
              title: Text("Уровень ${state.level}"),
              actions: [
                IconButton(
                  tooltip: 'Начать заново',
                  icon: const Icon(Icons.refresh),
                  onPressed: () => BlocProvider.of<GameCubit>(context).restartLevel(),
                ),
                IconButton(
                  tooltip: 'Настройки',
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsPage()),
                    );
                  },
                ),
              ],
            ),
            body: Stack(
              children: [
                Column(
                  children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ходы: ${state.moves}', style: Theme.of(context).textTheme.titleMedium),
                      Text('Время: ${state.secondsRemaining} c', style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(20),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: getCrossAxisCounts(state.cards.length),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1,
                    ),
                    itemCount: state.cards.length,
                    itemBuilder: (context, index) {
                      final card = state.cards[index];
                      final isVisible = card.isOpened || card.isMatched;
                      return GestureDetector(
                        onTap: () => BlocProvider.of<GameCubit>(context).cardTap(index),
                        child: AnimatedScale(
                          scale: card.isMatched ? 1.06 : 1,
                          duration: const Duration(milliseconds: 180),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                            decoration: BoxDecoration(
                              color: isVisible ? card.color : Theme.of(context).colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 5, offset: const Offset(0, 3)),
                              ],
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                              child: isVisible
                                  ? Icon(card.icon, key: const ValueKey('open'), color: Colors.white, size: 34)
                                  : const Icon(Icons.question_mark, key: ValueKey('closed'), color: Colors.white70, size: 30),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                  ],
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: state.status == GameStatus.levelComplete
                      ? Center(
                          key: const ValueKey('level-complete'),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 36),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.16),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.celebration_rounded, size: 48),
                                const SizedBox(height: 8),
                                Text('Уровень ${state.level} пройден!', style: Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 4),
                                Text('Ходов: ${state.moves}'),
                              ],
                            ),
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey('no-level-complete')),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  int getCrossAxisCounts(int cardsCounts) {
    if (cardsCounts <= 4) {
      return 2;
    } 
    if (cardsCounts <= 9) {
      return 3;
    }
    return 4;
  }
}