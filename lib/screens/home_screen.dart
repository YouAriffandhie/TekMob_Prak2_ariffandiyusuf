import 'package:flutter/material.dart';
import '../models/game_model.dart';
import '../widgets/game_card.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/category_filter.dart';
import 'game_detail_screen.dart';
import 'add_game_screen.dart';
import '../services/database_service.dart'; // Ganti ke DatabaseService

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'All';
  List<Game> games = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGames();
  }

  Future<void> _loadGames() async {
    setState(() {
      isLoading = true;
    });

    // Load games dari Hive database
    final loadedGames = DatabaseService.getAllGames();

    setState(() {
      games = loadedGames;
      isLoading = false;
    });
  }

  void _addGame(Game newGame) async {
    await _loadGames();
  }

  Future<void> _deleteGame(String gameId) async {
    // Hapus dari database
    await DatabaseService.deleteGame(gameId);
    // Reload games
    await _loadGames();
  }

  List<Game> get filteredGames {
    if (selectedCategory == 'All') {
      return games;
    }
    return games.where((game) => game.category == selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddGameScreen(onGameAdded: _addGame),
            ),
          );
        },
        backgroundColor: const Color(0xFF5C7E10),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Container(
        color: const Color(0xFF1B2838),
        child: Column(
          children: [
            _buildHeader(),
            CategoryFilter(
              selectedCategory: selectedCategory,
              onCategoryChanged: (category) {
                setState(() {
                  selectedCategory = category;
                });
              },
            ),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildGameList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2A475E), Color(0xFF1B2838)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF66C0F4).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF66C0F4).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.store, color: Color(0xFF66C0F4), size: 30),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Featured Games',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Discover top-rated games and special offers',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF66C0F4),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${filteredGames.length} Games',
              style: const TextStyle(
                color: Color(0xFF1B2838),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameList() {
    if (filteredGames.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.games, size: 64, color: Colors.grey[600]),
            const SizedBox(height: 16),
            Text(
              'No games found',
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddGameScreen(onGameAdded: _addGame),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5C7E10),
              ),
              child: const Text('Add Your First Game'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredGames.length,
      itemBuilder: (context, index) {
        final game = filteredGames[index];
        final originalIndex = games.indexOf(game);

        return Dismissible(
          key: Key(game.id),
          background: Container(
            color: Colors.red,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          direction: DismissDirection.endToStart,
          onDismissed: (direction) {
            _deleteGame(game.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${game.name} deleted'),
                duration: const Duration(seconds: 2),
              ),
            );
          },
          child: GameCard(
            game: game,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => GameDetailScreen(game: game),
                ),
              );
            },
          ),
        );
      },
    );
  }
}