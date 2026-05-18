import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../models/meal_model.dart';

class FavoritController extends GetxController {
  var favorites = <Meal>[].obs;
  late Box<Meal> _favBox;

  @override
  void onInit() {
    super.onInit();
    _favBox = Hive.box<Meal>('favorites');
    _loadFavorites();
  }

  void _loadFavorites() {
    favorites.assignAll(_favBox.values.toList());
  }

  /// buat ngecek apakah makanan udah di favorit atau belum, buat di detail screen (icon nya)
  bool isFavorite(String idMeal) {
    return favorites.any((m) => m.idMeal == idMeal);
  }

  void toggleFavorite(Meal meal) {
    if (isFavorite(meal.idMeal)) {
      removeFavorite(meal.idMeal);
    } else {
      addFavorite(meal);
    }
  }

  void addFavorite(Meal meal) {
    _favBox.put(meal.idMeal, meal);
    _loadFavorites();
    Get.snackbar(
      'Favorit',
      '${meal.strMeal} ditambahkan ke favorit',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void removeFavorite(String idMeal) {
    final meal = _favBox.get(idMeal);
    final name = meal?.strMeal ?? 'Makanan';
    _favBox.delete(idMeal);
    _loadFavorites();
    Get.snackbar(
      'Favorit',
      '$name dihapus dari favorit',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }
}
