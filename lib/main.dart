import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'screens/home_screen.dart';
import 'services/database_service.dart';

void main() async {
  // Pastikan WidgetsFlutterBinding diinisialisasi
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Hive database
  await Hive.initFlutter();

  // Inisialisasi database service
  await DatabaseService.init();

  // Jalankan aplikasi
  runApp(const SteamGameListApp());
}

class SteamGameListApp extends StatelessWidget {
  const SteamGameListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Steam Game List',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF1B2838),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}