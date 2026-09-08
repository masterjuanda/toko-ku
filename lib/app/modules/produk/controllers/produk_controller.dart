import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:toko_ku/data/models/produk_model.dart';
import 'package:toko_ku/data/models/kategori_model.dart';

class ProdukController extends GetxController
    with GetSingleTickerProviderStateMixin  {
  late TabController tabController;
  // 1. URL Configuration (Cross-Platform)
  final String baseUrl = kIsWeb
      ? 'http://localhost/toko_api/'
      : 'http://192.168.163.152/toko_api/';

  String get apiUrl => baseUrl;

  // 2. State & Variables
  var produkList = <ProdukModel>[].obs;
  var kategoriList = <KategoriModel>[].obs;
  var selectedKategori = Rxn<KategoriModel>();
  var activeFilterKategori = Rxn<int>();
  var isLoading = false.obs;

  // Image Upload State
  var selectedImageFile = Rxn<XFile>();
  var imageBytes = Rxn<Uint8List>();

  // Text Controllers
  final namaCtrl = TextEditingController();
  final hargaCtrl = TextEditingController();
  final stokCtrl = TextEditingController();
  final deskripsiCtrl = TextEditingController();
  final searchCtrl = TextEditingController();

  // Edit State
  var isEdit = false.obs;
  var editId = 0.obs;
  var existingGambarPath = RxnString();

  // Laporan State
  var laporan = <String, dynamic>{}.obs;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 4, vsync: this);
    fetchProduk();
    fetchKategori();
    laporan.value = {};
  }

  @override
  void onClose() {
    tabController.dispose();
    namaCtrl.dispose();
    hargaCtrl.dispose();
    stokCtrl.dispose();
    deskripsiCtrl.dispose();
    searchCtrl.dispose();
    super.onClose();
  }

  // 3. Clear Form
  void clearForm() {
    namaCtrl.clear();
    hargaCtrl.clear();
    stokCtrl.clear();
    deskripsiCtrl.clear();
    selectedKategori.value = null;
    selectedImageFile.value = null;
    imageBytes.value = null;
    existingGambarPath.value = null;
    isEdit.value = false;
    editId.value = 0;
  }

  void goToTab(int index) {
    tabController.animateTo(index);
  }

  // 4. Set Form for Edit
  void setFormForEdit(ProdukModel p) {
    isEdit.value = true;
    editId.value = p.id ?? 0;
    namaCtrl.text = p.nama;
    hargaCtrl.text = p.harga.toString();
    stokCtrl.text = p.stok.toString();
    deskripsiCtrl.text = p.deskripsi;
    existingGambarPath.value = p.gambar;
    selectedKategori.value =
        kategoriList.firstWhereOrNull((k) => k.id == p.idKategori);
    selectedImageFile.value = null;
    imageBytes.value = null;
  }

  // 5. Fetch Data
  Future<void> fetchProduk() async {
    isLoading.value = true;
    try {
      final response = await http.get(Uri.parse('${apiUrl}produk.php'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List list = data['data'];
          produkList.value = list.map((e) => ProdukModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memuat produk: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchKategori() async {
    try {
      final response = await http.get(Uri.parse('${apiUrl}kategori.php'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List list = data['data'];
          kategoriList.value =
              list.map((e) => KategoriModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      // Handle error jika kategori.php belum siap
    }
  }

  // 6. Search & Filter
  Future<void> searchProduk(String keyword) async {
    if (keyword.isEmpty) {
      fetchProduk();
      return;
    }
    isLoading.value = true;
    try {
      final response =
          await http.get(Uri.parse('${apiUrl}produk.php?search=$keyword'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List list = data['data'];
          produkList.value = list.map((e) => ProdukModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Pencarian gagal: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> filterByKategori(int? idKat) async {
    activeFilterKategori.value = idKat;
    if (idKat == null) {
      fetchProduk();
      return;
    }
    isLoading.value = true;
    try {
      final response = await http
          .get(Uri.parse('${apiUrl}produk.php?filter_kategori=$idKat'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List list = data['data'];
          produkList.value = list.map((e) => ProdukModel.fromJson(e)).toList();
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Filter gagal: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // 7. Image Handling
  Future<void> pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      selectedImageFile.value = pickedFile;
      imageBytes.value = await pickedFile.readAsBytes();
    }
  }

  Future<String?> uploadImage() async {
    if (selectedImageFile.value == null || imageBytes.value == null) {
      return null;
    }
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${apiUrl}upload.php'),
      );

      request.files.add(
        http.MultipartFile.fromBytes(
          'gambar',
          imageBytes.value!,
          filename: selectedImageFile.value!.name,
        ),
      );

      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var json = jsonDecode(responseData);

      if (json['success'] == true) {
        return json['file_path'];
      } else {
        Get.snackbar('Error', json['message'] ?? 'Upload gagal');
        return null;
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal upload: $e');
      return null;
    }
  }

  // 8. CRUD Actions
  Future<void> addProduk() async {
    if (namaCtrl.text.isEmpty || hargaCtrl.text.isEmpty) {
      Get.snackbar('Error', 'Nama & Harga wajib diisi!');
      return;
    }
    if (selectedKategori.value == null) {
      Get.snackbar('Error', 'Pilih kategori terlebih dahulu!');
      return;
    }

    isLoading.value = true;
    try {
      String? gambarPath = existingGambarPath.value;
      if (selectedImageFile.value != null) {
        gambarPath = await uploadImage();
        if (gambarPath == null) {
          isLoading.value = false;
          return;
        }
      }

      final url = isEdit.value
          ? '${apiUrl}produk.php?action=update'
          : '${apiUrl}produk.php?action=create';

      final Map<String, dynamic> bodyData = {
        'id_kategori': selectedKategori.value!.id,
        'nama_produk': namaCtrl.text,
        'harga': int.parse(hargaCtrl.text),
        'stok': int.parse(stokCtrl.text.isEmpty ? '0' : stokCtrl.text),
        'deskripsi': deskripsiCtrl.text,
        'gambar': gambarPath,
      };

      if (isEdit.value) {
        bodyData['id_produk'] = editId.value;
      }

      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(bodyData),
      );

      if (response.statusCode == 200) {
        Get.snackbar(
            'Sukses',
            isEdit.value
                ? 'Produk berhasil diupdate'
                : 'Produk berhasil ditambah');
        await fetchProduk();
        clearForm();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal memproses produk: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> deleteProduk(int id) async {
    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse('${apiUrl}produk.php?action=delete'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_produk': id}),
      );

      if (response.statusCode == 200) {
        Get.snackbar('Sukses', 'Produk berhasil dihapus');
        await fetchProduk();
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal hapus: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // 9. Laporan Actions
  Future<void> getLaporanRingkasan() async {
    try {
      final response =
          await http.get(Uri.parse('${apiUrl}laporan.php?ringkasan=1'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          laporan.value = data['data'] ?? {};
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal load laporan: $e');
    }
  }

  Future<void> getLaporanStokRendah() async {
    try {
      final response =
          await http.get(Uri.parse('${apiUrl}laporan.php?stok_rendah=1'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final List list = data['data'];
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
    }
  }
}
