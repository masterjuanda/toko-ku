class LaporanModel {
  final int totalProduk;
  final int totalStok;
  final int nilaiInventori;
  final double hargaRataRata;
  final int hargaTerendah;
  final int hargaTertinggi;

  LaporanModel({
    required this.totalProduk,
    required this.totalStok,
    required this.nilaiInventori,
    required this.hargaRataRata,
    required this.hargaTerendah,
    required this.hargaTertinggi,
  });

  factory LaporanModel.fromJson(Map<String, dynamic> json) {
    return LaporanModel(
      totalProduk: int.parse((json['total_produk'] ?? 0).toString()),
      totalStok: int.parse((json['total_stok'] ?? 0).toString()),
      nilaiInventori: int.parse((json['nilai_inventori'] ?? 0).toString()),
      hargaRataRata: double.parse((json['harga_rata_rata'] ?? 0).toString()),
      hargaTerendah: int.parse((json['harga_terendah'] ?? 0).toString()),
      hargaTertinggi: int.parse((json['harga_tertinggi'] ?? 0).toString()),
    );
  }
}
