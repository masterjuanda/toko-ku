import 'package:get/get.dart';
import 'package:toko_ku/app/modules/home/bindings/home_binding.dart';
import 'package:toko_ku/app/modules/home/views/home_view.dart';
import 'package:toko_ku/app/modules/kategori/bindings/kategori_binding.dart';
import 'package:toko_ku/app/modules/kategori/views/kategori_view.dart';
import 'package:toko_ku/app/modules/produk/bindings/produk_binding.dart';
import 'package:toko_ku/app/modules/produk/views/produk_view.dart';
import 'package:toko_ku/app/routes/app_routes.dart';

abstract class AppPages {
  static final pages = [
    GetPage(
      name: Routes.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.KATEGORI,
      page: () => const KategoriView(),
      binding: KategoriBinding(),
    ),
    GetPage(
      name: Routes.PRODUK,
      page: () => const ProdukView(),
      binding: ProdukBinding(),
    ),
  ];
}
