class SettingsState {
  final int currentLevel;
  final int completedLevels;
  final int totalLevels;
  final bool isLoading;

  const SettingsState({
    required this.currentLevel,
    required this.completedLevels,
    required this.totalLevels,
    this.isLoading = false,
  });

  double get progress {
    if (totalLevels == 0) return 0;
    return (currentLevel / totalLevels).clamp(0.0, 1.0);
  }
}