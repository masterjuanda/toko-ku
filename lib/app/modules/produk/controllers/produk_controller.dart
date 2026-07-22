import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:toko_ku/data/models/produk_model.dart';
import 'package:toko_ku/data/models/kategori_model.dart';
import 'package:toko_ku/data/models/laporan_model.dart';

class ProdukController extends GetxController {
  final String apiUrl = 'http://localhost/toko_api';

  var produkList = <ProdukModel>[].obs;
  var kategoriList = <KategoriModel>[].obs;
  var isLoading = false.obs;

  var namaCtrl = TextEditingController();
  var hargaCtrl = TextEditingController();
  var stokCtrl = TextEditingController();
  var deskripsiCtrl = TextEditingController();

  var selectedProduk = Rxn<ProdukModel>();
  var selectedKategori = Rxn<KategoriModel>();
  var laporan = Rxn<LaporanModel>();
  var searchCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    fetchKategori();
    fetchProduk();
  }

  Future<void> fetchKategori() async {
    try {
      final response = await http.get(Uri.parse('$apiUrl/kategori.php'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          List<dynamic> list = data['data'];
          kategoriList.value =
              list.map((e) => KategoriModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal load kategori: $e');
    }
  }

  Future<void> fetchProduk() async {
    isLoading.value = true;
    try {
      final response = await http.get(Uri.parse('$apiUrl/produk.php'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          List<dynamic> list = data['data'];
          produkList.value = list.map((e) => ProdukModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal load: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addProduk() async {
    if (namaCtrl.text.isEmpty || hargaCtrl.text.isEmpty) {
      Get.snackbar('Error', 'Nama & Harga wajib diisi!');
      return;
    }

    if (selectedKategori.value == null) {
      Get.snackbar('Error', 'Pilih kategori terlebih dahulu!');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('$apiUrl/produk.php?action=create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id_kategori': selectedKategori.value!.id,
          'nama_produk': namaCtrl.text,
          'harga': int.parse(hargaCtrl.text),
          'stok': int.parse(stokCtrl.text.isEmpty ? '0' : stokCtrl.text),
          'deskripsi': deskripsiCtrl.text,
        }),
      );

      if (response.statusCode == 200) {
        Get.snackbar('Sukses', 'Produk berhasil ditambah');
        await fetchProduk();
        clearForm();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal tambah: $e');
    }
  }

  Future<void> updateProduk() async {
    try {
      final response = await http.post(
        Uri.parse('$apiUrl/produk.php?action=update'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id_produk': selectedProduk.value!.id,
          'id_kategori': selectedKategori.value!.id,
          'nama_produk': namaCtrl.text,
          'harga': int.parse(hargaCtrl.text),
          'stok': int.parse(stokCtrl.text),
          'deskripsi': deskripsiCtrl.text,
        }),
      );

      if (response.statusCode == 200) {
        Get.snackbar('Sukses', 'Produk berhasil diupdate');
        await fetchProduk();
        clearForm();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal update: $e');
    }
  }

  Future<void> deleteProduk(int id) async {
    try {
      final response = await http.post(
        Uri.parse('$apiUrl/produk.php?action=delete'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_produk': id}),
      );

      if (response.statusCode == 200) {
        Get.snackbar('Sukses', 'Produk berhasil dihapus');
        await fetchProduk();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal hapus: $e');
    }
  }

  Future<void> searchProduk(String keyword) async {
    if (keyword.isEmpty) {
      fetchProduk();
      return;
    }

    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/produk.php?search=${Uri.encodeComponent(keyword)}'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          List<dynamic> list = data['data'];
          produkList.value = list.map((e) => ProdukModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal search: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> filterByKategori(int idKat) async {
    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/produk.php?filter_kategori=$idKat'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          List<dynamic> list = data['data'];
          produkList.value = list.map((e) => ProdukModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal filter: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getLaporanRingkasan() async {
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/laporan.php?ringkasan=1'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          laporan.value = LaporanModel.fromJson(data['data']);
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal load laporan: $e');
    }
  }

  Future<void> getLaporanStokRendah() async {
    isLoading.value = true;
    try {
      final response = await http.get(
        Uri.parse('$apiUrl/laporan.php?stok_rendah=1'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          List<dynamic> list = data['data'];
          produkList.value = list.map((e) => ProdukModel.fromJson(e)).toList();

          if (produkList.isEmpty) {
            Get.snackbar('Info', 'Tidak ada produk dengan stok rendah');
          } else {
            Get.snackbar('Peringatan Stok',
                '${produkList.length} produk memiliki stok rendah (< 5)');
          }
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal load: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void clearForm() {
    namaCtrl.clear();
    hargaCtrl.clear();
    stokCtrl.clear();
    deskripsiCtrl.clear();
    selectedProduk.value = null;
    selectedKategori.value = null;
  }

  void setFormForEdit(ProdukModel prod) {
    selectedProduk.value = prod;
    selectedKategori.value =
        kategoriList.firstWhereOrNull((k) => k.id == prod.idKategori);
    namaCtrl.text = prod.nama;
    hargaCtrl.text = prod.harga.toString();
    stokCtrl.text = prod.stok.toString();
    deskripsiCtrl.text = prod.deskripsi;
  }

  @override
  void onClose() {
    namaCtrl.dispose();
    hargaCtrl.dispose();
    stokCtrl.dispose();
    deskripsiCtrl.dispose();
    searchCtrl.dispose();
    super.onClose();
  }
}
