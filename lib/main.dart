import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/meal_model.dart';
import 'controllers/auth_controller.dart';
import 'controllers/favorit_controller.dart';
import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/detail_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(MealAdapter());
  await Hive.openBox<Meal>('favorites');

  // Initialize Controllers
  Get.put(AuthController(), permanent: true);
  Get.put(FavoritController(), permanent: true);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'MealApp - 123230164',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      getPages: [
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/home', page: () => const MainScreen()),
        GetPage(name: '/detail', page: () => const DetailScreen()),
      ],
      home: const SplashCheck(),
    );
  }
}

/// buat splash screen yang cek login status, klo dah login langsung ke main screen, kalau belum ke login screen
class SplashCheck extends StatelessWidget {
  const SplashCheck({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Obx(() {
      if (authController.isLoggedIn.value) {
        return const MainScreen();
      }
      return const LoginScreen();
    });
  }
}
