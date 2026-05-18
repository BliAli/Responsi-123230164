import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/makanan_controller.dart';
import '../controllers/favorit_controller.dart';
import '../models/meal_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late AuthController authController;
  late MakananController makananController;
  late FavoritController favoritController;

  @override
  void initState() {
    super.initState();
    authController = Get.find<AuthController>();
    favoritController = Get.find<FavoritController>();

    
    if (!Get.isRegistered<MakananController>()) {
      makananController = Get.put(MakananController());
    } else {
      makananController = Get.find<MakananController>();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(
          () => Text('Halo, ${authController.username.value}!'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Get.dialog(
                AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Apakah Anda yakin ingin logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () => authController.logout(),
                      child: const Text(
                        'Logout',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Category Filter
          Padding(
            padding: const EdgeInsets.all(12),
            child: Obx(
              () => Row(
                children: makananController.categories.map((category) {
                  final isSelected =
                      makananController.selectedCategory.value == category;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (_) =>
                            makananController.changeCategory(category),
                        selectedColor: Colors.blue,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          // Meals List
          Expanded(
            child: Obx(
              () {
                if (makananController.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (makananController.errorMessage.isNotEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 50,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 10),
                        const Text('Gagal memuat data'),
                        const SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () =>
                              makananController.fetchMealsByCategory(
                            makananController.selectedCategory.value,
                          ),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                if (makananController.meals.isEmpty) {
                  return const Center(
                    child: Text('Tidak ada makanan ditemukan'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: makananController.meals.length,
                  itemBuilder: (context, index) {
                    final meal = makananController.meals[index];
                    return _MealCard(
                      meal: meal,
                      favoritController: favoritController,
                      category: makananController.selectedCategory.value,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MealCard extends StatelessWidget {
  final Meal meal;
  final FavoritController favoritController;
  final String category;

  const _MealCard({
    required this.meal,
    required this.favoritController,
    required this.category,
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
                    Text(
                      category,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Favorite Button
            Obx(
              () => IconButton(
                onPressed: () => favoritController.toggleFavorite(meal),
                icon: Icon(
                  favoritController.isFavorite(meal.idMeal)
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: favoritController.isFavorite(meal.idMeal)
                      ? Colors.red
                      : Colors.grey,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
