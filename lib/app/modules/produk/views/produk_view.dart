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
              elevation: 2,
              shadowColor: Colors.black12,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gambar Produk
                  Container(
                    height: 200,
                    width: double.infinity,
                    color: Theme.of(ctx).cardColor,
                    child: p.gambar != null && p.gambar!.isNotEmpty
                        ? Image.network(
                            controller.baseUrl + p.gambar!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported,
                                  size: 48, color: Colors.grey);
                            },
                          )
                        : const Icon(Icons.image, size: 48, color: Colors.grey),
                  ),

                  // Info Produk
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.nama,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                kat?.nama ?? 'N/A',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF6366F1),
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(Icons.inventory_2_outlined,
                                size: 14, color: Colors.grey[500]),
                            const SizedBox(width: 4),
                            Text('Stok: ${p.stok}',
                                style: TextStyle(
                                    fontSize: 12, color: Colors.grey[600])),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Rp ${NumberFormat("#,##0", "id_ID").format(p.harga)}',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF6366F1)),
                            ),
                            PopupMenuButton(
                              icon: const Icon(Icons.more_vert,
                                  color: Colors.grey),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              itemBuilder: (c) => [
                                PopupMenuItem(
                                  onTap: () {
                                    controller.setFormForEdit(p);
                                    DefaultTabController.of(ctx).animateTo(3);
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
                                  onTap: () => controller.deleteProduk(p.id!),
                                  child: const Row(
                                    children: [
                                      Icon(Icons.delete_outline,
                                          size: 18, color: Colors.red),
                                      SizedBox(width: 10),
                                      Text('Hapus',
                                          style: TextStyle(color: Colors.red)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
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
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    controller.searchCtrl.clear();
                    controller.fetchProduk();
                    controller.activeFilterKategori.value = null;
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                ),
              ),
              onChanged: (value) {
                controller.searchProduk(value);
              },
            ),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Filter Kategori:',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 8),
            Obx(() => SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: controller.kategoriList.map((k) {
                      final isActive =
                          controller.activeFilterKategori.value == k.id;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () => controller.filterByKategori(k.id!),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? const Color(0xFF6366F1)
                                    : const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isActive
                                      ? const Color(0xFF6366F1)
                                      : Colors.grey.shade300,
                                ),
                              ),
                              child: Text(
                                k.nama,
                                style: TextStyle(
                                  color:
                                      isActive ? Colors.white : Colors.black87,
                                  fontWeight: isActive
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                )),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  controller.fetchProduk();
                  controller.activeFilterKategori.value = null;
                },
                icon: const Icon(Icons.refresh, size: 18),
                label: const Text('Reset Filter'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _listTab()),
          ],
        ),
      );

  Widget _laporanTab() => Obx(() {
        if (controller.laporan.isEmpty) {
          return Center(
            child: ElevatedButton(
              onPressed: controller.getLaporanRingkasan,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Load Laporan',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          );
        }

        final lap = controller.laporan;
        final totalProduk = lap['total_produk'] ?? lap['totalProduk'] ?? 0;
        final totalStok = lap['total_stok'] ?? lap['totalStok'] ?? 0;
        final nilaiInventori = num.parse(
            (lap['nilai_inventori'] ?? lap['nilaiInventori'] ?? 0).toString());
        final hargaRataRata = num.parse(
            (lap['harga_rata_rata'] ?? lap['hargaRataRata'] ?? 0).toString());
        final hargaTerendah = num.parse(
            (lap['harga_terendah'] ?? lap['hargaTerendah'] ?? 0).toString());
        final hargaTertinggi = num.parse(
            (lap['harga_tertinggi'] ?? lap['hargaTertinggi'] ?? 0).toString());

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ringkasan Inventori',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 14),

              // Grid Statistik Utama
              Row(
                children: [
                  Expanded(
                    child: _statCard(
                      icon: Icons.inventory_2_outlined,
                      iconColor: const Color(0xFF6366F1),
                      label: 'Total Produk',
                      value: '$totalProduk item',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statCard(
                      icon: Icons.widgets_outlined,
                      iconColor: const Color(0xFF22C55E),
                      label: 'Total Stok',
                      value: '$totalStok unit',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _statCard(
                icon: Icons.account_balance_wallet_outlined,
                iconColor: const Color(0xFFF97316),
                label: 'Nilai Inventori',
                value:
                    'Rp ${NumberFormat("#,##0", "id_ID").format(nilaiInventori)}',
                fullWidth: true,
              ),
              const SizedBox(height: 20),

              // Section Harga
              const Text('Statistik Harga',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _priceRow('Harga Terendah', hargaTerendah, Colors.green),
                      const Divider(height: 20),
                      _priceRow('Harga Rata-rata', hargaRataRata,
                          const Color(0xFF6366F1)),
                      const Divider(height: 20),
                      _priceRow('Harga Tertinggi', hargaTertinggi, Colors.red),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Tombol Stok Rendah
              Builder(
                builder: (innerContext) => SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      await controller.getLaporanStokRendah();
                      if (innerContext.mounted) {
                        DefaultTabController.of(innerContext).animateTo(0);
                      }
                    },
                    icon: const Icon(Icons.warning_amber_rounded),
                    label: const Text('Lihat Produk Stok Rendah'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFEF3C7),
                      foregroundColor: const Color(0xFF92400E),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      });

  Widget _statCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 2),
          Text(value,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _priceRow(String label, num value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontSize: 14)),
          ],
        ),
        Text(
          'Rp ${NumberFormat("#,##0", "id_ID").format(value)}',
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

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
            // Bagian Box Preview Gambar
            GestureDetector(
              onTap: controller.pickImage,
              child: Container(
                width: double.infinity,
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.grey[100],
                ),
                child: _buildImagePreview(),
              ),
            ),
            const SizedBox(height: 16),

            // Dropdown Kategori
            DropdownButtonFormField<int>(
              value: controller.selectedKategori.value?.id,
              decoration: InputDecoration(
                labelText: 'Kategori',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                prefixIcon: const Icon(Icons.category_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Color(0xFF6366F1), width: 1.5),
                ),
              ),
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

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed:
                    controller.isLoading.value ? null : controller.addProduk,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: controller.isLoading.value
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        controller.isEdit.value
                            ? 'Update Produk'
                            : 'Tambah Produk',
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),

            // Tombol Batal Edit (muncul cuma saat mode edit)
            if (controller.isEdit.value) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: controller.clearForm,
                style: TextButton.styleFrom(foregroundColor: Colors.grey[700]),
                child: const Text('Batal Edit',
                    style: TextStyle(fontWeight: FontWeight.w600)),
              ),
            ],
          ],
        ),
      ));

  Widget _buildImagePreview() {
    // 1. Ada gambar baru yang baru dipilih user
    if (controller.imageBytes.value != null) {
      return Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.memory(
              controller.imageBytes.value!,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: GestureDetector(
              onTap: () {
                controller.selectedImageFile.value = null;
                controller.imageBytes.value = null;
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                    color: Colors.red, shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      );
    }

    // 2. Mode edit & belum pilih gambar baru, tapi produk punya gambar lama
    if (controller.isEdit.value &&
        controller.existingGambarPath.value != null &&
        controller.existingGambarPath.value!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          controller.baseUrl + controller.existingGambarPath.value!,
          fit: BoxFit.contain,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.image_not_supported,
                size: 50, color: Colors.grey);
          },
        ),
      );
    }

    // 3. Belum ada gambar sama sekali
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image, size: 50, color: Colors.grey),
        SizedBox(height: 8),
        Text('Tap untuk pilih gambar'),
      ],
    );
  }
}
