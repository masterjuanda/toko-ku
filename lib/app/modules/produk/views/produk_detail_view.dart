import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:toko_ku/app/modules/produk/controllers/produk_controller.dart';
import 'package:toko_ku/data/models/produk_model.dart';

class ProdukDetailView extends StatelessWidget {
  final ProdukModel produk;
  final String kategoriNama;

  const ProdukDetailView({
    super.key,
    required this.produk,
    required this.kategoriNama,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProdukController>();
    final stokRendah = produk.stok < 5;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: const Color(0xFF6366F1),
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.15),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => Get.back(),
                ),
              ),
            ),
            title: Text(
              produk.nama,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: const Color(0xFF6366F1),
                child: Padding(
                  padding: const EdgeInsets.only(top: kToolbarHeight),
                  child: Container(
                    color: Colors.grey[100],
                    child: produk.gambar != null && produk.gambar!.isNotEmpty
                        ? Image.network(
                            controller.baseUrl + produk.gambar!,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(Icons.image_not_supported,
                                  size: 64, color: Colors.grey);
                            },
                          )
                        : const Icon(Icons.image, size: 64, color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badge Kategori
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      kategoriNama,
                      style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6366F1),
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Nama Produk
                  Text(
                    produk.nama,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),

                  // Harga
                  Text(
                    'Rp ${NumberFormat("#,##0", "id_ID").format(produk.harga)}',
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6366F1)),
                  ),
                  const SizedBox(height: 16),

                  // Badge Stok
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: stokRendah
                          ? Colors.red.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          stokRendah
                              ? Icons.warning_amber_rounded
                              : Icons.check_circle_outline,
                          size: 18,
                          color: stokRendah ? Colors.red : Colors.green,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          stokRendah
                              ? 'Stok menipis: ${produk.stok}'
                              : 'Stok tersedia: ${produk.stok}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: stokRendah ? Colors.red : Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const Text('Deskripsi',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(
                    produk.deskripsi.isNotEmpty
                        ? produk.deskripsi
                        : 'Tidak ada deskripsi.',
                    style: TextStyle(
                        fontSize: 14, color: Colors.grey[700], height: 1.5),
                  ),
                  const SizedBox(height: 32),

                  // Tombol Aksi
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _confirmDelete(context),
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.red),
                          label: const Text('Hapus',
                              style: TextStyle(color: Colors.red)),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            controller.setFormForEdit(produk);
                            Get.back();
                            controller.goToTab(3);
                          },
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Edit'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6366F1),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Produk?'),
        content: Text(
            'Produk "${produk.nama}" akan dihapus permanen dan tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              final ctrl = Get.find<ProdukController>();
              ctrl.deleteProduk(produk.id!);
              Get.back();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

}
