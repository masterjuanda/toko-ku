import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:toko_ku/app/modules/kategori/controllers/kategori_controller.dart';
import 'package:toko_ku/app/routes/app_routes.dart';

class KategoriView extends GetView<KategoriController> {
  const KategoriView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Get.offNamed(Routes.HOME),
          ),
          title: const Text('Kategori'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Daftar'), Tab(text: 'Form')],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
        ),
        body: TabBarView(
          children: [_listTab(), _formTab()],
        ),
      ),
    );
  }

  Widget _listTab() => Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView.builder(
          itemCount: controller.kategoriList.length,
          itemBuilder: (ctx, i) {
            final k = controller.kategoriList[i];
            return ListTile(
              title: Text(k.nama,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(k.deskripsi),
              trailing: PopupMenuButton(
                icon: const Icon(Icons.more_vert, color: Colors.grey),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                itemBuilder: (c) => [
                  PopupMenuItem(
                    onTap: () {
                      controller.setFormForEdit(k);
                      DefaultTabController.of(ctx).animateTo(1);
                    },
                    child: const Row(
                      children: [
                        Icon(Icons.edit_outlined,
                            size: 18, color: Color(0xFF6366F1)),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    onTap: () => controller.deleteKategori(k.id!),
                    child: const Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        SizedBox(width: 10),
                        Text('Hapus', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      });

  Widget _formTab() => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
                controller: controller.namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama')),
            const SizedBox(height: 12),
            TextField(
                controller: controller.deskripsiCtrl,
                decoration: const InputDecoration(labelText: 'Deskripsi')),
            const SizedBox(height: 20),
            Obx(() => SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: controller.selectedKategori.value == null
                        ? () => controller.addKategori(controller.namaCtrl.text,
                            controller.deskripsiCtrl.text)
                        : () => controller.updateKategori(
                            controller.selectedKategori.value!.id!,
                            controller.namaCtrl.text,
                            controller.deskripsiCtrl.text),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      controller.selectedKategori.value == null
                          ? 'Tambah Kategori'
                          : 'Update Kategori',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ),
                )),
            Obx(() => controller.selectedKategori.value != null
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: TextButton(
                      onPressed: controller.clearForm,
                      style: TextButton.styleFrom(
                          foregroundColor: Colors.grey[700]),
                      child: const Text('Batal Edit',
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  )
                : const SizedBox.shrink()),
          ],
        ),
      );
}
