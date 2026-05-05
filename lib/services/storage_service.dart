import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models/game_model.dart';

class StorageService {
  static const String _gamesKey = 'saved_games';

  // Simpan semua game ke storage
  static Future<void> saveGames(List<Game> games) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Konversi game ke JSON
      List<Map<String, dynamic>> gamesJson = games.map((game) => game.toJson()).toList();
      String gamesString = jsonEncode(gamesJson);

      // Simpan ke SharedPreferences
      await prefs.setString(_gamesKey, gamesString);

      debugPrint('Games saved successfully: ${games.length} games');
    } catch (e) {
      debugPrint('Error saving games: $e');
    }
  }

  // Load semua game dari storage
  static Future<List<Game>> loadGames() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? gamesString = prefs.getString(_gamesKey);

      if (gamesString == null) {
        debugPrint('No saved games found, returning default list');
        return Game.getGames();
      }

      List<dynamic> gamesJson = jsonDecode(gamesString);
      List<Game> games = gamesJson.map((json) => Game.fromJson(json)).toList();

      debugPrint('Games loaded successfully: ${games.length} games');
      return games;
    } catch (e) {
      debugPrint('Error loading games: $e');
      return Game.getGames();
    }
  }

  // Hapus semua data
  static Future<void> clearAllGames() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_gamesKey);
      debugPrint('All games cleared');
    } catch (e) {
      debugPrint('Error clearing games: $e');
    }
  }

  // Simpan gambar ke local storage
  static Future<String?> saveImageToLocal(File imageFile) async {
    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final Directory gamesDir = Directory('${appDir.path}/game_images');

      if (!await gamesDir.exists()) {
        await gamesDir.create(recursive: true);
      }

      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecondsSinceEpoch}.png';
      final String savedPath = '${gamesDir.path}/$fileName';

      await imageFile.copy(savedPath);

      debugPrint('Image saved to: $savedPath');
      return savedPath;
    } catch (e) {
      debugPrint('Error saving image: $e');
      return null;
    }
  }

  // Hapus gambar dari local storage
  static Future<void> deleteImageFromLocal(String imagePath) async {
    try {
      if (imagePath.isNotEmpty) {
        final File imageFile = File(imagePath);
        if (await imageFile.exists()) {
          await imageFile.delete();
          debugPrint('Image deleted: $imagePath');
        }
      }
    } catch (e) {
      debugPrint('Error deleting image: $e');
    }
  }
}