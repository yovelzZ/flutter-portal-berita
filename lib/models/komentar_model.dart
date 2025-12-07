import 'user_model.dart';

class KomentarModel {
  final int id;
  final int beritaId;
  final String isi;
  final UserModel user; // Relasi: Siapa yang berkomentar
  final String createdAt;

  KomentarModel({
    required this.id,
    required this.beritaId,
    required this.isi,
    required this.user,
    required this.createdAt,
  });

  // Factory constructor untuk membuat objek dari JSON
  factory KomentarModel.fromJson(Map<String, dynamic> json) {
    return KomentarModel(
      id: json['id'],
      beritaId: json['berita_id'],
      isi: json['isi'],
      // Mengkonversi JSON user ke objek UserModel
      user: UserModel.fromJson(json['user']), 
      createdAt: json['created_at'],
    );
  }
}