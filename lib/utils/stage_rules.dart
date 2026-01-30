class StageRules {
  static int fromXp(int xp) {
    if (xp >= 14) {
      return 2;
    }
    if (xp >= 7) {
      return 1;
    }
    return 0;
  }

  static String label(int stage) {
    switch (stage) {
      case 1:
        return '幼体';
      case 2:
        return '成熟';
      default:
        return '卵';
    }
  }

  static String emoji(int stage) {
    switch (stage) {
      case 1:
        return '🐣';
      case 2:
        return '🐥';
      default:
        return '🥚';
    }
  }

  static String ruleText() => 'XP 0-6 卵 / 7-13 幼体 / 14+ 成熟';
}
