import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/favorit_controller.dart';
import '../models/meal_model.dart';

class FavoritScreen extends StatelessWidget {
  const FavoritScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritController = Get.find<FavoritController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorit Saya'),
      ),
      body: Obx(
        () {
          if (favoritController.favorites.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 60,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada makanan favorit',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Tambahkan dari halaman Home',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: favoritController.favorites.length,
            itemBuilder: (context, index) {
              final meal = favoritController.favorites[index];
              return _FavoriteMealCard(
                meal: meal,
                favoritController: favoritController,
              );
            },
          );
        },
      ),
    );
  }
}

class _FavoriteMealCard extends StatelessWidget {
  final Meal meal;
  final FavoritController favoritController;

  const _FavoriteMealCard({
    required this.meal,
    required this.favoritController,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.toNamed('/detail', arguments: meal.idMeal);
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            // Meal Image
            SizedBox(
              width: 100,
              height: 100,
              child: Image.network(
                '${meal.strMealThumb}/preview',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.restaurant, color: Colors.grey),
                  );
                },
              ),
            ),

            // Meal Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.strMeal,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (meal.strCategory.isNotEmpty)
                      Text(
                        meal.strCategory,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Remove from Favorite
            IconButton(
              onPressed: () {
                Get.dialog(
                  AlertDialog(
                    title: const Text('Hapus Favorit'),
                    content: Text('Hapus ${meal.strMeal} dari favorit?'),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () {
                          Get.back();
                          favoritController.removeFavorite(meal.idMeal);
                        },
                        child: const Text(
                          'Hapus',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(
                Icons.delete_outline,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
