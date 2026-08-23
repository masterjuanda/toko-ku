import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:toko_ku/app/modules/auth/controllers/auth_controller.dart';
import 'package:toko_ku/app/modules/home/controllers/home_controller.dart';
import 'package:toko_ku/app/routes/app_routes.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Obx(() => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Selamat datang,',
                              style: TextStyle(
                                  fontSize: 14, color: Color(0xFF64748B))),
                          const SizedBox(height: 2),
                          Text(
                            authController.currentUser.value?.namaLengkap ??
                                'Pengguna',
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B)),
                          ),
                        ],
                      )),
                  IconButton(
                    onPressed: () => _confirmLogout(context, authController),
                    icon: const Icon(Icons.logout, color: Color(0xFF64748B)),
                    tooltip: 'Logout',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Toko Ku - Sistem Manajemen Toko',
                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
              const SizedBox(height: 24),

              // Counter (tetap dipertahankan)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    const Text('Counter:',
                        style: TextStyle(color: Color(0xFF64748B))),
                    const SizedBox(height: 8),
                    Obx(() => Text('${controller.counter}',
                        style: const TextStyle(
                            fontSize: 40, fontWeight: FontWeight.bold))),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: controller.increment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Increment'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              const Text('Menu Utama',
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B))),
              const SizedBox(height: 14),

              // Menu Cards
              _menuCard(
                icon: Icons.category_outlined,
                iconColor: const Color(0xFF6366F1),
                title: 'Kategori',
                subtitle: 'Kelola kategori produk',
                onTap: () => Get.toNamed(Routes.KATEGORI),
              ),
              const SizedBox(height: 14),
              _menuCard(
                icon: Icons.inventory_2_outlined,
                iconColor: const Color(0xFFF97316),
                title: 'Produk',
                subtitle: 'Kelola produk, stok, dan laporan',
                onTap: () => Get.toNamed(Routes.PRODUK),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _menuCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style: TextStyle(fontSize: 13, color: Colors.grey[600])),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  void _confirmLogout(BuildContext context, AuthController authController) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout?'),
        content: const Text('Anda akan keluar dari akun ini.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Get.back();
              authController.logout();
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
