import '../models/game_model.dart';

/// Central discovery and registry service for all Play Lume games.
/// Provides typed queries, player filtering, vibe categorizations,
/// and recently played game ordering.
class GameRegistry {
  const GameRegistry._();

  /// All supported games in the official catalog.
  static List<Game> get allGames => List.unmodifiable(games);

  /// Find a game by its unique identifier.
  static Game? findById(String id) {
    try {
      return games.firstWhere((g) => g.id.toLowerCase() == id.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  /// Featured flagship game (defaults to Mafia).
  static Game get featuredGame {
    return findById('mafia') ?? games.first;
  }

  /// Curated top picks (excluding a specified game).
  static List<Game> topPicks({String? excludeId}) {
    if (excludeId == null) return allGames;
    return games.where((g) => g.id != excludeId).toList();
  }

  /// Filter games by player count.
  static bool matchesPlayerCount(Game game, String? filter) {
    if (filter == null || filter.isEmpty) return true;
    switch (filter) {
      case '2-4':
        return game.minPlayers <= 4 && game.maxPlayers >= 2;
      case '5-8':
        return game.minPlayers <= 8 && game.maxPlayers >= 5;
      case '9+':
        return game.maxPlayers >= 9;
      default:
        return true;
    }
  }

  /// Filter games by vibe / category.
  static bool matchesVibe(Game game, String? vibe) {
    if (vibe == null || vibe.isEmpty) return true;
    return game.vibe.toLowerCase() == vibe.toLowerCase();
  }

  /// Filter games by search query across name and description.
  static bool matchesSearch(Game game, String query) {
    if (query.trim().isEmpty) return true;
    final q = query.trim().toLowerCase();
    return game.name.toLowerCase().contains(q) ||
        game.description.toLowerCase().contains(q);
  }
}
