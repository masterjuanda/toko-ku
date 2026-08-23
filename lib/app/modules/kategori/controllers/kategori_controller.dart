import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:toko_ku/data/models/kategori_model.dart';
import 'package:flutter/foundation.dart';

class KategoriController extends GetxController {
  final String baseUrl = kIsWeb
      ? 'http://localhost/toko_api/'
      : 'http://192.168.163.152/toko_api/';

  var kategoriList = <KategoriModel>[].obs;
  var isLoading = false.obs;
  var namaCtrl = TextEditingController();
  var deskripsiCtrl = TextEditingController();
  var selectedKategori = Rxn<KategoriModel>();

  @override
  void onInit() {
    super.onInit();
    fetchKategori();
  }

  Future<void> fetchKategori() async {
    isLoading.value = true;
    try {
      final response = await http.get(Uri.parse('${baseUrl}kategori.php'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success']) {
          List<dynamic> list = data['data'];
          kategoriList.value =
              list.map((e) => KategoriModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal load: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addKategori(String nama, String desk) async {
    if (nama.isEmpty) {
      Get.snackbar('Error', 'Nama wajib diisi!');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('${baseUrl}kategori.php?action=create'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'nama_kategori': nama, 'deskripsi': desk}),
      );

      if (response.statusCode == 200) {
        Get.snackbar('Sukses', 'Data berhasil ditambah');
        await fetchKategori();
        clearForm();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal tambah: $e');
    }
  }

  Future<void> updateKategori(int id, String nama, String desk) async {
    try {
      final response = await http.post(
        Uri.parse('${baseUrl}kategori.php?action=update'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(
            {'id_kategori': id, 'nama_kategori': nama, 'deskripsi': desk}),
      );

      if (response.statusCode == 200) {
        Get.snackbar('Sukses', 'Data berhasil diupdate');
        await fetchKategori();
        clearForm();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal update: $e');
    }
  }

  Future<void> deleteKategori(int id) async {
    try {
      final response = await http.post(
        Uri.parse('${baseUrl}kategori.php?action=delete'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_kategori': id}),
      );

      if (response.statusCode == 200) {
        Get.snackbar('Sukses', 'Data berhasil dihapus');
        await fetchKategori();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal hapus: $e');
    }
  }

  void clearForm() {
    namaCtrl.clear();
    deskripsiCtrl.clear();
    selectedKategori.value = null;
  }

  void setFormForEdit(KategoriModel kat) {
    selectedKategori.value = kat;
    namaCtrl.text = kat.nama;
    deskripsiCtrl.text = kat.deskripsi;
  }

  @override
  void onClose() {
    namaCtrl.dispose();
    deskripsiCtrl.dispose();
    super.onClose();
  }
}
