import 'package:get/get.dart';
import 'package:toko_ku/app/modules/kategori/controllers/kategori_controller.dart';

class KategoriBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<KategoriController>(() => KategoriController());
  }
}
