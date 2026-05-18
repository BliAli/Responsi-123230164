import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/meal_model.dart';
import '../services/api_service.dart';
import '../controllers/favorit_controller.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _apiService = ApiService();
  Meal? meal;
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadMealDetail();
  }

  void _loadMealDetail() async {
    try {
      final args = Get.arguments;
      if (args == null) {
        if (mounted) {
          setState(() {
            errorMessage = 'ID makanan tidak ditemukan';
            isLoading = false;
          });
        }
        return;
      }
      final String idMeal = args.toString();
      final result = await _apiService.fetchMealById(idMeal);
      if (mounted) {
        setState(() {
          meal = result;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
          isLoading = false;
        });
      }
    }
  }

  Future<void> _launchUrl(String url) async {
    if (url.isEmpty) {
      Get.snackbar(
        'Info',
        'URL sumber tidak tersedia',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        'Error',
        'Tidak dapat membuka URL',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Makanan')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage.isNotEmpty || meal == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Makanan')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 50, color: Colors.grey),
              const SizedBox(height: 10),
              Text(errorMessage.isNotEmpty
                  ? errorMessage
                  : 'Gagal memuat detail makanan'),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLoading = true;
                    errorMessage = '';
                  });
                  _loadMealDetail();
                },
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final favoritController = Get.find<FavoritController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(meal!.strMeal),
        actions: [
          Obx(
            () => IconButton(
              icon: Icon(
                favoritController.isFavorite(meal!.idMeal)
                    ? Icons.favorite
                    : Icons.favorite_border,
                color: favoritController.isFavorite(meal!.idMeal)
                    ? Colors.red
                    : null,
              ),
              onPressed: () => favoritController.toggleFavorite(meal!),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Meal Image
            SizedBox(
              width: double.infinity,
              height: 250,
              child: Image.network(
                meal!.strMealThumb,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.restaurant, size: 80),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meal Name
                  Text(
                    meal!.strMeal,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Category & Area
                  Row(
                    children: [
                      if (meal!.strCategory.isNotEmpty)
                        Chip(
                          avatar: const Icon(Icons.category, size: 16),
                          label: Text(meal!.strCategory),
                        ),
                      const SizedBox(width: 8),
                      if (meal!.strArea.isNotEmpty)
                        Chip(
                          avatar: const Icon(Icons.public, size: 16),
                          label: Text(meal!.strArea),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Instructions
                  if (meal!.strInstructions.isNotEmpty) ...[
                    const Text(
                      'Instruksi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        meal!.strInstructions,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Source Button
                  SizedBox(
                    width: double.infinity,
                    height: 45,
                    child: ElevatedButton.icon(
                      onPressed: () => _launchUrl(meal!.strSource),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.open_in_browser),
                      label: const Text('Lihat Sumber Resep'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
