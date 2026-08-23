class UserModel {
  final int id;
  final String username;
  final String email;
  final String namaLengkap;
  final String role;
  final String token;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.namaLengkap,
    required this.role,
    required this.token,
  });

  Map<String, dynamic> toJson() {
    return {
      'id_user': id,
      'username': username,
      'email': email,
      'nama_lengkap': namaLengkap,
      'role': role,
      'token': token,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: int.parse((json['id_user'] ?? 0).toString()),
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      namaLengkap: json['nama_lengkap'] ?? '',
      role: json['role'] ?? 'staff',
      token: json['token'] ?? '',
    );
  }
}
