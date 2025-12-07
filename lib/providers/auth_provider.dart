import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  // PENTING: Ganti dengan IP lokal Anda jika menggunakan perangkat fisik, atau 10.0.2.2 jika Emulator Android.
  static const String _baseUrl = "http://10.0.2.2:8000/api";
  
  UserModel? _user;
  String? _token;
  bool _isLoading = false;

  UserModel? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null;
  bool get isLoading => _isLoading;

  AuthProvider() {
    // Muat token dan user saat provider diinisiasi
    _loadUserAndToken();
  }

  // --- PRIVATE METHODS (Persistence) ---

  Future<void> _loadUserAndToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('api_token');
    
    final userJson = prefs.getString('user_data');
    if (_token != null && userJson != null) {
      _user = UserModel.fromJson(json.decode(userJson));
    } else {
       _token = null;
       _user = null;
    }
    notifyListeners();
  }

  Future<void> _saveUserAndToken(String token, Map<String, dynamic> userJson) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('api_token', token);
    await prefs.setString('user_data', json.encode(userJson));
    _token = token;
    _user = UserModel.fromJson(userJson);
    notifyListeners();
  }

  // --- PUBLIC METHODS (API Calls) ---

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        // Simpan token dan data user jika login berhasil
        await _saveUserAndToken(data['token'], data['user']);
      } else {
        // Tangani error validasi atau kredensial salah dari Laravel
        // Laravel biasanya mengembalikan error dalam array di key 'errors' atau pesan di key 'message'
        throw Exception(data['message'] ?? 'Login gagal, periksa kredensial.');
      }
    } catch (e) {
        rethrow; // Melempar error agar ditangani di UI
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    // Panggil endpoint logout API Laravel untuk mencabut token (disarankan)
    // Walaupun gagal, kita tetap hapus data lokal
    try {
        await http.post(
            Uri.parse('$_baseUrl/logout'),
            headers: {
                'Authorization': 'Bearer $_token',
            }
        );
    } catch (e) {
        debugPrint('Logout API failed: $e');
    }
    
    // Hapus data lokal (token dan user)
    final prefs = await SharedPreferences.getInstance();
    prefs.remove('api_token');
    prefs.remove('user_data');
    _token = null;
    _user = null;
    notifyListeners();
  }
}