import 'user_model.dart';
import 'komentar_model.dart';

class BeritaModel {
  final int id;
  final String judul;
  final String konten;
  final UserModel user; // Relasi: Penulis berita
  final List<KomentarModel> komentars; // Relasi: Daftar komentar

  BeritaModel({
    required this.id,
    required this.judul,
    required this.konten,
    required this.user,
    required this.komentars,
  });

  // Factory constructor untuk membuat objek dari JSON
  factory BeritaModel.fromJson(Map<String, dynamic> json) {
    // Memproses daftar komentar (kompleksitas utama di sini)
    var komentarsList = json['komentars'] as List? ?? [];
    List<KomentarModel> komentarObjects = komentarsList
        .map((i) => KomentarModel.fromJson(i))
        .toList();

    return BeritaModel(
      id: json['id'],
      judul: json['judul'],
      konten: json['konten'],
      // Mengkonversi JSON user ke objek UserModel
      user: UserModel.fromJson(json['user']), 
      komentars: komentarObjects,
    );
  }
}