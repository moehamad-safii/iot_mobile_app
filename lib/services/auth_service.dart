// lib/services/auth_service.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  // Inisialisasi penyimpanan aman
  final _storage = const FlutterSecureStorage();
  // Menyimpan Token setelah login berhasil

  Future<void> saveToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  // Mengambil Token untuk disertakan dalam Header API
  Future<String?> getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  // Menghapus Token saat Logout
  Future<void> logout() async {
    await _storage.delete(key: 'jwt_token');
  }
}
