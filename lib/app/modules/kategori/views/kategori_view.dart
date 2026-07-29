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
                  itemBuilder: (c) => [
                        PopupMenuItem(
                          child: const Text('Edit'),
                          onTap: () {
                            controller.setFormForEdit(k);
                            DefaultTabController.of(ctx).animateTo(1);
                          },
                        ),
                        PopupMenuItem(
                            child: const Text('Hapus'),
                            onTap: () => controller.deleteKategori(k.id!)),
                      ]),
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
            Obx(() => ElevatedButton(
                  onPressed: controller.selectedKategori.value == null
                      ? () => controller.addKategori(controller.namaCtrl.text,
                          controller.deskripsiCtrl.text)
                      : () => controller.updateKategori(
                          controller.selectedKategori.value!.id!,
                          controller.namaCtrl.text,
                          controller.deskripsiCtrl.text),
                  child: Text(controller.selectedKategori.value == null
                      ? 'Tambah'
                      : 'Update'),
                )),
          ],
        ),
      );
}
