import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

part 'game_model.g.dart';

@HiveType(typeId: 0)
class Game extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String longDescription;

  @HiveField(4)
  final String price;

  @HiveField(5)
  final double rating;

  @HiveField(6)
  final int imageColorValue;

  @HiveField(7)
  final String category;

  @HiveField(8)
  final String developer;

  @HiveField(9)
  final String publisher;

  @HiveField(10)
  final String releaseDate;

  @HiveField(11)
  final List<String> screenshots;

  @HiveField(12)
  final Map<String, String> systemRequirements;

  @HiveField(13)
  final String? imagePath;

  // ✅ Constructor sekarang pakai imageColorValue langsung
  Game({
    required this.id,
    required this.name,
    required this.description,
    required this.longDescription,
    required this.price,
    required this.rating,
    required this.imageColorValue,
    required this.category,
    required this.developer,
    required this.publisher,
    required this.releaseDate,
    required this.screenshots,
    required this.systemRequirements,
    this.imagePath,
  });

  // ✅ Getter untuk pakai di UI seperti biasa
  Color get imageColor => Color(imageColorValue);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'longDescription': longDescription,
      'price': price,
      'rating': rating,
      'imageColor': imageColorValue,
      'category': category,
      'developer': developer,
      'publisher': publisher,
      'releaseDate': releaseDate,
      'screenshots': screenshots,
      'systemRequirements': systemRequirements,
      'imagePath': imagePath,
    };
  }

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      longDescription: json['longDescription'],
      price: json['price'],
      rating: (json['rating'] as num).toDouble(),
      imageColorValue: json['imageColor'],  // ✅ langsung int
      category: json['category'],
      developer: json['developer'],
      publisher: json['publisher'],
      releaseDate: json['releaseDate'],
      screenshots: List<String>.from(json['screenshots']),
      systemRequirements: Map<String, String>.from(json['systemRequirements']),
      imagePath: json['imagePath'],
    );
  }

  static List<Game> getDefaultGames() {
    return [
      Game(
        id: 'csgo_1',
        name: 'Counter-Strike 2',
        description: 'Free-to-play tactical FPS with updated graphics.',
        longDescription: '''Counter-Strike 2 is the largest technical leap in Counter-Strike history.

Key Features:
- Updated graphics and physics
- New smoke grenade mechanics
- Improved sound system
- Enhanced matchmaking system''',
        price: 'Free',
        rating: 4.8,
        imageColorValue: 0xFFE85D3A,  // ✅ langsung int
        category: 'Action',
        developer: 'Valve Corporation',
        publisher: 'Valve Corporation',
        releaseDate: 'September 27, 2023',
        screenshots: ['Gameplay action', 'Dust 2 map'],
        systemRequirements: {
          'OS': 'Windows 10',
          'Processor': 'Intel Core i5',
          'Memory': '8 GB RAM',
          'Graphics': 'NVIDIA GTX 1060',
          'Storage': '85 GB',
        },
        imagePath: null,
      ),
      Game(
        id: 'dota2_2',
        name: 'Dota 2',
        description: 'Legendary MOBA with deep strategy.',
        longDescription: '''Dota 2 is a multiplayer online battle arena game.

Key Features:
- Over 120 unique heroes
- Regular updates
- Competitive ranked matchmaking''',
        price: 'Free',
        rating: 4.7,
        imageColorValue: 0xFF66C0F4,  // ✅ langsung int
        category: 'Strategy',
        developer: 'Valve Corporation',
        publisher: 'Valve Corporation',
        releaseDate: 'July 9, 2013',
        screenshots: ['Team fight', 'Hero selection'],
        systemRequirements: {
          'OS': 'Windows 7',
          'Processor': 'Dual-core',
          'Memory': '4 GB RAM',
          'Graphics': 'NVIDIA GeForce 8600',
          'Storage': '60 GB',
        },
        imagePath: null,
      ),
    ];
  }
}