import 'dart:math' as math;

import 'package:find_pair07flu/game/game_page.dart';
import 'package:find_pair07flu/game/game_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..forward().whenComplete(_openGame);
  }

  void _openGame() {
    if (!mounted) return;
    final gameCubit = BlocProvider.of<GameCubit>(context);
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        pageBuilder: (_, animation, _) => BlocProvider.value(
          value: gameCubit,
          child: const GamePage(title: 'Find Pair'),
        ),
        transitionDuration: const Duration(milliseconds: 500),
        transitionsBuilder: (_, animation, _, child) => FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: child,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = [
      Theme.of(context).colorScheme.primary,
      const Color(0xFFE86A92),
      const Color(0xFF3BA7A0),
      const Color(0xFFF29B4B),
    ];

    return Scaffold(
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final entrance = Curves.easeOutCubic.transform((_controller.value * 5).clamp(0.0, 1.0));
          final motion = math.sin(_controller.value * math.pi * 2);
          final pulse = 0.92 + math.sin(_controller.value * math.pi * 4) * 0.08;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.surface,
                  Theme.of(context).colorScheme.primaryContainer,
                ],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 300,
                    height: 330,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                    Transform.rotate(
                      angle: _controller.value * math.pi * 2,
                      child: Container(
                        width: 270,
                        height: 270,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.16),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    Transform.rotate(
                      angle: -_controller.value * math.pi * 1.4,
                      child: Container(
                        width: 215,
                        height: 215,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
                            width: 1,
                          ),
                        ),
                      ),
                    ),
                    ..._buildParticles(context, _controller.value),
                    Transform.scale(
                      scale: (0.7 + entrance * 0.3) * pulse,
                      child: Container(
                        width: 138,
                        height: 138,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.18),
                              blurRadius: 45,
                              spreadRadius: 18,
                            ),
                          ],
                        ),
                      ),
                    ),
                    _SplashCard(
                      color: colors[0],
                      icon: Icons.star_rounded,
                      angle: -0.28,
                      offset: Offset(-52 * entrance, -42 * entrance + motion * 5),
                      progress: entrance,
                    ),
                    _SplashCard(
                      color: colors[1],
                      icon: Icons.favorite_rounded,
                      angle: 0.28,
                      offset: Offset(52 * entrance, -42 * entrance - motion * 5),
                      progress: entrance,
                    ),
                    _SplashCard(
                      color: colors[2],
                      icon: Icons.bolt_rounded,
                      angle: 0.28,
                      offset: Offset(-52 * entrance, 42 * entrance - motion * 5),
                      progress: entrance,
                    ),
                    _SplashCard(
                      color: colors[3],
                      icon: Icons.diamond_rounded,
                      angle: -0.28,
                      offset: Offset(52 * entrance, 42 * entrance + motion * 5),
                      progress: entrance,
                    ),
                    Transform.rotate(
                      angle: math.sin(_controller.value * math.pi * 2) * 0.08,
                      child: Icon(
                        Icons.link_rounded,
                        size: 42,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _controller,
                      curve: const Interval(0.08, 0.42, curve: Curves.easeOut),
                    ),
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.25),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: _controller,
                        curve: const Interval(0.08, 0.42, curve: Curves.easeOutCubic),
                      )),
                      child: Column(
                        children: [
                          Text(
                            'Найди пару',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.6,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Запомни. Сопоставь. Победи.',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  letterSpacing: 0.4,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _buildParticles(BuildContext context, double progress) {
    const positions = [
      Offset(-126, -116),
      Offset(119, -90),
      Offset(-132, 92),
      Offset(128, 118),
      Offset(-92, 145),
      Offset(96, 150),
    ];
    final particleColor = Theme.of(context).colorScheme.primary;

    return positions.asMap().entries.map((entry) {
      final index = entry.key;
      final position = entry.value;
      final phase = progress * math.pi * 2 + index;
      final opacity = 0.22 + (math.sin(phase) + 1) * 0.22;
      final size = 5.0 + (index % 3) * 3;
      return Positioned(
        left: 150 + position.dx + math.sin(phase) * 6,
        top: 165 + position.dy + math.cos(phase) * 6,
        child: Opacity(
          opacity: opacity,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: particleColor, shape: BoxShape.circle),
          ),
        ),
      );
    }).toList();
  }
}

class _SplashCard extends StatelessWidget {
  const _SplashCard({
    required this.color,
    required this.icon,
    required this.angle,
    required this.offset,
    required this.progress,
  });

  final Color color;
  final IconData icon;
  final double angle;
  final Offset offset;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: offset,
      child: Transform.rotate(
        angle: angle * (0.45 + progress * 0.55),
        child: Opacity(
          opacity: Curves.easeOut.transform(progress),
          child: Container(
            width: 64,
            height: 78,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }
}