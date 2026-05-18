import 'package:get/get.dart';
import '../services/storage_service.dart';

class AuthController extends GetxController {
  final StorageService _storageService = StorageService();

  var username = ''.obs;
  var isLoggedIn = false.obs;

  // Password validasi: 3 digit terakhir NIM 123230164
  static const String _validPassword = '164';

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  void checkLoginStatus() async {
    final savedUsername = await _storageService.getUsername();
    if (savedUsername != null && savedUsername.isNotEmpty) {
      username(savedUsername);
      isLoggedIn(true);
    }
  }

  void login(String inputUsername, String password) async {
    if (inputUsername.isEmpty) {
      Get.snackbar(
        'Error',
        'Username tidak boleh kosong',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (password.isEmpty) {
      Get.snackbar(
        'Error',
        'Password tidak boleh kosong',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Validasi password 164
    if (password != _validPassword) {
      Get.snackbar(
        'Error',
        'Password salah! Gunakan 3 digit terakhir NIM Anda.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    username(inputUsername);
    await _storageService.saveUsername(inputUsername);
    isLoggedIn(true);
    Get.offAllNamed('/home');
  }

  void logout() async {
    await _storageService.logout();
    username('');
    isLoggedIn(false);
    Get.offAllNamed('/login');
  }
}
