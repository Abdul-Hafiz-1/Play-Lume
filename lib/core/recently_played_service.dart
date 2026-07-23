import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecentlyPlayedItem {
  final String gameId;
  final DateTime lastPlayedAt;

  const RecentlyPlayedItem({
    required this.gameId,
    required this.lastPlayedAt,
  });

  Map<String, dynamic> toJson() => {
        'gameId': gameId,
        'lastPlayedAt': lastPlayedAt.toIso8601String(),
      };

  factory RecentlyPlayedItem.fromJson(Map<String, dynamic> json) => RecentlyPlayedItem(
        gameId: json['gameId'] as String,
        lastPlayedAt: DateTime.parse(json['lastPlayedAt'] as String),
      );
}

class RecentlyPlayedService extends ChangeNotifier {
  static const String _storageKey = 'recently_played_games';
  
  // Singleton instance
  static final RecentlyPlayedService _instance = RecentlyPlayedService._internal();
  factory RecentlyPlayedService() => _instance;
  RecentlyPlayedService._internal();

  List<RecentlyPlayedItem> items = [];

  /// Load recently played games from local storage
  Future<void> loadRecentGames() async {
    try {
      debugPrint('RecentlyPlayed: loadRecentGames starting...');
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);
      if (jsonString != null) {
        final List<dynamic> decoded = json.decode(jsonString);
        final list = decoded
            .map((item) => RecentlyPlayedItem.fromJson(item as Map<String, dynamic>))
            .toList();
        
        // Sort descending by lastPlayedAt
        list.sort((a, b) => b.lastPlayedAt.compareTo(a.lastPlayedAt));
        
        items = list.take(4).toList();
        debugPrint('Home loaded recents: ${items.map((e) => e.gameId).toList()}');
      } else {
        debugPrint('RecentlyPlayed: No recent games found in storage.');
        items = [];
      }
      notifyListeners();
    } catch (e) {
      debugPrint('RecentlyPlayed: Error loading recently played games: $e');
      items = [];
      notifyListeners();
    }
  }

  /// Add or update a recently played game
  Future<void> addRecentlyPlayed(String gameId) async {
    try {
      debugPrint('Saving recent game: $gameId');
      final prefs = await SharedPreferences.getInstance();
      
      // Read the previous list directly from storage to prevent race conditions
      final jsonString = prefs.getString(_storageKey);
      List<RecentlyPlayedItem> currentList = [];
      if (jsonString != null) {
        final List<dynamic> decoded = json.decode(jsonString);
        currentList = decoded
            .map((item) => RecentlyPlayedItem.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      
      debugPrint('RecentlyPlayed: Previous stored list: ${currentList.map((e) => e.gameId).toList()}');

      // Remove existing item if present to avoid duplicates
      currentList.removeWhere((item) => item.gameId == gameId);

      // Add the new item at the beginning
      currentList.insert(
        0,
        RecentlyPlayedItem(
          gameId: gameId,
          lastPlayedAt: DateTime.now(),
        ),
      );

      // Keep only the latest 4 unique games
      final updatedList = currentList.take(4).toList();

      // Save to SharedPreferences
      final newJsonString = json.encode(updatedList.map((item) => item.toJson()).toList());
      await prefs.setString(_storageKey, newJsonString);
      
      debugPrint('Updated recently played list: ${updatedList.map((e) => e.gameId).toList()}');

      // Update the in-memory list and notify listeners
      items = updatedList;
      notifyListeners();
    } catch (e) {
      debugPrint('RecentlyPlayed: Error adding recently played game: $e');
    }
  }

  /// Clear recently played games (mainly for testing/debugging)
  Future<void> clearRecentlyPlayed() async {
    try {
      debugPrint('RecentlyPlayed: clearRecentlyPlayed called.');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_storageKey);
      items = [];
      notifyListeners();
      debugPrint('RecentlyPlayed: Cleared successfully.');
    } catch (e) {
      debugPrint('RecentlyPlayed: Error clearing storage: $e');
    }
  }
}
