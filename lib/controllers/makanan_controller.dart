import 'package:get/get.dart';
import '../models/meal_model.dart';
import '../services/api_service.dart';

class MakananController extends GetxController {
  final ApiService _apiService = ApiService();

  var meals = <Meal>[].obs;
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  var selectedCategory = 'Beef'.obs;

  final List<String> categories = ['Beef', 'Chicken', 'Pork'];

  @override
  void onInit() {
    super.onInit();
    fetchMealsByCategory(selectedCategory.value);
  }

  void fetchMealsByCategory(String category) async {
    try {
      isLoading(true);
      errorMessage('');
      selectedCategory(category);
      final result = await _apiService.fetchMealsByCategory(category);
      meals.assignAll(result);
    } catch (e) {
      errorMessage(e.toString());
    } finally {
      isLoading(false);
    }
  }

  void changeCategory(String category) {
    if (selectedCategory.value != category) {
      fetchMealsByCategory(category);
    }
  }
}
