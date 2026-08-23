import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:toko_ku/data/models/user_model.dart';
import 'package:flutter/foundation.dart';

class AuthController extends GetxController {
  final String baseUrl = kIsWeb
      ? 'http://localhost/toko_api/'
      : 'http://192.168.163.152/toko_api/';
  final box = GetStorage();

  var currentUser = Rxn<UserModel>();
  var isLoggedIn = false.obs;
  var isLoading = false.obs;

  var usernameCtrl = TextEditingController();
  var emailCtrl = TextEditingController();
  var passwordCtrl = TextEditingController();
  var confirmPasswordCtrl = TextEditingController();
  var namaCtrl = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  void checkLoginStatus() {
    final userData = box.read('user_data');
    if (userData != null) {
      currentUser.value =
          UserModel.fromJson(Map<String, dynamic>.from(userData));
      isLoggedIn.value = true;
    } else {
      isLoggedIn.value = false;
    }
  }

  Future<void> login(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Username & Password wajib diisi!');
      return;
    }

    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse('${baseUrl}auth.php?action=login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success']) {
          currentUser.value = UserModel.fromJson(data['data']);
          isLoggedIn.value = true;

          box.write('auth_token', data['data']['token']);
          box.write('user_data', data['data']);

          Get.offAllNamed('/home');
        } else {
          Get.snackbar('Error', data['message']);
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal login: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> register(String username, String email, String password,
      String confirmPassword, String nama) async {
    if (username.isEmpty || email.isEmpty || password.isEmpty || nama.isEmpty) {
      Get.snackbar('Error', 'Semua field wajib diisi!');
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar('Error', 'Password tidak cocok!');
      return;
    }

    if (password.length < 6) {
      Get.snackbar('Error', 'Password minimal 6 karakter!');
      return;
    }

    isLoading.value = true;
    try {
      final response = await http.post(
        Uri.parse('${baseUrl}auth.php?action=register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'email': email,
          'password': password,
          'nama_lengkap': nama,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success']) {
          Get.snackbar('Sukses', 'Registrasi berhasil. Silakan login!');
          clearForm();
          Get.offAllNamed('/login');
        } else {
          Get.snackbar('Error', data['message']);
        }
      }
    } catch (e) {
      Get.snackbar('Error', 'Gagal register: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    currentUser.value = null;
    isLoggedIn.value = false;
    box.erase();
    Get.offAllNamed('/login');
  }

  void clearForm() {
    usernameCtrl.clear();
    emailCtrl.clear();
    passwordCtrl.clear();
    confirmPasswordCtrl.clear();
    namaCtrl.clear();
  }

  @override
  void onClose() {
    usernameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    namaCtrl.dispose();
    super.onClose();
  }
}
