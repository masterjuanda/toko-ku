class ProdukModel {
  final int? id;
  final int idKategori;
  final String nama;
  final int harga;
  final int stok;
  final String deskripsi;
  final String? gambar;

  ProdukModel({
    this.id,
    required this.idKategori,
    required this.nama,
    required this.harga,
    required this.stok,
    required this.deskripsi,
    this.gambar,
  });

  Map<String, dynamic> toJson() {
    return {
      'id_produk': id,
      'id_kategori': idKategori,
      'nama_produk': nama,
      'harga': harga,
      'stok': stok,
      'deskripsi': deskripsi,
      'gambar' : gambar,
    };
  }

  factory ProdukModel.fromJson(Map<String, dynamic> json) {
    return ProdukModel(
      id: json['id_produk'],
      idKategori: json['id_kategori'] ?? 0,
      nama: json['nama_produk'] ?? '',
      harga: json['harga'] ?? 0,
      stok: json['stok'] ?? 0,
      deskripsi: json['deskripsi'] ?? '',
      gambar: json['gambar'],
    );
  }
}
