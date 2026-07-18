class KategoriModel {
  final int? id;
  final String nama;
  final String deskripsi;

  KategoriModel({
    this.id,
    required this.nama,
    required this.deskripsi,
  });

  Map<String, dynamic> toJson() {
    return {
      'id_kategori': id,
      'nama_kategori': nama,
      'deskripsi': deskripsi,
    };
  }

  factory KategoriModel.fromJson(Map<String, dynamic> json) {
    return KategoriModel(
      id: json['id_kategori'],
      nama: json['nama_kategori'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
    );
  }
}
