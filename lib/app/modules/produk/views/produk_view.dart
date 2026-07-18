import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:toko_ku/app/modules/produk/controllers/produk_controller.dart';

class ProdukView extends GetView<ProdukController> {
  const ProdukView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Produk'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Daftar'), Tab(text: 'Form')],
            labelColor: Colors.white, // warna teks tab aktif
            unselectedLabelColor: Colors.white70, // warna teks tab tidak aktif
            indicatorColor: Colors.white,
          ),
        ),
        body: TabBarView(children: [_listTab(), _formTab()]),
      ),
    );
  }

  Widget _listTab() => Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.produkList.isEmpty) {
          return const Center(child: Text('Belum ada produk'));
        }

        return ListView.builder(
          itemCount: controller.produkList.length,
          itemBuilder: (ctx, i) {
            final p = controller.produkList[i];
            final kat = controller.kategoriList
                .firstWhereOrNull((k) => k.id == p.idKategori);

            return Card(
              margin: const EdgeInsets.all(8),
              child: ListTile(
                title: Text(p.nama,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kategori: ${kat?.nama ?? 'N/A'}'),
                    Text(
                        'Harga: Rp ${NumberFormat("#,##0", "id_ID").format(p.harga)}'),
                    Text('Stok: ${p.stok}'),
                  ],
                ),
                trailing: PopupMenuButton(
                  itemBuilder: (c) => [
                    PopupMenuItem(
                      child: const Text('Edit'),
                      onTap: () {
                        controller.setFormForEdit(p);
                        DefaultTabController.of(ctx).animateTo(1);
                      },
                    ),
                    PopupMenuItem(
                      child: const Text('Hapus'),
                      onTap: () => controller.deleteProduk(p.id!),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      });

  Widget _formTab() => Obx(() => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              value: controller.selectedKategori.value?.id,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: controller.kategoriList.map((k) {
                return DropdownMenuItem(value: k.id, child: Text(k.nama));
              }).toList(),
              onChanged: (val) {
                controller.selectedKategori.value = controller.kategoriList
                    .firstWhereOrNull((k) => k.id == val);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.namaCtrl,
              decoration: const InputDecoration(labelText: 'Nama Produk'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.hargaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Harga'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.stokCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Stok'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller.deskripsiCtrl,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            Obx(() => ElevatedButton(
                  onPressed: controller.selectedProduk.value == null
                      ? controller.addProduk
                      : controller.updateProduk,
                  child: Text(controller.selectedProduk.value == null
                      ? 'Tambah'
                      : 'Update'),
                )),
          ],
        ),
      ));
}
