// database_service.dart versi JSON
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/game_model.dart';

class DatabaseService {
  static List<Game> _games = [];

  static Future<void> init() async {
    await _loadGames();
    if (_games.isEmpty) {
      _games = Game.getDefaultGames();
      await _saveGames();
    }
  }

  static Future<void> _saveGames() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/games.json');
    final gamesJson = _games.map((g) => g.toJson()).toList();
    await file.writeAsString(jsonEncode(gamesJson));
  }

  static Future<void> _loadGames() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/games.json');
      if (await file.exists()) {
        final jsonString = await file.readAsString();
        final List<dynamic> gamesList = jsonDecode(jsonString);
        _games = gamesList.map((json) => Game.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint('Error loading games: $e');
    }
  }

  static List<Game> getAllGames() {
    return List.from(_games);
  }

  static Future<void> addGame(Game game) async {
    _games.add(game);
    await _saveGames();
  }

  static Future<void> deleteGame(String gameId) async {
    _games.removeWhere((g) => g.id == gameId);
    await _saveGames();
  }
}