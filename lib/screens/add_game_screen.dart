import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../models/game_model.dart';
import '../services/database_service.dart'; // Ganti ke DatabaseService

class AddGameScreen extends StatefulWidget {
  final Function(Game) onGameAdded;

  const AddGameScreen({super.key, required this.onGameAdded});

  @override
  State<AddGameScreen> createState() => _AddGameScreenState();
}

class _AddGameScreenState extends State<AddGameScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _longDescriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _developerController = TextEditingController();
  final _publisherController = TextEditingController();
  final _releaseDateController = TextEditingController();

  String _selectedCategory = 'Action';
  double _rating = 4.0;
  File? _selectedImage;
  bool _isLoading = false;

  final List<String> _categories = [
    'Action', 'Strategy', 'RPG', 'Battle Royale', 'Adventure'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _longDescriptionController.dispose();
    _priceController.dispose();
    _developerController.dispose();
    _publisherController.dispose();
    _releaseDateController.dispose();
    super.dispose();
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (pickedFile != null && mounted) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  Future<void> _pickImageFromCamera() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedFile = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (pickedFile != null && mounted) {
        setState(() {
          _selectedImage = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error taking photo: $e')),
        );
      }
    }
  }

  Future<String?> _saveImageToLocal() async {
    if (_selectedImage == null) return null;

    try {
      // Dapatkan direktori aplikasi
      final Directory directory = await getApplicationDocumentsDirectory();

      // Buat folder games jika belum ada
      final Directory gamesDir = Directory('${directory.path}/game_images');
      if (!await gamesDir.exists()) {
        await gamesDir.create(recursive: true);
      }

      // Generate nama file unik
      final String fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(_selectedImage!.path)}';
      final String savedPath = '${gamesDir.path}/$fileName';

      // Copy file ke direktori aplikasi
      await _selectedImage!.copy(savedPath);

      debugPrint('Image saved to: $savedPath');
      return savedPath;
    } catch (e) {
      debugPrint('Error saving image: $e');
      return null;
    }
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF16202D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Pilih Gambar Game',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildPickerOption(
                  icon: Icons.photo_library,
                  label: 'Galeri',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromGallery();
                  },
                ),
                _buildPickerOption(
                  icon: Icons.camera_alt,
                  label: 'Kamera',
                  onTap: () {
                    Navigator.pop(context);
                    _pickImageFromCamera();
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPickerOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1B2838),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF66C0F4), size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Future<void> _saveGame() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedImage == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Silakan pilih gambar untuk game')),
        );
      }
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Simpan gambar ke penyimpanan lokal
      final String? savedImagePath = await _saveImageToLocal();

      if (savedImagePath == null) {
        throw Exception('Gagal menyimpan gambar');
      }

      // Buat game baru
      final Game newGame = Game(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        description: _descriptionController.text,
        longDescription: _longDescriptionController.text,
        price: _priceController.text,
        rating: _rating,
        imageColorValue: _getColorForCategory(_selectedCategory).value,
        category: _selectedCategory,
        developer: _developerController.text,
        publisher: _publisherController.text,
        releaseDate: _releaseDateController.text,
        screenshots: ['Screenshot 1', 'Screenshot 2', 'Screenshot 3'],
        systemRequirements: {
          'OS': 'Windows 10',
          'Processor': 'Intel Core i5',
          'Memory': '8 GB RAM',
          'Graphics': 'NVIDIA GTX 1060',
          'Storage': '50 GB available space',
        },
        imagePath: savedImagePath,
      );

      if (mounted) {
        // Simpan ke database
        await DatabaseService.addGame(newGame);

        // Panggil callback
        widget.onGameAdded(newGame);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Game berhasil ditambahkan!')),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Color _getColorForCategory(String category) {
    switch (category) {
      case 'Action':
        return const Color(0xFFE85D3A);
      case 'Strategy':
        return const Color(0xFF66C0F4);
      case 'RPG':
        return const Color(0xFFE6B123);
      case 'Battle Royale':
        return const Color(0xFFD93B28);
      case 'Adventure':
        return const Color(0xFF8B4513);
      default:
        return const Color(0xFF66C0F4);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Game Baru', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF171A21),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        color: const Color(0xFF1B2838),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Picker Section
                _buildImagePicker(),
                const SizedBox(height: 20),

                // Form Fields
                _buildTextField('Nama Game', _nameController, Icons.gamepad),
                const SizedBox(height: 16),

                _buildTextField('Deskripsi Singkat', _descriptionController, Icons.description, maxLines: 2),
                const SizedBox(height: 16),

                _buildTextField('Deskripsi Lengkap', _longDescriptionController, Icons.article, maxLines: 4),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField('Harga', _priceController, Icons.attach_money),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildCategoryDropdown(),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _buildRatingSlider(),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _buildTextField('Developer', _developerController, Icons.business),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTextField('Publisher', _publisherController, Icons.publish),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _buildTextField('Tanggal Rilis', _releaseDateController, Icons.calendar_today),
                const SizedBox(height: 24),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _saveGame,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5C7E10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Simpan Game',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImagePicker() {
    return GestureDetector(
      onTap: _showImagePickerDialog,
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF16202D),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A475E)),
        ),
        child: _selectedImage != null
            ? ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            _selectedImage!,
            fit: BoxFit.cover,
          ),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey[400]),
            const SizedBox(height: 10),
            Text(
              'Tap untuk pilih gambar game',
              style: TextStyle(color: Colors.grey[400]),
            ),
            const SizedBox(height: 5),
            Text(
              'Galeri • Kamera',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: const Color(0xFF66C0F4)),
        filled: true,
        fillColor: const Color(0xFF16202D),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2A475E)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2A475E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF66C0F4)),
        ),
      ),
      validator: (String? value) {
        if (value == null || value.isEmpty) {
          return 'Field ini harus diisi';
        }
        return null;
      },
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: _selectedCategory,
      dropdownColor: const Color(0xFF16202D),
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Kategori',
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: const Icon(Icons.category, color: Color(0xFF66C0F4)),
        filled: true,
        fillColor: const Color(0xFF16202D),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF2A475E)),
        ),
      ),
      items: _categories.map((String category) {
        return DropdownMenuItem<String>(
          value: category,
          child: Text(category),
        );
      }).toList(),
      onChanged: (String? value) {
        if (value != null) {
          setState(() {
            _selectedCategory = value;
          });
        }
      },
      validator: (String? value) {
        if (value == null || value.isEmpty) {
          return 'Pilih kategori';
        }
        return null;
      },
    );
  }

  Widget _buildRatingSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rating: ${_rating.toStringAsFixed(1)}',
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        Slider(
          value: _rating,
          min: 0,
          max: 5,
          divisions: 10,
          activeColor: Colors.amber,
          inactiveColor: Colors.grey,
          onChanged: (double value) {
            setState(() {
              _rating = value;
            });
          },
        ),
      ],
    );
  }
}