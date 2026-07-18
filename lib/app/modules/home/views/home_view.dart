import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:toko_ku/app/modules/home/controllers/home_controller.dart';
import 'package:toko_ku/app/routes/app_routes.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home - TOKO-KU')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Counter:'),
            Obx(() => Text('${controller.counter}',
                style: const TextStyle(
                    fontSize: 48, fontWeight: FontWeight.bold))),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: controller.increment,
              child: const Text('Increment'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Get.toNamed(Routes.KATEGORI),
              child: const Text('Kategori'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Get.toNamed(Routes.PRODUK),
              child: const Text('Produk'),
            ),
          ],
        ),
      ),
    );
  }
}
