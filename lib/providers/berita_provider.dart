import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/berita_model.dart';
import '../models/komentar_model.dart';
import 'auth_provider.dart';

class BeritaProvider with ChangeNotifier {
  static const String _baseUrl = "http://10.0.2.2:8000/api";
  List<BeritaModel> _beritas = [];
  bool _isLoading = false;

  List<BeritaModel> get beritas => _beritas;
  bool get isLoading => _isLoading;

  // Dependency Injection: BeritaProvider bergantung pada AuthProvider
  final AuthProvider authProvider;
  
  BeritaProvider(this.authProvider);

  // --- API GET: Mengambil Semua Berita ---

  Future<void> fetchBeritas() async {
    _isLoading = true;
    try {
      final response = await http.get(Uri.parse('$_baseUrl/beritas'));

      if (response.statusCode == 200) {
        Iterable jsonResponse = json.decode(response.body);
        _beritas = jsonResponse.map((b) => BeritaModel.fromJson(b)).toList();
      } else {
        throw Exception('Gagal memuat berita. Status: ${response.statusCode}');
      }
    } catch (e) {
        rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- API POST: Menambah Komentar (Protected) ---

  Future<KomentarModel> postKomentar(int beritaId, String isiKomentar) async {
    if (!authProvider.isAuthenticated || authProvider.token == null) {
      // Pastikan user sudah login sebelum mengirim permintaan
      throw Exception('Anda harus login untuk berkomentar.');
    }
    
    final response = await http.post(
      Uri.parse('$_baseUrl/beritas/$beritaId/komentars'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer ${authProvider.token}', // Mengirim token Passport
      },
      body: jsonEncode({'isi': isiKomentar}),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body)['komentar'];
      final newKomentar = KomentarModel.fromJson(data);
      
      // Update state di list provider secara lokal
      _updateBeritaWithNewKomentar(beritaId, newKomentar);
      return newKomentar;

    } else if (response.statusCode == 401) {
        throw Exception('Token tidak valid. Mohon login kembali.');
    } else {
      throw Exception('Gagal menambahkan komentar. Status: ${response.statusCode}');
    }
  }

  // --- INTERNAL STATE UPDATE ---

  // Fungsi untuk memperbarui daftar komentar di dalam state tanpa fetch ulang seluruh daftar berita
  void _updateBeritaWithNewKomentar(int beritaId, KomentarModel newKomentar) {
    final index = _beritas.indexWhere((b) => b.id == beritaId);
    if (index != -1) {
      // Ambil komentar yang sudah ada, lalu tambahkan yang baru
      final updatedKomentars = [..._beritas[index].komentars, newKomentar];
      
      // Buat objek BeritaModel baru (untuk immutability)
      _beritas[index] = BeritaModel(
        id: _beritas[index].id,
        judul: _beritas[index].judul,
        konten: _beritas[index].konten,
        user: _beritas[index].user,
        komentars: updatedKomentars, // Gunakan daftar komentar yang diperbarui
      );
      notifyListeners(); // Beritahu widget untuk rebuild
    }
  }
}