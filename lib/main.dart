import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:toko_ku/app/modules/auth/controllers/auth_controller.dart';
import 'package:toko_ku/app/routes/app_pages.dart';
import 'package:toko_ku/app/routes/app_routes.dart';
import 'package:toko_ku/app/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  Get.put(AuthController(), permanent: true);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'TOKO-KU',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: Routes.LOGIN,
      getPages: AppPages.pages,
    );
  }
}
