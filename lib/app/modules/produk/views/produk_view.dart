import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:toko_ku/app/modules/produk/controllers/produk_controller.dart';
import 'package:toko_ku/app/routes/app_routes.dart';

class ProdukView extends GetView<ProdukController> {
  const ProdukView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Get.offNamed(Routes.HOME),
          ),
          title: const Text('Produk'),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Daftar'),
              Tab(text: 'Cari'),
              Tab(text: 'Laporan'),
              Tab(text: 'Form'),
            ],
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
          ),
        ),
        body: TabBarView(children: [
          _listTab(),
          _searchTab(),
          _laporanTab(),
          _formTab(),
        ]),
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
                        DefaultTabController.of(ctx).animateTo(3);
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

  Widget _searchTab() => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller.searchCtrl,
              decoration: InputDecoration(
                labelText: 'Cari Produk',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.searchCtrl.clear();
                    controller.fetchProduk();
                  },
                ),
              ),
              onChanged: (value) {
                controller.searchProduk(value);
              },
            ),
            const SizedBox(height: 16),
            const Text('Filter Kategori:'),
            Obx(() => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: controller.kategoriList.map((k) {
                      return Padding(
                        padding: const EdgeInsets.all(4),
                        child: ElevatedButton(
                          onPressed: () => controller.filterByKategori(k.id!),
                          child: Text(k.nama),
                        ),
                      );
                    }).toList(),
                  ),
                )),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: controller.fetchProduk,
              child: const Text('Reset Filter'),
            ),
            const SizedBox(height: 16),
            Expanded(child: _listTab()),
          ],
        ),
      );

  Widget _laporanTab() => Obx(() {
        if (controller.laporan.value == null) {
          return Center(
            child: ElevatedButton(
              onPressed: controller.getLaporanRingkasan,
              child: const Text('Load Laporan'),
            ),
          );
        }

        final lap = controller.laporan.value!;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'RINGKASAN INVENTORI',
                        style: TextStyle(
                            fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      _lapItem('Total Produk', '${lap.totalProduk} item'),
                      _lapItem('Total Stok', '${lap.totalStok} unit'),
                      _lapItem('Nilai Inventori',
                          'Rp ${NumberFormat("#,##0", "id_ID").format(lap.nilaiInventori)}'),
                      _lapItem('Harga Rata-rata',
                          'Rp ${NumberFormat("#,##0", "id_ID").format(lap.hargaRataRata)}'),
                      _lapItem('Harga Terendah',
                          'Rp ${NumberFormat("#,##0", "id_ID").format(lap.hargaTerendah)}'),
                      _lapItem('Harga Tertinggi',
                          'Rp ${NumberFormat("#,##0", "id_ID").format(lap.hargaTertinggi)}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Builder(
                builder: (innerContext) => ElevatedButton(
                  onPressed: () async {
                    await controller.getLaporanStokRendah();
                    if (innerContext.mounted) {
                      DefaultTabController.of(innerContext).animateTo(0);
                    }
                  },
                  child: const Text('Lihat Produk Stok Rendah'),
                ),
              ),
            ],
          ),
        );
      });

  Widget _lapItem(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      );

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
