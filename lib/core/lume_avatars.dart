/// Centralized player avatar and emoji utility for Play Lume.
class LumeAvatars {
  const LumeAvatars._();

  static const List<String> pool = [
    '😀', '😎', '🤠', '🐼', '🐸', '🦊', '🐯', '🐻', '🐵', '🦄',
    '👻', '🤖', '😼', '🐙', '🍕', '⚡', '🎭', '🎲', '🎮', '🚀',
  ];

  /// Returns a deterministic emoji avatar for a given player index.
  static String emojiForIndex(int index) {
    if (pool.isEmpty) return '🎲';
    return pool[index.abs() % pool.length];
  }

  /// Returns a deterministic emoji avatar for a given player name.
  static String emojiForName(String name) {
    if (name.isEmpty) return '😀';
    final code = name.codeUnits.fold(0, (sum, c) => sum + c);
    return pool[code % pool.length];
  }
}
