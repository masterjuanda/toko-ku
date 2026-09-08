import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:toko_ku/app/modules/produk/controllers/produk_controller.dart';
import 'package:toko_ku/app/routes/app_routes.dart';
import 'package:toko_ku/app/modules/produk/views/produk_detail_view.dart';

class ProdukView extends GetView<ProdukController> {
  const ProdukView({super.key});

  @override
@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.offNamed(Routes.HOME),
        ),
        title: const Text('Produk'),
        bottom: TabBar(
          controller: controller.tabController,
          isScrollable: true,
          tabs: const [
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
      body: TabBarView(
        controller: controller.tabController,
        children: [
          _listTab(),
          _searchTab(),
          _laporanTab(),
          _formTab(),
        ],
      ),
    );
  }

  Widget _listTab() => Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF6366F1),
            ),
          );
        }

        if (controller.produkList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    size: 42,
                    color: Color(0xFF6366F1),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Belum ada produk',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Produk yang ditambahkan akan muncul di sini',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          itemCount: controller.produkList.length,
          itemBuilder: (ctx, i) {
            final p = controller.produkList[i];

            final kat = controller.kategoriList
                .firstWhereOrNull((k) => k.id == p.idKategori);

            final stokRendah = p.stok < 5;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  onTap: () => Get.to(() => ProdukDetailView(
                        produk: p,
                        kategoriNama: kat?.nama ?? 'N/A',
                      )),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // =========================================================
                      // GAMBAR PRODUK
                      // =========================================================
                      Stack(
                        children: [
                          Container(
                            height: 210,
                            width: double.infinity,
                            color: const Color(0xFFF8F9FC),
                            child: p.gambar != null && p.gambar!.isNotEmpty
                                ? Image.network(
                                    controller.baseUrl + p.gambar!,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.image_not_supported_outlined,
                                            size: 48,
                                            color: Colors.grey.shade400,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Gambar tidak tersedia',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade500,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.image_outlined,
                                        size: 52,
                                        color: Colors.grey.shade400,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Tidak ada gambar',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),

                          // Gradient tipis di bagian bawah gambar
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            child: Container(
                              height: 55,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withOpacity(0.08),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          // =====================================================
                          // BADGE KATEGORI
                          // =====================================================
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1),
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF6366F1)
                                        .withOpacity(0.25),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.category_outlined,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    kat?.nama ?? 'N/A',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // =====================================================
                          // STATUS STOK DI ATAS KANAN
                          // =====================================================
                          Positioned(
                            top: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 7,
                                    height: 7,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: stokRendah
                                          ? Colors.red
                                          : Colors.green,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    stokRendah ? 'Stok rendah' : 'Tersedia',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: stokRendah
                                          ? Colors.red.shade700
                                          : Colors.green.shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      // =========================================================
                      // INFORMASI PRODUK
                      // =========================================================
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 15, 10, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Nama produk
                            Text(
                              p.nama,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111827),
                                height: 1.25,
                              ),
                            ),

                            const SizedBox(height: 12),

                            // Harga + Menu
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Harga',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey.shade500,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Rp ${NumberFormat("#,##0", "id_ID").format(p.harga)}',
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF6366F1),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                // =================================================
                                // STOK CHIP
                                // =================================================
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: stokRendah
                                        ? Colors.red.withOpacity(0.08)
                                        : Colors.green.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: stokRendah
                                          ? Colors.red.withOpacity(0.12)
                                          : Colors.green.withOpacity(0.12),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        stokRendah
                                            ? Icons.warning_amber_rounded
                                            : Icons.inventory_2_outlined,
                                        size: 15,
                                        color: stokRendah
                                            ? Colors.red.shade600
                                            : Colors.green.shade600,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Stok ${p.stok}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: stokRendah
                                              ? Colors.red.shade700
                                              : Colors.green.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 6),

                                // =================================================
                                // MENU
                                // =================================================
                                PopupMenuButton(
                                  icon: const Icon(
                                    Icons.more_horiz,
                                    color: Color(0xFF6B7280),
                                  ),
                                  tooltip: 'Menu produk',
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 8,
                                  itemBuilder: (c) => [
                                    PopupMenuItem(
                                      onTap: () {
                                        controller.setFormForEdit(p);
                                        controller.goToTab(3);
                                      },
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.edit_outlined,
                                            size: 19,
                                            color: Color(0xFF6366F1),
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            'Edit',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      onTap: () => _confirmDeleteProduk(
                                          ctx, p.id!, p.nama),
                                      child: const Row(
                                        children: [
                                          Icon(
                                            Icons.delete_outline,
                                            size: 19,
                                            color: Colors.red,
                                          ),
                                          SizedBox(width: 12),
                                          Text(
                                            'Hapus',
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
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
                ),
              ),
            );
          },
        );
      });

  void _confirmDeleteProduk(BuildContext context, int id, String nama) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Produk?'),
        content: Text(
            'Produk "$nama" akan dihapus permanen dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteProduk(id);
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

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
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await controller.getLaporanStokRendah();
                    controller.goToTab(0);
                  },
                  icon: const Icon(Icons.warning_amber_rounded),
                  label: const Text('Lihat Produk Stok Rendah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFEF3C7),
                    foregroundColor: const Color(0xFF92400E),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
